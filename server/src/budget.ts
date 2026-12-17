// The spending guard: one Durable Object (SQLite, free plan) for the whole
// family. Before every model call the Worker reserves the call's worst-case
// cost; the reservation is refused once the month's spend plus open
// reservations would pass the cap. After the call the real cost replaces the
// reservation. So the cap holds even when calls run at the same time
// (a Durable Object handles one request at a time).
//
// It also counts calls per device per day, and how many devices call each
// day. The device id is whatever the caller sends, so the per-device count
// slows one lost phone, but someone holding a leaked family code could send a
// new id with each call: the daily device limit bounds that too, to
// DAILY_DEVICES x DEVICE_DAILY_CALLS calls a day. Only the monthly cap is a
// hard stop on money; a leaked code can still use up the month over some
// days, so a leaked code is rotated (README, "If a code leaks").
//
// It also slows down guessing of the family code: after AUTH_FREE_FAILS wrong
// codes from one address, that address waits before it may try again, twice
// as long after each further wrong code (up to AUTH_MAX_WAIT_MS). A right code
// clears the count. Only a well-formed code reaches this object (index.ts,
// wellFormedCode); a missing or malformed one is refused before it.
//
// Nothing about the messages is stored here. What is kept, and for how long
// (an expired row is deleted by the next request that reads that table):
// - spend: the dollars spent per month, one row a month, kept (it names no
//   person, device or address);
// - reservations: one open worst-case amount per call in flight, until the
//   call settles (at most 10 minutes, then charged in full);
// - calls: per device id and day, the number of calls, for 3 days;
// - known_devices: each device id that sent a right code, with its last use,
//   for 90 days after that last use;
// - auth_fails and auth_last: for an address that sent a well-formed but
//   wrong code (an IPv4 address, or an IPv6 /64), the count, the time of the
//   last one, the wait, and a short hash of the last wrong code; kept 24 hours
//   after the last wrong code, and deleted at once when the address sends a
//   right code while it is not waiting.
import { DurableObject } from 'cloudflare:workers';

export interface Reservation {
  ok: boolean;
  /** Why it was refused: the month's cap, the device's daily calls, or too many devices today. */
  reason?: 'monthly_cap' | 'device_daily_cap' | 'daily_devices_cap';
  id?: number;
}

/** Wrong codes allowed from one address before it has to wait. */
export const AUTH_FREE_FAILS = 5;
/** The first wait; it doubles with each further wrong code. */
export const AUTH_BASE_WAIT_MS = 60 * 1000;
export const AUTH_MAX_WAIT_MS = 60 * 60 * 1000;
/** Failures older than this are forgotten. */
export const AUTH_FORGET_MS = 24 * 3600 * 1000;

/** A phone that once sent a right code is trusted this long after its last call. */
export const KNOWN_DEVICE_MS = 90 * 24 * 3600 * 1000;

export interface AuthGate {
  /** True while the address must wait. */
  blocked: boolean;
  /** Recent wrong codes from the address. */
  failures: number;
}

/**
 * What one request's code means, decided in one Durable Object call so that
 * parallel requests cannot all pass the gate before any failure is recorded:
 * `ok` (go on), `wrong` (401) or `backoff` (429, the address must wait).
 */
export type AuthOutcome = 'ok' | 'wrong' | 'backoff';

export interface BudgetStatus {
  month: string;
  spentUsd: number;
  reservedUsd: number;
  capUsd: number;
}

export class Budget extends DurableObject<object> {
  private sql: SqlStorage;

  constructor(ctx: DurableObjectState, env: object) {
    super(ctx, env);
    this.sql = ctx.storage.sql;
    this.sql.exec(`CREATE TABLE IF NOT EXISTS spend (month TEXT PRIMARY KEY, usd REAL NOT NULL)`);
    this.sql.exec(
      `CREATE TABLE IF NOT EXISTS reservations (id INTEGER PRIMARY KEY AUTOINCREMENT, month TEXT NOT NULL, usd REAL NOT NULL, at INTEGER NOT NULL)`,
    );
    this.sql.exec(
      `CREATE TABLE IF NOT EXISTS calls (day TEXT NOT NULL, device TEXT NOT NULL, n INTEGER NOT NULL, PRIMARY KEY (day, device))`,
    );
    this.sql.exec(
      `CREATE TABLE IF NOT EXISTS auth_fails (ip TEXT PRIMARY KEY, n INTEGER NOT NULL, last INTEGER NOT NULL, until INTEGER NOT NULL)`,
    );
    // The last wrong code from each address (a hash), so a phone that keeps
    // sending one old code after FAMILY_CODES changed counts once.
    this.sql.exec(`CREATE TABLE IF NOT EXISTS auth_last (ip TEXT PRIMARY KEY, code TEXT NOT NULL)`);
    this.sql.exec(`CREATE TABLE IF NOT EXISTS known_devices (device TEXT PRIMARY KEY, last INTEGER NOT NULL)`);
  }

  /**
   * Checks and records one request in a single call (no await inside, so a
   * burst of parallel requests is counted one by one). [key] is the address
   * (authKey), [codeOk] whether its code is right, [codeHash] a hash of a
   * wrong code. A right code passes and clears the count unless the address
   * is waiting; while it waits, a right code passes only from a phone that
   * sent a right code before, so a guesser or an old code on one phone
   * cannot lock the family's other phones on the same network out, and it
   * leaves the count as it is. Repeating the same wrong code counts once.
   */
  authCheck(key: string, device: string, codeOk: boolean, codeHash: string, now: number): AuthOutcome {
    const gate = this.authGate(key, now);
    if (codeOk) {
      this.sql.exec(`DELETE FROM known_devices WHERE last < ?`, now - KNOWN_DEVICE_MS);
      const known = !!device && this.sql.exec(`SELECT 1 FROM known_devices WHERE device = ?`, device).toArray().length > 0;
      if (gate.blocked && !known) return 'backoff';
      if (!gate.blocked) this.authOk(key);
      if (device) {
        this.sql.exec(
          `INSERT INTO known_devices (device, last) VALUES (?, ?) ON CONFLICT(device) DO UPDATE SET last = excluded.last`,
          device,
          now,
        );
      }
      return 'ok';
    }
    if (gate.blocked) return 'backoff';
    const last = this.sql.exec(`SELECT code FROM auth_last WHERE ip = ?`, key).toArray();
    if (gate.failures > 0 && last.length && last[0].code === codeHash) return 'wrong';
    this.sql.exec(
      `INSERT INTO auth_last (ip, code) VALUES (?, ?) ON CONFLICT(ip) DO UPDATE SET code = excluded.code`,
      key,
      codeHash,
    );
    this.authFailed(key, now);
    return 'wrong';
  }

  /** Whether [ip] must wait before its code is checked, and how many recent wrong codes it sent. */
  authGate(ip: string, now: number): AuthGate {
    this.sql.exec(`DELETE FROM auth_fails WHERE last < ?`, now - AUTH_FORGET_MS);
    this.sql.exec(`DELETE FROM auth_last WHERE ip NOT IN (SELECT ip FROM auth_fails)`);
    const rows = this.sql.exec(`SELECT n, until FROM auth_fails WHERE ip = ?`, ip).toArray();
    if (!rows.length) return { blocked: false, failures: 0 };
    return { blocked: Number(rows[0].until) > now, failures: Number(rows[0].n) };
  }

  /** Records a wrong code from [ip]; from the AUTH_FREE_FAILS-th on, it must wait. */
  authFailed(ip: string, now: number): void {
    const rows = this.sql.exec(`SELECT n FROM auth_fails WHERE ip = ?`, ip).toArray();
    const n = (rows.length ? Number(rows[0].n) : 0) + 1;
    const over = n - AUTH_FREE_FAILS;
    const wait = over < 0 ? 0 : Math.min(AUTH_BASE_WAIT_MS * 2 ** Math.min(over, 20), AUTH_MAX_WAIT_MS);
    this.sql.exec(
      `INSERT INTO auth_fails (ip, n, last, until) VALUES (?, ?, ?, ?) ON CONFLICT(ip) DO UPDATE SET n = excluded.n, last = excluded.last, until = excluded.until`,
      ip,
      n,
      now,
      now + wait,
    );
  }

  /** A right code from [ip] clears its count. */
  authOk(ip: string): void {
    this.sql.exec(`DELETE FROM auth_fails WHERE ip = ?`, ip);
    this.sql.exec(`DELETE FROM auth_last WHERE ip = ?`, ip);
  }

  /**
   * Reserves [usd] for one call by [device], or refuses. At most [dailyDevices]
   * different devices may call in one day. [now] is ms since epoch (passed in, for tests).
   */
  reserve(
    device: string,
    usd: number,
    capUsd: number,
    deviceDailyCalls: number,
    dailyDevices: number,
    now: number,
  ): Reservation {
    const month = monthOf(now);
    const day = dayOf(now);
    this.dropStale(now);
    const spent = this.spent(month);
    const reserved = this.reserved(month);
    if (spent + reserved + usd > capUsd) return { ok: false, reason: 'monthly_cap' };
    const calls = this.sql.exec(`SELECT n FROM calls WHERE day = ? AND device = ?`, day, device).toArray();
    const n = calls.length ? Number(calls[0].n) : 0;
    if (n >= deviceDailyCalls) return { ok: false, reason: 'device_daily_cap' };
    if (!calls.length) {
      const devices = Number(this.sql.exec(`SELECT COUNT(*) AS c FROM calls WHERE day = ?`, day).one().c);
      if (devices >= dailyDevices) return { ok: false, reason: 'daily_devices_cap' };
    }
    this.sql.exec(
      `INSERT INTO calls (day, device, n) VALUES (?, ?, 1) ON CONFLICT(day, device) DO UPDATE SET n = n + 1`,
      day,
      device,
    );
    this.sql.exec(`INSERT INTO reservations (month, usd, at) VALUES (?, ?, ?)`, month, usd, now);
    const id = Number(this.sql.exec(`SELECT last_insert_rowid() AS id`).one().id);
    return { ok: true, id };
  }

  /**
   * Replaces reservation [id] with the real cost [usd]. A failed call settles
   * at its real cost too (0 when nothing was billed).
   */
  settle(id: number, usd: number, now: number): void {
    const rows = this.sql.exec(`SELECT month FROM reservations WHERE id = ?`, id).toArray();
    const month = rows.length ? String(rows[0].month) : monthOf(now);
    this.sql.exec(`DELETE FROM reservations WHERE id = ?`, id);
    this.sql.exec(
      `INSERT INTO spend (month, usd) VALUES (?, ?) ON CONFLICT(month) DO UPDATE SET usd = usd + excluded.usd`,
      month,
      usd,
    );
  }

  status(capUsd: number, now: number): BudgetStatus {
    const month = monthOf(now);
    return { month, spentUsd: this.spent(month), reservedUsd: this.reserved(month), capUsd };
  }

  private spent(month: string): number {
    const rows = this.sql.exec(`SELECT usd FROM spend WHERE month = ?`, month).toArray();
    return rows.length ? Number(rows[0].usd) : 0;
  }

  private reserved(month: string): number {
    return Number(this.sql.exec(`SELECT COALESCE(SUM(usd), 0) AS s FROM reservations WHERE month = ?`, month).one().s);
  }

  /**
   * A reservation older than 10 minutes belongs to a call that never settled
   * (the Worker died). It is charged in full rather than dropped, so a crash
   * can only make the guard stricter.
   */
  private dropStale(now: number): void {
    const stale = this.sql.exec(`SELECT id, month, usd FROM reservations WHERE at < ?`, now - 10 * 60 * 1000).toArray();
    for (const r of stale) {
      this.sql.exec(`DELETE FROM reservations WHERE id = ?`, r.id);
      this.sql.exec(
        `INSERT INTO spend (month, usd) VALUES (?, ?) ON CONFLICT(month) DO UPDATE SET usd = usd + excluded.usd`,
        r.month,
        r.usd,
      );
    }
    // Keep only the last 3 days of per-device counts.
    this.sql.exec(`DELETE FROM calls WHERE day < ?`, dayOf(now - 3 * 24 * 3600 * 1000));
  }
}

/** "2026-12" in UTC. The cap resets on the first of the month, UTC, like Anthropic's own limits. */
export function monthOf(ms: number): string {
  return new Date(ms).toISOString().slice(0, 7);
}

export function dayOf(ms: number): string {
  return new Date(ms).toISOString().slice(0, 10);
}

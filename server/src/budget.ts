// The spending guard: one Durable Object (SQLite, free plan) for the whole
// family. Before every model call the Worker reserves the call's worst-case
// cost; the reservation is refused once the month's spend plus open
// reservations would pass the cap. After the call the real cost replaces the
// reservation. So the cap holds even when calls run at the same time
// (a Durable Object handles one request at a time).
//
// It also counts calls per device per day, so one lost phone or leaked code
// cannot drain the month.
//
// Nothing about the messages is stored here: only sums and counts.
import { DurableObject } from 'cloudflare:workers';

export interface Reservation {
  ok: boolean;
  /** Why it was refused: the month's cap or the device's daily calls. */
  reason?: 'monthly_cap' | 'device_daily_cap';
  id?: number;
}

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
  }

  /** Reserves [usd] for one call by [device], or refuses. [now] is ms since epoch (passed in, for tests). */
  reserve(device: string, usd: number, capUsd: number, deviceDailyCalls: number, now: number): Reservation {
    const month = monthOf(now);
    const day = dayOf(now);
    this.dropStale(now);
    const spent = this.spent(month);
    const reserved = this.reserved(month);
    if (spent + reserved + usd > capUsd) return { ok: false, reason: 'monthly_cap' };
    const calls = this.sql.exec(`SELECT n FROM calls WHERE day = ? AND device = ?`, day, device).toArray();
    const n = calls.length ? Number(calls[0].n) : 0;
    if (n >= deviceDailyCalls) return { ok: false, reason: 'device_daily_cap' };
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

// Storage for the push Worker. Two implementations of one interface:
// [D1Store] over Cloudflare D1 (schema.sql) for the deployed Worker, and
// [MemoryStore] for tests. test/store.test.js runs the same contract against
// both (D1Store through a node:sqlite stand-in for the D1 binding).
//
// What is stored, per pseudonymous id (pid): the reminder settings
// (validate.js parseSettings), the local date of the first subscription
// (since), the last authenticated call (seenAt), push subscriptions
// (endpoint, p256dh, auth), skip signals (date, slot) and the sent log
// (date, key) that enforces the budget. Nothing about food or health.

/** At most this many devices per person; the oldest is dropped. */
export const MAX_SUBSCRIPTIONS = 5;

const D1_MAX_PARAMS = 90;

/** The later of two YYYY-MM-DD dates (either may be null). */
const laterDate = (a, b) => (a && (!b || a > b) ? a : (b ?? null));

// lastLog only moves forward: a settings refresh from a device that has not
// synced yet, or one racing a skip, must not move it back (which would start
// the silence rules and the win-back ladder for someone who is logging).
const LAST_LOG = "json_extract(people.settings, '$.lastLog')";
const NEW_LAST_LOG = "json_extract(excluded.settings, '$.lastLog')";

export class MemoryStore {
  constructor() {
    this.people = new Map();
    this.subs = new Map();
    this.skips = new Map();
    this.sent = new Map();
  }

  async getPerson(pid) {
    const p = this.people.get(pid);
    return p ? structuredClone(p) : null;
  }

  async putPerson({ pid, settings, since, nowMs }) {
    const old = this.people.get(pid);
    const next = structuredClone(settings);
    next.lastLog = laterDate(old?.settings.lastLog, next.lastLog);
    this.people.set(pid, { pid, settings: next, since: old?.since ?? since, seenAt: nowMs });
  }

  async touch(pid, nowMs) {
    const p = this.people.get(pid);
    if (p) p.seenAt = nowMs;
  }

  async noteLog(pid, date, nowMs) {
    const p = this.people.get(pid);
    if (!p) return;
    p.settings.lastLog = laterDate(p.settings.lastLog, date);
    p.seenAt = nowMs;
  }

  async ownerOf(endpoint) {
    return this.subs.get(endpoint)?.pid ?? null;
  }

  async addSubscription(pid, sub, nowMs) {
    this.subs.set(sub.endpoint, { pid, ...sub, createdAt: nowMs });
    const mine = [...this.subs.values()].filter((s) => s.pid === pid).sort((a, b) => b.createdAt - a.createdAt);
    for (const s of mine.slice(MAX_SUBSCRIPTIONS)) this.subs.delete(s.endpoint);
  }

  async removeSubscription(pid, endpoint) {
    const s = this.subs.get(endpoint);
    if (!s || s.pid !== pid) return false;
    this.subs.delete(endpoint);
    return true;
  }

  async removeEndpoint(endpoint) {
    this.subs.delete(endpoint);
  }

  async countSubscriptions(pid) {
    return [...this.subs.values()].filter((s) => s.pid === pid).length;
  }

  async subscriptionsFor(pids) {
    const want = new Set(pids);
    const out = new Map();
    for (const s of this.subs.values()) {
      if (!want.has(s.pid)) continue;
      if (!out.has(s.pid)) out.set(s.pid, []);
      out.get(s.pid).push({ endpoint: s.endpoint, p256dh: s.p256dh, auth: s.auth });
    }
    return out;
  }

  async addSkip(pid, date, slot) {
    this.skips.set(`${pid}|${date}|${slot}`, { pid, date, slot });
  }

  async skipsFrom(date) {
    return [...this.skips.values()].filter((s) => s.date >= date).map((s) => ({ ...s }));
  }

  async history(fromDate) {
    return [...this.sent.values()].filter((s) => s.date >= fromDate).map(({ pid, date, key }) => ({ pid, date, key }));
  }

  async claim(pid, date, key, nowMs) {
    const id = `${pid}|${date}|${key}`;
    if (this.sent.has(id)) return false;
    this.sent.set(id, { pid, date, key, at: nowMs });
    return true;
  }

  async release(pid, date, key) {
    this.sent.delete(`${pid}|${date}|${key}`);
  }

  /** People with at least one subscription. */
  async listPeople() {
    const withSubs = new Set([...this.subs.values()].map((s) => s.pid));
    return [...this.people.values()].filter((p) => withSubs.has(p.pid)).map((p) => structuredClone(p));
  }

  async deletePerson(pid, { keepSent = false } = {}) {
    this.people.delete(pid);
    for (const [k, s] of this.subs) if (s.pid === pid) this.subs.delete(k);
    for (const [k, s] of this.skips) if (s.pid === pid) this.skips.delete(k);
    if (!keepSent) for (const [k, s] of this.sent) if (s.pid === pid) this.sent.delete(k);
  }

  async prune({ beforeDate, staleBeforeMs }) {
    for (const p of [...this.people.values()]) if (p.seenAt < staleBeforeMs) await this.deletePerson(p.pid);
    for (const [k, s] of this.skips) if (s.date < beforeDate) this.skips.delete(k);
    for (const [k, s] of this.sent) if (s.date < beforeDate) this.sent.delete(k);
  }

  /** Everything held about [pid] (tests: deletion leaves nothing). */
  async dump(pid) {
    return {
      person: this.people.get(pid) ?? null,
      subs: [...this.subs.values()].filter((s) => s.pid === pid),
      skips: [...this.skips.values()].filter((s) => s.pid === pid),
      sent: [...this.sent.values()].filter((s) => s.pid === pid),
    };
  }
}

export class D1Store {
  constructor(db) {
    this.db = db;
  }

  async getPerson(pid) {
    const row = await this.db
      .prepare('SELECT pid, settings, since, seen_at FROM people WHERE pid = ?')
      .bind(pid)
      .first();
    return row ? { pid: row.pid, settings: JSON.parse(row.settings), since: row.since, seenAt: row.seen_at } : null;
  }

  async putPerson({ pid, settings, since, nowMs }) {
    await this.db
      .prepare(
        'INSERT INTO people (pid, settings, since, seen_at) VALUES (?, ?, ?, ?) ' +
          'ON CONFLICT (pid) DO UPDATE SET settings = CASE ' +
          `WHEN ${LAST_LOG} IS NOT NULL AND (${NEW_LAST_LOG} IS NULL OR ${NEW_LAST_LOG} < ${LAST_LOG}) ` +
          `THEN json_set(excluded.settings, '$.lastLog', ${LAST_LOG}) ELSE excluded.settings END, ` +
          'seen_at = excluded.seen_at',
      )
      .bind(pid, JSON.stringify(settings), since, nowMs)
      .run();
  }

  async touch(pid, nowMs) {
    await this.db.prepare('UPDATE people SET seen_at = ? WHERE pid = ?').bind(nowMs, pid).run();
  }

  /** Moves lastLog forward to [date] in one statement (no read-modify-write race with a settings update). */
  async noteLog(pid, date, nowMs) {
    await this.db
      .prepare(
        "UPDATE people SET seen_at = ?2, settings = CASE WHEN json_extract(settings, '$.lastLog') IS NULL " +
          "OR json_extract(settings, '$.lastLog') < ?3 THEN json_set(settings, '$.lastLog', ?3) ELSE settings END " +
          'WHERE pid = ?1',
      )
      .bind(pid, nowMs, date)
      .run();
  }

  async ownerOf(endpoint) {
    const row = await this.db.prepare('SELECT pid FROM subscriptions WHERE endpoint = ?').bind(endpoint).first();
    return row?.pid ?? null;
  }

  async addSubscription(pid, sub, nowMs) {
    await this.db.batch([
      this.db
        .prepare(
          'INSERT INTO subscriptions (endpoint, pid, p256dh, auth, created_at) VALUES (?, ?, ?, ?, ?) ' +
            'ON CONFLICT (endpoint) DO UPDATE SET pid = excluded.pid, p256dh = excluded.p256dh, ' +
            'auth = excluded.auth, created_at = excluded.created_at',
        )
        .bind(sub.endpoint, pid, sub.p256dh, sub.auth, nowMs),
      this.db
        .prepare(
          'DELETE FROM subscriptions WHERE pid = ?1 AND endpoint NOT IN ' +
            '(SELECT endpoint FROM subscriptions WHERE pid = ?1 ORDER BY created_at DESC LIMIT ?2)',
        )
        .bind(pid, MAX_SUBSCRIPTIONS),
    ]);
  }

  async removeSubscription(pid, endpoint) {
    const r = await this.db
      .prepare('DELETE FROM subscriptions WHERE endpoint = ? AND pid = ?')
      .bind(endpoint, pid)
      .run();
    return (r.meta?.changes ?? 0) > 0;
  }

  async removeEndpoint(endpoint) {
    await this.db.prepare('DELETE FROM subscriptions WHERE endpoint = ?').bind(endpoint).run();
  }

  async countSubscriptions(pid) {
    const row = await this.db.prepare('SELECT COUNT(*) AS n FROM subscriptions WHERE pid = ?').bind(pid).first();
    return row?.n ?? 0;
  }

  async subscriptionsFor(pids) {
    const out = new Map();
    for (let i = 0; i < pids.length; i += D1_MAX_PARAMS) {
      const chunk = pids.slice(i, i + D1_MAX_PARAMS);
      const { results } = await this.db
        .prepare(`SELECT pid, endpoint, p256dh, auth FROM subscriptions WHERE pid IN (${chunk.map(() => '?').join(',')})`)
        .bind(...chunk)
        .all();
      for (const r of results) {
        if (!out.has(r.pid)) out.set(r.pid, []);
        out.get(r.pid).push({ endpoint: r.endpoint, p256dh: r.p256dh, auth: r.auth });
      }
    }
    return out;
  }

  async addSkip(pid, date, slot) {
    await this.db.prepare('INSERT OR IGNORE INTO skips (pid, date, slot) VALUES (?, ?, ?)').bind(pid, date, slot).run();
  }

  async skipsFrom(date) {
    const { results } = await this.db.prepare('SELECT pid, date, slot FROM skips WHERE date >= ?').bind(date).all();
    return results.map((r) => ({ pid: r.pid, date: r.date, slot: r.slot }));
  }

  async history(fromDate) {
    const { results } = await this.db.prepare('SELECT pid, date, key FROM sent WHERE date >= ?').bind(fromDate).all();
    return results.map((r) => ({ pid: r.pid, date: r.date, key: r.key }));
  }

  async claim(pid, date, key, nowMs) {
    const r = await this.db
      .prepare('INSERT OR IGNORE INTO sent (pid, date, key, at) VALUES (?, ?, ?, ?)')
      .bind(pid, date, key, nowMs)
      .run();
    return (r.meta?.changes ?? 0) === 1;
  }

  async release(pid, date, key) {
    await this.db.prepare('DELETE FROM sent WHERE pid = ? AND date = ? AND key = ?').bind(pid, date, key).run();
  }

  async listPeople() {
    const { results } = await this.db
      .prepare(
        'SELECT pid, settings, since, seen_at FROM people WHERE EXISTS ' +
          '(SELECT 1 FROM subscriptions s WHERE s.pid = people.pid)',
      )
      .all();
    return results.map((r) => ({ pid: r.pid, settings: JSON.parse(r.settings), since: r.since, seenAt: r.seen_at }));
  }

  async deletePerson(pid, { keepSent = false } = {}) {
    const tables = keepSent ? ['subscriptions', 'skips', 'people'] : ['subscriptions', 'skips', 'sent', 'people'];
    await this.db.batch(tables.map((t) => this.db.prepare(`DELETE FROM ${t} WHERE pid = ?`).bind(pid)));
  }

  async prune({ beforeDate, staleBeforeMs }) {
    await this.db.batch([
      ...['subscriptions', 'skips', 'sent'].map((t) =>
        this.db.prepare(`DELETE FROM ${t} WHERE pid IN (SELECT pid FROM people WHERE seen_at < ?)`).bind(staleBeforeMs),
      ),
      this.db.prepare('DELETE FROM people WHERE seen_at < ?').bind(staleBeforeMs),
      this.db.prepare('DELETE FROM skips WHERE date < ?').bind(beforeDate),
      this.db.prepare('DELETE FROM sent WHERE date < ?').bind(beforeDate),
    ]);
  }

  async dump(pid) {
    const all = async (t) => (await this.db.prepare(`SELECT * FROM ${t} WHERE pid = ?`).bind(pid).all()).results;
    const people = await all('people');
    return { person: people[0] ?? null, subs: await all('subscriptions'), skips: await all('skips'), sent: await all('sent') };
  }
}

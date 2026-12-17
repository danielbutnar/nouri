// One cron tick: find the reminders due now, claim each in the sent log
// (so overlapping ticks never send twice), encrypt and POST them to the
// person's push subscriptions, and clean up subscriptions the push service
// says are gone. A reminder that reached no device is released and tried
// again on the next tick while its send window lasts; after that it is
// dropped, never queued (0012 section 1).
import { fromB64url, utf8 } from './bytes.js';
import { payloadFor } from './copy.js';
import { addDays, dueNow, localTime, TTL_SECONDS } from './schedule.js';
import { encrypt, vapidAuthorization } from './webpush.js';

/** Sent and skip rows older than this many days are deleted. */
export const KEEP_DAYS = 35;

/** A person with no authenticated call for this long is deleted (win-back ends at day 30). */
export const STALE_DAYS = 60;

/** The UTC minute of the day the tick also prunes old rows (03:17). */
export const PRUNE_MINUTE_UTC = 3 * 60 + 17;

/**
 * Subrequests one tick may make: push POSTs plus store (D1) calls. Workers Free allows 50 per invocation (design doc
 * section 3), and D1 its own 50 queries; 40 leaves headroom under both (review round 3: ten people due in the same
 * minute with five devices each reached 50 POSTs alone, and with gone subscriptions 134).
 */
export const SUBREQUEST_BUDGET = 40;

/** The most one person's send can cost: claim, a POST and a possible removal per device, a count, a release or delete. */
export function sendCost(subscriptions) {
  return 3 + 2 * subscriptions;
}

/**
 * Runs one tick at [nowMs]. Returns a summary for logs and tests:
 * {due, sent, failed, gone, badTimeZone, pruned}. Never logs endpoints, ids or payloads.
 */
export async function runTick({
  store,
  nowMs,
  vapid,
  subject,
  fetchFn = fetch,
  maxSends = 10,
  budget = SUBREQUEST_BUDGET,
}) {
  const summary = { due: 0, sent: 0, failed: 0, gone: 0, badTimeZone: 0, pruned: false, deferred: 0 };
  let used = 0;
  const utcToday = new Date(nowMs).toISOString().slice(0, 10);
  if (Math.floor((nowMs % 86_400_000) / 60_000) === PRUNE_MINUTE_UTC) {
    await store.prune({ beforeDate: addDays(utcToday, -KEEP_DAYS), staleBeforeMs: nowMs - STALE_DAYS * 86_400_000 });
    used++;
    summary.pruned = true;
  }
  const people = await store.listPeople();
  used++;
  if (people.length === 0) return summary;
  // Local dates are at most a day away from UTC; take a margin either side.
  const history = groupBy(await store.history(addDays(utcToday, -8)), (h) => h.pid);
  const skips = groupBy(await store.skipsFrom(addDays(utcToday, -2)), (s) => s.pid);
  used += 2;

  const due = [];
  for (const person of people) {
    let now;
    try {
      now = localTime(nowMs, person.settings.timeZone);
    } catch {
      summary.badTimeZone++;
      continue;
    }
    const skipsByDate = new Map();
    for (const s of skips.get(person.pid) ?? []) {
      if (!skipsByDate.has(s.date)) skipsByDate.set(s.date, new Set());
      skipsByDate.get(s.date).add(s.slot);
    }
    const message = dueNow(person.settings, {
      now,
      since: person.since,
      history: history.get(person.pid) ?? [],
      skipsByDate,
    });
    if (message) due.push({ pid: person.pid, message });
  }
  summary.due = due.length;
  // Most important first if the tick cannot send them all (CPU limit); the
  // rest go on a later tick inside their window.
  due.sort((a, b) => a.message.priority - b.message.priority || a.message.minute - b.message.minute);
  const batch = due.slice(0, maxSends);
  if (batch.length === 0) return summary;
  const subs = await store.subscriptionsFor(batch.map((d) => d.pid));
  used++;
  const auths = new Map();

  for (const { pid, message } of batch) {
    // Within the subrequest budget, counted per person at the most their send can cost; who does not fit is tried
    // on the next tick inside their window (nothing is claimed for them).
    const cost = sendCost((subs.get(pid) ?? []).length);
    if (used + cost > budget) {
      summary.deferred++;
      continue;
    }
    used += cost;
    if (!(await store.claim(pid, message.date, message.key, nowMs))) continue;
    const progress = { delivered: false };
    try {
      const mine = subs.get(pid) ?? [];
      await sendOne({ store, pid, message, subs: mine, auths, vapid, subject, nowMs, fetchFn, summary, progress });
    } catch (e) {
      // A store call failed after the claim: unless a device already got it, the claim is released (best effort), so
      // the reminder is not lost for the day; a later tick tries again inside its window.
      if (!progress.delivered) await store.release(pid, message.date, message.key).catch(() => {});
      throw e;
    }
  }
  return summary;
}

async function sendOne({ store, pid, message, subs, auths, vapid, subject, nowMs, fetchFn, summary, progress }) {
  const body = utf8(JSON.stringify(payloadFor(message)));
  let delivered = false;
  for (const sub of subs) {
    const origin = new URL(sub.endpoint).origin;
    if (!auths.has(origin)) {
      auths.set(origin, await vapidAuthorization(sub.endpoint, vapid, { subject, nowSeconds: Math.floor(nowMs / 1000) }));
    }
    let status;
    try {
      const encrypted = await encrypt(body, { p256dh: fromB64url(sub.p256dh), auth: fromB64url(sub.auth) });
      const res = await fetchFn(sub.endpoint, {
        method: 'POST',
        headers: {
          Authorization: auths.get(origin),
          'Content-Encoding': 'aes128gcm',
          'Content-Type': 'application/octet-stream',
          TTL: String(TTL_SECONDS),
          Urgency: 'normal',
          // A newer reminder replaces one still waiting on the push service.
          Topic: 'nouri-reminder',
        },
        body: encrypted,
      });
      status = res.status;
    } catch {
      status = 0;
    }
    if (status >= 200 && status < 300) {
      delivered = true;
      progress.delivered = true;
    } else if (status === 404 || status === 410) {
      // The browser unsubscribed or the subscription expired (RFC 8030 section 7.3).
      await store.removeEndpoint(sub.endpoint);
      summary.gone++;
    }
  }
  // No device left: nothing can be sent, so nothing is kept (design doc, "Deletion").
  if (!delivered && (await store.countSubscriptions(pid)) === 0) {
    await store.deletePerson(pid);
    summary.failed++;
    return;
  }
  if (delivered) {
    summary.sent++;
  } else {
    summary.failed++;
    await store.release(pid, message.date, message.key);
  }
}

function groupBy(rows, keyOf) {
  const out = new Map();
  for (const r of rows) {
    const k = keyOf(r);
    if (!out.has(k)) out.set(k, []);
    out.get(k).push(r);
  }
  return out;
}

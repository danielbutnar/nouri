// When the Worker sends a reminder: pure functions over the person's
// settings, the skip signals and what was already sent. They follow 0012
// "Reminders, decided from the evidence" and mirror the app's engine
// (packages/engine/lib/src/reminders.dart); every threshold is a grade C
// design choice from 0012, to be tuned on Nouri's own data.
//
// What the app decides before it sends settings (the Worker never learns
// why): the safety gate's cap of 1 (0003 parts 4 and 5; the app sends
// budget 1), the start weeks' cap of 1, slots paused after 5 ignored
// prompts (sent as a slot's pausedUntil), a pause the person chose (sent as
// pausedUntil, with no reason); during a safety hold or a rise in
// eating-disorder flags the device unsubscribes itself, so the Worker sees
// only what a person turning reminders off sends (design section 8). The
// Worker holds no health data, so it cannot apply those rules itself; it
// can only obey the settings and caps below, which only ever lower what is
// sent.

/** Push time-to-live: a dinner prompt never arrives at breakfast (0012 section 2). */
export const TTL_SECONDS = 2 * 3600;

/** A reminder is sent at most this many minutes after its time (cron lag, a full tick). */
export const SEND_WINDOW_MINUTES = 30;

/** The person's choice, 0..3 non-safety pushes a day (0012 section 1). */
export const MAX_BUDGET = 3;

/** Silence: from day 3 without a log, only the win-back ladder runs (0012 section 3). */
export const SILENCE_DAYS = 3;

/** The default dinner prompt: 19:00 + 30 minutes (0012 section 2). */
export const DEFAULT_DINNER_PROMPT = 19 * 60 + 30;

/** Quiet hours 22:00-07:00 by default (0012 section 1). */
export const DEFAULT_QUIET = { start: 22 * 60, end: 7 * 60 };

/** The step-down "fewer days" weekdays (engine fewerDaysWeekdays): Mon, Wed, Fri, Sun. */
export const FEWER_DAYS_WEEKDAYS = new Set([1, 3, 5, 7]);

/** Priority (lower first): user-scheduled > capture > win-back (0012 section 1). */
export const PRIORITY = { scheduled: 1, capture: 2, winback: 3 };

export const CAPTURE_SLOTS = ['breakfast', 'lunch', 'dinner'];
export const SCHEDULED_IDS = ['review', 'plan', 'shop', 'cue'];
/** Skip signal slots: a meal slot answered, the day counted ("capture"), or "Not today" ("all"). */
export const SKIP_SLOTS = [...CAPTURE_SLOTS, 'capture', 'all'];

// --- dates as YYYY-MM-DD strings, compared as strings.

export function addDays(date, days) {
  const d = new Date(`${date}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() + days);
  return d.toISOString().slice(0, 10);
}

export function daysBetween(from, to) {
  return Math.round((Date.parse(`${to}T00:00:00Z`) - Date.parse(`${from}T00:00:00Z`)) / 86_400_000);
}

/** ISO weekday of [date], 1 = Monday .. 7 = Sunday. */
export function weekdayOf(date) {
  const day = new Date(`${date}T00:00:00Z`).getUTCDay();
  return day === 0 ? 7 : day;
}

const formatters = new Map();

/** The wall clock in [timeZone] at [nowMs]: {date, minute}. Throws on an unknown zone. */
export function localTime(nowMs, timeZone) {
  let f = formatters.get(timeZone);
  if (!f) {
    f = new Intl.DateTimeFormat('en-CA', {
      timeZone,
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      hourCycle: 'h23',
    });
    formatters.set(timeZone, f);
  }
  const p = Object.fromEntries(f.formatToParts(new Date(nowMs)).map((x) => [x.type, x.value]));
  return { date: `${p.year}-${p.month}-${p.day}`, minute: Number(p.hour) * 60 + Number(p.minute) };
}

export function isQuiet(minute, quiet) {
  if (quiet.start === quiet.end) return false;
  return quiet.start < quiet.end
    ? minute >= quiet.start && minute < quiet.end
    : minute >= quiet.start || minute < quiet.end;
}

function isLandmarkEve(date) {
  const next = addDays(date, 1);
  return weekdayOf(next) === 1 || next.endsWith('-01');
}

/** The win-back step on [date] after [silent] days without a log (engine winBackStepOn). */
export function winBackStep(date, silent) {
  if (silent === 3) return 'day3';
  if (silent === 14) return 'day14';
  if (silent === 30) return 'day30';
  if (silent >= 7 && silent < 14 && isLandmarkEve(date)) {
    // Only the first landmark eve on or after day 7.
    for (let s = 7; s < silent; s++) {
      if (isLandmarkEve(addDays(date, s - silent))) return null;
    }
    return 'landmark';
  }
  return null;
}

/**
 * Days without a log on [date]: from the later of the last log the app
 * reported and the day the person subscribed (the engine counts from the
 * start day when nothing is logged yet).
 */
export function daysSilent(settings, since, date) {
  const last = settings.lastLog && settings.lastLog > since ? settings.lastLog : since;
  return Math.max(0, daysBetween(last, date));
}

function message(kind, date, minute, extra) {
  const key = kind === 'capture' ? `capture:${extra.slot}` : kind === 'winback' ? `winback:${extra.step}` : `scheduled:${extra.id}`;
  return { kind, key, date, minute, priority: PRIORITY[kind], ...extra };
}

/**
 * Every message [date] could carry, before the budget: quiet hours, pauses,
 * silence and the step-down rule applied. A message inside quiet hours is
 * dropped, not moved, and takes no budget.
 */
export function candidates(settings, { date, since, skips }) {
  if (settings.budget === 0) return [];
  if (settings.pausedUntil && date < settings.pausedUntil) return [];
  if (skips.has('all')) return [];
  const silent = daysSilent(settings, since, date);
  if (silent >= SILENCE_DAYS) {
    // Capture prompts and user-scheduled ones stop; the ladder runs at the
    // dinner prompt time, with its own off switch, then everything stops.
    if (!settings.winBack) return [];
    const step = winBackStep(date, silent);
    const minute = settings.slots.dinner?.minute ?? DEFAULT_DINNER_PROMPT;
    if (!step || isQuiet(minute, settings.quiet)) return [];
    return [message('winback', date, minute, { step })];
  }
  const weekday = weekdayOf(date);
  const out = [];
  for (const item of settings.scheduled) {
    if (item.weekdays.includes(weekday) && !isQuiet(item.minute, settings.quiet)) {
      out.push(message('scheduled', date, item.minute, { id: item.id }));
    }
  }
  if (!(settings.fewerDays && !FEWER_DAYS_WEEKDAYS.has(weekday))) {
    for (const slot of CAPTURE_SLOTS) {
      const s = settings.slots[slot];
      if (!s) continue;
      if (s.pausedUntil && date < s.pausedUntil) continue;
      if (isQuiet(s.minute, settings.quiet)) continue;
      out.push(message('capture', date, s.minute, { slot }));
    }
  }
  return out;
}

const byRank = (a, b) => a.priority - b.priority || a.minute - b.minute || (a.key < b.key ? -1 : 1);

/**
 * The messages [date] keeps under the budget: candidates ranked by
 * priority (then time), the first [budget] kept, lower ones dropped, not
 * queued (0012 section 1). Messages already sent today always keep their
 * place, so a skip arriving after a send cannot free budget for another.
 */
export function plannedFor(settings, { date, since, skips, sentToday }) {
  const all = candidates(settings, { date, since, skips: new Set() });
  const sent = all.filter((m) => sentToday.has(m.key));
  const rest = all.filter((m) => !sentToday.has(m.key)).sort(byRank);
  const room = Math.max(0, Math.min(settings.budget, MAX_BUDGET) - sentToday.size);
  const kept = rest.slice(0, room);
  return [...sent, ...kept].sort(byRank).map((m) => ({ ...m, sent: sentToday.has(m.key), skipped: isSkipped(m, skips) }));
}

function isSkipped(m, skips) {
  if (skips.has('all')) return true;
  if (m.kind !== 'capture') return false;
  // Each capture prompt is skipped once the day is counted (0012 section 4),
  // and a slot is skipped once the person answered it or logged that meal.
  return skips.has('capture') || skips.has(m.slot);
}

/**
 * What to send to one person at [now] (their wall clock): at most one
 * message, the best-ranked one whose time has come within
 * [SEND_WINDOW_MINUTES], not yet sent and not skipped, inside the daily
 * budget and the weekly ceiling (7 non-safety pushes a week at budget 1,
 * 21 at budget 3: 7 x budget over the last 7 days, 0012 section 4).
 *
 * [history] lists {date, key} sent in at least the last 7 days; [skipsByDate]
 * maps a date to the set of skip slots received for it.
 */
export function dueNow(settings, { now, since, history, skipsByDate }) {
  const { date, minute } = now;
  // A reminder late in its send window (cron lag) never lands in quiet hours.
  if (isQuiet(minute, settings.quiet)) return null;
  const skips = skipsByDate.get(date) ?? new Set();
  const sentToday = new Set(history.filter((h) => h.date === date).map((h) => h.key));
  if (sentToday.size >= Math.min(settings.budget, MAX_BUDGET)) return null;
  const weekStart = addDays(date, -6);
  const sentWeek = history.filter((h) => h.date >= weekStart && h.date <= date).length;
  if (sentWeek >= 7 * Math.min(settings.budget, MAX_BUDGET)) return null;
  for (const m of plannedFor(settings, { date, since, skips, sentToday })) {
    if (m.sent || m.skipped) continue;
    if (m.minute <= minute && minute < m.minute + SEND_WINDOW_MINUTES) {
      const { sent: _sent, skipped: _skipped, ...out } = m;
      return out;
    }
  }
  return null;
}

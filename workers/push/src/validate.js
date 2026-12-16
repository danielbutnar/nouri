// Input checks for the Worker's routes. Unknown keys are refused rather than
// dropped, so nothing but the fields listed in docs/design/push-worker.md
// ("Data held") can ever reach storage: no food, no health, no reasons.
import { fromB64url } from './bytes.js';
import { CAPTURE_SLOTS, DEFAULT_DINNER_PROMPT, DEFAULT_QUIET, MAX_BUDGET, SCHEDULED_IDS, SKIP_SLOTS } from './schedule.js';

export class InputError extends Error {
  constructor(reason) {
    super(reason);
    this.name = 'InputError';
  }
}

const fail = (reason) => {
  throw new InputError(reason);
};

const isObject = (v) => v !== null && typeof v === 'object' && !Array.isArray(v);

function onlyKeys(obj, allowed, where) {
  if (!isObject(obj)) fail(`${where} must be an object`);
  for (const k of Object.keys(obj)) if (!allowed.includes(k)) fail(`${where}.${k} is not allowed`);
}

function minuteOf(v, where) {
  if (!Number.isInteger(v) || v < 0 || v >= 24 * 60) fail(`${where} must be a minute of the day`);
  return v;
}

export function isDate(v) {
  return typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v) && new Date(`${v}T00:00:00Z`).toISOString().startsWith(v);
}

function dateOrNull(v, where) {
  if (v === undefined || v === null) return null;
  if (!isDate(v)) fail(`${where} must be YYYY-MM-DD or null`);
  return v;
}

export function validTimeZone(tz) {
  if (typeof tz !== 'string' || tz.length === 0 || tz.length > 64) return false;
  try {
    new Intl.DateTimeFormat('en', { timeZone: tz });
    return true;
  } catch {
    return false;
  }
}

/** The default settings: 1 a day, the dinner prompt at 19:30, quiet 22:00-07:00 (0012). */
export function defaultSettings(timeZone) {
  return {
    timeZone,
    budget: 1,
    slots: { dinner: { minute: DEFAULT_DINNER_PROMPT, pausedUntil: null } },
    scheduled: [],
    quiet: { ...DEFAULT_QUIET },
    pausedUntil: null,
    winBack: true,
    fewerDays: false,
    lastLog: null,
  };
}

/** Checks and normalises reminder settings sent by the app. */
export function parseSettings(input) {
  onlyKeys(
    input,
    ['timeZone', 'budget', 'slots', 'scheduled', 'quiet', 'pausedUntil', 'winBack', 'fewerDays', 'lastLog'],
    'settings',
  );
  if (!validTimeZone(input.timeZone)) fail('settings.timeZone must be an IANA time zone');
  if (!Number.isInteger(input.budget) || input.budget < 0 || input.budget > MAX_BUDGET) {
    fail(`settings.budget must be 0..${MAX_BUDGET}`);
  }
  const slots = {};
  onlyKeys(input.slots ?? {}, CAPTURE_SLOTS, 'settings.slots');
  for (const [slot, value] of Object.entries(input.slots ?? {})) {
    onlyKeys(value, ['minute', 'pausedUntil'], `settings.slots.${slot}`);
    slots[slot] = {
      minute: minuteOf(value.minute, `settings.slots.${slot}.minute`),
      pausedUntil: dateOrNull(value.pausedUntil, `settings.slots.${slot}.pausedUntil`),
    };
  }
  const scheduledIn = input.scheduled ?? [];
  if (!Array.isArray(scheduledIn) || scheduledIn.length > SCHEDULED_IDS.length) fail('settings.scheduled must be a short list');
  const seen = new Set();
  const scheduled = scheduledIn.map((item, i) => {
    onlyKeys(item, ['id', 'weekdays', 'minute'], `settings.scheduled[${i}]`);
    if (!SCHEDULED_IDS.includes(item.id) || seen.has(item.id)) fail(`settings.scheduled[${i}].id is not allowed`);
    seen.add(item.id);
    const days = item.weekdays;
    if (!Array.isArray(days) || days.length === 0 || days.length > 7 || new Set(days).size !== days.length) {
      fail(`settings.scheduled[${i}].weekdays must be distinct days 1..7`);
    }
    if (!days.every((d) => Number.isInteger(d) && d >= 1 && d <= 7)) fail(`settings.scheduled[${i}].weekdays must be 1..7`);
    return { id: item.id, weekdays: [...days].sort(), minute: minuteOf(item.minute, `settings.scheduled[${i}].minute`) };
  });
  const quietIn = input.quiet ?? DEFAULT_QUIET;
  onlyKeys(quietIn, ['start', 'end'], 'settings.quiet');
  const quiet = { start: minuteOf(quietIn.start, 'settings.quiet.start'), end: minuteOf(quietIn.end, 'settings.quiet.end') };
  for (const k of ['winBack', 'fewerDays']) {
    if (input[k] !== undefined && typeof input[k] !== 'boolean') fail(`settings.${k} must be true or false`);
  }
  return {
    timeZone: input.timeZone,
    budget: input.budget,
    slots,
    scheduled,
    quiet,
    pausedUntil: dateOrNull(input.pausedUntil, 'settings.pausedUntil'),
    winBack: input.winBack ?? true,
    fewerDays: input.fewerDays ?? false,
    lastLog: dateOrNull(input.lastLog, 'settings.lastLog'),
  };
}

/** Default push service hosts (suffix match). The Worker POSTs only to these. */
export const DEFAULT_PUSH_HOSTS = [
  'fcm.googleapis.com',
  'updates.push.services.mozilla.com',
  'push.apple.com',
  'notify.windows.com',
];

/** Checks a PushSubscription's JSON ({endpoint, keys: {p256dh, auth}}). */
export function parseSubscription(input, pushHosts = DEFAULT_PUSH_HOSTS) {
  onlyKeys(input, ['endpoint', 'keys', 'expirationTime'], 'subscription');
  const endpoint = input.endpoint;
  if (typeof endpoint !== 'string' || endpoint.length > 1024) fail('subscription.endpoint is not allowed');
  let url;
  try {
    url = new URL(endpoint);
  } catch {
    fail('subscription.endpoint is not a URL');
  }
  if (url.protocol !== 'https:' || url.username || url.password || url.port) fail('subscription.endpoint is not allowed');
  const host = url.hostname.toLowerCase();
  if (!pushHosts.some((h) => host === h || host.endsWith(`.${h}`))) fail('subscription.endpoint is not a known push service');
  onlyKeys(input.keys, ['p256dh', 'auth'], 'subscription.keys');
  let p256dh;
  let auth;
  try {
    p256dh = fromB64url(input.keys.p256dh);
    auth = fromB64url(input.keys.auth);
  } catch {
    fail('subscription.keys must be base64url');
  }
  if (p256dh.length !== 65 || p256dh[0] !== 4) fail('subscription.keys.p256dh must be a P-256 public key');
  if (auth.length !== 16) fail('subscription.keys.auth must be 16 bytes');
  return { endpoint, p256dh: input.keys.p256dh, auth: input.keys.auth };
}

/** Checks a skip signal: {date, slot}. */
export function parseSkip(input) {
  onlyKeys(input, ['date', 'slot'], 'skip');
  if (!isDate(input.date)) fail('skip.date must be YYYY-MM-DD');
  if (!SKIP_SLOTS.includes(input.slot)) fail(`skip.slot must be one of ${SKIP_SLOTS.join(', ')}`);
  return { date: input.date, slot: input.slot };
}

// The Worker end to end: HTTP routes with real RS256 tokens, then cron ticks
// that encrypt real Web Push messages to a fake push service which decrypts
// them with the subscriber's keys.
import assert from 'node:assert/strict';
import { before, beforeEach, test } from 'node:test';

import { pseudonym } from '../src/auth.js';
import { b64url, utf8 } from '../src/bytes.js';
import { createWorker } from '../src/index.js';
import { STALE_DAYS, SUBREQUEST_BUDGET } from '../src/sender.js';
import { D1Store, MemoryStore } from '../src/store.js';
import { defaultSettings } from '../src/validate.js';
import {
  PROJECT,
  certCacheFor,
  claimsFor,
  fakePushService,
  makeCert,
  makeSubscriber,
  makeVapidConfig,
  signToken,
  sqliteD1,
  verifyVapid,
} from './helpers.js';

const ORIGIN = 'https://danielbutnar.github.io';
const SALT = 'test-salt-0123456789abcdef';
// 19:30 in Bucharest on Wednesday 16 Dec 2026.
const DINNER = Date.parse('2026-12-16T17:30:00Z');

let cert;
let vapidCfg;
before(async () => {
  cert = makeCert();
  vapidCfg = await makeVapidConfig();
});

let clock;
let store;
let worker;
let push;
let subscribers;
let env;

function setup(storeImpl = new MemoryStore()) {
  clock = { now: Date.parse('2026-12-16T10:00:00Z') };
  store = storeImpl;
  subscribers = [];
  push = { status: () => 201 };
  const service = fakePushService(subscribers, (url) => push.status(url));
  push.received = service.received;
  worker = createWorker({
    storeFor: () => store,
    certs: certCacheFor({ kid1: cert.cert }),
    now: () => clock.now,
    fetchFn: service.fetchFn,
  });
  env = {
    PROJECT_ID: PROJECT,
    ALLOWED_ORIGINS: ORIGIN,
    VAPID_PUBLIC_KEY: vapidCfg.publicKey,
    VAPID_PRIVATE_KEY: vapidCfg.privateKey,
    VAPID_SUBJECT: 'mailto:push@example.invalid',
    PSEUDONYM_SALT: SALT,
    ALLOW_EMULATOR_TOKENS: 'false',
  };
}
beforeEach(() => setup());

const token = (uid = 'uid-a', patch = {}) => signToken({ ...claimsFor(uid, clock.now), ...patch }, { key: cert.key });

async function call(path, body, { auth = token(), origin = ORIGIN, method = 'POST', raw } = {}) {
  const headers = { 'Content-Type': 'application/json', Origin: origin };
  if (auth) headers.Authorization = `Bearer ${auth}`;
  const res = await worker.fetch(
    new Request(`https://push.example.invalid${path}`, {
      method,
      headers,
      body: method === 'POST' ? (raw ?? JSON.stringify(body)) : undefined,
    }),
    env,
  );
  const text = await res.text();
  return { status: res.status, body: text ? JSON.parse(text) : null, headers: res.headers };
}

async function subscribe(uid = 'uid-a', endpoint = undefined, settings = defaultSettings('Europe/Bucharest')) {
  const sub = await makeSubscriber(endpoint);
  subscribers.push(sub);
  const res = await call('/push/subscribe', { subscription: sub.json, settings }, { auth: token(uid) });
  assert.equal(res.status, 200, JSON.stringify(res.body));
  return sub;
}

const tick = (atMs) => worker.scheduled({ scheduledTime: atMs }, env, {});

test('every route refuses a missing, forged, expired or wrong-project token with 401', async () => {
  for (const path of ['/push/subscribe', '/push/settings', '/push/skip', '/push/unsubscribe']) {
    assert.equal((await call(path, {}, { auth: null })).status, 401);
    assert.equal((await call(path, {}, { auth: 'not.a.token' })).status, 401);
    assert.equal((await call(path, {}, { auth: token('u', { exp: Math.floor(clock.now / 1000) - 1 }) })).status, 401);
    assert.equal((await call(path, {}, { auth: token('u', { aud: 'nouri-other' }) })).status, 401);
    const none = `${b64url(utf8('{"alg":"none"}'))}.${b64url(utf8(JSON.stringify(claimsFor('u', clock.now))))}.`;
    assert.equal((await call(path, {}, { auth: none })).status, 401, 'emulator tokens are off by default');
  }
  assert.equal((await store.listPeople()).length, 0);
});

test('emulator tokens work with the dev flag on a demo project', async () => {
  env.ALLOW_EMULATOR_TOKENS = 'true';
  const none = `${b64url(utf8('{"alg":"none","typ":"JWT"}'))}.${b64url(utf8(JSON.stringify(claimsFor('emu', clock.now))))}.`;
  const sub = await makeSubscriber();
  const res = await call('/push/subscribe', { subscription: sub.json, settings: defaultSettings('UTC') }, { auth: none });
  assert.equal(res.status, 200);
});

test('CORS: allowed origin echoed, preflight answered, others get no CORS headers', async () => {
  const pre = await worker.fetch(
    new Request('https://push.example.invalid/push/skip', { method: 'OPTIONS', headers: { Origin: ORIGIN } }),
    env,
  );
  assert.equal(pre.status, 204);
  assert.equal(pre.headers.get('Access-Control-Allow-Origin'), ORIGIN);
  assert.match(pre.headers.get('Access-Control-Allow-Headers'), /Authorization/);
  const bad = await call('/push/skip', {}, { origin: 'https://evil.example' });
  assert.equal(bad.headers.get('Access-Control-Allow-Origin'), null);
  assert.equal((await call('/push/skip', {}, { method: 'GET' })).status, 405);
  assert.equal((await call('/other', {})).status, 404);
  assert.equal((await call('/push/nope', {})).status, 404);
});

test('subscribe stores a pseudonym, never the uid, and only the allowed fields', async () => {
  await subscribe('uid-a');
  const pid = await pseudonym('uid-a', SALT);
  const dump = await store.dump(pid);
  assert.ok(dump.person);
  assert.equal(dump.subs.length, 1);
  assert.ok(!JSON.stringify([...store.people.values(), ...store.subs.values()]).includes('uid-a'));
  assert.deepEqual(Object.keys(dump.person.settings).sort(), [
    'budget',
    'fewerDays',
    'lastLog',
    'pausedUntil',
    'quiet',
    'scheduled',
    'slots',
    'timeZone',
    'winBack',
  ]);
});

test('anything beyond the listed fields is refused (no food or health can reach storage)', async () => {
  const sub = await makeSubscriber();
  const s = defaultSettings('Europe/Bucharest');
  const cases = [
    { subscription: sub.json, settings: { ...s, reason: 'eating disorder gate' } },
    { subscription: sub.json, settings: { ...s, slots: { dinner: { minute: 1170, food: 'pizza' } } } },
    { subscription: sub.json, settings: s, profile: { weight: 80 } },
    { subscription: { ...sub.json, note: 'x' }, settings: s },
    { subscription: sub.json, settings: { ...s, budget: 4 } },
    { subscription: sub.json, settings: { ...s, timeZone: 'Mars/Base' } },
    { subscription: { ...sub.json, endpoint: 'https://attacker.example/collect' }, settings: s },
    { subscription: { ...sub.json, endpoint: 'http://fcm.googleapis.com/fcm/send/x' }, settings: s },
    { subscription: { ...sub.json, endpoint: 'https://fcm.googleapis.com.evil.example/x' }, settings: s },
    { subscription: { ...sub.json, keys: { ...sub.json.keys, auth: 'AAAA' } }, settings: s },
  ];
  for (const body of cases) {
    const res = await call('/push/subscribe', body);
    assert.equal(res.status, 400, JSON.stringify(body).slice(0, 120));
  }
  assert.equal((await call('/push/subscribe', null, { raw: '{' })).status, 400);
  assert.equal((await call('/push/subscribe', null, { raw: JSON.stringify({ x: 'y'.repeat(9000) }) })).status, 413);
  assert.equal((await store.listPeople()).length, 0);
  const pid = await pseudonym('uid-a', SALT);
  await subscribe('uid-a');
  assert.equal((await call('/push/skip', { date: '2026-12-16', slot: 'capture', meal: 'soup' })).status, 400);
  assert.equal((await call('/push/skip', { date: '2026-12-16', slot: 'snack' })).status, 400);
  assert.equal((await call('/push/skip', { date: '2026-12-10', slot: 'capture' })).status, 400, 'only around today');
  assert.equal((await store.dump(pid)).skips.length, 0);
});

test('settings and skip need a subscription first', async () => {
  assert.equal((await call('/push/settings', { settings: defaultSettings('UTC') })).status, 404);
  assert.equal((await call('/push/skip', { date: '2026-12-16', slot: 'all' })).status, 404);
});

test('a due reminder is encrypted, VAPID-signed, sent with a 2-hour TTL and says only the generic text', async () => {
  const sub = await subscribe();
  assert.deepEqual((await tick(DINNER - 60_000)).sent, 0);
  const summary = await tick(DINNER);
  assert.equal(summary.sent, 1);
  assert.equal(push.received.length, 1);
  const got = push.received[0];
  assert.equal(got.url, sub.json.endpoint);
  assert.equal(got.headers.TTL, '7200');
  assert.equal(got.headers['Content-Encoding'], 'aes128gcm');
  assert.equal(got.headers.Topic, 'nouri-reminder');
  const vapid = await verifyVapid(got.headers.Authorization, vapidCfg.verifyKey);
  assert.equal(vapid.claims.aud, 'https://fcm.googleapis.com');
  assert.deepEqual(got.payload, {
    v: 1,
    kind: 'capture',
    key: 'capture:dinner',
    date: '2026-12-16',
    slot: 'dinner',
    title: 'Nouri',
    body: '10-second check-in?',
    tag: 'nouri-reminder',
  });
  // Next minute: already sent, nothing more today at budget 1.
  assert.equal((await tick(DINNER + 60_000)).sent, 0);
  assert.equal(push.received.length, 1);
});

test('one reminder reaches all of the person’s devices and counts once', async () => {
  await subscribe('uid-a', 'https://fcm.googleapis.com/fcm/send/phone');
  await subscribe('uid-a', 'https://web.push.apple.com/iphone');
  const summary = await tick(DINNER);
  assert.equal(summary.sent, 1);
  assert.deepEqual(push.received.map((r) => new URL(r.url).host).sort(), ['fcm.googleapis.com', 'web.push.apple.com']);
  const audiences = await Promise.all(
    push.received.map(async (r) => (await verifyVapid(r.headers.Authorization, vapidCfg.verifyKey)).claims.aud),
  );
  assert.deepEqual(audiences.sort(), ['https://fcm.googleapis.com', 'https://web.push.apple.com']);
});

test('a skip signal stops the prompt: the day counted', async () => {
  await subscribe();
  assert.equal((await call('/push/skip', { date: '2026-12-16', slot: 'capture' })).status, 200);
  assert.equal((await tick(DINNER)).sent, 0);
  assert.equal(push.received.length, 0);
});

test('settings changes take effect: a new time, budget 0, a pause', async () => {
  await subscribe();
  const s = defaultSettings('Europe/Bucharest');
  await call('/push/settings', { settings: { ...s, slots: { dinner: { minute: 20 * 60 } } } });
  assert.equal((await tick(DINNER)).sent, 0);
  assert.equal((await tick(DINNER + 30 * 60_000)).sent, 1);
  await call('/push/settings', { settings: { ...s, budget: 0 } });
  assert.equal((await tick(DINNER + 24 * 3600_000)).sent, 0);
  await call('/push/settings', { settings: { ...s, pausedUntil: '2026-12-20' } });
  assert.equal((await tick(DINNER + 24 * 3600_000)).sent, 0);
});

test('a gone subscription (410) is deleted; with no device left the person is deleted', async () => {
  const sub = await subscribe();
  push.status = () => 410;
  const summary = await tick(DINNER);
  assert.equal(summary.gone, 1);
  const pid = await pseudonym('uid-a', SALT);
  assert.deepEqual(await store.dump(pid), { person: null, subs: [], skips: [], sent: [] });
  assert.ok(sub);
});

test('a transient failure is retried on the next tick inside the window, then dropped', async () => {
  await subscribe();
  push.status = () => 503;
  assert.equal((await tick(DINNER)).failed, 1);
  push.status = () => 201;
  assert.equal((await tick(DINNER + 60_000)).sent, 1);
  // A failure that lasts past the window is dropped, not queued.
  setup();
  await subscribe();
  push.status = () => 500;
  for (let m = 0; m < 30; m++) await tick(DINNER + m * 60_000);
  push.status = () => 201;
  assert.equal((await tick(DINNER + 30 * 60_000)).sent, 0);
  assert.equal((await tick(DINNER + 2 * 3600_000)).sent, 0);
});

test('review round 1: a device in a hold takes itself off; another device\'s refresh cannot reach it', async () => {
  // Phone A is in the emergency hold (0003): the app takes A's subscription off (push_client.dart refresh, held),
  // exactly what turning reminders off on A sends. Phone B (same person, no hold: the hold is device-bound) does its
  // daily settings refresh. The dinner prompt reaches B only, never A.
  const a = await subscribe('uid-a', 'https://fcm.googleapis.com/fcm/send/held');
  await subscribe('uid-a', 'https://web.push.apple.com/other');
  assert.equal((await call('/push/unsubscribe', { endpoint: a.json.endpoint })).status, 200);
  const settings = { ...defaultSettings('Europe/Bucharest'), pausedUntil: null };
  assert.equal((await call('/push/settings', { settings })).status, 200);
  await tick(DINNER);
  assert.deepEqual(push.received.map((r) => new URL(r.url).host), ['web.push.apple.com']);
});

test('unsubscribe one device keeps the other; the last device deletes everything', async () => {
  const a = await subscribe('uid-a', 'https://fcm.googleapis.com/fcm/send/one');
  const b = await subscribe('uid-a', 'https://fcm.googleapis.com/fcm/send/two');
  await call('/push/skip', { date: '2026-12-16', slot: 'all' });
  const pid = await pseudonym('uid-a', SALT);
  let res = await call('/push/unsubscribe', { endpoint: a.json.endpoint });
  assert.deepEqual(res.body, { ok: true, deleted: 'subscription' });
  assert.equal((await store.dump(pid)).subs.length, 1);
  res = await call('/push/unsubscribe', { endpoint: b.json.endpoint });
  assert.deepEqual(res.body, { ok: true, deleted: 'everything' });
  assert.deepEqual(await store.dump(pid), { person: null, subs: [], skips: [], sent: [] });
});

test('review round 2: off and on again the same day (or a hold and its end) sends nothing more that day', async () => {
  const sub = await subscribe('uid-a', 'https://fcm.googleapis.com/fcm/send/one');
  assert.equal((await tick(DINNER)).sent, 1);
  const pid = await pseudonym('uid-a', SALT);
  const res = await call('/push/unsubscribe', { endpoint: sub.json.endpoint });
  assert.deepEqual(res.body, { ok: true, deleted: 'everything' });
  // Nothing about the person is kept but the log of what was already sent (pid, date, key), until it ages out
  // with everyone's (KEEP_DAYS): without it a budget of 1 sent the same dinner prompt twice.
  const left = await store.dump(pid);
  assert.equal(left.person, null);
  assert.deepEqual(left.subs, []);
  assert.deepEqual(left.skips, []);
  assert.equal(left.sent.length, 1);
  await subscribe('uid-a', 'https://fcm.googleapis.com/fcm/send/one');
  for (let m = 10; m <= 60; m += 10) assert.equal((await tick(DINNER + m * 60_000)).sent, 0);
  // Account deletion still removes every row, the log too.
  await call('/push/unsubscribe', { everything: true });
  assert.deepEqual(await store.dump(pid), { person: null, subs: [], skips: [], sent: [] });
});

test('account deletion: unsubscribe everything removes all rows; another person is untouched', async () => {
  await subscribe('uid-a', 'https://fcm.googleapis.com/fcm/send/a1');
  await subscribe('uid-a', 'https://fcm.googleapis.com/fcm/send/a2');
  await subscribe('uid-b', 'https://fcm.googleapis.com/fcm/send/b1');
  await tick(DINNER);
  await call('/push/skip', { date: '2026-12-16', slot: 'capture' });
  const res = await call('/push/unsubscribe', { everything: true });
  assert.deepEqual(res.body, { ok: true, deleted: 'everything' });
  assert.deepEqual(await store.dump(await pseudonym('uid-a', SALT)), { person: null, subs: [], skips: [], sent: [] });
  const b = await store.dump(await pseudonym('uid-b', SALT));
  assert.equal(b.subs.length, 1);
  assert.equal(b.sent.length, 1);
});

test('a person cannot unsubscribe someone else’s device', async () => {
  const a = await subscribe('uid-a');
  await subscribe('uid-b', 'https://fcm.googleapis.com/fcm/send/b');
  await call('/push/unsubscribe', { endpoint: a.json.endpoint }, { auth: token('uid-b') });
  assert.equal((await store.dump(await pseudonym('uid-a', SALT))).subs.length, 1);
});

test('people not seen for 60 days are pruned by the daily tick', async () => {
  await subscribe();
  const pid = await pseudonym('uid-a', SALT);
  const prune = Date.parse('2026-12-17T03:17:00Z') + STALE_DAYS * 86_400_000;
  const summary = await tick(prune);
  assert.equal(summary.pruned, true);
  assert.equal(await store.getPerson(pid), null);
});

test('a skip for a meal ends a silence: the win-back gives way to capture prompts', async () => {
  // Subscribed on 12 Dec, nothing logged: on the 15th (day 3) win-back runs.
  clock.now = Date.parse('2026-12-12T10:00:00Z');
  await subscribe();
  const day15 = Date.parse('2026-12-15T17:30:00Z');
  await tick(day15);
  assert.equal(push.received.at(-1).payload.key, 'winback:day3');
  clock.now = Date.parse('2026-12-16T09:00:00Z');
  await call('/push/skip', { date: '2026-12-16', slot: 'breakfast' });
  await tick(DINNER);
  assert.equal(push.received.at(-1).payload.key, 'capture:dinner');
});

test('the whole flow also runs on the D1 store (node:sqlite stand-in)', async () => {
  setup(new D1Store(sqliteD1()));
  await subscribe('uid-a', 'https://fcm.googleapis.com/fcm/send/d1');
  assert.equal((await tick(DINNER)).sent, 1);
  assert.equal((await tick(DINNER + 60_000)).sent, 0);
  await call('/push/unsubscribe', { everything: true });
  assert.deepEqual(await store.dump(await pseudonym('uid-a', SALT)), { person: null, subs: [], skips: [], sent: [] });
});

test('a tick sends at most MAX_SENDS_PER_TICK; the rest go on later ticks', async () => {
  env.MAX_SENDS_PER_TICK = '2';
  for (let i = 0; i < 5; i++) await subscribe(`uid-${i}`, `https://fcm.googleapis.com/fcm/send/n${i}`);
  assert.equal((await tick(DINNER)).sent, 2);
  assert.equal((await tick(DINNER + 60_000)).sent, 2);
  assert.equal((await tick(DINNER + 120_000)).sent, 1);
  assert.equal(push.received.length, 5);
});

test('review: a skip racing a settings update keeps the new settings (no lost update)', async () => {
  // Interleave: the skip reads the person, then the settings update lands,
  // then the skip writes. Before the fix the skip wrote back the old settings.
  setup(new MemoryStore());
  await subscribe('uid-a');
  const inner = store;
  let gate;
  const paused = new Promise((r) => (gate = r));
  let first = true;
  store = Object.create(inner);
  store.getPerson = async (pid) => {
    const p = await inner.getPerson(pid);
    if (first) {
      first = false;
      await paused;
    }
    return p;
  };
  const skipping = call('/push/skip', { date: '2026-12-16', slot: 'capture' });
  await new Promise((r) => setImmediate(r));
  const changed = { ...defaultSettings('Europe/Bucharest'), budget: 0 };
  assert.equal((await call('/push/settings', { settings: changed })).status, 200);
  gate();
  assert.equal((await skipping).status, 200);
  const person = await inner.getPerson(await pseudonym('uid-a', SALT));
  assert.equal(person.settings.budget, 0, 'the person turned reminders off; the skip must not undo it');
  assert.equal(person.settings.lastLog, '2026-12-16');
});

test('review: a settings refresh with an older lastLog does not start the win-back ladder', async () => {
  setup(new D1Store(sqliteD1()));
  const sub = await subscribe('uid-a', undefined, { ...defaultSettings('Europe/Bucharest'), lastLog: '2026-12-16' });
  // Three days later a second, unsynced device opens with an old lastLog,
  // but the person logged on 18 Dec (skip from the first device).
  clock.now = Date.parse('2026-12-18T10:00:00Z');
  assert.equal((await call('/push/skip', { date: '2026-12-18', slot: 'capture' })).status, 200);
  clock.now = Date.parse('2026-12-19T10:00:00Z');
  const stale = { ...defaultSettings('Europe/Bucharest'), lastLog: '2026-12-15' };
  assert.equal((await call('/push/settings', { settings: stale })).status, 200);
  const summary = await tick(Date.parse('2026-12-19T17:30:00Z'));
  assert.equal(summary.sent, 1);
  assert.equal(push.received.at(-1).url, sub.json.endpoint);
  assert.equal(push.received.at(-1).payload.kind, 'capture', 'not a win-back: the person logged yesterday');
});

test('review: a browser re-subscribed by another account leaves nothing of the first person', async () => {
  setup(new D1Store(sqliteD1()));
  const endpoint = 'https://fcm.googleapis.com/fcm/send/shared-device';
  await subscribe('uid-a', endpoint);
  assert.equal((await call('/push/skip', { date: '2026-12-16', slot: 'all' }, { auth: token('uid-a') })).status, 200);
  await subscribe('uid-b', endpoint);
  const a = await store.dump(await pseudonym('uid-a', SALT));
  assert.deepEqual(a, { person: null, subs: [], skips: [], sent: [] });
  const b = await store.dump(await pseudonym('uid-b', SALT));
  assert.equal(b.subs.length, 1);
  // A person who still has another device keeps it.
  await subscribe('uid-c', 'https://fcm.googleapis.com/fcm/send/c1');
  await subscribe('uid-c', 'https://fcm.googleapis.com/fcm/send/c2');
  await subscribe('uid-b', 'https://fcm.googleapis.com/fcm/send/c2');
  assert.equal((await store.dump(await pseudonym('uid-c', SALT))).subs.length, 1);
});

test('review: overlapping ticks send a reminder once (the claim in the sent log)', async () => {
  setup(new D1Store(sqliteD1()));
  await subscribe();
  const [a, b] = await Promise.all([tick(DINNER), tick(DINNER + 1000)]);
  assert.equal(a.sent + b.sent, 1);
  assert.equal(push.received.length, 1);
});

test('review: a 404 from the push service removes the device like a 410', async () => {
  await subscribe('uid-a', 'https://fcm.googleapis.com/fcm/send/one');
  const keep = await subscribe('uid-a', 'https://fcm.googleapis.com/fcm/send/two');
  push.status = (url) => (url === keep.json.endpoint ? 201 : 404);
  const summary = await tick(DINNER);
  assert.equal(summary.gone, 1);
  assert.equal(summary.sent, 1);
  const dump = await store.dump(await pseudonym('uid-a', SALT));
  assert.deepEqual(dump.subs.map((s) => s.endpoint), [keep.json.endpoint]);
});

test('review: settings and unsubscribe refuse unknown top-level fields', async () => {
  const sub = await subscribe();
  const s = defaultSettings('Europe/Bucharest');
  assert.equal((await call('/push/settings', { settings: s, mood: 'low' })).status, 400);
  assert.equal((await call('/push/unsubscribe', { endpoint: sub.json.endpoint, note: 'x' })).status, 400);
  assert.equal((await call('/push/unsubscribe', { everything: true, endpoint: sub.json.endpoint })).status, 400);
  const person = await store.getPerson(await pseudonym('uid-a', SALT));
  assert.ok(person && !JSON.stringify(person).includes('low'));
});

/** Counts the store calls a tick makes (each is one D1 subrequest at most; a D1 batch is one call). */
function countingStore(inner) {
  const counter = { calls: 0 };
  const proxy = new Proxy(inner, {
    get(target, prop) {
      const v = target[prop];
      if (typeof v !== 'function') return v;
      return (...args) => {
        counter.calls++;
        return v.apply(target, args);
      };
    },
  });
  return { proxy, counter };
}

test('review round 3: one tick stays within the subrequest budget; who does not fit is sent on the next tick', async () => {
  // Ten people due at the same default dinner time, five devices each (the probe: 50 POSTs alone, 134 with gone ones).
  for (let i = 0; i < 10; i++) {
    for (let d = 0; d < 5; d++) await subscribe(`uid-${i}`, `https://fcm.googleapis.com/fcm/send/p${i}d${d}`);
  }
  for (const gone of [false, true]) {
    if (gone) {
      setup(new MemoryStore());
      for (let i = 0; i < 10; i++) {
        for (let d = 0; d < 5; d++) await subscribe(`uid-${i}`, `https://fcm.googleapis.com/fcm/send/p${i}d${d}`);
      }
      push.status = (url) => (url.endsWith('d4') ? 410 : 201);
    }
    const { proxy, counter } = countingStore(store);
    store = proxy;
    const before = push.received.length;
    const summary = await tick(DINNER);
    const fetches = push.received.length - before;
    assert.ok(counter.calls + fetches <= SUBREQUEST_BUDGET, `gone=${gone}: ${counter.calls} + ${fetches}`);
    assert.ok(summary.deferred > 0, JSON.stringify(summary));
    assert.equal(summary.sent + summary.deferred, 10, JSON.stringify(summary));
    // The deferred ones go out on the next ticks inside their window, each tick within the budget again.
    let sent = summary.sent;
    for (let m = 1; m <= 5 && sent < 10; m++) {
      counter.calls = 0;
      const start = push.received.length;
      const next = await tick(DINNER + m * 60_000);
      assert.ok(counter.calls + (push.received.length - start) <= SUBREQUEST_BUDGET);
      sent += next.sent;
    }
    assert.equal(sent, 10, `gone=${gone}`);
  }
});

test('review round 3: a store error after the claim releases it, so the reminder is not lost for the day', async () => {
  await subscribe('uid-a', 'https://fcm.googleapis.com/fcm/send/one');
  push.status = () => 500;
  const real = store;
  store = new Proxy(real, {
    get(target, prop) {
      if (prop === 'countSubscriptions') return async () => { throw new Error('D1 limit'); };
      const v = target[prop];
      return typeof v === 'function' ? v.bind(target) : v;
    },
  });
  await assert.rejects(tick(DINNER), /D1 limit/);
  store = real;
  push.status = () => 201;
  assert.equal((await tick(DINNER + 60_000)).sent, 1, 'released, so sent on the next tick');
});


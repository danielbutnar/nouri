// The app's side of the contract (docs/design/push-worker.md section 11,
// phase 5 slice F4):
// 1. every settings object the app builds (fixtures/app-settings.json,
//    written and checked by app/test/platform/push/push_settings_test.dart)
//    passes this Worker's parser unchanged;
// 2. the app's push service worker (app/web/push-sw.js) shows the reminder a
//    real Worker tick sends: the Worker encrypts it, a fake push service
//    decrypts it with the subscriber's keys, and the plaintext goes to the
//    service worker's 'push' handler as the browser would hand it over;
// 3. its 'notificationclick' handler focuses an open Nouri window (or opens
//    one) and passes the tap on, and "Later" sends nothing.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { before, test } from 'node:test';
import vm from 'node:vm';

import { createWorker } from '../src/index.js';
import { MemoryStore } from '../src/store.js';
import { parseSettings } from '../src/validate.js';
import { PROJECT, certCacheFor, claimsFor, fakePushService, here, makeCert, makeSubscriber, makeVapidConfig, signToken } from './helpers.js';

const swPath = path.resolve(here, '../../../app/web/push-sw.js');
const SCOPE = 'https://danielbutnar.github.io/nouri/push-sw/';

/** A value from the service worker's realm as a plain object of this one (vm contexts have their own Object). */
const plain = (v) => (v === undefined ? v : JSON.parse(JSON.stringify(v)));

/** Loads push-sw.js as a browser would, into a fake service worker global. */
function loadServiceWorker({ maxActions = 2, windows = [] } = {}) {
  const listeners = {};
  const shown = [];
  const opened = [];
  const self = {
    addEventListener: (type, fn) => (listeners[type] = fn),
    registration: { scope: SCOPE, showNotification: async (title, options) => shown.push({ title, options: plain(options) }) },
    clients: {
      matchAll: async (query) => {
        assert.deepEqual(plain(query), { type: 'window', includeUncontrolled: true });
        return windows;
      },
      openWindow: async (url) => opened.push(url),
    },
  };
  const module = { exports: {} };
  const context = vm.createContext({ self, module, URL, URLSearchParams, Notification: { maxActions } });
  vm.runInContext(readFileSync(swPath, 'utf8'), context, { filename: swPath });
  const fire = async (type, event) => {
    let work;
    listeners[type]({ ...event, waitUntil: (p) => (work = p) });
    await work;
  };
  return { listeners, shown, opened, fire, exports: module.exports };
}

const pushEvent = (json) => ({ data: { json: () => (typeof json === 'string' ? JSON.parse(json) : json) } });

test('every settings object the app sends passes the Worker parser unchanged', () => {
  const cases = JSON.parse(readFileSync(path.join(here, 'fixtures/app-settings.json'), 'utf8'));
  assert.ok(Object.keys(cases).length >= 5);
  for (const [name, settings] of Object.entries(cases)) {
    assert.deepEqual(parseSettings(settings), settings, name);
  }
});

test('the service worker handles only push and notificationclick: no fetch, no cache', () => {
  const sw = loadServiceWorker();
  assert.deepEqual(plain(Object.keys(sw.listeners).sort()), ['notificationclick', 'push']);
  const source = readFileSync(swPath, 'utf8');
  assert.doesNotMatch(source, /caches\.|addEventListener\('fetch'|skipWaiting|clients\.claim/);
});

let cert;
let vapid;
before(async () => {
  cert = makeCert();
  vapid = await makeVapidConfig();
});

test('a reminder sent by a real Worker tick shows as a notification', async () => {
  const store = new MemoryStore();
  const subscriber = await makeSubscriber();
  const service = fakePushService([subscriber]);
  // 19:30 in Bucharest on Wednesday 16 Dec 2026: the default dinner prompt.
  const dinner = Date.parse('2026-12-16T17:30:00Z');
  let now = Date.parse('2026-12-16T10:00:00Z');
  const worker = createWorker({ storeFor: () => store, certs: certCacheFor({ kid1: cert.cert }), now: () => now, fetchFn: service.fetchFn });
  const env = {
    PROJECT_ID: PROJECT,
    ALLOWED_ORIGINS: 'https://danielbutnar.github.io',
    VAPID_PUBLIC_KEY: vapid.publicKey,
    VAPID_PRIVATE_KEY: vapid.privateKey,
    VAPID_SUBJECT: 'mailto:push@example.invalid',
    PSEUDONYM_SALT: 'test-salt-0123456789abcdef',
  };
  const settings = JSON.parse(readFileSync(path.join(here, 'fixtures/app-settings.json'), 'utf8')).default;
  const res = await worker.fetch(
    new Request('https://push.example.invalid/push/subscribe', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${signToken(claimsFor('uid-a', now), { key: cert.key })}` },
      body: JSON.stringify({ subscription: subscriber.json, settings }),
    }),
    env,
  );
  assert.equal(res.status, 200);
  now = dinner;
  const summary = await worker.scheduled({ scheduledTime: dinner }, env, {});
  assert.equal(summary.sent, 1);
  const { payload } = service.received[0];
  assert.equal(payload.kind, 'capture');

  const sw = loadServiceWorker({ maxActions: 2 });
  await sw.fire('push', pushEvent(JSON.stringify(payload)));
  assert.equal(sw.shown.length, 1);
  const { title, options } = sw.shown[0];
  assert.equal(title, 'Nouri');
  assert.equal(options.body, '10-second check-in?');
  assert.equal(options.tag, 'nouri-reminder');
  assert.deepEqual(options.data, { kind: 'capture', key: 'capture:dinner', date: '2026-12-16', slot: 'dinner' });
  // Two buttons on Chrome: "Add a meal" and the way out, "Not today" (0012 section 5).
  assert.deepEqual(options.actions.map((a) => a.title), ['Add a meal', 'Not today']);
  // Nothing about food or numbers reaches the lock screen.
  assert.doesNotMatch(JSON.stringify(sw.shown[0]), /kcal|gram|weight|\d+ ?g\b/i);
});

test('every push shows something (Safari revokes silent pushes), even a broken payload', async () => {
  const sw = loadServiceWorker({ maxActions: 0 });
  await sw.fire('push', { data: null });
  await sw.fire('push', { data: { json: () => { throw new SyntaxError('bad'); } } });
  await sw.fire('push', pushEvent({ v: 2, title: 'x', body: 'y' }));
  assert.equal(sw.shown.length, 3);
  for (const n of sw.shown) {
    assert.equal(n.title, 'Nouri');
    assert.equal(n.options.tag, 'nouri-reminder');
  }
  // No buttons where the browser shows none (Safari on the iPhone).
  await sw.fire('push', pushEvent({ v: 1, kind: 'capture', key: 'capture:dinner', date: '2026-12-16', slot: 'dinner', title: 'Nouri', body: '10-second check-in?', tag: 'nouri-reminder' }));
  assert.deepEqual(sw.shown[3].options.actions, []);
});

test('win-back reminders keep their words; only day 3 and day 30 offer "Add a meal"', async () => {
  const sw = loadServiceWorker({ maxActions: 3 });
  const base = { v: 1, kind: 'winback', date: '2026-12-16', title: 'Nouri', tag: 'nouri-reminder' };
  await sw.fire('push', pushEvent({ ...base, key: 'winback:day3', step: 'day3', body: "Here's a 10-second way to log today." }));
  await sw.fire('push', pushEvent({ ...base, key: 'winback:day14', step: 'day14', body: 'Want Nouri to ask less, or to pause for a while?' }));
  assert.equal(sw.shown[0].options.body, "Here's a 10-second way to log today.");
  assert.deepEqual(sw.shown[0].options.actions.map((a) => a.action), ['add']);
  assert.deepEqual(sw.shown[1].options.actions, []);
});

test('a tap focuses an open Nouri window and passes the tap on; Later only closes', async () => {
  const messages = [];
  let focused = 0;
  const nouri = { url: 'https://danielbutnar.github.io/nouri/#/today', focus: async () => focused++, postMessage: (m) => messages.push(plain(m)) };
  const other = { url: 'https://danielbutnar.github.io/other/', focus: async () => assert.fail('wrong window'), postMessage: () => assert.fail('wrong window') };
  const sw = loadServiceWorker({ windows: [other, nouri] });
  let closed = 0;
  const notification = { close: () => closed++, data: { kind: 'capture', slot: 'dinner', date: '2026-12-16' } };
  await sw.fire('notificationclick', { notification, action: 'not-today' });
  assert.equal(focused, 1);
  assert.deepEqual(messages, [{ type: 'nouri-push-tap', action: 'not-today', kind: 'capture', slot: 'dinner', date: '2026-12-16' }]);
  await sw.fire('notificationclick', { notification, action: '' });
  assert.equal(messages[1].action, 'open');
  await sw.fire('notificationclick', { notification, action: 'later' });
  assert.equal(messages.length, 2, 'Later sends nothing');
  assert.equal(closed, 3);
  assert.deepEqual(sw.opened, []);
});

test('with no Nouri window open, a tap opens Nouri on Today with the tap in the address', async () => {
  const sw = loadServiceWorker({ windows: [] });
  await sw.fire('notificationclick', { notification: { close() {}, data: { kind: 'capture', slot: 'dinner', date: '2026-12-16' } }, action: 'add' });
  assert.deepEqual(sw.opened, ['https://danielbutnar.github.io/nouri/?nouri-push=add&date=2026-12-16&slot=dinner&kind=capture#/today']);
});

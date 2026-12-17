// Phase 5 slice F4 browser proof: reminders on this phone by web push
// (docs/design/push-worker.md section 11), in headless Chromium at 390 x 844,
// served under /nouri/, against
//   - the Firebase Auth and Firestore emulators (their requests from the
//     build, which names 127.0.0.1:9099 / 8080, are forwarded to the ports
//     given in FIREBASE_AUTH_EMULATOR_HOST / FIRESTORE_EMULATOR_HOST), and
//   - the real push Worker module (workers/push/src) run in Node on
//     127.0.0.1:8703 with an in-memory store and emulator tokens allowed.
//
// The person finishes setup, creates an account (sync left off: push works
// without it), opens Me › Reminders and taps "Get reminders on this phone".
// Checked: the permission is asked only on that tap; the app's push service
// worker (push-sw.js) is registered with its own scope; the Worker received
// the subscription and settings with a valid emulator token; a cron tick at
// the dinner prompt time encrypts a reminder for that subscription; a fake
// push service decrypts it with the subscriber's keys; the plaintext is
// delivered to the real service worker through the DevTools protocol, and
// the notification it shows has the Worker's words and the 0012 actions.
// Then "Not today" from a notification that opened a new window is applied
// by the app (a skip "all" reaches the Worker), and "Delete all my data"
// deletes the Worker's copy first.
//
// Not real: the browser's PushManager.subscribe is replaced by a stub that
// returns a subscription with keys made here (headless Chromium has no push
// service); the permission prompt is a stub that answers "allow" (the
// permission itself is granted to the browser context, as no prompt can be
// clicked headless); the push service is a fake. Safari on an iPhone is not run.
//
// Usage (from the repo root):
//   (cd app && flutter build web --release --no-web-resources-cdn --base-href /nouri/ \
//      --dart-define=NOURI_FIREBASE=emulator --dart-define=NOURI_PUSH_URL=http://127.0.0.1:8703 \
//      --dart-define=NOURI_VAPID_PUBLIC_KEY=BDQ1G7uWVWhjCWxUYQ2N5PoUSczHCuQ0lfl_x1yCAooGnBlvbJQkVs54jSsi9dokZKUj-onHrnV814on3dFdJDo \
//      -o build/web-push)
//   FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099 FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 node tool/push_proof.mjs
//   (emulators running; PUSH_PROOF_PORT sets the web port, default 8702)
import { createServer } from 'node:http';
import { createRequire } from 'node:module';
import path from 'node:path';

import { createWorker } from '../workers/push/src/index.js';
import { MemoryStore } from '../workers/push/src/store.js';
import { fakePushService, makeSubscriber, makeVapidConfig } from '../workers/push/test/helpers.js';
import { baseUrl, root, serve } from './web_serve.mjs';

const { chromium } = createRequire(import.meta.url)('playwright');

const buildDir = path.join(root, 'app/build/web-push');
const base = '/nouri/';
const viewport = { width: 390, height: 844 };
const webPort = Number(process.env.PUSH_PROOF_PORT ?? 8702);
const workerPort = 8703;
const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST ?? '127.0.0.1:9099';
const firestoreHost = process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8080';
const project = 'demo-nouri';
const vapidKeyInBuild = 'BDQ1G7uWVWhjCWxUYQ2N5PoUSczHCuQ0lfl_x1yCAooGnBlvbJQkVs54jSsi9dokZKUj-onHrnV814on3dFdJDo';
const zone = 'Europe/Bucharest';

const failures = [];
const check = (ok, what) => {
  if (!ok) failures.push(what);
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${what}`);
};

// ---- the Worker, in Node ----
const store = new MemoryStore();
const subscriber = await makeSubscriber('https://fcm.googleapis.com/fcm/send/push-proof-device');
const service = fakePushService([subscriber]);
const vapid = await makeVapidConfig();
/** The Worker's clock: the real one, except for the cron tick below (emulator tokens carry real times). */
let workerNow = null;
const worker = createWorker({ storeFor: () => store, now: () => workerNow ?? Date.now(), fetchFn: service.fetchFn });
const origin = `http://127.0.0.1:${webPort}`;
const env = {
  PROJECT_ID: project,
  ALLOWED_ORIGINS: origin,
  VAPID_PUBLIC_KEY: vapid.publicKey,
  VAPID_PRIVATE_KEY: vapid.privateKey,
  VAPID_SUBJECT: 'mailto:push@example.invalid',
  PSEUDONYM_SALT: 'push-proof-salt-0123456789',
  ALLOW_EMULATOR_TOKENS: 'true',
};
const calls = [];
const workerServer = createServer(async (req, res) => {
  const chunks = [];
  for await (const c of req) chunks.push(c);
  const body = Buffer.concat(chunks);
  const request = new Request(`http://127.0.0.1:${workerPort}${req.url}`, {
    method: req.method,
    headers: Object.entries(req.headers).filter(([, v]) => typeof v === 'string'),
    body: ['GET', 'HEAD', 'OPTIONS'].includes(req.method) ? undefined : body,
  });
  const response = await worker.fetch(request, env);
  if (req.method === 'POST') calls.push({ path: new URL(req.url, 'http://x').pathname, status: response.status, body: body.length ? JSON.parse(body) : null });
  res.writeHead(response.status, Object.fromEntries(response.headers));
  res.end(Buffer.from(await response.arrayBuffer()));
});
await new Promise((resolve) => workerServer.listen(workerPort, '127.0.0.1', resolve));

// ---- helpers over the Flutter semantics tree (as tool/sync_proof.mjs) ----
const labels = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics, header')].map((e) => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')));

function device(page) {
  const d = {
    async ready() {
      await page.waitForSelector('flutter-view', { timeout: 30000 });
      await page.waitForTimeout(2500);
      await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
      await page.waitForTimeout(800);
    },
    async scroll(dy) {
      await page.mouse.move(viewport.width / 2, viewport.height / 2);
      await page.mouse.wheel(0, dy);
      await page.waitForTimeout(700);
    },
    async tap(label, { exact = false, wait = 1200 } = {}) {
      for (let scrolls = 0; ; scrolls++) {
        const hit = await page.evaluate(({ label, exact }) => {
          const text = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ');
          const found = [...document.querySelectorAll('flt-semantics[role="button"], flt-semantics[role="switch"], flt-semantics[role="checkbox"]')]
            .find((e) => (exact ? text(e) === label : text(e).startsWith(label)));
          if (!found) return null;
          const r = found.getBoundingClientRect();
          const y = r.top + Math.min(r.height / 2, 20);
          // On screen and above the tab bar, when there is one (a row behind the bar got the bar's tap; review round 4).
          const tab = [...document.querySelectorAll('flt-semantics[role="button"]')].find((e) => text(e) === 'Today');
          const bottom = tab && tab !== found ? tab.getBoundingClientRect().top - 4 : innerHeight - 10;
          return { x: r.left + r.width / 2, y, visible: y > 0 && y < bottom, below: y >= innerHeight / 2 };
        }, { label, exact });
        if (hit && (hit.visible || scrolls >= 20)) {
          await page.mouse.click(hit.x, hit.y);
          await page.waitForTimeout(wait);
          return;
        }
        if (!hit && scrolls >= 20) throw new Error(`no button "${label}"`);
        await d.scroll(hit?.below === false ? -250 : 250);
      }
    },
    async tapAll(label, count) {
      for (let tapped = 0, scrolls = 0; tapped < count; ) {
        const hit = await page.evaluate(({ label, bottom }) => {
          const text = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim();
          const on = (e) => ['aria-selected', 'aria-pressed', 'aria-checked', 'aria-current'].some((a) => e.getAttribute(a) === 'true');
          const found = [...document.querySelectorAll('flt-semantics[role="button"]')]
            .filter((e) => text(e) === label && !on(e))
            .find((e) => e.getBoundingClientRect().bottom < bottom);
          if (!found) return null;
          const r = found.getBoundingClientRect();
          return { x: r.left + r.width / 2, y: r.top + Math.min(r.height / 2, 20) };
        }, { label, bottom: viewport.height - 100 });
        if (hit) {
          await page.mouse.click(hit.x, hit.y);
          await page.waitForTimeout(500);
          tapped++;
        } else {
          if (++scrolls > 12) throw new Error(`only ${tapped} of ${count} "${label}"`);
          await d.scroll(200);
        }
      }
    },
    async type(index, text) {
      const boxes = [];
      for (const e of await page.$$('input, textarea')) {
        const box = await e.boundingBox();
        if (box?.width) boxes.push(box);
      }
      const box = boxes.sort((a, b) => a.y - b.y || a.x - b.x)[index];
      if (!box) throw new Error(`no text field ${index}`);
      await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
      await page.waitForTimeout(400);
      await page.keyboard.press('ControlOrMeta+A');
      await page.keyboard.type(text);
      await page.waitForTimeout(600);
    },
    async sees(text) {
      return (await labels(page)).join('\n').includes(text);
    },
    async waitFor(text, ms = 15000) {
      const end = Date.now() + ms;
      while (Date.now() < end) {
        if (await d.sees(text)) return true;
        await page.waitForTimeout(500);
      }
      return false;
    },
    async findText(text, maxScrolls = 12) {
      for (let i = 0; i < maxScrolls; i++) {
        if (await d.sees(text)) return true;
        await d.scroll(300);
      }
      return d.sees(text);
    },
  };
  return d;
}

async function setup(d) {
  await d.tap('English', { exact: true });
  await d.tap('Continue', { exact: true });
  // S5b: the emulator build asks first whether this is a new setup.
  await d.tap('New to Nouri');
  await d.type(0, 'Ana');
  await d.tap('Continue', { exact: true });
  await d.type(0, '1');
  await d.type(1, '5');
  await d.type(2, '1990');
  await d.tap('Continue', { exact: true });
  await d.tap('Height and weight');
  await d.tap('Conditions, medicines and limits');
  await d.tap('Continue', { exact: true });
  await d.tap('Male', { exact: true });
  await d.tap('Continue', { exact: true });
  await d.type(0, '180');
  await d.type(1, '80');
  await d.tap('Continue', { exact: true });
  await d.tap('Romania', { exact: true });
  await d.tap('Continue', { exact: true });
  await d.tap('Skip', { exact: true });
  await d.tap('Continue', { exact: true });
  await d.tap('Skip', { exact: true });
  await d.tap('I take no medicines');
  await d.tap('No limits');
  await d.tapAll('No', 7);
  await d.tap('Continue', { exact: true });
  await d.tap('Everyday health');
  await d.tap('Continue', { exact: true });
  await d.tap('Yes, show numbers');
  await d.tap('Continue', { exact: true });
  await d.tap('Skip', { exact: true });
  await d.tap('Continue', { exact: true });
  // S5b: the optional account step at the end; this proof signs in from Me.
  await d.tap('Later (Me › Account)');
  await d.tap('Start using Nouri');
  check(await d.sees('Today'), 'setup finished, Today shows');
}

async function emulatorReset() {
  const a = await fetch(`http://${authHost}/emulator/v1/projects/${project}/accounts`, { method: 'DELETE' });
  const f = await fetch(`http://${firestoreHost}/emulator/v1/projects/${project}/databases/(default)/documents`, { method: 'DELETE' });
  if (!a.ok || !f.ok) throw new Error(`Could not reset the emulators at ${authHost} / ${firestoreHost}: are they running?`);
}

// Local date and minute in [zone] at [ms].
function localDate(ms) {
  return new Intl.DateTimeFormat('en-CA', { timeZone: zone, year: 'numeric', month: '2-digit', day: '2-digit' }).format(new Date(ms));
}

const server = await serve({ dir: buildDir, base, port: webPort });
// Full Chromium in its new headless mode: the old headless shell denies notifications to service workers.
const browser = await chromium.launch({ channel: 'chromium' });
try {
  await emulatorReset();
  const context = await browser.newContext({ viewport, deviceScaleFactor: 1, timezoneId: zone });
  // The build names the emulators' default ports; forward to the ones running for this proof.
  await context.route(/^http:\/\/127\.0\.0\.1:(9099|8080)\//, async (route) => {
    const url = route.request().url().replace('127.0.0.1:9099', authHost).replace('127.0.0.1:8080', firestoreHost);
    const response = await route.fetch({ url });
    await route.fulfill({ response });
  });
  // Headless Chromium has no push service: PushManager.subscribe returns a subscription with keys made here
  // (the subscriber whose private key the fake push service decrypts with). Everything else is the browser's own.
  await context.addInitScript(({ json }) => {
    window.__push = { subscribeCalls: [], permissionRequests: 0 };
    const sub = () => ({
      endpoint: json.endpoint,
      expirationTime: null,
      toJSON: () => JSON.parse(JSON.stringify(json)),
      unsubscribe: async () => { localStorage.removeItem('proof-push-sub'); return true; },
    });
    PushManager.prototype.subscribe = async function (options) {
      const key = options.applicationServerKey;
      const bytes = key instanceof ArrayBuffer ? new Uint8Array(key) : new Uint8Array(key.buffer, key.byteOffset, key.byteLength);
      window.__push.subscribeCalls.push({ userVisibleOnly: options.userVisibleOnly, key: btoa(String.fromCharCode(...bytes)).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '') });
      localStorage.setItem('proof-push-sub', '1');
      return sub();
    };
    PushManager.prototype.getSubscription = async function () {
      return localStorage.getItem('proof-push-sub') ? sub() : null;
    };
    // The permission is granted to the context up front (a headless browser shows no prompt), so the page is shown a
    // first-time "default" and a prompt that answers "granted": the proof counts when the app asks.
    let answered = false;
    Object.defineProperty(Notification, 'permission', { get: () => (answered ? 'granted' : 'default') });
    Notification.requestPermission = async () => { window.__push.permissionRequests++; answered = true; return 'granted'; };
  }, { json: subscriber.json });
  await context.grantPermissions(['notifications'], { origin });
  const page = await context.newPage();
  page.on('console', (msg) => {
    if (msg.type() === 'error' && !msg.text().startsWith('Failed to load resource')) failures.push(`console: ${msg.text()}`);
  });
  page.on('pageerror', (err) => failures.push(`page error: ${err}`));
  await page.goto(`${baseUrl(server)}${base}#/today`, { waitUntil: 'networkidle' });
  const d = device(page);
  await d.ready();
  await setup(d);

  // Account (email and password); sync stays off.
  await d.tap('Me', { exact: true });
  for (let i = 0; i < 12 && !(await d.sees('Account')); i++) await d.scroll(300);
  await d.scroll(300);
  await d.tap('Sign in with email and password');
  await d.tap('New account', { exact: true });
  await d.type(0, 'ana.push@example.org');
  await d.type(1, 'proof-secret-1');
  await d.tap('Create the account', { exact: true, wait: 3000 });
  await d.tap('Not now', { exact: true });

  // Me › Reminders.
  await page.evaluate(() => { location.hash = '#/reminders'; });
  await page.waitForTimeout(1500);
  check(await d.findText('Get reminders on this phone'), 'Reminders offers "Get reminders on this phone"');
  check(await d.sees("Nouri's reminder server (on Cloudflare) gets this phone's push address"), 'what goes to the server is named before the tap');
  await d.scroll(1200);
  await page.screenshot({ path: path.join(root, 'docs/design/build-screens/phase5/push-01-offer.png') });
  check((await page.evaluate(() => window.__push.permissionRequests)) === 0, 'no permission request before the tap');
  check(calls.length === 0, 'nothing sent to the Worker before the tap');

  await d.tap('Get reminders on this phone', { exact: true, wait: 4000 });
  check(await d.waitFor('Reminders on this phone: on'), 'the card says "Reminders on this phone: on"');
  if (process.env.PUSH_PROOF_DEBUG) console.log((await labels(page)).join(' | '));
  await d.scroll(1200);
  await page.screenshot({ path: path.join(root, 'docs/design/build-screens/phase5/push-02-on.png') });
  const pushState = await page.evaluate(() => window.__push);
  check(pushState.permissionRequests === 1, 'the permission was asked once, on the tap');
  check(pushState.subscribeCalls.length === 1 && pushState.subscribeCalls[0].userVisibleOnly === true, 'subscribed with userVisibleOnly');
  check(pushState.subscribeCalls[0]?.key === vapidKeyInBuild, 'subscribed with the build\'s VAPID public key');
  const registrations = await page.evaluate(async () => (await navigator.serviceWorker.getRegistrations()).map((r) => ({ scope: r.scope, script: (r.active || r.installing || r.waiting)?.scriptURL })));
  const pushReg = registrations.find((r) => r.script?.endsWith('/nouri/push-sw.js'));
  check(pushReg?.scope === `${origin}/nouri/push-sw/`, `push-sw.js registered with its own scope (${JSON.stringify(registrations)})`);
  check(!(await page.evaluate(() => Boolean(navigator.serviceWorker.controller))), 'the push worker controls no page');
  const sub = calls.find((c) => c.path === '/push/subscribe');
  check(sub?.status === 200, `the Worker accepted the subscription (${sub?.status})`);
  check(sub?.body?.subscription?.endpoint === subscriber.json.endpoint, 'the Worker got this browser\'s endpoint and keys');
  check(sub?.body?.settings?.timeZone === zone && sub?.body?.settings?.budget === 1, `settings: ${JSON.stringify(sub?.body?.settings)}`);
  check(!/Ana|180|"80|Male|ana\.push/.test(JSON.stringify(sub?.body)), 'nothing about the person in what was sent');
  check((await store.listPeople()).length === 1, 'the Worker holds one person');

  // A cron tick at today's dinner prompt (19:30 in Bucharest).
  const today = localDate(Date.now());
  const dinner = Date.parse(`${today}T17:30:00Z`);
  const summary = await worker.scheduled({ scheduledTime: dinner }, env, {});
  check(summary.sent === 1, `the Worker sent the dinner prompt (${JSON.stringify(summary)})`);
  const payload = service.received.at(-1)?.payload;
  check(payload?.body === '10-second check-in?' && payload?.kind === 'capture', 'the fake push service decrypted the reminder');

  // The plaintext to the real service worker, as the browser's push service would hand it over.
  const cdp = await context.newCDPSession(page);
  const workers = [];
  cdp.on('ServiceWorker.workerRegistrationUpdated', (e) => workers.push(...e.registrations));
  await cdp.send('ServiceWorker.enable');
  await page.waitForTimeout(500);
  const reg = workers.find((r) => r.scopeURL === `${origin}/nouri/push-sw/` && !r.isDeleted);
  check(Boolean(reg), 'DevTools sees the push registration');
  if (process.env.PUSH_PROOF_DEBUG) console.log(JSON.stringify(workers));
  await cdp.send('ServiceWorker.deliverPushMessage', { origin, registrationId: reg.registrationId, data: JSON.stringify(payload) });
  let notes = [];
  for (let i = 0; i < 20 && notes.length === 0; i++) {
    await page.waitForTimeout(250);
    notes = await page.evaluate(async (scope) => {
      const r = await navigator.serviceWorker.getRegistration(scope);
      return (await r.getNotifications()).map((n) => ({ title: n.title, body: n.body, tag: n.tag, data: n.data, actions: n.actions.map((a) => a.title) }));
    }, `${origin}/nouri/push-sw/`);
  }
  console.log(`     notification: ${JSON.stringify(notes)}`);
  check(notes.length === 1, 'the service worker showed one notification');
  check(notes[0]?.title === 'Nouri' && notes[0]?.body === '10-second check-in?' && notes[0]?.tag === 'nouri-reminder', 'with the Worker\'s words, data-free');
  check(notes[0]?.data?.slot === 'dinner' && notes[0]?.data?.date === today, 'naming the moment (slot and date) only');
  const maxActions = await page.evaluate(() => Notification.maxActions ?? 0);
  check(JSON.stringify(notes[0]?.actions) === JSON.stringify(['Add a meal', 'Not today', 'Later'].slice(0, maxActions)), `actions (${maxActions} shown here): ${JSON.stringify(notes[0]?.actions)}`);

  // "Not today" from a notification that opened a new window: the address carries the tap.
  const before = calls.length;
  await page.goto(`${baseUrl(server)}${base}?nouri-push=not-today&date=${today}&slot=dinner&kind=capture#/today`, { waitUntil: 'networkidle' });
  await d.ready();
  const restDay = await page.evaluate((day) => (localStorage.getItem('nouri.reminders') ?? '').includes(day), today);
  check(restDay, 'the app applied "Not today" from the tap (stored in the reminders record)');
  check(!(await page.evaluate(() => location.search.includes('nouri-push'))), 'the tap was removed from the address');
  await page.waitForTimeout(4000);
  const skip = calls.slice(before).find((c) => c.path === '/push/skip' && c.body?.slot === 'all');
  check(skip?.status === 200 && skip.body.date === today, 'the skip "all" for today reached the Worker');
  const later = await worker.scheduled({ scheduledTime: dinner + 60_000 }, env, {});
  check(later.sent === 0 && later.due === 0, 'nothing else is due today');

  // "Delete all my data" on this phone (not syncing) takes only this device off the Worker: /push/unsubscribe
  // {endpoint}, never {everything: true}, which would stop reminders on the person's other devices (review round 2,
  // push_client.dart forgetThisDevice; this proof expected {everything: true} until review round 4). The person's
  // last device gone, the Worker holds no person row.
  await page.evaluate(() => { location.hash = '#/me'; });
  await page.waitForTimeout(1500);
  await d.tap('Delete all my data');
  await d.tap('Delete', { exact: true, wait: 3000 });
  const unsubscribes = calls.filter((c) => c.path === '/push/unsubscribe');
  const gone = unsubscribes.find((c) => c.body?.endpoint === subscriber.json.endpoint);
  check(gone?.status === 200, 'the app called /push/unsubscribe {endpoint} for this device');
  check(unsubscribes.every((c) => c.body?.everything === undefined), 'and never {everything: true} from this phone');
  check((await store.listPeople()).length === 0, 'the Worker holds nothing for the person afterwards');
  await context.close();
} catch (e) {
  failures.push(`error: ${e.stack ?? e}`);
} finally {
  await browser.close();
  server.close();
  workerServer.close();
}

if (failures.length) {
  console.log(`\n${failures.length} failure(s):\n${failures.join('\n')}`);
  process.exit(1);
}
console.log('\nPush proof passed.');

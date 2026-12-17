// Phase 5 browser proof of accounts and sync (docs/phases/phase-5-sync.md,
// done criterion 3): the web build with NOURI_FIREBASE=emulator, served
// under /nouri/, against the Firebase Local Emulator Suite (project
// demo-nouri), with TWO browser contexts as two devices of one person, each
// with its own browser storage, on a 390 x 844 screen.
//
//   A: first-run setup, creates an account (email and password), turns sync
//      on in the separate consent step, logs a meal.
//   B: first-run setup, signs in to the same account, turns sync on: A's
//      meal arrives.
//   Both edit: A adds water, B changes the form of address; each arrives on
//   the other.
//   A deletes the account (password again: recent login). B learns of it on
//   its next sync, says so, and removes the synced copy.
//
// F2 (account safety): B went through setup on its own, so its first sync
// asks whose answers to keep; it takes the account's. A third context, C, is
// a shared phone: Mara syncs her own account there and signs out keeping her
// data; then Daniel signs in on it. Nouri asks first, pushes nothing of
// Mara's into Daniel's account (also after "Keep it on this phone only"),
// and "Remove this phone's data" then sync brings Daniel's data in its place.
//
// S5a (health consent per kind): A switches the Body kind on with its one-kind confirm and off again; the server
// holds body only while it is on, marked as sent, and both browsers keep their own answers.
//
// Final round (DC3; 0003 part 6): "Export my data" on A, after B added a glass of water that A has not pulled (A is
// not brought to the front and does not press "Sync now"), downloads a file whose water record is the account's,
// with B's glass: the export's own pull brought it. Then Google sign-in through the emulator build's test account
// chooser on two more contexts, D and E: the chooser says it is a test build, the consent step follows, nothing is
// stored before consent, the emulator holds one google.com account (no password) and both devices sync to it.
//
// The server side is checked over the emulator's REST API with its owner
// token (rules bypassed): what A pushed has no health fields, and nothing of
// the person is left after the deletion. Screenshots go to
// docs/design/build-screens/phase5/. Fails on any console error, page error
// or unmet check.
//
// Usage (from the repo root):
//   (cd app && flutter build web --release --no-web-resources-cdn --base-href /nouri/ \
//      --dart-define=NOURI_FIREBASE=emulator -o build/web-emulator)
//   tool/firebase/emulators.sh exec "node tool/sync_proof.mjs"     (or with emulators already running)
// NOURI_PROOF_BUILD picks another build directory; NOURI_PROOF_PORT a fixed web server port.
// NOURI_PROOF_AUTH_PORT / NOURI_PROOF_FIRESTORE_PORT point the proof at emulators on other ports (the build calls
// 9099 / 8080, fixed at build time; each browser context then forwards its requests there), so two runs on one
// machine need not share emulators.
//
// X1 (pre-consent write): one run in the final round saw a users/{uid} document for the Google account before
// consent. No app path writes it before consent; another proof run against the same emulators can: the emulator's
// Google sign-in derives the account from the email, so two runs that both pick ana.test@example.com share one uid,
// and the other run's "Turn on sync" lands in this run's check. So this run's Google account is its own (a run id in
// the email, typed in the chooser's "Another test email"), and a marker document written after the reset is checked:
// if another run resets the emulators meanwhile, the proof says so instead of reporting its effects as this app's.
import { createRequire } from 'node:module';
import { mkdir, readFile, readdir, rm } from 'node:fs/promises';
import path from 'node:path';

import { baseUrl, root, serve } from './web_serve.mjs';

const { chromium } = createRequire(import.meta.url)('playwright');

const outDir = path.join(root, 'docs/design/build-screens/phase5');
const buildDir = path.resolve(root, process.env.NOURI_PROOF_BUILD ?? 'app/build/web-emulator');
const base = '/nouri/';
const viewport = { width: 390, height: 844 };
const authPort = Number(process.env.NOURI_PROOF_AUTH_PORT ?? 9099);
const firestorePort = Number(process.env.NOURI_PROOF_FIRESTORE_PORT ?? 8080);
const builtEmulators = /^http:\/\/127\.0\.0\.1:(9099|8080)\//;
const auth = `http://127.0.0.1:${authPort}`;
const firestore = `http://127.0.0.1:${firestorePort}`;
// This run's id: in its Google test account and its marker document (X1).
const runId = `${Date.now().toString(36)}${Math.random().toString(36).slice(2, 6)}`;
const marker = `${firestore}/v1/projects/demo-nouri/databases/(default)/documents/proofRuns/sync-${runId}`;
const project = 'demo-nouri';
const email = 'daniel.sync@example.org';
const password = 'proof-secret-1';

const failures = [];
const check = (ok, what) => {
  if (!ok) failures.push(what);
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${what}`);
};

async function emulatorReset() {
  const a = await fetch(`${auth}/emulator/v1/projects/${project}/accounts`, { method: 'DELETE' });
  const f = await fetch(`${firestore}/emulator/v1/projects/${project}/databases/(default)/documents`, { method: 'DELETE' });
  if (!a.ok || !f.ok) throw new Error('Could not reset the emulators: are they running (tool/firebase/emulators.sh)?');
}

// The server's documents under users/{uid}, read with the emulator's owner token (rules bypassed).
async function serverRecords(uid) {
  const r = await fetch(`${firestore}/v1/projects/${project}/databases/(default)/documents/users/${uid}/records?pageSize=300`, {
    headers: { authorization: 'Bearer owner' },
  });
  const body = await r.json();
  return Object.fromEntries((body.documents ?? []).map((d) => [d.name.split('/').pop(), d.fields]));
}
// The account document's fields: null when there is none ({} for one without fields). Any other answer is an error,
// never "a document" (X1: an error answer read as undefined failed the "nothing stored" check without saying why).
async function serverUser(uid) {
  const r = await fetch(`${firestore}/v1/projects/${project}/databases/(default)/documents/users/${uid}`, {
    headers: { authorization: 'Bearer owner' },
  });
  if (r.status === 404) return null;
  if (!r.ok) throw new Error(`Reading users/${uid} answered ${r.status}: ${await r.text()}`);
  return (await r.json()).fields ?? {};
}
// The marker this run writes after its reset (X1): gone means another run reset the emulators during this one.
async function writeMarker() {
  const r = await fetch(marker, {
    method: 'PATCH',
    headers: { authorization: 'Bearer owner', 'content-type': 'application/json' },
    body: JSON.stringify({ fields: { startedAt: { stringValue: new Date().toISOString() } } }),
  });
  if (!r.ok) throw new Error(`Could not write the run marker: ${r.status}`);
}
async function markerKept() {
  return (await fetch(marker, { headers: { authorization: 'Bearer owner' } })).status === 200;
}
async function accounts() {
  const r = await fetch(`${auth}/emulator/v1/projects/${project}/accounts`, { headers: { authorization: 'Bearer owner' } });
  const body = await r.json();
  return body.userInfo ?? body.users ?? [];
}
// Every sign-in account with [mail] (the emulator's lookup, owner token).
async function usersWith(mail) {
  const r = await fetch(`${auth}/identitytoolkit.googleapis.com/v1/projects/${project}/accounts:lookup`, {
    method: 'POST',
    headers: { authorization: 'Bearer owner', 'content-type': 'application/json' },
    body: JSON.stringify({ email: [mail] }),
  });
  return (await r.json()).users ?? [];
}
async function uidOf(mail) {
  const r = await fetch(`${auth}/identitytoolkit.googleapis.com/v1/projects/${project}/accounts:lookup`, {
    method: 'POST',
    headers: { authorization: 'Bearer owner', 'content-type': 'application/json' },
    body: JSON.stringify({ email: [mail] }),
  });
  const body = await r.json();
  return body.users?.[0]?.localId ?? null;
}

// The profile name stored on a device (shared_preferences on the web keeps each value JSON-encoded).
// The `data` of a record stored on a device (JSON-encoded, maybe twice, like the profile above).
async function storedData(page, key) {
  let value = await page.evaluate((k) => localStorage.getItem(k), key);
  try {
    while (typeof value === 'string') value = JSON.parse(value);
  } catch {
    return undefined;
  }
  return value?.data;
}
// JSON text with object keys sorted, to compare two copies of a record whatever their key order.
const canonical = (v) => JSON.stringify(v, (_, x) =>
  x && typeof x === 'object' && !Array.isArray(x) ? Object.fromEntries(Object.entries(x).sort(([p], [q]) => (p < q ? -1 : 1))) : x);

async function storedName(page) {
  let value = await page.evaluate(() => localStorage.getItem('nouri.profile'));
  try {
    while (typeof value === 'string') value = JSON.parse(value);
  } catch {
    return undefined;
  }
  return value?.data?.name;
}

const labels = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics, header')].map((e) =>
    (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')));

function device(page, name) {
  let shot = 0;
  const d = {
    page,
    name,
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
    async tap(label, { exact = false, wait = 1200, last = false } = {}) {
      for (let scrolls = 0; ; scrolls++) {
        const hit = await page.evaluate(({ label, exact, last }) => {
          const text = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ');
          const all = [...document.querySelectorAll('flt-semantics[role="button"], flt-semantics[role="switch"], flt-semantics[role="checkbox"]')]
            .filter((e) => (exact ? text(e) === label : label.endsWith('…') ? text(e).includes(label.slice(0, -1)) : text(e).startsWith(label)));
          const found = last ? all[all.length - 1] : all[0];
          if (!found) return null;
          const r = found.getBoundingClientRect();
          const x = r.left + r.width / 2;
          const y = r.top + Math.min(r.height / 2, 20);
          // On screen and above the tab bar, when there is one (a row behind the bar got the bar's tap; review round 4).
          const tab = [...document.querySelectorAll('flt-semantics[role="button"]')].find((e) => text(e) === 'Today');
          const bottom = tab && tab !== found ? tab.getBoundingClientRect().top - 4 : innerHeight - 10;
          return { x: x, y, visible: y > 0 && y < bottom, below: y >= innerHeight / 2 };
        }, { label, exact, last });
        if (hit && (hit.visible || scrolls >= 8)) {
          await page.mouse.click(hit.x, hit.y);
          await page.waitForTimeout(wait);
          return;
        }
        if (!hit && scrolls >= 8) throw new Error(`${name}: no button "${label}"`);
        await d.scroll(hit?.below === false ? -250 : 250);
      }
    },
    // Taps [count] buttons named exactly [label], top to bottom, each not yet selected.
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
          if (++scrolls > 12) throw new Error(`${name}: only ${tapped} of ${count} "${label}"`);
          await d.scroll(200);
        }
      }
    },
    async type(index, text) {
      for (let attempt = 1; ; attempt++) {
        const fields = [];
        for (const e of await page.$$('input, textarea')) {
          const box = await e.boundingBox();
          // On screen only: a field scrolled out of view above a sheet would otherwise be field 0.
          if (box?.width && box.y + box.height > 0 && box.y < viewport.height) fields.push({ e, box });
        }
        fields.sort((p, q) => p.box.y - q.box.y || p.box.x - q.box.x);
        const field = fields[index];
        if (!field) throw new Error(`${name}: no text field ${index}`);
        const { box } = field;
        await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
        await page.waitForTimeout(400);
        await page.keyboard.press('ControlOrMeta+A');
        await page.keyboard.type(text);
        await page.waitForTimeout(600);
        // The text must be in the field (a click right after a sheet opened sometimes does not focus it).
        const value = await page.evaluate(() => document.activeElement?.value ?? null);
        if (value === text || attempt >= 3) {
          if (value !== text) console.log(`     (${name}: field ${index} holds "${value}" after ${attempt} tries)`);
          return;
        }
        console.log(`     (${name}: field ${index} did not take the text, try ${attempt + 1})`);
        await page.waitForTimeout(800);
      }
    },
    async sees(text) {
      return (await labels(page)).join('\n').includes(text);
    },
    async expect(text, what) {
      check(await d.sees(text), `${name}: ${what ?? `shows "${text}"`}`);
    },
    // Waits up to [ms] for [text] to show.
    async waitFor(text, ms = 15000) {
      const end = Date.now() + ms;
      while (Date.now() < end) {
        if (await d.sees(text)) return true;
        await page.waitForTimeout(500);
      }
      return false;
    },
    async shot(label) {
      shot++;
      const file = `${name.toLowerCase()}-${String(shot).padStart(2, '0')}-${label}.png`;
      await page.screenshot({ path: path.join(outDir, file) });
      console.log(`     ${file}`);
    },
    async storageKeys() {
      return page.evaluate(() => Object.keys(localStorage).filter((k) => k.startsWith('nouri')).sort());
    },
  };
  return d;
}

// First-run setup, short: name, birth date, keep height and weight and conditions, male, 180/80, Romania, skip
// the rest, the eating questions answered no.
async function setup(d, name = 'Daniel') {
  await d.tap('English', { exact: true });
  await d.tap('Continue', { exact: true });
  // S5b: the emulator build asks first whether this is a new setup.
  await d.tap('New to Nouri');
  await d.type(0, name);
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
  check(await d.sees('Today'), `${d.name}: setup finished, Today shows`);
}

// In the emulator build's test account chooser, a test Google account by its email ("Another test email").
async function chooseGoogle(d, mail) {
  await d.type(0, mail);
  await d.tap('Continue with this email', { exact: true, wait: 3000 });
}

async function openAccount(d) {
  await d.tap('Me', { exact: true });
  for (let i = 0; i < 12 && !(await d.sees('Account')); i++) await d.scroll(300);
  await d.scroll(300);
}

const server = await serve({ dir: buildDir, base, port: Number(process.env.NOURI_PROOF_PORT ?? 0) });
const browser = await chromium.launch();
try {
  await mkdir(outDir, { recursive: true });
  for (const f of await readdir(outDir)) if (/^[abcde]-\d\d-.*\.png$/.test(f)) await rm(path.join(outDir, f));
  await emulatorReset();
  await writeMarker();

  const open = async (name) => {
    const context = await browser.newContext({ viewport, deviceScaleFactor: 1 });
    if (authPort !== 9099 || firestorePort !== 8080) {
      await context.route(builtEmulators, async (route) => {
        const url = route.request().url().replace(':9099/', `:${authPort}/`).replace(':8080/', `:${firestorePort}/`);
        try {
          await route.fulfill({ response: await route.fetch({ url }) });
        } catch {
          await route.abort('connectionrefused');
        }
      });
    }
    const page = await context.newPage();
    // The emulators answer some requests with an error on purpose (a document that does not exist yet is a 404; a
    // deleted account's lookup is USER_NOT_FOUND, a 400). The browser logs each as "Failed to load resource", without
    // the URL, so those lines are matched against the responses instead: any error answer from the app's own server
    // fails the proof, and the emulators' are listed.
    page.on('console', (msg) => {
      if (msg.type() === 'error' && !msg.text().startsWith('Failed to load resource')) failures.push(`${name} console: ${msg.text()}`);
    });
    page.on('pageerror', (err) => failures.push(`${name} page error: ${err}`));
    page.on('requestfailed', (r) => failures.push(`${name} request failed: ${r.url()} ${r.failure()?.errorText ?? ''}`));
    page.on('response', async (r) => {
      if (r.status() < 400) return;
      const url = r.url();
      if (builtEmulators.test(url) || url.startsWith(auth) || url.startsWith(firestore)) {
        let detail = '';
        try { detail = JSON.stringify((await r.json()).error?.message ?? (await r.json())[0]?.error?.status ?? ''); } catch {}
        console.log(`     (${name}: emulator answered ${r.status()} ${detail} to ${r.request().method()} ${url.replace(/\?.*/, '').split('/').slice(-3).join('/')})`);
      } else {
        failures.push(`${name} HTTP ${r.status()}: ${url}`);
      }
    });
    await page.goto(`${baseUrl(server)}${base}#/today`, { waitUntil: 'networkidle' });
    const d = device(page, name);
    await d.ready();
    return d;
  };

  // ---- A: setup, account, consent, a meal ----
  const a = await open('A');
  await setup(a);
  await openAccount(a);
  await a.expect('Sign in to sync your data between your devices', 'the account card offers sign-in, no "no server yet"');
  await a.shot('account-signed-out');
  await a.tap('Sign in with email and password');
  await a.tap('New account', { exact: true });
  await a.type(0, email);
  await a.type(1, password);
  await a.shot('create-account');
  await a.tap('Create the account', { exact: true, wait: 3000 });
  await a.expect('Sync between your devices?', 'the consent step follows sign-up, as its own sheet');
  await a.expect('stored in the EU, in Warsaw');
  await a.expect('processed in the US by Google');
  await a.expect('keeps no backups');
  await a.shot('consent');
  const uid = await uidOf(email);
  check(Boolean(uid), 'emulator: the account exists');
  check(await markerKept(), 'emulators: no other run reset them since this one started (X1)');
  check((await serverUser(uid)) === null, 'server: nothing stored before consent');
  await a.tap('Turn on sync', { exact: true, wait: 4000 });
  check(await a.waitFor('Synced at'), 'A: status says "Synced at …"');
  await a.expect('Confirm your email', 'A: the verify-email nudge shows');
  await a.shot('synced');
  const user = await serverUser(uid);
  check(user?.syncConsentAt?.timestampValue && user?.healthSyncConsent?.booleanValue === false,
    'server: consent stored for the account (everyday on, health off), server time');
  check((user?.healthKinds?.arrayValue?.values ?? []).length === 0 && user?.healthKindsAt?.timestampValue === user?.syncConsentAt?.timestampValue,
    'server: no health kind on (S5a), the kinds stamped with the same server time as the consent');
  let records = await serverRecords(uid);
  check('profile' in records && 'settings' in records, `server: A's everyday records arrived (${Object.keys(records).join(', ')})`);
  const profile = JSON.parse(records.profile?.data?.stringValue ?? '{}');
  check(!('heightCm' in profile) && !('weightKg' in profile) && !('eatingScreen' in profile) && profile['@healthOmitted'] === true,
    'server: no health fields in the profile without the health switch');
  check(!('safety' in records) && !('foodPreferences' in records), 'server: no device-only or health records');
  const aKeys = await a.storageKeys();
  console.log(`     A's storage: ${aKeys.join(', ')}`);
  const session = await a.page.evaluate(() => localStorage.getItem('nouri-account.session') ?? '');
  check(session.includes('refresh') && !session.includes(password) && !session.includes('idToken'),
    'A: the stored session holds the refresh token only, never the password or an id token');
  check(aKeys.includes('nouri-account.session') && aKeys.every((k) => !k.startsWith('nouri.') || !k.includes('session')),
    'A: the session is kept under nouri-account., outside the exported nouri. records');

  // A logs a meal (photo flow with the example photo).
  await a.tap('Today', { exact: true });
  await a.tap('Add a meal');
  await a.tap('Take a photo');
  await a.tap('Take photo', { wait: 2500 });
  await a.tap("That's right");
  await a.tap('Confirm');
  await a.tap('Back to Today');
  await a.expect('Just added Ciorbă de burtă', 'A: the meal is logged');
  await a.page.waitForTimeout(6000); // debounce (3 s) and the push
  records = await serverRecords(uid);
  check((records.today?.data?.stringValue ?? '').includes('Ciorb'), 'server: the meal reached the account after the quiet period');
  await a.shot('meal-logged');

  // ---- B: setup, sign in, consent; the meal arrives ----
  const b = await open('B');
  await setup(b);
  check(!(await b.sees('Just added Ciorbă de burtă')), 'B: before sign-in, no meal');
  await openAccount(b);
  await b.tap('Sign in with email and password');
  await b.type(0, email);
  await b.type(1, password);
  await b.tap('Sign in', { exact: true, last: true, wait: 3000 });
  await b.expect('Sync between your devices?', 'B: the consent step asks on this device too');
  await b.shot('consent');
  await b.tap('Turn on sync', { exact: true, wait: 4000 });
  // F2: B's own setup answers differ from the account's and B never synced: it asks before anything changes.
  check(await b.waitFor('Your account already has data', 6000), "B: the first sync asks whose answers to keep (F2)");
  await b.expect('This phone and your account have different answers.');
  check(!('nouri-sync.profile' in (await b.page.evaluate(() => ({ ...localStorage })))), 'B: nothing synced before the choice');
  await b.shot('first-sync-choice');
  await b.tap("Use my account's data", { wait: 4000 });
  check(await b.waitFor('Synced at'), 'B: synced');
  await b.shot('synced');
  await b.tap('Today', { exact: true });
  check(await b.waitFor('Ciorbă de burtă'), "B: A's meal arrived");
  const bSynced = await b.storageKeys();
  check(bSynced.includes('nouri.today') && bSynced.some((k) => k.startsWith('nouri-sync.')),
    `B: holds the synced records and their bases (${bSynced.join(', ')})`);
  await b.shot('meal-arrived');

  // ---- both edit ----
  await a.scroll(400);
  await a.tap('One more glass', { exact: true, wait: 1000 });
  await b.tap('Me', { exact: true });
  await b.tap('dumneavoastră', { exact: true });
  await b.expect('„Ce ați mâncat astăzi?”', 'B: the form of address changed');
  await a.page.waitForTimeout(6000);
  await b.page.waitForTimeout(1000);
  // B: coming back to the app (focus) syncs; then "Sync now" for good measure.
  await b.page.bringToFront();
  await b.page.waitForTimeout(6000);
  // An observation, not a check: whether headless Chromium's bringToFront fired the focus that makes Nouri sync.
  const byFocus = await b.page.evaluate(() => (localStorage.getItem('nouri.water') ?? '').includes('250'));
  console.log(`     (B: the water ${byFocus ? 'had already arrived after focus alone' : 'had not arrived after focus alone'})`);
  await openAccount(b);
  await b.tap('Sync now…', { wait: 3000 });
  await b.tap('Today', { exact: true });
  await b.scroll(400);
  check(await b.waitFor('WATER 1 of'), "B: A's glass of water arrived");
  await b.shot('water-arrived');
  await a.page.bringToFront();
  await a.page.waitForTimeout(1000);
  await openAccount(a);
  await a.tap('Sync now…', { wait: 3000 });
  await a.scroll(-3000);
  check(await a.waitFor('„Ce ați mâncat astăzi?”'), "A: B's form of address arrived");
  await a.shot('address-arrived');

  // ---- S5a: health consent per kind. A switches Body on (a one-kind confirm), then off again: only that kind goes to
  // the account and leaves it, and both browsers keep their own (docs/phases/phase-5-sync.md S5.5, S5.7). The
  // screenshots have their own names, so the numbered ones of the other steps keep theirs. ----
  const kindShot = (d, label) => d.page.screenshot({ path: path.join(outDir, `${d.name.toLowerCase()}-kinds-${label}.png`) });
  await openAccount(a);
  check(await a.waitFor('Health answers, kind by kind'), 'A: Me › Account lists the health kinds');
  for (const kind of ['Body', 'Conditions, medicines and eating answers', 'Food, allergies and beliefs', 'Day notes and chat']) {
    await a.expect(kind, `A: the kind "${kind}" has its own switch`);
  }
  await a.tap('Body', { exact: false });
  check(await a.waitFor('Sync body too?'), 'A: switching Body on asks first, for that kind alone');
  await a.expect('They are health data, so they sync only if you say yes here.');
  await kindShot(a, 'confirm-body');
  // The toast shows for 2.6 s (NouriDurations.toast): looked for right after the tap.
  await a.tap('Sync it', { exact: true, wait: 200 });
  check(await a.waitFor('Body syncs too now.', 8000), 'A: Body syncs');
  let kindUser = await serverUser(uid);
  check(JSON.stringify((kindUser?.healthKinds?.arrayValue?.values ?? []).map((v) => v.stringValue)) === '["body"]'
    && kindUser?.healthSyncConsent?.booleanValue === false, 'server: the account has the kind body only, the single switch off');
  let kindProfile = JSON.parse((await serverRecords(uid)).profile?.data?.stringValue ?? '{}');
  const kindKeys = Object.keys(kindProfile);
  check(kindProfile.heightCm === 180 && JSON.stringify(kindProfile['@healthSent']) === '["body"]' && kindKeys.at(-1) === '@healthSent'
    && kindKeys.at(-2) === '@healthOmitted', `server: the profile carries body, marked as sent last (${kindKeys.slice(-3).join(', ')})`);
  check(!('eatingScreen' in kindProfile) && !('conditions' in kindProfile) && !('fasting' in kindProfile),
    'server: no field of a kind that is off (conditions, eating answers, fasting)');
  await kindShot(a, 'body-on');
  await b.page.bringToFront();
  await openAccount(b);
  await b.tap('Sync now…', { wait: 3000 });
  check(await b.waitFor('Synced at'), 'B: synced with the account\'s kinds');
  await a.page.bringToFront();
  await a.page.waitForTimeout(500);
  await a.tap('Body', { exact: false, wait: 200 });
  check(await a.waitFor('Body no longer syncs. Deleted from your account, kept on your devices.', 8000), 'A: Body off says it is deleted from the account, kept on the devices');
  kindUser = await serverUser(uid);
  check((kindUser?.healthKinds?.arrayValue?.values ?? []).length === 0, 'server: no kind left on the account');
  kindProfile = JSON.parse((await serverRecords(uid)).profile?.data?.stringValue ?? '{}');
  check(!('heightCm' in kindProfile) && !('weightKg' in kindProfile) && kindProfile['@healthOmitted'] === true && !('@healthSent' in kindProfile),
    'server: body deleted from the account copy (plain marker)');
  check((await storedData(a.page, 'nouri.profile'))?.heightCm === 180, 'A: keeps its height');
  check((await storedData(b.page, 'nouri.profile'))?.heightCm === 180, 'B: keeps its height');
  await kindShot(a, 'body-off');

  // ---- F2: a shared phone (C). Mara syncs her own account there, signs out keeping her data; Daniel signs in ----
  const mara = 'mara.sync@example.org';
  const c = await open('C');
  await setup(c, 'Mara');
  await openAccount(c);
  await c.tap('Sign in with email and password');
  await c.tap('New account', { exact: true });
  await c.type(0, mara);
  await c.type(1, password);
  await c.tap('Create the account', { exact: true, wait: 3000 });
  await c.tap('Turn on sync', { exact: true, wait: 4000 });
  check(await c.waitFor('Synced at'), 'C: Mara synced her own account');
  const maraUid = await uidOf(mara);
  check(JSON.parse((await serverRecords(maraUid)).profile?.data?.stringValue ?? '{}').name === 'Mara', "server: Mara's profile is in her account");
  await c.tap('Sign out');
  await c.tap('Sign out, keep my data here', { wait: 2000 });
  const danielBefore = JSON.stringify(await serverRecords(uid));
  await openAccount(c);
  await c.tap('Sign in with email and password');
  await c.type(0, email);
  await c.type(1, password);
  await c.tap('Sign in', { exact: true, last: true, wait: 3000 });
  check(await c.waitFor("This phone has another account's data", 6000), "C: Daniel's sign-in asks about Mara's data first (F2)");
  await c.expect('Nouri never puts it into your account.');
  check(!(await c.sees('Sync between your devices?')), 'C: no consent step before that choice');
  await c.shot('foreign-data');
  await c.tap('Keep it on this phone only', { wait: 1500 });
  check(await c.waitFor("Another account's data is on this phone"), 'C: Me says another account\'s data is here, sync off');
  await c.shot('foreign-kept');
  await c.page.waitForTimeout(6000);
  await c.page.bringToFront();
  await c.page.waitForTimeout(4000);
  const danielAfterKeep = await serverRecords(uid);
  check(JSON.stringify(danielAfterKeep) === danielBefore, "server: nothing of the phone's reached Daniel's account after \"Keep\"");
  check(!JSON.stringify(danielAfterKeep).includes('Mara'), "server: no trace of Mara in Daniel's account");
  check((await storedName(c.page)) === 'Mara', "C: Mara's data is still on the phone");
  await c.tap("Another account's data is on this phone");
  await c.tap("Remove this phone's data", { wait: 1500 });
  await c.expect("This phone's data is removed first", 'C: the consent step says the data goes first');
  await c.shot('remove-then-consent');
  await c.tap('Turn on sync', { exact: true, wait: 6000 });
  let cName;
  for (let i = 0; i < 20 && (cName = await storedName(c.page)) !== 'Daniel'; i++) await c.page.waitForTimeout(500);
  check(cName === 'Daniel', `C: Daniel's data came in place of Mara's (profile name: ${cName})`);
  check(await c.waitFor('Today', 8000), 'C: Nouri carries on (Today), no setup needed');
  await c.tap('Today', { exact: true });
  check(await c.waitFor('Ciorbă de burtă'), "C: Daniel's meal arrived");
  await c.shot('own-data-arrived');
  check(!JSON.stringify(await serverRecords(uid)).includes('Mara'), "server: still no trace of Mara in Daniel's account");
  check(JSON.parse((await serverRecords(maraUid)).profile?.data?.stringValue ?? '{}').name === 'Mara', "server: Mara's account is untouched");
  check(!(await c.page.evaluate(() => Object.values(localStorage).join('\n'))).includes('"Mara"'), "C: nothing of Mara's left on the phone");

  // ---- Export my data on A covers every device (DC3; 0003 part 6). B adds a glass after A's last sync; A is not
  // brought to the front (no focus sync) and does not press "Sync now": only the export's own pull can bring it. ----
  await b.page.bringToFront();
  await b.tap('Today', { exact: true });
  await b.scroll(400);
  await b.tap('One more glass', { exact: true, wait: 1000 });
  check(await b.waitFor('WATER 2 of'), 'B: a second glass of water');
  await b.page.waitForTimeout(6000); // debounce (3 s) and the push
  const serverWater = JSON.parse((await serverRecords(uid)).water?.data?.stringValue ?? 'null');
  check(serverWater !== null, "server: B's water record is in the account");
  check(canonical(await storedData(a.page, 'nouri.water')) !== canonical(serverWater),
    "A: before the export, A does not hold B's second glass (the export's pull is what brings it)");
  await openAccount(a);
  await a.tap('Export my data');
  check(await a.waitFor('records on this phone', 15000), 'A: the export sheet finished getting the latest from the account');
  await a.expect('with the latest from your other devices', 'A: the export says it covers the other devices');
  check(!(await a.sees("Couldn't reach your account")), 'A: the pull before the export did not fail');
  await a.shot('export');
  const [download] = await Promise.all([
    a.page.waitForEvent('download', { timeout: 10000 }),
    a.tap('Download the file', { exact: true }),
  ]);
  const exported = JSON.parse(await readFile(await download.path(), 'utf8'));
  check(/^nouri-export-\d{4}-\d\d-\d\d\.json$/.test(download.suggestedFilename()) && exported.format === 'nouri-export',
    `A: downloaded a Nouri export (${download.suggestedFilename()})`);
  check(canonical(exported.records?.['nouri.water']?.data) === canonical(serverWater),
    "A's export: the water record is the account's, with B's second glass");
  check(JSON.stringify(exported.records?.['nouri.today'] ?? {}).includes('Ciorb'), "A's export: the meal is in it");
  check(Object.keys(exported.records ?? {}).every((k) => k.startsWith('nouri.')),
    "A's export: only nouri.* records (no session, no sync bases)");
  check(!JSON.stringify(exported).includes('refresh'), "A's export: no sign-in token in the file");
  check(await a.waitFor('Download started'), 'A: says the download started');

  // ---- A deletes the account ----
  await a.page.bringToFront(); // typing the password needs the page in front (the export above ran with A behind B)
  await a.tap('Delete my account');
  await a.expect('Google removes your sign-in data from its own backups within 180 days', 'A: the 180-day text');
  await a.type(0, password);
  await a.shot('delete-account');
  await a.tap('Delete', { exact: true, wait: 4000 });
  check(await a.waitFor('Your account is deleted'), 'A: says the account is deleted');
  await a.shot('account-deleted');
  check((await uidOf(email)) === null, 'emulator: the sign-in account is gone');
  check(Object.keys(await serverRecords(uid)).length === 0, 'server: no records left');
  check((await serverUser(uid)) === null, 'server: no account document left');
  check((await a.storageKeys()).every((k) => !k.startsWith('nouri-account.session')), 'A: the session is forgotten');

  // ---- B learns ----
  await b.page.bringToFront();
  await openAccount(b);
  await b.tap('Sync now…', { wait: 300 });
  check(await b.waitFor('Your account was deleted on another device', 6000), 'B: says the account was deleted elsewhere');
  await b.shot('learned-account-gone');
  const bKeys = await b.storageKeys();
  check(!bKeys.includes('nouri.today') && !bKeys.includes('nouri.profile') && !bKeys.includes('nouri.settings'),
    `B: the synced copy is removed (left: ${bKeys.join(', ') || 'nothing'})`);
  check(bKeys.every((k) => !k.startsWith('nouri-sync.') && !k.startsWith('nouri-account.session')),
    'B: no sync bases or session left');
  // 17 steps since S5b: the emulator build adds Start and the Account step to the default build's 15.
  check(await b.waitFor('1 of 17', 8000), 'B: setup starts again (its profile was synced, so it was removed)');
  await b.shot('setup-again');

  // ---- Google sign-in (DC3): the emulator build's test account chooser, on two devices of one person ----
  // This run's own Google test account (X1): another run against the same emulators cannot sign in to it.
  const googleMail = `ana.${runId}@example.com`;
  const g1 = await open('D');
  await setup(g1, 'Ana');
  await openAccount(g1);
  await g1.tap('Sign in with Google');
  check(await g1.waitFor('Choose a test Google account', 6000), 'D: the emulator build shows its test account chooser');
  await g1.expect('Emulator build only', 'D: the chooser says it is the emulator build');
  await g1.expect('No real Google account is used', 'D: the chooser says no real Google account is used');
  await g1.expect('ana.test@example.com', 'D: the chooser lists its test accounts');
  await g1.shot('google-chooser');
  await chooseGoogle(g1, googleMail);
  check(await g1.waitFor('Sync between your devices?', 8000), 'D: the consent step follows Google sign-in');
  const googleUid = await uidOf(googleMail);
  check(Boolean(googleUid), 'emulator: the Google account exists');
  const providers = ((await usersWith(googleMail))[0]?.providerUserInfo ?? []).map((p) => p.providerId);
  check(providers.includes('google.com') && !providers.includes('password'),
    'emulator: the account signs in with google.com, no password');
  check(await markerKept(), 'emulators: no other run reset them during this one (X1)');
  const googleDoc = await serverUser(googleUid);
  check(googleDoc === null, `server: nothing stored for the Google account before consent${googleDoc ? ` (found ${JSON.stringify(googleDoc)})` : ''}`);
  await g1.tap('Turn on sync', { exact: true, wait: 4000 });
  check(await g1.waitFor('Synced at'), 'D: synced');
  await g1.expect('Signed in with Google', 'D: Me says signed in with Google');
  await g1.expect(googleMail);
  await g1.shot('google-synced');
  check(JSON.parse((await serverRecords(googleUid)).profile?.data?.stringValue ?? '{}').name === 'Ana',
    "server: D's profile is in the Google account");

  const g2 = await open('E');
  await setup(g2, 'Ana');
  await openAccount(g2);
  await g2.tap('Sign in with Google');
  await chooseGoogle(g2, googleMail);
  check(await g2.waitFor('Sync between your devices?', 8000), 'E: the consent step follows Google sign-in');
  check((await usersWith(googleMail)).length === 1 && (await uidOf(googleMail)) === googleUid, 'emulator: the same Google account, not a second one');
  await g2.tap('Turn on sync', { exact: true, wait: 4000 });
  if (await g2.waitFor('Your account already has data', 3000)) await g2.tap("Use my account's data", { wait: 4000 });
  check(await g2.waitFor('Synced at'), 'E: synced to the same Google account');
  await g2.expect('Signed in with Google', 'E: Me says signed in with Google');
  await g2.shot('google-second-device');
  check(await markerKept(), 'emulators: still no other run reset them (X1)');
} catch (e) {
  failures.push(`stopped: ${e?.stack ?? e}`);
} finally {
  await browser.close();
  server.close();
}
// X1: when another run reset the emulators during this one, its failures say nothing about the app.
if (failures.length && !(await markerKept().catch(() => true))) {
  failures.unshift('emulators: another run reset them during this one (X1); the failures below are not evidence about the app');
}
if (failures.length) {
  console.error(`\n${failures.length} failed:\n${failures.join('\n')}`);
  process.exit(1);
}
console.log('\nSync proof passed.');

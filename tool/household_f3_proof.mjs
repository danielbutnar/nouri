// Browser proof of the F3 household gaps (docs/phases/phase-5-sync.md, "F3 household app gaps"): the web build
// with NOURI_FIREBASE=emulator, served under /nouri/, against the Firebase Local Emulator Suite (project
// demo-nouri, firebase/firestore.rules), two browser contexts as two people, 390 x 844.
//
//   1. Waiting changes survive closing Nouri. A starts a household and shares one line; then, cut off from the
//      server, ticks it and shares a second line: both show, and the note says 2 changes wait. A reloads (still
//      offline): they still show and still wait. A closes the page and opens Nouri again online, with no tap: the
//      tick and the share reach the server, and the stored queue is gone from the browser's storage.
//   2. A join link opened before setup is not lost. B opens A's invite link on a fresh phone: setup comes first;
//      when setup ends the join screen opens and, B not being signed in yet, says the invite is kept. B signs up;
//      Me offers the waiting invite; it opens the consent screen (nothing written before agreeing); B joins.
//
// The build talks to 127.0.0.1:9099 (auth) and :8080 (Firestore). To run against emulators on other ports (so
// another session's emulators can keep the default ones), set NOURI_PROOF_AUTH_PORT and
// NOURI_PROOF_FIRESTORE_PORT: each browser context then forwards the build's requests to those ports.
//
// Usage (from the repo root):
//   (cd app && flutter build web --release --no-web-resources-cdn --base-href /nouri/ \
//      --dart-define=NOURI_FIREBASE=emulator -o build/web-emulator)
//   tool/firebase/emulators.sh exec "node tool/household_f3_proof.mjs"   (or with emulators already running)
// NOURI_PROOF_BUILD picks another build directory; NOURI_PROOF_PORT a fixed web server port.
import { createRequire } from 'node:module';
import { mkdir, readdir, rm } from 'node:fs/promises';
import path from 'node:path';

import { baseUrl, root, serve } from './web_serve.mjs';

const { chromium } = createRequire(import.meta.url)('playwright');

const outDir = path.join(root, 'docs/design/build-screens/phase5');
const buildDir = path.resolve(root, process.env.NOURI_PROOF_BUILD ?? 'app/build/web-emulator');
const base = '/nouri/';
const viewport = { width: 390, height: 844 };
const authPort = Number(process.env.NOURI_PROOF_AUTH_PORT ?? 9099);
const firestorePort = Number(process.env.NOURI_PROOF_FIRESTORE_PORT ?? 8080);
// What the build calls (its ports are fixed at build time), and where the emulators really are.
const builtAuth = 'http://127.0.0.1:9099';
const builtFirestore = 'http://127.0.0.1:8080';
const auth = `http://127.0.0.1:${authPort}`;
const firestore = `http://127.0.0.1:${firestorePort}`;
const project = 'demo-nouri';
const docs = `${firestore}/v1/projects/${project}/databases/(default)/documents`;

const failures = [];
const offlinePages = new Set();
const check = (ok, what) => {
  if (!ok) failures.push(what);
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${what}`);
};

async function emulatorReset() {
  const a = await fetch(`${auth}/emulator/v1/projects/${project}/accounts`, { method: 'DELETE' });
  const f = await fetch(`${firestore}/emulator/v1/projects/${project}/databases/(default)/documents`, { method: 'DELETE' });
  if (!a.ok || !f.ok) throw new Error('Could not reset the emulators: are they running?');
}

// Reads with the emulator's owner token (rules bypassed): what is really stored.
async function owner(pathname) {
  const r = await fetch(`${docs}/${pathname}${pathname.split('/').length % 2 ? '?pageSize=300' : ''}`, {
    headers: { authorization: 'Bearer owner' },
  });
  return r.status === 404 ? null : r.json();
}
async function uidOf(mail) {
  const r = await fetch(`${auth}/identitytoolkit.googleapis.com/v1/projects/${project}/accounts:lookup`, {
    method: 'POST',
    headers: { authorization: 'Bearer owner', 'content-type': 'application/json' },
    body: JSON.stringify({ email: [mail] }),
  });
  return (await r.json()).users?.[0]?.localId ?? null;
}

// Buttons, switches and ticks fully on screen that are smaller than 44 px either way (accessibility).
const smallTargets = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics[role="button"], flt-semantics[role="switch"], flt-semantics[role="checkbox"]')]
    .map((e) => ({ e, r: e.getBoundingClientRect() }))
    .filter(({ r }) => r.top >= 0 && r.bottom <= innerHeight && r.width > 0)
    .filter(({ r }) => r.width < 43.5 || r.height < 43.5)
    .map(({ e, r }) => `${(e.getAttribute('aria-label') || e.textContent || '').trim().slice(0, 40)} ${Math.round(r.width)}x${Math.round(r.height)}`));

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
    async tap(label, { exact = false, wait = 1200, last = false, roles = ['button', 'switch', 'checkbox'] } = {}) {
      for (let scrolls = 0; ; scrolls++) {
        const hit = await page.evaluate(({ label, exact, last, roles }) => {
          const text = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ');
          const all = [...document.querySelectorAll(roles.map((r) => `flt-semantics[role="${r}"]`).join(', '))]
            .filter((e) => (exact ? text(e) === label : text(e).startsWith(label)));
          const found = last ? all[all.length - 1] : all[0];
          if (!found) return null;
          const r = found.getBoundingClientRect();
          const x = r.left + r.width / 2;
          const y = r.top + Math.min(r.height / 2, 20);
          return { x, y, visible: y > 0 && y < innerHeight - 10, below: y >= innerHeight / 2 };
        }, { label, exact, last, roles });
        if (hit && (hit.visible || scrolls >= 10)) {
          await page.mouse.click(hit.x, hit.y);
          await page.waitForTimeout(wait);
          return;
        }
        if (!hit && scrolls >= 10) throw new Error(`${name}: no button "${label}"`);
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
          if (++scrolls > 12) throw new Error(`${name}: only ${tapped} of ${count} "${label}"`);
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
      if (!box) throw new Error(`${name}: no text field ${index}`);
      await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
      await page.waitForTimeout(400);
      await page.keyboard.press('ControlOrMeta+A');
      await page.keyboard.type(text);
      await page.waitForTimeout(600);
    },
    async sees(text) {
      return (await labels(page)).join('\n').includes(text);
    },
    async expect(text, what) {
      check(await d.sees(text), `${name}: ${what ?? `shows "${text}"`}`);
    },
    async waitFor(text, ms = 15000) {
      const end = Date.now() + ms;
      while (Date.now() < end) {
        if (await d.sees(text)) return true;
        await page.waitForTimeout(500);
      }
      return false;
    },
    // Whether the button named [label] is on (selected / checked).
    async isOn(label) {
      return page.evaluate((label) => {
        const text = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ');
        const on = (e) => ['aria-selected', 'aria-pressed', 'aria-checked', 'aria-current'].some((a) => e.getAttribute(a) === 'true');
        return [...document.querySelectorAll('flt-semantics')].some((e) => text(e).startsWith(label) && on(e));
      }, label);
    },
    async top() {
      await d.scroll(-5000);
    },
    async shot(label) {
      shot++;
      const file = `household-${name.toLowerCase()}-${String(shot).padStart(2, '0')}-${label}.png`;
      await page.screenshot({ path: path.join(outDir, file) });
      console.log(`     ${file}`);
    },
    // A fresh id token for this page's own signed-in session (from the stored refresh token), as the app gets one.
    async idToken() {
      return page.evaluate(async (auth) => {
        // shared_preferences on the web stores each string JSON-encoded.
        let session = JSON.parse(localStorage.getItem('nouri-account.session') ?? '{}');
        if (typeof session === 'string') session = JSON.parse(session);
        const r = await fetch(`${auth}/securetoken.googleapis.com/v1/token?key=demo-key`, {
          method: 'POST',
          headers: { 'content-type': 'application/x-www-form-urlencoded' },
          body: `grant_type=refresh_token&refresh_token=${encodeURIComponent(session.refresh)}`,
        });
        return (await r.json()).id_token;
      }, auth);
    },
    // GET [pathname] from this page with this page's own session: {status, error}.
    async read(pathname) {
      const token = await d.idToken();
      return page.evaluate(async ({ url, token }) => {
        const r = await fetch(url, { headers: { authorization: `Bearer ${token}` } });
        const body = await r.json().catch(() => ({}));
        return { status: r.status, error: body.error?.status ?? null, documents: body.documents?.length ?? null };
      }, { url: `${docs}/${pathname}`, token });
    },
  };
  return d;
}

// First-run setup, short (as tool/household_proof.mjs): name, birth date, Romania, the eating questions answered
// no. Ends on whatever screen setup leads to.
async function setup(d, who) {
  await d.tap('English', { exact: true });
  await d.tap('Continue', { exact: true });
  // S5b: the emulator build asks first whether this is a new setup.
  await d.tap('New to Nouri');
  await d.type(0, who);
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
  await d.tap('Start using Nouri', { wait: 2500 });
}

async function signUp(d, email) {
  await d.tap('Me', { exact: true });
  for (let i = 0; i < 12 && !(await d.sees('Sign in with email and password')); i++) await d.scroll(300);
  await d.tap('Sign in with email and password');
  await d.tap('New account', { exact: true });
  await d.type(0, email);
  await d.type(1, 'proof-secret-1');
  await d.tap('Create the account', { exact: true, wait: 3000 });
  // The sync offer: left off (households need an account, not sync).
  await d.tap('Not now', { exact: true, wait: 1500 });
}

const stored = (page, key) => page.evaluate((key) => localStorage.getItem(`nouri.${key}`), key);

const server = await serve({ dir: buildDir, base, port: Number(process.env.NOURI_PROOF_PORT ?? 0) });
const browser = await chromium.launch();
try {
  await mkdir(outDir, { recursive: true });
  for (const f of await readdir(outDir)) if (/^f3-household-.*\.png$/.test(f)) await rm(path.join(outDir, f));
  await emulatorReset();

  const contexts = {};
  // A page in [name]'s browser context (its own storage; a second page of the same name is the same phone).
  const open = async (name, fragment = '/today') => {
    let context = contexts[name];
    if (!context) {
      context = contexts[name] = await browser.newContext({ viewport, deviceScaleFactor: 1 });
      if (authPort !== 9099 || firestorePort !== 8080) {
        await context.route(/^http:\/\/127\.0\.0\.1:(9099|8080)\//, async (route) => {
          const url = route.request().url().replace(builtAuth, auth).replace(builtFirestore, firestore);
          try {
            await route.fulfill({ response: await route.fetch({ url }) });
          } catch {
            await route.abort('connectionrefused');
          }
        });
      }
    }
    const page = await context.newPage();
    page.on('console', (msg) => {
      if (msg.type() === 'error' && !msg.text().startsWith('Failed to load resource')) failures.push(`${name} console: ${msg.text()}`);
    });
    page.on('pageerror', (err) => failures.push(`${name} page error: ${err}`));
    page.on('requestfailed', (r) => {
      if (offlinePages.has(name) && r.url().startsWith(builtFirestore)) return;
      failures.push(`${name} request failed: ${r.url()} ${r.failure()?.errorText ?? ''}`);
    });
    page.on('response', async (r) => {
      if (r.status() < 400) return;
      const url = r.url();
      if (url.startsWith(builtAuth) || url.startsWith(builtFirestore)) {
        console.log(`     (${name}: emulator answered ${r.status()} to ${r.request().method()} ${url.replace(/\?.*/, '').split('/').slice(-3).join('/')})`);
      } else {
        failures.push(`${name} HTTP ${r.status()}: ${url}`);
      }
    });
    const d = device(page, name);
    d.goto = async (f) => {
      await page.goto(`${baseUrl(server)}${base}#${f}`, { waitUntil: 'networkidle' });
      await d.ready();
    };
    d.offline = async () => {
      offlinePages.add(name);
      await page.route(`${builtFirestore}/**`, (r) => r.abort('internetdisconnected'));
    };
    await d.goto(fragment);
    return d;
  };
  const shotOf = (d) => async (label) => {
    const file = `f3-household-${d.name.toLowerCase()}-${label}.png`;
    await d.page.screenshot({ path: path.join(outDir, file) });
    console.log(`     ${file}`);
  };

  // ---- 1. A: a household with one shared line ----
  const a = await open('A');
  const aShot = shotOf(a);
  await setup(a, 'Ana');
  check(await a.sees('Today'), 'A: setup finished, Today shows');
  await signUp(a, 'ana.f3@example.org');
  await a.goto('/household');
  await a.page.waitForTimeout(2000);
  await a.type(0, 'Acasă');
  await a.tap('Start a household', { last: true });
  await a.tap('I agree to share this with the household');
  await a.tap('Start the household', { exact: true, wait: 3000 });
  check(await a.waitFor('Ana (you)'), 'A: the household exists');
  const hid = (await owner('households'))?.documents?.[0]?.name.split('/').pop();

  // Item 3 of F3: deleting an eater card asks first.
  await a.tap('Add an eater card');
  await a.type(0, 'Mia');
  await a.tap('Save on this phone', { exact: true });
  await a.tap("Delete Mia's card from this phone", { exact: true });
  check(await a.waitFor("Delete Mia's card?", 5000), 'A: deleting an eater card asks first');
  await aShot('delete-eater-confirm');
  await a.tap('Keep it', { exact: true });
  check(await a.sees('Mia, 5-9'), 'A: "Keep it" keeps the card');
  await a.tap("Delete Mia's card from this phone", { exact: true });
  await a.tap('Delete', { exact: true });
  check(!(await a.sees('Mia, 5-9')), 'A: "Delete" deletes it');
  await a.top();

  await a.goto('/shop');
  await a.page.waitForTimeout(2000);
  await a.tap('Choose what to share');
  const switches = await a.page.evaluate(() =>
    [...document.querySelectorAll('flt-semantics')].map((e) => e.getAttribute('aria-label') || '').filter((t) => t.startsWith('Share ')));
  const lines = switches.slice(0, 2).map((t) => t.replace(/^Share /, '').replace(/ with the household$/, ''));
  await a.tap(`Share ${lines[0]} with the household`, { wait: 1500 });
  await a.tap('Close', { exact: true, wait: 1500 });
  const listNow = async () => (await owner(`households/${hid}/list`))?.documents ?? [];
  const byName = async (name) => (await listNow()).find((d) => d.fields.name.stringValue === name);
  check(Boolean(await byName(lines[0])), `server: ${lines[0]} is shared`);

  // ---- offline: a tick and a share ----
  await a.offline();
  await a.tap(`Bought (shared): ${lines[0]}`, { wait: 2000 });
  await a.tap('Choose what to share');
  await a.tap(`Share ${lines[1]} with the household`, { wait: 2000 });
  await a.tap('Close', { exact: true, wait: 1500 });
  await a.top();
  check(await a.isOn(`Bought (shared): ${lines[0]}`), 'A offline: the tick shows');
  check(await a.sees(`Bought (shared): ${lines[1]}`), 'A offline: the second line shows as shared');
  check(await a.waitFor('2 changes wait for a connection', 5000), 'A offline: the note says 2 changes wait');
  check(!(await a.sees('Keep Nouri open')), 'A offline: no "Keep Nouri open" any more');
  check((await byName(lines[0])).fields.ticked.booleanValue === false && !(await byName(lines[1])),
    'server: neither change has arrived');
  check((await stored(a.page, 'householdOutbox'))?.includes(lines[1]) === true, 'A: the waiting changes are stored on the phone');
  await aShot('offline-waiting');

  // ---- reload, still offline ----
  await a.page.reload({ waitUntil: 'networkidle' });
  await a.ready();
  await a.goto('/shop');
  await a.page.waitForTimeout(2500);
  check(await a.waitFor('2 changes wait for a connection', 8000), 'A after a reload, offline: the 2 changes still wait');
  check(await a.sees(`Bought (shared): ${lines[1]}`), 'A after a reload, offline: the waiting share still shows');
  check(await a.sees("The shared list hasn't been read yet"), 'A after a reload, offline: it says the rest is not read yet');
  check((await byName(lines[0])).fields.ticked.booleanValue === false, 'server: still nothing arrived');
  await aShot('offline-after-reload');

  // ---- closed, then opened again online, no tap ----
  await a.page.close();
  offlinePages.delete('A');
  const a2 = await open('A', '/today');
  let arrived = false;
  for (let i = 0; i < 15 && !arrived; i++) {
    const first = await byName(lines[0]);
    arrived = first?.fields.ticked.booleanValue === true && Boolean(await byName(lines[1]));
    if (!arrived) await a2.page.waitForTimeout(1000);
  }
  check(arrived, 'server: the tick and the share arrived after Nouri was opened again online, with no tap');
  check((await stored(a2.page, 'householdOutbox')) === null, 'A: the stored queue is gone once sent');
  const second = await byName(lines[1]);
  const secondFields = JSON.stringify(second.fields);
  check(!secondFields.includes('Ana') && !secondFields.includes(await uidOf('ana.f3@example.org')),
    `server: the replayed share names nobody (${Object.keys(second.fields).sort().join(', ')})`);
  await a2.goto('/shop');
  await a2.page.waitForTimeout(2000);
  check(!(await a2.sees('wait for a connection')) && !(await a2.sees('waits for a connection')), 'A: no waiting note');
  await shotOf(a2)('sent');

  // ---- 2. an invite link opened before setup ----
  await a2.goto('/household');
  await a2.page.waitForTimeout(2000);
  await a2.tap('Invite someone', { wait: 2500 });
  const code = (await owner('invites'))?.documents?.[0]?.name.split('/').pop();
  check(/^[A-Z2-7]{26}$/.test(code ?? ''), 'server: an invite exists');

  const b = await open('B', `/join/${code}`);
  const bShot = shotOf(b);
  check(await b.waitFor('English', 8000), 'B (fresh phone): the join link opens setup first');
  check((await stored(b.page, 'pendingInvite'))?.includes(code) === true, 'B: the invite is kept on the phone');
  await setup(b, 'Bogdan');
  check(await b.waitFor('Join a household', 8000), 'B: when setup ends, the join screen opens');
  check(await b.sees('Nouri keeps this invite on this phone'), 'B: not signed in, it says the invite is kept');
  await bShot('after-setup');
  await b.goto('/me');
  await signUp(b, 'bogdan.f3@example.org');
  check(await b.waitFor('A household invite you opened is waiting', 8000), 'B: after signing up, Me offers the invite');
  await bShot('me-invite-waiting');
  await b.tap('Open the invite', { exact: true, wait: 2500 });
  check(await b.waitFor('Members see your name and initials', 8000), 'B: the consent screen opens');
  const bUid = await uidOf('bogdan.f3@example.org');
  check((await owner(`households/${hid}/members/${bUid}`)) === null, 'server: B is not a member before agreeing');
  await bShot('consent');
  await b.tap('I agree to share this with the household');
  await b.tap('Join the household', { exact: true, wait: 3500 });
  check(await b.waitFor('Bogdan (you)'), 'B: joined');
  const member = await owner(`households/${hid}/members/${bUid}`);
  check(Boolean(member?.fields?.consentAt?.timestampValue) && member?.fields?.invite?.stringValue === code,
    "server: B's member doc has the server-stamped consent and the invite");
  check((await stored(b.page, 'pendingInvite')) === null, 'B: the kept invite is forgotten once used');
  await b.goto('/me');
  check(!(await b.sees('Open the invite')), 'B: Me no longer offers it');
} finally {
  await browser.close();
  server.close();
}
if (failures.length) {
  console.error(`\n${failures.length} failed:\n${failures.join('\n')}`);
  process.exit(1);
}
console.log('\nHousehold F3 proof passed.');

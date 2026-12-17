// Phase 5 slice S5b browser proof: the account at setup (docs/phases/phase-5-sync.md, S5.1–S5.7), in the web build
// with NOURI_FIREBASE=emulator, served under /nouri/, against the Firebase Local Emulator Suite (project demo-nouri),
// each device a browser context of its own at 390 x 844.
//
//   A: Language → Start → "New to Nouri" → setup → Account step → email (new account) → the consent sheet: everyday
//      and every health kind, each with its own confirm → You're set → Today. The account holds A's profile.
//   B: Language → Start → "I already use Nouri on another device" → email sign-in → "Bring your data to this phone?"
//      → Bring my data → Consent (always, with "Set as in your account") → You're set straight after it (nothing else
//      asked) with "From your account" → Today, with A's profile on this phone and no first-sync question.
//   C: "New to Nouri" → setup → Account step → Later → Today: no sign-in account is created and no request reaches
//      either emulator from this browser.
//   D: a join link opened before setup, then "New to Nouri" and Later: You're set opens the join screen.
//   E: a join link opened before setup, then "I already use Nouri" (A's account) and Bring my data: You're set opens
//      the join screen with its consent; the invite was not used by the restore.
//   S5 review fixes:
//   F: Continue with Google at Start (a new Google account in the emulator chooser, a fresh browser): the sign-in is
//      followed up ("no Nouri data yet"), not dropped silently; then "Set up this phone" and a birth date under 16:
//      the too-young screen, and the empty account made in this setup is deleted from the Auth emulator.
//   G: email "New account" at Start, then under 16: the same, by email.
//   H: Google at Start again, the account's sync switched on on the server: "Try again" opens "Bring your data to
//      this phone?", whose everyday row is not a switch; "Set up this phone instead" leaves sync off on this phone.
//   T: Română, then the browser's Back while the Start sign-in sheet is open closes the sheet; signing in, closing the
//      restore sheet and "Sign out" keep the language chosen here.
//
// Screens go to docs/design/build-screens/phase5/s5-*.png. Fails on any console error, page error or unmet check.
// Each run uses its own emails (a run id), so it never needs to reset the emulators and two runs do not collide (X1).
//
// Usage (from the repo root):
//   (cd app && flutter build web --release --no-web-resources-cdn --base-href /nouri/ \
//      --dart-define=NOURI_FIREBASE=emulator -o build/web-emulator)
//   tool/firebase/emulators.sh exec "node tool/setup_account_proof.mjs"     (or with emulators already running)
// NOURI_PROOF_BUILD picks another build directory; NOURI_PROOF_PORT a fixed web server port.
import { createRequire } from 'node:module';
import { mkdir } from 'node:fs/promises';
import path from 'node:path';

import { baseUrl, root, serve } from './web_serve.mjs';

const { chromium } = createRequire(import.meta.url)('playwright');

const outDir = path.join(root, 'docs/design/build-screens/phase5');
const buildDir = path.resolve(root, process.env.NOURI_PROOF_BUILD ?? 'app/build/web-emulator');
const base = '/nouri/';
const viewport = { width: 390, height: 844 };
const project = 'demo-nouri';
const auth = 'http://127.0.0.1:9099';
const firestore = 'http://127.0.0.1:8080';
const docs = `${firestore}/v1/projects/${project}/databases/(default)/documents`;
const runId = `${Date.now().toString(36)}${Math.random().toString(36).slice(2, 6)}`;
const emailA = `ana.s5b.${runId}@example.org`;
const password = 'proof-secret-1';
// A household invite code (26 base32 characters), unique to this run.
const code = (runId.toUpperCase().replace(/[^A-Z2-7]/g, 'Q') + 'ABCDEFGHJKMNPQRSTVWXYZ2345').slice(0, 26);

const failures = [];
const check = (ok, what) => {
  if (!ok) failures.push(what);
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${what}`);
};

async function uidOf(mail) {
  const r = await fetch(`${auth}/identitytoolkit.googleapis.com/v1/projects/${project}/accounts:lookup`, {
    method: 'POST',
    headers: { authorization: 'Bearer owner', 'content-type': 'application/json' },
    body: JSON.stringify({ email: [mail] }),
  });
  return (await r.json()).users?.[0]?.localId ?? null;
}
// Every sign-in account in the emulator (its local ids), read with the owner token.
async function accountIds() {
  const r = await fetch(`${auth}/identitytoolkit.googleapis.com/v1/projects/${project}/accounts:batchGet?maxResults=1000`, {
    headers: { authorization: 'Bearer owner' },
  });
  if (!r.ok) throw new Error(`Listing the sign-in accounts answered ${r.status}`);
  return new Set(((await r.json()).users ?? []).map((u) => u.localId));
}
async function serverRecords(uid) {
  const r = await fetch(`${docs}/users/${uid}/records?pageSize=300`, { headers: { authorization: 'Bearer owner' } });
  const body = await r.json();
  return Object.fromEntries((body.documents ?? []).map((d) => [d.name.split('/').pop(), d.fields]));
}
async function ownerWrite(docPath, fields) {
  const r = await fetch(`${docs}/${docPath}`, {
    method: 'PATCH',
    headers: { authorization: 'Bearer owner', 'content-type': 'application/json' },
    body: JSON.stringify({ fields }),
  });
  if (!r.ok) throw new Error(`Could not write ${docPath}: ${r.status} ${await r.text()}`);
}
async function stored(page, key) {
  let value = await page.evaluate((k) => localStorage.getItem(k), key);
  try {
    while (typeof value === 'string') value = JSON.parse(value);
  } catch {
    return undefined;
  }
  return value?.data;
}

const labels = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics, header')].map((e) =>
    (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')));

function device(page, name) {
  const d = {
    page,
    name,
    async ready() {
      await page.waitForSelector('flutter-view', { timeout: 30000 });
      await page.waitForTimeout(2500);
      await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
      await page.waitForTimeout(800);
    },
    hash: () => decodeURIComponent(new URL(page.url()).hash),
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
            .filter((e) => (exact ? text(e) === label : text(e).startsWith(label)));
          const found = last ? all[all.length - 1] : all[0];
          if (!found) return null;
          const r = found.getBoundingClientRect();
          const y = r.top + Math.min(r.height / 2, 20);
          return { x: r.left + r.width / 2, y, visible: y > 0 && y < innerHeight - 10, below: y >= innerHeight / 2 };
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
        const value = await page.evaluate(() => document.activeElement?.value ?? null);
        if (value === text || attempt >= 3) return;
        await page.waitForTimeout(800);
      }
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
    async shot(file) {
      await page.screenshot({ path: path.join(outDir, file) });
      console.log(`     ${file}`);
    },
  };
  return d;
}

// The rest of setup after Start's "New to Nouri", as a man who answers the eating questions no, up to the Account
// step.
async function setupToAccount(d, name) {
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
  check(await d.waitFor('Keep your data in an account?', 5000), `${d.name}: the Account step comes after Reminders`);
}

async function signInWithEmail(d, mail, { create = false } = {}) {
  if (create) await d.tap('New account', { exact: true });
  await d.type(0, mail);
  await d.type(1, password);
  // "Sign in" is also the sheet's first segment: the button is the last one.
  await d.tap(create ? 'Create the account' : 'Sign in', { exact: true, wait: 2500, last: true });
}

const server = await serve({ dir: buildDir, base, port: Number(process.env.NOURI_PROOF_PORT ?? 0) });
const url = `${baseUrl(server)}${base}`;
const browser = await chromium.launch();
const errors = [];
await mkdir(outDir, { recursive: true });
// Reads of documents that do not exist yet answer 404, and the browser logs each as "Failed to load resource" without
// the address. Those are allowed only when every failed response of the run was to an emulator (logged above each).
const failedElsewhere = [];

async function newDevice(name, { requests } = {}) {
  const context = await browser.newContext({ viewport, deviceScaleFactor: 1 });
  const page = await context.newPage();
  page.on('console', (m) => {
    if (m.type() === 'error' && !m.text().startsWith('Failed to load resource')) errors.push(`${name} console: ${m.text()}`);
  });
  page.on('pageerror', (e) => errors.push(`${name} page error: ${e}`));
  page.on('response', (r) => {
    if (r.status() < 400) return;
    console.log(`     (${name}: ${r.status()} ${r.request().method()} ${r.url()})`);
    if (!/^http:\/\/127\.0\.0\.1:(9099|8080)\//.test(r.url())) failedElsewhere.push(`${name}: ${r.status()} ${r.url()}`);
  });
  if (requests) page.on('request', (r) => { if (/127\.0\.0\.1:(9099|8080)/.test(r.url())) requests.push(`${r.method()} ${r.url()}`); });
  return device(page, name);
}

try {
  const accountsBefore = await accountIds().catch(() => {
    throw new Error('The emulators do not answer: start them (tool/firebase/emulators.sh).');
  });

  // ---- A: New to Nouri, then an account at the end ----
  const a = await newDevice('A');
  await a.page.goto(`${url}#/setup/language`);
  await a.ready();
  await a.tap('English', { exact: true });
  await a.tap('Continue', { exact: true });
  check(a.hash() === '#/setup/start', 'A: Language leads to Start');
  check(await a.sees('Have you used Nouri before?'), 'A: Start asks "Have you used Nouri before?"');
  check(await a.sees('New to Nouri') && await a.sees('I already use Nouri on another device'), 'A: both choices offered');
  await a.shot('s5-start.png');
  await a.tap('New to Nouri');
  check(a.hash() === '#/setup/welcome', 'A: "New to Nouri" goes on to Welcome');
  await a.tap('Back', { exact: true });
  check(a.hash() === '#/setup/start', 'A: Back from Welcome returns to Start');
  await a.tap('New to Nouri');
  await setupToAccount(a, 'Ana');
  await a.shot('s5-account.png');
  await a.tap('Use email', { exact: true });
  await signInWithEmail(a, emailA, { create: true });
  check(await a.waitFor('Sync between your devices?', 8000), 'A: signing in opens the consent sheet');
  await a.shot('s5-account-consent.png');
  for (const kind of ['Body', 'Conditions, medicines and eating answers', 'Food, allergies and beliefs', 'Day notes and chat']) {
    await a.tap(kind);
    await a.tap('Sync it', { exact: true });
  }
  await a.tap('Turn on sync', { exact: true, wait: 4000 });
  check(await a.waitFor("You're set, Ana", 10000), "A: after the consent sheet, You're set");
  await a.tap('Start using Nouri', { wait: 2500 });
  check(a.hash() === '#/today', 'A: setup ends on Today');
  const uidA = await uidOf(emailA);
  check(Boolean(uidA), 'A: the emulator holds the new account');
  let recordsA = {};
  for (let i = 0; i < 20 && !recordsA.profile; i++) {
    await a.page.waitForTimeout(1000);
    recordsA = await serverRecords(uidA);
  }
  check(Boolean(recordsA.profile), "server: A's profile is in the account");
  check((recordsA.profile?.data?.stringValue ?? '').includes('"name":"Ana"'), "server: A's profile carries A's name");
  check((recordsA.profile?.data?.stringValue ?? '').includes('"sex":"male"'), 'server: with Body on, the sex is in the account');

  // ---- B: I already use Nouri → sign in → restore ----
  const b = await newDevice('B');
  await b.page.goto(`${url}#/setup/language`);
  await b.ready();
  await b.tap('English', { exact: true });
  await b.tap('Continue', { exact: true });
  await b.tap('I already use Nouri on another device');
  check(await b.sees('Sign in to bring your data'), 'B: the sign-in sheet opens');
  await b.shot('s5-start-signin.png');
  await b.tap('Sign in with email', { exact: true });
  await signInWithEmail(b, emailA);
  check(await b.waitFor('Bring your data to this phone?', 10000), 'B: "Bring your data to this phone?" after sign-in');
  check(await b.sees('On in your account'), "B: the switches are pre-set from the account and say so");
  await b.shot('s5-restore-sheet.png');
  await b.tap('Bring my data', { exact: true, wait: 4000 });
  check(await b.waitFor('Set as in your account', 15000), 'B: Consent is shown after the restore, "Set as in your account"');
  check(b.hash() === '#/setup/consent', 'B: the first step after the restore is Consent');
  check(!(await b.sees('Your account already has data')), 'B: no first-sync question');
  await b.shot('s5-restore-consent.png');
  await b.tap('Continue', { exact: true });
  check(b.hash() === '#/setup/done', "B: with every kind synced, only Consent was asked, then You're set");
  check(await b.sees('From your account'), `B: You're set has the "From your account" block`);
  check(await b.sees('Nouri is for people 16 and over: checked with the birth date in your account.'), 'B: the age check is stated');
  await b.shot('s5-done-restored.png');
  await b.tap('Start using Nouri', { wait: 2500 });
  check(b.hash() === '#/today', 'B: Today after "Start using Nouri"');
  const profileB = await stored(b.page, 'nouri.profile');
  check(profileB?.name === 'Ana' && profileB?.sex === 'male' && profileB?.birthDate?.startsWith('1990-05-01'), "B: A's profile is on this phone");
  check(profileB?.eatingScreen != null, "B: the eating answers came with the Conditions kind");
  check((await stored(b.page, 'nouri.setupRestore')) === undefined, 'B: the setup state is gone once setup ended here');

  // ---- C: New to Nouri → Later: nothing reaches the server ----
  const requestsC = [];
  const c = await newDevice('C', { requests: requestsC });
  await c.page.goto(`${url}#/setup/language`);
  await c.ready();
  await c.tap('English', { exact: true });
  await c.tap('Continue', { exact: true });
  await c.tap('New to Nouri');
  await setupToAccount(c, 'Cora');
  await c.tap('Later (Me › Account)', { exact: true });
  check(await c.sees("You're set, Cora"), "C: Later goes on to You're set");
  await c.tap('Start using Nouri', { wait: 2500 });
  check(c.hash() === '#/today', 'C: Today');
  await c.page.waitForTimeout(3000);
  check(requestsC.length === 0, `C: no request reached either emulator (${requestsC.length}${requestsC.length ? `: ${requestsC.slice(0, 3).join(', ')}` : ''})`);
  const madeHere = [...(await accountIds())].filter((id) => !accountsBefore.has(id));
  check(madeHere.length === 1 && madeHere[0] === uidA, `server: only A made a sign-in account, C made none (${madeHere.length} new)`);
  check(!(await c.page.evaluate(() => Object.keys(localStorage).some((k) => k.startsWith('nouri-account.session')))), 'C: no session stored');

  // ---- an invite for D and E (written with the owner token, as A's household would) ----
  const hid = `s5b${runId}`;
  await ownerWrite(`households/${hid}`, {
    name: { stringValue: 'Proof household' },
    createdBy: { stringValue: uidA },
    createdAt: { timestampValue: new Date().toISOString() },
    hidePrices: { booleanValue: false },
  });
  await ownerWrite(`invites/${code}`, {
    householdId: { stringValue: hid },
    createdBy: { stringValue: uidA },
    expiresAt: { timestampValue: new Date(Date.now() + 86400000).toISOString() },
  });

  // ---- D: join link → New → Later → the join screen ----
  const d = await newDevice('D');
  await d.page.goto(`${url}#/join/${code}`);
  await d.ready();
  check(d.hash() === '#/setup/language', 'D: a join link before setup opens setup');
  await d.tap('English', { exact: true });
  await d.tap('Continue', { exact: true });
  check(await d.sees('You opened a household invite'), 'D: Start says the invite waits');
  await d.shot('s5-start-invite.png');
  await d.tap('New to Nouri');
  await setupToAccount(d, 'Dan');
  check(await d.sees('To join the household you were invited to, you need an account.'), 'D: the Account step names the invite');
  await d.tap('Later (Me › Account)', { exact: true });
  await d.tap('Start using Nouri', { wait: 2500 });
  check(d.hash() === `#/join/${code}`, "D: You're set opens the kept invite");
  check(await d.waitFor('sign in first', 6000), 'D: signed out, the join screen asks to sign in and keeps the invite');
  await d.shot('s5-join-after-new.png');

  // ---- E: join link → I already use Nouri → restore → the join screen ----
  const e = await newDevice('E');
  await e.page.goto(`${url}#/join/${code}`);
  await e.ready();
  await e.tap('English', { exact: true });
  await e.tap('Continue', { exact: true });
  await e.tap('I already use Nouri on another device');
  await e.tap('Sign in with email', { exact: true });
  await signInWithEmail(e, emailA);
  check(await e.waitFor('Bring your data to this phone?', 10000), 'E: the restore sheet');
  await e.tap('Bring my data', { exact: true, wait: 4000 });
  check(await e.waitFor('Set as in your account', 15000), 'E: Consent after the restore');
  check((await stored(e.page, 'nouri.pendingInvite'))?.code === code, 'E: the restore did not use the invite');
  // A reload after the restore stays in setup (S5.6, R1): the restored completedOn does not end it.
  await e.page.reload();
  await e.ready();
  check(e.hash() === '#/setup/consent', 'E: a reload after the restore resumes at Consent, not Today');
  await e.tap('Continue', { exact: true });
  await e.tap('Start using Nouri', { wait: 3000 });
  check(e.hash() === `#/join/${code}`, "E: You're set opens the kept invite");
  check(await e.waitFor('Someone invited you to their household', 8000), 'E: signed in, the join screen asks for consent first');
  await e.shot('s5-join-after-restore.png');

  // ---- S5 review fixes ----
  const toStart = async (dev, language = 'English') => {
    await dev.page.goto(`${url}#/setup/language`);
    await dev.ready();
    await dev.tap(language, { exact: true });
    await dev.tap('Continue', { exact: true });
  };
  const googleAtStart = async (dev, mail) => {
    await dev.tap('I already use Nouri on another device');
    await dev.tap('Continue with Google', { exact: true });
    check(await dev.waitFor('Choose a test Google account', 5000), `${dev.name}: the emulator's Google chooser opens`);
    await dev.type(0, mail);
    await dev.tap('Continue with this email', { exact: true, wait: 3000 });
  };
  const underSixteen = async (dev, name) => {
    await dev.tap('Set up this phone', { exact: true, wait: 2000 });
    check(dev.hash() === '#/setup/welcome', `${dev.name}: "Set up this phone" goes on to Welcome`);
    await dev.type(0, name);
    await dev.tap('Continue', { exact: true });
    await dev.type(0, '1');
    await dev.type(1, '5');
    await dev.type(2, '2015');
    await dev.tap('Continue', { exact: true, wait: 4000 });
    check(await dev.waitFor('Nouri is for people 16 and over', 8000), `${dev.name}: under 16, the too-young screen`);
  };

  // F: Google at Start, a new account, under 16.
  const emailF = `gil.s5fix.${runId}@example.com`;
  const f = await newDevice('F');
  await toStart(f);
  await googleAtStart(f, emailF);
  check(await f.waitFor('Your account has no Nouri data yet', 10000), 'F: Google at Start is followed up, not dropped silently');
  check((await stored(f.page, 'nouri.setupRestore'))?.stage === 'noData', 'F: the setup state says the account has no data');
  const uidF = await uidOf(emailF);
  check(Boolean(uidF), 'F: the emulator holds the new Google account');
  await f.shot('s5-google-start-nodata.png');
  await underSixteen(f, 'Fay');
  let goneF = false;
  for (let i = 0; i < 10 && !goneF; i++) {
    goneF = (await uidOf(emailF)) === null;
    if (!goneF) await f.page.waitForTimeout(800);
  }
  check(goneF, 'F: the empty Google account made in this setup is deleted from the Auth emulator');
  check(await f.waitFor('Nouri has not kept your date of birth or anything else about you.', 5000), 'F: the too-young screen says nothing was kept, which is true');
  check(!(await f.page.evaluate(() => Object.keys(localStorage).some((k) => k.startsWith('nouri-account.session')))), 'F: no session stored');

  // G: email "New account" at Start, under 16.
  const emailG = `fay.s5fix.${runId}@example.org`;
  const g = await newDevice('G');
  await toStart(g);
  await g.tap('I already use Nouri on another device');
  await g.tap('Sign in with email', { exact: true });
  await signInWithEmail(g, emailG, { create: true });
  check(await g.waitFor('Your account has no Nouri data yet', 10000), 'G: a new email account has no data');
  check(Boolean(await uidOf(emailG)), 'G: the emulator holds the new email account');
  await underSixteen(g, 'Fay');
  let goneG = false;
  for (let i = 0; i < 10 && !goneG; i++) {
    goneG = (await uidOf(emailG)) === null;
    if (!goneG) await g.page.waitForTimeout(800);
  }
  check(goneG, 'G: the empty email account made in this setup is deleted from the Auth emulator');
  await g.shot('s5-too-young-deleted.png');

  // H: Google at Start, then the account's sync is on: the restore sheet, everyday not a switch, then "instead".
  const emailH = `hal.s5fix.${runId}@example.com`;
  const h = await newDevice('H');
  await toStart(h);
  await googleAtStart(h, emailH);
  check(await h.waitFor('Your account has no Nouri data yet', 10000), 'H: Google at Start is followed up');
  const uidH = await uidOf(emailH);
  await ownerWrite(`users/${uidH}`, {
    createdAt: { timestampValue: new Date().toISOString() },
    syncConsentAt: { timestampValue: new Date().toISOString() },
    healthSyncConsent: { booleanValue: false },
    healthKinds: { arrayValue: { values: [{ stringValue: 'body' }] } },
    healthKindsAt: { timestampValue: new Date(Date.now() + 1000).toISOString() },
  });
  await h.tap('Try again', { exact: true, wait: 3000 });
  check(await h.waitFor('Bring your data to this phone?', 10000), 'H: with sync on in the account, the restore sheet opens');
  const everydaySwitch = await h.page.evaluate(() =>
    [...document.querySelectorAll('flt-semantics[role="switch"]')].some((e) => (e.getAttribute('aria-label') || e.textContent || '').trim().startsWith('Everyday data')));
  check(!everydaySwitch, 'H: the everyday row is not a switch');
  check(await h.sees('Change any health kind here'), 'H: the subtitle offers the health kinds only');
  check(await h.sees('needed to bring anything here'), 'H: the everyday row says why it is on');
  await h.shot('s5-restore-sheet-fixed.png');
  await h.tap('Set up this phone instead', { exact: true, wait: 2500 });
  check(h.hash() === '#/setup/welcome', 'H: "Set up this phone instead" goes on to Welcome');
  const syncH = await h.page.evaluate(() => localStorage.getItem('nouri-account.sync'));
  check(!syncH || !JSON.parse(syncH).deviceOn, `H: sync is off on this phone (${syncH})`);
  check((await stored(h.page, 'nouri.setupRestore'))?.stage === 'declined', 'H: the setup state says declined');

  // T: Română; the browser's Back with the sign-in sheet open; sign out keeps the language.
  const t = await newDevice('T');
  await toStart(t, 'Română');
  await t.tap('I already use Nouri on another device');
  check(await t.sees('Sign in to bring your data'), 'T: the sign-in sheet opens');
  await t.page.goBack();
  await t.page.waitForTimeout(1500);
  check(t.hash() === '#/setup/language', 'T: the browser\'s Back returns to Language');
  check(!(await t.sees('Sign in to bring your data')), 'T: the sign-in sheet closed with it');
  await t.shot('s5-back-sheet-closed.png');
  await t.tap('Continue', { exact: true });
  await t.tap('I already use Nouri on another device');
  await t.tap('Sign in with email', { exact: true });
  await signInWithEmail(t, emailA);
  check(await t.waitFor('Bring your data to this phone?', 10000), 'T: the restore sheet');
  await t.page.keyboard.press('Escape');
  await t.page.waitForTimeout(1200);
  if (await t.sees('Bring your data to this phone?')) {
    await t.page.mouse.click(viewport.width / 2, 20);
    await t.page.waitForTimeout(1200);
  }
  await t.tap('Sign out', { exact: true, wait: 2500 });
  check(!(await t.page.evaluate(() => Object.keys(localStorage).some((k) => k.startsWith('nouri-account.session')))), 'T: signed out');
  check((await stored(t.page, 'nouri.settings'))?.language === 'romanian', 'T: the language chosen here is kept through sign-out');
} catch (err) {
  failures.push(`threw: ${err.stack ?? err}`);
  console.log(`FAIL threw: ${err.stack ?? err}`);
} finally {
  await browser.close();
  server.close();
}

for (const e of [...errors, ...failedElsewhere]) console.log(`ERR  ${e}`);
if (failedElsewhere.length) failures.push(`${failedElsewhere.length} failed requests outside the emulators`);
if (errors.length) failures.push(`${errors.length} console or page errors`);
console.log(failures.length ? `\nFAILED: ${failures.length}` : '\nAll checks passed.');
process.exit(failures.length ? 1 : 0);

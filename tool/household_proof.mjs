// Phase 5 browser proof of households (docs/phases/phase-5-sync.md, done
// criterion 4): the web build with NOURI_FIREBASE=emulator, served under
// /nouri/, against the Firebase Local Emulator Suite (project demo-nouri,
// firebase/firestore.rules), with TWO browser contexts as two people, each
// with its own browser storage, on a 390 x 844 screen.
//
//   A: setup, creates an account, turns sync on (so A has private records on
//      the server), starts a household (consent), makes an invite (code and
//      link), shares two lines of the shopping list (the rest stay private).
//   B: setup, own account (sync left off), opens the invite link, sees the
//      consent screen, joins; sees the shared list, ticks an item.
//   A: the tick arrives, with no name on it (checked on the server document).
//   B: tries to read A's private records with B's own session from B's page:
//      permission denied (while the same token reads the shared list: 200).
//   B: leaves (no reason asked); the same read of the shared list is now
//      denied, and B's Shop shows no shared list. A sees B gone.
// Added by the review of A4: an eater card stays off the server until shared
// and can be deleted from the phone; B, already in a household, cannot open
// another join; a tick made without a connection shows, says it waits, and
// reaches the server once the connection is back; every button, switch and
// tick on the household screens is at least 44 px.
//
// Screenshots go to docs/design/build-screens/phase5/household-*.png. Fails
// on any console error, page error or unmet check.
//
// Usage (from the repo root):
//   (cd app && flutter build web --release --no-web-resources-cdn --base-href /nouri/ \
//      --dart-define=NOURI_FIREBASE=emulator -o build/web-emulator)
//   tool/firebase/emulators.sh exec "node tool/household_proof.mjs"   (or with emulators already running)
import { createRequire } from 'node:module';
import { mkdir, readdir, rm } from 'node:fs/promises';
import path from 'node:path';

import { baseUrl, root, serve } from './web_serve.mjs';

const { chromium } = createRequire(import.meta.url)('playwright');

const outDir = path.resolve(root, process.env.NOURI_PROOF_OUT ?? 'docs/design/build-screens/phase5');
const buildDir = path.resolve(root, process.env.NOURI_PROOF_BUILD ?? 'app/build/web-emulator');
const base = '/nouri/';
const viewport = { width: 390, height: 844 };
// The build calls 9099 / 8080 (fixed at build time). NOURI_PROOF_AUTH_PORT / NOURI_PROOF_FIRESTORE_PORT point the
// proof at emulators on other ports: each browser context then forwards the build's requests there (F3).
const authPort = Number(process.env.NOURI_PROOF_AUTH_PORT ?? 9099);
const firestorePort = Number(process.env.NOURI_PROOF_FIRESTORE_PORT ?? 8080);
const builtAuth = 'http://127.0.0.1:9099';
const builtFirestore = 'http://127.0.0.1:8080';
const auth = `http://127.0.0.1:${authPort}`;
const firestore = `http://127.0.0.1:${firestorePort}`;
const project = 'demo-nouri';
const docs = `${firestore}/v1/projects/${project}/databases/(default)/documents`;

const failures = [];
// While a page is cut off from the emulators on purpose (the offline tick), its failed requests are expected.
const offlinePages = new Set();
const check = (ok, what) => {
  if (!ok) failures.push(what);
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${what}`);
};

async function emulatorReset() {
  const a = await fetch(`${auth}/emulator/v1/projects/${project}/accounts`, { method: 'DELETE' });
  const f = await fetch(`${firestore}/emulator/v1/projects/${project}/databases/(default)/documents`, { method: 'DELETE' });
  if (!a.ok || !f.ok) throw new Error('Could not reset the emulators: are they running (tool/firebase/emulators.sh)?');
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

// First-run setup, short (as tool/sync_proof.mjs): name, birth date, Romania, the eating questions answered no.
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
  await d.tap('Start using Nouri');
  check(await d.sees('Today'), `${d.name}: setup finished, Today shows`);
}

async function signUp(d, email, { sync }) {
  await d.tap('Me', { exact: true });
  for (let i = 0; i < 12 && !(await d.sees('Sign in with email and password')); i++) await d.scroll(300);
  await d.tap('Sign in with email and password');
  await d.tap('New account', { exact: true });
  await d.type(0, email);
  await d.type(1, 'proof-secret-1');
  await d.tap('Create the account', { exact: true, wait: 3000 });
  if (sync) {
    await d.tap('Turn on sync', { exact: true, wait: 4000 });
    check(await d.waitFor('Synced at'), `${d.name}: sync on`);
  } else {
    await d.tap('Not now', { exact: true, wait: 1500 });
  }
}

// Opens Household by its address (a reload: the session and records come back from the browser's storage).
async function openHousehold(d) {
  await d.goto('/household');
  await d.page.waitForTimeout(2000);
}

const server = await serve({ dir: buildDir, base, port: Number(process.env.NOURI_PROOF_PORT ?? 0) });
const browser = await chromium.launch();
try {
  await mkdir(outDir, { recursive: true });
  for (const f of await readdir(outDir)) if (/^household-.*\.png$/.test(f)) await rm(path.join(outDir, f));
  await emulatorReset();

  const open = async (name) => {
    const context = await browser.newContext({ viewport, deviceScaleFactor: 1 });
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
    const page = await context.newPage();
    // Error answers from the emulators are expected here (a 404 for a document that does not exist yet, and the
    // permission-denied reads this proof makes on purpose); the browser logs each as "Failed to load resource".
    // Any error answer from the app's own server fails the proof.
    page.on('console', (msg) => {
      if (msg.type() === 'error' && !msg.text().startsWith('Failed to load resource')) failures.push(`${name} console: ${msg.text()}`);
    });
    page.on('pageerror', (err) => failures.push(`${name} page error: ${err}`));
    page.on('requestfailed', (r) => {
      if (offlinePages.has(name) && (r.url().startsWith(builtFirestore) || r.url().startsWith(firestore))) return;
      failures.push(`${name} request failed: ${r.url()} ${r.failure()?.errorText ?? ''}`);
    });
    page.on('response', async (r) => {
      if (r.status() < 400) return;
      const url = r.url();
      if ([auth, firestore, builtAuth, builtFirestore].some((u) => url.startsWith(u))) {
        console.log(`     (${name}: emulator answered ${r.status()} to ${r.request().method()} ${url.replace(/\?.*/, '').split('/').slice(-3).join('/')})`);
      } else {
        failures.push(`${name} HTTP ${r.status()}: ${url}`);
      }
    });
    const d = device(page, name);
    d.goto = async (fragment) => {
      await page.goto(`${baseUrl(server)}${base}#${fragment}`, { waitUntil: 'networkidle' });
      await d.ready();
    };
    await d.goto('/today');
    return d;
  };

  // ---- A: account with sync, a household, an invite, two shared lines ----
  const a = await open('A');
  await setup(a, 'Ana');
  await signUp(a, 'ana.household@example.org', { sync: true });
  const aUid = await uidOf('ana.household@example.org');
  const aRecords = await owner(`users/${aUid}/records`);
  check((aRecords?.documents?.length ?? 0) > 0, `server: A has private records (${aRecords?.documents?.length ?? 0})`);

  await openHousehold(a);
  await a.expect('Start a household', 'A: no household yet; start or join offered');
  await a.shot('start');
  await a.type(0, 'Acasă');
  await a.tap('Start a household', { last: true });
  await a.expect('Members see your name and initials', 'A: the consent says what is shared');
  await a.expect('They never see your meals, numbers, weight', 'A: and what never is');
  await a.shot('create-consent');
  await a.tap('I agree to share this with the household');
  await a.tap('Start the household', { exact: true, wait: 3000 });
  check(await a.waitFor('Ana (you)'), 'A: the household exists, A is in it');
  const households = await owner('households');
  const hid = households?.documents?.[0]?.name.split('/').pop();
  check(Boolean(hid) && hid.startsWith(`${aUid}_`), `server: household id starts with A's uid (${hid})`);
  await a.shot('household');
  const smallA = await smallTargets(a.page);
  check(smallA.length === 0, `A: every target on Household is at least 44 px (${smallA.join('; ') || 'none smaller'})`);

  // Review of A4: an eater card stays on the phone until shared, and can be deleted from it.
  await a.tap('Add an eater card');
  await a.type(0, 'Mia');
  await a.tap('Save on this phone', { exact: true });
  check(await a.waitFor('Only on this phone', 5000), 'A: the eater card is kept on this phone');
  check(((await owner(`households/${hid}/eaters`))?.documents ?? []).length === 0, 'server: no eater card before sharing');
  await a.tap("Delete Mia's card from this phone", { exact: true });
  check(await a.waitFor("Delete Mia's card?", 5000), 'A: deleting the card asks first (F3)');
  await a.tap('Delete', { exact: true });
  check(!(await a.sees('Mia, 5-9')), 'A: the card is deleted from the phone');
  await a.top();

  await a.tap('Invite someone', { wait: 2500 });
  const invites = await owner('invites');
  const code = invites?.documents?.[0]?.name.split('/').pop();
  check(/^[A-Z2-7]{26}$/.test(code ?? ''), 'server: the invite code is 26 base32 characters (128 bits)');
  const expires = Date.parse(invites?.documents?.[0]?.fields?.expiresAt?.timestampValue ?? '');
  check(Math.abs(expires - Date.now() - 7 * 864e5) < 5 * 60e3, 'server: the invite expires in 7 days');
  check(await a.waitFor(`/nouri/#/join/${code}`, 5000), 'A: the sheet shows the /nouri/#/join/{code} link');
  check(await a.sees(code.match(/.{1,4}/g).join('-')), 'A: and the code in groups of four');
  await a.shot('invite');
  await a.tap('Close', { exact: true });

  await a.goto('/shop');
  await a.page.waitForTimeout(2000);
  await a.expect('Nothing shared yet', 'A: the shared list starts empty (every line private)');
  await a.tap('Choose what to share');
  await a.shot('private-shelf');
  const smallSheet = await smallTargets(a.page);
  check(smallSheet.length === 0, `A: every target on the share sheet is at least 44 px (${smallSheet.join('; ') || 'none smaller'})`);
  const switches = await a.page.evaluate(() =>
    [...document.querySelectorAll('flt-semantics')].map((e) => e.getAttribute('aria-label') || '').filter((t) => t.startsWith('Share ')));
  check(switches.length >= 3, `A: one switch per own line (${switches.length})`);
  const shared = switches.slice(0, 2).map((t) => t.replace(/^Share /, '').replace(/ with the household$/, ''));
  for (const s of shared) await a.tap(`Share ${s} with the household`, { wait: 1500 });
  await a.tap('Close', { exact: true, wait: 1500 });
  const list = await owner(`households/${hid}/list`);
  check((list?.documents ?? []).length === 2, `server: exactly the two chosen lines are shared (${shared.join(', ')})`);
  await a.top();
  await a.shot('shared-list');

  // ---- B: own account, the invite link, consent, join ----
  const b = await open('B');
  await setup(b, 'Bogdan');
  await signUp(b, 'bogdan.household@example.org', { sync: false });
  const bUid = await uidOf('bogdan.household@example.org');
  await b.goto(`/join/${code}`);
  check(await b.waitFor('Join a household'), 'B: the link opens the join screen');
  await b.expect('Members see your name and initials', 'B: the consent screen says what is shared');
  await b.expect('nobody is told why', 'B: and that leaving tells nobody why');
  check(!(await b.sees('Ana')), "B: nothing of the household is shown before joining");
  await b.shot('join-consent');
  const smallB = await smallTargets(b.page);
  check(smallB.length === 0, `B: every target on the join screen is at least 44 px (${smallB.join('; ') || 'none smaller'})`);
  check((await owner(`households/${hid}/members/${bUid}`)) === null, 'server: B is not a member before agreeing');
  await b.tap('I agree to share this with the household');
  await b.tap('Join the household', { exact: true, wait: 3500 });
  check(await b.waitFor('Bogdan (you)'), 'B: joined; the household shows');
  await b.expect('Ana', 'B: sees A in the members');
  const bMember = await owner(`households/${hid}/members/${bUid}`);
  check(Boolean(bMember?.fields?.consentAt?.timestampValue) && bMember?.fields?.invite?.stringValue === code,
    "server: B's member doc carries the server-stamped consent and the invite");
  await b.shot('joined');

  await b.goto('/shop');
  check(await b.waitFor(`Bought (shared): ${shared[0]}`), `B: sees the shared list (${shared[0]})`);
  await b.shot('shared-list');
  await b.tap(`Bought (shared): ${shared[0]}`, { wait: 2500 });
  check(await b.isOn(`Bought (shared): ${shared[0]}`), 'B: ticked');
  check(!(await b.isOn(`Bought (shared): ${shared[1]}`)), 'B: the other shared item is not ticked (the check can fail)');
  await b.shot('ticked');

  // ---- A: the tick arrives, nameless ----
  await a.page.bringToFront();
  await a.tap('Me', { exact: true });
  await a.tap('Shop', { exact: true, wait: 3000 }); // opening Shop reads the household again
  let arrived = false;
  for (let i = 0; i < 20 && !arrived; i++) {
    arrived = await a.isOn(`Bought (shared): ${shared[0]}`);
    if (!arrived) await a.page.waitForTimeout(1000);
  }
  check(arrived, "A: B's tick arrived");
  await a.top();
  await a.shot('tick-arrived');
  const item = (await owner(`households/${hid}/list`)).documents.find((d) => d.fields.ticked.booleanValue);
  const itemText = JSON.stringify(item);
  check(Object.keys(item.fields).sort().join(',') === 'amount,category,deleted,name,price,ticked,updatedAt'
    || Object.keys(item.fields).sort().join(',') === 'amount,category,deleted,name,ticked,updatedAt',
  `server: the item holds only list fields (${Object.keys(item.fields).sort().join(', ')})`);
  check(![bUid, 'Bogdan', 'bogdan'].some((s) => itemText.includes(s)), 'server: nothing on the item names who ticked');
  check(!(await a.sees('Bogdan ticked')) && !(await a.sees('by Bogdan')), 'A: the list names nobody');

  // ---- review of A4: B, already in a household, cannot start joining another ----
  await b.goto(`/join/${code}`);
  check(await b.waitFor('You are already in a household'), 'B: an invite link while in a household says to leave first');
  check(!(await b.sees('Join the household')), 'B: and offers no join');

  // ---- review of A4: a tick without a connection ----
  const itemId = (name) => (async () => (await owner(`households/${hid}/list`)).documents
    .find((d) => d.fields.name.stringValue === name).name.split('/').pop())();
  const secondId = await itemId(shared[1]);
  await b.goto('/shop');
  check(await b.waitFor(`Bought (shared): ${shared[1]}`), 'B: back on Shop');
  offlinePages.add('B');
  await b.page.route(`${builtFirestore}/**`, (r) => r.abort('internetdisconnected'));
  await b.tap(`Bought (shared): ${shared[1]}`, { wait: 2500 });
  check(await b.isOn(`Bought (shared): ${shared[1]}`), 'B offline: the tick shows');
  check(await b.waitFor('1 change waits for a connection', 5000), 'B offline: and says it waits for a connection');
  const unsent = await owner(`households/${hid}/list/${secondId}`);
  check(unsent.fields.ticked.booleanValue === false, 'server: the offline tick has not arrived');
  await b.shot('offline-tick');
  await b.page.unroute(`${builtFirestore}/**`);
  offlinePages.delete('B');
  // No tap, no screen change: the phone tries again by itself every few seconds while ticks wait (a tab that stays
  // open is not read again on return, and the 30 s poll is too slow for this).
  let sent = false;
  for (let i = 0; i < 12 && !sent; i++) {
    sent = (await owner(`households/${hid}/list/${secondId}`)).fields.ticked.booleanValue === true;
    if (!sent) await b.page.waitForTimeout(1000);
  }
  check(sent, 'server: the tick arrived within 12 s of the connection coming back, with no tap');
  check(!(await b.sees('waits for a connection')), 'B: the waiting note is gone');

  // ---- B cannot read A's private data ----
  const denied = await b.read(`users/${aUid}/records/profile`);
  check(denied.status === 403 && denied.error === 'PERMISSION_DENIED',
    `B's session reading A's private profile record: ${denied.status} ${denied.error}`);
  const deniedList = await b.read(`users/${aUid}/records`);
  check(deniedList.status === 403, `B's session listing A's private records: ${deniedList.status} ${deniedList.error}`);
  const deniedUser = await b.read(`users/${aUid}`);
  check(deniedUser.status === 403, `B's session reading A's account document: ${deniedUser.status} ${deniedUser.error}`);
  const allowed = await b.read(`households/${hid}/list`);
  check(allowed.status === 200 && allowed.documents === 2, `the same session reads the shared list: ${allowed.status}, ${allowed.documents} items`);

  // ---- B leaves ----
  await openHousehold(b);
  await b.tap('Leave the household');
  await b.expect('Nobody is told why', 'B: leaving asks no reason');
  check(!(await b.page.$$('input')).length || !(await b.page.evaluate(() => [...document.querySelectorAll('input, textarea')].some((e) => e.getBoundingClientRect().height > 0))),
    'B: no reason field');
  await b.shot('leave');
  await b.tap('Leave', { exact: true, wait: 3500 });
  check(await b.waitFor('Start a household'), 'B: out of the household');
  await b.shot('left');
  check((await owner(`households/${hid}/members/${bUid}`)) === null, "server: B's member doc is gone");
  const after = await b.read(`households/${hid}/list`);
  check(after.status === 403, `B's session reading the shared list after leaving: ${after.status} ${after.error}`);
  await b.goto('/shop');
  await b.page.waitForTimeout(2500);
  check(!(await b.sees('Bought (shared)')) && !(await b.sees('Shared with Acasă')), "B: Shop shows no shared list any more");
  await b.shot('shop-after-leaving');

  await a.page.bringToFront();
  await openHousehold(a);
  let gone = false;
  for (let i = 0; i < 10 && !gone; i++) {
    gone = (await a.sees('Ana (you)')) && !(await a.sees('Bogdan'));
    if (!gone) await a.page.waitForTimeout(1000);
  }
  check(gone, 'A: B is no longer among the members (read again when Household opens)');
  await a.shot('after-b-left');
} finally {
  await browser.close();
  server.close();
}
if (failures.length) {
  console.error(`\n${failures.length} failed:\n${failures.join('\n')}`);
  process.exit(1);
}
console.log('\nHousehold proof passed.');

// Audit pre-pass FSD-1 browser proof: the under-16 block holds in the default (family) build, served under /nouri/
// at 390 x 844. The audit's steps (tool/audit/probes/flow-setup-daily/s4.mjs): an adult date, on to Sex, in-app
// Back to the birth date, a 2012 date (the too-young screen), then the browser's back button four times and a typed
// #/setup/done. None of them may reach a step after the birth date, setup must not end, and no profile may be kept
// with a completedOn and no birth date. Also: a fresh browser's typed #/setup/done and #/today land on setup, and a
// reload of the too-young screen keeps it.
//
// Usage (from the repo root):
//   (cd app && flutter build web --release --no-web-resources-cdn --base-href /nouri/ -o build/web)
//   node tool/setup_guard_proof.mjs [--dir app/build/web]
import { createRequire } from 'node:module';
import path from 'node:path';

import { baseUrl, root, serve, webRoot } from './web_serve.mjs';

const { chromium } = createRequire(import.meta.url)('playwright');
const arg = (name, fallback) => {
  const i = process.argv.indexOf(name);
  return i >= 0 ? process.argv[i + 1] : fallback;
};
const buildDir = path.resolve(root, arg('--dir', webRoot));
const base = '/nouri/';
const viewport = { width: 390, height: 844 };

const failures = [];
const check = (ok, what) => {
  if (!ok) failures.push(what);
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${what}`);
};

// Steps a person may be on while no birth date is kept.
const beforeAge = new Set(['#/setup/language', '#/setup/welcome', '#/setup/birthDate', '#/setup/too-young']);

const server = await serve({ dir: buildDir, base });
const url = `${baseUrl(server)}${base}`;
const browser = await chromium.launch();
const errors = [];

async function open(route) {
  const context = await browser.newContext({ viewport, deviceScaleFactor: 1 });
  await context.clock.setFixedTime(new Date(2026, 11, 16, 9, 0));
  const page = await context.newPage();
  page.on('console', (m) => {
    if (m.type() === 'error') errors.push(`console: ${m.text()}`);
  });
  page.on('pageerror', (e) => errors.push(`page error: ${e}`));
  await page.goto(`${url}#${route}`);
  await page.waitForSelector('flutter-view', { timeout: 30000 });
  await page.waitForTimeout(2500);
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  await page.waitForTimeout(800);
  const hash = () => decodeURIComponent(new URL(page.url()).hash);
  const tap = async (label) => {
    const hit = await page.evaluate((label) => {
      const text = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ');
      const found = [...document.querySelectorAll('flt-semantics[role="button"]')].find((e) => text(e) === label);
      if (!found) return null;
      const r = found.getBoundingClientRect();
      return { x: r.left + r.width / 2, y: r.top + Math.min(r.height / 2, 20) };
    }, label);
    if (!hit) throw new Error(`no button "${label}" at ${hash()}`);
    await page.mouse.click(hit.x, hit.y);
    await page.waitForTimeout(1200);
  };
  const type = async (index, text) => {
    const fields = [];
    for (const e of await page.$$('input, textarea')) {
      const box = await e.boundingBox();
      if (box?.width) fields.push(box);
    }
    fields.sort((p, q) => p.y - q.y || p.x - q.x);
    const box = fields[index];
    await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
    await page.waitForTimeout(300);
    await page.keyboard.press('ControlOrMeta+A');
    await page.keyboard.type(text);
    await page.waitForTimeout(400);
  };
  const profile = async () => {
    let v = await page.evaluate(() => localStorage.getItem('nouri.profile'));
    try {
      while (typeof v === 'string') v = JSON.parse(v);
    } catch {
      return undefined;
    }
    return v?.data;
  };
  const sees = async (text) =>
    (await page.evaluate(() => [...document.querySelectorAll('flt-semantics')].map((e) => e.getAttribute('aria-label') || e.textContent || '').join('\n'))).includes(text);
  return { page, context, hash, tap, type, profile, sees };
}

try {
  // ---- the audit's steps ----
  const w = await open('/setup/language');
  await w.tap('English');
  await w.tap('Continue');
  check(w.hash() === '#/setup/welcome', 'default build: Language leads to Welcome (no Start step)');
  await w.tap('Continue');
  await w.type(0, '1');
  await w.type(1, '5');
  await w.type(2, '1990');
  await w.tap('Continue');
  await w.tap('Continue'); // consent -> sex
  check(w.hash() === '#/setup/sex', 'an adult date goes on to Sex');
  await w.tap('Back');
  await w.tap('Back');
  check(w.hash() === '#/setup/birthDate', 'in-app Back twice reaches the birth date');
  await w.type(0, '1');
  await w.type(1, '5');
  await w.type(2, '2012');
  await w.tap('Continue');
  check(w.hash() === '#/setup/too-young', 'a 2012 date shows the too-young screen');
  check(await w.sees('Nouri is for people 16 and over'), 'the too-young screen says why');
  check((await w.profile())?.birthDate == null, 'no birth date is kept');
  for (let i = 1; i <= 4; i++) {
    await w.page.goBack();
    await w.page.waitForTimeout(1500);
    const at = w.hash();
    check(beforeAge.has(at), `browser back ${i}: ${at} is not a step after the birth date`);
  }
  // Continuing from wherever the history left the person: never past the birth date without one.
  for (const typed of ['/setup/done', '/setup/consent', '/setup/numbers', '/today']) {
    await w.page.evaluate((h) => { location.hash = h; }, `#${typed}`);
    await w.page.waitForTimeout(1500);
    check(beforeAge.has(w.hash()), `typed #${typed} lands on ${w.hash()}`);
  }
  const p = await w.profile();
  check(!p?.completedOn, 'setup did not end (no completedOn)');
  await w.page.screenshot({ path: path.join(root, 'docs/design/build-screens/phase5/s5-guard-after-back.png') });

  // ---- a fresh browser: typed addresses ----
  const f = await open('/setup/done');
  check(f.hash() === '#/setup/birthDate' || f.hash() === '#/setup/language', `fresh #/setup/done lands on ${f.hash()}`);
  await f.page.evaluate(() => { location.hash = '#/setup/done'; });
  await f.page.waitForTimeout(1500);
  check(f.hash() === '#/setup/birthDate', `typed #/setup/done again lands on ${f.hash()}`);
  await f.page.evaluate(() => { location.hash = '#/today'; });
  await f.page.waitForTimeout(1500);
  check(f.hash().startsWith('#/setup/'), `typed #/today lands on ${f.hash()}`);

  // ---- a reload of the too-young screen keeps it ----
  await w.page.evaluate(() => { location.hash = '#/setup/too-young'; });
  await w.page.waitForTimeout(1200);
  await w.page.reload();
  await w.page.waitForSelector('flutter-view', { timeout: 30000 });
  await w.page.waitForTimeout(2500);
  check(w.hash() === '#/setup/too-young', `a reload of the too-young screen stays there (${w.hash()})`);
} catch (err) {
  failures.push(`threw: ${err.stack ?? err}`);
  console.log(`FAIL threw: ${err.stack ?? err}`);
} finally {
  await browser.close();
  server.close();
}

for (const e of errors) console.log(`ERR  ${e}`);
if (errors.length) failures.push(`${errors.length} console or page errors`);
console.log(failures.length ? `\nFAILED: ${failures.length}` : '\nAll checks passed.');
process.exit(failures.length ? 1 : 0);

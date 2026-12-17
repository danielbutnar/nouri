import { createRequire } from 'node:module';
import path from 'node:path';
import { serve, baseUrl } from '../../../web_serve.mjs';
export const { chromium } = createRequire(import.meta.url)('playwright');
export const SHOTS = `${process.env.NOURI_AUDIT_DIR ?? '/tmp/nouri-audit'}/flowB/shots`;
export const B = `${process.env.NOURI_AUDIT_DIR ?? '/tmp/nouri-audit'}/builds/`;
export const labels = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics, header')].filter((e) => !e.querySelector('flt-semantics')).map((e) =>
    (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')).filter(Boolean));
export const buttons = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics[role="button"],flt-semantics[role="link"],a')].map((e) =>
    (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')));
export async function ready(page) {
  await page.waitForSelector('flutter-view', { timeout: 30000 });
  await page.waitForTimeout(2500);
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  await page.waitForTimeout(800);
}
export async function start(build, { lang } = {}) {
  const server = await serve({ dir: B + build, base: '/' });
  const browser = await chromium.launch();
  const context = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1, acceptDownloads: true });
  await context.grantPermissions(['clipboard-read', 'clipboard-write']);
  await context.clock.setFixedTime(new Date(2026, 11, 16, 9, 0));
  await context.addInitScript(() => { window.__opened = []; const o = window.open; window.open = function (...a) { window.__opened.push(a.map(String)); return null; }; });
  const page = await context.newPage();
  const errors = [];
  page.on('console', (m) => { if (m.type() === 'error' || m.type() === 'warning') errors.push(`${m.type()}: ${m.text()}`); });
  page.on('pageerror', (e) => errors.push(`pageerror: ${e}`));
  page.on('requestfailed', (r) => errors.push(`reqfail: ${r.url()} ${r.failure()?.errorText}`));
  page.on('popup', (p) => errors.push(`popup: ${p.url()}`));
  const requests = [];
  page.on('request', (r) => { if (!r.url().startsWith(baseUrl(server))) requests.push(r.url()); });
  await page.goto(`${baseUrl(server)}/#/today`, { waitUntil: 'networkidle' });
  await ready(page);
  const w = walker(page);
  w.errors = errors; w.requests = requests; w.url = baseUrl(server);
  w.close = async () => { await browser.close(); server.close(); };
  return w;
}
let n = 0;
export function walker(page) {
  const w = {
    page,
    async shot(name) { const f = path.join(SHOTS, `${String(++n).padStart(3, '0')}-${name}.png`); await page.screenshot({ path: f }); return f; },
    async seen() { return (await page.evaluate(() => [...document.querySelectorAll('flt-semantics, header')].map((e) => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')))).join('\n'); },
    async opened() { return page.evaluate(() => window.__opened); },
    async dump(tag) { console.log(`=== ${tag}\n${(await labels(page)).join(' | ')}\n--- buttons: ${(await buttons(page)).join(' | ')}`); },
    async has(t) { return (await w.seen()).includes(t); },
    async tap(name, { exact = false, wait = 1200 } = {}) {
      for (let scrolls = 0; ; scrolls++) {
        const info = await page.evaluate(({ name, exact }) => {
          const label = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ');
          const found = [...document.querySelectorAll('flt-semantics[role="button"],flt-semantics[role="link"],flt-semantics[role="checkbox"],flt-semantics[role="switch"],flt-semantics[role="radio"],flt-semantics[role="tab"]')]
            .find((e) => (exact ? label(e) === name : label(e).startsWith(name)));
          if (!found) return null;
          const r = found.getBoundingClientRect();
          const x = r.left + r.width / 2; const y = r.top + Math.min(r.height / 2, 20);
          const top = document.elementsFromPoint(x, y).find((e) => e.tagName === 'FLT-SEMANTICS' && e.getAttribute('role'));
          const visible = y > 0 && y < innerHeight && (!top || top === found || found.contains(top) || top.contains(found));
          return { x, y, below: y >= innerHeight / 2, visible };
        }, { name, exact });
        if (info) {
          if (info.visible || scrolls >= 8) { await page.mouse.click(info.x, info.y); await page.waitForTimeout(wait); return; }
          await w.scroll(info.below ? 250 : -250); continue;
        }
        if (scrolls >= 6) throw new Error(`No button "${name}"`);
        await w.scroll(250);
      }
    },
    async tryTap(name, o) { try { await w.tap(name, o); return true; } catch { return false; } },
    async reload() { await page.reload({ waitUntil: 'networkidle' }); await ready(page); },
    async load(route) { await page.goto(`${w.url}/#${route}`, { waitUntil: 'networkidle' }); await page.reload({ waitUntil: 'networkidle' }); await ready(page); },
    async type(index, text) {
      const boxes = [];
      for (const e of await page.$$('input, textarea')) { const box = await e.boundingBox(); if (box?.width) boxes.push(box); }
      const box = boxes.sort((a, b) => a.y - b.y || a.x - b.x)[index];
      if (!box) throw new Error(`No text field ${index}`);
      await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
      await page.waitForTimeout(400);
      await page.keyboard.press('ControlOrMeta+A');
      await page.keyboard.type(text);
      await page.waitForTimeout(800);
    },
    async fields() { let c = 0; for (const e of await page.$$('input, textarea')) { const b = await e.boundingBox(); if (b?.width && b.height) c++; } return c; },
    async tapAll(name, count) {
      for (let tapped = 0, scrolls = 0; tapped < count;) {
        const pos = await page.evaluate(({ name }) => {
          const label = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim();
          const on = (e) => ['aria-selected', 'aria-pressed', 'aria-checked', 'aria-current'].some((a) => e.getAttribute(a) === 'true');
          const b = [...document.querySelectorAll('flt-semantics[role="button"]')].filter((e) => label(e) === name && !on(e)).find((e) => e.getBoundingClientRect().bottom < innerHeight - 100 && e.getBoundingClientRect().top > 0);
          if (!b) return null; const r = b.getBoundingClientRect(); return { x: r.left + r.width / 2, y: r.top + r.height / 2 };
        }, { name });
        if (pos) { await page.mouse.click(pos.x, pos.y); await page.waitForTimeout(500); tapped++; }
        else { if (++scrolls > 12) throw new Error(`Only ${tapped} of ${count} "${name}"`); await w.scroll(200); }
      }
    },
    async scroll(dy) { await page.mouse.move(195, 422); await page.mouse.wheel(0, dy); await page.waitForTimeout(800); },
    async storage() { return page.evaluate(() => Object.fromEntries(Object.keys(localStorage).map((k) => [k, localStorage.getItem(k)]))); },
  };
  return w;
}
// The walk's setup, with optional condition picks.
export async function setup(w, { conditions = [], lang = 'English' } = {}) {
  await w.tap('English', { exact: true }); await w.tap('Continue', { exact: true });
  await w.type(0, 'Daniel'); await w.tap('Continue', { exact: true });
  await w.type(0, '1'); await w.type(1, '5'); await w.type(2, '1990'); await w.tap('Continue', { exact: true });
  await w.tap('Height and weight'); await w.tap('Conditions, medicines and limits'); await w.tap('Continue', { exact: true });
  await w.tap('Male', { exact: true }); await w.tap('Continue', { exact: true });
  await w.type(0, '180'); await w.type(1, '80'); await w.tap('Continue', { exact: true });
  await w.tap('Romania', { exact: true }); await w.tap('Continue', { exact: true });
  await w.tap('Skip', { exact: true });
  await w.tap('Continue', { exact: true }); // avoid -> conditions
  if (w.onConditions) await w.onConditions(w);
  for (const c of conditions) await w.tap(c);
  await w.tap(conditions.length ? 'Continue' : 'Skip', { exact: true });
  if (w.afterConditions) await w.afterConditions(w);
  await w.tap('I take no medicines');
  await w.tap('No limits');
  await w.tapAll('No', 8); await w.tap('Continue', { exact: true });
  await w.tryTap('Everyday health'); await w.tap('Continue', { exact: true });
  await w.tryTap('Yes, show numbers'); await w.tap('Continue', { exact: true });
  await w.tap('Skip', { exact: true });
  await w.tap('Continue', { exact: true });
  await w.tap('Start using Nouri');
}

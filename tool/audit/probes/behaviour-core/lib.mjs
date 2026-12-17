import { createRequire } from 'node:module';
import { serve, baseUrl } from '../../../web_serve.mjs';
export const { chromium } = createRequire(import.meta.url)('playwright');
export { serve, baseUrl };
export const phone = { width: 390, height: 844 };
export const labels = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics, header')].map((e) =>
    (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')).filter(Boolean));
export const buttons = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics[role="button"]')].map((e) =>
    (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')));
export async function ready(page) {
  await page.waitForSelector('flutter-view', { timeout: 30000 });
  await page.waitForTimeout(2500);
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  await page.waitForTimeout(800);
}
export function walker(page) {
  const w = {
    page,
    async tap(name, { exact = false, wait = 1200 } = {}) {
      for (let scrolls = 0; ; scrolls++) {
        const info = await page.evaluate(({ name, exact }) => {
          const label = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ');
          const found = [...document.querySelectorAll('flt-semantics[role="button"]')]
            .find((e) => (exact ? label(e) === name : label(e).startsWith(name)));
          if (!found) return null;
          const r = found.getBoundingClientRect();
          const x = r.left + r.width / 2; const y = r.top + Math.min(r.height / 2, 20);
          const top = document.elementsFromPoint(x, y).find((e) => e.tagName === 'FLT-SEMANTICS' && e.getAttribute('role') === 'button');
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
    async tapAll(name, count) {
      for (let tapped = 0, scrolls = 0; tapped < count; ) {
        const info = await page.evaluate(({ name, bottom }) => {
          const label = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim();
          const on = (e) => ['aria-selected', 'aria-pressed', 'aria-checked', 'aria-current'].some((a) => e.getAttribute(a) === 'true');
          const all = [...document.querySelectorAll('flt-semantics[role="button"]')].filter((e) => label(e) === name && !on(e));
          const f = all.find((e) => e.getBoundingClientRect().bottom < bottom && e.getBoundingClientRect().top > 0);
          if (!f) return null; const r = f.getBoundingClientRect(); return { x: r.left + r.width / 2, y: r.top + r.height / 2 };
        }, { name, bottom: phone.height - 100 });
        if (info) { await page.mouse.click(info.x, info.y); await page.waitForTimeout(500); tapped++; }
        else { if (++scrolls > 12) throw new Error(`Only ${tapped} of ${count} "${name}"`); await w.scroll(200); }
      }
    },
    async scroll(dy) { await page.mouse.move(phone.width / 2, phone.height / 2); await page.mouse.wheel(0, dy); await page.waitForTimeout(800); },
    async reload() { await page.reload({ waitUntil: 'networkidle' }); await ready(page); },
    labels: () => labels(page),
  };
  return w;
}
// Setup as the walk does. opts.scoffYes = number of "Yes" among 7 eating answers (first ones), numbers choice.
export async function setup(w, { yes = 0, numbers = true, birthYear = '1990', reminders = null } = {}) {
  await w.tap('English', { exact: true }); await w.tap('Continue', { exact: true });
  await w.type(0, 'Tester'); await w.tap('Continue', { exact: true });
  await w.type(0, '1'); await w.type(1, '5'); await w.type(2, birthYear); await w.tap('Continue', { exact: true });
  await w.tap('Height and weight'); await w.tap('Conditions, medicines and limits'); await w.tap('Continue', { exact: true });
  await w.tap('Male', { exact: true }); await w.tap('Continue', { exact: true });
  await w.type(0, '180'); await w.type(1, '80'); await w.tap('Continue', { exact: true });
  await w.tap('Romania', { exact: true }); await w.tap('Continue', { exact: true });
  await w.tap('Skip', { exact: true });
  await w.tap('Continue', { exact: true });
  await w.tap('Skip', { exact: true });
  await w.tap('I take no medicines');
  await w.tap('No limits');
  await w.tapAll('No', 8);
  if (yes > 0) { await w.scroll(-2000); await w.tapAll('Yes', yes); }
  await w.tap('Continue', { exact: true });
}
export async function open(build, { time = new Date(2026, 11, 16, 9, 0) } = {}) {
  const server = await serve({ dir: `${process.env.NOURI_AUDIT_DIR ?? '/tmp/nouri-audit'}/builds/${build}`, base: '/' });
  const browser = await chromium.launch();
  const context = await browser.newContext({ viewport: phone, deviceScaleFactor: 1 });
  await context.clock.setFixedTime(time);
  const page = await context.newPage();
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e)));
  await page.goto(`${baseUrl(server)}/#/today`, { waitUntil: 'networkidle' });
  await ready(page);
  return { server, browser, context, page, w: walker(page), errors, close: async () => { await browser.close(); server.close(); } };
}

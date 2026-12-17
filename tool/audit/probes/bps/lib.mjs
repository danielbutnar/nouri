import { createRequire } from 'node:module';
import { serve, baseUrl } from '../../../web_serve.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
export const OUT = `${process.env.NOURI_AUDIT_DIR ?? '/tmp/nouri-audit'}/bps`;
export const labels = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics, header')].map((e) =>
    (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')).filter(Boolean));
export const buttons = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics[role="button"]')].map((e) =>
    (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')));
async function ready(page) {
  await page.waitForSelector('flutter-view', { timeout: 30000 });
  await page.waitForTimeout(2500);
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  await page.waitForTimeout(800);
}
export async function start(build, date = new Date(2026, 11, 16, 9, 0)) {
  const server = await serve({ dir: `${process.env.NOURI_AUDIT_DIR ?? '/tmp/nouri-audit'}/builds/${build}`, base: '/' });
  const browser = await chromium.launch();
  const context = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
  await context.grantPermissions(['clipboard-read', 'clipboard-write']);
  await context.clock.setFixedTime(date);
  const page = await context.newPage();
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e)));
  await page.goto(`${baseUrl(server)}/#/today`, { waitUntil: 'networkidle' });
  await ready(page);
  const w = {
    page, errors,
    async tap(name, { exact = false, wait = 1200 } = {}) {
      for (let s = 0; s < 10; s++) {
        const h = await page.evaluateHandle(({ name, exact }) => {
          const label = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ');
          const all = [...document.querySelectorAll('flt-semantics[role="button"], flt-semantics[role="switch"], flt-semantics[role="checkbox"], flt-semantics[role="radio"], flt-semantics[role="tab"], flt-semantics[role="link"]')];
          return all.find((e) => (exact ? label(e) === name : label(e).startsWith(name))) ?? null;
        }, { name, exact });
        const el = h.asElement();
        if (el) { await el.click(); await page.waitForTimeout(wait); return; }
        await page.waitForTimeout(700);
        await w.scroll(250);
      }
      console.log((await labels(page)).slice(0,3).join(' | ').slice(0,400));
      throw new Error(`No button "${name}"`);
    },
    async type(index, text) {
      const boxes = [];
      for (const e of await page.$$('input, textarea')) { const b = await e.boundingBox(); if (b?.width) boxes.push(b); }
      const box = boxes.sort((a, b) => a.y - b.y || a.x - b.x)[index];
      if (!box) throw new Error(`No text field ${index}`);
      await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
      await page.waitForTimeout(400);
      await page.keyboard.press('ControlOrMeta+A');
      await page.keyboard.type(text);
      await page.waitForTimeout(800);
    },
    async tapAll(name, count) {
      for (let t = 0, s = 0; t < count;) {
        const h = await page.evaluateHandle(({ name }) => {
          const label = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim();
          const on = (e) => ['aria-selected', 'aria-pressed', 'aria-checked', 'aria-current'].some((a) => e.getAttribute(a) === 'true');
          return [...document.querySelectorAll('flt-semantics[role="button"]')].filter((e) => label(e) === name && !on(e)).find((e) => e.getBoundingClientRect().bottom < innerHeight - 100) ?? null;
        }, { name });
        const b = h.asElement();
        if (b) { await b.click(); await page.waitForTimeout(500); t++; } else { if (++s > 12) throw new Error(`only ${t} ${name}`); await w.scroll(200); }
      }
    },
    async scroll(dy) { await page.mouse.move(195, 422); await page.mouse.wheel(0, dy); await page.waitForTimeout(800); },
    async shot(name) { await page.screenshot({ path: `${OUT}/${name}.png` }); },
    async dump(tag) { const l = (await labels(page)).filter((x, i, a) => x.length < 400); console.log(`=== ${tag}\n${l.join('\n')}\n--- buttons: ${(await buttons(page)).join(' | ')}`); return l.join('\n'); },
    async load(route) { await page.goto(`${page.url().split('#')[0]}#${route}`, { waitUntil: 'networkidle' }); await page.reload({ waitUntil: 'networkidle' }); await ready(page); },
    async close() { await browser.close(); server.close(); },
  };
  return w;
}
// Setup as the walk does; conditions = labels to tick on the conditions step.
export async function setup(w, { conditions = [], language = 'English', numbers = 'Yes, show numbers', consentConditions = true } = {}) {
  await w.tap(language, { exact: true });
  await w.tap(language === 'English' ? 'Continue' : 'Continuă', { exact: true });
  await w.type(0, 'Tester'); await w.tap('Continue', { exact: true });
  await w.type(0, '1'); await w.type(1, '5'); await w.type(2, '1990'); await w.tap('Continue', { exact: true });
  await w.tap('Height and weight');
  if (consentConditions) await w.tap('Conditions, medicines and limits');
  await w.tap('Continue', { exact: true });
  await w.tap('Male', { exact: true }); await w.tap('Continue', { exact: true });
  await w.type(0, '180'); await w.type(1, '80'); await w.tap('Continue', { exact: true });
  await w.tap('Romania', { exact: true }); await w.tap('Continue', { exact: true });
  await w.tap('Skip', { exact: true });
  await w.tap('Continue', { exact: true });
  for (let i = 0; i < 10; i++) {
    const l = (await labels(w.page)).join('\n');
    if (l.includes('Has a doctor told you')) { await w.page.waitForTimeout(2000); break; }
    await w.page.waitForTimeout(1000);
  }
  for (const c of conditions) await w.tap(c);
  await w.tap('Continue', { exact: true });
}
// Finish setup from wherever it is, answering no to everything.
export async function finish(w, { numbers = 'Yes, show numbers', onStep } = {}) {
  for (let i = 0; i < 20; i++) {
    const l = (await labels(w.page)).join('\n');
    if (onStep) await onStep(l, i);
    if (l.includes("You're set")) { await w.tap('Start using Nouri'); return; }
    const b = await buttons(w.page);
    if (l.includes('Do you take any medicines')) { await w.tap('I take no medicines'); continue; }
    if (l.includes('set you a limit')) { await w.tap('No limits'); continue; }
    if (l.includes('A few questions about eating')) { await w.tapAll('No', 7); await w.tap('Continue', { exact: true }); continue; }
    if (l.includes('What do you want from Nouri')) { await w.tap('Everyday health'); await w.tap('Continue', { exact: true }); continue; }
    if (l.includes('calories and nutrient numbers')) { await w.tap(numbers); await w.tap('Continue', { exact: true }); continue; }
    if (b.includes('Skip')) { await w.tap('Skip', { exact: true }); continue; }
    await w.tap('Continue', { exact: true });
  }
  throw new Error('setup did not finish');
}

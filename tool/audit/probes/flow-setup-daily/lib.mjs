import { createRequire } from 'node:module';
import path from 'node:path';
import { baseUrl, serve } from '../../../web_serve.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
export const OUT = `${process.env.NOURI_AUDIT_DIR ?? '/tmp/nouri-audit'}/flow-setup-daily`;
export const BUILDS = `${process.env.NOURI_AUDIT_DIR ?? '/tmp/nouri-audit'}/builds`;

export const labels = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics, header, h1, h2, h3, h4, h5, h6, span')].map((e) =>
    (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')).filter(Boolean));
export const leafLabels = (page) => page.evaluate(() => {
  const host = document.querySelector('flt-semantics-host'); if (!host) return [];
  return [...host.querySelectorAll('*')].filter(e => e.getAttribute('aria-label') || [...e.childNodes].some(n => n.nodeType === 3 && n.textContent.trim()))
    .map(e => (e.getAttribute('aria-label') || [...e.childNodes].filter(n => n.nodeType === 3).map(n => n.textContent).join(' ')).trim().replace(/\s+/g, ' ')).filter(Boolean); });
export const buttons = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics[role="button"]')].map((e) =>
    (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')));

export async function ready(page) {
  await page.waitForSelector('flutter-view', { timeout: 30000 });
  await page.waitForTimeout(2500);
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  await page.waitForTimeout(800);
}

export async function start(build, { route = '/today', clock = new Date(2026, 11, 16, 9, 0), storage = null, viewport = { width: 390, height: 844 } } = {}) {
  const server = await serve({ dir: path.join(BUILDS, build), base: '/' });
  const browser = await chromium.launch();
  const context = await browser.newContext({ viewport, deviceScaleFactor: 1 });
  await context.grantPermissions(['clipboard-read', 'clipboard-write']);
  await context.clock.setFixedTime(clock);
  const page = await context.newPage();
  const errors = [];
  page.on('console', (m) => { if (m.type() === 'error' || m.type()==='warning') errors.push(`console.${m.type()}: ${m.text()}`); });
  page.on('pageerror', (e) => errors.push(`pageerror: ${e}`));
  page.on('requestfailed', (r) => errors.push(`reqfail: ${r.url()}`));
  page.on('response', (r) => { if (r.status() >= 400) errors.push(`HTTP ${r.status()} ${r.url()}`); });
  const url = baseUrl(server);
  if (storage) {
    await page.goto(`${url}/`, { waitUntil: 'domcontentloaded' });
    await page.evaluate((s) => { for (const [k, v] of Object.entries(s)) localStorage.setItem(k, v); }, storage);
  }
  await page.goto(`${url}/#${route}`, { waitUntil: 'networkidle' });
  await ready(page);
  const w = walker(page);
  w.url = url; w.errors = errors;
  w.close = async () => { await browser.close(); server.close(); };
  return w;
}

export function walker(page) {
  const w = {
    page,
    async labels() { return labels(page); },
    async text() { return (await labels(page)).join('\n'); },
    async has(t) { return (await w.text()).includes(t); },
    async tap(name, { exact = false, wait = 1200 } = {}) {
      for (let scrolls = 0; ; scrolls++) {
        const info = await page.evaluate(({ name, exact }) => {
          const label = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ');
          const all = [...document.querySelectorAll('flt-semantics[role="button"], flt-semantics[role="checkbox"], flt-semantics[role="switch"], flt-semantics[role="radio"], flt-semantics[role="tab"], flt-semantics[role="link"], flt-semantics[role="menuitem"]')];
          const found = all.find((e) => (exact ? label(e) === name : label(e).startsWith(name)));
          if (!found) return null;
          const r = found.getBoundingClientRect();
          const x = r.left + r.width / 2;
          const y = r.top + Math.min(r.height / 2, 20);
          const top = document.elementsFromPoint(x, y).find((e) => e.tagName === 'FLT-SEMANTICS' && ['button','checkbox','switch','radio','tab','link'].includes(e.getAttribute('role')));
          return { x, y, below: y >= innerHeight / 2, visible: y > 0 && y < innerHeight - 10 && (!top || top === found || found.contains(top) || top.contains(found)) };
        }, { name, exact });
        if (info) {
          if (info.visible || scrolls >= 8) { await page.mouse.click(info.x, info.y); await page.waitForTimeout(wait); return; }
          await w.scroll(info.below ? 250 : -250); continue;
        }
        if (scrolls >= 6) throw new Error(`No button "${name}"`);
        await w.scroll(250);
      }
    },
    async tryTap(name, opts) { try { await w.tap(name, opts); return true; } catch { return false; } },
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
      for (let tapped = 0, scrolls = 0; tapped < count;) {
        const pt = await page.evaluate(({ name }) => {
          const label = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim();
          const on = (e) => ['aria-selected', 'aria-pressed', 'aria-checked', 'aria-current'].some((a) => e.getAttribute(a) === 'true');
          const f = [...document.querySelectorAll('flt-semantics[role="button"],flt-semantics[role="radio"]')].filter((e) => label(e) === name && !on(e)).find((e) => { const r = e.getBoundingClientRect(); return r.bottom < innerHeight - 100 && r.top > 0; });
          if (!f) return null; const r = f.getBoundingClientRect(); return { x: r.left + r.width / 2, y: r.top + r.height / 2 };
        }, { name });
        if (pt) { await page.mouse.click(pt.x, pt.y); await page.waitForTimeout(500); tapped++; }
        else { if (++scrolls > 12) throw new Error(`Only ${tapped} of ${count} "${name}"`); await w.scroll(200); }
      }
    },
    async scroll(dy) { await page.mouse.move(195, 422); await page.mouse.wheel(0, dy); await page.waitForTimeout(800); },
    async reload() { await page.reload({ waitUntil: 'networkidle' }); await ready(page); },
    async back() { await page.goBack(); await page.waitForTimeout(1500); },
    async forward() { await page.goForward(); await page.waitForTimeout(1500); },
    async go(route) { await page.goto(`${w.url}/#${route}`, { waitUntil: 'networkidle' }); await page.waitForTimeout(1500); },
    async load(route) { await page.goto(`${w.url}/#${route}`, { waitUntil: 'networkidle' }); await page.reload({ waitUntil: 'networkidle' }); await ready(page); },
    hash() { return new URL(page.url()).hash; },
    async shot(name) { const p = path.join(OUT, `${name}.png`); await page.screenshot({ path: p }); return p; },
    async dump(tag) { console.log(`=== ${tag} [${w.hash()}]\n${(await leafLabels(page)).join(' | ')}\n  buttons: ${(await buttons(page)).join(' | ')}`); },
    async storage() { return page.evaluate(() => Object.fromEntries(Object.entries(localStorage).filter(([k]) => k.startsWith('nouri') || k.startsWith('flutter')))); },
  };
  return w;
}

// Standard setup through to Today, English, adult. opts override pieces.
export async function quickSetup(w, { lang = 'English', name = 'Test', year = '1990', sex = 'Male', scoffYes = 0 } = {}) {
  await w.tap(lang, { exact: true });
  await w.tap('Continue', { exact: true });
  await w.type(0, name); await w.tap('Continue', { exact: true });
  await w.type(0, '1'); await w.type(1, '5'); await w.type(2, year); await w.tap('Continue', { exact: true });
  await w.tap('Continue', { exact: true }); // consent default
}
export async function tapNth(w, name, n, { wait = 600 } = {}) {
  for (let s = 0; s < 15; s++) {
    const info = await w.page.evaluate(({ name, n }) => {
      const label = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ');
      const all = [...document.querySelectorAll('flt-semantics')].filter((e) => e.getAttribute('role') && label(e) === name && !e.querySelector('flt-semantics'));
      const f = all[n]; if (!f) return { count: all.length };
      const r = f.getBoundingClientRect();
      return { x: r.left + r.width / 2, y: r.top + r.height / 2, top: r.top, bottom: r.bottom, attrs: [...f.attributes].map(a=>`${a.name}=${a.value}`).join(' ') };
    }, { name, n });
    if (info.x === undefined) throw new Error(`No ${n}th "${name}" (have ${info.count})`);
    if (info.top < 60) { await w.scroll(-200); continue; }
    if (info.bottom > 844 - 110) { await w.scroll(200); continue; }
    await w.page.mouse.click(info.x, info.y); await w.page.waitForTimeout(wait); return info.attrs;
  }
  throw new Error(`could not reach ${n}th ${name}`);
}
export const attrsOf = (page, name) => page.evaluate((name) => [...document.querySelectorAll('flt-semantics')].filter(e => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g,' ') === name).map(e => [...e.attributes].filter(a=>a.name!=='style').map(a => `${a.name}=${a.value}`).join(' ')), name);
// Full adult setup, everything default/skip, numbers yes. Ends on Today.
export async function fullSetup(w, { lang = 'English', numbers = true } = {}) {
  await w.tap(lang, { exact: true });
  await w.tap('Continue', { exact: true });
  await w.type(0, 'Dan'); await w.tap('Continue', { exact: true });
  await w.type(0,'1'); await w.type(1,'5'); await w.type(2,'1990'); await w.tap('Continue', { exact: true });
  await w.tap('Continue', { exact: true });
  await w.tap('Male', { exact: true }); await w.tap('Continue', { exact: true });
  await w.tap('Romania', { exact: true }); await w.tap('Continue', { exact: true });
  await w.tap('Skip', { exact: true }); // eating
  await w.tap('Continue', { exact: true }); // avoid
  for (let k = 0; k < 7; k++) await tapNth(w, 'No', k);
  await w.tap('Continue', { exact: true });
  await w.tap('Skip', { exact: true }); // goals
  await w.tap(numbers ? 'Yes, show numbers' : 'No numbers'); await w.tap('Continue', { exact: true });
  await w.tap('Skip', { exact: true }); // activity
  await w.tap('Continue', { exact: true }); // reminders
  await w.tap('Start using Nouri');
}
export async function tapMid(w, name) {
  const find = () => w.page.evaluate((name) => { const f = [...document.querySelectorAll('flt-semantics[role="button"]')].find(e => (e.getAttribute('aria-label')||e.textContent).trim().replace(/\s+/g,' ').startsWith(name)); if (!f) return null; const r = f.getBoundingClientRect(); return {x: r.left+r.width/2, y: r.top+Math.min(20, r.height/2)}; }, name);
  let p = await find(); if (!p) throw new Error('no ' + name);
  if (p.y > 600 || p.y < 80) { await w.scroll(p.y - 350); p = await find(); }
  await w.page.mouse.click(p.x, p.y); await w.page.waitForTimeout(1300);
}

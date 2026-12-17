import { createRequire } from 'node:module';
import { readFile } from 'node:fs/promises';
import { serve, baseUrl } from '../../../web_serve.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const storage = JSON.parse(await readFile('family-storage.json', 'utf8'));
const server = await serve({ dir: process.argv[2], base: '/' });
const browser = await chromium.launch();
for (const [tag, W, H, font] of [['e320', 320, 568, null], ['e200', 390, 844, 32], ['e1440', 1440, 900, null], ['e390', 390, 844, null]]) {
  const ctx = await browser.newContext({ viewport: { width: W, height: H } });
  await ctx.clock.setFixedTime(new Date(2026, 11, 16, 9, 0));
  await ctx.grantPermissions(['clipboard-read', 'clipboard-write']);
  await ctx.addInitScript((s) => { if (!localStorage.getItem('nouri.profile')) for (const [k, v] of Object.entries(s)) localStorage.setItem(k, v); }, storage);
  const page = await ctx.newPage();
  const errs = []; page.on('console', (m) => { if (m.type() === 'error') errs.push(m.text()); }); page.on('pageerror', (e) => errs.push(String(e)));
  await page.goto(`${baseUrl(server)}/#/chat`, { waitUntil: 'networkidle' }); await page.reload({ waitUntil: 'networkidle' });
  await page.waitForSelector('flutter-view'); await page.waitForTimeout(2500);
  if (font) { await page.evaluate((px) => { document.documentElement.style.fontSize = px + 'px'; }, font); await page.waitForTimeout(800); }
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click()); await page.waitForTimeout(800);
  await page.screenshot({ path: `${tag}-chat.png` });
  const click = async (name) => { const b = await page.evaluate((name) => { const e = [...document.querySelectorAll('flt-semantics[role=button]')].find(e => (e.getAttribute('aria-label')||e.textContent||'').trim().startsWith(name)); if (!e) return null; e.scrollIntoView(); const r = e.getBoundingClientRect(); return { x: r.x + r.width/2, y: r.y + Math.min(r.height/2, 20) }; }, name); if (!b) { console.log(tag, 'no', name); return false; } await page.mouse.click(b.x, b.y); await page.waitForTimeout(1200); return true; };
  // the demo link may be below; scroll the chat
  for (let i = 0; i < 4 && !(await page.evaluate(() => [...document.querySelectorAll('flt-semantics[role=button]')].some(e => (e.getAttribute('aria-label')||e.textContent||'').includes('Demo: send')))); i++) { await page.mouse.move(W/2, H/2); await page.mouse.wheel(0, 400); await page.waitForTimeout(600); }
  await click('Demo: send a red-flag message');
  await page.waitForTimeout(4800);
  const info = await page.evaluate(() => [...document.querySelectorAll('flt-semantics')].filter(e => e.getAttribute('role') || e.getAttribute('aria-label')).map(e => { const r = e.getBoundingClientRect(); return `${e.getAttribute('role')}|${(e.getAttribute('aria-label')||e.textContent||'').trim().replace(/\s+/g,' ').slice(0,60)}|${Math.round(r.x)},${Math.round(r.y)} ${Math.round(r.width)}x${Math.round(r.height)}`; }));
  console.log('==', tag, '\n' + info.join('\n'));
  await page.screenshot({ path: `${tag}-emergency.png`, fullPage: false });
  await page.mouse.move(W/2, H/2); await page.mouse.wheel(0, 600); await page.waitForTimeout(800);
  await page.screenshot({ path: `${tag}-emergency-scrolled.png` });
  if (await click("I'm safe now")) await page.screenshot({ path: `${tag}-safe.png` });
  console.log(tag, 'errors', errs);
  await ctx.close();
}
await browser.close(); server.close();

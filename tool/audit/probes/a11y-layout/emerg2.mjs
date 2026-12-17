import { createRequire } from 'node:module';
import { readFile } from 'node:fs/promises';
import { serve, baseUrl } from '../../../web_serve.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const storage = JSON.parse(await readFile('family-storage.json', 'utf8'));
const server = await serve({ dir: process.argv[2], base: '/' });
const browser = await chromium.launch();
const sizes = process.argv.slice(3).map(s => s.split('x').map(Number));
for (const [W, H] of sizes) {
  const tag = `e${W}x${H}`;
  const ctx = await browser.newContext({ viewport: { width: W, height: H } });
  await ctx.clock.setFixedTime(new Date(2026, 11, 16, 9, 0));
  await ctx.addInitScript((s) => { if (!localStorage.getItem('nouri.profile')) for (const [k, v] of Object.entries(s)) localStorage.setItem(k, v); }, storage);
  const page = await ctx.newPage();
  await page.goto(`${baseUrl(server)}/#/chat`, { waitUntil: 'networkidle' }); await page.reload({ waitUntil: 'networkidle' });
  await page.waitForSelector('flutter-view'); await page.waitForTimeout(2500);
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click()); await page.waitForTimeout(800);
  const btns = () => page.evaluate(() => [...document.querySelectorAll('flt-semantics[role=button]')].map(e => { const r = e.getBoundingClientRect(); return { l: (e.getAttribute('aria-label')||e.textContent||'').trim().replace(/\s+/g,' '), x: r.x + r.width/2, y: r.y + Math.min(r.height/2, 20), b: Math.round(r.bottom) }; }));
  for (let i = 0; i < 5 && !(await btns()).some(b => b.l.includes('Demo: send')); i++) { await page.mouse.move(W/2, H/2); await page.mouse.wheel(0, 400); await page.waitForTimeout(600); }
  const demo = (await btns()).find(b => b.l.includes('Demo: send'));
  await page.mouse.click(demo.x, demo.y); await page.waitForTimeout(6500);
  await page.mouse.move(W/2, H/2); await page.mouse.wheel(0, 800); await page.waitForTimeout(800);
  const b = await btns();
  console.log(tag, page.url().split('#')[1], b.map(x => `${x.l}(bottom ${x.b})`).join(' | '));
  await page.screenshot({ path: `${tag}-emergency.png` });
  const today = b.find(x => x.l === 'Today');
  if (today) { await page.mouse.click(today.x, today.y); await page.waitForTimeout(1500); console.log(tag, 'after clicking sidebar Today:', page.url().split('#')[1]); await page.screenshot({ path: `${tag}-after-today.png` }); }
  await ctx.close();
}
await browser.close(); server.close();

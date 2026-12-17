import { createRequire } from 'node:module';
import { readFile } from 'node:fs/promises';
import { serve, baseUrl } from '../../../web_serve.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const storage = JSON.parse(await readFile('family-storage.json', 'utf8'));
const W = +process.argv[3], H = +process.argv[4];
const server = await serve({ dir: process.argv[2], base: '/' });
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: W, height: H } });
await ctx.addInitScript((s) => { if (!localStorage.getItem('nouri.profile')) for (const [k, v] of Object.entries(s)) localStorage.setItem(k, v); }, storage);
const page = await ctx.newPage();
const ready = async () => { await page.waitForSelector('flutter-view'); await page.waitForTimeout(2500); await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click()); await page.waitForTimeout(800); };
const box = (name) => page.evaluate((name) => { const e = [...document.querySelectorAll('flt-semantics[role=button]')].find(e => (e.getAttribute('aria-label')||e.textContent||'').trim() === name); if (!e) return null; const r = e.getBoundingClientRect(); const x=r.x+r.width/2, y=r.y+r.height/2; const top=document.elementFromPoint(x,y); return { x, y, w: r.width, h: r.height, top: top?.tagName + ' ' + (top?.getAttribute('aria-label')||'') }; }, name);
const tabs = async () => (await page.evaluate(() => [...document.querySelectorAll('flt-semantics[role=button]')].map(e => (e.getAttribute('aria-label')||e.textContent||'').trim()))).slice(-4).join(',');
await page.goto(`${baseUrl(server)}/#/me`, { waitUntil: 'networkidle' }); await page.reload({ waitUntil: 'networkidle' }); await ready();
for (const name of ['Română', 'English', 'Română', 'English']) {
  const b = await box(name); console.log(name, JSON.stringify(b));
  await page.mouse.click(b.x, b.y); await page.waitForTimeout(2500);
  console.log(' ->', await tabs());
}
await browser.close(); server.close();

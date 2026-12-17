import { createRequire } from 'node:module';
import { readFile } from 'node:fs/promises';
import { serve, baseUrl } from '../../../web_serve.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const storage = JSON.parse(await readFile('family-storage.json', 'utf8'));
const server = await serve({ dir: process.argv[2], base: '/' });
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
await ctx.addInitScript((s) => { if (!localStorage.getItem('nouri.profile')) for (const [k, v] of Object.entries(s)) localStorage.setItem(k, v); }, storage);
const page = await ctx.newPage();
await page.goto(`${baseUrl(server)}/#${process.argv[3]}`, { waitUntil: 'networkidle' }); await page.reload({ waitUntil: 'networkidle' });
await page.waitForSelector('flutter-view'); await page.waitForTimeout(2500);
await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click()); await page.waitForTimeout(800);
console.log(await page.evaluate((n) => { const e=[...document.querySelectorAll('flt-semantics')].find(e=>(e.getAttribute('aria-label')||'').startsWith(n)); return e ? e.outerHTML.slice(0,300) : 'none'; }, process.argv[4]));
for (let i = 1; i <= +process.argv[5]; i++) { await page.keyboard.press('Tab'); await page.waitForTimeout(200);
  console.log(i, await page.evaluate(() => { const a = document.activeElement; const r=a.getBoundingClientRect(); return a.outerHTML.slice(0, 140).replace(/\s+/g,' ') + ` @${Math.round(r.x)},${Math.round(r.y)}`; })); }
await browser.close(); server.close();

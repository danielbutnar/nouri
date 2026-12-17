import { createRequire } from 'node:module';
import { readFile } from 'node:fs/promises';
import { serve, baseUrl } from '../../../web_serve.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const storage = JSON.parse(await readFile('family-storage.json', 'utf8'));
const server = await serve({ dir: process.argv[2], base: '/' });
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: 390, height: 844 } });
await ctx.addInitScript((s) => { if (!localStorage.getItem('nouri.profile')) for (const [k, v] of Object.entries(s)) localStorage.setItem(k, v); }, storage);
const page = await ctx.newPage();
for (const r of ['/today', '/plan', '/recipe/fasole/cook']) {
await page.goto(`${baseUrl(server)}/#${r}`, { waitUntil: 'networkidle' }); await page.reload({ waitUntil: 'networkidle' });
await page.waitForSelector('flutter-view'); await page.waitForTimeout(2500);
await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click()); await page.waitForTimeout(800);
console.log(r, await page.evaluate(() => [...document.querySelectorAll('flt-semantics')].filter(e => /(Today|Your plan|WEDNESDAY|WED 16|STEP)/.test((e.getAttribute('aria-label')||e.textContent||'').trim())).filter(e=>e.getAttribute('role')!=='button').slice(0,6).map(e => `${e.id} role=${e.getAttribute('role')} aria-level=${e.getAttribute('aria-level')} "${(e.getAttribute('aria-label')||e.textContent).trim().slice(0,50)}"`)));
}
await browser.close(); server.close();

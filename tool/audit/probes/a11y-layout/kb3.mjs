import { createRequire } from 'node:module';
import { readFile, mkdir } from 'node:fs/promises';
import { serve, baseUrl } from '../../../web_serve.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const storage = JSON.parse(await readFile('family-storage.json', 'utf8'));
const route = process.argv[3] || '/today'; const n = +(process.argv[4] || 20); const sem = process.argv[5] !== 'nosem';
const out = 'kb3' + route.replace(/\W+/g, '_') + (sem ? '' : '_nosem'); await mkdir(out, { recursive: true });
const server = await serve({ dir: process.argv[2], base: '/' });
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
await ctx.clock.setFixedTime(new Date(2026, 11, 16, 9, 0));
await ctx.addInitScript((s) => { if (!localStorage.getItem('nouri.profile')) for (const [k, v] of Object.entries(s)) localStorage.setItem(k, v); }, storage);
const page = await ctx.newPage();
const errs = []; page.on('console', (m) => { if (m.type() === 'error') errs.push(m.text()); });
await page.goto(`${baseUrl(server)}/#${route}`, { waitUntil: 'networkidle' }); await page.reload({ waitUntil: 'networkidle' });
await page.waitForSelector('flutter-view'); await page.waitForTimeout(2500);
if (sem) { await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click()); await page.waitForTimeout(800); }
else { await page.mouse.click(1420, 880); await page.waitForTimeout(300); }
const active = () => page.evaluate(() => { const a = document.activeElement; const r = a?.getBoundingClientRect(); return a ? `${(a.getAttribute('aria-label')||a.textContent||a.tagName).trim().slice(0,45)} @${Math.round(r.x)},${Math.round(r.y)}` : 'none'; });
await page.screenshot({ path: `${out}/00.png` });
for (let i = 1; i <= n; i++) { await page.keyboard.press('Tab'); await page.waitForTimeout(300); console.log(String(i).padStart(2), await active()); await page.screenshot({ path: `${out}/${String(i).padStart(2,'0')}.png` }); }
console.log('errors', errs);
await browser.close(); server.close();

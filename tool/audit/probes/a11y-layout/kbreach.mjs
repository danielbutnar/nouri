import { createRequire } from 'node:module';
import { readFile } from 'node:fs/promises';
import { serve, baseUrl } from '../../../web_serve.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const storage = JSON.parse(await readFile('family-storage.json', 'utf8'));
const routes = process.argv[3].split(',');
const server = await serve({ dir: process.argv[2], base: '/' });
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
await ctx.clock.setFixedTime(new Date(2026, 11, 16, 9, 0));
await ctx.addInitScript((s) => { if (!localStorage.getItem('nouri.profile')) for (const [k, v] of Object.entries(s)) localStorage.setItem(k, v); }, storage);
const page = await ctx.newPage();
for (const route of routes) {
  await page.goto(`${baseUrl(server)}/#${route}`, { waitUntil: 'networkidle' }); await page.reload({ waitUntil: 'networkidle' });
  await page.waitForSelector('flutter-view'); await page.waitForTimeout(2500);
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click()); await page.waitForTimeout(800);
  const all = new Set(); const seen = new Set(); const order = [];
  for (let i = 0; i < 80; i++) {
    (await page.evaluate(() => [...document.querySelectorAll('flt-semantics[role=button],flt-semantics[role=checkbox],flt-semantics[role=switch]')].map(e => (e.getAttribute('aria-label')||e.textContent||'').trim().replace(/\s+/g,' ').slice(0,50)))).forEach(l => all.add(l));
    await page.keyboard.press('Tab'); await page.waitForTimeout(150);
    const a = await page.evaluate(() => { const a = document.activeElement; return (a?.getAttribute('aria-label')||a?.textContent||a?.tagName||'').trim().replace(/\s+/g,' ').slice(0,50); });
    seen.add(a); order.push(a);
    if (!page.url().includes(route)) break;
  }
  const missing = [...all].filter(l => !seen.has(l));
  console.log(`== ${route}  buttons ${all.size}, reached ${[...all].filter(l => seen.has(l)).length}\n  NOT REACHED: ${missing.join(' | ')}`);
}
await browser.close(); server.close();

import { createRequire } from 'node:module';
import { readFile } from 'node:fs/promises';
import { serve, baseUrl } from '../../../web_serve.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const storage = JSON.parse(await readFile('family-storage.json', 'utf8'));
const server = await serve({ dir: process.argv[2], base: '/' });
const browser = await chromium.launch();
const route = process.argv[3]; const max = +process.argv[4];
for (let n = 1; n <= max; n++) {
  const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
  await ctx.clock.setFixedTime(new Date(2026, 11, 16, 9, 0));
  await ctx.addInitScript((s) => { if (!localStorage.getItem('nouri.profile')) for (const [k, v] of Object.entries(s)) localStorage.setItem(k, v); }, storage);
  const page = await ctx.newPage();
  await page.goto(`${baseUrl(server)}/#${route}`, { waitUntil: 'networkidle' });
  await page.waitForSelector('flutter-view'); await page.waitForTimeout(2500);
  await page.mouse.click(1420, 880); await page.waitForTimeout(200);
  for (let i = 0; i < n; i++) { await page.keyboard.press('Tab'); await page.waitForTimeout(120); }
  await page.keyboard.press('Enter'); await page.waitForTimeout(1200);
  const after = page.url().split('#')[1];
  // read the water count from storage as a side-effect check
  const water = await page.evaluate(() => localStorage.getItem('nouri.water')?.length ?? 0);
  console.log(n, after, 'waterRecLen', water);
  await page.screenshot({ path: `kbenter${route.replace(/\W/g,'_')}-${n}.png` });
  await ctx.close();
}
await browser.close(); server.close();

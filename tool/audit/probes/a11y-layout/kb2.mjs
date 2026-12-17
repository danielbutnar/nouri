import { createRequire } from 'node:module';
import { serve, baseUrl } from '../../../web_serve.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const dir = process.argv[2];
const server = await serve({ dir, base: '/' });
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
const page = await ctx.newPage();
await page.goto(`${baseUrl(server)}/#/today`, { waitUntil: 'networkidle' });
await page.waitForSelector('flutter-view'); await page.waitForTimeout(2500);
await page.mouse.click(1300, 600); // focus the app window area (outside column)
await page.waitForTimeout(300);
let prev = await page.screenshot({ path: 'kb2-0.png' });
for (let i = 1; i <= 6; i++) {
  await page.keyboard.press('Tab'); await page.waitForTimeout(400);
  const cur = await page.screenshot({ path: `kb2-${i}.png`, clip: { x: 400, y: 240, width: 640, height: 640 } });
}
// Enter on whatever is focused now
await page.keyboard.press('Enter'); await page.waitForTimeout(1200);
await page.screenshot({ path: 'kb2-enter.png' });
await browser.close(); server.close();

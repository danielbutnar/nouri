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
await page.goto(`${baseUrl(server)}/#/me`, { waitUntil: 'networkidle' }); await page.reload({ waitUntil: 'networkidle' });
await page.waitForSelector('flutter-view'); await page.waitForTimeout(2500);
// No semantics: plain mouse clicks on the canvas, as a sighted mouse user.
const shot = async (n) => page.screenshot({ path: `tlang2-${W}-${n}.png` });
await page.mouse.click(W * 0.3, +process.argv[5]); await page.waitForTimeout(1500); await shot('ro');
await page.mouse.click(W * 0.7, +process.argv[5]); await page.waitForTimeout(1500); await shot('en');
await browser.close(); server.close();

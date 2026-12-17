import { createRequire } from 'node:module';
import { serve, baseUrl } from '../../../web_serve.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const dir = process.argv[2]; const tag = process.argv[3] || 'kb';
const server = await serve({ dir, base: '/' });
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
await ctx.clock.setFixedTime(new Date(2026, 11, 16, 9, 0));
const page = await ctx.newPage();
const errs = [];
page.on('console', (m) => { if (m.type() === 'error') errs.push(m.text()); });
await page.goto(`${baseUrl(server)}/#/today`, { waitUntil: 'networkidle' });
await page.waitForSelector('flutter-view'); await page.waitForTimeout(2500);
// No placeholder click: a keyboard user without a screen reader.
const active = () => page.evaluate(() => { const a = document.activeElement; return a ? `${a.tagName} role=${a.getAttribute('role')} label=${(a.getAttribute('aria-label')||a.textContent||'').trim().slice(0,40)}` : 'none'; });
const seq = [];
for (let i = 0; i < 10; i++) { await page.keyboard.press('Tab'); await page.waitForTimeout(250); seq.push(await active()); if (i===2) await page.screenshot({ path: `${tag}-tab3.png` }); }
console.log('NO-SR tab sequence:\n' + seq.join('\n'));
await page.screenshot({ path: `${tag}-tab10.png` });
// With semantics on.
await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
await page.waitForTimeout(800);
const seq2 = [];
for (let i = 0; i < 8; i++) { await page.keyboard.press('Tab'); await page.waitForTimeout(250); seq2.push(await active()); }
console.log('SR tab sequence:\n' + seq2.join('\n'));
await page.screenshot({ path: `${tag}-sr-tab8.png` });
console.log('errors', errs);
await browser.close(); server.close();

// Usage: node screens.mjs --dir BUILD --storage file.json --width W --height H [--font-px 32] --tag TAG --routes /today,/plan
import { createRequire } from 'node:module';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { serve, baseUrl } from '../../../web_serve.mjs';
const { chromium } = createRequire(import.meta.url)('playwright');
const arg = (n, f) => { const i = process.argv.indexOf(n); return i >= 0 ? process.argv[i + 1] : f; };
const dir = arg('--dir'); const W = +arg('--width', 390), H = +arg('--height', 844); const fontPx = arg('--font-px', null);
const tag = arg('--tag', 'scr'); const routes = arg('--routes', '/today').split(',');
const maxScrolls = +arg('--scrolls', 5);
const storage = arg('--storage', null) ? JSON.parse(await readFile(arg('--storage'), 'utf8')) : null;
await mkdir(tag, { recursive: true });
const server = await serve({ dir, base: '/' });
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: W, height: H }, deviceScaleFactor: 1 });
await ctx.clock.setFixedTime(new Date(2026, 11, 16, 9, 0));
if (storage) await ctx.addInitScript((s) => { if (!localStorage.getItem('nouri.profile')) for (const [k, v] of Object.entries(s)) localStorage.setItem(k, v); }, storage);
const page = await ctx.newPage();
const errors = [];
page.on('console', (m) => { if (m.type() === 'error') errors.push(`${page.url()} console: ${m.text()}`); });
page.on('pageerror', (e) => errors.push(`${page.url()} pageerror: ${e}`));
const results = [];
for (const route of routes) {
  await page.goto(`${baseUrl(server)}/#${route}`, { waitUntil: 'networkidle' });
  await page.reload({ waitUntil: 'networkidle' });
  await page.waitForSelector('flutter-view'); await page.waitForTimeout(2500);
  if (fontPx) { await page.evaluate((px) => { document.documentElement.style.fontSize = px + 'px'; }, fontPx); await page.waitForTimeout(1000); }
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  await page.waitForTimeout(1000);
  const safe = route.replace(/[^a-z0-9]+/gi, '_');
  for (let i = 0; i <= maxScrolls; i++) {
    const info = await page.evaluate(() => {
      const lab = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ');
      const nodes = [...document.querySelectorAll('flt-semantics')];
      return {
        heads: [...document.querySelectorAll('h1,h2,h3,h4,h5,h6,[role=heading]')].map((e) => e.tagName + ':' + lab(e).slice(0, 50)),
        buttons: nodes.filter((e) => e.getAttribute('role') === 'button').map((e) => { const r = e.getBoundingClientRect(); return `${lab(e).slice(0, 50)} ${Math.round(r.x)},${Math.round(r.y)} ${Math.round(r.width)}x${Math.round(r.height)}`; }),
        imgs: nodes.filter((e) => e.getAttribute('role') === 'img').map((e) => lab(e).slice(0, 60) || '(none)'),
        hash: location.hash,
      };
    });
    await page.screenshot({ path: `${tag}/${safe}-${i}.png` });
    results.push({ route, i, ...info });
    if (i === maxScrolls) break;
    const before = await page.screenshot();
    await page.mouse.move(W - 40 > W / 2 ? W / 2 : W / 2, H / 2); await page.mouse.wheel(0, Math.round(H * 0.7)); await page.waitForTimeout(900);
    const after = await page.screenshot();
    if (before.equals(after)) break;
  }
}
await writeFile(`${tag}.json`, JSON.stringify({ results, errors }, null, 1));
console.log('errors:', errors.length, errors.slice(0, 10));
await browser.close(); server.close();

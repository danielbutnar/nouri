// Pre-renders the illustration library to WebP at 1x, 2x and 3x.
//
// flutter_svg cannot draw SVG filters (feTurbulence grain, painted edges), so
// every SVG in docs/design/v2/A/img-library is rasterised by Chromium (the same
// engine that rendered the accepted mockup) and written into Flutter's
// resolution-aware asset folders:
//   app/assets/img/<name>.webp, app/assets/img/2.0x/<name>.webp, app/assets/img/3.0x/<name>.webp
//
// Usage: node tool/render_illustrations.mjs [name ...]   (from the repo root)
import { createRequire } from 'node:module';
import { readFile, writeFile, mkdir, readdir } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

// Playwright is installed globally (NODE_PATH), which only CommonJS resolution sees.
const { chromium } = createRequire(import.meta.url)('playwright');

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const source = path.join(root, 'docs/design/v2/A/img-library');
const target = path.join(root, 'app/assets/img');

// Logical (1x) edge length in px. Dishes fill heroes up to 390 px wide;
// groceries are shown at 40 to 120 px (INDEX.md), plus room for crops.
const DISH_EDGE = 400;
const GROCERY_EDGE = 200;
const GROCERIES = new Set(['oua', 'lapte', 'paine', 'mere', 'rosii', 'ceapa', 'orez', 'iaurt', 'branza', 'ulei']);
const SCALES = [1, 2, 3];
const QUALITY = 0.86;

const wanted = process.argv.slice(2);
const names = (await readdir(source))
  .filter((f) => f.endsWith('.svg'))
  .map((f) => f.slice(0, -4))
  .filter((n) => wanted.length === 0 || wanted.includes(n))
  .sort();

const browser = await chromium.launch();
const page = await browser.newPage({ deviceScaleFactor: 1 });
for (const scale of SCALES) {
  await mkdir(scale === 1 ? target : path.join(target, `${scale}.0x`), { recursive: true });
}

for (const name of names) {
  const svg = await readFile(path.join(source, `${name}.svg`), 'utf8');
  const src = `data:image/svg+xml;base64,${Buffer.from(svg).toString('base64')}`;
  const base = GROCERIES.has(name) ? GROCERY_EDGE : DISH_EDGE;
  for (const scale of SCALES) {
    const edge = base * scale;
    await page.setViewportSize({ width: edge, height: edge });
    await page.setContent(
      `<html><body style="margin:0;background:transparent">` +
        `<img id="i" src="${src}" width="${edge}" height="${edge}" style="display:block"></body></html>`,
    );
    await page.waitForFunction(() => document.getElementById('i').complete);
    const png = await page.screenshot({ omitBackground: true, type: 'png' });
    const webp = await page.evaluate(
      async ({ data, edge, quality }) => {
        const img = new Image();
        img.src = `data:image/png;base64,${data}`;
        await img.decode();
        const canvas = document.createElement('canvas');
        canvas.width = edge;
        canvas.height = edge;
        canvas.getContext('2d').drawImage(img, 0, 0);
        return canvas.toDataURL('image/webp', quality).split(',')[1];
      },
      { data: png.toString('base64'), edge, quality: QUALITY },
    );
    const dir = scale === 1 ? target : path.join(target, `${scale}.0x`);
    const bytes = Buffer.from(webp, 'base64');
    await writeFile(path.join(dir, `${name}.webp`), bytes);
    console.log(`${name} ${scale}x ${edge}px ${Math.round(bytes.length / 1024)} KB`);
  }
}
await browser.close();

// Renders the web app icons (favicon, home-screen and maskable icons) from
// the chat avatar of mockup A: an italic Newsreader "N" on paprika.
// Usage: node tool/render_app_icons.mjs   (from the repo root)
import { createRequire } from 'node:module';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

// Playwright is installed globally (NODE_PATH), which only CommonJS resolution sees.
const { chromium } = createRequire(import.meta.url)('playwright');

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const font = path.join(root, 'app/assets/fonts/Newsreader-Italic-Variable.ttf');
const web = path.join(root, 'app/web');

// [file, edge px, maskable]. Maskable icons keep the letter in the 80 % safe zone
// and fill the square; the others are a full-bleed rounded tile.
const ICONS = [
  ['favicon.png', 32, false],
  ['icons/Icon-192.png', 192, false],
  ['icons/Icon-512.png', 512, false],
  ['icons/Icon-maskable-192.png', 192, true],
  ['icons/Icon-maskable-512.png', 512, true],
  ['icons/apple-touch-icon.png', 180, true],
];

const browser = await chromium.launch();
const page = await browser.newPage({ deviceScaleFactor: 1 });
for (const [file, edge, maskable] of ICONS) {
  await page.setViewportSize({ width: edge, height: edge });
  const radius = maskable ? 0 : edge * 0.22;
  const size = edge * (maskable ? 0.5 : 0.62);
  await page.setContent(`<html><head><style>
    @font-face { font-family: N; src: url('file://${font}'); font-style: italic; font-weight: 200 800; }
    body { margin: 0; background: transparent; }
    div { width: ${edge}px; height: ${edge}px; border-radius: ${radius}px; background: #B23A22; color: #FFFCF6;
      display: flex; align-items: center; justify-content: center;
      font: italic 500 ${size}px/1 N; font-variation-settings: 'opsz' 72; padding-bottom: ${edge * 0.04}px; box-sizing: border-box; }
  </style></head><body><div>N</div></body></html>`);
  await page.evaluate(() => document.fonts.ready);
  await page.screenshot({ path: path.join(web, file), omitBackground: true });
  console.log(file);
}
await browser.close();

// Renders the app icons from the chat avatar of mockup A, an italic
// Newsreader "N" on paprika: the web icons (favicon, home-screen, maskable)
// and the native ones (Android launcher, macOS app icon, Windows .ico, the
// Linux/AppImage icon). The Windows .ico is assembled with ImageMagick.
// Usage: node tool/render_app_icons.mjs   (from the repo root)
import { execFileSync } from 'node:child_process';
import { mkdirSync, rmSync } from 'node:fs';
import { createRequire } from 'node:module';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

// Playwright is installed globally (NODE_PATH), which only CommonJS resolution sees.
const { chromium } = createRequire(import.meta.url)('playwright');

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const font = path.join(root, 'app/assets/fonts/Newsreader-Italic-Variable.ttf');
const web = path.join(root, 'app/web');
const app = path.join(root, 'app');

// [file under app/, edge px, style]. 'tile': full-bleed rounded tile (web,
// Android legacy launcher, Windows, Linux). 'mask': the letter in the 80 %
// safe zone, filling the square (maskable web icons). 'mac': macOS app icon
// grid, a rounded square inset by about 10 % with a soft shadow.
const ICONS = [
  ['web/favicon.png', 32, 'tile'],
  ['web/icons/Icon-192.png', 192, 'tile'],
  ['web/icons/Icon-512.png', 512, 'tile'],
  ['web/icons/Icon-maskable-192.png', 192, 'mask'],
  ['web/icons/Icon-maskable-512.png', 512, 'mask'],
  ['web/icons/apple-touch-icon.png', 180, 'mask'],
  ...[['mdpi', 48], ['hdpi', 72], ['xhdpi', 96], ['xxhdpi', 144], ['xxxhdpi', 192]].map(
    ([density, edge]) => [`android/app/src/main/res/mipmap-${density}/ic_launcher.png`, edge, 'tile'],
  ),
  ...[16, 32, 64, 128, 256, 512, 1024].map((edge) => [
    `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_${edge}.png`, edge, 'mac',
  ]),
  ['linux/packaging/app.nouri.nouri.png', 256, 'tile'],
];

// Sizes inside the Windows .ico.
const ICO_SIZES = [16, 24, 32, 48, 64, 128, 256];
const icoDir = path.join(os.tmpdir(), `nouri-ico-${process.pid}`);
mkdirSync(icoDir, { recursive: true });

async function render(page, file, edge, style) {
  await page.setViewportSize({ width: edge, height: edge });
  const inset = style === 'mac' ? edge * 0.1 : 0;
  const tile = edge - 2 * inset;
  const radius = style === 'mask' ? 0 : tile * 0.22;
  const size = style === 'mask' ? edge * 0.5 : tile * 0.62;
  const shadow = style === 'mac' && edge >= 64 ? `box-shadow: 0 ${edge * 0.01}px ${edge * 0.02}px rgba(0,0,0,0.3);` : '';
  await page.setContent(`<html><head><style>
    @font-face { font-family: N; src: url('file://${font}'); font-style: italic; font-weight: 200 800; }
    body { margin: 0; background: transparent; }
    div { position: absolute; left: ${inset}px; top: ${inset}px; width: ${tile}px; height: ${tile}px;
      border-radius: ${radius}px; background: #B23A22; color: #FFFCF6; ${shadow}
      display: flex; align-items: center; justify-content: center;
      font: italic 500 ${size}px/1 N; font-variation-settings: 'opsz' 72; padding-bottom: ${tile * 0.04}px; box-sizing: border-box; }
  </style></head><body><div>N</div></body></html>`);
  await page.evaluate(() => document.fonts.ready);
  mkdirSync(path.dirname(file), { recursive: true });
  await page.screenshot({ path: file, omitBackground: true });
}

const browser = await chromium.launch();
const page = await browser.newPage({ deviceScaleFactor: 1 });
for (const [file, edge, style] of ICONS) {
  await render(page, path.join(app, file), edge, style);
  console.log(file);
}
for (const edge of ICO_SIZES) await render(page, path.join(icoDir, `${edge}.png`), edge, 'tile');
await browser.close();

const ico = path.join(app, 'windows/runner/resources/app_icon.ico');
execFileSync('convert', [...ICO_SIZES.map((edge) => path.join(icoDir, `${edge}.png`)), ico]);
rmSync(icoDir, { recursive: true, force: true });
console.log('windows/runner/resources/app_icon.ico');

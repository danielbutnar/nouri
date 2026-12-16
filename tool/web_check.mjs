// Opens a route of the web build in headless Chromium at the mockup's phone
// size (390 x 844, device scale factor 1), saves a screenshot and fails on
// any console error or uncaught page error.
//
// Usage (from the repo root):
//   node tool/web_check.mjs --route /today --out /tmp/today.png [--build] [--wait 1500]
//   node tool/web_check.mjs --route /today --route /plan/length --out-dir /tmp/shots
//
// --build runs `flutter build web --release --no-web-resources-cdn` first
// (CanvasKit is bundled, so nothing is fetched from a CDN at run time).
// Without it the existing app/build/web is served.
import { createRequire } from 'node:module';
import { mkdir } from 'node:fs/promises';
import { execFileSync } from 'node:child_process';
import path from 'node:path';

import { baseUrl, root, serve } from './web_serve.mjs';

// Playwright is installed globally (NODE_PATH), which only CommonJS resolution sees.
const { chromium } = createRequire(import.meta.url)('playwright');

function parseArgs(argv) {
  const args = { routes: [], wait: 1500, build: false, out: null, outDir: null };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === '--route') args.routes.push(argv[++i]);
    else if (a === '--out') args.out = argv[++i];
    else if (a === '--out-dir') args.outDir = argv[++i];
    else if (a === '--wait') args.wait = Number(argv[++i]);
    else if (a === '--build') args.build = true;
    else throw new Error(`Unknown argument: ${a}`);
  }
  if (args.routes.length === 0) args.routes.push('/today');
  if (args.routes.length > 1 && !args.outDir) throw new Error('Several routes need --out-dir');
  if (args.routes.length === 1 && !args.out && !args.outDir) throw new Error('Give --out or --out-dir');
  return args;
}

const args = parseArgs(process.argv.slice(2));
if (args.build) {
  execFileSync('flutter', ['build', 'web', '--release', '--no-web-resources-cdn'], {
    cwd: path.join(root, 'app'),
    stdio: 'inherit',
  });
}
const server = await serve();
const base = baseUrl(server);
const browser = await chromium.launch();
const failures = [];
try {
  if (args.outDir) await mkdir(args.outDir, { recursive: true });
  for (const route of args.routes) {
    const context = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
    const page = await context.newPage();
    const errors = [];
    page.on('console', (msg) => { if (msg.type() === 'error') errors.push(msg.text()); });
    page.on('pageerror', (err) => errors.push(String(err)));
    page.on('requestfailed', (r) => errors.push(`request failed: ${r.url()} ${r.failure()?.errorText ?? ''}`));
    await page.goto(`${base}/#${route}`, { waitUntil: 'networkidle' });
    await page.waitForSelector('flutter-view', { timeout: 30000 });
    await page.waitForTimeout(args.wait);
    const out = args.outDir ? path.join(args.outDir, `${route.replace(/^\//, '').replace(/\//g, '_') || 'root'}.png`) : args.out;
    await page.screenshot({ path: out });
    console.log(`${route} -> ${out}${errors.length ? ` (${errors.length} console errors)` : ''}`);
    for (const e of errors) failures.push(`${route}: ${e}`);
    await context.close();
  }
} finally {
  await browser.close();
  server.close();
}
if (failures.length) {
  console.error(failures.join('\n'));
  process.exit(1);
}

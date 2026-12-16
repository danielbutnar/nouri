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
import { createServer } from 'node:http';
import { readFile, stat, mkdir } from 'node:fs/promises';
import { execFileSync } from 'node:child_process';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

// Playwright is installed globally (NODE_PATH), which only CommonJS resolution sees.
const { chromium } = createRequire(import.meta.url)('playwright');

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const webRoot = path.join(root, 'app/build/web');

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

const TYPES = {
  '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json',
  '.wasm': 'application/wasm', '.png': 'image/png', '.webp': 'image/webp', '.ttf': 'font/ttf',
  '.otf': 'font/otf', '.css': 'text/css', '.ico': 'image/x-icon', '.svg': 'image/svg+xml',
  '.frag': 'application/octet-stream', '.bin': 'application/octet-stream',
};

function serve() {
  const server = createServer(async (req, res) => {
    const url = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    let file = path.join(webRoot, url);
    if (!file.startsWith(webRoot)) { res.writeHead(403).end(); return; }
    try {
      if ((await stat(file)).isDirectory()) file = path.join(file, 'index.html');
    } catch {
      file = path.join(webRoot, 'index.html');
    }
    try {
      const body = await readFile(file);
      res.writeHead(200, { 'content-type': TYPES[path.extname(file)] ?? 'application/octet-stream' });
      res.end(body);
    } catch {
      res.writeHead(404).end();
    }
  });
  return new Promise((resolve) => server.listen(0, '127.0.0.1', () => resolve(server)));
}

const args = parseArgs(process.argv.slice(2));
if (args.build) {
  execFileSync('flutter', ['build', 'web', '--release', '--no-web-resources-cdn'], {
    cwd: path.join(root, 'app'),
    stdio: 'inherit',
  });
}
await stat(path.join(webRoot, 'index.html')).catch(() => {
  throw new Error('No web build in app/build/web; run with --build');
});

const server = await serve();
const base = `http://127.0.0.1:${server.address().port}`;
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

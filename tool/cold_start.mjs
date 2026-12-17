// Measures the family build's cold start in headless Chromium on the
// mockup's phone (390 x 844), from a release web build (phase 3 review
// finding 24): the size of each file the start fetches, and the app's own
// marks on the performance timeline (app/lib/data/timing): the data files
// fetched, decoded and parsed, the recipe catalogue built, the first screen
// shown. Each run is a fresh browser context (empty cache and storage), so
// it is a first start; the local server sends files uncompressed (GitHub
// Pages compresses them; the gzip sizes are printed too).
//
// Usage (from the repo root, after
// `flutter build web --release --no-web-resources-cdn --base-href /nouri/` in app/):
//   node tool/cold_start.mjs [--base /nouri/] [--dir app/build/web] [--runs 5] [--cpu 4]
// --cpu N slows the CPU N times (Chrome's throttling), to approach a phone.
// --returning starts with a finished setup on the device (a made-up adult,
// no name), as a person opens Nouri each day: the plan is made at start.
// Without it the start is a first run, which opens setup and builds no
// catalogue (its mark is then missing).
import { createRequire } from 'node:module';
import path from 'node:path';
import { gzipSync } from 'node:zlib';

import { baseUrl, root, serve, webRoot } from './web_serve.mjs';

const { chromium } = createRequire(import.meta.url)('playwright');

const arg = (name, fallback) => {
  const i = process.argv.indexOf(name);
  return i >= 0 ? process.argv[i + 1] : fallback;
};
const base = arg('--base', '/');
const dir = path.resolve(root, arg('--dir', webRoot));
const runs = Number(arg('--runs', '5'));
const cpu = Number(arg('--cpu', '1'));
const returning = process.argv.includes('--returning');

// A finished setup as the app stores it (on the web each record is a JSON
// string under "nouri." + key): made up, no name.
const PROFILE = JSON.stringify({
  version: 1,
  savedAt: '2026-12-16T09:00:00.000',
  data: {
    name: '', birthDate: '1990-05-01', consent: { body: false, conditionsAndMedicines: false }, sex: 'male', city: '',
    conditions: [], otherCondition: '', medicines: [], noMedicines: false, limits: [], noLimits: false,
    eatingScreen: { takenOn: '2026-12-16', positive: false, history: 'no', restrictsForOtherReasons: false },
    goals: [], whys: [], completedOn: '2026-12-16',
  },
});

const MARKS = ['nouri-data-fetch', 'nouri-data-fetched', 'nouri-data-parsed', 'nouri-catalogue', 'nouri-app-shown'];
const median = (xs) => [...xs].sort((a, b) => a - b)[Math.floor(xs.length / 2)];

const server = await serve({ dir, base });
const browser = await chromium.launch();
const results = [];
let sizes = {};
try {
  for (let run = 0; run < runs; run++) {
    const context = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 });
    if (returning) {
      await context.addInitScript((profile) => {
        localStorage.setItem('nouri.profile', JSON.stringify(profile));
      }, PROFILE);
    }
    const page = await context.newPage();
    const errors = [];
    page.on('console', (m) => m.type() === 'error' && errors.push(m.text()));
    page.on('pageerror', (e) => errors.push(String(e)));
    const files = {};
    page.on('response', async (r) => {
      const name = new URL(r.url()).pathname.slice(base.length - 1);
      try {
        const body = await r.body();
        files[name] = { bytes: body.length, gzip: gzipSync(body, { level: 9 }).length };
      } catch {
        // A redirect or an aborted request has no body.
      }
    });
    if (cpu > 1) {
      const cdp = await context.newCDPSession(page);
      await cdp.send('Emulation.setCPUThrottlingRate', { rate: cpu });
    }
    await page.goto(`${baseUrl(server)}${base}`);
    await page.waitForFunction(() => performance.getEntriesByName('nouri-app-shown').length > 0, null, {
      timeout: 120000,
    });
    // The catalogue (and the plan) may be built in the frames after the first.
    if (returning) {
      await page
        .waitForFunction(() => performance.getEntriesByName('nouri-catalogue').length > 0, null, { timeout: 15000 })
        .catch(() => {});
    }
    const marks = await page.evaluate((names) => {
      const at = (n) => performance.getEntriesByName(n)[0]?.startTime ?? null;
      return Object.fromEntries(names.map((n) => [n, at(n)]));
    }, MARKS);
    if (errors.length) throw new Error(`Console errors: ${errors.join('\n')}`);
    // Setup builds no catalogue: a missing mark means the stored setup was not read.
    if (returning && marks['nouri-catalogue'] == null) throw new Error('No catalogue built: did the app open setup?');
    results.push({
      fetchStart: marks['nouri-data-fetch'],
      fetch: marks['nouri-data-fetched'] - marks['nouri-data-fetch'],
      parse: marks['nouri-data-parsed'] - marks['nouri-data-fetched'],
      catalogue: marks['nouri-catalogue'] == null ? NaN : marks['nouri-catalogue'] - marks['nouri-data-parsed'],
      firstScreen: marks['nouri-app-shown'] - (marks['nouri-catalogue'] ?? marks['nouri-data-parsed']),
      total: marks['nouri-app-shown'],
    });
    sizes = files;
    await context.close();
  }
} finally {
  await browser.close();
  server.close();
}

const kb = (n) => `${(n / 1024).toFixed(0)} KB`;
console.log(`Files fetched at start (uncompressed, gzip -9):`);
for (const [name, { bytes, gzip }] of Object.entries(sizes).sort((a, b) => b[1].bytes - a[1].bytes)) {
  if (bytes >= 10 * 1024) console.log(`  ${name}: ${kb(bytes)}, ${kb(gzip)}`);
}
const total = Object.values(sizes).reduce((s, f) => s + f.bytes, 0);
const totalGzip = Object.values(sizes).reduce((s, f) => s + f.gzip, 0);
console.log(`  all ${Object.keys(sizes).length} files: ${kb(total)}, ${kb(totalGzip)}`);
console.log(`\n${runs} cold starts (${returning ? 'returning person' : 'first run'}), CPU x${cpu}, ms (median; each run):`);
for (const key of ['fetchStart', 'fetch', 'parse', 'catalogue', 'firstScreen', 'total']) {
  const xs = results.map((r) => r[key]);
  console.log(`  ${key.padEnd(12)} ${median(xs).toFixed(0).padStart(6)}   [${xs.map((x) => x.toFixed(0)).join(', ')}]`);
}

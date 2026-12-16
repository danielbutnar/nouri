// Walks the whole app in the web build, the way a person would, in one
// session at the mockup's phone size (390 x 844, 1x). Each step taps a
// control through the accessibility tree (the labels a screen reader
// reads), checks what changed and saves a screenshot. Fails on any console
// error, uncaught page error, failed request or unmet check. Ends with a
// contact sheet of every screenshot.
//
// Usage (from the repo root, after `flutter build web --release --no-web-resources-cdn`):
//   node tool/web_walk.mjs [--out-dir docs/design/build-screens]
import { createRequire } from 'node:module';
import { mkdir, readdir, readFile, rm } from 'node:fs/promises';
import path from 'node:path';

import { baseUrl, root, serve } from './web_serve.mjs';

// Playwright is installed globally (NODE_PATH), which only CommonJS resolution sees.
const { chromium } = createRequire(import.meta.url)('playwright');

const outFlag = process.argv.indexOf('--out-dir');
const outDir = path.resolve(root, outFlag >= 0 ? process.argv[outFlag + 1] : 'docs/design/build-screens');
const phone = { width: 390, height: 844 };

// Every step of the walk, in order: [screenshot name, action, texts the screen must then show].
const walk = [
  ['01-today', null, ['Today', 'Tonight: Tocăniță de fasole']],
  ['02-add', (w) => w.tap('Add a meal'), ['Take a photo']],
  ['03-camera', (w) => w.tap('Take a photo'), ['Take photo']],
  ['04-guess', (w) => w.tap('Take photo', { wait: 2500 }), ['Ciorbă de burtă', "That's right"]],
  ['05-portion', (w) => w.tap("That's right"), ['How big was the bowl?']],
  ['06-learned', (w) => w.tap('Confirm'), ["I'll remember your bowl"]],
  ['07-today-lunch', (w) => w.tap('Back to Today'), ['LUNCH Just added Ciorbă de burtă']],
  ['08-plan', (w) => w.tap('Plan', { exact: true }), ['Your plan', '7 days · Change']],
  ['09-plan-length', (w) => w.tap('7 days · Change'), ['14 days', 'Apply to plan']],
  ['10-plan-length-14', (w) => w.tap('14 days', { exact: true }), ['Apply to plan']],
  ['11-plan-14', (w) => w.tap('Apply to plan'), ['14 days · Change', 'Tue 29 Dec, draft']],
  ['12-swap', (w) => w.tap('Swap', { exact: true }), ['Pui cu orez']],
  ['13-plan-swapped', (w) => w.tap('Pui cu orez'), ['DINNER · 19:00 Pui cu orez']],
  ['14-recipe', (w) => w.tap('DINNER · 19:00 Pui cu orez'), ['RECIPE · FROM YOUR PLAN Pui cu orez', 'Start cooking']],
  ['15-recipe-5-servings', async (w) => {
    await w.tap('More servings');
    await w.tap('More servings');
    await w.scroll(300);
  }, ['5 servings']],
  ['16-cook', (w) => w.tap('Start cooking'), ['PUI CU OREZ · 5 SERVINGS', 'Next step']],
  ['17-cook-step-2', (w) => w.tap('Next step'), ['Back']],
  ['18-shop', async (w) => {
    await w.tap('Close cooking mode');
    await w.tap('Back', { exact: true });
    await w.tap('Shop', { exact: true });
  }, ['Shopping', '0 of 12 in the basket', 'Prices from 14 Dec at Lidl']],
  ['19-shop-kaufland', (w) => w.tap('Kaufland', { exact: true }), ['Prices from 14 Dec at Kaufland']],
  ['20-shop-ticked', async (w) => {
    await w.tap('In the basket: Roșii');
    await w.tap('In the basket: Ceapă galbenă');
    await w.tap('In the basket: Vinete', { wait: 2500 });
  }, ['3 of 12 in the basket']],
  ['21-me', (w) => w.tap('Me', { exact: true }), ['Română', 'Household']],
  ['22-me-romana', (w) => w.tap('Română', { exact: true }), ['Azi', 'Listă', 'Eu']],
  ['23-today-again', async (w) => {
    await w.tap('English', { exact: true });
    await w.tap('Today', { exact: true });
  }, ['LUNCH Just added Ciorbă de burtă', 'Tonight: Pui cu orez']],
  ['24-chat', (w) => w.tap('Tell Nouri'), ['Demo: send a red-flag message']],
  ['25-emergency', (w) => w.tap('Demo: send a red-flag message'), ['Call 112']],
  ['26-emergency-after-browser-back', (w) => w.back(), ['Call 112']],
  ['27-emergency-safe-button', (w) => w.page.waitForTimeout(4500), ["I'm safe now"]],
  ['28-safe', (w) => w.tap("I'm safe now"), ['Tell Ana', 'Back to Today']],
  ['29-today-paused', (w) => w.tap('Back to Today'), ['Prompts paused until tomorrow', 'LUNCH Just added Ciorbă de burtă']],
];

// Labels of every node in the accessibility tree, one per node.
const labels = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics, header')].map((e) =>
    (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')));

function walker(page) {
  return {
    page,
    async tap(name, { exact = false, wait = 1200 } = {}) {
      const handle = await page.evaluateHandle(({ name, exact }) => {
        const label = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ');
        return [...document.querySelectorAll('flt-semantics[role="button"]')]
          .find((e) => (exact ? label(e) === name : label(e).startsWith(name))) ?? null;
      }, { name, exact });
      const button = handle.asElement();
      if (!button) throw new Error(`No button "${name}"`);
      await button.click();
      await page.waitForTimeout(wait);
    },
    async back() {
      await page.goBack();
      await page.waitForTimeout(1200);
    },
    async scroll(dy) {
      await page.mouse.move(phone.width / 2, phone.height / 2);
      await page.mouse.wheel(0, dy);
      await page.waitForTimeout(800);
    },
  };
}

async function contactSheet(browser, files) {
  const page = await browser.newPage({ viewport: { width: 1600, height: 800 } });
  const cells = await Promise.all(files.map(async (f) => {
    const png = (await readFile(path.join(outDir, f))).toString('base64');
    return `<figure><img src="data:image/png;base64,${png}"><figcaption>${f.replace('.png', '')}</figcaption></figure>`;
  }));
  await page.setContent(`<style>
    body { margin: 24px; background: #E9E1D2; font: 14px system-ui; display: grid; grid-template-columns: repeat(7, 195px); gap: 20px 24px; }
    figure { margin: 0; } img { width: 195px; height: 422px; display: block; border-radius: 12px; box-shadow: 0 2px 8px #0003; }
    figcaption { margin-top: 6px; color: #251D17; }
  </style>${cells.join('')}`, { waitUntil: 'load' });
  await page.screenshot({ path: path.join(outDir, 'contact.png'), fullPage: true });
  await page.close();
}

const server = await serve();
const browser = await chromium.launch();
const failures = [];
try {
  await rm(outDir, { recursive: true, force: true });
  await mkdir(outDir, { recursive: true });
  const context = await browser.newContext({ viewport: phone, deviceScaleFactor: 1 });
  const page = await context.newPage();
  page.on('console', (msg) => { if (msg.type() === 'error') failures.push(`console: ${msg.text()}`); });
  page.on('pageerror', (err) => failures.push(`page error: ${err}`));
  page.on('requestfailed', (r) => failures.push(`request failed: ${r.url()} ${r.failure()?.errorText ?? ''}`));
  await page.goto(`${baseUrl(server)}/#/today`, { waitUntil: 'networkidle' });
  await page.waitForSelector('flutter-view', { timeout: 30000 });
  await page.waitForTimeout(2500);
  // Turn on the accessibility tree, as a screen reader would.
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  await page.waitForTimeout(800);
  const w = walker(page);
  for (const [name, act, expected] of walk) {
    try {
      if (act) await act(w);
      const seen = (await labels(page)).join('\n');
      const missing = expected.filter((text) => !seen.includes(text));
      if (missing.length) failures.push(`${name}: missing ${missing.map((m) => `"${m}"`).join(', ')}`);
    } catch (err) {
      failures.push(`${name}: ${err.message}`);
    }
    await page.screenshot({ path: path.join(outDir, `${name}.png`) });
    console.log(`${name}.png`);
  }
  await context.close();
  await contactSheet(browser, (await readdir(outDir)).filter((f) => f.endsWith('.png')).sort());
  console.log('contact.png');
} finally {
  await browser.close();
  server.close();
}
if (failures.length) {
  console.error(failures.join('\n'));
  process.exit(1);
}
console.log(`Walked ${walk.length} steps with no console errors.`);

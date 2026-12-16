// Walks the whole app in the web build, the way a person would, in one
// session at the mockup's phone size (390 x 844, 1x). Each step taps a
// control through the accessibility tree (the labels a screen reader
// reads), checks what changed and saves a screenshot. Fails on any console
// error, uncaught page error, failed request or unmet check. Ends with a
// contact sheet of every screenshot.
//
// The browser's clock is fixed to the mockup's day (Wednesday 16 December
// 2026, 09:00 local), so dates on screen do not depend on when it runs.
// Reloads (w.reload, w.load) check what the device keeps (0009): a logged
// meal, the water count, a swap, shop ticks, "Not today", and that an
// emergency cannot be skipped by reloading (0003). The walk starts with
// first-run setup (0002 #5) on an empty phone, and ends by deleting all data
// from Me and checking that setup starts again.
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
  // First-run setup: every address leads here until it is finished.
  ['00a-setup-language', null, ['Language', 'tu', 'dumneavoastră', '1 of 15']],
  ['00b-setup-welcome', async (w) => {
    await w.tap('English', { exact: true });
    await w.tap('Continue', { exact: true });
  }, ['Nouri helps you eat well, your way', 'Why Nouri asks']],
  ['00c-setup-birth-date', async (w) => {
    await w.type(0, 'Daniel');
    await w.tap('Continue', { exact: true });
  }, ['When were you born?']],
  ['00d-setup-consent', async (w) => {
    await w.type(0, '1');
    await w.type(1, '5');
    await w.type(2, '1990');
    await w.tap('Continue', { exact: true });
  }, ['What may Nouri keep?', 'Always kept']],
  ['00e-setup-sex', async (w) => {
    await w.tap('Height and weight');
    await w.tap('Conditions, medicines and limits');
    await w.tap('Continue', { exact: true });
  }, ['Sex at birth', '5 of 19']],
  ['00f-setup-body', async (w) => {
    await w.tap('Male', { exact: true });
    await w.tap('Continue', { exact: true });
  }, ['Height and weight']],
  ['00g-setup-place', async (w) => {
    await w.type(0, '180');
    await w.type(1, '80');
    await w.tap('Continue', { exact: true });
  }, ['Where do you live?']],
  ['00h-setup-eating', async (w) => {
    await w.tap('Romania', { exact: true });
    await w.tap('Continue', { exact: true });
  }, ['How do you eat?']],
  ['00i-setup-avoid', (w) => w.tap('Skip', { exact: true }), ['Foods you avoid', 'ALLERGENS AND INTOLERANCES']],
  ['00j-setup-conditions', (w) => w.tap('Continue', { exact: true }), ['Has a doctor told you']],
  ['00k-setup-medicines', (w) => w.tap('Skip', { exact: true }), ['Do you take any medicines?']],
  ['00l-setup-limits', (w) => w.tap('I take no medicines'), ['Has a doctor or dietitian set you a limit?']],
  ['00m-setup-eating-questions', (w) => w.tap('No limits'), ['A few questions about eating']],
  ['00n-setup-goals', async (w) => {
    await w.tapAll('No', 7);
    await w.tap('Continue', { exact: true });
  }, ['What do you want from Nouri?', 'Lose body fat']],
  ['00o-setup-numbers', async (w) => {
    await w.tap('Everyday health');
    await w.tap('Continue', { exact: true });
  }, ['Do you want to see calories and nutrient numbers?']],
  ['00p-setup-activity', async (w) => {
    await w.tap('Yes, show numbers');
    await w.tap('Continue', { exact: true });
  }, ['How active are you?']],
  ['00q-setup-reminders', (w) => w.tap('Skip', { exact: true }), ['How many reminders a day?']],
  ['00r-setup-done', (w) => w.tap('Continue', { exact: true }), ["You're set, Daniel", 'Start using Nouri']],
  ['01-today', (w) => w.tap('Start using Nouri'), ['Today', 'Tonight, an example dish: Tocăniță de fasole']],
  ['02-add', (w) => w.tap('Add a meal'), ['Take a photo']],
  ['03-camera', (w) => w.tap('Take a photo'), ['Take photo']],
  ['04-guess', (w) => w.tap('Take photo', { wait: 2500 }), ['Ciorbă de burtă', "That's right"]],
  ['05-portion', (w) => w.tap("That's right"), ['How big was the bowl?']],
  ['06-learned', (w) => w.tap('Confirm'), ["I'll remember your bowl"]],
  ['07-today-lunch', (w) => w.tap('Back to Today'), ['LUNCH Just added Ciorbă de burtă', 'WATER 0 of 7–8 glasses']],
  ['07a-today-water', async (w) => {
    await w.scroll(400);
    await w.tap('One more glass', { exact: true });
    await w.tap('One more glass', { exact: true });
  }, ['WATER 2 of 7–8 glasses']],
  ['07b-today-after-reload', (w) => w.reload(), ['LUNCH Just added Ciorbă de burtă', 'WATER 2 of 7–8 glasses']],
  ['08-plan', (w) => w.tap('Plan', { exact: true }), ['Your plan', '7 days · Change']],
  ['09-plan-length', (w) => w.tap('7 days · Change'), ['14 days', 'Apply to plan']],
  ['10-plan-length-14', (w) => w.tap('14 days', { exact: true }), ['Apply to plan']],
  ['11-plan-14', (w) => w.tap('Apply to plan'), ['14 days · Change', 'Tue 29 Dec, draft']],
  ['12-swap', (w) => w.tap('Swap', { exact: true }), ['Pui cu orez']],
  ['13-plan-swapped', (w) => w.tap('Pui cu orez'), ['DINNER · 19:00 Pui cu orez']],
  ['14-recipe', (w) => w.tap('DINNER · 19:00 Pui cu orez'), ['EXAMPLE RECIPE · FROM YOUR PLAN Pui cu orez', 'Start cooking']],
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
  ['21-me', (w) => w.tap('Me', { exact: true }), ['Română', 'Household', 'Daniel']],
  ['22-me-romana', (w) => w.tap('Română', { exact: true }), ['Azi', 'Listă', 'Eu']],
  ['23-today-again', async (w) => {
    await w.tap('English', { exact: true });
    await w.tap('Today', { exact: true });
  }, ['LUNCH Just added Ciorbă de burtă', 'Tonight, an example dish: Pui cu orez']],
  ['24-chat', (w) => w.tap('Tell Nouri'), ['Demo: send a red-flag message']],
  ['25-emergency', (w) => w.tap('Demo: send a red-flag message'), ['Call 112']],
  ['25a-emergency-after-reload', (w) => w.reload(), ['Call 112']],
  ['25b-emergency-after-opening-today', (w) => w.load('/today'), ['Call 112']],
  ['26-emergency-after-browser-back', (w) => w.back(), ['Call 112']],
  ['27-emergency-safe-button', (w) => w.page.waitForTimeout(4500), ["I'm safe now"]],
  ['28-safe', (w) => w.tap("I'm safe now"), ['Tell Ana', 'Back to Today']],
  ['29-today-paused', (w) => w.tap('Back to Today'), ['Prompts paused until tomorrow', 'LUNCH Just added Ciorbă de burtă']],
  ['30-today-after-reload', (w) => w.reload(), [
    'Prompts paused until tomorrow', 'LUNCH Just added Ciorbă de burtă', 'WATER 2 of 7–8 glasses', 'Tonight, an example dish: Pui cu orez',
  ]],
  ['31-shop-after-reload', (w) => w.tap('Shop', { exact: true }), ['3 of 12 in the basket', 'Prices from 14 Dec at Kaufland']],
  ['32-me-delete', async (w) => {
    await w.tap('Me', { exact: true });
    await w.scroll(2000);
    await w.tap('Delete all my data on this phone');
  }, ['Delete all my data?', 'Keep my data']],
  ['33-me-deleted', (w) => w.tap('Delete', { exact: true }), ['Deleted. Nothing of yours is left on this phone.']],
  // Nothing of the person is left, so the app starts setup again.
  ['34-setup-after-delete', (w) => w.reload(), ['Language', '1 of 15']],
];

// Labels of every node in the accessibility tree, one per node.
const labels = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics, header')].map((e) =>
    (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')));

// Waits for Flutter to start and turns on the accessibility tree, as a
// screen reader would.
async function ready(page) {
  await page.waitForSelector('flutter-view', { timeout: 30000 });
  await page.waitForTimeout(2500);
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  await page.waitForTimeout(800);
}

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
    // Reloads the page, as pulling down or reopening the PWA does.
    async reload() {
      await page.reload({ waitUntil: 'networkidle' });
      await ready(page);
    },
    // Opens [route] as a fresh page load (a typed address or a bookmark).
    async load(route) {
      await page.goto(`${page.url().split('#')[0]}#${route}`, { waitUntil: 'networkidle' });
      await page.reload({ waitUntil: 'networkidle' });
      await ready(page);
    },
    // Types [text] into the [index]th text field on screen (fields are in
    // screen order; inputs left behind by earlier screens have no size and
    // are not counted).
    async type(index, text) {
      const boxes = [];
      for (const e of await page.$$('input, textarea')) {
        const box = await e.boundingBox();
        if (box?.width) boxes.push(box);
      }
      const box = boxes.sort((a, b) => a.y - b.y || a.x - b.x)[index];
      if (!box) throw new Error(`No text field ${index}`);
      await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
      await page.waitForTimeout(400);
      await page.keyboard.press('ControlOrMeta+A');
      await page.keyboard.type(text);
      await page.waitForTimeout(400);
    },
    // Taps [count] buttons named exactly [name], top to bottom, each one not
    // yet selected, scrolling down when none is on screen.
    async tapAll(name, count) {
      for (let tapped = 0, scrolls = 0; tapped < count; ) {
        const handle = await page.evaluateHandle((name) => {
          const label = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim();
          const on = (e) => ['aria-selected', 'aria-pressed', 'aria-checked', 'aria-current'].some((a) => e.getAttribute(a) === 'true');
          return [...document.querySelectorAll('flt-semantics[role="button"]')]
            .find((e) => label(e) === name && !on(e) && e.getBoundingClientRect().bottom < 740) ?? null;
        }, name);
        const button = handle.asElement();
        if (button) {
          await button.click();
          await page.waitForTimeout(500);
          tapped++;
        } else {
          if (++scrolls > 12) throw new Error(`Only ${tapped} of ${count} "${name}" buttons found`);
          await page.mouse.move(phone.width / 2, phone.height / 2);
          await page.mouse.wheel(0, 200);
          await page.waitForTimeout(600);
        }
      }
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
  // Clear only the walk's own screenshots: sub-folders (pass2/ ...) hold
  // other screenshots and are kept.
  await mkdir(outDir, { recursive: true });
  for (const f of await readdir(outDir)) if (f.endsWith('.png')) await rm(path.join(outDir, f));
  const context = await browser.newContext({ viewport: phone, deviceScaleFactor: 1 });
  await context.clock.setFixedTime(new Date(2026, 11, 16, 9, 0));
  const page = await context.newPage();
  page.on('console', (msg) => { if (msg.type() === 'error') failures.push(`console: ${msg.text()}`); });
  page.on('pageerror', (err) => failures.push(`page error: ${err}`));
  page.on('requestfailed', (r) => failures.push(`request failed: ${r.url()} ${r.failure()?.errorText ?? ''}`));
  await page.goto(`${baseUrl(server)}/#/today`, { waitUntil: 'networkidle' });
  await ready(page);
  const w = walker(page);
  for (const [name, act, expected] of walk) {
    try {
      if (act) await act(w);
      const seen = (await labels(page)).join('\n');
      const missing = expected.filter((text) => !seen.includes(text));
      if (missing.length) {
        failures.push(`${name}: missing ${missing.map((m) => `"${m}"`).join(', ')}`);
        if (process.env.WALK_DEBUG) console.log(seen);
      }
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

// Walks the whole app in the web build, the way a person would, in one
// session on a phone-sized screen. Each step taps a control through the
// accessibility tree (the labels a screen reader reads), checks what changed
// and saves a screenshot. Fails on any console error, uncaught page error,
// failed request or unmet check. Ends with a contact sheet of every
// screenshot.
//
// The browser's clock is fixed to the mockup's day (Wednesday 16 December
// 2026, 09:00 local), so dates on screen do not depend on when it runs.
// Reloads (w.reload, w.load) check what the device keeps (0009). The walk
// starts with first-run setup (0002 #5) on an empty phone and ends by
// deleting all data from Me and checking that setup starts again.
//
// Every pushed screen (pages and sheets over the tabs) is left the way a
// person would: through its own Back, Close or Done control, never by
// loading another address, so each step also checks that the screen has a
// visible way back.
//
// The emergency steps use the red-flag demo link, which only demo builds
// show (`--dart-define=NOURI_DEMO=true`); `--no-demo` skips them and checks
// that the link is absent, for the build the family uses.
//
// Usage (from the repo root, after a web build in app/):
//   node tool/web_walk.mjs [--out-dir DIR] [--prefix walk-] [--dir app/build/web]
//                          [--base /nouri/] [--device "iPhone 13"] [--no-demo] [--contact contact.png]
// GitHub Pages serves the app under /nouri/: build with `--base-href /nouri/`
// and walk with `--base /nouri/`.
// WALK_DEBUG=1 prints every screen's labels; WALK_STOP=N stops after N steps.
import { createRequire } from 'node:module';
import { mkdir, readdir, readFile, rm } from 'node:fs/promises';
import path from 'node:path';

import { baseUrl, root, serve, webRoot } from './web_serve.mjs';

// Playwright is installed globally (NODE_PATH), which only CommonJS resolution sees.
const { chromium, devices } = createRequire(import.meta.url)('playwright');

const arg = (name, fallback) => {
  const i = process.argv.indexOf(name);
  return i >= 0 ? process.argv[i + 1] : fallback;
};
const outDir = path.resolve(root, arg('--out-dir', 'docs/design/build-screens'));
const prefix = arg('--prefix', '');
const buildDir = path.resolve(root, arg('--dir', webRoot));
const base = arg('--base', '/');
const deviceName = arg('--device', null);
const demo = !process.argv.includes('--no-demo');
const dump = Boolean(process.env.WALK_DEBUG);

// The mockup's phone (390 x 844, 1x), or a Playwright device profile.
const device = deviceName ? devices[deviceName] : { viewport: { width: 390, height: 844 }, deviceScaleFactor: 1 };
if (!device) throw new Error(`No Playwright device "${deviceName}"`);
const phone = device.viewport;

// A way back, as each pushed screen labels it.
const BACK = ['Back', 'Close', 'Done', "I'm safe now", 'Retake photo', 'Back to Today', 'Not now', 'Keep my data', 'Keep using Nouri on this phone'];

// Every step of the walk, in order: [screenshot name, action, texts the
// screen must then show, options]. Options: `back` checks the screen has
// a way back; `demo` marks a step that needs the red-flag demo link.
const walk = [
  // First-run setup: every address leads here until it is finished.
  ['setup-language', null, ['Language', 'tu', 'dumneavoastră', '1 of 15']],
  ['setup-welcome', async (w) => {
    await w.tap('English', { exact: true });
    await w.tap('Continue', { exact: true });
  }, ['Nouri helps you eat well, your way', 'Why Nouri asks'], { back: true }],
  ['setup-birth-date', async (w) => {
    await w.type(0, 'Daniel');
    await w.tap('Continue', { exact: true });
  }, ['When were you born?'], { back: true }],
  ['setup-consent', async (w) => {
    await w.type(0, '1');
    await w.type(1, '5');
    await w.type(2, '1990');
    await w.tap('Continue', { exact: true });
  }, ['What may Nouri keep?', 'Always kept'], { back: true }],
  ['setup-sex', async (w) => {
    await w.tap('Height and weight');
    await w.tap('Conditions, medicines and limits');
    await w.tap('Continue', { exact: true });
  }, ['Sex at birth', '5 of 19'], { back: true }],
  ['setup-body', async (w) => {
    await w.tap('Male', { exact: true });
    await w.tap('Continue', { exact: true });
  }, ['Height and weight'], { back: true }],
  ['setup-place', async (w) => {
    await w.type(0, '180');
    await w.type(1, '80');
    await w.tap('Continue', { exact: true });
  }, ['Where do you live?'], { back: true }],
  ['setup-eating', async (w) => {
    await w.tap('Romania', { exact: true });
    await w.tap('Continue', { exact: true });
  }, ['How do you eat?'], { back: true }],
  ['setup-avoid', (w) => w.tap('Skip', { exact: true }), ['Foods you avoid', 'ALLERGENS AND INTOLERANCES'], { back: true }],
  ['setup-conditions', (w) => w.tap('Continue', { exact: true }), ['Has a doctor told you'], { back: true }],
  ['setup-medicines', (w) => w.tap('Skip', { exact: true }), ['Do you take any medicines?'], { back: true }],
  ['setup-limits', (w) => w.tap('I take no medicines'), ['Has a doctor or dietitian set you a limit?'], { back: true }],
  ['setup-eating-questions', (w) => w.tap('No limits'), ['A few questions about eating'], { back: true }],
  ['setup-goals', async (w) => {
    await w.tapAll('No', 7);
    await w.tap('Continue', { exact: true });
  }, ['What do you want from Nouri?', 'Lose body fat'], { back: true }],
  ['setup-numbers', async (w) => {
    await w.tap('Everyday health');
    await w.tap('Continue', { exact: true });
  }, ['Do you want to see calories and nutrient numbers?'], { back: true }],
  ['setup-activity', async (w) => {
    await w.tap('Yes, show numbers');
    await w.tap('Continue', { exact: true });
  }, ['How active are you?'], { back: true }],
  ['setup-reminders', (w) => w.tap('Skip', { exact: true }), ['How many reminders a day?'], { back: true }],
  ['setup-done', (w) => w.tap('Continue', { exact: true }), ["You're set, Daniel", 'Start using Nouri']],

  // Today and logging a meal by photo.
  ['today', (w) => w.tap('Start using Nouri'), ['Today', 'Tonight, an example dish: Tocăniță de fasole']],
  ['add', (w) => w.tap('Add a meal'), ['Take a photo'], { back: true }],
  ['camera', (w) => w.tap('Take a photo'), ['Take photo'], { back: true }],
  ['guess', (w) => w.tap('Take photo', { wait: 2500 }), ['Ciorbă de burtă', "That's right"], { back: true }],
  ['portion', (w) => w.tap("That's right"), ['How big was the bowl?'], { back: true }],
  ['learned', (w) => w.tap('Confirm'), ["I'll remember your bowl"], { back: true }],
  ['today-lunch', (w) => w.tap('Back to Today'), ['LUNCH Just added Ciorbă de burtă']],

  // Water: the Today card, then the detail screen.
  ['today-water', async (w) => {
    await w.scroll(400);
    await w.expect('WATER 0 of 7–8 glasses');
    await w.tap('One more glass', { exact: true });
    await w.tap('One more glass', { exact: true });
  }, ['WATER 2 of 7–8 glasses']],
  ['water', (w) => w.tap('WATER'), ['TODAY · DRINKS', '2 glasses', 'THIS WEEK'], { back: true }],
  ['water-added', (w) => w.tap('One more glass', { exact: true }), ['3 glasses'], { back: true }],
  ['today-after-water', (w) => w.tap('Back', { exact: true }), ['WATER 3 of 7–8 glasses']],
  ['today-after-reload', async (w) => {
    await w.reload();
    await w.scroll(400);
  }, ['LUNCH Just added Ciorbă de burtă', 'WATER 3 of 7–8 glasses']],

  // Plan, swap, recipe and cooking.
  ['plan', (w) => w.tap('Plan', { exact: true }), ['Your plan', '7 days · Change']],
  ['plan-length', (w) => w.tap('7 days · Change'), ['14 days', 'Apply to plan'], { back: true }],
  ['plan-length-14', (w) => w.tap('14 days', { exact: true }), ['Apply to plan'], { back: true }],
  ['plan-14', (w) => w.tap('Apply to plan'), ['14 days · Change', 'Tue 29 Dec, draft']],
  ['swap', (w) => w.tap('Swap', { exact: true }), ['Pui cu orez'], { back: true }],
  ['plan-swapped', (w) => w.tap('Pui cu orez'), ['DINNER · 19:00 Pui cu orez']],
  ['recipe', (w) => w.tap('DINNER · 19:00 Pui cu orez'), ['EXAMPLE RECIPE · FROM YOUR PLAN Pui cu orez', 'Start cooking'], { back: true }],
  ['recipe-5-servings', async (w) => {
    await w.tap('More servings');
    await w.tap('More servings');
    await w.scroll(300);
  }, ['5 servings'], { back: true }],
  ['cook', (w) => w.tap('Start cooking'), ['PUI CU OREZ · 5 SERVINGS', 'Next step'], { back: true }],
  ['cook-step-2', (w) => w.tap('Next step'), ['Back'], { back: true }],
  ['plan-after-cook', async (w) => {
    await w.tap('Close cooking mode');
    await w.tap('Back', { exact: true });
  }, ['Your plan', '14 days · Change']],

  // Me: stores, then Shop with the chosen stores.
  ['me', (w) => w.tap('Me', { exact: true }), ['SETTINGS AND DATA', 'Stores']],
  ['stores', (w) => w.tap('Stores'), ['PRICES FOR THE SHOPPING LIST', 'ADD A STORE'], { back: true }],
  ['stores-added', (w) => w.tap('Carrefour'), ['Make Carrefour the default'], { back: true }],
  ['me-after-stores', (w) => w.tap('Back', { exact: true }), ['4 stores']],
  ['shop', (w) => w.tap('Shop', { exact: true }), ['Shopping', 'in the basket', 'Example prices from 14 Dec at Lidl']],
  ['shop-store-picker', (w) => w.tap('Prices at Lidl. Change store'), ['Price the list at', 'Carrefour', 'Add or remove stores'], { back: true }],
  ['shop-kaufland', (w) => w.tap('Kaufland'), ['Example prices from 14 Dec at Kaufland']],
  ['shop-ticked', async (w) => {
    await w.tap('In the basket: Roșii');
    await w.tap('In the basket: Ceapă galbenă', { wait: 2500 });
  }, ['2 of']],

  // Me: food preferences, reminders, account, language.
  ['me-food', async (w) => {
    await w.tap('Me', { exact: true });
    await w.scroll(700);
  }, ['Food preferences', 'Your answers']],
  ['food-preferences', (w) => w.tap('Food preferences'), ['LIKES, DISLIKES AND FOODS YOU AVOID', 'BROWSE BY CATEGORY'], { back: true }],
  ['food-search', (w) => w.typeFirst('ton'), ['3 FOODS', 'Ton din conservă'], { back: true }],
  ['food-choice', (w) => w.tap('Ton Tuna'), ['Like', 'Avoid', 'Done'], { back: true }],
  ['food-disliked', (w) => w.tap('Dislike', { exact: true }), ["Nouri won't suggest dishes with it"], { back: true }],
  ['me-after-food', async (w) => {
    await w.closeSheet();
    await w.tap('Back', { exact: true });
  }, ['Food preferences 1 dislike']],
  ['reminders', async (w) => {
    await w.scroll(-2000);
    await w.scroll(500);
    await w.tap('Reminder times and pauses');
  }, ['Reminders', 'Quiet from'], { back: true }],
  ['me-account', async (w) => {
    await w.tap('Back', { exact: true });
    await w.scroll(2000);
  }, ['Sign in with Google', 'Delete all my data on this phone']],
  ['sign-in-sheet', (w) => w.tap('Sign in with Google'), ['Sign-in comes with sync', 'Keep using Nouri on this phone'], { back: true }],
  ['me-romana', async (w) => {
    await w.tap('Keep using Nouri on this phone');
    await w.scroll(-3000);
    await w.tap('Română', { exact: true });
  }, ['Azi', 'Listă', 'Eu']],

  // Chat, and the emergency and safe screens (0003).
  ['today-again', async (w) => {
    await w.tap('English', { exact: true });
    await w.tap('Today', { exact: true });
  }, ['LUNCH Just added Ciorbă de burtă', 'Tonight, an example dish: Pui cu orez']],
  ['chat', (w) => w.tap('Tell Nouri'), ['Need help now? Call 112'], { back: true }],
  ['chat-typed', async (w) => {
    await w.typeFirst('Am mâncat o banană');
    await w.page.keyboard.press('Enter');
    await w.page.waitForTimeout(1200);
  }, ['Am mâncat o banană'], { back: true }],
  ['emergency', (w) => w.tap('Demo: send a red-flag message'), ['Call 112'], { demo: true }],
  ['emergency-after-reload', (w) => w.reload(), ['Call 112'], { demo: true }],
  ['emergency-after-opening-today', (w) => w.load('/today'), ['Call 112'], { demo: true }],
  ['emergency-after-browser-back', (w) => w.back(), ['Call 112'], { demo: true }],
  ['emergency-safe-button', (w) => w.page.waitForTimeout(4500), ["I'm safe now"], { demo: true, back: true }],
  ['safe', (w) => w.tap("I'm safe now"), ['Tell Ana', 'Back to Today'], { demo: true, back: true }],
  ['today-paused', (w) => w.tap('Back to Today'), ['Prompts paused until tomorrow', 'LUNCH Just added Ciorbă de burtă'], { demo: true }],
  ['today-from-chat', (w) => w.tap('Back', { exact: true }), ['LUNCH Just added Ciorbă de burtă'], { demo: false }],

  // Everything kept across a reload.
  ['today-after-reload-2', async (w) => {
    await w.reload();
    await w.scroll(250);
  }, [
    'LUNCH Just added Ciorbă de burtă', 'WATER 3 of 7–8 glasses', 'Tonight, an example dish: Pui cu orez',
  ]],
  ['shop-after-reload', (w) => w.tap('Shop', { exact: true }), ['2 of', 'Example prices from 14 Dec at Kaufland']],
  ['plan-after-reload', (w) => w.tap('Plan', { exact: true }), ['14 days · Change']],

  // Delete all data: setup starts again.
  ['me-delete', async (w) => {
    await w.tap('Me', { exact: true });
    await w.scroll(3000);
    await w.tap('Delete all my data on this phone');
  }, ['Delete all my data?', 'Keep my data'], { back: true }],
  ['me-deleted', (w) => w.tap('Delete', { exact: true }), ['Deleted. Nothing of yours is left on this phone.']],
  ['setup-after-delete', (w) => w.reload(), ['Language', '1 of 15']],
].filter(([, , , opts = {}]) => opts.demo === undefined || opts.demo === demo);

// Labels of every node in the accessibility tree, one per node.
const labels = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics, header')].map((e) =>
    (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')));

// Labels of the buttons on screen.
const buttons = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics[role="button"]')].map((e) =>
    (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')));

// Waits for Flutter to start and turns on the accessibility tree, as a
// screen reader would.
async function ready(page) {
  await page.waitForSelector('flutter-view', { timeout: 30000 });
  await page.waitForTimeout(2500);
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  await page.waitForTimeout(800);
}

// Taps a button where it is on screen: a finger tap in a touch profile
// (`--device`), a mouse click otherwise. The finger tap goes through
// Chromium's gesture pipeline (as a real tap does), so the browser also
// fires the click that follows a tap; Playwright's own touchscreen.tap()
// sends bare touch events without it, which Flutter's web accessibility
// layer waits for on tappable nodes.
//
// Known limit of a touch profile: in headless Chromium's touch emulation
// the boxes of Flutter's accessibility tree do not follow a scroll, so a
// button below the fold cannot be found or tapped reliably, and the walk
// stalls on long screens. The default (mouse, 390 x 844) walk is the one
// that must pass; the touch profile is a smoke check of the Pages build.
async function activate(button) {
  if (!device.hasTouch) {
    await button.click();
    return;
  }
  const before = await button.boundingBox();
  await button.scrollIntoViewIfNeeded();
  let box = await button.boundingBox();
  // A tap while the list still glides only stops it, as on a phone.
  if (before?.y !== box?.y) {
    await currentPage.waitForTimeout(1000);
    box = await button.boundingBox();
  }
  if (!box) throw new Error('Button has no box');
  const x = box.x + box.width / 2;
  const y = box.y + Math.min(box.height / 2, 20);
  // Only tap by position when the button is what a finger would touch
  // there; otherwise activate it through the accessibility tree.
  const onTop = await button.evaluate((e, { x, y }) => {
    const hit = document.elementsFromPoint(x, y).find((h) => h.tagName === 'FLT-SEMANTICS' && h.getAttribute('role') === 'button');
    return y > 0 && y < innerHeight && (hit === e || e.contains(hit));
  }, { x, y });
  if (onTop) await fingerTap(x, y);
  else await button.evaluate((e) => e.click());
}

// The walk's page, for the finger taps.
let currentPage;
async function fingerTap(x, y) {
  const cdp = await currentPage.context().newCDPSession(currentPage);
  await cdp.send('Input.synthesizeTapGesture', { x, y, gestureSourceType: 'touch' });
  await cdp.detach();
}

function walker(page) {
  const w = {
    page,
    // Taps the button labelled [name] (or starting with it). A finger can
    // only tap what is on screen and not covered, so when the button is
    // off screen or under a bar, the walk scrolls towards it first.
    async tap(name, { exact = false, wait = 1200 } = {}) {
      for (let scrolls = 0; ; scrolls++) {
        const handle = await page.evaluateHandle(({ name, exact }) => {
          const label = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ');
          const found = [...document.querySelectorAll('flt-semantics[role="button"]')]
            .find((e) => (exact ? label(e) === name : label(e).startsWith(name)));
          if (!found) return null;
          const r = found.getBoundingClientRect();
          const x = r.left + r.width / 2;
          const y = r.top + Math.min(r.height / 2, 20);
          const top = document.elementsFromPoint(x, y).find((e) => e.tagName === 'FLT-SEMANTICS' && e.getAttribute('role') === 'button');
          const visible = y > 0 && y < innerHeight && (!top || top === found || found.contains(top) || top.contains(found));
          return { found, x, y, below: y >= innerHeight / 2, visible };
        }, { name, exact });
        const info = await handle.evaluate((h) => h !== null);
        if (info && device.hasTouch) {
          await activate((await handle.evaluateHandle((h) => h.found)).asElement());
          await page.waitForTimeout(wait);
          return;
        }
        if (info) {
          const { x, y, visible, below } = await handle.evaluate((h) => ({ x: h.x, y: h.y, visible: h.visible, below: h.below }));
          if (visible || scrolls >= 8) {
            // Taps the uncovered point that was checked, not the middle of
            // the button, which a bar may cover.
            await page.mouse.click(x, y);
            await page.waitForTimeout(wait);
            return;
          }
          await w.scroll(below ? 250 : -250);
          continue;
        }
        if (scrolls >= 6) throw new Error(`No button "${name}"`);
        await w.scroll(250);
      }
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
      await page.waitForTimeout(800);
    },
    // Types into the first text field on screen, as a search or chat box.
    async typeFirst(text) {
      const field = await page.evaluateHandle(() =>
        [...document.querySelectorAll('flt-semantics[role="textbox"], flt-semantics input, flt-semantics textarea')][0] ?? null);
      const element = field.asElement();
      if (element) {
        await element.click();
        await page.waitForTimeout(400);
        await page.keyboard.type(text);
        await page.waitForTimeout(1000);
        return;
      }
      await w.type(0, text);
    },
    // Taps [count] buttons named exactly [name], top to bottom, each one not
    // yet selected, scrolling down when none is on screen.
    async tapAll(name, count) {
      for (let tapped = 0, scrolls = 0; tapped < count; ) {
        const handle = await page.evaluateHandle(({ name, bottom, stale }) => {
          const label = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim();
          const on = (e) => ['aria-selected', 'aria-pressed', 'aria-checked', 'aria-current'].some((a) => e.getAttribute(a) === 'true');
          const all = [...document.querySelectorAll('flt-semantics[role="button"]')].filter((e) => label(e) === name && !on(e));
          // In a touch profile the boxes can lag behind a swipe (see scroll).
          return all.find((e) => e.getBoundingClientRect().bottom < bottom) ?? (stale ? all[0] : null) ?? null;
        }, { name, bottom: device.hasTouch ? Infinity : phone.height - 100, stale: false });
        const button = handle.asElement();
        if (button) {
          await activate(button);
          await page.waitForTimeout(500);
          tapped++;
        } else {
          if (++scrolls > 12) {
            if (dump) {
              console.log(await page.evaluate((name) => [...document.querySelectorAll('flt-semantics[role="button"]')]
                .filter((e) => (e.getAttribute('aria-label') || e.textContent || '').trim() === name)
                .map((e) => `${JSON.stringify(e.getBoundingClientRect())} ${[...e.attributes].map((a) => `${a.name}=${a.value}`).join(' ')}`)
                .join('\n'), name));
            }
            throw new Error(`Only ${tapped} of ${count} "${name}" buttons found`);
          }
          await w.scroll(200);
        }
      }
    },
    // Fails unless [text] is on screen now (a check in the middle of a step).
    async expect(text) {
      if (!(await labels(page)).join('\n').includes(text)) throw new Error(`missing "${text}"`);
    },
    // Closes the sheet on top through its own Done or Close button.
    async closeSheet() {
      const names = await buttons(page);
      const name = ['Done', 'Close'].find((n) => names.includes(n));
      if (!name) throw new Error('No Done or Close on the sheet');
      await w.tap(name, { exact: true });
    },
    async back() {
      await page.goBack();
      await page.waitForTimeout(1200);
    },
    // Scrolls by [dy] pixels: a finger swipe in a touch profile, the mouse wheel otherwise.
    async scroll(dy) {
      if (device.hasTouch) {
        // A finger swipe. In headless Chromium the boxes of Flutter's
        // accessibility tree can lag behind it, which tap and tapAll allow for.
        const cdp = await page.context().newCDPSession(page);
        await cdp.send('Input.synthesizeScrollGesture', {
          x: phone.width / 2, y: phone.height / 2, yDistance: -dy, gestureSourceType: 'touch', speed: 1200,
        });
        await cdp.detach();
        await page.waitForTimeout(1500);
        return;
      }
      await page.mouse.move(phone.width / 2, phone.height / 2);
      await page.mouse.wheel(0, dy);
      await page.waitForTimeout(800);
    },
  };
  return w;
}

async function contactSheet(browser, files, out) {
  const page = await browser.newPage({ viewport: { width: 1600, height: 800 } });
  const cells = await Promise.all(files.map(async (f) => {
    const png = (await readFile(path.join(outDir, f))).toString('base64');
    return `<figure><img src="data:image/png;base64,${png}"><figcaption>${f.replace('.png', '')}</figcaption></figure>`;
  }));
  const h = Math.round((195 * phone.height) / phone.width);
  await page.setContent(`<style>
    body { margin: 24px; background: #E9E1D2; font: 13px system-ui; display: grid; grid-template-columns: repeat(7, 195px); gap: 20px 24px; }
    figure { margin: 0; } img { width: 195px; height: ${h}px; display: block; border-radius: 12px; box-shadow: 0 2px 8px #0003; }
    figcaption { margin-top: 6px; color: #251D17; overflow-wrap: anywhere; }
  </style>${cells.join('')}`, { waitUntil: 'load' });
  await page.screenshot({ path: path.join(outDir, out), fullPage: true });
  await page.close();
}

const server = await serve({ dir: buildDir, base });
const browser = await chromium.launch();
const failures = [];
const shots = [];
try {
  // Clear only this walk's own screenshots: other files in the folder are kept.
  await mkdir(outDir, { recursive: true });
  const contact = arg('--contact', 'contact.png');
  for (const f of await readdir(outDir)) {
    if (f === contact || (prefix ? f.startsWith(prefix) : /^\d/.test(f)) && f.endsWith('.png')) await rm(path.join(outDir, f));
  }
  const { defaultBrowserType: _, ...profile } = device;
  const context = await browser.newContext(profile);
  await context.clock.setFixedTime(new Date(2026, 11, 16, 9, 0));
  const page = await context.newPage();
  currentPage = page;
  page.on('console', (msg) => { if (msg.type() === 'error') failures.push(`console: ${msg.text()}`); });
  page.on('pageerror', (err) => failures.push(`page error: ${err}`));
  page.on('requestfailed', (r) => failures.push(`request failed: ${r.url()} ${r.failure()?.errorText ?? ''}`));
  page.on('response', (r) => { if (r.status() >= 400) failures.push(`HTTP ${r.status()}: ${r.url()}`); });
  await page.goto(`${baseUrl(server)}${base}#/today`, { waitUntil: 'networkidle' });
  await ready(page);
  const w = walker(page);
  for (const [i, [name, act, expected, opts = {}]] of walk.entries()) {
    if (process.env.WALK_STOP && i >= Number(process.env.WALK_STOP)) break;
    const file = `${prefix}${String(i + 1).padStart(2, '0')}-${name}.png`;
    try {
      if (act) await act(w);
      const seen = (await labels(page)).join('\n');
      const missing = expected.filter((text) => !seen.includes(text));
      if (missing.length) failures.push(`${name}: missing ${missing.map((m) => `"${m}"`).join(', ')}`);
      if (opts.back) {
        const names = await buttons(page);
        if (!names.some((n) => BACK.includes(n) || /^(Back|Close)/.test(n))) failures.push(`${name}: no way back`);
      }
      if (!demo && name === 'chat-typed' && seen.includes('Demo: send a red-flag message')) {
        failures.push('chat: the red-flag demo link shows in a build without NOURI_DEMO');
      }
      if (dump || missing.length) console.log(`--- ${name}\n${seen}\n--- buttons: ${(await buttons(page)).join(' | ')}`);
    } catch (err) {
      failures.push(`${name}: ${err.message}`);
      console.log(`--- ${name} (error)\n${(await labels(page)).join('\n')}`);
    }
    await page.screenshot({ path: path.join(outDir, file) });
    shots.push(file);
    console.log(file);
  }
  await context.close();
  await contactSheet(browser, shots, contact);
  console.log(contact);
} finally {
  await browser.close();
  server.close();
}
if (failures.length) {
  console.error(failures.join('\n'));
  process.exit(1);
}
console.log(`Walked ${walk.length} steps with no console errors.`);

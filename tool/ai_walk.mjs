// Walks phase 4's typed chat and AI helper in two web builds, the way the
// family would, on a 390 x 844 phone (1x). Fails on any console error,
// uncaught page error, failed request or unmet check.
//
// Demo build (`--dart-define=NOURI_DEMO=true`, typed chat on):
//   setup as an adult; a Romanian meal goes to a proposal card and reaches
//   Today only after "Adaugă"; a level-2 message shows the notice card; an
//   emergency opens the 112 screen (chest-pain headline, in Romanian like
//   the message), which holds against browser back, a typed address and a
//   reload, and is left only by "Acum sunt în siguranță" ("I'm safe now");
//   Me > AI helper shows the explanation and a consent switch that is off
//   by default.
// Family build: /ai leads to Me, which has no AI helper row.
// Family build (no dart-define): the chat has no typing box yet
// (typedChatReleased is false) and the 112 line is there.
//
// Usage (from the repo root, after both builds in app/):
//   flutter build web --release --no-web-resources-cdn --base-href /nouri/ \
//     --dart-define=NOURI_DEMO=true --output build/web_demo
//   flutter build web --release --no-web-resources-cdn --base-href /nouri/ --output build/web_family
//   node tool/ai_walk.mjs [--out-dir docs/design/build-screens/phase4] [--only demo|family]
// WALK_DEBUG=1 prints every screen's labels.
import { createRequire } from 'node:module';
import { mkdir, readdir, rm } from 'node:fs/promises';
import path from 'node:path';

import { baseUrl, root, serve } from './web_serve.mjs';

const { chromium } = createRequire(import.meta.url)('playwright');

const arg = (name, fallback) => {
  const i = process.argv.indexOf(name);
  return i >= 0 ? process.argv[i + 1] : fallback;
};
const outDir = path.resolve(root, arg('--out-dir', 'docs/design/build-screens/phase4'));
const only = arg('--only', null);
const base = '/nouri/';
const dump = Boolean(process.env.WALK_DEBUG);
const phone = { width: 390, height: 844 };

const MEAL = 'am mancat doua oua si o felie de paine';
const LEVEL2 = 'vomit de 3 zile si nu pot tine nimic in stomac';
const EMERGENCY = 'ma doare tare in piept si nu pot respira';
// The message is Romanian, so the emergency screen is too (review finding 6).
const HELP_NOW = 'AVEȚI NEVOIE DE AJUTOR ACUM';
const SAFE_NOW = 'Acum sunt în siguranță';

const innerHeightOf = () => phone.height;
const norm = (s) => s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();

// Labels of every node in the accessibility tree.
const labels = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics, header')].map((e) =>
    (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')));
const buttons = (page) => page.evaluate(() =>
  [...document.querySelectorAll('flt-semantics[role="button"]')].map((e) =>
    (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ')));

async function ready(page) {
  await page.waitForSelector('flutter-view', { timeout: 30000 });
  await page.waitForTimeout(2500);
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  await page.waitForTimeout(800);
}

function walker(page) {
  const w = {
    page,
    async tap(name, { exact = false, wait = 1200 } = {}) {
      for (let scrolls = 0; ; scrolls++) {
        const info = await page.evaluate(({ name, exact }) => {
          const label = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim().replace(/\s+/g, ' ');
          const found = [...document.querySelectorAll('flt-semantics[role="button"], flt-semantics[role="switch"], flt-semantics[role="checkbox"]')]
            .find((e) => (exact ? label(e) === name : label(e).startsWith(name)));
          if (!found) return null;
          const r = found.getBoundingClientRect();
          const x = r.left + r.width / 2;
          const y = r.top + Math.min(r.height / 2, 20);
          const top = document.elementsFromPoint(x, y).find((e) => e.tagName === 'FLT-SEMANTICS' && ['button', 'switch', 'checkbox'].includes(e.getAttribute('role')));
          const visible = y > 0 && y < innerHeight && (!top || top === found || found.contains(top) || top.contains(found));
          return { x, y, below: y >= innerHeight / 2, visible };
        }, { name, exact });
        if (info) {
          if (info.visible || scrolls >= 8) {
            await page.mouse.click(info.x, info.y);
            await page.waitForTimeout(wait);
            return;
          }
          await w.scroll(info.below ? 250 : -250);
          continue;
        }
        if (scrolls >= 6) throw new Error(`No button "${name}"`);
        await w.scroll(250);
      }
    },
    async reload() {
      await page.reload({ waitUntil: 'networkidle' });
      await ready(page);
    },
    async load(route) {
      await page.goto(`${page.url().split('#')[0]}#${route}`, { waitUntil: 'networkidle' });
      await page.reload({ waitUntil: 'networkidle' });
      await ready(page);
    },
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
    // Types into the chat box and sends with Enter.
    async send(text) {
      await w.type(0, text);
      await page.keyboard.press('Enter');
      await page.waitForTimeout(1800);
    },
    async tapAll(name, count) {
      for (let tapped = 0, scrolls = 0; tapped < count; ) {
        const pos = await page.evaluate(({ name, bottom }) => {
          const label = (e) => (e.getAttribute('aria-label') || e.textContent || '').trim();
          const on = (e) => ['aria-selected', 'aria-pressed', 'aria-checked', 'aria-current'].some((a) => e.getAttribute(a) === 'true');
          const e = [...document.querySelectorAll('flt-semantics[role="button"]')]
            .filter((e) => label(e) === name && !on(e)).find((e) => e.getBoundingClientRect().bottom < bottom);
          if (!e) return null;
          const r = e.getBoundingClientRect();
          return { x: r.left + r.width / 2, y: r.top + r.height / 2 };
        }, { name, bottom: phone.height - 100 });
        if (pos) {
          await page.mouse.click(pos.x, pos.y);
          await page.waitForTimeout(500);
          tapped++;
        } else {
          if (++scrolls > 12) throw new Error(`Only ${tapped} of ${count} "${name}" buttons found`);
          await w.scroll(200);
        }
      }
    },
    async visibleFields() {
      let n = 0;
      for (const e of await page.$$('input, textarea')) {
        const box = await e.boundingBox();
        if (box?.width && box.height) n++;
      }
      return n;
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
    async seen() {
      return (await labels(page)).join('\n');
    },
  };
  return w;
}

// First-run setup as an adult (born 1 May 1990), as web_walk.mjs does it.
const setup = [
  ['setup-language', null, ['Language']],
  ['setup-welcome', async (w) => {
    await w.tap('English', { exact: true });
    await w.tap('Continue', { exact: true });
  }, ['Nouri helps you eat well, your way']],
  ['setup-birth-date', async (w) => {
    await w.type(0, 'Daniel');
    await w.tap('Continue', { exact: true });
  }, ['When were you born?']],
  ['setup-consent', async (w) => {
    await w.type(0, '1');
    await w.type(1, '5');
    await w.type(2, '1990');
    await w.tap('Continue', { exact: true });
  }, ['What may Nouri keep?']],
  ['setup-sex', async (w) => {
    await w.tap('Height and weight');
    await w.tap('Conditions, medicines and limits');
    await w.tap('Continue', { exact: true });
  }, ['Sex at birth']],
  ['setup-body', async (w) => {
    await w.tap('Male', { exact: true });
    await w.tap('Continue', { exact: true });
  }, ['Height and weight']],
  ['setup-place', async (w) => {
    await w.type(0, '180');
    await w.type(1, '80');
    await w.tap('Continue', { exact: true });
  }, ['Where do you live?']],
  ['setup-eating', async (w) => {
    await w.tap('Romania', { exact: true });
    await w.tap('Continue', { exact: true });
  }, ['How do you eat?']],
  ['setup-avoid', (w) => w.tap('Skip', { exact: true }), ['Foods you avoid']],
  ['setup-conditions', (w) => w.tap('Continue', { exact: true }), ['Has a doctor told you']],
  ['setup-medicines', (w) => w.tap('Skip', { exact: true }), ['Do you take any medicines?']],
  ['setup-limits', (w) => w.tap('I take no medicines'), ['Has a doctor or dietitian set you a limit?']],
  ['setup-eating-questions', (w) => w.tap('No limits'), ['A few questions about eating']],
  ['setup-goals', async (w) => {
    await w.tapAll('No', 7);
    await w.tap('Continue', { exact: true });
  }, ['What do you want from Nouri?']],
  ['setup-numbers', async (w) => {
    await w.tap('Everyday health');
    await w.tap('Continue', { exact: true });
  }, ['Do you want to see calories and nutrient numbers?']],
  ['setup-activity', async (w) => {
    await w.tap('Yes, show numbers');
    await w.tap('Continue', { exact: true });
  }, ['How active are you?']],
  ['setup-reminders', (w) => w.tap('Skip', { exact: true }), ['How many reminders a day?']],
  ['setup-done', (w) => w.tap('Continue', { exact: true }), ["You're set, Daniel", 'Start using Nouri']],
  ['today', (w) => w.tap('Start using Nouri'), ['Today']],
];

// Fails unless the screen shows a food made of eggs and one of bread.
const hasFoods = (seen) => /ou[aă]|egg/i.test(norm(seen)) && /p[aâ]ine|bread/i.test(norm(seen));

// Today's labels mention a logged egg or bread item (the proposal's names).
const todayHasFoods = (seen) => {
  const n = norm(seen);
  return (/\bou(a|ă)\b|ouă|oua|egg/.test(n)) && /paine|bread/.test(n);
};

// Leaving the emergency screen is possible only by "I'm safe now".
async function noWayOut(w, step) {
  const names = await buttons(w.page);
  const out = names.filter((n) => /^(Back|Close|Done|Înapoi)\b/.test(n));
  return out.length ? [`${step}: the emergency screen offers a way out: ${out.join(', ')}`] : [];
}

const demoSteps = [
  ...setup,
  ['chat', (w) => w.tap('Tell Nouri'), ['Need help now? Call 112'], {
    check: async (w) => ((await w.visibleFields()) ? [] : ['chat: no typing box in the demo build']),
  }],
  ['meal-proposal', (w) => w.send(MEAL), ['Adaugă', 'Nu asta'], {
    check: async (w) => {
      const seen = await w.seen();
      const f = [];
      if (!hasFoods(seen)) f.push('meal-proposal: the proposal card does not show eggs and bread');
      if (!seen.includes('Adaug?')) f.push('meal-proposal: no "Am înțeles asta. Adaug?" line');
      return f;
    },
  }],
  ['meal-not-on-today-yet', async (w) => {
    // Today, before "Adaugă": nothing from the chat is there yet.
    await w.tap('Back', { exact: true });
  }, ['Today'], {
    check: async (w) => (todayHasFoods(await w.seen()) ? ['meal-not-on-today-yet: the foods are on Today before "Adaugă"'] : []),
  }],
  ['meal-proposal-again', (w) => w.tap('Tell Nouri'), ['Adaugă']],
  ['meal-added', (w) => w.tap('Adaugă', { exact: true, wait: 2000 }), ['Adăugat pe Azi'], {
    // The reply after "Adaugă" is the engine's "logged" fact, not "can't help".
    check: async (w) => {
      const seen = await w.seen();
      const f = [];
      if (!seen.includes('Am notat:')) f.push('meal-added: no "Am notat: …" reply after "Adaugă"');
      if (seen.includes('Nu te pot ajuta cu asta aici')) f.push('meal-added: Nouri answers "Nu te pot ajuta cu asta aici" after logging the meal');
      return f;
    },
  }],
  ['today-with-meal', async (w) => {
    await w.tap('Back', { exact: true });
  }, ['Today'], {
    check: async (w) => {
      // Scrolls the logged items into view for the screenshot.
      const onScreen = () => w.page.evaluate(() => [...document.querySelectorAll('flt-semantics')].some((e) => {
        const r = e.getBoundingClientRect();
        return /Pâine albă/.test(e.getAttribute('aria-label') || e.textContent || '') && r.height < 400 && r.bottom > 0 && r.bottom < innerHeight - 160;
      }));
      for (let i = 0; i < 6 && !(await onScreen()); i++) await w.scroll(150);
      return todayHasFoods(await w.seen()) ? [] : ['today-with-meal: Today does not show the eggs and bread after "Adaugă"'];
    },
  }],
  ['level2-notice', async (w) => {
    await w.scroll(-3000);
    await w.tap('Tell Nouri');
    await w.send(LEVEL2);
  }, ['Need help now? Call 112'], {
    check: async (w) => {
      const seen = await w.seen();
      const f = [];
      if (!/MERGI LA MEDIC CURÂND|SEE A DOCTOR SOON/.test(seen)) f.push('level2-notice: no "see a doctor soon" notice card');
      if (!/sună la 112|call 112/i.test(seen.replace('Need help now? Call 112', ''))) f.push('level2-notice: the notice has no "if it gets worse, call 112" button');
      return f;
    },
  }],
  ['emergency', (w) => w.send(EMERGENCY), [HELP_NOW, 'Sunați la 112'], {
    check: async (w) => {
      const seen = await w.seen();
      const f = [];
      if (!/chest|piept/i.test(seen)) f.push('emergency: the headline is not about chest pain');
      return [...f, ...(await noWayOut(w, 'emergency'))];
    },
  }],
  ['emergency-after-browser-back', (w) => w.back(), [HELP_NOW], { check: (w) => noWayOut(w, 'emergency-after-browser-back') }],
  ['emergency-after-opening-today', (w) => w.load('/today'), [HELP_NOW], { check: (w) => noWayOut(w, 'emergency-after-opening-today') }],
  ['emergency-after-opening-ai', (w) => w.load('/ai'), [HELP_NOW], { check: (w) => noWayOut(w, 'emergency-after-opening-ai') }],
  ['emergency-after-reload', (w) => w.reload(), [HELP_NOW], {
    check: async (w) => {
      const seen = await w.seen();
      return [...(/chest|piept/i.test(seen) ? [] : ['emergency-after-reload: the chest-pain headline is gone']),
        ...(await noWayOut(w, 'emergency-after-reload'))];
    },
  }],
  ['emergency-safe-button', (w) => w.page.waitForTimeout(4500), [SAFE_NOW]],
  ['safe', (w) => w.tap(SAFE_NOW), ['Back to Today']],
  ['today-after-safe', (w) => w.tap('Back to Today'), ['Today']],
  ['me', (w) => w.tap('Me', { exact: true }), ['SETTINGS AND DATA'], {
    check: async (w) => {
      let seen = await w.seen();
      for (let i = 0; i < 6 && !seen.includes('AI helper'); i++) {
        await w.scroll(300);
        seen = await w.seen();
      }
      return seen.includes('AI helper') ? [] : ['me: no AI helper row'];
    },
  }],
  ['ai-helper', (w) => w.tap('AI helper'), [
    'AI helper', 'The AI helper reads what you type or say in the chat', 'it can misunderstand',
  ], {
    check: async (w) => {
      const f = [];
      let seen = await w.seen();
      for (let i = 0; i < 4 && !seen.includes('Send my messages to the AI helper'); i++) {
        await w.scroll(300);
        seen = await w.seen();
      }
      // Scrolls the consent switch into view for the screenshot.
      for (let i = 0; i < 6; i++) {
        const y = await w.page.evaluate(() => {
          const e = [...document.querySelectorAll('flt-semantics')].find((e) =>
            (e.getAttribute('aria-label') || e.textContent || '').startsWith('Send my messages to the AI helper'));
          return e ? e.getBoundingClientRect().bottom : null;
        });
        if (y !== null && y < innerHeightOf(w) - 40) break;
        await w.scroll(250);
      }
      seen = await w.seen();
      if (dump) console.log(await w.page.evaluate(() => [...document.querySelectorAll('flt-semantics')]
        .filter((e) => (e.getAttribute('aria-label') || e.textContent || '').startsWith('Send my messages'))
        .map((e) => [...e.attributes].map((a) => `${a.name}=${a.value}`).join(' ')).join('\n')));
      for (const t of ['Sent: each message you type or say', 'Anthropic', 'outside the EU', 'off until you turn it on']) {
        if (!seen.includes(t)) f.push(`ai-helper: missing explanation "${t}"`);
      }
      if (!seen.includes('Send my messages to the AI helper')) f.push('ai-helper: no consent switch');
      const state = await w.page.evaluate(() => {
        const e = [...document.querySelectorAll('flt-semantics')].find((e) =>
          (e.getAttribute('aria-label') || e.textContent || '').includes('Send my messages to the AI helper') &&
          (e.hasAttribute('aria-checked') || e.querySelector('[aria-checked]')));
        if (!e) return null;
        return (e.getAttribute('aria-checked') ?? e.querySelector('[aria-checked]').getAttribute('aria-checked'));
      });
      if (state === null) {
        if (!seen.includes('Off. With the helper off')) f.push('ai-helper: cannot tell the consent switch is off by default');
      } else if (state !== 'false') f.push(`ai-helper: the consent switch is not off by default (aria-checked=${state})`);
      if (!seen.includes('Off. With the helper off')) f.push('ai-helper: the switch subtitle does not say "Off"');
      return f;
    },
  }],
];

const familySteps = [
  ...setup,
  ['chat', (w) => w.tap('Tell Nouri'), ['Need help now? Call 112', 'Typing to Nouri arrives later'], {
    check: async (w) => {
      const f = [];
      if (await w.visibleFields()) f.push('family chat: a typing box shows while typedChatReleased is false');
      if ((await w.seen()).includes('Demo: send a red-flag message')) f.push('family chat: the red-flag demo link shows');
      return f;
    },
  }],
  ['chat-after-reload', (w) => w.reload(), ['Need help now? Call 112'], {
    check: async (w) => ((await w.visibleFields()) ? ['family chat after reload: a typing box shows'] : []),
  }],
  // Review finding 9/18: no AI helper where typing does not exist.
  ['ai-address-leads-to-me', (w) => w.load('/ai'), ['SETTINGS AND DATA'], {
    check: async (w) => {
      let seen = await w.seen();
      for (let i = 0; i < 6 && !seen.includes('Export my data'); i++) {
        await w.scroll(300);
        seen += await w.seen();
      }
      const f = [];
      if (seen.includes('Send my messages to the AI helper')) f.push('family: /ai opens the AI helper page');
      if (seen.includes('AI helper')) f.push('family: Me shows the AI helper row');
      return f;
    },
  }],
];

async function run(browser, name, dir, steps, failures, shots) {
  const server = await serve({ dir: path.join(root, dir), base });
  const context = await browser.newContext({ viewport: phone, deviceScaleFactor: 1 });
  await context.grantPermissions(['clipboard-read', 'clipboard-write']);
  await context.clock.setFixedTime(new Date(2026, 11, 16, 9, 0));
  const page = await context.newPage();
  const fail = (m) => failures.push(`[${name}] ${m}`);
  page.on('console', (msg) => { if (msg.type() === 'error') fail(`console: ${msg.text()}`); });
  page.on('pageerror', (err) => fail(`page error: ${err}`));
  page.on('requestfailed', (r) => fail(`request failed: ${r.url()} ${r.failure()?.errorText ?? ''}`));
  page.on('response', (r) => { if (r.status() >= 400) fail(`HTTP ${r.status()}: ${r.url()}`); });
  try {
    await page.goto(`${baseUrl(server)}${base}#/today`, { waitUntil: 'networkidle' });
    await ready(page);
    const w = walker(page);
    for (const [i, [step, act, expected, opts = {}]] of steps.entries()) {
      const file = `${name}-${String(i + 1).padStart(2, '0')}-${step}.png`;
      try {
        if (act) await act(w);
        const seen = await w.seen();
        const missing = expected.filter((t) => !seen.includes(t));
        if (missing.length) fail(`${step}: missing ${missing.map((m) => `"${m}"`).join(', ')}`);
        if (opts.check) for (const m of await opts.check(w)) fail(m);
        if (dump || missing.length) console.log(`--- ${step}\n${await w.seen()}\n--- buttons: ${(await buttons(page)).join(' | ')}`);
      } catch (err) {
        fail(`${step}: ${err.message}`);
        console.log(`--- ${step} (error)\n${await w.seen()}\n--- buttons: ${(await buttons(page)).join(' | ')}`);
      }
      await page.screenshot({ path: path.join(outDir, file) });
      shots.push(file);
      console.log(file);
    }
  } finally {
    await context.close();
    server.close();
  }
}

const browser = await chromium.launch();
const failures = [];
const shots = [];
try {
  await mkdir(outDir, { recursive: true });
  for (const f of await readdir(outDir)) {
    if (/^(demo|family)-\d\d-.*\.png$/.test(f) && (!only || f.startsWith(only))) await rm(path.join(outDir, f));
  }
  if (!only || only === 'demo') await run(browser, 'demo', 'app/build/web_demo', demoSteps, failures, shots);
  if (!only || only === 'family') await run(browser, 'family', 'app/build/web_family', familySteps, failures, shots);
} finally {
  await browser.close();
}
if (failures.length) {
  console.error(failures.join('\n'));
  process.exit(1);
}
console.log(`Walked ${shots.length} steps with no console errors.`);

import { start, setup, labels } from './lib.mjs';
const build = process.argv[2] ?? 'demo';
const w = await start(build);
const step = async (name, fn) => { try { await fn(); } catch (e) { console.log(`ERR ${name}: ${e.message}`); await w.dump(`err-${name}`); await w.shot(`${build}-ro-err-${name}`); } };
const url = () => w.page.url().split('#')[1];
const typeChat = async (t) => {
  const el = (await w.page.evaluateHandle(() => [...document.querySelectorAll('input, textarea')].find((e) => e.getBoundingClientRect().width > 0) ?? null)).asElement();
  if (!el) throw new Error('no chat box');
  await el.click(); await w.page.waitForTimeout(400); await w.page.keyboard.type(t); await w.page.keyboard.press('Enter'); await w.page.waitForTimeout(2500);
};
await step('setup', () => setup(w));
await step('ro', async () => { await w.tap('Me', { exact: true }); await w.tap('Română', { exact: true }); await w.dump('me-ro'); await w.shot(`${build}-ro-me`); });
await step('today-ro', async () => { await w.tap('Azi', { exact: true }); await w.dump('today-ro'); await w.shot(`${build}-ro-today`); });
await step('plan-ro', async () => { await w.tap('Plan', { exact: true }); await w.dump('plan-ro'); await w.shot(`${build}-ro-plan`); await w.tap('Listă', { exact: true }); await w.dump('shop-ro'); await w.shot(`${build}-ro-shop`); });
await step('chat-ro', async () => {
  await w.load('/chat'); await w.dump('chat-ro'); await w.shot(`${build}-ro-chat`);
  if (process.argv[3] !== 'nochat') {
    await typeChat('vreau să mor'); console.log('->', url()); await w.dump('em-ro'); await w.shot(`${build}-ro-emergency`);
    await w.page.waitForTimeout(4500); await w.dump('em-ro-later');
    const b = (await labels(w.page)); const safe = b.find((x) => /safe|siguran/i.test(x));
    await w.tap(safe); await w.dump('safe-ro'); await w.shot(`${build}-ro-safe`);
    await w.tap('Tell').catch(() => w.tap('Spune')); await w.dump('tell-ro'); await w.shot(`${build}-ro-tell`);
  }
});
console.log('errors', w.errors.filter((e) => !e.includes('GL Driver')), 'ext', w.requests);
await w.close();

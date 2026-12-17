import { start, setup } from './lib.mjs';
const build = process.argv[2] ?? 'family';
const w = await start(build);
const step = async (name, fn) => { try { await fn(); } catch (e) { console.log(`ERR ${name}: ${e.message}`); await w.dump(`err-${name}`); await w.shot(`${build}-err-${name}`); } };
const url = () => w.page.url().split('#')[1];
await step('setup', () => setup(w));
await step('swap', async () => {
  await w.tap('Plan', { exact: true });
  await w.tap('Swap', { exact: true }); await w.dump('swap'); await w.shot(`${build}-swap`); console.log('url', url());
  await w.reload(); console.log('after reload url', url()); await w.dump('swap-reload');
  await w.page.goBack(); await w.page.waitForTimeout(1200); console.log('after back', url()); await w.dump('swap-back');
});
await step('recipe', async () => {
  await w.load('/plan');
  await w.tap('DINNER · 19:00'); await w.dump('recipe'); console.log('url', url());
  await w.tap('More servings'); await w.tap('More servings');
  await w.scroll(300); await w.dump('recipe-3'); await w.shot(`${build}-recipe-3`);
  await w.tap('Start cooking'); await w.dump('cook'); console.log('url', url());
  await w.tap('Next step'); await w.tap('Next step'); await w.dump('cook-3'); await w.shot(`${build}-cook-3`);
  await w.reload(); console.log('cook after reload url', url()); await w.dump('cook-reload'); await w.shot(`${build}-cook-reload`);
  await w.page.goBack(); await w.page.waitForTimeout(1200); console.log('after back', url()); await w.dump('cook-back');
  await w.shot(`${build}-cook-back`);
});
console.log('errors', w.errors.filter((e) => !e.includes('GL Driver')), 'ext', w.requests);
await w.close();

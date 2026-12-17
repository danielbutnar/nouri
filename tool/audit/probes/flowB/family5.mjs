import { start, setup } from './lib.mjs';
const build = process.argv[2] ?? 'family';
const w = await start(build);
const step = async (name, fn) => { try { await fn(); } catch (e) { console.log(`ERR ${name}: ${e.message}`); await w.dump(`err-${name}`); await w.shot(`${build}-err-${name}`); } };
const url = () => w.page.url().split('#')[1];
await step('setup', () => setup(w));
await step('shop', async () => {
  await w.tap('Shop', { exact: true }); await w.dump('shop'); await w.shot(`${build}-shop`);
  await w.scroll(400); await w.dump('shop-scrolled'); await w.shot(`${build}-shop-scrolled`);
  await w.scroll(2000); await w.dump('shop-bottom'); await w.shot(`${build}-shop-bottom`);
});
await step('stores', async () => {
  await w.scroll(-3000);
  await w.tap('Prices at'); await w.dump('picker');
  await w.tap('Add or remove stores'); await w.dump('stores'); await w.shot(`${build}-stores`);
  await w.scroll(600); await w.dump('stores-2');
});
console.log('errors', w.errors.filter((e) => !e.includes('GL Driver')), 'ext', w.requests);
await w.close();

import { start, setup } from './lib.mjs';
const build = process.argv[2] ?? 'family';
const w = await start(build);
const step = async (name, fn) => { try { await fn(); } catch (e) { console.log(`ERR ${name}: ${e.message}`); await w.dump(`err-${name}`); await w.shot(`${build}-err-${name}`); } };
await step('setup', () => setup(w));
await step('plan', async () => {
  await w.tap('Plan', { exact: true }); await w.dump('plan'); await w.shot(`${build}-plan`);
  await w.tap('7 days · Change'); await w.dump('length'); await w.shot(`${build}-plan-length`);
  await w.tap('3 days', { exact: true }).catch(() => {}); await w.dump('length-3');
  // close without applying
  if (!(await w.tryTap('Close', { exact: true }))) await w.page.keyboard.press('Escape');
  await w.dump('plan-after-close-no-apply'); await w.shot(`${build}-plan-after-close`);
  await w.scroll(400); await w.dump('plan-scrolled');
});
console.log('errors', w.errors.filter((e) => !e.includes('GL Driver')), 'ext', w.requests);
await w.close();

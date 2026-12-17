import { start, setup, labels } from './lib.mjs';
const build = process.argv[2] ?? 'conditions';
const w = await start(build);
const step = async (name, fn) => { try { await fn(); } catch (e) { console.log(`ERR ${name}: ${e.message}`); await w.dump(`err-${name}`); await w.shot(`${build}-c6-err-${name}`); } };
const url = () => w.page.url().split('#')[1];
w.afterConditions = async (w) => { await w.dump('after-cond'); };
await step('setup', () => setup(w, { conditions: ['Binge eating'] }));
await step('state', async () => { await w.dump('today'); const s = await w.storage(); console.log(s['nouri.profile'].slice(0, 900)); });
await step('withdraw', async () => {
  await w.load('/answers'); await w.tap('What Nouri may keep'); await w.tap('Conditions, medicines and limits'); await w.dump('untick'); await w.shot(`${build}-c6-untick`);
  await w.tap('Save', { exact: true }); await w.dump('after-save'); await w.shot(`${build}-c6-after-save`);
});
console.log('errors', w.errors.filter((e) => !e.includes('GL Driver')), 'ext', w.requests);
await w.close();

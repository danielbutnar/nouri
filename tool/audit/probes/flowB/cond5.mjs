import { start, setup, labels } from './lib.mjs';
const build = process.argv[2] ?? 'conditions';
const w = await start(build);
const step = async (name, fn) => { try { await fn(); } catch (e) { console.log(`ERR ${name}: ${e.message}`); await w.dump(`err-${name}`); await w.shot(`${build}-c5-err-${name}`); } };
const url = () => w.page.url().split('#')[1];
await step('setup', () => setup(w, { conditions: ['ADHD'] }));
await step('start', async () => { await w.load('/adapts/adhd'); await w.tap('Start', { exact: true }); await w.load('/plan'); console.log('plan', (await labels(w.page)).slice(0, 3)); });
await step('answers', async () => {
  await w.load('/answers'); await w.dump('answers'); await w.shot(`${build}-c5-answers`);
  await w.tap('What Nouri may keep');
  await w.dump('consent-edit'); await w.shot(`${build}-c5-consent`);
  await w.tap('Conditions, medicines and limits'); await w.dump('untick'); await w.tryTap('Continue', { exact: true }); await w.tryTap('Save', { exact: true }); await w.tryTap('Done', { exact: true }); await w.dump('after-save'); await w.shot(`${build}-c5-untick`);
});
await step('after', async () => {
  const s = await w.storage(); console.log('keys', Object.keys(s)); const p = JSON.parse(s['nouri.profile']); console.log('profile', (typeof p === 'string' ? p : JSON.stringify(p)).slice(0, 500)); console.log('approaches', s['nouri.approaches']);
  await w.load('/adapts'); console.log('adapts ->', url());
});
console.log('errors', w.errors.filter((e) => !e.includes('GL Driver')), 'ext', w.requests);
await w.close();

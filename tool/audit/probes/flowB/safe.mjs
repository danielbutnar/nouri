import { start, setup, labels } from './lib.mjs';
const build = process.argv[2] ?? 'family';
const w = await start(build);
const url = () => w.page.url().split('#')[1];
try {
  await setup(w);
  console.log('keys before', Object.keys(await w.storage()));
  await w.load('/safe'); console.log('url', url()); await w.dump('safe'); const f = await w.shot(`${build}-safe-direct`); console.log(f);
  await w.tap('Tell someone'); await w.dump('tell'); await w.tap('Copy the note'); await w.dump('told'); console.log(await w.shot(`${build}-safe-direct-told`));
  const s = await w.storage(); console.log('keys after', Object.keys(s)); console.log('safety', s['nouri.safety']);
  await w.tap('Back to Today'); await w.dump('today-after-fake-safe'); console.log(await w.shot(`${build}-today-after-fake-safe`));
} catch (e) { console.log('ERR', e.message); await w.dump('err'); }
console.log('errors', w.errors.filter((e) => !e.includes('GL Driver')), 'ext', w.requests);
await w.close();

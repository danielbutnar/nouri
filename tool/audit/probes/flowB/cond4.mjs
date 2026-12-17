import { start, setup, labels } from './lib.mjs';
const build = process.argv[2] ?? 'conditions';
const w = await start(build);
const step = async (name, fn) => { try { await fn(); } catch (e) { console.log(`ERR ${name}: ${e.message}`); await w.dump(`err-${name}`); await w.shot(`${build}-c4-err-${name}`); } };
const url = () => w.page.url().split('#')[1];
await step('setup', () => setup(w, { conditions: ['ADHD', 'Depression'] }));
const before = JSON.stringify(await labels(w.page));
await step('start-adhd', async () => {
  await w.load('/adapts/adhd');
  await w.tap('Yes', { exact: true }); await w.dump('adhd-yes-med'); await w.shot(`${build}-c4-adhd-med-yes`);
  await w.tap('Start', { exact: true }); console.log('url after start', url()); await w.dump('after-start'); await w.shot(`${build}-c4-after-start`);
  console.log('storage keys', Object.keys(await w.storage()));
  const s = await w.storage(); for (const k of Object.keys(s)) if (/approach|condition|adapt/i.test(k)) console.log(k, s[k].slice(0, 600));
});
await step('today-after', async () => { await w.load('/today'); const after = JSON.stringify(await labels(w.page)); console.log('today changed?', before !== after); await w.dump('today-after'); await w.shot(`${build}-c4-today-after`); });
await step('me-after', async () => { await w.tap('Me', { exact: true }); const l = (await labels(w.page)).filter((x) => /adapt|ADHD|Reminder/i.test(x)); console.log('me', l); });
await step('depr-low', async () => {
  await w.load('/adapts/depression'); await w.tap('Less', { exact: true }); await w.tap('Yes', { exact: true }); await w.dump('depr-low'); await w.shot(`${build}-c4-depr-low`);
  await w.tap('Start', { exact: true }); await w.dump('depr-started');
  await w.load('/today'); await w.dump('today-depr'); await w.shot(`${build}-c4-today-depr`);
  await w.tap('Me', { exact: true }); console.log('me', (await labels(w.page)).filter((x) => /adapt|Reminder|reminders/i.test(x)));
});
console.log('errors', w.errors.filter((e) => !e.includes('GL Driver')), 'ext', w.requests);
await w.close();

import { start, setup, finish } from './lib.mjs';
const w = await start('conditions');
try {
  await setup(w, { conditions: ['ADHD', 'Depression', 'Drinking less', 'Quitting smoking'] });
  await finish(w, { onStep: async (l, i) => { console.log(`--- step ${i}: ${l.split('\n').slice(0,6).join(' / ').slice(0,300)}`); await w.shot(`p1-setup${i}`); } });
  await w.dump('today');
  await w.load('/me');
  await w.dump('me'); await w.shot('p1-me');
  console.log('ERRORS', w.errors);
} finally { await w.close(); }

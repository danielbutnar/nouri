import { start, setup, finish } from './lib.mjs';
const w = await start('conditions');
try {
  await setup(w, { conditions: ['ADHD'] });
  await finish(w);
  await w.load('/me');
  await w.tap('How Nouri adapts to you');
  await w.tap('ADHD');
  await w.tap('Start', { exact: true });
  await w.shot('p3-adapts-adhd-on');
  await w.load('/today');
  await w.scroll(500);
  const t = await w.dump('today-after-adhd'); await w.shot('p3-today-after-adhd');
  await w.load('/plan');
  await w.dump('plan-after-adhd'); await w.shot('p3-plan-after-adhd');
  await w.load('/me');
  const m = await w.dump('me-after');
  console.log('ERRORS', w.errors);
} finally { await w.close(); }

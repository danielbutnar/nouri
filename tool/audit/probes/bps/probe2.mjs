import { start, setup, finish } from './lib.mjs';
const w = await start('conditions');
try {
  await setup(w, { conditions: ['ADHD', 'Depression', 'Drinking less', 'Quitting smoking'] });
  await finish(w);
  await w.load('/me');
  await w.tap('How Nouri adapts to you');
  await w.dump('adapts'); await w.shot('p2-adapts');
  await w.tap('ADHD');
  await w.dump('preview-adhd'); await w.shot('p2-preview-adhd');
  await w.tap('Start', { exact: true });
  await w.dump('after-start'); await w.shot('p2-adapts-adhd-on');
  await w.scroll(600); await w.shot('p2-adapts-adhd-on-2');
  await w.scroll(600); await w.shot('p2-adapts-adhd-on-3');
  console.log('ERRORS', w.errors);
} finally { await w.close(); }

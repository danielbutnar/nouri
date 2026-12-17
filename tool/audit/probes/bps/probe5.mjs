import { start, setup, finish } from './lib.mjs';
const w = await start('conditions');
try {
  await setup(w, { conditions: ['Depression', 'Drinking less'] });
  await finish(w);
  await w.load('/me');
  await w.tap('Română', { exact: true });
  await w.tap('dumneavoastră', { exact: true });
  await w.dump('me-ro'); await w.shot('p5-me-ro');
  await w.tap('Cum se adaptează');
  await w.dump('adapts-ro'); await w.shot('p5-adapts-ro');
  await w.tap('Depresie');
  await w.dump('preview-depr-ro'); await w.shot('p5-preview-depr-ro');
  console.log('ERRORS', w.errors);
} finally { await w.close(); }

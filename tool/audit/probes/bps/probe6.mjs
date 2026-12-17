import { start, setup, finish } from './lib.mjs';
const w = await start('family');
try {
  await setup(w, { conditions: [] });
  await finish(w);
  await w.load('/plan');
  await w.tap('Swap', { exact: true });
  await w.dump('swap'); await w.shot('p6-swap');
  await w.load('/shop');
  await w.dump('shop'); await w.shot('p6-shop');
  await w.scroll(600); await w.dump('shop2'); await w.shot('p6-shop2');
  console.log('ERRORS', w.errors);
} finally { await w.close(); }

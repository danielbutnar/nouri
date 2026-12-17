import { start, setup, finish } from './lib.mjs';
const w = await start('family');
try {
  await setup(w, { conditions: [] });
  await finish(w);
  await w.load('/plan');
  await w.dump('plan'); await w.shot('p7-plan');
  await w.tap('Swap breakfast', { exact: true });
  await w.page.waitForTimeout(1500);
  await w.dump('swap-breakfast'); await w.shot('p7-swap-breakfast');
} finally { await w.close(); }

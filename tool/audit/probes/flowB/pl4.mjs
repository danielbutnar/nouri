import { start, setup, labels } from './lib.mjs';
const w = await start(process.argv[2] ?? 'family');
const pick = async (re) => (await labels(w.page)).filter((x) => re.test(x));
try {
  await setup(w);
  await w.tap('Plan', { exact: true }); await w.tap('Swap', { exact: true }); await w.tap('Pui cu orez');
  console.log('after swap', await pick(/DINNER/));
  await w.tap('7 days · Change'); await w.tap('14 days', { exact: true }); await w.tap('Apply to plan');
  console.log('after apply 14', await pick(/DINNER|days ·/)); console.log(await w.shot('family-pl4-after-apply'));
  await w.tap('Today', { exact: true }); console.log('today', await pick(/Tonight/));
} catch (e) { console.log('ERR', e.message); await w.dump('err'); }
await w.close();

import { start, fullSetup } from './lib.mjs';
const build = process.argv[2] ?? 'family';
const w = await start(build);
try {
  await fullSetup(w);
  await w.dump('today'); 
  const st = await w.storage(); console.log(Object.keys(st));
  await w.page.evaluate(()=>{}); 
  // save a snapshot of storage for reuse
  const fs = await import('node:fs'); fs.writeFileSync(`${process.env.NOURI_AUDIT_DIR ?? '/tmp/nouri-audit'}/flow-setup-daily/state-${build}.json`, JSON.stringify(st));
  await w.tap('Add a meal'); await w.dump('add-sheet'); await w.shot(`s6-${build}-add`);
  await w.scroll(400); await w.dump('add-sheet-scrolled'); await w.shot(`s6-${build}-add-2`);
} catch (e) { console.log('ERR', e.message); await w.dump('err'); }
finally { console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close(); }

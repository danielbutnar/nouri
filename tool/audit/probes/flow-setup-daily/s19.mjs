import { start, fullSetup } from './lib.mjs';
const build = process.argv[2] ?? 'family';
const w = await start(build);
try {
  await fullSetup(w, { lang: 'Română' });
  await w.page.waitForTimeout(500);
  await w.dump('today-ro'); await w.shot(`s19-${build}-today-ro`);
  await w.tap('Eu', {exact:true}); await w.dump('me-ro'); await w.shot(`s19-${build}-me-ro`);
} catch (e) { console.log('ERR', e.message); await w.dump('err'); await w.shot('s19-err'); }
finally { console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close(); }

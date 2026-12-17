import { start, tapNth } from './lib.mjs';
const build = process.argv[2] ?? 'family';
const w = await start(build);
try {
  await w.tap('Română', { exact: true }); await w.tap('dumneavoastră', { exact: true });
  await w.dump('lang-ro'); await w.shot('s5-lang-ro');
  await w.tap('Continue', { exact: true }).catch(async()=>{ await w.tap('Continuă',{exact:true}); });
  await w.dump('welcome-ro'); await w.shot('s5-welcome-ro');
  await w.reload(); await w.dump('welcome-ro-reload');
} catch (e) { console.log('ERR', e.message); await w.dump('err'); }
finally { console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close(); }

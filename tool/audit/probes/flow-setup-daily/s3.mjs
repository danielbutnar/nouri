import { start } from './lib.mjs';
const build = process.argv[2] ?? 'family';
const w = await start(build);
try {
  await w.tap('English', { exact: true }); await w.tap('Continue', { exact: true });
  await w.type(0, 'Kid'); await w.tap('Continue', { exact: true });
  await w.type(0,'1'); await w.type(1,'5'); await w.type(2,'2012'); await w.tap('Continue', { exact: true });
  await w.dump('tooyoung'); await w.shot('s3-tooyoung');
  console.log('storage', JSON.stringify(await w.storage()));
  await w.reload(); await w.dump('tooyoung-reload');
  await w.back(); await w.dump('tooyoung-browserback');
  await w.forward(); await w.dump('forward');
  await w.tryTap('Change the date'); await w.dump('change-date');
  await w.tap('Back', {exact:true}); await w.dump('back-from-birth');
  // date validation
  await w.tap('Continue', { exact: true });
  await w.type(0,'31'); await w.type(1,'2'); await w.type(2,'1990'); await w.tap('Continue', { exact: true }); await w.dump('invalid-date');
  await w.type(0,'16'); await w.type(1,'12'); await w.type(2,'2010'); await w.tap('Continue', { exact: true }); await w.dump('exactly16-today');
  await w.shot('s3-exactly16');
} catch (e) { console.log('ERR', e.message); await w.dump('err'); }
finally { console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close(); }

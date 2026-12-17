import { start } from './lib.mjs';
import fs from 'node:fs';
const build = process.argv[2] ?? 'family';
let storage = JSON.parse(fs.readFileSync(`state-${build}.json`, 'utf8'));
let w = await start(build, { storage, clock: new Date(2026, 11, 16, 13, 0) });
const S = (n) => w.shot(`s11-${build}-${n}`);
try {
  await w.tap('Photo', {exact:true}); await w.dump('camera');
  await w.back(); await w.dump('camera-browserback');
  await w.tap('Photo', {exact:true});
  await w.tap('Take photo', {wait:2500}); await w.dump('guess'); await S('guess');
  await w.reload(); await w.dump('guess-reload');
  await w.tryTap('Take photo', {wait:2500});
  await w.tap("That's right"); await w.dump('portion');
  await w.back(); await w.dump('portion-browserback');
  await w.forward(); await w.dump('portion-forward');
  await w.reload(); await w.dump('portion-reload'); await S('portion-reload');
  // in-app back from camera
  await w.go('/today'); await w.dump('today-after');
  await w.tap('Photo', {exact:true}); await w.tap('Take photo', {wait:2500}); await w.tap("That's right"); await w.tap('Confirm'); await w.dump('learned');
  await w.back(); await w.dump('learned-browserback'); await S('learned-browserback');
  await w.tryTap('Confirm'); await w.dump('confirm-again');
  await w.go('/today'); await w.dump('today-final');
  const t = JSON.parse(JSON.parse(await w.page.evaluate(()=>localStorage.getItem('nouri.today'))));
  console.log('today', JSON.stringify(t.data));
} catch (e) { console.log('ERR', e.message); await w.dump('err'); await S('err'); }
finally { console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close(); }

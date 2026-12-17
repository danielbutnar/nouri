import { start } from './lib.mjs';
import fs from 'node:fs';
const build = process.argv[2] ?? 'family';
const storage = JSON.parse(fs.readFileSync(`state-${build}.json`, 'utf8'));
const w = await start(build, { storage, clock: new Date(2026, 11, 16, 13, 0) });
const S = (n) => w.shot(`s7-${build}-${n}`);
try {
  await w.dump('today13');
  await w.tap('Add a meal');
  await w.tap('Say it'); await w.dump('say'); await S('say');
  await w.tryTap('Add to today'); await w.dump('say-added');
  await w.go('/today'); await w.tap('Add a meal');
  await w.tap('Barcode'); await w.dump('barcode'); await S('barcode');
  await w.tryTap('Add to today'); await w.dump('barcode-added');
  await w.go('/today'); await w.tap('Add a meal');
  await w.tap('Type it'); await w.dump('type'); await S('type');
  try { await w.type(0, 'o ciorba si paine'); await w.page.keyboard.press('Enter'); await w.page.waitForTimeout(1200); } catch(e) { console.log('type err', e.message); }
  await w.dump('typed'); await S('typed');
  await w.go('/today'); await w.tap('Add a meal');
  await w.tap('Un măr'); await w.dump('usual-added'); await S('usual');
  await w.go('/today'); await w.dump('today-after-adds'); await S('today-after');
} catch (e) { console.log('ERR', e.message); await w.dump('err'); await S('err'); }
finally { console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close(); }

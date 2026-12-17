import { start } from './lib.mjs';
import fs from 'node:fs';
const build = process.argv[2] ?? 'family';
let storage = JSON.parse(fs.readFileSync(`state-${build}.json`, 'utf8'));
let w = await start(build, { storage, clock: new Date(2026, 11, 16, 13, 0) });
const S = (n) => w.shot(`s13-${build}-${n}`);
try {
  await w.tap('Not today'); await w.dump('nottoday'); await S('nottoday');
  await w.reload(); await w.dump('nottoday-reload'); await S('nottoday-reload');
  await w.tryTap('Hard', {exact:true}); await w.dump('hard'); await S('hard');
  await w.tryTap('Undo'); await w.dump('undo');
  await w.tap('Not today'); await w.page.waitForTimeout(500);
  await w.tryTap('Undo'); await w.dump('undo-immediate'); await S('undo');
  // water
  await w.scroll(400);
  await w.tap('WATER'); await w.dump('water'); await S('water');
  await w.tryTap('One more glass', {exact:true}); await w.dump('water+1');
  await w.reload(); await w.dump('water-reload');
  await w.back(); await w.dump('water-browserback');
  await w.tap('Me', {exact:true}); await w.dump('me'); await S('me');
} catch (e) { console.log('ERR', e.message); await w.dump('err'); await S('err'); }
finally { console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close(); }

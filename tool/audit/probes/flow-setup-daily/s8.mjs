import { start } from './lib.mjs';
import fs from 'node:fs';
const build = process.argv[2] ?? 'family';
const storage = JSON.parse(fs.readFileSync(`state-${build}.json`, 'utf8'));
const w = await start(build, { storage, clock: new Date(2026, 11, 16, 13, 0) });
try {
  await w.tap('Add a meal');
  await w.tap('Type it');
  await w.type(0, 'o'); await w.dump('typed-o'); await w.shot('s8-typed-o');
  await w.type(0, 'ouă'); await w.dump('typed-oua');
  await w.tap('Add to today'); await w.page.waitForTimeout(500); await w.dump('after-add');
  const t = JSON.parse(JSON.parse(await w.page.evaluate(()=>localStorage.getItem('nouri.today'))));
  console.log('extras', JSON.stringify(t.data.extras ?? t.data));
  await w.tap('Add a meal'); await w.tap('Say it');
  await w.type(0, 'măr'); await w.dump('said-mar'); await w.shot('s8-said-mar');
} catch (e) { console.log('ERR', e.message); await w.dump('err'); }
finally { console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close(); }

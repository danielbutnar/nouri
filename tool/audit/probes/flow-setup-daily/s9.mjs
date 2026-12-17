import { start } from './lib.mjs';
import fs from 'node:fs';
const build = process.argv[2] ?? 'family';
let storage = JSON.parse(fs.readFileSync(`state-${build}.json`, 'utf8'));
let w = await start(build, { storage, clock: new Date(2026, 11, 16, 8, 30) });
try {
  await w.tap('Add a meal'); await w.tap('Iaurt cu miere'); await w.dump('0830-added');
  storage = await w.storage(); await w.close();
  w = await start(build, { storage, clock: new Date(2026, 11, 16, 19, 15) });
  await w.tap('Add a meal'); await w.tap('Un măr'); await w.page.waitForTimeout(3000);
  await w.scroll(300); await w.dump('1915-added'); await w.shot('s9-two-usuals-ring');
  const t = JSON.parse(JSON.parse(await w.page.evaluate(()=>localStorage.getItem('nouri.today'))));
  console.log('extras', JSON.stringify(t.data.extras));
  const r = await w.page.evaluate(()=>localStorage.getItem('nouri.reminders')); console.log('reminders', r);
} catch (e) { console.log('ERR', e.message); await w.dump('err'); }
finally { console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close(); }

// Learned screen says "Saved" and "On today's card"; the person closes/reloads the app there.
import { start } from './lib.mjs';
import fs from 'node:fs';
const build = process.argv[2] ?? 'family';
let storage = JSON.parse(fs.readFileSync(`state-${build}.json`, 'utf8'));
let w = await start(build, { storage, clock: new Date(2026, 11, 16, 13, 0) });
try {
  await w.tap('Photo', {exact:true}); await w.tap('Take photo', {wait:2500}); await w.tap("That's right"); await w.tap('Confirm');
  await w.dump('learned'); await w.shot(`s12-${build}-learned`);
  console.log('nouri.today before leaving:', await w.page.evaluate(()=>localStorage.getItem('nouri.today')));
  // the person closes the app (new page load of the start URL, as reopening the PWA)
  storage = await w.storage(); await w.close();
  w = await start(build, { storage, clock: new Date(2026, 11, 16, 13, 5) });
  await w.dump('reopened'); await w.shot(`s12-${build}-reopened`);
  console.log('nouri.today after reopen:', await w.page.evaluate(()=>localStorage.getItem('nouri.today')));
  console.log('settings bowlLearned:', JSON.parse(JSON.parse(await w.page.evaluate(()=>localStorage.getItem('nouri.settings')))).data.bowlLearned);
} catch (e) { console.log('ERR', e.message); await w.dump('err'); }
finally { await w.close(); }

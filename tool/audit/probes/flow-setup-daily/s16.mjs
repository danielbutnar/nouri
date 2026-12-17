import { start, buttons, tapMid, attrsOf } from './lib.mjs';
import fs from 'node:fs';
const build = process.argv[2] ?? 'family';
let storage = JSON.parse(fs.readFileSync(`state-${build}.json`, 'utf8'));
const prof = JSON.parse(JSON.parse(storage['nouri.profile']));
prof.data.eatingScreen.positive = true;
storage['nouri.profile'] = JSON.stringify(JSON.stringify(prof));
let w = await start(build, { storage, route: '/me' });
try {
  await w.dump('me-gated'); await w.shot(`s16-${build}-me-gated`);
  console.log(await attrsOf(w.page, 'Numbers kcal and protein as ranges, one tap down'));
  await w.tap('Numbers'); await w.dump('numbers-tapped'); await w.shot(`s16-${build}-numbers-tapped`);
  await w.go('/today'); await w.page.waitForTimeout(800); await w.dump('today-gated');
  await w.tap('More reminders'); 
} catch (e) { console.log('ERR', e.message); }
finally { console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close(); }

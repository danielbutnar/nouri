// At 08:00 a photo is logged as lunch at 13:20 and a usual as a snack at 13:40: times in the future.
import { start } from './lib.mjs';
import fs from 'node:fs';
const build = process.argv[2] ?? 'family';
let storage = JSON.parse(fs.readFileSync(`state-${build}.json`, 'utf8'));
let w = await start(build, { storage, clock: new Date(2026, 11, 16, 8, 0) });
try {
  await w.tap('Photo', {exact:true}); await w.tap('Take photo', {wait:2500}); await w.tap("That's right"); await w.dump('portion-0800');
  await w.tap('Confirm'); await w.tap('Back to Today');
  await w.tap('Add a meal'); await w.tap('Iaurt cu miere'); await w.page.waitForTimeout(3500);
  await w.scroll(250); await w.dump('today-0800'); await w.shot(`s18-${build}-today-0800`);
} catch (e) { console.log('ERR', e.message); await w.dump('err'); }
finally { console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close(); }

import { start, buttons, tapMid } from './lib.mjs';
import fs from 'node:fs';
const build = process.argv[2] ?? 'family';
let storage = JSON.parse(fs.readFileSync(`state-${build}.json`, 'utf8'));
let w = await start(build, { storage, route: '/answers' });
try {
  await w.dump('answers'); await w.shot(`s17-${build}-answers`);
  await w.scroll(400); await w.dump('answers-2');
  await w.scroll(-2000);
  await tapMid(w, 'Date of birth'); await w.dump('edit-birth');
  await w.reload(); await w.dump('edit-birth-reload');
  await w.tap('Back', {exact:true}); await w.dump('back-from-birth-reload');
  await tapMid(w, 'Date of birth');
  await w.type(0,'1'); await w.type(1,'5'); await w.type(2,'2012'); await w.tap('Save', {exact:true}).catch(()=>w.tap('Continue',{exact:true}));
  await w.dump('edit-tooyoung');
  await w.tap('Back', {exact:true}); await w.dump('after-tooyoung-back');
  await w.tap('Back', {exact:true}); await w.dump('after-tooyoung-back2');
  await w.back(); await w.dump('browser-back');
  await tapMid(w, 'Name'); await w.dump('edit-name'); await w.type(0,'Dani'); await w.page.keyboard.press('Enter'); await w.page.waitForTimeout(1200); await w.dump('after-name');
  await tapMid(w, 'Questions about eating'); await w.dump('edit-eating'); await w.shot('s17-edit-eating');
} catch (e) { console.log('ERR', e.message); await w.dump('err'); }
finally { console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close(); }

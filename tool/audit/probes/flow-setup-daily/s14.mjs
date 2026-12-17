import { start, buttons } from './lib.mjs';
import fs from 'node:fs';
const build = process.argv[2] ?? 'family';
let storage = JSON.parse(fs.readFileSync(`state-${build}.json`, 'utf8'));
let w = await start(build, { storage, clock: new Date(2026, 11, 16, 13, 0), route: '/me' });
const rows = ['Take a break', 'Reminder times and pauses', 'Plan length', 'Stores', 'Household', 'Your answers', 'Food preferences', 'Avoid list', 'Medicines', 'Sign in with Google', 'Sign in with email and password', 'Garmin', 'Export my data'];
for (const row of rows) {
  try {
    await w.go('/me'); await w.reload();
    await w.tap(row);
    const h1 = w.hash();
    await w.dump(`${row}`); await w.shot(`s14-${build}-${row.replace(/\W+/g,'_')}`);
    const b = await buttons(w.page);
    const way = b.find(n => /^(Back|Close|Done|Not now|Keep|Cancel)/.test(n));
    console.log('  way back:', way);
    await w.reload(); console.log('  after reload:', w.hash(), (await w.page.evaluate(()=>document.title)));
    const same = w.hash() === h1; console.log('  same after reload:', same);
    await w.dump(`${row} reload`);
    await w.back(); console.log('  after browser back:', w.hash());
  } catch (e) { console.log('ERR', row, e.message); }
}
console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close();

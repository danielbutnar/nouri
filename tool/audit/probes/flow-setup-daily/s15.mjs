import { start, buttons, tapMid } from './lib.mjs';
import fs from 'node:fs';
const build = process.argv[2] ?? 'family';
let storage = JSON.parse(fs.readFileSync(`state-${build}.json`, 'utf8'));
let w = await start(build, { storage, clock: new Date(2026, 11, 16, 13, 0), route: '/me' });
const rows = (process.argv[3] ?? 'Household,Food preferences,Avoid list').split(',');
for (const row of rows) {
  try {
    await w.go('/me'); await w.reload();
    await tapMid(w, row);
    const h1 = w.hash();
    await w.dump(`${row}`); await w.shot(`s15-${build}-${row.replace(/\W+/g,'_')}`);
    await w.reload(); console.log('  same after reload:', w.hash() === h1, w.hash());
    await w.back(); console.log('  after browser back:', w.hash());
  } catch (e) { console.log('ERR', row, e.message); }
}
console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close();

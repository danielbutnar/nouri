import { start } from './lib.mjs';
import fs from 'node:fs';
const build = process.argv[2] ?? 'family';
let storage = JSON.parse(fs.readFileSync(`state-${build}.json`, 'utf8'));
let w = await start(build, { storage, clock: new Date(2026, 11, 16, 19, 15) });
try {
  await w.tap('Add a meal'); await w.tap('Un măr'); await w.page.waitForTimeout(4000);
  await w.scroll(300); await w.scroll(-300); await w.page.waitForTimeout(1000);
  const all = await w.page.evaluate(() => { const h = document.querySelector('flt-semantics-host'); return h ? h.outerHTML.replace(/style="[^"]*"/g,'').slice(0, 9000) : 'nohost'; });
  console.log(all);
} finally { await w.close(); }

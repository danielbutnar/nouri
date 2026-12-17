import { start, setup, labels } from './lib.mjs';
const build = process.argv[2] ?? 'conditions';
const w = await start(build);
w.onConditions = async (w) => { await w.dump('conditions-step'); await w.shot(`${build}-cond-step`); await w.scroll(600); await w.dump('conditions-step-2'); await w.scroll(-2000); };
try { await setup(w); } catch (e) { console.log('ERR', e.message); await w.dump('err'); }
console.log('errors', w.errors.filter((e) => !e.includes('GL Driver')), 'ext', w.requests);
await w.close();

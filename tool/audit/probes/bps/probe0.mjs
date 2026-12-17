import { start, setup } from './lib.mjs';
const w = await start('conditions');
try {
  await setup(w, { conditions: [] }).catch(e=>console.log('ERR',e.message));
  await w.dump('after'); await w.shot('p0');
  await w.page.evaluate(()=>console.log(1));
  const roles = await w.page.evaluate(()=>[...document.querySelectorAll('flt-semantics')].filter(e=>e.getAttribute('role')).map(e=>e.getAttribute('role')+':'+(e.getAttribute('aria-label')||e.textContent).slice(0,40)));
  console.log(roles.join('\n'));
} finally { await w.close(); }

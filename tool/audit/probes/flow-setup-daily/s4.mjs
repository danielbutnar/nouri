// Under-16 bypass through browser history: adult date first, then Back and a 2012 date, then browser back.
import { start, tapNth } from './lib.mjs';
const build = process.argv[2] ?? 'family';
const w = await start(build);
try {
  await w.tap('English', { exact: true }); await w.tap('Continue', { exact: true });
  await w.tap('Continue', { exact: true });
  await w.type(0,'1'); await w.type(1,'5'); await w.type(2,'1990'); await w.tap('Continue', { exact: true });
  await w.tap('Continue', { exact: true }); // consent -> sex
  await w.dump('sex');
  await w.tap('Back', {exact:true}); await w.tap('Back', {exact:true}); await w.dump('birth-again');
  await w.type(0,'1'); await w.type(1,'5'); await w.type(2,'2012'); await w.tap('Continue', { exact: true });
  await w.dump('tooyoung');
  for (let i = 0; i < 4; i++) { await w.back(); console.log('after browser back', i+1, w.hash()); }
  await w.dump('history');
  // continue on through setup from wherever we are
  for (let i = 0; i < 25 && !w.hash().includes('done') && !w.hash().includes('today'); i++) {
    const b = await (await import('./lib.mjs')).buttons(w.page);
    const h = w.hash();
    if (h.includes('eatingQuestions')) { await tapNth(w,'No',0); for (let k=1;k<7;k++) await tapNth(w,'No',k); await w.tap('Continue',{exact:true}); continue; }
    if (h.includes('numbers')) { await w.tryTap('Yes, show numbers'); }
    if (h.includes('pregnancy')) { await w.tap('None of these',{exact:true}); }
    if (h.includes('birthDate') || h.includes('too-young')) { console.log('blocked at', h); break; }
    if (b.includes('Skip')) await w.tap('Skip',{exact:true}); else await w.tap('Continue',{exact:true});
    console.log('->', w.hash());
  }
  await w.dump('end');
  if (w.hash().includes('done')) { await w.tap('Start using Nouri'); await w.dump('today'); await w.shot('s4-today-no-birthdate');
    console.log(JSON.parse(JSON.parse(await w.page.evaluate(()=>localStorage.getItem('nouri.profile')))).data); }
} catch (e) { console.log('ERR', e.message); await w.dump('err'); }
finally { console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close(); }

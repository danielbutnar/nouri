import { start, attrsOf } from './lib.mjs';
const w = await start('family');
try {
  await w.tap('English', { exact: true });
  console.log('lang seg', await attrsOf(w.page, 'English'), await attrsOf(w.page, 'Română'));
  console.log('html lang', await w.page.evaluate(()=>document.documentElement.lang));
  await w.tap('Continue', { exact: true }); await w.tap('Continue', { exact: true });
  await w.type(0,'1'); await w.type(1,'5'); await w.type(2,'1990'); await w.tap('Continue', { exact: true });
  await w.tap('Height and weight');
  const all = await w.page.evaluate(() => [...document.querySelectorAll('flt-semantics')].filter(e => /Height and weight|Conditions, medicines/.test(e.getAttribute('aria-label')||e.textContent)).map(e => [...e.attributes].filter(a=>a.name!=='style').map(a=>`${a.name}=${a.value}`).join(' ')));
  console.log(all);
  await w.shot('s20-consent-toggled');
} finally { await w.close(); }

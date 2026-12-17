import { start, setup } from './lib.mjs';
const w = await start('family');
await setup(w); await w.tap('Me', { exact: true });
console.log(await w.page.evaluate(() => { const s = document.querySelector('flt-semantics[role="switch"]'); const out = (e, d) => `${' '.repeat(d)}<${e.tagName} ${[...e.attributes].filter(a=>/role|aria|tabindex/.test(a.name)).map(a=>`${a.name}="${a.value.slice(0,40)}"`).join(' ')}>\n` + [...e.children].map(c => out(c, d+2)).join(''); return out(s.parentElement, 0); }));
await w.close();

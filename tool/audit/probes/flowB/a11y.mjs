import { start, setup } from './lib.mjs';
const w = await start('family');
await setup(w); await w.tap('Me', { exact: true });
console.log((await w.page.evaluate(() => [...document.querySelectorAll('flt-semantics[role="switch"], flt-semantics[role="button"]')].map((e) => `${e.getAttribute('role')}:${(e.getAttribute('aria-label') || e.textContent || '').trim().slice(0, 40)}:${e.getAttribute('aria-checked') ?? ''}`))).join('\n'));
await w.close();

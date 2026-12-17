import { start, setup, finish } from './lib.mjs';
const w = await start('conditions');
try {
  await setup(w, { conditions: ['ADHD'] });
  await finish(w);
  await w.load('/me');
  await w.tap('How Nouri adapts to you');
  await w.tap('ADHD');
  await w.tap('Start', { exact: true });
  const r = await w.page.evaluate(() => [...document.querySelectorAll('flt-semantics')].filter(e => e.getAttribute('role') || e.getAttribute('aria-checked') || e.getAttribute('aria-pressed')).map(e => `${e.getAttribute('role')} checked=${e.getAttribute('aria-checked')} pressed=${e.getAttribute('aria-pressed')} toggled=${e.getAttribute('aria-selected')} :: ${(e.getAttribute('aria-label')||e.textContent).slice(0,70)}`));
  console.log(r.join('\n'));
  // Tap the whole-approach switch and see what happens
  await w.tap('ADHD Because');
  await w.dump('after-off'); await w.shot('p9-after-off');
} finally { await w.close(); }

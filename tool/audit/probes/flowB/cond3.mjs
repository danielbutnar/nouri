import { start, setup, labels } from './lib.mjs';
const build = process.argv[2] ?? 'conditions';
const w = await start(build);
const step = async (name, fn) => { try { await fn(); } catch (e) { console.log(`ERR ${name}: ${e.message}`); await w.dump(`err-${name}`); await w.shot(`${build}-c3-err-${name}`); } };
const url = () => w.page.url().split('#')[1];
const btns = async () => (await import('./lib.mjs')).buttons(w.page);
await step('setup', () => setup(w, { conditions: ['ADHD', 'Depression', 'Drinking less, or in recovery', 'Quitting smoking'] }));
for (const c of ['adhd', 'depression', 'alcohol', 'quittingSmoking']) {
  await step(`preview-${c}`, async () => {
    await w.load(`/adapts/${c}`); console.log('url', url()); await w.dump(`preview-${c}`); await w.shot(`${build}-c3-preview-${c}`);
    const roles = await w.page.evaluate(() => [...document.querySelectorAll('flt-semantics[role]')].map((e) => `${e.getAttribute('role')}:${(e.getAttribute('aria-label') || e.textContent || '').trim().slice(0, 50)}:${e.getAttribute('aria-checked') ?? ''}${e.getAttribute('aria-pressed') ?? ''}`).filter((s) => !s.startsWith('generic') && !s.startsWith('group') && !s.startsWith('text')));
    console.log('roles', roles.join(' || '));
  });
}
console.log('errors', w.errors.filter((e) => !e.includes('GL Driver')), 'ext', w.requests);
await w.close();

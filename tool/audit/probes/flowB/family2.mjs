import { start, setup } from './lib.mjs';
import { readFile } from 'node:fs/promises';
const build = process.argv[2] ?? 'family';
const w = await start(build);
const step = async (name, fn) => { try { await fn(); } catch (e) { console.log(`ERR ${name}: ${e.message}`); await w.dump(`err-${name}`); await w.shot(`${build}-err-${name}`); } };
await step('setup', () => setup(w));
await step('chat112', async () => {
  await w.tap('Tell Nouri'); await w.tap('Need help now? Call 112');
  console.log('opened after 112:', JSON.stringify(await w.opened()));
  await w.tap('Back', { exact: true });
});
await step('routes', async () => {
  for (const r of ['/ai', '/emergency', '/safe', '/adapts', '/adapts/adhd', '/household', '/setup/conditions']) {
    await w.load(r); const s = (await (await import('./lib.mjs')).labels(w.page)).join('\n');
    console.log(`route ${r} ->`, w.page.url().split('#')[1], '|', s.split('\n').filter(Boolean).slice(0, 8).join(' / '));
    await w.shot(`${build}-route${r.replace(/\//g, '_')}`);
  }
  await w.load('/today');
});
await step('me', async () => { await w.tap('Me', { exact: true }); await w.dump('me-top'); await w.scroll(800); await w.dump('me-mid'); await w.scroll(2000); await w.dump('me-bottom'); await w.shot(`${build}-me-bottom`); });
console.log('errors', w.errors.filter((e) => !e.includes('GL Driver')), 'ext', w.requests);
await w.close();

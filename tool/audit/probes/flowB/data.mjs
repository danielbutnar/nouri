import { start, setup, labels } from './lib.mjs';
import { readFile, writeFile } from 'node:fs/promises';
const build = process.argv[2] ?? 'family';
const w = await start(build);
const step = async (name, fn) => { try { await fn(); } catch (e) { console.log(`ERR ${name}: ${e.message}`); await w.dump(`err-${name}`); await w.shot(`${build}-data-err-${name}`); } };
const url = () => w.page.url().split('#')[1];
const allStores = () => w.page.evaluate(async () => {
  const dbs = indexedDB.databases ? (await indexedDB.databases()).map((d) => d.name) : 'n/a';
  const caches_ = 'caches' in window ? await caches.keys() : [];
  return { local: Object.keys(localStorage), session: Object.keys(sessionStorage), dbs, caches: caches_, cookie: document.cookie, sw: (await navigator.serviceWorker?.getRegistrations?.())?.length ?? 0 };
});
await step('setup', () => setup(w));
await step('use', async () => {
  await w.scroll(400); await w.tap('One more glass', { exact: true }).catch(() => w.tap('WATER'));
  await w.scroll(-400);
  await w.tap('Shop', { exact: true }); await w.tap('In the basket: Roșii');
  await w.tap('Today', { exact: true }); await w.tap('Tell Nouri'); await w.tap('More than planned?'); await w.dump('lapse'); await w.shot(`${build}-lapse`);
  await w.page.keyboard.press('Escape'); await w.page.waitForTimeout(800);
  await w.load('/today');
});
await step('export', async () => {
  console.log('stores before export', JSON.stringify(await allStores()));
  await w.tap('Me', { exact: true }); await w.scroll(3000);
  await w.tap('Export my data'); await w.dump('export'); await w.shot(`${build}-export`);
  const [dl] = await Promise.all([w.page.waitForEvent('download', { timeout: 10000 }), w.tap('Download the file', { exact: true })]);
  const text = await readFile(await dl.path(), 'utf8');
  await writeFile(`${process.env.NOURI_AUDIT_DIR ?? '/tmp/nouri-audit'}/flowB/${build}-export.json`, text);
  const json = JSON.parse(text);
  const ls = await w.storage();
  const exportedKeys = Object.keys(json.records).sort(); const lsKeys = Object.keys(ls).sort();
  console.log('exported', exportedKeys.join(','), '\nlocal   ', lsKeys.join(','));
  for (const k of lsKeys) {
    if (!(k in json.records)) { console.log('MISSING in export', k); continue; }
    let v = JSON.parse(ls[k]); if (typeof v === 'string') { try { v = JSON.parse(v); } catch {} }
    if (JSON.stringify(v) !== JSON.stringify(json.records[k])) console.log('DIFF', k, JSON.stringify(v).slice(0, 200), '\n  vs', JSON.stringify(json.records[k]).slice(0, 200));
  }
  await w.page.waitForTimeout(4500);
});
await step('delete', async () => {
  await w.tryTap('Close', { exact: true });
  await w.scroll(3000);
  await w.tap('Delete all my data on this phone'); await w.tap('Delete', { exact: true });
  await w.page.waitForTimeout(300);
  console.log('right after delete', JSON.stringify(await allStores()), url());
  await w.page.waitForTimeout(3000);
  console.log('3s after delete', JSON.stringify(await allStores()), url());
  console.log('vals', JSON.stringify(await w.storage()).slice(0, 1500));
  await w.dump('after-delete'); await w.shot(`${build}-after-delete`);
  await w.tryTap('Today', { exact: true }); await w.page.waitForTimeout(1000); console.log('tap Today ->', url()); await w.dump('after-delete-today'); await w.shot(`${build}-after-delete-today`);
  await w.page.goBack(); await w.page.waitForTimeout(1200); console.log('back ->', url());
  await w.reload(); console.log('reload ->', url()); console.log('after reload', JSON.stringify(await allStores()));
});
console.log('errors', w.errors.filter((e) => !e.includes('GL Driver')), 'ext', w.requests);
await w.close();

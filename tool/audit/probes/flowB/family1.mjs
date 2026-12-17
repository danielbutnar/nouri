import { start, setup } from './lib.mjs';
const w = await start(process.argv[2] ?? 'family');
try {
  await setup(w);
  await w.dump('today'); await w.shot('f-today');
  await w.tap('Tell Nouri'); await w.dump('chat'); await w.shot('f-chat');
  console.log('fields', await w.fields());
  await w.tap('Need help now? Call 112'); await w.page.waitForTimeout(1000); await w.dump('after112');
} catch (e) { console.log('ERR', e.message); await w.dump('err'); await w.shot('err'); }
console.log('errors', w.errors, 'ext requests', w.requests);
await w.close();

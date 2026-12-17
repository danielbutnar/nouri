import { start } from './lib.mjs';
const w = await start(process.argv[2] ?? 'family');
try {
  await w.dump('lang');
  await w.tap('English', { exact: true }); await w.tap('Continue', { exact: true });
  await w.dump('welcome');
  await w.tap('Continue', { exact: true }); // no name
  await w.dump('birth');
  await w.type(0,'1'); await w.type(1,'5'); await w.type(2,'1990'); await w.tap('Continue', { exact: true });
  await w.dump('consent');
  await w.tap('Continue', { exact: true });
  await w.dump('sex');
  await w.tap('Female', { exact: true }); await w.tap('Continue', { exact: true });
  await w.dump('next-after-sex');
  await w.shot('s1-after-sex');
  // reload mid-setup
  await w.reload();
  await w.dump('after-reload');
  await w.shot('s1-after-reload');
  console.log(JSON.stringify(await w.storage()).slice(0,1500));
} finally { console.log(w.errors.join('\n')); await w.close(); }

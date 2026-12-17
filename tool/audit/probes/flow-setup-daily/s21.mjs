import { start, tapNth } from './lib.mjs';
const build = process.argv[2] ?? 'conditions';
const w = await start(build);
try {
  await w.tap('English', { exact: true }); await w.tap('Continue', { exact: true });
  await w.type(0, 'C'); await w.tap('Continue', { exact: true });
  await w.type(0,'1'); await w.type(1,'5'); await w.type(2,'1990'); await w.tap('Continue', { exact: true });
  await w.tap('Conditions, medicines and limits'); await w.tap('Continue', { exact: true });
  await w.tap('Male', { exact: true }); await w.tap('Continue', { exact: true });
  await w.tap('Skip', { exact: true }); await w.tap('Skip', { exact: true }); await w.tap('Continue', { exact: true });
  await w.tap('ADHD'); await w.tap('Depression'); await w.tap('Drinking less'); await w.tap('Continue', { exact: true });
  await w.dump('after-conditions'); await w.shot(`s21-${build}-after-conditions`);
  await w.tap('I take no medicines'); await w.tap('No limits');
  for (let k = 0; k < 7; k++) await tapNth(w, 'No', k);
  await w.tap('Continue', { exact: true });
  await w.dump('goals');
  await w.tap('Skip', { exact: true });
  await w.tap('Yes, show numbers'); await w.tap('Continue', { exact: true });
  await w.tap('Skip', { exact: true }); await w.dump('reminders'); await w.tap('Continue', { exact: true });
  await w.dump('done'); await w.shot(`s21-${build}-done`);
  await w.tap('Start using Nouri'); await w.dump('today'); await w.shot(`s21-${build}-today`);
  await w.scroll(600); await w.dump('today-2');
  await w.tap('Me', {exact:true}); await w.scroll(900); await w.dump('me'); await w.shot(`s21-${build}-me`);
} catch (e) { console.log('ERR', e.message); await w.dump('err'); await w.shot(`s21-${build}-err`); }
finally { console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close(); }

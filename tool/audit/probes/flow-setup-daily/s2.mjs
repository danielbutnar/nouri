import { start, tapNth, attrsOf } from './lib.mjs';
const build = process.argv[2] ?? 'family';
const w = await start(build);
const step = async (tag) => { await w.dump(tag); await w.shot(`s2-${build}-${tag}`); };
try {
  await w.tap('English', { exact: true }); await w.tap('Continue', { exact: true });
  await w.type(0, 'Ioana'); await w.tap('Continue', { exact: true });
  await w.type(0,'1'); await w.type(1,'5'); await w.type(2,'2009'); await w.tap('Continue', { exact: true }); // 17
  await step('consent');
  await w.tap('Height and weight'); await w.tap('Conditions, medicines and limits'); await w.tap('Continue', { exact: true });
  await w.tap('Female', { exact: true }); await w.tap('Continue', { exact: true });
  await step('body');
  await w.type(0,'165'); await w.type(1,'50'); await w.tap('Continue', { exact: true });
  await w.tap('Romania', { exact: true }); await w.tap('Continue', { exact: true });
  await step('pregnancy');
  await w.tap('None of these', {exact:true});
  await w.tryTap('Continue', { exact: true });
  await step('eating');
  await w.tryTap('Skip', { exact: true });
  await step('avoid');
  await w.tap('Continue', { exact: true });
  await step('conditions');
  await w.tap('Kidney disease'); await w.tap('Binge eating'); console.log('chip attrs', await attrsOf(w.page,'Kidney disease'), await attrsOf(w.page,'Diabetes')); await w.tap('Continue', { exact: true });
  await step('medicines');
  await w.type(0, 'Euthyrox'); await w.tap('Add', {exact:true});
  await step('medicines-added');
  await w.tap('Continue', { exact: true });
  await step('limits');
  await w.tap('No limits');
  await step('eatingq');
  await tapNth(w,'Yes',0); // history yes
  await tapNth(w,'Yes',1); await tapNth(w,'Yes',2);
  for (const i of [3,4,5,6]) await tapNth(w,'No',i);
  console.log('YES attrs', await attrsOf(w.page,'Yes'));
  await step('eatingq-filled');
  await w.tap('Continue', { exact: true });
  await step('goals');
  await w.tryTap('Everyday health'); await w.tap('Continue', { exact: true });
  await step('numbers');
  await w.tryTap('Continue', { exact: true });
  await step('activity');
  await w.tryTap('Skip', { exact: true });
  await step('reminders');
  await w.tap('Continue', { exact: true });
  await step('done');
  await w.tap('Start using Nouri');
  await step('today');
  await w.scroll(400); await step('today-2');
  await w.scroll(600); await step('today-3');
} catch (e) { console.log('ERR', e.message); await w.dump('err'); await w.shot(`s2-${build}-err`); }
finally { console.log(w.errors.filter(e=>!e.includes('GL Driver')).join('\n')); await w.close(); }

import { open, setup, buttons } from './lib.mjs';
const out = `${process.env.NOURI_AUDIT_DIR ?? '/tmp/nouri-audit'}/behaviour-core`;
const s = await open('family');
const { w, page, context } = s;
const show = async (tag, re) => { const l = [...new Set(await w.labels())].filter(x => x.length < 300); console.log(tag + ':', (re ? l.filter(x => re.test(x)) : l).join(' || ')); };
const photo = async (size) => {
  await w.tap('Add a meal'); await w.tap('Take a photo'); await w.tap('Take photo', { wait: 2500 });
  console.log('GUESS BUTTONS:', (await buttons(page)).join(' | '));
  if (size) { await w.tap('A different size'); console.log('P BUTTONS:', (await buttons(page)).join(' | ')); await w.tap(size); await w.tap('Confirm'); }
  else { await w.tap("That's right"); if ((await buttons(page)).some(b=>b.startsWith('Confirm'))) await w.tap('Confirm'); }
  if ((await buttons(page)).includes('Back to Today')) await w.tap('Back to Today', { wait: 300 });
  await show('TOAST', /added|counts/i); await page.waitForTimeout(4000);
};
try {
  await setup(w);
  await w.tap('Everyday health'); await w.tap('Continue', { exact: true });
  await w.tap('No numbers'); await w.tap('Continue', { exact: true });
  await w.tap('Skip', { exact: true });
  await w.tap('2 a day, lunch and dinner'); await w.tap('Continue', { exact: true });
  await w.tap('Start using Nouri');
  await photo();
  await photo('Small bowl');
  await show('TODAY-AFTER-2-PHOTOS', /LUNCH|counted|Earlier today/);
  await page.screenshot({ path: `${out}/s3-two-photos.png` });
  console.log('STORE:', await page.evaluate(() => localStorage.getItem('nouri.today')));
  // 4 days later
  await context.clock.setFixedTime(new Date(2026, 11, 20, 12, 0));
  await w.reload();
  await show('DAY+4', /Welcome|light|counted|Reminder/i);
  await page.screenshot({ path: `${out}/s3-welcome-back.png` });
  await w.tap('Just dinners', { wait: 300 }); await show('TOAST', /light|dinners/i);
  await page.waitForTimeout(4000);
  await context.clock.setFixedTime(new Date(2026, 11, 30, 12, 0));
  await w.reload();
  await w.tap('Me', { exact: true });
  await show('ME+14', /Reminder|a day/i);
  await page.screenshot({ path: `${out}/s3-me-after-light-week.png` });
  console.log('SETTINGS:', await page.evaluate(() => localStorage.getItem('nouri.settings')));
} catch (e) { console.log('ERR', e.message); await show('AT'); }
console.log('pageerrors', s.errors);
await s.close();

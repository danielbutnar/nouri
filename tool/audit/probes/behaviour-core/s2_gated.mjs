import { open, setup, buttons } from './lib.mjs';
const out = `${process.env.NOURI_AUDIT_DIR ?? '/tmp/nouri-audit'}/behaviour-core`;
const s = await open('family');
const { w, page } = s;
const show = async (tag) => { const l = await w.labels(); console.log(tag + ':', [...new Set(l)].filter(x => x.length < 400).join(' || ')); };
try {
  await setup(w, { yes: 2 });
  await show('GOALS'); await page.screenshot({ path: `${out}/s2-goals-gated.png` });
  await w.tap('Everyday health'); await w.tap('Continue', { exact: true });
  await show('NUMBERS');
  await w.tap('Continue', { exact: true });
  await w.tap('Skip', { exact: true });
  await show('REMINDERS'); await page.screenshot({ path: `${out}/s2-reminders-gated.png` });
  await w.tap('Continue', { exact: true });
  await show('DONE');
  await w.tap('Start using Nouri');
  await w.tap('Add a meal'); await w.tap('Take a photo'); await w.tap('Take photo', { wait: 2500 });
  await w.tap("That's right"); await show('PORTION'); await w.tap('Confirm'); await show('LEARNED');
  await w.tap('Back to Today', { wait: 300 }); await show('TOAST');
  await page.waitForTimeout(4000);
  await w.tap('Add a meal'); const u = (await buttons(page)).find(b => /Iaurt cu miere/.test(b)); await w.tap(u, { exact: true, wait: 300 });
  await show('TOAST2'); await page.screenshot({ path: `${out}/s2-gated-toast2.png` });
  await page.waitForTimeout(4000);
  await w.scroll(600); await show('TODAY'); await page.screenshot({ path: `${out}/s2-gated-week.png` });
  await w.scroll(-2000);
  await w.tap('Not today', { exact: true, wait: 300 }); await show('NOTTODAY'); await page.screenshot({ path: `${out}/s2-not-today.png` });
} catch (e) { console.log('ERR', e.message); await show('AT'); }
console.log('pageerrors', s.errors);
await s.close();

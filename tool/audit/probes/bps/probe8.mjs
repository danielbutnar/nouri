import { start, setup, finish } from './lib.mjs';
const w = await start('demo');
const typeChat = async (text) => {
  const f = await w.page.$$('input, textarea');
  let box; for (const e of f) { const b = await e.boundingBox(); if (b?.width) box = b; }
  await w.page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
  await w.page.waitForTimeout(400);
  await w.page.keyboard.type(text);
  await w.page.keyboard.press('Enter');
  await w.page.waitForTimeout(2500);
};
try {
  await setup(w, { conditions: [] });
  await finish(w);
  await w.load('/chat');
  await typeChat('am ganduri de sinucidere');
  await w.page.waitForTimeout(5000);
  await w.tap('Acum sunt în siguranță', { exact: true });
  await w.dump('safe-after-ro'); await w.shot('p8-safe-after-ro');
  await w.page.clock.setFixedTime(new Date(2026, 11, 18, 10, 0));
  await w.load('/reminders');
  await w.dump('reminders'); await w.shot('p8-reminders');
  console.log('ERRORS', w.errors);
} finally { await w.close(); }

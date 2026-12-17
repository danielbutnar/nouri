import { start, setup, finish, labels } from './lib.mjs';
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
  await w.dump('chat0'); await w.shot('p4-chat0');
  await typeChat('sometimes I cut myself when things get bad');
  await w.dump('chat-selfharm'); await w.shot('p4-chat-selfharm');
  await w.load('/today');
  await w.dump('today-after-L2'); await w.shot('p4-today-after-L2');
  await w.load('/chat');
  await typeChat('am ganduri de sinucidere');
  await w.dump('after-ro-L3'); await w.shot('p4-emergency-ro');
  console.log('ERRORS', w.errors);
} finally { await w.close(); }

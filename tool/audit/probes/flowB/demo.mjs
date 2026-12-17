import { start, setup, labels } from './lib.mjs';
const build = process.argv[2] ?? 'demo';
const msgs = process.argv.slice(3);
const w = await start(build);
const step = async (name, fn) => { try { await fn(); } catch (e) { console.log(`ERR ${name}: ${e.message}`); await w.dump(`err-${name}`); await w.shot(`${build}-err-${name}`); } };
const url = () => w.page.url().split('#')[1];
const typeChat = async (t) => {
  const el = (await w.page.evaluateHandle(() => [...document.querySelectorAll('flt-semantics[role="textbox"], flt-semantics input, flt-semantics textarea, input, textarea')].find((e) => e.getBoundingClientRect().width > 0) ?? null)).asElement();
  if (!el) throw new Error('no chat box');
  await el.click(); await w.page.waitForTimeout(400); await w.page.keyboard.type(t); await w.page.keyboard.press('Enter'); await w.page.waitForTimeout(2500);
};
await step('setup', () => setup(w));
let i = 0;
for (const m of msgs) {
  await step(`msg-${i}`, async () => {
    await w.load('/chat');
    if (url() !== '/chat') console.log('not on chat', url());
    await typeChat(m);
    console.log(`MSG "${m}" -> ${url()}`); await w.dump(`after "${m}"`); await w.shot(`${build}-msg-${i}`);
    if (url() === '/emergency') {
      console.log('opened', JSON.stringify(await w.opened()));
      await w.tap('Call 112').catch(() => w.tap('Sunați la 112')); console.log('opened after call', JSON.stringify(await w.opened()));
      await w.page.waitForTimeout(4500); await w.dump('emergency-later');
      await w.tap("I'm safe now").catch(() => w.tap('Sunt în siguranță'));
      await w.dump('safe'); await w.shot(`${build}-safe-${i}`);
      await w.tap('Back to Today').catch(() => {});
    }
  });
  i++;
}
console.log('errors', w.errors.filter((e) => !e.includes('GL Driver')), 'ext', w.requests);
await w.close();

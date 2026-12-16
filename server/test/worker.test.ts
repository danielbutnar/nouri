import Anthropic from '@anthropic-ai/sdk';
import { describe, expect, it } from 'vitest';
import { makeHandler } from '../src/index';
import { costUsd } from '../src/pricing';
import { PARSE_SCHEMA, PARSE_SYSTEM, PROMPT_OVERHEAD_TOKENS, promptBytes, promptTokenBound, replyRequest, validateParsed } from '../src/tasks';
import { message, newBudget, post, recordingModel, testEnv } from './helpers';

const NOW = Date.UTC(2026, 11, 16, 12, 0, 0);
const parsedJson = JSON.stringify({
  intent: 'log_food',
  language: 'ro',
  items: [{ food: 'ciorbă de burtă', food_en: 'tripe soup', amount_words: 'un castron', count: 0, meal: 'lunch', when_words: 'azi la pranz' }],
  symptoms: [],
  concerns: [],
});

describe('budget guard', () => {
  it('refuses a reservation that would pass the monthly cap, and settles the real cost', () => {
    const b = newBudget();
    const r1 = b.reserve('dev-1', 5, 8, 100, 100, NOW);
    expect(r1.ok).toBe(true);
    // 5 reserved + 4 would be 9 > 8.
    expect(b.reserve('dev-2', 4, 8, 100, 100, NOW)).toEqual({ ok: false, reason: 'monthly_cap' });
    b.settle(r1.id!, 0.5, NOW);
    expect(b.status(8, NOW).spentUsd).toBeCloseTo(0.5);
    expect(b.status(8, NOW).reservedUsd).toBe(0);
    expect(b.reserve('dev-2', 4, 8, 100, 100, NOW).ok).toBe(true);
  });

  it('caps calls per device per day, and a new day starts again', () => {
    const b = newBudget();
    for (let i = 0; i < 3; i++) expect(b.reserve('dev-1', 0.001, 8, 3, 100, NOW).ok).toBe(true);
    expect(b.reserve('dev-1', 0.001, 8, 3, 100, NOW)).toEqual({ ok: false, reason: 'device_daily_cap' });
    expect(b.reserve('dev-2', 0.001, 8, 3, 100, NOW).ok).toBe(true);
    expect(b.reserve('dev-1', 0.001, 8, 3, 100, NOW + 24 * 3600 * 1000).ok).toBe(true);
  });

  // Review finding: the device id is whatever the caller sends, so a leaked
  // family code could send a new id each call and pass the per-device cap.
  it('caps how many different devices may call in one day', () => {
    const b = newBudget();
    for (let i = 0; i < 3; i++) expect(b.reserve(`dev-${i}`, 0.001, 8, 80, 3, NOW).ok).toBe(true);
    expect(b.reserve('dev-new', 0.001, 8, 80, 3, NOW)).toEqual({ ok: false, reason: 'daily_devices_cap' });
    // Devices that already called today go on.
    expect(b.reserve('dev-1', 0.001, 8, 80, 3, NOW).ok).toBe(true);
    expect(b.reserve('dev-new', 0.001, 8, 80, 3, NOW + 24 * 3600 * 1000).ok).toBe(true);
  });

  it('charges a reservation that never settled in full (a crash can only make it stricter)', () => {
    const b = newBudget();
    b.reserve('dev-1', 2, 8, 100, 100, NOW);
    b.reserve('dev-1', 0.01, 8, 100, 100, NOW + 11 * 60 * 1000);
    expect(b.status(8, NOW + 11 * 60 * 1000).spentUsd).toBeCloseTo(2);
  });

  it('resets on a new month', () => {
    const b = newBudget();
    const r = b.reserve('dev-1', 7.9, 8, 100, 100, NOW);
    b.settle(r.id!, 7.9, NOW);
    expect(b.reserve('dev-1', 0.2, 8, 100, 100, NOW).ok).toBe(false);
    expect(b.reserve('dev-1', 0.2, 8, 100, 100, Date.UTC(2027, 0, 1, 0, 1)).ok).toBe(true);
  });
});

describe('worker', () => {
  it('parses a meal with the parse model and returns validated data and usage', async () => {
    const model = recordingModel(message(parsedJson));
    const budget = newBudget();
    const res = await makeHandler(model.call, () => NOW)(post('/v1/parse', { text: 'am mancat ciorba de burta la pranz', localTime: '13:20' }), testEnv(budget));
    expect(res.status).toBe(200);
    const body = (await res.json()) as { parsed: { items: unknown[] }; usage: { input: number } };
    expect(body.parsed.items).toHaveLength(1);
    expect(body.usage.input).toBe(1000);
    expect(model.calls[0].model).toBe('claude-haiku-5-5');
    expect(model.calls[0].output_config?.format?.type).toBe('json_schema');
    expect(String(model.calls[0].messages[0].content)).toContain('<message>\nam mancat ciorba de burta la pranz\n</message>');
    expect(budget.status(8, NOW).spentUsd).toBeCloseTo(costUsd('claude-haiku-5-5', 1000, 200));
    expect(res.headers.get('Access-Control-Allow-Origin')).toBe('https://danielbutnar.github.io');
  });

  it('refuses without the family code, with a wrong one, or without a device id', async () => {
    const model = recordingModel(message(parsedJson));
    const handler = makeHandler(model.call, () => NOW);
    expect((await handler(post('/v1/parse', { text: 'x' }, { Authorization: '' }), testEnv())).status).toBe(401);
    expect((await handler(post('/v1/parse', { text: 'x' }, { Authorization: 'Bearer family-code-123457' }), testEnv())).status).toBe(401);
    expect((await handler(post('/v1/parse', { text: 'x' }, { 'X-Nouri-Device': '' }), testEnv())).status).toBe(400);
    expect(model.calls).toHaveLength(0);
  });

  it('refuses other web origins and allows local ports', async () => {
    const model = recordingModel(message(parsedJson));
    const handler = makeHandler(model.call, () => NOW);
    expect((await handler(post('/v1/parse', { text: 'x' }, { Origin: 'https://evil.example' }), testEnv())).status).toBe(403);
    expect((await handler(post('/v1/parse', { text: 'ou' }, { Origin: 'http://localhost:8123' }), testEnv())).status).toBe(200);
  });

  it('stops at the cap without calling the model', async () => {
    const model = recordingModel(message(parsedJson));
    const res = await makeHandler(model.call, () => NOW)(post('/v1/parse', { text: 'ou' }), testEnv(newBudget(), { MONTHLY_CAP_USD: '0.0001' }));
    expect(res.status).toBe(429);
    expect(await res.json()).toEqual({ error: 'monthly_cap' });
    expect(model.calls).toHaveLength(0);
  });

  it('refuses text that is too long instead of cutting it', async () => {
    const model = recordingModel(message(parsedJson));
    const res = await makeHandler(model.call, () => NOW)(post('/v1/parse', { text: 'a'.repeat(1501) }), testEnv());
    expect(res.status).toBe(413);
    expect(model.calls).toHaveLength(0);
  });

  it('reports a refusal and a cut-off reply as errors, so the app shows its template', async () => {
    const refused = recordingModel(message('', { stop_reason: 'refusal' }));
    expect((await makeHandler(refused.call, () => NOW)(post('/v1/reply', { text: 'x', facts: [] }), testEnv())).status).toBe(422);
    const cut = recordingModel(message('{"intent":', { stop_reason: 'max_tokens' }));
    expect((await makeHandler(cut.call, () => NOW)(post('/v1/parse', { text: 'x' }), testEnv())).status).toBe(502);
  });

  it('rejects parse output that breaks the schema', async () => {
    const bad = recordingModel(message(JSON.stringify({ intent: 'log_food', language: 'ro', items: [{ food: 'x', kcal: 300 }], symptoms: [] })));
    expect((await makeHandler(bad.call, () => NOW)(post('/v1/parse', { text: 'x' }), testEnv())).status).toBe(502);
  });

  it('settles nothing for a failed call and maps upstream errors', async () => {
    const budget = newBudget();
    const err = new Anthropic.InternalServerError(500, undefined, 'boom', new Headers());
    const failing = recordingModel(err);
    const res = await makeHandler(failing.call, () => NOW)(post('/v1/parse', { text: 'x' }), testEnv(budget));
    expect(res.status).toBe(502);
    expect(budget.status(8, NOW)).toMatchObject({ spentUsd: 0, reservedUsd: 0 });
  });

  it('refuses a new device id once the day\'s devices are used, so rotating ids does not help', async () => {
    const model = recordingModel(message(parsedJson));
    const handler = makeHandler(model.call, () => NOW);
    const env = testEnv(newBudget(), { DAILY_DEVICES: '2' });
    for (const d of ['device-0001', 'device-0002']) {
      expect((await handler(post('/v1/parse', { text: 'x' }, { 'X-Nouri-Device': d }), env)).status).toBe(200);
    }
    const res = await handler(post('/v1/parse', { text: 'x' }, { 'X-Nouri-Device': 'device-0003' }), env);
    expect(res.status).toBe(429);
    expect(await res.json()).toEqual({ error: 'daily_devices_cap' });
    expect(model.calls).toHaveLength(2);
  });

  // Review finding: a 400 was always reported as a spend limit, and a lost
  // connection was settled at $0 although the call may have run.
  it('tells a spend limit from a bad request, and charges a lost connection at the worst case', async () => {
    const credit = new Anthropic.BadRequestError(
      400,
      { type: 'error', error: { type: 'invalid_request_error', message: 'Your credit balance is too low to access the Anthropic API.' } },
      'Your credit balance is too low to access the Anthropic API.',
      new Headers(),
    );
    const res1 = await makeHandler(recordingModel(credit).call, () => NOW)(post('/v1/parse', { text: 'x' }), testEnv());
    expect(res1.status).toBe(503);
    expect(await res1.json()).toEqual({ error: 'upstream_limit' });

    const badModel = new Anthropic.BadRequestError(
      400,
      { type: 'error', error: { type: 'invalid_request_error', message: 'model: claude-nope not found' } },
      'model: claude-nope not found',
      new Headers(),
    );
    const budget = newBudget();
    const res2 = await makeHandler(recordingModel(badModel).call, () => NOW)(post('/v1/parse', { text: 'x' }), testEnv(budget));
    expect(res2.status).toBe(502);
    expect(await res2.json()).toEqual({ error: 'upstream_request' });
    expect(budget.status(8, NOW).spentUsd).toBe(0);

    const lost = newBudget();
    const conn = new Anthropic.APIConnectionError({ message: 'socket hang up' });
    const res3 = await makeHandler(recordingModel(conn).call, () => NOW)(post('/v1/parse', { text: 'x' }), testEnv(lost));
    expect(res3.status).toBe(502);
    expect(lost.status(8, NOW).spentUsd).toBeGreaterThan(0);
    expect(lost.status(8, NOW).reservedUsd).toBe(0);
  });

  // Review finding: chars x 2 under-counted text of 3-byte characters.
  it('reserves at least one token per UTF-8 byte of the prompt, plus the overhead', async () => {
    const wide = 'ă'.repeat(399); // 2 bytes each
    const cjk = '食'.repeat(399); // 3 bytes each
    const facts = Array.from({ length: 20 }, (_, i) => ({ code: `f${i}`, text: i % 2 ? wide : cjk }));
    const req = replyRequest('claude-haiku-5-5', '食'.repeat(1500), 'ro', false, facts);
    expect(promptTokenBound(req)).toBeGreaterThanOrEqual(promptBytes(req) + PROMPT_OVERHEAD_TOKENS);
    expect(promptBytes(req)).toBeGreaterThan(3 * 1500 + 10 * 3 * 399);

    // The reservation the Worker makes is at least that bound.
    const budget = newBudget();
    let reserved = 0;
    const model = recordingModel(message('ok'));
    const peek = async (env: Parameters<typeof model.call>[0], r: Parameters<typeof model.call>[1]) => {
      reserved = budget.status(8, NOW).reservedUsd;
      return model.call(env, r);
    };
    await makeHandler(peek, () => NOW)(post('/v1/reply', { text: '食'.repeat(1500), lang: 'ro', facts }), testEnv(budget));
    expect(reserved).toBeGreaterThanOrEqual(costUsd('claude-haiku-5-5', promptBytes(req), 0));
  });

  it('words a reply from facts, passing language and the numbers setting', async () => {
    const model = recordingModel(message('Am pus ciorba la prânz.'));
    const res = await makeHandler(model.call, () => NOW)(
      post('/v1/reply', { text: 'am mancat ciorba', lang: 'ro', hideNumbers: true, facts: [{ code: 'logged', text: 'Ciorbă de burtă on lunch' }, { bad: 1 }] }),
      testEnv(),
    );
    expect(res.status).toBe(200);
    expect(((await res.json()) as { reply: string }).reply).toBe('Am pus ciorba la prânz.');
    const content = String(model.calls[0].messages[0].content);
    expect(content).toContain('numbers: hidden');
    expect(content).toContain('- [logged] Ciorbă de burtă on lunch');
    expect(content).not.toContain('bad');
  });
});

describe('parse schema', () => {
  it('has no field for grams, calories or nutrients (0005: the model never owns a number)', () => {
    const keys: string[] = [];
    const walk = (node: unknown) => {
      if (!node || typeof node !== 'object') return;
      const props = (node as { properties?: Record<string, unknown> }).properties;
      if (props) for (const [k, v] of Object.entries(props)) (keys.push(k), walk(v));
      walk((node as { items?: unknown }).items);
    };
    walk(PARSE_SCHEMA);
    expect(keys).toContain('count');
    for (const word of ['gram', 'kcal', 'calor', 'protein', 'weight', 'nutri', 'energy']) {
      expect(keys.join(' ')).not.toContain(word);
    }
  });

  it('validates good output and rejects bad counts', () => {
    expect(validateParsed(JSON.parse(parsedJson)).items[0].food_en).toBe('tripe soup');
    const bad = JSON.parse(parsedJson);
    bad.items[0].count = -1;
    expect(() => validateParsed(bad)).toThrow();
  });
});

describe('concerns (the model may only raise a level, 0005)', () => {
  it('lists every engine rule id in the prompt and the schema, and rejects unknown ids', () => {
    expect(PARSE_SYSTEM).toContain('L3.chestPain:');
    expect(PARSE_SYSTEM).not.toContain('${');
    const good = { ...JSON.parse(parsedJson), concerns: [{ rule: 'L3.overdose', words: 'pills lined up' }] };
    expect(validateParsed(good).concerns[0].rule).toBe('L3.overdose');
    expect(() => validateParsed({ ...good, concerns: [{ rule: 'L9.made_up', words: 'x' }] })).toThrow();
    expect(() => validateParsed({ ...good, concerns: undefined })).toThrow();
  });
});

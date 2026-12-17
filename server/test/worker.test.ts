import Anthropic from '@anthropic-ai/sdk';
import { describe, expect, it } from 'vitest';
import { AUTH_BASE_WAIT_MS, AUTH_FREE_FAILS, AUTH_MAX_WAIT_MS } from '../src/budget';
import { type Env, MAX_CODE_CHARS, MIN_CODE_CHARS, authKey, readLimits, wellFormedCode } from '../src/index';
import { createModelResolver, newestInFamily } from '../src/models';
import { type Family, costUsd } from '../src/pricing';
import {
  PARSE_SCHEMA,
  PARSE_SYSTEM,
  PROMPT_OVERHEAD_TOKENS,
  REPLY_SYSTEM,
  parseRequest,
  promptBytes,
  promptTokenBound,
  replyRequest,
  validateParsed,
} from '../src/tasks';
import { CODE, countingBudget, fakeLister, message, newBudget, post, recordingModel, testEnv, testHandler } from './helpers';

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
    const res = await testHandler(model.call, () => NOW)(post('/v1/parse', { text: 'am mancat ciorba de burta la pranz', localTime: '13:20' }), testEnv(budget));
    expect(res.status).toBe(200);
    const body = (await res.json()) as { parsed: { items: unknown[] }; usage: { input: number } };
    expect(body.parsed.items).toHaveLength(1);
    expect(body.usage.input).toBe(1000);
    expect(model.calls[0].model).toBe('fake-haiku-new');
    expect((body as unknown as { model: string }).model).toBe('fake-haiku-new');
    expect(model.calls[0].output_config?.format?.type).toBe('json_schema');
    expect(String(model.calls[0].messages[0].content)).toContain('<message>\nam mancat ciorba de burta la pranz\n</message>');
    expect(budget.status(8, NOW).spentUsd).toBeCloseTo(costUsd('haiku', 1000, 200));
    expect(res.headers.get('Access-Control-Allow-Origin')).toBe('https://danielbutnar.github.io');
  });

  it('refuses without the family code, with a wrong one, or without a device id', async () => {
    const model = recordingModel(message(parsedJson));
    const handler = testHandler(model.call, () => NOW);
    expect((await handler(post('/v1/parse', { text: 'x' }, { Authorization: '' }), testEnv())).status).toBe(401);
    expect((await handler(post('/v1/parse', { text: 'x' }, { Authorization: `Bearer ${CODE.slice(0, -1)}0` }), testEnv())).status).toBe(401);
    expect((await handler(post('/v1/parse', { text: 'x' }, { 'X-Nouri-Device': '' }), testEnv())).status).toBe(400);
    expect(model.calls).toHaveLength(0);
  });

  it('refuses other web origins and allows local ports', async () => {
    const model = recordingModel(message(parsedJson));
    const handler = testHandler(model.call, () => NOW);
    expect((await handler(post('/v1/parse', { text: 'x' }, { Origin: 'https://evil.example' }), testEnv())).status).toBe(403);
    expect((await handler(post('/v1/parse', { text: 'ou' }, { Origin: 'http://localhost:8123' }), testEnv())).status).toBe(200);
  });

  it('stops at the cap without calling the model', async () => {
    const model = recordingModel(message(parsedJson));
    const res = await testHandler(model.call, () => NOW)(post('/v1/parse', { text: 'ou' }), testEnv(newBudget(), { MONTHLY_CAP_USD: '0.0001' }));
    expect(res.status).toBe(429);
    expect(await res.json()).toEqual({ error: 'monthly_cap' });
    expect(model.calls).toHaveLength(0);
  });

  it('refuses text that is too long instead of cutting it', async () => {
    const model = recordingModel(message(parsedJson));
    const res = await testHandler(model.call, () => NOW)(post('/v1/parse', { text: 'a'.repeat(1501) }), testEnv());
    expect(res.status).toBe(413);
    expect(model.calls).toHaveLength(0);
  });

  it('reports a refusal and a cut-off reply as errors, so the app shows its template', async () => {
    const refused = recordingModel(message('', { stop_reason: 'refusal' }));
    expect((await testHandler(refused.call, () => NOW)(post('/v1/reply', { text: 'x', facts: [] }), testEnv())).status).toBe(422);
    const cut = recordingModel(message('{"intent":', { stop_reason: 'max_tokens' }));
    expect((await testHandler(cut.call, () => NOW)(post('/v1/parse', { text: 'x' }), testEnv())).status).toBe(502);
  });

  it('never passes on items that break the schema (they are dropped, the app reads the message itself)', async () => {
    const bad = recordingModel(message(JSON.stringify({ intent: 'log_food', language: 'ro', items: [{ food: 'x', kcal: 300 }], symptoms: [] })));
    const res = await testHandler(bad.call, () => NOW)(post('/v1/parse', { text: 'x' }), testEnv());
    expect(res.status).toBe(200);
    const body = (await res.json()) as { parsed: { items: unknown; concerns: unknown[] }; partial: boolean };
    expect(body.partial).toBe(true);
    expect(body.parsed.items).toBeNull();
    expect(body.parsed.concerns).toEqual([]);
  });

  it('settles nothing for a failed call and maps upstream errors', async () => {
    const budget = newBudget();
    const err = new Anthropic.InternalServerError(500, undefined, 'boom', new Headers());
    const failing = recordingModel(err);
    const res = await testHandler(failing.call, () => NOW)(post('/v1/parse', { text: 'x' }), testEnv(budget));
    expect(res.status).toBe(502);
    expect(budget.status(8, NOW)).toMatchObject({ spentUsd: 0, reservedUsd: 0 });
  });

  it('refuses a new device id once the day\'s devices are used, so rotating ids does not help', async () => {
    const model = recordingModel(message(parsedJson));
    const handler = testHandler(model.call, () => NOW);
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
    const res1 = await testHandler(recordingModel(credit).call, () => NOW)(post('/v1/parse', { text: 'x' }), testEnv());
    expect(res1.status).toBe(503);
    expect(await res1.json()).toEqual({ error: 'upstream_limit' });

    const badModel = new Anthropic.BadRequestError(
      400,
      { type: 'error', error: { type: 'invalid_request_error', message: 'model: fake-nope not found' } },
      'model: fake-nope not found',
      new Headers(),
    );
    const budget = newBudget();
    const res2 = await testHandler(recordingModel(badModel).call, () => NOW)(post('/v1/parse', { text: 'x' }), testEnv(budget));
    expect(res2.status).toBe(502);
    expect(await res2.json()).toEqual({ error: 'upstream_request' });
    expect(budget.status(8, NOW).spentUsd).toBe(0);

    const lost = newBudget();
    const conn = new Anthropic.APIConnectionError({ message: 'socket hang up' });
    const res3 = await testHandler(recordingModel(conn).call, () => NOW)(post('/v1/parse', { text: 'x' }), testEnv(lost));
    expect(res3.status).toBe(502);
    expect(lost.status(8, NOW).spentUsd).toBeGreaterThan(0);
    expect(lost.status(8, NOW).reservedUsd).toBe(0);
  });

  // Review finding: chars x 2 under-counted text of 3-byte characters.
  it('reserves at least one token per UTF-8 byte of the prompt, plus the overhead', async () => {
    const wide = 'ă'.repeat(399); // 2 bytes each
    const cjk = '食'.repeat(399); // 3 bytes each
    const facts = Array.from({ length: 20 }, (_, i) => ({ code: `f${i}`, text: i % 2 ? wide : cjk }));
    const req = replyRequest('fake-haiku-new', 'haiku', '食'.repeat(1500), 'ro', facts);
    expect(promptTokenBound(req)).toBeGreaterThanOrEqual(promptBytes(req) + PROMPT_OVERHEAD_TOKENS);
    expect(promptBytes(req)).toBeGreaterThan(10 * 3 * 399 + 10 * 2 * 399);

    // The reservation the Worker makes is at least that bound.
    const budget = newBudget();
    let reserved = 0;
    const model = recordingModel(message('ok'));
    const peek = async (env: Parameters<typeof model.call>[0], r: Parameters<typeof model.call>[1]) => {
      reserved = budget.status(8, NOW).reservedUsd;
      return model.call(env, r);
    };
    await testHandler(peek, () => NOW)(post('/v1/reply', { text: '食'.repeat(1500), lang: 'ro', facts }), testEnv(budget));
    expect(reserved).toBeGreaterThanOrEqual(costUsd('haiku', promptBytes(req), 0));
  });

  it('words a reply from facts and the language, and never says whether numbers are hidden', async () => {
    const model = recordingModel(message('Am pus ciorba la prânz.'));
    const res = await testHandler(model.call, () => NOW)(
      post('/v1/reply', { text: 'am mancat ciorba', lang: 'ro', hideNumbers: true, facts: [{ code: 'logged', text: 'Ciorbă de burtă on lunch' }, { bad: 1 }] }),
      testEnv(),
    );
    expect(res.status).toBe(200);
    expect(((await res.json()) as { reply: string }).reply).toBe('Am pus ciorba la prânz.');
    const content = String(model.calls[0].messages[0].content);
    // Review finding 13: "numbers: hidden" told the provider an eating-screen gate was on.
    expect(content).not.toMatch(/numbers|hidden|shown/i);
    expect(content).toContain('Language: ro');
    expect(content).toContain('- [logged] Ciorbă de burtă on lunch');
    expect(content).not.toContain('bad');
    // Only the language and the facts are sent, never the text an older app put in the request.
    expect(content).not.toContain('am mancat');
    expect(content).not.toContain('<message>');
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

describe('model resolver (the repo names a family, never an id)', () => {
  const day = 24 * 3600 * 1000;
  const listed = [
    { id: 'fake-haiku-old', line: 'haiku', created_at: '2025-10-01T00:00:00Z' },
    { id: 'fake-sonnet-newest', line: 'sonnet', created_at: '2026-12-01T00:00:00Z' },
    { id: 'fake-haiku-new', line: 'haiku', created_at: '2026-11-01T00:00:00Z' },
    { id: 'fake-haiku-retiring', line: 'haiku', created_at: '2026-11-20T00:00:00Z', lifecycle: 'deprecated' },
    { id: 'fake-opus-x', line: 'opus', created_at: '2026-11-15T00:00:00Z' },
  ] as Partial<Anthropic.ModelInfo>[];

  it('chooses the newest active model in the family, by release date', async () => {
    const { lister } = fakeLister(listed);
    expect((await newestInFamily(lister, 'haiku')).id).toBe('fake-haiku-new');
    expect((await newestInFamily(lister, 'opus')).id).toBe('fake-opus-x');
  });

  it('never chooses a model released after the family price was checked, so the cap holds', async () => {
    const { lister } = fakeLister([
      { id: 'fake-haiku-priced', line: 'haiku', created_at: '2026-11-01T00:00:00Z' },
      { id: 'fake-haiku-unpriced', line: 'haiku', created_at: '2099-01-01T00:00:00Z' },
    ]);
    expect((await newestInFamily(lister, 'haiku')).id).toBe('fake-haiku-priced');
    const { lister: onlyNew } = fakeLister([{ id: 'fake-haiku-unpriced', line: 'haiku', created_at: '2099-01-01T00:00:00Z' }]);
    await expect(newestInFamily(onlyNew, 'haiku')).rejects.toThrow();
  });

  it('matches a family by the line field only, never by the id', async () => {
    const { lister } = fakeLister([
      { id: 'fake-sonnet-newest', line: 'sonnet', created_at: '2026-12-01T00:00:00Z' },
      { id: 'fake-haiku-lined', line: 'haiku', created_at: '2026-06-01T00:00:00Z' },
      { id: 'fake-haiku-lineless', created_at: '2026-12-03T00:00:00Z' },
      { id: 'fake-haiku-no-line', line: null, created_at: '2026-12-02T00:00:00Z' },
    ]);
    expect((await newestInFamily(lister, 'haiku')).id).toBe('fake-haiku-lined');
    await expect(newestInFamily(fakeLister([{ id: 'fake-haiku-x', line: null, created_at: '2026-12-02T00:00:00Z' }]).lister, 'haiku')).rejects.toThrow(/haiku/);
    await expect(newestInFamily(fakeLister([listed[1]]).lister, 'haiku')).rejects.toThrow(/haiku/);
  });

  it('caches the choice for a day, so a second request does not list again', async () => {
    let now = NOW;
    const resolve = createModelResolver(() => now);
    const { lister, counter } = fakeLister(listed);
    expect((await resolve(lister, 'haiku')).id).toBe('fake-haiku-new');
    now += day - 1;
    expect((await resolve(lister, 'haiku')).id).toBe('fake-haiku-new');
    expect(counter.listings).toBe(1);
    now += 2;
    await resolve(lister, 'haiku');
    expect(counter.listings).toBe(2);
  });

  it('does not cache a failed listing', async () => {
    const resolve = createModelResolver(() => NOW);
    await expect(resolve(fakeLister([], new Error('down')).lister, 'haiku')).rejects.toThrow('down');
    expect((await resolve(fakeLister(listed).lister, 'haiku')).id).toBe('fake-haiku-new');
  });

  it('answers 503 upstream_busy when the listing fails, without reserving or calling', async () => {
    const model = recordingModel(message(parsedJson));
    const budget = newBudget();
    const resolve = createModelResolver(() => NOW);
    const failing = fakeLister([], new Anthropic.APIConnectionError({ message: 'socket hang up' }));
    const handler = testHandler(model.call, () => NOW, (_env, family) => resolve(failing.lister, family).then((m) => m.id));
    const res = await handler(post('/v1/parse', { text: 'x' }), testEnv(budget));
    expect(res.status).toBe(503);
    expect(await res.json()).toEqual({ error: 'upstream_busy' });
    expect(model.calls).toHaveLength(0);
    expect(budget.status(8, NOW)).toMatchObject({ spentUsd: 0, reservedUsd: 0 });
  });

  it('calls the resolved model and returns it in the response', async () => {
    const model = recordingModel(message('Bine.'));
    const resolve = createModelResolver(() => NOW);
    const { lister, counter } = fakeLister(listed);
    const handler = testHandler(model.call, () => NOW, (_env, family) => resolve(lister, family).then((m) => m.id));
    const env = testEnv(newBudget(), { MODEL_REPLY: 'opus' });
    const res = await handler(post('/v1/reply', { text: 'x', facts: [] }), env);
    expect(res.status).toBe(200);
    expect(((await res.json()) as { model: string }).model).toBe('fake-opus-x');
    expect(model.calls[0].model).toBe('fake-opus-x');
    await handler(post('/v1/reply', { text: 'y', facts: [] }), env);
    expect(counter.listings).toBe(1);
  });
});

describe('pricing by family', () => {
  it('prices each family and refuses an unknown one', () => {
    expect(costUsd('haiku', 1_000_000, 1_000_000)).toBeCloseTo(0.6);
    expect(costUsd('sonnet', 1_000_000, 1_000_000)).toBeCloseTo(12);
    expect(costUsd('opus', 1_000_000, 1_000_000)).toBeCloseTo(24);
    expect(() => costUsd('gpt' as Family, 1, 1)).toThrow(/haiku, sonnet, opus/);
  });

  it('refuses a request when the configured family is unknown, before reserving or calling', async () => {
    const model = recordingModel(message(parsedJson));
    const budget = newBudget();
    const env: Env = testEnv(budget, { MODEL_PARSE: 'fake-haiku-new' });
    const res = await testHandler(model.call, () => NOW)(post('/v1/parse', { text: 'x' }), env);
    expect(res.status).toBe(500);
    const body = (await res.json()) as { error: string; detail: string };
    expect(body.error).toBe('model_family');
    expect(body.detail).toContain('MODEL_PARSE');
    expect(model.calls).toHaveLength(0);
    expect(budget.status(8, NOW).reservedUsd).toBe(0);
  });
});

// Review finding 12: an unset or wrong MONTHLY_CAP_USD compared as NaN, so the cap failed open.
describe('limits fail closed', () => {
  const bad: [keyof Env, string | undefined][] = [
    ['MONTHLY_CAP_USD', undefined],
    ['MONTHLY_CAP_USD', ''],
    ['MONTHLY_CAP_USD', 'eight'],
    ['MONTHLY_CAP_USD', '0'],
    ['MONTHLY_CAP_USD', '-5'],
    ['MONTHLY_CAP_USD', 'Infinity'],
    ['DEVICE_DAILY_CALLS', undefined],
    ['DEVICE_DAILY_CALLS', 'lots'],
    ['DEVICE_DAILY_CALLS', '0'],
    ['DEVICE_DAILY_CALLS', '2.5'],
    ['DAILY_DEVICES', undefined],
    ['DAILY_DEVICES', ' '],
    ['DAILY_DEVICES', '-1'],
    ['DAILY_DEVICES', 'NaN'],
  ];

  for (const [key, value] of bad) {
    it(`answers 500 cap_config when ${key} is ${JSON.stringify(value)}, before resolving, reserving or calling`, async () => {
      const model = recordingModel(message(parsedJson));
      const budget = newBudget();
      let resolved = 0;
      const handler = testHandler(model.call, () => NOW, async (_env, family) => (resolved++, `fake-${family}-new`));
      const env = testEnv(budget, { [key]: value } as Partial<Env>);
      for (const req of [post('/v1/parse', { text: 'ou' }), post('/v1/reply', { text: 'ou', facts: [] })]) {
        const res = await handler(req, env);
        expect(res.status).toBe(500);
        expect(await res.json()).toEqual({ error: 'cap_config' });
      }
      const status = await handler(new Request('https://nouri-ai.example.workers.dev/v1/status', { headers: { Authorization: `Bearer ${CODE}`, 'X-Nouri-Device': 'device-0001' } }), env);
      expect(status.status).toBe(500);
      expect(resolved).toBe(0);
      expect(model.calls).toHaveLength(0);
      expect(budget.status(8, NOW)).toMatchObject({ spentUsd: 0, reservedUsd: 0 });
    });
  }

  it('reads good limits', () => {
    expect(readLimits({ MONTHLY_CAP_USD: '8', DEVICE_DAILY_CALLS: '80', DAILY_DEVICES: '6' })).toEqual({ cap: 8, deviceCalls: 80, dailyDevices: 6 });
    expect(readLimits({ MONTHLY_CAP_USD: '0.5', DEVICE_DAILY_CALLS: '1', DAILY_DEVICES: '1' })).toEqual({ cap: 0.5, deviceCalls: 1, dailyDevices: 1 });
  });
});

// Review finding 15: thinking {type: 'disabled'} is a 400 on the current sonnet and opus models.
describe('parse output off its own schema', () => {
  // Review round 2: one bad item made the whole reply 502, and the app never
  // saw a level-3 concern the model raised.
  it('drops the items but keeps the red-flag concerns and symptoms', async () => {
    const bad = JSON.stringify({
      intent: 'log_food',
      language: 'en',
      items: [{ food: 'pills', food_en: 'pills', amount_words: '', count: 99, meal: 'whenever', when_words: '' }],
      symptoms: ['took all my pills', 7],
      concerns: [
        { rule: 'L3.overdose', words: 'took all my pills' },
        { rule: 'L9.made_up', words: 'x' },
      ],
    });
    const model = recordingModel(message(bad));
    const res = await testHandler(model.call, () => NOW)(post('/v1/parse', { text: 'took all my pills' }), testEnv());
    expect(res.status).toBe(200);
    const body = (await res.json()) as { parsed: Record<string, unknown>; partial: boolean };
    expect(body.partial).toBe(true);
    expect(body.parsed.items).toBeNull();
    expect(body.parsed.concerns).toEqual([{ rule: 'L3.overdose', words: 'took all my pills' }]);
    expect(body.parsed.symptoms).toEqual(['took all my pills']);
  });

  it('answers bad_output when the text is not JSON at all', async () => {
    const model = recordingModel(message('not json'));
    const res = await testHandler(model.call, () => NOW)(post('/v1/parse', { text: 'ou' }), testEnv());
    expect(res.status).toBe(502);
  });
});

describe('thinking by family', () => {
  it('turns thinking off only for haiku, and leaves it out for sonnet and opus', () => {
    for (const build of [
      (f: Family) => parseRequest('fake-model', f, 'ou', '13:00'),
      (f: Family) => replyRequest('fake-model', f, 'ou', 'ro', []),
    ]) {
      expect(build('haiku').thinking).toEqual({ type: 'disabled' });
      for (const f of ['sonnet', 'opus'] as Family[]) {
        const req = build(f);
        expect('thinking' in req).toBe(false);
        expect(req.output_config?.effort).toBe('low');
      }
    }
  });

  it('reserves the full max_tokens at the output price, which bounds thinking and text together', async () => {
    for (const family of ['haiku', 'sonnet', 'opus'] as Family[]) {
      const budget = newBudget();
      let reserved = 0;
      const model = recordingModel(message(parsedJson, { usage: { input_tokens: 10, output_tokens: 1024 } as Anthropic.Usage }));
      const peek = async (env: Parameters<typeof model.call>[0], r: Parameters<typeof model.call>[1]) => {
        reserved = budget.status(8, NOW).reservedUsd;
        return model.call(env, r);
      };
      const res = await testHandler(peek, () => NOW)(post('/v1/parse', { text: 'ou' }), testEnv(budget, { MODEL_PARSE: family }));
      expect(res.status).toBe(200);
      const req = model.calls[0];
      expect(reserved).toBeCloseTo(costUsd(family, promptTokenBound(req), req.max_tokens));
      expect(budget.status(8, NOW).spentUsd).toBeLessThanOrEqual(reserved);
    }
  });

  // Review round 2: the worst case is a reply that spends its whole output on
  // thinking and is cut off. It is answered 502 cut_off and settled at its
  // real cost, which stays within the reservation.
  it('settles a reply cut off after spending max_tokens on thinking within the reservation', async () => {
    for (const family of ['haiku', 'sonnet', 'opus'] as Family[]) {
      const budget = newBudget();
      let reserved = 0;
      let maxTokens = 0;
      const call: Parameters<typeof testHandler>[0] = async (_env, r) => {
        reserved = budget.status(8, NOW).reservedUsd;
        maxTokens = r.max_tokens;
        return message('', {
          content: [{ type: 'thinking', thinking: '...', signature: 'sig' } as Anthropic.ThinkingBlock],
          stop_reason: 'max_tokens',
          usage: { input_tokens: 900, output_tokens: r.max_tokens } as Anthropic.Usage,
        });
      };
      const res = await testHandler(call, () => NOW)(post('/v1/parse', { text: 'ou' }), testEnv(budget, { MODEL_PARSE: family }));
      expect(res.status).toBe(502);
      expect(((await res.json()) as { error: string }).error).toBe('cut_off');
      const spent = budget.status(8, NOW);
      expect(spent.reservedUsd).toBe(0);
      expect(spent.spentUsd).toBeCloseTo(costUsd(family, 900, maxTokens));
      expect(spent.spentUsd).toBeLessThanOrEqual(reserved);
    }
  });

  it('keeps the reply rule that every number must come from the facts', () => {
    expect(REPLY_SYSTEM).toContain('Every number you write must appear in the facts exactly');
    expect(REPLY_SYSTEM).not.toContain('numbers: hidden');
  });
});

// Review finding 16: short codes were accepted and wrong codes were never slowed.
describe('family codes', () => {
  it('needs codes of at least 32 characters, from the request and the configuration', async () => {
    expect(MIN_CODE_CHARS).toBe(32);
    const model = recordingModel(message(parsedJson));
    const handler = testHandler(model.call, () => NOW);
    const short = 'abcdef0123456789abcdef012345678'; // 31
    const env = testEnv(newBudget(), { FAMILY_CODES: short });
    expect((await handler(post('/v1/parse', { text: 'ou' }, { Authorization: `Bearer ${short}` }), env)).status).toBe(401);
    expect((await handler(post('/v1/parse', { text: 'ou' }), testEnv())).status).toBe(200);
    expect(model.calls).toHaveLength(1);
  });

  // Review round 3: every request with any code reached the Durable Object,
  // so anyone who knew the address could use up its free-plan quota.
  it('refuses a missing, short or malformed code without touching the Durable Object', async () => {
    const model = recordingModel(message(parsedJson));
    const handler = testHandler(model.call, () => NOW);
    const { ns, counter } = countingBudget();
    const env = testEnv(newBudget(), { BUDGET: ns });
    const bad = [
      { Authorization: '' },
      { Authorization: 'Bearer ' },
      { Authorization: CODE }, // no "Bearer "
      { Authorization: `Bearer ${CODE.slice(0, MIN_CODE_CHARS - 1)}` },
      { Authorization: `Bearer ${'é'.repeat(32)}` },
      { Authorization: `Bearer ${CODE.slice(0, 16)} ${CODE.slice(16)}x` },
      { Authorization: `Bearer ${'a'.repeat(MAX_CODE_CHARS + 1)}` },
    ];
    for (let i = 0; i < 50; i++) {
      for (const h of bad) {
        const res = await handler(post('/v1/parse', { text: 'ou' }, { ...h, 'CF-Connecting-IP': '203.0.113.20' }), env);
        expect(res.status).toBe(401);
        expect(await res.json()).toEqual({ error: 'family_code' });
      }
    }
    const status = new Request('https://nouri-ai.example.workers.dev/v1/status', { headers: { 'X-Nouri-Device': 'device-0001' } });
    expect((await handler(status, env)).status).toBe(401);
    expect(counter.touches).toBe(0);
    expect(model.calls).toHaveLength(0);

    // A well-formed but wrong code does reach it, for the back-off.
    const wrong = await handler(post('/v1/parse', { text: 'ou' }, { Authorization: `Bearer ${'0'.repeat(32)}` }), env);
    expect(wrong.status).toBe(401);
    expect(counter.touches).toBeGreaterThan(0);
    // And so does a right one.
    expect((await handler(post('/v1/parse', { text: 'ou' }), env)).status).toBe(200);

    expect(wellFormedCode(CODE)).toBe(true);
    expect(wellFormedCode('A-b_c+d/e='.padEnd(32, 'x'))).toBe(true);
    expect(wellFormedCode(CODE.slice(1))).toBe(false);
    expect(wellFormedCode(`${CODE}!`)).toBe(false);
  });

  it('makes one address wait after repeated wrong codes, longer each time, and a right code clears it', async () => {
    let now = NOW;
    const model = recordingModel(message(parsedJson));
    const handler = testHandler(model.call, () => now);
    const env = testEnv();
    let guess = 0;
    const wrong = (ip = '203.0.113.7') =>
      post('/v1/parse', { text: 'ou' }, { Authorization: `Bearer ${String(guess++).padStart(32, '0')}`, 'CF-Connecting-IP': ip });
    // A phone that has not sent a right code before.
    const newPhone = (ip = '203.0.113.7') =>
      post('/v1/parse', { text: 'ou' }, { 'CF-Connecting-IP': ip, 'X-Nouri-Device': 'device-new-1' });

    for (let i = 0; i < AUTH_FREE_FAILS; i++) expect((await handler(wrong(), env)).status).toBe(401);
    // Now held back: a right code from a new phone waits, without a reservation or a call.
    const held = await handler(newPhone(), env);
    expect(held.status).toBe(429);
    expect(await held.json()).toEqual({ error: 'auth_backoff' });
    expect((await handler(wrong(), env)).status).toBe(429);
    expect(model.calls).toHaveLength(0);
    // Another address is not affected.
    expect((await handler(post('/v1/parse', { text: 'ou' }, { 'CF-Connecting-IP': '198.51.100.1', 'X-Nouri-Device': 'device-other' }), env)).status).toBe(200);

    // After the first wait one more wrong code doubles it.
    now += AUTH_BASE_WAIT_MS;
    expect((await handler(wrong(), env)).status).toBe(401);
    now += AUTH_BASE_WAIT_MS;
    expect((await handler(newPhone(), env)).status).toBe(429);
    now += AUTH_BASE_WAIT_MS;
    expect((await handler(newPhone(), env)).status).toBe(200);
    // The right code cleared the count: the next wrong code is free again.
    expect((await handler(wrong(), env)).status).toBe(401);
    expect((await handler(newPhone(), env)).status).toBe(200);
  });

  // Review round 2: the gate and the record were two calls, so a parallel
  // burst all passed the gate before any failure was recorded.
  it('counts a parallel burst of wrong codes one by one', async () => {
    const model = recordingModel(message(parsedJson));
    const handler = testHandler(model.call, () => NOW);
    const env = testEnv();
    const statuses = await Promise.all(
      Array.from({ length: 200 }, (_, i) =>
        handler(
          post('/v1/parse', { text: 'ou' }, { Authorization: `Bearer ${String(i).padStart(32, '7')}`, 'CF-Connecting-IP': '1.2.3.4' }),
          env,
        ).then((r) => r.status),
      ),
    );
    expect(statuses.filter((s) => s === 401)).toHaveLength(AUTH_FREE_FAILS);
    expect(statuses.filter((s) => s === 429)).toHaveLength(200 - AUTH_FREE_FAILS);
  });

  // Review round 2: a household shares one address; an old code on one phone
  // or a guesser on the same network must not lock the family's phones out.
  it('lets a phone that used a right code before through while its address waits, and keeps the count', async () => {
    const model = recordingModel(message(parsedJson));
    const handler = testHandler(model.call, () => NOW);
    const env = testEnv();
    const ip = '203.0.113.9';
    const family = () => post('/v1/parse', { text: 'ou' }, { 'CF-Connecting-IP': ip, 'X-Nouri-Device': 'device-family' });
    expect((await handler(family(), env)).status).toBe(200);
    for (let i = 0; i < AUTH_FREE_FAILS + 2; i++) {
      await handler(post('/v1/parse', { text: 'ou' }, { Authorization: `Bearer ${String(i).padStart(32, '5')}`, 'CF-Connecting-IP': ip }), env);
    }
    expect((await handler(family(), env)).status).toBe(200);
    // The guesser still waits: the family's call did not clear the count.
    const guess = post('/v1/parse', { text: 'ou' }, { Authorization: `Bearer ${'9'.repeat(32)}`, 'CF-Connecting-IP': ip });
    expect((await handler(guess, env)).status).toBe(429);
  });

  it('counts the same old code sent again once', async () => {
    const model = recordingModel(message(parsedJson));
    const handler = testHandler(model.call, () => NOW);
    const env = testEnv();
    const stale = () => post('/v1/parse', { text: 'ou' }, { Authorization: `Bearer ${'1'.repeat(32)}`, 'CF-Connecting-IP': '203.0.113.5' });
    for (let i = 0; i < 20; i++) expect((await handler(stale(), env)).status).toBe(401);
    const newPhone = post('/v1/parse', { text: 'ou' }, { 'CF-Connecting-IP': '203.0.113.5', 'X-Nouri-Device': 'device-new-2' });
    expect((await handler(newPhone, env)).status).toBe(200);
  });

  it('counts an IPv6 address by its /64, so rotating inside it does not reset the wait', async () => {
    expect(authKey('2001:db8:1:2:aaaa::1')).toBe('2001:db8:1:2::/64');
    expect(authKey('2001:0db8:0001:0002:ffff:1:2:3')).toBe('2001:db8:1:2::/64');
    expect(authKey('2001:db8::1')).toBe('2001:db8:0:0::/64');
    expect(authKey('203.0.113.7')).toBe('203.0.113.7');
    const model = recordingModel(message(parsedJson));
    const handler = testHandler(model.call, () => NOW);
    const env = testEnv();
    for (let i = 0; i < AUTH_FREE_FAILS; i++) {
      const r = post('/v1/parse', { text: 'ou' }, { Authorization: `Bearer ${String(i).padStart(32, '3')}`, 'CF-Connecting-IP': `2001:db8:1:2::${i + 1}` });
      expect((await handler(r, env)).status).toBe(401);
    }
    const next = post('/v1/parse', { text: 'ou' }, { Authorization: `Bearer ${'4'.repeat(32)}`, 'CF-Connecting-IP': '2001:db8:1:2:9::9' });
    expect((await handler(next, env)).status).toBe(429);
  });

  it('never waits longer than the maximum, and forgets old failures', () => {
    const b = newBudget();
    for (let i = 0; i < 40; i++) b.authFailed('ip', NOW);
    expect(b.authGate('ip', NOW + AUTH_MAX_WAIT_MS - 1).blocked).toBe(true);
    expect(b.authGate('ip', NOW + AUTH_MAX_WAIT_MS).blocked).toBe(false);
    expect(b.authGate('ip', NOW + 25 * 3600 * 1000)).toEqual({ blocked: false, failures: 0 });
  });
});

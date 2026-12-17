// Test doubles: a SqlStorage over node:sqlite, a Durable Object namespace
// that hands out one Budget, and a fake model.
import { DatabaseSync } from 'node:sqlite';
import type Anthropic from '@anthropic-ai/sdk';
import { Budget } from '../src/budget';
import { type CallModel, type Env, type ResolveModel, makeHandler } from '../src/index';

/** Family codes as made by `openssl rand -hex 16` (32 characters). */
export const CODE = '0123456789abcdef0123456789abcdef';
export const SECOND_CODE = 'fedcba9876543210fedcba9876543210';

export function fakeSql(): SqlStorage {
  const db = new DatabaseSync(':memory:');
  return {
    exec(query: string, ...bindings: unknown[]) {
      const stmt = db.prepare(query);
      const isRead = /^\s*SELECT/i.test(query);
      const rows = isRead ? (stmt.all(...(bindings as never[])) as Record<string, unknown>[]) : (stmt.run(...(bindings as never[])), []);
      return {
        toArray: () => rows,
        one: () => {
          if (rows.length !== 1) throw new Error(`expected one row, got ${rows.length}`);
          return rows[0];
        },
      };
    },
  } as unknown as SqlStorage;
}

export function newBudget(): Budget {
  const ctx = { storage: { sql: fakeSql() } } as unknown as DurableObjectState;
  return new Budget(ctx, {});
}

export function testEnv(budget = newBudget(), over: Partial<Env> = {}): Env {
  return {
    ANTHROPIC_API_KEY: 'sk-test',
    FAMILY_CODES: `${CODE}, ${SECOND_CODE}`,
    MODEL_PARSE: 'haiku',
    MODEL_REPLY: 'haiku',
    MONTHLY_CAP_USD: '8',
    DEVICE_DAILY_CALLS: '80',
    DAILY_DEVICES: '6',
    ALLOWED_ORIGINS: 'https://danielbutnar.github.io,http://localhost',
    BUDGET: { idFromName: () => 'id', get: () => budget } as unknown as DurableObjectNamespace<Budget>,
    ...over,
  };
}

/**
 * A Durable Object namespace that counts every touch of the Budget: each
 * get() and each method call on the stub.
 */
export function countingBudget(budget = newBudget()) {
  const counter = { touches: 0 };
  const stub = new Proxy(budget, {
    get(target, prop, receiver) {
      const value = Reflect.get(target, prop, receiver);
      if (typeof value !== 'function') return value;
      return (...args: unknown[]) => {
        counter.touches++;
        return (value as (...a: unknown[]) => unknown).apply(target, args);
      };
    },
  });
  const ns = {
    idFromName: () => 'id',
    get: () => {
      counter.touches++;
      return stub;
    },
  } as unknown as DurableObjectNamespace<Budget>;
  return { ns, counter };
}

export function message(text: string, over: Partial<Anthropic.Message> = {}): Anthropic.Message {
  return {
    id: 'msg_test',
    type: 'message',
    role: 'assistant',
    model: 'fake-haiku-new',
    content: [{ type: 'text', text, citations: null } as Anthropic.TextBlock],
    stop_reason: 'end_turn',
    stop_sequence: null,
    usage: { input_tokens: 1000, output_tokens: 200 } as Anthropic.Usage,
    ...over,
  } as Anthropic.Message;
}

export function recordingModel(response: Anthropic.Message | Error) {
  const calls: Anthropic.MessageCreateParamsNonStreaming[] = [];
  const call: CallModel = async (_env, req) => {
    calls.push(req);
    if (response instanceof Error) throw response;
    return response;
  };
  return { call, calls };
}

export function post(path: string, body: unknown, headers: Record<string, string> = {}): Request {
  return new Request(`https://nouri-ai.example.workers.dev${path}`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${CODE}`,
      'X-Nouri-Device': 'device-0001',
      Origin: 'https://danielbutnar.github.io',
      'Content-Type': 'application/json',
      ...headers,
    },
    body: JSON.stringify(body),
  });
}

/** Resolves a family to a fake id without the network ("haiku" -> "fake-haiku-new"). */
export const fakeResolve: ResolveModel = async (_env, family) => `fake-${family}-new`;

/** The Worker's handler with a fake model and a fake resolver. */
export function testHandler(call: CallModel, clock: () => number, resolve: ResolveModel = fakeResolve) {
  return makeHandler(call, clock, resolve);
}

/** A fake Models API: lists [models] (or throws [fail]) and counts the listings. */
export function fakeLister(models: Partial<Anthropic.ModelInfo>[], fail?: Error) {
  const counter = { listings: 0 };
  const lister = {
    models: {
      list(_params?: Anthropic.ModelListParams): AsyncIterable<Anthropic.ModelInfo> {
        counter.listings++;
        return (async function* () {
          if (fail) throw fail;
          for (const m of models) yield { lifecycle: 'active', ...m } as Anthropic.ModelInfo;
        })();
      },
    },
  };
  return { lister, counter };
}

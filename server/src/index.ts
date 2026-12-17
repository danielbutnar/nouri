// Nouri's AI helper (0005): the only place the Anthropic API key lives. The
// web app calls this Worker; the Worker checks the family code, reserves the
// call's worst-case cost against the monthly cap, calls Claude, settles the
// real cost and returns structured data. It stores and logs no message
// content: only sums and counts (budget.ts).
//
// Red flags are not checked here: the app's rule engine checks the person's
// words before anything is sent, and checks the model's symptom list after
// (the model may raise a level, never lower it).
import Anthropic from '@anthropic-ai/sdk';
import { Budget } from './budget';
import { createModelResolver } from './models';
import { type Family, costUsd, isFamily, unknownFamily, worstCaseUsd } from './pricing';
import {
  type Fact,
  MAX_TEXT_CHARS,
  PARSE_MAX_TOKENS,
  REPLY_MAX_TOKENS,
  parseRequest,
  promptTokenBound,
  replyRequest,
  validateParsed,
} from './tasks';

export { Budget };

export interface Env {
  ANTHROPIC_API_KEY: string;
  /** Comma-separated family codes (a secret). Each phone sends one. */
  FAMILY_CODES: string;
  /** Model family for parsing ("haiku", "sonnet" or "opus"); the newest model of it is used (models.ts). */
  MODEL_PARSE: string;
  /** Model family for replies. */
  MODEL_REPLY: string;
  /** Hard monthly cap in US dollars for this Worker. Keep it below the Console limit. */
  MONTHLY_CAP_USD: string;
  DEVICE_DAILY_CALLS: string;
  /** How many different device ids may call in one day (bounds a leaked code that rotates ids). */
  DAILY_DEVICES?: string;
  /** Comma-separated origins allowed to call (exact, or "http://localhost" for any local port). */
  ALLOWED_ORIGINS: string;
  BUDGET: DurableObjectNamespace<Budget>;
}

/** What a model call needs; tests replace it so no network is used. */
export type CallModel = (env: Env, req: Anthropic.MessageCreateParamsNonStreaming) => Promise<Anthropic.Message>;

export const callAnthropic: CallModel = (env, req) =>
  new Anthropic({ apiKey: env.ANTHROPIC_API_KEY, maxRetries: 1, timeout: 30_000 }).messages.create(req);

/** The model id to call for a family; tests replace it so no network is used. */
export type ResolveModel = (env: Env, family: Family) => Promise<string>;

// One cache per isolate: the Models API is asked at most once a day per family.
const resolveCached = createModelResolver();
export const resolveAnthropic: ResolveModel = async (env, family) =>
  (await resolveCached(new Anthropic({ apiKey: env.ANTHROPIC_API_KEY, maxRetries: 1, timeout: 10_000 }), family)).id;

export function makeHandler(
  callModel: CallModel,
  clock: () => number = () => Date.now(),
  resolveModel: ResolveModel = resolveAnthropic,
) {
  return async function fetch(request: Request, env: Env): Promise<Response> {
    const origin = request.headers.get('Origin') ?? '';
    const cors = corsHeaders(origin, env.ALLOWED_ORIGINS);
    if (request.method === 'OPTIONS') return new Response(null, { status: cors ? 204 : 403, headers: cors ?? {} });
    const reply = (status: number, body: unknown) =>
      new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json', ...(cors ?? {}) } });
    if (origin && !cors) return reply(403, { error: 'origin' });

    const url = new URL(request.url);
    if (!authorised(request, env.FAMILY_CODES)) return reply(401, { error: 'family_code' });
    const device = (request.headers.get('X-Nouri-Device') ?? '').slice(0, 64);
    if (!/^[A-Za-z0-9-]{8,64}$/.test(device)) return reply(400, { error: 'device' });

    const cap = Number(env.MONTHLY_CAP_USD);
    const deviceCalls = limit(env.DEVICE_DAILY_CALLS, 80);
    const dailyDevices = limit(env.DAILY_DEVICES, 6);
    const budget = env.BUDGET.get(env.BUDGET.idFromName('family'));

    if (request.method === 'GET' && url.pathname === '/v1/status') {
      const s = await budget.status(cap, clock());
      // The app only needs to know whether the helper can answer. Models are the configured families.
      const configured = isFamily(env.MODEL_PARSE) && isFamily(env.MODEL_REPLY);
      return reply(200, {
        available: configured && s.spentUsd + s.reservedUsd < cap,
        models: { parse: env.MODEL_PARSE, reply: env.MODEL_REPLY },
      });
    }
    if (request.method !== 'POST') return reply(404, { error: 'not_found' });

    let body: Record<string, unknown>;
    try {
      body = (await request.json()) as Record<string, unknown>;
    } catch {
      return reply(400, { error: 'json' });
    }
    const text = typeof body.text === 'string' ? body.text.trim() : '';
    if (!text) return reply(400, { error: 'text' });
    if (text.length > MAX_TEXT_CHARS) return reply(413, { error: 'too_long' });

    const isParse = url.pathname === '/v1/parse';
    if (!isParse && url.pathname !== '/v1/reply') return reply(404, { error: 'not_found' });

    // The configuration names a family; anything else is refused before any call or reservation.
    const setting = isParse ? 'MODEL_PARSE' : 'MODEL_REPLY';
    const family = isParse ? env.MODEL_PARSE : env.MODEL_REPLY;
    if (!isFamily(family)) return reply(500, { error: 'model_family', detail: unknownFamily(setting, family).message });

    // The newest model of the family (cached a day). No listing, no call: there is no fallback id.
    let modelId: string;
    try {
      modelId = await resolveModel(env, family);
    } catch {
      return reply(503, { error: 'upstream_busy' });
    }

    let req: Anthropic.MessageCreateParamsNonStreaming;
    let maxOut: number;
    if (isParse) {
      const localTime = typeof body.localTime === 'string' ? body.localTime.slice(0, 40) : '';
      req = parseRequest(modelId, text, localTime);
      maxOut = PARSE_MAX_TOKENS;
    } else {
      const lang = body.lang === 'ro' ? 'ro' : 'en';
      const facts = Array.isArray(body.facts) ? (body.facts as unknown[]).filter(isFact).slice(0, 20) : [];
      req = replyRequest(modelId, text, lang, body.hideNumbers === true, facts);
      maxOut = REPLY_MAX_TOKENS;
    }

    // An upper bound on the prompt's tokens (tasks.ts), and the full output allowance, at the family's price.
    const worst = worstCaseUsd(family, promptTokenBound(req), maxOut);
    const r = await budget.reserve(device, worst, cap, deviceCalls, dailyDevices, clock());
    if (!r.ok) return reply(429, { error: r.reason });

    let message: Anthropic.Message;
    try {
      message = await callModel(env, req);
    } catch (e) {
      // An error answer from the API (4xx/5xx) is not billed. When the
      // connection failed or timed out we cannot know whether the call ran,
      // so it is charged at the worst case: unknowns only make the guard
      // stricter. Anything else (a bug before sending) is charged in full too.
      const answered = e instanceof Anthropic.APIError && typeof e.status === 'number';
      await budget.settle(r.id!, answered ? 0 : worst, clock());
      if (e instanceof Anthropic.RateLimitError) return reply(503, { error: 'upstream_busy' });
      // Anthropic answers 400 both for an empty credit balance or spend
      // limit and for a bad request (wrong model id, rejected schema); only
      // the first is a limit.
      if (e instanceof Anthropic.APIError && e.status === 400) {
        return isSpendLimit(e) ? reply(503, { error: 'upstream_limit' }) : reply(502, { error: 'upstream_request' });
      }
      return reply(502, { error: 'upstream' });
    }
    const usage = { input: message.usage.input_tokens, output: message.usage.output_tokens };
    const cost = costUsd(family, usage.input, usage.output);
    await budget.settle(r.id!, cost, clock());

    if (message.stop_reason === 'refusal') return reply(422, { error: 'refused', usage });
    if (message.stop_reason === 'max_tokens') return reply(502, { error: 'cut_off', usage });
    const out = message.content
      .filter((b): b is Anthropic.TextBlock => b.type === 'text')
      .map((b) => b.text)
      .join('');

    if (url.pathname === '/v1/parse') {
      try {
        return reply(200, { parsed: validateParsed(JSON.parse(out)), model: req.model, usage });
      } catch {
        return reply(502, { error: 'bad_output', usage });
      }
    }
    return reply(200, { reply: out.trim().slice(0, 600), model: req.model, usage });
  };
}

/** A setting that must be a positive number; [fallback] when it is missing or wrong. */
function limit(value: string | undefined, fallback: number): number {
  const n = Number(value);
  return Number.isFinite(n) && n > 0 ? n : fallback;
}

/** An Anthropic 400 that says the account is out of credit or at its spend limit. */
export function isSpendLimit(e: InstanceType<typeof Anthropic.APIError>): boolean {
  return /credit balance|spend(ing)? limit|usage limit/i.test(e.message);
}

function isFact(f: unknown): f is Fact {
  const x = f as Fact;
  return !!x && typeof x.code === 'string' && typeof x.text === 'string' && x.code.length < 60 && x.text.length < 400;
}

function authorised(request: Request, codes: string): boolean {
  const header = request.headers.get('Authorization') ?? '';
  const given = header.startsWith('Bearer ') ? header.slice(7).trim() : '';
  if (given.length < 12) return false;
  return codes
    .split(',')
    .map((c) => c.trim())
    .filter((c) => c.length >= 12)
    .some((c) => timingSafeEqual(c, given));
}

function timingSafeEqual(a: string, b: string): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}

export function corsHeaders(origin: string, allowed: string): Record<string, string> | null {
  if (!origin) return {};
  const ok = allowed
    .split(',')
    .map((o) => o.trim())
    .some((o) => o === origin || (o === 'http://localhost' && /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin)));
  if (!ok) return null;
  return {
    'Access-Control-Allow-Origin': origin,
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Authorization, Content-Type, X-Nouri-Device',
    'Access-Control-Max-Age': '86400',
    Vary: 'Origin',
  };
}

export default { fetch: makeHandler(callAnthropic) } satisfies ExportedHandler<Env>;

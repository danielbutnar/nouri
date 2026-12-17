// Nouri's AI helper (0005): the only place the Anthropic API key lives. The
// web app calls this Worker; the Worker checks the family code, reserves the
// call's worst-case cost against the monthly cap, calls Claude, settles the
// real cost and returns structured data. It stores and logs no message
// content. What it keeps (budget.ts): the monthly spend, open reservations
// (minutes), per-device call counts by day (3 days), each phone's device id
// with its last use (90 days) and, for a well-formed but wrong family code,
// the address (IPv4, or the IPv6 /64) with a hash of that code (24 hours
// after its last wrong code). A missing or malformed code is refused before
// anything is stored.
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
  salvageFlags,
  validateParsed,
} from './tasks';

export { Budget };

export interface Env {
  ANTHROPIC_API_KEY: string;
  /** Comma-separated family codes (a secret), each at least MIN_CODE_CHARS long. Each phone sends one. */
  FAMILY_CODES: string;
  /** Model family for parsing ("haiku", "sonnet" or "opus"); the newest model of it is used (models.ts). */
  MODEL_PARSE: string;
  /** Model family for replies. */
  MODEL_REPLY: string;
  /** Hard monthly cap in US dollars for this Worker. Keep it below the Console limit. Missing or wrong: 500 cap_config. */
  MONTHLY_CAP_USD: string;
  /** Calls one device id may make in a day (a positive whole number). */
  DEVICE_DAILY_CALLS: string;
  /** How many different device ids may call in one day (bounds a leaked code that rotates ids). */
  DAILY_DEVICES: string;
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

    // A missing or malformed code is refused here, before the Durable Object
    // is touched, so a stranger who knows the address cannot use up its
    // free-plan quota or make it store anything.
    const given = bearer(request);
    if (!wellFormedCode(given)) return reply(401, { error: 'family_code' });

    // Repeated wrong codes from one address are slowed down, in one Durable
    // Object call per request (budget.ts, authCheck). While an address waits,
    // a right code still passes from a phone that used it before.
    const budget = env.BUDGET.get(env.BUDGET.idFromName('family'));
    const now = clock();
    const device = (request.headers.get('X-Nouri-Device') ?? '').slice(0, 64);
    const deviceOk = /^[A-Za-z0-9-]{8,64}$/.test(device);
    const codeOk = authorised(given, env.FAMILY_CODES);
    const auth = await budget.authCheck(
      authKey(request.headers.get('CF-Connecting-IP') ?? 'unknown'),
      deviceOk ? device : '',
      codeOk,
      codeOk ? '' : codeHash(given),
      now,
    );
    if (auth === 'backoff') return reply(429, { error: 'auth_backoff' });
    if (auth === 'wrong') return reply(401, { error: 'family_code' });
    if (!deviceOk) return reply(400, { error: 'device' });

    // Every limit must be set and make sense; otherwise nothing is resolved,
    // reserved or called (a missing cap must never mean no cap).
    const limits = readLimits(env);
    if (!limits) return reply(500, { error: 'cap_config' });
    const { cap, deviceCalls, dailyDevices } = limits;

    if (request.method === 'GET' && url.pathname === '/v1/status') {
      const s = await budget.status(cap, now);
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
      req = parseRequest(modelId, family, text, localTime);
      maxOut = PARSE_MAX_TOKENS;
    } else {
      const lang = body.lang === 'ro' ? 'ro' : 'en';
      const facts = Array.isArray(body.facts) ? (body.facts as unknown[]).filter(isFact).slice(0, 20) : [];
      // body.hideNumbers is accepted from older apps but never forwarded, and
      // body.text is not passed on either: the model gets only the language
      // and the facts (tasks.ts, replyRequest).
      req = replyRequest(modelId, family, text, lang, facts);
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
      let raw: unknown;
      try {
        raw = JSON.parse(out);
      } catch {
        return reply(502, { error: 'bad_output', usage });
      }
      try {
        return reply(200, { parsed: validateParsed(raw), model: req.model, usage });
      } catch {
        // Off its own schema (review round 2): the items are dropped (null, so
        // the app's own reader reads the message), but the red-flag concerns
        // and symptoms the model raised still reach the app, which may only
        // raise a level with them.
        const flags = salvageFlags(raw);
        return reply(200, {
          parsed: { intent: 'other', language: 'mixed', items: null, ...flags },
          partial: true,
          model: req.model,
          usage,
        });
      }
    }
    return reply(200, { reply: out.trim().slice(0, 600), model: req.model, usage });
  };
}

export interface Limits {
  cap: number;
  deviceCalls: number;
  dailyDevices: number;
}

/**
 * The spending limits, or null when any is missing or wrong: the monthly cap
 * must be a positive dollar amount, the two counts positive whole numbers.
 * There are no defaults here; wrangler.toml sets all three.
 */
export function readLimits(env: Pick<Env, 'MONTHLY_CAP_USD' | 'DEVICE_DAILY_CALLS' | 'DAILY_DEVICES'>): Limits | null {
  const num = (v: unknown) => (typeof v === 'string' && v.trim() !== '' ? Number(v) : NaN);
  const cap = num(env.MONTHLY_CAP_USD);
  const deviceCalls = num(env.DEVICE_DAILY_CALLS);
  const dailyDevices = num(env.DAILY_DEVICES);
  if (!Number.isFinite(cap) || cap <= 0) return null;
  for (const n of [deviceCalls, dailyDevices]) if (!Number.isInteger(n) || n <= 0) return null;
  return { cap, deviceCalls, dailyDevices };
}

/** An Anthropic 400 that says the account is out of credit or at its spend limit. */
export function isSpendLimit(e: InstanceType<typeof Anthropic.APIError>): boolean {
  return /credit balance|spend(ing)? limit|usage limit/i.test(e.message);
}

function isFact(f: unknown): f is Fact {
  const x = f as Fact;
  return !!x && typeof x.code === 'string' && typeof x.text === 'string' && x.code.length < 60 && x.text.length < 400;
}

/** Shortest family code accepted (openssl rand -hex 16 gives 32 characters). A shorter configured code never matches. */
export const MIN_CODE_CHARS = 32;

/** Longest family code accepted; anything longer is malformed. */
export const MAX_CODE_CHARS = 256;

/** The code after "Bearer ", or "". */
function bearer(request: Request): string {
  const header = request.headers.get('Authorization') ?? '';
  return header.startsWith('Bearer ') ? header.slice(7).trim() : '';
}

/**
 * Whether [given] could be a family code at all: MIN_CODE_CHARS to
 * MAX_CODE_CHARS characters of hex, base64 or base64url. Only such a code
 * reaches the Durable Object; anything else is a plain 401.
 */
export function wellFormedCode(given: string): boolean {
  return given.length >= MIN_CODE_CHARS && given.length <= MAX_CODE_CHARS && /^[A-Za-z0-9+/=_-]+$/.test(given);
}

function authorised(given: string, codes: string): boolean {
  if (!wellFormedCode(given)) return false;
  return (codes ?? '')
    .split(',')
    .map((c) => c.trim())
    .filter((c) => c.length >= MIN_CODE_CHARS)
    .some((c) => timingSafeEqual(c, given));
}

/**
 * The address a back-off counts against: an IPv4 address as it is, an IPv6
 * address by its /64 network (one home or phone gets a whole /64, so
 * rotating inside it must not reset the count).
 */
export function authKey(ip: string): string {
  const addr = ip.trim().toLowerCase().slice(0, 64);
  if (!addr.includes(':')) return addr;
  const [head, tail] = addr.split('::', 2);
  const left = head ? head.split(':') : [];
  const right = tail === undefined ? [] : tail ? tail.split(':') : [];
  const missing = tail === undefined ? 0 : Math.max(0, 8 - left.length - right.length);
  const groups = [...left, ...Array(missing).fill('0'), ...right];
  return `${groups
    .slice(0, 4)
    .map((g) => (g.replace(/^0+/, '') || '0'))
    .join(':')}::/64`;
}

/** A short hash of a wrong code (FNV-1a), so the same old code sent again counts once. Never stored in clear. */
export function codeHash(code: string): string {
  let h = 0x811c9dc5;
  for (let i = 0; i < code.length; i++) {
    h ^= code.charCodeAt(i);
    h = Math.imul(h, 0x01000193) >>> 0;
  }
  return h.toString(16);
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

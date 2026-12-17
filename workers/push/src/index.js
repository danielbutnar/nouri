// nouri-push: the Cloudflare Worker that sends reminder pushes to the web
// app on the iPhone (0005 audit answer B, 0009, 0012 "Delivery"). Design:
// docs/design/push-worker.md.
//
// Routes (all POST, JSON, Authorization: Bearer <Firebase ID token>):
//   /push/subscribe    {subscription, settings}  this browser starts receiving reminders
//   /push/settings     {settings}                the reminder settings changed (or the app opened)
//   /push/skip         {date, slot}              a slot answered, the day counted, or "Not today"
//   /push/unsubscribe  {endpoint} | {everything: true}
// scheduled(): every minute, sends what is due (sender.js).
//
// Configuration (wrangler.toml [vars] and secrets; none committed):
//   PROJECT_ID             Firebase project id (token audience)
//   ALLOWED_ORIGINS        comma-separated origins allowed by CORS
//   VAPID_PUBLIC_KEY       base64url P-256 public key (public)
//   VAPID_SUBJECT          mailto: or https: contact for push services
//   VAPID_PRIVATE_KEY      secret: base64url 32-byte private key
//   PSEUDONYM_SALT         secret: at least 16 chars; changing it orphans all data
//   ALLOW_EMULATOR_TOKENS  "true" only in development, honoured only for demo- projects
//   MAX_SENDS_PER_TICK     optional, default 10
//   DB                     the D1 binding
import { AuthError, CertCache, pseudonym, verifyIdToken } from './auth.js';
import { daysBetween, localTime } from './schedule.js';
import { runTick } from './sender.js';
import { D1Store } from './store.js';
import { InputError, defaultSettings, parseSettings, parseSkip, parseSubscription } from './validate.js';
import { importVapidKeys } from './webpush.js';

const MAX_BODY = 8 * 1024;

class HttpError extends Error {
  constructor(status, reason) {
    super(reason);
    this.status = status;
  }
}

function corsHeaders(request, env) {
  const origin = request.headers.get('Origin');
  const allowed = (env.ALLOWED_ORIGINS ?? '').split(',').map((o) => o.trim()).filter(Boolean);
  if (!origin || !allowed.includes(origin)) return {};
  return {
    'Access-Control-Allow-Origin': origin,
    'Access-Control-Allow-Methods': 'POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Authorization, Content-Type',
    'Access-Control-Max-Age': '86400',
    Vary: 'Origin',
  };
}

function json(status, body, extra = {}) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json', 'Cache-Control': 'no-store', ...extra },
  });
}

async function readJson(request) {
  const type = request.headers.get('Content-Type') ?? '';
  if (!type.startsWith('application/json')) throw new HttpError(415, 'expected application/json');
  const declared = Number(request.headers.get('Content-Length') ?? 0);
  if (declared > MAX_BODY) throw new HttpError(413, 'body too large');
  const text = await request.text();
  if (text.length > MAX_BODY) throw new HttpError(413, 'body too large');
  try {
    return JSON.parse(text);
  } catch {
    throw new HttpError(400, 'body is not JSON');
  }
}

const isObject = (v) => v !== null && typeof v === 'object' && !Array.isArray(v);

/**
 * Builds the Worker. [deps] is for tests: {storeFor(env), certs, now(), fetchFn}.
 */
export function createWorker(deps = {}) {
  const certs = deps.certs ?? new CertCache();
  const now = deps.now ?? (() => Date.now());
  const storeFor = deps.storeFor ?? ((env) => new D1Store(env.DB));
  let vapidCache = null;

  async function vapidFor(env) {
    const id = `${env.VAPID_PUBLIC_KEY}|${env.VAPID_PRIVATE_KEY}`;
    if (vapidCache?.id !== id) vapidCache = { id, keys: await importVapidKeys(env.VAPID_PUBLIC_KEY, env.VAPID_PRIVATE_KEY) };
    return vapidCache.keys;
  }

  async function caller(request, env, nowMs) {
    const header = request.headers.get('Authorization') ?? '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : null;
    if (!env.PROJECT_ID) throw new HttpError(500, 'not configured');
    const uid = await verifyIdToken(token, {
      projectId: env.PROJECT_ID,
      certs,
      nowMs,
      allowEmulator: env.ALLOW_EMULATOR_TOKENS === 'true',
    });
    return pseudonym(uid, env.PSEUDONYM_SALT);
  }

  async function route(path, body, pid, store, nowMs, env) {
    if (!isObject(body)) throw new InputError('body must be an object');
    switch (path) {
      case '/push/subscribe': {
        for (const k of Object.keys(body)) if (!['subscription', 'settings'].includes(k)) throw new InputError(`${k} is not allowed`);
        const hosts = env.PUSH_HOSTS ? env.PUSH_HOSTS.split(',').map((h) => h.trim()) : undefined;
        const sub = parseSubscription(body.subscription, hosts);
        const existing = await store.getPerson(pid);
        const settings = body.settings !== undefined ? parseSettings(body.settings) : existing?.settings;
        if (!settings) throw new InputError('settings are needed with the first subscription');
        const since = localTime(nowMs, settings.timeZone).date;
        const previous = await store.ownerOf(sub.endpoint);
        await store.putPerson({ pid, settings, since, nowMs });
        await store.addSubscription(pid, sub, nowMs);
        // The same browser now signed in as this person: the device moves to
        // them, and someone left with no device has nothing kept (as unsubscribe).
        if (previous && previous !== pid && (await store.countSubscriptions(previous)) === 0) {
          await store.deletePerson(previous);
        }
        return { ok: true };
      }
      case '/push/settings': {
        for (const k of Object.keys(body)) if (k !== 'settings') throw new InputError(`${k} is not allowed`);
        const person = await store.getPerson(pid);
        if (!person) throw new HttpError(404, 'not subscribed');
        await store.putPerson({ pid, settings: parseSettings(body.settings), since: person.since, nowMs });
        return { ok: true };
      }
      case '/push/skip': {
        const skip = parseSkip(body);
        const person = await store.getPerson(pid);
        if (!person) throw new HttpError(404, 'not subscribed');
        // Only today, or a day either side (time zones, a late tap): a skip
        // is about now, never a log of the past.
        const today = localTime(nowMs, person.settings.timeZone).date;
        if (Math.abs(daysBetween(today, skip.date)) > 1) throw new InputError('skip.date must be within a day of today');
        await store.addSkip(pid, skip.date, skip.slot);
        if (skip.slot !== 'all') {
          // A meal slot logged or a counted day means a log on that date,
          // which ends a silence (the win-back ladder counts from it). One
          // statement, so a settings update arriving meanwhile is not undone.
          await store.noteLog(pid, skip.date, nowMs);
        } else {
          await store.touch(pid, nowMs);
        }
        return { ok: true };
      }
      case '/push/unsubscribe': {
        if (body.everything === true && Object.keys(body).length === 1) {
          await store.deletePerson(pid);
          return { ok: true, deleted: 'everything' };
        }
        for (const k of Object.keys(body)) if (k !== 'endpoint') throw new InputError(`${k} is not allowed`);
        if (typeof body.endpoint !== 'string') throw new InputError('endpoint or everything: true is needed');
        await store.removeSubscription(pid, body.endpoint);
        // Without a device nothing can be sent, so nothing is kept, except the log of what was already sent
        // (pseudonym, date, prompt key), which ages out with everyone's after KEEP_DAYS: off and on again the same
        // day (the app does it itself for a safety hold) must not reset the 0012 daily budget and weekly ceiling
        // (review round 2). `{everything: true}` (account deletion, "Delete all my data") removes the log too.
        if ((await store.countSubscriptions(pid)) === 0) {
          await store.deletePerson(pid, { keepSent: true });
          return { ok: true, deleted: 'everything' };
        }
        return { ok: true, deleted: 'subscription' };
      }
    }
    throw new HttpError(404, 'not found');
  }

  return {
    async fetch(request, env) {
      const cors = corsHeaders(request, env);
      const url = new URL(request.url);
      if (!url.pathname.startsWith('/push/')) return json(404, { error: 'not found' }, cors);
      if (request.method === 'OPTIONS') return new Response(null, { status: 204, headers: cors });
      if (request.method !== 'POST') return json(405, { error: 'POST only' }, { ...cors, Allow: 'POST, OPTIONS' });
      try {
        const nowMs = now();
        const pid = await caller(request, env, nowMs);
        const body = await readJson(request);
        const result = await route(url.pathname, body, pid, storeFor(env), nowMs, env);
        return json(200, result, cors);
      } catch (e) {
        if (e instanceof AuthError) return json(401, { error: 'unauthenticated' }, cors);
        if (e instanceof InputError) return json(400, { error: e.message }, cors);
        if (e instanceof HttpError) return json(e.status, { error: e.message }, cors);
        console.error('push worker error', e?.name);
        return json(500, { error: 'internal' }, cors);
      }
    },

    async scheduled(controller, env, ctx) {
      const nowMs = controller?.scheduledTime ?? now();
      const work = runTick({
        store: storeFor(env),
        nowMs,
        vapid: await vapidFor(env),
        subject: env.VAPID_SUBJECT,
        fetchFn: deps.fetchFn ?? ((u, init) => fetch(u, init)),
        maxSends: Number(env.MAX_SENDS_PER_TICK ?? 10),
      }).then((summary) => {
        console.log('push tick', JSON.stringify(summary));
        return summary;
      });
      ctx?.waitUntil?.(work);
      return work;
    },
  };
}

export default createWorker();

// Test helpers: Firebase-like token signing with a throwaway certificate,
// subscriber key pairs, a fake push service and a node:sqlite stand-in for
// the D1 binding.
import { execFileSync } from 'node:child_process';
import { createSign } from 'node:crypto';
import { mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { DatabaseSync } from 'node:sqlite';
import { fileURLToPath } from 'node:url';

import { CertCache } from '../src/auth.js';
import { b64url, fromB64url, fromUtf8, utf8 } from '../src/bytes.js';
import { decrypt, importEcdhPair } from '../src/webpush.js';

export const PROJECT = 'demo-nouri';
export const here = path.dirname(fileURLToPath(import.meta.url));

/** A throwaway RSA key and self-signed certificate, made with openssl. */
export function makeCert() {
  const dir = mkdtempSync(path.join(tmpdir(), 'nouri-push-'));
  try {
    execFileSync(
      'openssl',
      ['req', '-x509', '-newkey', 'rsa:2048', '-nodes', '-keyout', 'k.pem', '-out', 'c.pem', '-subj', '/CN=test', '-days', '2'],
      { cwd: dir, stdio: 'ignore' },
    );
    return { key: readFileSync(path.join(dir, 'k.pem'), 'utf8'), cert: readFileSync(path.join(dir, 'c.pem'), 'utf8') };
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

const enc = (obj) => b64url(utf8(JSON.stringify(obj)));

/** Signs [claims] RS256 with [key] under [kid], as Firebase Auth does. */
export function signToken(claims, { key, kid = 'kid1', header = {} }) {
  const head = enc({ alg: 'RS256', kid, typ: 'JWT', ...header });
  const body = enc(claims);
  const signer = createSign('RSA-SHA256');
  signer.update(`${head}.${body}`);
  return `${head}.${body}.${b64url(signer.sign(key))}`;
}

/** Claims of a valid ID token for [uid] at [nowMs]. */
export function claimsFor(uid, nowMs, project = PROJECT) {
  const now = Math.floor(nowMs / 1000);
  return {
    iss: `https://securetoken.google.com/${project}`,
    aud: project,
    auth_time: now - 600,
    user_id: uid,
    sub: uid,
    iat: now - 60,
    exp: now + 3540,
    firebase: { sign_in_provider: 'password' },
  };
}

/** A CertCache serving [pems] ({kid: pem}) and counting fetches. */
export function certCacheFor(pems, { maxAge = 3600 } = {}) {
  const cache = new CertCache({
    fetchFn: async () => {
      cache.fetches = (cache.fetches ?? 0) + 1;
      return new Response(JSON.stringify(pems), { headers: { 'cache-control': `public, max-age=${maxAge}` } });
    },
  });
  return cache;
}

/** A browser's push subscription: its key pair, auth secret and JSON. */
export async function makeSubscriber(endpoint = 'https://fcm.googleapis.com/fcm/send/abc123') {
  const pair = await crypto.subtle.generateKey({ name: 'ECDH', namedCurve: 'P-256' }, true, ['deriveBits']);
  const publicKey = new Uint8Array(await crypto.subtle.exportKey('raw', pair.publicKey));
  const auth = crypto.getRandomValues(new Uint8Array(16));
  return {
    uaKeys: { publicKey, privateKey: pair.privateKey },
    auth,
    json: { endpoint, keys: { p256dh: b64url(publicKey), auth: b64url(auth) } },
  };
}

/** A fresh VAPID key pair as the Worker's configuration holds it. */
export async function makeVapidConfig() {
  const pair = await crypto.subtle.generateKey({ name: 'ECDSA', namedCurve: 'P-256' }, true, ['sign', 'verify']);
  const pub = new Uint8Array(await crypto.subtle.exportKey('raw', pair.publicKey));
  const jwk = await crypto.subtle.exportKey('jwk', pair.privateKey);
  return { publicKey: b64url(pub), privateKey: jwk.d, verifyKey: pair.publicKey };
}

/**
 * A fake push service: records each POST, decrypts it with the matching
 * subscriber's keys, and answers with [statusFor(endpoint)] (default 201).
 */
export function fakePushService(subscribers, statusFor = () => 201) {
  const received = [];
  const fetchFn = async (url, init) => {
    const sub = subscribers.find((s) => s.json.endpoint === url);
    const body = new Uint8Array(init.body);
    let payload = null;
    if (sub) payload = JSON.parse(fromUtf8(await decrypt(body, { uaKeys: sub.uaKeys, auth: sub.auth })));
    const status = statusFor(url);
    received.push({ url, headers: init.headers, payload, status });
    return new Response(null, { status });
  };
  return { fetchFn, received };
}

/** Verifies a `vapid t=..., k=...` header; returns the JWT claims. */
export async function verifyVapid(header, verifyKey) {
  const m = /^vapid t=([^,]+), k=(.+)$/.exec(header);
  if (!m) throw new Error('not a vapid header');
  const [h, c, s] = m[1].split('.');
  const ok = await crypto.subtle.verify(
    { name: 'ECDSA', hash: 'SHA-256' },
    verifyKey,
    fromB64url(s),
    utf8(`${h}.${c}`),
  );
  if (!ok) throw new Error('vapid signature does not verify');
  return { header: JSON.parse(fromUtf8(fromB64url(h))), claims: JSON.parse(fromUtf8(fromB64url(c))), k: m[2] };
}

/** The subset of the D1 binding the Worker uses, over node:sqlite. */
export function sqliteD1() {
  const db = new DatabaseSync(':memory:');
  db.exec(readFileSync(path.join(here, '..', 'schema.sql'), 'utf8'));
  const statement = (sql, args = []) => ({
    sql,
    args,
    bind: (...a) => statement(sql, a),
    async run() {
      const r = db.prepare(sql).run(...args);
      return { success: true, meta: { changes: Number(r.changes) } };
    },
    async all() {
      return { success: true, results: db.prepare(sql).all(...args) };
    },
    async first() {
      return db.prepare(sql).get(...args) ?? null;
    },
  });
  return {
    raw: db,
    prepare: (sql) => statement(sql),
    async batch(stmts) {
      db.exec('BEGIN');
      try {
        const out = [];
        for (const s of stmts) out.push(await s.run());
        db.exec('COMMIT');
        return out;
      } catch (e) {
        db.exec('ROLLBACK');
        throw e;
      }
    },
  };
}

export { importEcdhPair };

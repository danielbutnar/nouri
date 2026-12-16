// Who is calling: the app sends the person's Firebase ID token, and the
// Worker checks it the way Firebase documents for third-party libraries
// (firebase.google.com/docs/auth/admin/verify-id-tokens, opened 2026-12-16):
// header alg RS256 with a kid from Google's securetoken certificates;
// exp in the future, iat and auth_time in the past, aud = the project id,
// iss = https://securetoken.google.com/<project id>, sub a non-empty uid.
//
// The uid itself is never stored: [pseudonym] turns it into a salted
// HMAC, so the Worker's database cannot be joined to Firebase by uid
// without the secret salt (0012 "a salted id").
import { b64url, fromB64url, fromUtf8, utf8 } from './bytes.js';

export const CERTS_URL = 'https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com';

/** Clock skew allowed for iat and auth_time, in seconds. */
export const SKEW_SECONDS = 60;

export class AuthError extends Error {
  constructor(reason) {
    super(reason);
    this.name = 'AuthError';
  }
}

// --- a minimal DER reader, enough to take the public key out of an X.509 certificate.

function readTlv(bytes, at) {
  const tag = bytes[at];
  let len = bytes[at + 1];
  let head = 2;
  if (len & 0x80) {
    const n = len & 0x7f;
    if (n < 1 || n > 4) throw new Error('bad DER length');
    len = 0;
    for (let i = 0; i < n; i++) len = len * 256 + bytes[at + 2 + i];
    head = 2 + n;
  }
  const end = at + head + len;
  if (end > bytes.length) throw new Error('DER past the end');
  return { tag, start: at, contentStart: at + head, end };
}

function children(bytes, tlv) {
  const out = [];
  for (let at = tlv.contentStart; at < tlv.end; ) {
    const child = readTlv(bytes, at);
    out.push(child);
    at = child.end;
  }
  return out;
}

/** The DER SubjectPublicKeyInfo of a PEM X.509 certificate. */
export function spkiFromPem(pem) {
  const body = pem.replace(/-----(BEGIN|END) CERTIFICATE-----/g, '').replace(/\s+/g, '');
  const der = fromB64url(body);
  const cert = readTlv(der, 0);
  const [tbs] = children(der, cert);
  const fields = children(der, tbs);
  // tbsCertificate: [0] version (optional), serial, signature, issuer,
  // validity, subject, subjectPublicKeyInfo, ...
  const offset = fields[0].tag === 0xa0 ? 1 : 0;
  const spki = fields[offset + 5];
  if (!spki || spki.tag !== 0x30) throw new Error('no SubjectPublicKeyInfo');
  return der.slice(spki.start, spki.end);
}

/**
 * Google's signing certificates, cached for as long as their Cache-Control
 * max-age says. [fetchFn] and [now] are injectable for tests.
 */
export class CertCache {
  constructor({ fetchFn = (u) => fetch(u), url = CERTS_URL } = {}) {
    this.fetchFn = fetchFn;
    this.url = url;
    this.keys = null;
    this.expiresAt = 0;
  }

  async key(kid, nowMs) {
    if (!this.keys || nowMs >= this.expiresAt || !this.keys.has(kid)) {
      // A kid we do not know may be a freshly rotated key: refetch, but at
      // most once a minute so a stream of bad tokens cannot hammer Google.
      if (!this.keys || nowMs >= this.expiresAt || nowMs - (this.fetchedAt ?? 0) > 60_000) await this.refresh(nowMs);
    }
    return this.keys?.get(kid) ?? null;
  }

  async refresh(nowMs) {
    const res = await this.fetchFn(this.url);
    if (!res.ok) throw new AuthError('certificates unavailable');
    const pems = await res.json();
    const keys = new Map();
    for (const [kid, pem] of Object.entries(pems)) {
      keys.set(
        kid,
        await crypto.subtle.importKey(
          'spki',
          spkiFromPem(pem),
          { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
          false,
          ['verify'],
        ),
      );
    }
    const maxAge = /max-age=(\d+)/.exec(res.headers.get('cache-control') ?? '')?.[1];
    this.keys = keys;
    this.fetchedAt = nowMs;
    this.expiresAt = nowMs + Math.min(Number(maxAge ?? 3600), 24 * 3600) * 1000;
  }
}

function decodePart(part) {
  try {
    return JSON.parse(fromUtf8(fromB64url(part)));
  } catch {
    throw new AuthError('malformed token');
  }
}

/**
 * Checks [token] and returns its uid. [projectId] is the Firebase project.
 * [allowEmulator] accepts the Auth emulator's unsigned tokens (alg "none");
 * it is honoured only for "demo-" projects, so a production deploy cannot
 * be opened by a mistaken flag.
 */
export async function verifyIdToken(token, { projectId, certs, nowMs, allowEmulator = false }) {
  if (typeof token !== 'string' || token.length > 4096) throw new AuthError('no token');
  const parts = token.split('.');
  if (parts.length !== 3) throw new AuthError('malformed token');
  const header = decodePart(parts[0]);
  const claims = decodePart(parts[1]);
  const emulator = allowEmulator && projectId.startsWith('demo-');
  if (header.alg === 'none') {
    if (!emulator) throw new AuthError('unsigned token');
  } else {
    if (header.alg !== 'RS256') throw new AuthError('wrong algorithm');
    if (typeof header.kid !== 'string') throw new AuthError('no key id');
    const key = await certs.key(header.kid, nowMs);
    if (!key) throw new AuthError('unknown key id');
    let signature;
    try {
      signature = fromB64url(parts[2]);
    } catch {
      throw new AuthError('malformed token');
    }
    const ok = await crypto.subtle.verify('RSASSA-PKCS1-v1_5', key, signature, utf8(`${parts[0]}.${parts[1]}`));
    if (!ok) throw new AuthError('bad signature');
  }
  const now = Math.floor(nowMs / 1000);
  if (claims.aud !== projectId) throw new AuthError('wrong audience');
  if (claims.iss !== `https://securetoken.google.com/${projectId}`) throw new AuthError('wrong issuer');
  if (typeof claims.exp !== 'number' || claims.exp <= now) throw new AuthError('expired');
  if (typeof claims.iat !== 'number' || claims.iat > now + SKEW_SECONDS) throw new AuthError('issued in the future');
  if (typeof claims.auth_time !== 'number' || claims.auth_time > now + SKEW_SECONDS) {
    throw new AuthError('authenticated in the future');
  }
  if (typeof claims.sub !== 'string' || claims.sub.length === 0 || claims.sub.length > 128) {
    throw new AuthError('no subject');
  }
  return claims.sub;
}

/** The salted pseudonymous id stored instead of the uid. */
export async function pseudonym(uid, salt) {
  if (typeof salt !== 'string' || salt.length < 16) throw new Error('PSEUDONYM_SALT missing or shorter than 16 chars');
  const key = await crypto.subtle.importKey('raw', utf8(salt), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return b64url(await crypto.subtle.sign('HMAC', key, utf8(`nouri-push:${uid}`)));
}

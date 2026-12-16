// Web Push for the reminder sender: message encryption (RFC 8291, the
// "aes128gcm" content coding of RFC 8188) and VAPID (RFC 8292, an ES256 JWT).
// WebCrypto only, so the same code runs in Cloudflare Workers and Node 22.
import { b64url, concat, fromB64url, utf8 } from './bytes.js';

const subtle = globalThis.crypto.subtle;
const P256 = { name: 'ECDH', namedCurve: 'P-256' };

/** Record size written into the aes128gcm header; one record per message. */
export const RECORD_SIZE = 4096;

/**
 * The largest plaintext one message can carry: a push service must accept
 * 4096 bytes of body (RFC 8291 section 4), and the body is the 86-byte
 * header, the plaintext, a 1-byte delimiter and the 16-byte tag.
 */
export const MAX_PLAINTEXT = 4096 - 86 - 1 - 16;

async function hmac(key, data) {
  const k = await subtle.importKey('raw', key, { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return new Uint8Array(await subtle.sign('HMAC', k, data));
}

// HKDF (RFC 5869) written out with HMAC, so the intermediate values can be
// compared with RFC 8291's appendix.
async function hkdfExtract(salt, ikm) {
  return hmac(salt, ikm);
}

async function hkdfExpand(prk, info, length) {
  const t = await hmac(prk, concat(info, new Uint8Array([1])));
  return t.slice(0, length);
}

function jwkFor(publicKey, privateKey) {
  if (publicKey.length !== 65 || publicKey[0] !== 4) throw new TypeError('P-256 public key must be 65 bytes, 0x04...');
  return {
    kty: 'EC',
    crv: 'P-256',
    x: b64url(publicKey.subarray(1, 33)),
    y: b64url(publicKey.subarray(33, 65)),
    ...(privateKey ? { d: b64url(privateKey) } : {}),
  };
}

/** Imports a P-256 key pair given as raw bytes (public 65, private 32). */
export async function importEcdhPair(publicKey, privateKey) {
  return {
    publicKey,
    privateKey: await subtle.importKey('jwk', jwkFor(publicKey, privateKey), P256, false, ['deriveBits']),
  };
}

async function newEcdhPair() {
  const pair = await subtle.generateKey(P256, true, ['deriveBits']);
  return { publicKey: new Uint8Array(await subtle.exportKey('raw', pair.publicKey)), privateKey: pair.privateKey };
}

async function ecdh(privateKey, peerPublic) {
  const peer = await subtle.importKey('raw', peerPublic, P256, false, []);
  return new Uint8Array(await subtle.deriveBits({ name: 'ECDH', public: peer }, privateKey, 256));
}

// RFC 8291 section 3.3/3.4: the key and nonce for one message.
async function deriveKeys({ secret, authSecret, uaPublic, asPublic, salt }) {
  const keyInfo = concat(utf8('WebPush: info\0'), uaPublic, asPublic);
  const prkKey = await hkdfExtract(authSecret, secret);
  const ikm = await hkdfExpand(prkKey, keyInfo, 32);
  const prk = await hkdfExtract(salt, ikm);
  const cek = await hkdfExpand(prk, utf8('Content-Encoding: aes128gcm\0'), 16);
  const nonce = await hkdfExpand(prk, utf8('Content-Encoding: nonce\0'), 12);
  return { prkKey, ikm, prk, cek, nonce };
}

/**
 * Encrypts [plaintext] (bytes) for a push subscription whose keys are
 * [p256dh] (65 bytes) and [auth] (16 bytes). [salt] and [asKeys] are for
 * tests only (RFC 8291 appendix); a real message gets fresh ones.
 */
export async function encrypt(plaintext, { p256dh, auth }, { salt, asKeys } = {}) {
  if (!(p256dh instanceof Uint8Array) || p256dh.length !== 65 || p256dh[0] !== 4) {
    throw new TypeError('p256dh must be a 65-byte uncompressed P-256 point');
  }
  if (!(auth instanceof Uint8Array) || auth.length !== 16) throw new TypeError('auth must be 16 bytes');
  if (plaintext.length > MAX_PLAINTEXT) throw new RangeError('payload too large for one push message');
  const as = asKeys ?? (await newEcdhPair());
  const msgSalt = salt ?? globalThis.crypto.getRandomValues(new Uint8Array(16));
  const secret = await ecdh(as.privateKey, p256dh);
  const { cek, nonce } = await deriveKeys({
    secret,
    authSecret: auth,
    uaPublic: p256dh,
    asPublic: as.publicKey,
    salt: msgSalt,
  });
  const key = await subtle.importKey('raw', cek, 'AES-GCM', false, ['encrypt']);
  // One record, so the padding delimiter is 0x02 ("last record"), no padding.
  const record = concat(plaintext, new Uint8Array([2]));
  const ciphertext = new Uint8Array(await subtle.encrypt({ name: 'AES-GCM', iv: nonce, tagLength: 128 }, key, record));
  const header = new Uint8Array(16 + 4 + 1 + 65);
  header.set(msgSalt, 0);
  new DataView(header.buffer).setUint32(16, RECORD_SIZE);
  header[20] = 65;
  header.set(as.publicKey, 21);
  return concat(header, ciphertext);
}

/**
 * What the browser does with a message: decrypts [body] with the
 * subscriber's key pair and auth secret. The Worker never needs this; it is
 * here so tests check [encrypt] against an independent reading of RFC 8291.
 */
export async function decrypt(body, { uaKeys, auth }) {
  const salt = body.subarray(0, 16);
  const rs = new DataView(body.buffer, body.byteOffset).getUint32(16);
  const idlen = body[20];
  const asPublic = body.subarray(21, 21 + idlen);
  const ciphertext = body.subarray(21 + idlen);
  if (rs < 18 || ciphertext.length > rs) throw new Error('bad record size');
  const secret = await ecdh(uaKeys.privateKey, asPublic);
  const { cek, nonce } = await deriveKeys({
    secret,
    authSecret: auth,
    uaPublic: uaKeys.publicKey,
    asPublic,
    salt,
  });
  const key = await subtle.importKey('raw', cek, 'AES-GCM', false, ['decrypt']);
  const record = new Uint8Array(await subtle.decrypt({ name: 'AES-GCM', iv: nonce, tagLength: 128 }, key, ciphertext));
  let end = record.length - 1;
  while (end >= 0 && record[end] === 0) end--;
  if (end < 0 || record[end] !== 2) throw new Error('bad padding delimiter');
  return record.slice(0, end);
}

/** Internal steps of the key derivation, exposed for the RFC 8291 vector test. */
export async function deriveForTest(args) {
  return deriveKeys(args);
}

/**
 * The VAPID key pair from the Worker's configuration: [publicKey] is the
 * base64url 65-byte point (a public value, the same one the app passes to
 * pushManager.subscribe), [privateKey] the base64url 32-byte scalar (a
 * secret, set with `wrangler secret put VAPID_PRIVATE_KEY`).
 */
export async function importVapidKeys(publicKey, privateKey) {
  const pub = fromB64url(publicKey);
  const priv = fromB64url(privateKey);
  if (priv.length !== 32) throw new TypeError('VAPID private key must be 32 bytes');
  const signingKey = await subtle.importKey(
    'jwk',
    jwkFor(pub, priv),
    { name: 'ECDSA', namedCurve: 'P-256' },
    false,
    ['sign'],
  );
  return { publicKey: pub, publicKeyText: b64url(pub), signingKey };
}

/**
 * The Authorization header value for a push to [endpoint] (RFC 8292
 * section 3): `vapid t=<ES256 JWT>, k=<public key>`. The JWT's audience is
 * the push service's origin; [subject] is a mailto: or https: contact the
 * push service can reach; it expires after [ttlSeconds] (at most 24 hours).
 */
export async function vapidAuthorization(endpoint, vapid, { subject, nowSeconds, ttlSeconds = 12 * 3600 }) {
  if (!/^(mailto:|https:)/.test(subject ?? '')) throw new TypeError('VAPID subject must be a mailto: or https: URI');
  if (ttlSeconds > 24 * 3600) throw new RangeError('VAPID JWT may live at most 24 hours');
  const header = b64url(utf8(JSON.stringify({ typ: 'JWT', alg: 'ES256' })));
  const claims = b64url(
    utf8(JSON.stringify({ aud: new URL(endpoint).origin, exp: nowSeconds + ttlSeconds, sub: subject })),
  );
  const input = utf8(`${header}.${claims}`);
  // WebCrypto returns ECDSA signatures as r || s (64 bytes), which is what
  // JWS ES256 uses (RFC 7518 section 3.4).
  const signature = new Uint8Array(await subtle.sign({ name: 'ECDSA', hash: 'SHA-256' }, vapid.signingKey, input));
  return `vapid t=${header}.${claims}.${b64url(signature)}, k=${vapid.publicKeyText}`;
}

import assert from 'node:assert/strict';
import { test } from 'node:test';

import { b64url, fromB64url, fromUtf8, utf8 } from '../src/bytes.js';
import {
  MAX_PLAINTEXT,
  decrypt,
  deriveForTest,
  encrypt,
  importEcdhPair,
  importVapidKeys,
  vapidAuthorization,
} from '../src/webpush.js';
import { makeSubscriber, makeVapidConfig, verifyVapid } from './helpers.js';

// RFC 8291 Appendix A. The RFC page could not be opened from this session
// (rfc-editor.org is outside its network); the values were written down from
// the RFC and are self-proving: the AES-GCM tag of the message only
// verifies if every key, the salt and the ciphertext are right.
const A = {
  plaintext: 'When I grow up, I want to be a watermelon',
  asPublic: 'BP4z9KsN6nGRTbVYI_c7VJSPQTBtkgcy27mlmlMoZIIgDll6e3vCYLocInmYWAmS6TlzAC8wEqKK6PBru3jl7A8',
  asPrivate: 'yfWPiYE-n46HLnH0KqZOF1fJJU3MYrct3AELtAQ-oRw',
  uaPublic: 'BCVxsr7N_eNgVRqvHtD0zTZsEc6-VV-JvLexhqUzORcxaOzi6-AYWXvTBHm4bjyPjs7Vd8pZGH6SRpkNtoIAiw4',
  uaPrivate: 'q1dXpw3UpT5VOmu_cf_v6ih07Aems3njxI-JWgLcM94',
  sharedSecret: 'kyrL1jIIOHEzg3sM2ZWRHDRB62YACZhhSlknJ672kSs',
  authSecret: 'BTBZMqHH6r4Tts7J_aSIgg',
  salt: 'DGv6ra1nlYgDCS1FRnbzlw',
  prkKey: 'Snr3JMxaHVDXHWJn5wdC52WjpCtd2EIEGBykDcZW32k',
  ikm: 'S4lYMb_L0FxCeq0WhDx813KgSYqU26kOyzWUdsXYyrg',
  prk: '09_eUZGrsvxChDCGRCdkLiDXrReGOEVeSCdCcPBSJSc',
  cek: 'oIhVW04MRdy2XN9CiKLxTg',
  nonce: '4h_95klXJ5E_qnoN',
  message:
    'DGv6ra1nlYgDCS1FRnbzlwAAEABBBP4z9KsN6nGRTbVYI_c7VJSPQTBtkgcy27mlmlMoZIIgDll6e3vCYLocInmYWAmS6TlzAC8wEqKK6PBru3jl7A_yl95bQpu6cVPTpK4Mqgkf1CXztLVBSt2Ks3oZwbuwXPXLWyouBWLVWGNWQexSgSxsj_Qulcy4a-fN',
};

test('RFC 8291 appendix A: intermediate keys', async () => {
  const d = await deriveForTest({
    secret: fromB64url(A.sharedSecret),
    authSecret: fromB64url(A.authSecret),
    uaPublic: fromB64url(A.uaPublic),
    asPublic: fromB64url(A.asPublic),
    salt: fromB64url(A.salt),
  });
  assert.equal(b64url(d.prkKey), A.prkKey);
  assert.equal(b64url(d.ikm), A.ikm);
  assert.equal(b64url(d.prk), A.prk);
  assert.equal(b64url(d.cek), A.cek);
  assert.equal(b64url(d.nonce), A.nonce);
});

test('RFC 8291 appendix A: encrypt gives the exact message', async () => {
  const asKeys = await importEcdhPair(fromB64url(A.asPublic), fromB64url(A.asPrivate));
  const out = await encrypt(
    utf8(A.plaintext),
    { p256dh: fromB64url(A.uaPublic), auth: fromB64url(A.authSecret) },
    { salt: fromB64url(A.salt), asKeys },
  );
  assert.equal(b64url(out), A.message);
});

test('RFC 8291 appendix A: the subscriber decrypts the message', async () => {
  const uaKeys = await importEcdhPair(fromB64url(A.uaPublic), fromB64url(A.uaPrivate));
  const plain = await decrypt(fromB64url(A.message), { uaKeys, auth: fromB64url(A.authSecret) });
  assert.equal(fromUtf8(plain), A.plaintext);
});

test('round trip with a freshly generated subscriber', async () => {
  const sub = await makeSubscriber();
  const text = JSON.stringify({ title: 'Nouri', body: '10-second check-in?' });
  const body = await encrypt(utf8(text), { p256dh: sub.uaKeys.publicKey, auth: sub.auth });
  // Header: salt 16, rs 4 (4096), idlen 1 (65), a fresh sender key 65.
  assert.equal(new DataView(body.buffer).getUint32(16), 4096);
  assert.equal(body[20], 65);
  assert.equal(body[21], 4);
  assert.equal(body.length, 86 + text.length + 1 + 16);
  assert.equal(fromUtf8(await decrypt(body, { uaKeys: sub.uaKeys, auth: sub.auth })), text);
});

test('every message uses a new salt and sender key', async () => {
  const sub = await makeSubscriber();
  const a = await encrypt(utf8('x'), { p256dh: sub.uaKeys.publicKey, auth: sub.auth });
  const b = await encrypt(utf8('x'), { p256dh: sub.uaKeys.publicKey, auth: sub.auth });
  assert.notDeepEqual(a.subarray(0, 16), b.subarray(0, 16));
  assert.notDeepEqual(a.subarray(21, 86), b.subarray(21, 86));
});

test('a wrong auth secret or another subscriber cannot decrypt', async () => {
  const sub = await makeSubscriber();
  const other = await makeSubscriber();
  const body = await encrypt(utf8('secret'), { p256dh: sub.uaKeys.publicKey, auth: sub.auth });
  await assert.rejects(decrypt(body, { uaKeys: sub.uaKeys, auth: other.auth }));
  await assert.rejects(decrypt(body, { uaKeys: other.uaKeys, auth: sub.auth }));
  const tampered = body.slice();
  tampered[tampered.length - 1] ^= 1;
  await assert.rejects(decrypt(tampered, { uaKeys: sub.uaKeys, auth: sub.auth }));
});

test('bad subscription keys and oversized payloads are refused', async () => {
  const sub = await makeSubscriber();
  await assert.rejects(encrypt(utf8('x'), { p256dh: sub.uaKeys.publicKey.subarray(1), auth: sub.auth }), TypeError);
  await assert.rejects(encrypt(utf8('x'), { p256dh: sub.uaKeys.publicKey, auth: sub.auth.subarray(1) }), TypeError);
  await assert.rejects(
    encrypt(new Uint8Array(MAX_PLAINTEXT + 1), { p256dh: sub.uaKeys.publicKey, auth: sub.auth }),
    RangeError,
  );
  const max = await encrypt(new Uint8Array(MAX_PLAINTEXT), { p256dh: sub.uaKeys.publicKey, auth: sub.auth });
  assert.equal(max.length, 4096);
});

test('VAPID: an ES256 JWT that verifies with the public key, audience = push origin', async () => {
  const cfg = await makeVapidConfig();
  const vapid = await importVapidKeys(cfg.publicKey, cfg.privateKey);
  const nowSeconds = 1_800_000_000;
  const header = await vapidAuthorization('https://web.push.apple.com/QGuQyavXutnMH...', vapid, {
    subject: 'mailto:push@example.invalid',
    nowSeconds,
  });
  const { header: h, claims, k } = await verifyVapid(header, cfg.verifyKey);
  assert.deepEqual(h, { typ: 'JWT', alg: 'ES256' });
  assert.equal(claims.aud, 'https://web.push.apple.com');
  assert.equal(claims.sub, 'mailto:push@example.invalid');
  assert.equal(claims.exp, nowSeconds + 12 * 3600);
  assert.equal(k, cfg.publicKey);
  assert.equal(fromB64url(header.split('t=')[1].split(',')[0].split('.')[2]).length, 64);
});

test('VAPID: a mismatched public key does not verify; bad subject or long expiry refused', async () => {
  const cfg = await makeVapidConfig();
  const other = await makeVapidConfig();
  const vapid = await importVapidKeys(cfg.publicKey, cfg.privateKey);
  const header = await vapidAuthorization('https://fcm.googleapis.com/fcm/send/x', vapid, {
    subject: 'https://example.invalid/contact',
    nowSeconds: 1,
  });
  await assert.rejects(verifyVapid(header, other.verifyKey));
  await assert.rejects(vapidAuthorization('https://fcm.googleapis.com/x', vapid, { subject: 'push@x', nowSeconds: 1 }));
  await assert.rejects(
    vapidAuthorization('https://fcm.googleapis.com/x', vapid, { subject: 'mailto:a@b', nowSeconds: 1, ttlSeconds: 86401 }),
  );
  await assert.rejects(importVapidKeys(cfg.publicKey, 'AAAA'));
});

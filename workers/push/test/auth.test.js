import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { before, test } from 'node:test';

import { AuthError, CertCache, pseudonym, spkiFromPem, verifyIdToken } from '../src/auth.js';
import { b64url, utf8 } from '../src/bytes.js';
import { PROJECT, certCacheFor, claimsFor, here, makeCert, signToken } from './helpers.js';

const NOW = Date.parse('2026-12-16T18:00:00Z');
let pair;
let other;
before(() => {
  pair = makeCert();
  other = makeCert();
});

const verify = (token, opts = {}) =>
  verifyIdToken(token, { projectId: PROJECT, certs: certCacheFor({ kid1: pair.cert }), nowMs: NOW, ...opts });

const rejects = (promise, reason) =>
  assert.rejects(promise, (e) => e instanceof AuthError && (!reason || e.message === reason));

test('a valid token gives its uid', async () => {
  assert.equal(await verify(signToken(claimsFor('uid-a', NOW), { key: pair.key })), 'uid-a');
});

test('Google’s real securetoken certificates parse to RSA keys (fixture fetched 2026-12-16)', async () => {
  const pems = JSON.parse(readFileSync(path.join(here, 'fixtures/securetoken-certs-2026-12-16.json'), 'utf8'));
  assert.ok(Object.keys(pems).length >= 1);
  for (const pem of Object.values(pems)) {
    const key = await crypto.subtle.importKey(
      'spki',
      spkiFromPem(pem),
      { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
      true,
      ['verify'],
    );
    assert.equal(key.algorithm.modulusLength, 2048);
  }
});

test('wrong audience, issuer, expiry, iat, auth_time or subject are refused', async () => {
  const sign = (patch) => signToken({ ...claimsFor('u', NOW), ...patch }, { key: pair.key });
  await rejects(verify(sign({ aud: 'other-project' })), 'wrong audience');
  await rejects(verify(sign({ iss: 'https://securetoken.google.com/other-project' })), 'wrong issuer');
  await rejects(verify(sign({ iss: `https://accounts.google.com/${PROJECT}` })), 'wrong issuer');
  await rejects(verify(sign({ exp: Math.floor(NOW / 1000) })), 'expired');
  await rejects(verify(sign({ exp: undefined })), 'expired');
  await rejects(verify(sign({ iat: Math.floor(NOW / 1000) + 3600 })), 'issued in the future');
  await rejects(verify(sign({ auth_time: Math.floor(NOW / 1000) + 3600 })), 'authenticated in the future');
  await rejects(verify(sign({ sub: '' })), 'no subject');
  await rejects(verify(sign({ sub: 'x'.repeat(129) })), 'no subject');
  // Within the allowed clock skew.
  assert.equal(await verify(sign({ iat: Math.floor(NOW / 1000) + 30 })), 'u');
});

test('a token signed by another key, an unknown kid or a tampered body is refused', async () => {
  await rejects(verify(signToken(claimsFor('u', NOW), { key: other.key })), 'bad signature');
  await rejects(verify(signToken(claimsFor('u', NOW), { key: pair.key, kid: 'nope' })), 'unknown key id');
  const token = signToken(claimsFor('u', NOW), { key: pair.key });
  const [h, , s] = token.split('.');
  const forged = `${h}.${b64url(utf8(JSON.stringify(claimsFor('victim', NOW))))}.${s}`;
  await rejects(verify(forged), 'bad signature');
});

test('alg none, HS256 and malformed tokens are refused', async () => {
  const none = `${b64url(utf8('{"alg":"none","typ":"JWT"}'))}.${b64url(utf8(JSON.stringify(claimsFor('u', NOW))))}.`;
  await rejects(verify(none), 'unsigned token');
  await rejects(verify(signToken(claimsFor('u', NOW), { key: pair.key, header: { alg: 'HS256' } })), 'wrong algorithm');
  await rejects(verify(undefined), 'no token');
  await rejects(verify('a.b'), 'malformed token');
  await rejects(verify('!!.??.**'), 'malformed token');
});

test('emulator tokens: only with the dev flag, and only for demo- projects', async () => {
  const none = `${b64url(utf8('{"alg":"none","typ":"JWT"}'))}.${b64url(utf8(JSON.stringify(claimsFor('emu', NOW))))}.`;
  assert.equal(await verify(none, { allowEmulator: true }), 'emu');
  // A live project with the flag mistakenly on still refuses them.
  const live = claimsFor('emu', NOW, 'nouri-live');
  const liveNone = `${b64url(utf8('{"alg":"none","typ":"JWT"}'))}.${b64url(utf8(JSON.stringify(live)))}.`;
  await rejects(verify(liveNone, { projectId: 'nouri-live', allowEmulator: true }), 'unsigned token');
  // The flag does not loosen the claim checks.
  const wrongAud = `${b64url(utf8('{"alg":"none"}'))}.${b64url(utf8(JSON.stringify({ ...claimsFor('e', NOW), aud: 'x' })))}.`;
  await rejects(verify(wrongAud, { allowEmulator: true }), 'wrong audience');
});

test('certificates are cached by max-age and refetched at most once a minute for unknown kids', async () => {
  const certs = certCacheFor({ kid1: pair.cert }, { maxAge: 600 });
  const token = signToken(claimsFor('u', NOW), { key: pair.key });
  await verifyIdToken(token, { projectId: PROJECT, certs, nowMs: NOW });
  await verifyIdToken(token, { projectId: PROJECT, certs, nowMs: NOW + 1000 });
  assert.equal(certs.fetches, 1);
  const unknown = signToken(claimsFor('u', NOW), { key: pair.key, kid: 'rotated' });
  for (let i = 0; i < 5; i++) {
    await rejects(verifyIdToken(unknown, { projectId: PROJECT, certs, nowMs: NOW + 2000 + i }));
  }
  assert.equal(certs.fetches, 1, 'a burst of unknown kids within a minute costs no fetch');
  await rejects(verifyIdToken(unknown, { projectId: PROJECT, certs, nowMs: NOW + 120_000 }));
  assert.equal(certs.fetches, 2);
  await verifyIdToken(token, { projectId: PROJECT, certs, nowMs: NOW + 721_000 });
  assert.equal(certs.fetches, 3, 'refetched once max-age has passed since the last fetch');
});

test('certificates unavailable is an auth failure, not a crash', async () => {
  const certs = new CertCache({ fetchFn: async () => new Response('', { status: 503 }) });
  await rejects(
    verifyIdToken(signToken(claimsFor('u', NOW), { key: pair.key }), { projectId: PROJECT, certs, nowMs: NOW }),
    'certificates unavailable',
  );
});

test('the pseudonym is stable, salt-dependent and does not contain the uid', async () => {
  const salt = 'a-test-salt-of-enough-length';
  const a = await pseudonym('uid-a', salt);
  assert.equal(a, await pseudonym('uid-a', salt));
  assert.notEqual(a, await pseudonym('uid-b', salt));
  assert.notEqual(a, await pseudonym('uid-a', `${salt}2`));
  assert.ok(!a.includes('uid-a'));
  assert.equal(a.length, 43);
  await assert.rejects(pseudonym('uid-a', 'short'));
  await assert.rejects(pseudonym('uid-a', undefined));
});

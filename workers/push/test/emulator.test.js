// Optional: a real token from the Firebase Auth emulator is accepted with
// the dev flag (and refused without it). Runs only when PUSH_AUTH_EMULATOR
// is set to the emulator's host:port, e.g. inside
//   firebase emulators:exec --only auth --project demo-nouri "npm test"
// with PUSH_AUTH_EMULATOR=127.0.0.1:9099.
import assert from 'node:assert/strict';
import { test } from 'node:test';

import { AuthError, CertCache, verifyIdToken } from '../src/auth.js';

const host = process.env.PUSH_AUTH_EMULATOR;

test('an Auth emulator token passes only with the dev flag', { skip: !host && 'PUSH_AUTH_EMULATOR not set' }, async () => {
  const res = await fetch(`http://${host}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo-key`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email: `push-${Date.now()}@example.invalid`, password: 'secret-123', returnSecureToken: true }),
  });
  assert.equal(res.status, 200);
  const { idToken, localId } = await res.json();
  const certs = new CertCache({ fetchFn: async () => new Response('{}') });
  const uid = await verifyIdToken(idToken, { projectId: 'demo-nouri', certs, nowMs: Date.now(), allowEmulator: true });
  assert.equal(uid, localId);
  await assert.rejects(
    verifyIdToken(idToken, { projectId: 'demo-nouri', certs, nowMs: Date.now(), allowEmulator: false }),
    AuthError,
  );
});

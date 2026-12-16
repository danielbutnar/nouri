// Shared set-up for the Firestore rules tests (phase 5, slice B1).
// Runs against the Firestore emulator on 127.0.0.1:8180 (firebase.rules-test.json), or whatever
// FIRESTORE_EMULATOR_HOST says when started by `firebase emulators:exec`.
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import { initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { Timestamp, doc, serverTimestamp, setDoc, writeBatch } from 'firebase/firestore';
import { setLogLevel } from 'firebase/app';

export { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';

const here = dirname(fileURLToPath(import.meta.url));
const [host, port] = (process.env.FIRESTORE_EMULATOR_HOST ?? '127.0.0.1:8180').split(':');

// Silence the SDK's permission-denied warnings; the tests assert on them.
setLogLevel('error');

export async function makeEnv() {
  return initializeTestEnvironment({
    projectId: 'demo-nouri',
    firestore: {
      host,
      port: Number(port),
      // RULES_FILE lets the mutation check (test/mutate.mjs) load a deliberately weakened copy.
      rules: readFileSync(process.env.RULES_FILE ?? join(here, '..', 'firestore.rules'), 'utf8'),
    },
  });
}

// 26 chars of RFC 4648 base32: the shape of a 128-bit invite code.
export const CODE_H1 = 'ABCDEFGHIJKLMNOPQRSTUVWXY2';
export const CODE_H2 = 'ZYXWVUTSRQPONMLKJIHGFEDCB3';
export const CODE_EXPIRED = 'AAAAAAAAAAAAAAAAAAAAAAAAA7';

export const days = (n) => n * 24 * 60 * 60 * 1000;
export const inDays = (n) => Timestamp.fromMillis(Date.now() + days(n));

export function member(role, extra = {}) {
  return {
    name: role === 'owner' ? 'Ana' : 'Bogdan',
    initials: role === 'owner' ? 'A' : 'B',
    role,
    labels: ['no peanuts'],
    joinedAt: serverTimestamp(),
    consentAt: serverTimestamp(),
    ...extra,
  };
}

export function listItem(extra = {}) {
  return {
    name: 'Lapte',
    amount: '2 x 1 l',
    category: 'lactate',
    ticked: false,
    price: 899,
    updatedAt: serverTimestamp(),
    deleted: false,
    ...extra,
  };
}

export function pantryItem(extra = {}) {
  return { name: 'Orez', category: 'cereale', state: 'have', updatedAt: serverTimestamp(), deleted: false, ...extra };
}

export function planEntry(extra = {}) {
  return { date: '2026-12-20', slot: 'dinner', dishId: 'ciorba-de-legume', eaters: ['alice', 'kid1'], servings: 4, ...extra };
}

export function eaterCard(by, extra = {}) {
  return {
    nickname: 'Mia',
    ageBand: '5-9',
    allergies: ['peanuts'],
    avoid: ['raw fish'],
    fasting: false,
    consentBy: by,
    consentAt: serverTimestamp(),
    ...extra,
  };
}

export function record(extra = {}) {
  return {
    version: 1,
    savedAt: '2026-12-16T13:20:00.000',
    data: '{"water":3}',
    deleted: false,
    serverUpdatedAt: serverTimestamp(),
    device: 'phone-1',
    ...extra,
  };
}

// The world every suite starts from:
//   h1: alice (owner), bob (adult); one list, pantry, plan item and eater card; invite CODE_H1 (valid)
//       and CODE_EXPIRED (expired yesterday).
//   h2: dave (owner); invite CODE_H2 (valid).
//   carol: signed in, in no household.
//   users/alice and users/bob each have a private doc and one record.
export async function seed(env) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const b = writeBatch(db);
    b.set(doc(db, 'households/h1'), { name: 'Acasa', createdBy: 'alice', createdAt: Timestamp.now(), hidePrices: false });
    b.set(doc(db, 'households/h1/members/alice'), { ...member('owner'), joinedAt: Timestamp.now(), consentAt: Timestamp.now() });
    b.set(doc(db, 'households/h1/members/bob'), {
      ...member('adult'),
      joinedAt: Timestamp.now(),
      consentAt: Timestamp.now(),
      invite: CODE_H1,
    });
    b.set(doc(db, 'households/h1/list/milk'), { ...listItem(), updatedAt: Timestamp.now() });
    b.set(doc(db, 'households/h1/pantry/rice'), { ...pantryItem(), updatedAt: Timestamp.now() });
    b.set(doc(db, 'households/h1/plan/p1'), planEntry());
    b.set(doc(db, 'households/h1/eaters/kid1'), { ...eaterCard('alice'), consentAt: Timestamp.now() });
    b.set(doc(db, 'households/h2'), { name: 'Alta casa', createdBy: 'dave', createdAt: Timestamp.now(), hidePrices: true });
    b.set(doc(db, 'households/h2/members/dave'), { ...member('owner'), joinedAt: Timestamp.now(), consentAt: Timestamp.now() });
    b.set(doc(db, 'households/h2/list/bread'), { ...listItem({ name: 'Paine' }), updatedAt: Timestamp.now() });
    b.set(doc(db, `invites/${CODE_H1}`), { householdId: 'h1', createdBy: 'alice', expiresAt: inDays(7) });
    b.set(doc(db, `invites/${CODE_EXPIRED}`), { householdId: 'h1', createdBy: 'alice', expiresAt: inDays(-1) });
    b.set(doc(db, `invites/${CODE_H2}`), { householdId: 'h2', createdBy: 'dave', expiresAt: inDays(3) });
    for (const uid of ['alice', 'bob']) {
      b.set(doc(db, `users/${uid}`), { createdAt: Timestamp.now(), syncConsentAt: Timestamp.now(), healthSyncConsent: false });
      b.set(doc(db, `users/${uid}/records/nouri.today`), { ...record(), serverUpdatedAt: Timestamp.now() });
    }
    await b.commit();
  });
}

export const as = (env, uid) => env.authenticatedContext(uid).firestore();
export const anon = (env) => env.unauthenticatedContext().firestore();

// Write as rules-disabled (to set up a single case).
export async function put(env, path, data) {
  await env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), path), data));
}

// Every forbidden field the allow-lists must refuse on shared docs (0013 Q11; 0014 decisions 3, 8).
export const FORBIDDEN = {
  kcal: 520,
  grams: 250,
  nutrients: { protein: 20 },
  weight: 72.5,
  logs: ['breakfast'],
  screening: 'scoff:2',
  addedBy: 'alice',
  tickedBy: 'bob',
};

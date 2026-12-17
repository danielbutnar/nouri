// Health consent per kind (slice S5a; docs/phases/phase-5-sync.md S5.5): the account document's `healthKinds` and
// `healthKindsAt`, the migration from the single `healthSyncConsent` switch, and which record writes each kind allows.
// The client side (packages/sync policy.dart healthKindsNeeded, account.dart consentOfFields) mirrors these rules and
// is tested in packages/sync/test/kinds_test.dart.
import { after, before, beforeEach, describe, test } from 'node:test';
import { doc, serverTimestamp, setDoc, Timestamp, updateDoc } from 'firebase/firestore';
import { as, assertFails, assertSucceeds, makeEnv, put, record, seed } from './helpers.js';

const ALL = ['body', 'conditions', 'food', 'notes'];

let env;
before(async () => {
  env = await makeEnv();
});
after(async () => {
  await env.cleanup();
});
beforeEach(async () => {
  await env.clearFirestore();
  await seed(env);
});

const user = (uid = 'alice') => doc(as(env, uid), `users/${uid}`);
const at = (key, uid = 'alice') => doc(as(env, uid), `users/${uid}/records/${key}`);

// What a client from S5 on writes: the kinds, the single switch true exactly with all four, the kinds' time.
const kindsWrite = (kinds) => ({
  healthKinds: kinds,
  healthSyncConsent: ALL.every((k) => kinds.includes(k)),
  healthKindsAt: serverTimestamp(),
});

// A pushed profile: the marker, and the kinds sent last (packages/sync policy.dart payload).
const sent = (kinds, fields = '"name":"Ana"') =>
  kinds.length === 0
    ? `{${fields},"@healthOmitted":true}`
    : `{${fields},"@healthOmitted":true,"@healthSent":[${kinds.map((k) => `"${k}"`).join(',')}]}`;

describe('users/{uid}: the kinds', () => {
  test('a client writes its kinds with the server time; closed vocabulary, at most four, a list', async () => {
    await assertSucceeds(updateDoc(user(), kindsWrite(['body'])));
    await assertSucceeds(updateDoc(user(), kindsWrite([])));
    await assertSucceeds(updateDoc(user(), kindsWrite(ALL)));
    await assertFails(updateDoc(user(), kindsWrite(['body', 'heart'])));
    await assertFails(updateDoc(user(), { ...kindsWrite([]), healthKinds: 'body' }));
    await assertFails(updateDoc(user(), kindsWrite(['body', 'body', 'food', 'food', 'notes'])));
    await assertFails(updateDoc(user(), kindsWrite([{ kind: 'body' }])));
  });

  test('the kinds\' time is the server\'s, whenever the kinds change', async () => {
    await assertFails(updateDoc(user(), { healthKinds: ['body'], healthKindsAt: Timestamp.now() }));
    await assertFails(updateDoc(user(), { healthKinds: ['body'] }));
    await assertFails(updateDoc(user(), { healthKindsAt: Timestamp.now() }));
    await assertFails(updateDoc(user(), { ...kindsWrite(['body']), healthKindsAt: 'now' }));
    await assertSucceeds(updateDoc(user(), kindsWrite(['body'])));
    // Other fields change without touching the kinds.
    await assertSucceeds(updateDoc(user(), { deleting: false }));
    // A new doc with kinds, too.
    await assertFails(
      setDoc(user('carol'), { createdAt: Timestamp.now(), healthKinds: ['food'], healthKindsAt: Timestamp.now() }),
    );
    await assertSucceeds(
      setDoc(user('carol'), {
        createdAt: Timestamp.now(),
        syncConsentAt: serverTimestamp(),
        ...kindsWrite(['food']),
      }),
    );
  });

  test('S5.9 R3: the single switch cannot be set true over a current choice of fewer kinds', async () => {
    await assertSucceeds(updateDoc(user(), kindsWrite(['body', 'food'])));
    // An old client switching "Health answers" on while sync stays on.
    await assertFails(updateDoc(user(), { healthSyncConsent: true }));
    // ... unless every kind is on.
    await assertSucceeds(updateDoc(user(), kindsWrite(ALL)));
    await assertSucceeds(updateDoc(user(), { healthSyncConsent: false }));
    await assertSucceeds(updateDoc(user(), { healthSyncConsent: true }));
    // A document from before S5 (no kinds): as before.
    await assertSucceeds(updateDoc(user('bob'), { healthSyncConsent: true }));
  });

  test('S5a: an old client that switched sync off and on again is not bound by kinds from before', async () => {
    await assertSucceeds(updateDoc(user(), kindsWrite(['body'])));
    await assertSucceeds(updateDoc(user(), { syncConsentAt: null, healthSyncConsent: false }));
    // Its switch-on with "Health answers" on: the old kinds no longer count, so it is allowed (all four, as it showed).
    await assertSucceeds(updateDoc(user(), { syncConsentAt: serverTimestamp(), healthSyncConsent: true }));
    await assertSucceeds(setDoc(at('chat'), record({ data: '{"m":1}' })));
  });
});

describe('records: each kind on its own', () => {
  test('a health record is written only when its kind is on', async () => {
    const byKind = { days: 'notes', chat: 'notes', typedChat: 'notes', foodPreferences: 'food', approaches: 'conditions' };
    for (const on of [[], ['body'], ['notes'], ['food'], ['conditions'], ['food', 'notes'], ALL]) {
      await put(env, 'users/alice', {
        createdAt: Timestamp.now(),
        syncConsentAt: Timestamp.fromMillis(1000),
        healthSyncConsent: on.length === 4,
        healthKinds: on,
        healthKindsAt: Timestamp.fromMillis(2000),
        householdId: 'h1',
      });
      for (const [key, kind] of Object.entries(byKind)) {
        const write = setDoc(at(key), record({ data: '{"x":1}' }));
        if (on.includes(kind)) await assertSucceeds(write);
        else await assertFails(write);
        // A tombstone always.
        await assertSucceeds(setDoc(at(key), record({ deleted: true, data: '' })));
      }
      // Everyday keys whatever the kinds.
      await assertSucceeds(setDoc(at('plan'), record({ data: '{"w":1}' })));
    }
  });

  test('E2: with kinds {food}, days is refused and foodPreferences accepted', async () => {
    await assertSucceeds(updateDoc(user(), kindsWrite(['food'])));
    await assertFails(setDoc(at('days'), record({ data: '{"x":1}' })));
    await assertSucceeds(setDoc(at('foodPreferences'), record({ data: '{"x":1}' })));
  });

  test('E3: a profile is written with exactly the kinds the account has, never one more', async () => {
    await assertSucceeds(updateDoc(user(), kindsWrite(['body', 'food'])));
    await assertSucceeds(setDoc(at('profile'), record({ data: sent(['body']) })));
    await assertSucceeds(setDoc(at('profile'), record({ data: sent(['body', 'food']) })));
    await assertSucceeds(setDoc(at('profile'), record({ data: sent(['food'], '"name":"Ana","fasting":"x"') })));
    for (const extra of ['conditions', 'notes']) {
      await assertFails(setDoc(at('profile'), record({ data: sent(['body', extra]) })));
      await assertFails(setDoc(at('profile'), record({ data: sent([extra]) })));
    }
    // Unmarked: every kind, refused.
    await assertFails(setDoc(at('profile'), record({ data: '{"name":"Ana","weightKg":70}' })));
    // An unknown kind name, a list not last, a list before the marker (an old client's leaked copy is plain).
    await assertFails(setDoc(at('profile'), record({ data: sent(['body', 'heart']) })));
    await assertFails(
      setDoc(at('profile'), record({ data: '{"name":"Ana","@healthOmitted":true,"@healthSent":["body"],"x":1}' })),
    );
    await assertFails(setDoc(at('profile'), record({ data: '{"name":"Ana","@healthOmitted":true,"@healthSent":"body"}' })));
    // A field value cannot fake the trailing marker: its quotes are escaped.
    await assertFails(
      setDoc(at('profile'), record({ data: '{"name":"x\\",\\"@healthOmitted\\":true,\\"@healthSent\\":[\\"body\\"]}' })),
    );
    await assertFails(
      setDoc(at('profile'), record({ data: '{"name":"Ana","x":{"@healthOmitted":true,"@healthSent":["conditions"]}}' })),
    );
  });

  test('E5: an old client\'s stripped profile (plain marker) is accepted whatever the kinds', async () => {
    for (const kinds of [[], ['body'], ALL]) {
      await assertSucceeds(updateDoc(user(), kindsWrite(kinds)));
      await assertSucceeds(setDoc(at('profile'), record({ data: sent([]) })));
      // An old client's copy with a leaked @healthSent in the middle reads as plain too.
      await assertSucceeds(
        setDoc(at('profile'), record({ data: '{"name":"Ana","@healthSent":["conditions"],"@healthOmitted":true}' })),
      );
    }
  });

  test('all four kinds: an unmarked profile, as before S5', async () => {
    await assertSucceeds(updateDoc(user(), kindsWrite(ALL)));
    await assertSucceeds(setDoc(at('profile'), record({ data: '{"name":"Ana","weightKg":70}' })));
    await assertSucceeds(setDoc(at('days'), record({ data: '{"x":1}' })));
  });

  test('E4: a document from before S5 (no kinds) syncs every kind with the single switch on, none with it off', async () => {
    // alice's seed has no healthKinds and the switch off.
    await assertFails(setDoc(at('days'), record({ data: '{"x":1}' })));
    await assertFails(setDoc(at('profile'), record({ data: sent(['body']) })));
    await assertSucceeds(setDoc(at('profile'), record({ data: sent([]) })));
    await assertSucceeds(updateDoc(user(), { healthSyncConsent: true }));
    await assertSucceeds(setDoc(at('days'), record({ data: '{"x":1}' })));
    await assertSucceeds(setDoc(at('profile'), record({ data: '{"name":"Ana","weightKg":70}' })));
  });

  test('E5 / S5.9 R3: an old client\'s switch-off over all four kinds stops every kind', async () => {
    await assertSucceeds(updateDoc(user(), kindsWrite(ALL)));
    await assertSucceeds(setDoc(at('days'), record({ data: '{"x":1}' })));
    // The old client writes only its single switch.
    await assertSucceeds(updateDoc(user(), { healthSyncConsent: false }));
    await assertFails(setDoc(at('days'), record({ data: '{"x":1}' })));
    await assertFails(setDoc(at('profile'), record({ data: '{"name":"Ana","weightKg":70}' })));
    for (const k of ALL) await assertFails(setDoc(at('profile'), record({ data: sent([k]) })));
    await assertSucceeds(setDoc(at('profile'), record({ data: sent([]) })));
  });

  test('S5a: kinds from before an old client\'s switch-off and on again do not count', async () => {
    await assertSucceeds(updateDoc(user(), kindsWrite(['notes'])));
    await assertSucceeds(setDoc(at('days'), record({ data: '{"x":1}' })));
    await assertSucceeds(updateDoc(user(), { syncConsentAt: null, healthSyncConsent: false }));
    await assertSucceeds(updateDoc(user(), { syncConsentAt: serverTimestamp() }));
    // The old client showed health off: notes no longer syncs, though healthKinds still lists it.
    await assertFails(setDoc(at('days'), record({ data: '{"x":2}' })));
    // A new client's next write makes a list current again.
    await assertSucceeds(updateDoc(user(), kindsWrite(['notes'])));
    await assertSucceeds(setDoc(at('days'), record({ data: '{"x":3}' })));
  });
});

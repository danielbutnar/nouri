// Defence in depth (slice X2, docs/phases/phase-5-sync.md): users/{uid}/records takes data only under the keys that
// packages/sync/lib/src/policy.dart nouriKeyRules syncs (everyday or health). Device-only keys and keys nobody
// classified are refused even with every consent on, so a buggy client cannot upload them. The key lists are read
// from policy.dart itself, so a key added there is tested here without editing this file.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { after, before, beforeEach, describe, test } from 'node:test';
import { doc, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';
import { as, assertFails, assertSucceeds, makeEnv, record, seed } from './helpers.js';

const here = dirname(fileURLToPath(import.meta.url));
const dart = readFileSync(join(here, '..', '..', 'packages', 'sync', 'lib', 'src', 'policy.dart'), 'utf8');
const rules = readFileSync(join(here, '..', 'firestore.rules'), 'utf8');

// `  'safety': KeyRule.deviceOnly(` -> ['safety', 'deviceOnly'], for every entry of nouriKeyRules.
const policyKeys = [...dart.matchAll(/^ {2}'([A-Za-z0-9._-]+)': KeyRule\.(deviceOnly|everyday|health)\(/gm)].map((m) => [
  m[1],
  m[2],
]);
const synced = policyKeys.filter(([, c]) => c !== 'deviceOnly').map(([k]) => k);
const deviceOnly = policyKeys.filter(([, c]) => c === 'deviceOnly').map(([k]) => k);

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
  // Every health kind on (the single switch of a document from before S5 counts as all four), so only the key decides.
  await env.withSecurityRulesDisabled((ctx) =>
    updateDoc(doc(ctx.firestore(), 'users/alice'), { healthSyncConsent: true }),
  );
});

const at = (key) => doc(as(env, 'alice'), `users/alice/records/${key}`);

describe('records: only the keys policy.dart syncs (X2)', () => {
  test('the rules list the same synced keys as policy.dart, and no device-only key', () => {
    const m = rules.match(/function syncedKeys\(\) \{\s*return \[([^\]]*)\]/);
    assert.ok(m, 'syncedKeys not found in firestore.rules');
    const listed = [...m[1].matchAll(/'([^']+)'/g)].map((x) => x[1]);
    assert.ok(policyKeys.length >= 20, `policy.dart keys not parsed (${policyKeys.length})`);
    assert.equal(new Set(listed).size, listed.length, 'no key twice');
    assert.deepEqual([...listed].sort(), [...synced].sort());
    for (const k of deviceOnly) assert.ok(!listed.includes(k), `${k} is device-only`);
    // The ones the X2 task names, so a change of the parser cannot quietly empty the list.
    for (const k of ['safety', 'dictationHint', 'account', 'notifications', 'aiHelper', 'eatingCheckIn']) {
      assert.ok(deviceOnly.includes(k), `${k} parsed as device-only`);
    }
  });

  test('every synced key is accepted with every consent on', async () => {
    for (const key of synced) await assertSucceeds(setDoc(at(key), record({ data: '{"a":1}' })));
  });

  test('every device-only key is refused, even with every consent on', async () => {
    for (const key of deviceOnly) {
      await assertFails(setDoc(at(key), record({ data: '{"trigger":"purging"}' })));
    }
  });

  test('a key nobody classified is refused', async () => {
    for (const key of ['nouri.today', 'Today', 'todayX', 'unknown', 'safety2', 'eatingCheckIn.v2']) {
      await assertFails(setDoc(at(key), record({ data: '{"a":1}' })));
    }
  });

  test('an update cannot move data under a device-only key either', async () => {
    await env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), 'users/alice/records/safety'), record({ deleted: true, data: '' })),
    );
    const update = (key) => updateDoc(at(key), { data: '{"level":"emergency"}', deleted: false, serverUpdatedAt: serverTimestamp() });
    await assertFails(update('safety'));
    // The same update under a synced key passes, so the refusal above is the key's.
    await env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), 'users/alice/records/plan'), record({ deleted: true, data: '' })),
    );
    await assertSucceeds(update('plan'));
  });

  test('a tombstone carries nothing and is allowed for any key ("Delete all my data", 0003 part 6)', async () => {
    for (const key of [...deviceOnly, 'legacyKey']) {
      await assertSucceeds(setDoc(at(key), record({ deleted: true, data: '' })));
      await assertFails(setDoc(at(key), record({ deleted: true, data: '{"a":1}' })));
    }
  });

  test('numbersHold (X2): only with the "conditions" kind, and never the check-in itself', async () => {
    const kinds = (list) =>
      updateDoc(doc(as(env, 'alice'), 'users/alice'), {
        healthKinds: list,
        healthSyncConsent: list.length === 4,
        healthKindsAt: serverTimestamp(),
      });
    await assertSucceeds(kinds(['body', 'food', 'notes']));
    await assertFails(setDoc(at('numbersHold'), record({ data: '{"held":true}' })));
    await assertSucceeds(kinds(['conditions']));
    await assertSucceeds(setDoc(at('numbersHold'), record({ data: '{"held":true}' })));
    await assertFails(setDoc(at('eatingCheckIn'), record({ data: '{"trigger":"purging"}' })));
  });
});

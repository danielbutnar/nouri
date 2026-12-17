// users/{uid}/**: only the person themself (0009; 0003 part 6; phase 5 done criterion 2).
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { after, before, beforeEach, describe, test } from 'node:test';
import { collection, deleteDoc, doc, getDoc, getDocs, serverTimestamp, setDoc, Timestamp, updateDoc } from 'firebase/firestore';
import { anon, as, assertFails, assertSucceeds, makeEnv, record, seed } from './helpers.js';

const here = dirname(fileURLToPath(import.meta.url));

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

describe('users/{uid} doc', () => {
  test('owner reads own user doc', async () => {
    await assertSucceeds(getDoc(doc(as(env, 'alice'), 'users/alice')));
  });
  test('another user cannot read it', async () => {
    await assertFails(getDoc(doc(as(env, 'carol'), 'users/alice')));
  });
  test('a member of the same household cannot read it', async () => {
    await assertFails(getDoc(doc(as(env, 'bob'), 'users/alice')));
  });
  test('signed-out cannot read it', async () => {
    await assertFails(getDoc(doc(anon(env), 'users/alice')));
  });
  test('nobody can list the users collection', async () => {
    await assertFails(getDocs(collection(as(env, 'alice'), 'users')));
  });
  test('owner creates own user doc with allowed fields', async () => {
    await assertSucceeds(
      setDoc(doc(as(env, 'carol'), 'users/carol'), {
        createdAt: Timestamp.now(),
        syncConsentAt: null,
        healthSyncConsent: false,
        householdId: null,
      }),
    );
  });
  test('owner creates own user doc with only createdAt', async () => {
    await assertSucceeds(setDoc(doc(as(env, 'carol'), 'users/carol'), { createdAt: Timestamp.now() }));
  });
  test('cannot create someone else\'s user doc', async () => {
    await assertFails(setDoc(doc(as(env, 'carol'), 'users/erin'), { createdAt: Timestamp.now() }));
  });
  test('user doc refuses unknown fields', async () => {
    await assertFails(setDoc(doc(as(env, 'carol'), 'users/carol'), { createdAt: Timestamp.now(), weight: 70 }));
  });
  test('user doc refuses wrong types', async () => {
    await assertFails(setDoc(doc(as(env, 'carol'), 'users/carol'), { createdAt: 'yesterday' }));
    await assertFails(setDoc(doc(as(env, 'carol'), 'users/carol'), { createdAt: Timestamp.now(), healthSyncConsent: 'yes' }));
    await assertFails(setDoc(doc(as(env, 'carol'), 'users/carol'), { createdAt: Timestamp.now(), syncConsentAt: 5 }));
  });
  test('owner switches health sync consent', async () => {
    await assertSucceeds(updateDoc(doc(as(env, 'alice'), 'users/alice'), { healthSyncConsent: true }));
  });
  test('account deletion marks the doc deleting (a bool) with sync off, and can undo it (review round 4)', async () => {
    await assertSucceeds(
      updateDoc(doc(as(env, 'alice'), 'users/alice'), { syncConsentAt: null, healthSyncConsent: false, deleting: true }),
    );
    await assertSucceeds(updateDoc(doc(as(env, 'alice'), 'users/alice'), { deleting: false }));
    await assertFails(updateDoc(doc(as(env, 'alice'), 'users/alice'), { deleting: 'yes' }));
    await assertFails(updateDoc(doc(as(env, 'bob'), 'users/alice'), { deleting: true }));
  });
  test('owner withdraws sync consent (null)', async () => {
    await assertSucceeds(updateDoc(doc(as(env, 'alice'), 'users/alice'), { syncConsentAt: null }));
  });
  test('another user cannot update it', async () => {
    await assertFails(updateDoc(doc(as(env, 'bob'), 'users/alice'), { healthSyncConsent: true }));
  });
  test('owner deletes own user doc once out of the household; others cannot', async () => {
    await assertFails(deleteDoc(doc(as(env, 'bob'), 'users/alice')));
    // Still a member of h1: the doc is the one-household index (F1), so it stays until she leaves.
    await assertFails(deleteDoc(doc(as(env, 'alice'), 'users/alice')));
    await assertSucceeds(deleteDoc(doc(as(env, 'alice'), 'households/h1/members/alice')));
    await assertFails(deleteDoc(doc(as(env, 'bob'), 'users/alice')));
    await assertSucceeds(deleteDoc(doc(as(env, 'alice'), 'users/alice')));
  });
  test('other subcollections under users/{uid} are closed, even to the owner', async () => {
    await assertFails(setDoc(doc(as(env, 'alice'), 'users/alice/notes/n1'), { text: 'x' }));
    await assertFails(getDoc(doc(as(env, 'alice'), 'users/alice/notes/n1')));
  });
});

describe('users/{uid}/records/{key}', () => {
  const path = 'users/alice/records/plan';

  test('owner reads own record and lists own records', async () => {
    await assertSucceeds(getDoc(doc(as(env, 'alice'), 'users/alice/records/today')));
    await assertSucceeds(getDocs(collection(as(env, 'alice'), 'users/alice/records')));
  });
  test('another user cannot read or list them', async () => {
    await assertFails(getDoc(doc(as(env, 'carol'), 'users/alice/records/today')));
    await assertFails(getDocs(collection(as(env, 'carol'), 'users/alice/records')));
  });
  test('a member of the same household cannot read or list them', async () => {
    await assertFails(getDoc(doc(as(env, 'bob'), 'users/alice/records/today')));
    await assertFails(getDocs(collection(as(env, 'bob'), 'users/alice/records')));
  });
  test('signed-out cannot read them', async () => {
    await assertFails(getDoc(doc(anon(env), 'users/alice/records/today')));
  });
  test('owner writes a valid record', async () => {
    await assertSucceeds(setDoc(doc(as(env, 'alice'), path), record()));
  });
  test('owner updates a record', async () => {
    await assertSucceeds(setDoc(doc(as(env, 'alice'), 'users/alice/records/today'), record({ data: '{"water":4}' })));
  });
  test('another user cannot write into it', async () => {
    await assertFails(setDoc(doc(as(env, 'bob'), path), record()));
  });
  test('owner writes a tombstone (deleted, data empty)', async () => {
    await assertSucceeds(setDoc(doc(as(env, 'alice'), path), record({ deleted: true, data: '' })));
  });
  test('a tombstone that keeps data is refused', async () => {
    await assertFails(setDoc(doc(as(env, 'alice'), path), record({ deleted: true })));
  });
  test('serverUpdatedAt must be the server time, not a device clock', async () => {
    await assertFails(setDoc(doc(as(env, 'alice'), path), record({ serverUpdatedAt: Timestamp.now() })));
  });
  test('unknown fields are refused', async () => {
    await assertFails(setDoc(doc(as(env, 'alice'), path), record({ extra: 1 })));
  });
  test('missing fields are refused', async () => {
    const r = record();
    delete r.device;
    await assertFails(setDoc(doc(as(env, 'alice'), path), r));
  });
  test('wrong types are refused', async () => {
    await assertFails(setDoc(doc(as(env, 'alice'), path), record({ version: '1' })));
    await assertFails(setDoc(doc(as(env, 'alice'), path), record({ version: 0 })));
    await assertFails(setDoc(doc(as(env, 'alice'), path), record({ data: { water: 3 } })));
    await assertFails(setDoc(doc(as(env, 'alice'), path), record({ deleted: 'no' })));
    await assertFails(setDoc(doc(as(env, 'alice'), path), record({ device: '' })));
    await assertFails(setDoc(doc(as(env, 'alice'), path), record({ savedAt: 5 })));
  });
  test('record key must be a plain key', async () => {
    await assertFails(setDoc(doc(as(env, 'alice'), 'users/alice/records/bad key!'), record()));
  });
  test('owner deletes own record; others cannot', async () => {
    await assertFails(deleteDoc(doc(as(env, 'bob'), 'users/alice/records/today')));
    await assertSucceeds(deleteDoc(doc(as(env, 'alice'), 'users/alice/records/today')));
  });
  test('records are written only while the account\'s sync is on (review round 2)', async () => {
    // Switched off (syncConsentAt null): another phone mid-run cannot put back what the person just withdrew, and a
    // run that outlasts "Delete account" cannot re-create records under the deleted uid.
    await assertSucceeds(updateDoc(doc(as(env, 'alice'), 'users/alice'), { syncConsentAt: null }));
    await assertFails(setDoc(doc(as(env, 'alice'), path), record()));
    await assertFails(setDoc(doc(as(env, 'alice'), 'users/alice/records/today'), record({ data: '{"water":4}' })));
    // Deleting what is there stays possible.
    await assertSucceeds(deleteDoc(doc(as(env, 'alice'), 'users/alice/records/today')));
    // No account document at all (deleted, or never consented): no record either.
    await assertFails(setDoc(doc(as(env, 'carol'), 'users/carol/records/plan'), record()));
  });
  test('health records and unstripped profiles are written only with health sync on (review round 3)', async () => {
    // alice's seed: sync on, healthSyncConsent false. A phone that read "health on" before another phone switched it
    // off cannot put health answers back after the withdrawal removed them (0003 part 6).
    const at = (key) => doc(as(env, 'alice'), `users/alice/records/${key}`);
    for (const key of ['chat', 'days', 'foodPreferences', 'approaches']) {
      await assertFails(setDoc(at(key), record({ data: '{"messages":["I binged last night"]}' })));
      // A tombstone carries nothing: "Delete all my data" still reaches health keys.
      await assertSucceeds(setDoc(at(key), record({ deleted: true, data: '' })));
    }
    // The profile: only the stripped copy, which ends with the marker the engine adds.
    await assertFails(setDoc(at('profile'), record({ data: '{"name":"Ana","weightKg":70}' })));
    await assertFails(setDoc(at('profile'), record({ data: '{"name":"Ana","x":{"@healthOmitted":true}}' })));
    await assertFails(setDoc(at('profile'), record({ data: '{"name":"x\\",\\"@healthOmitted\\":true}' })));
    await assertSucceeds(setDoc(at('profile'), record({ data: '{"name":"Ana","@healthOmitted":true}' })));
    await assertSucceeds(setDoc(at('profile'), record({ data: '{"@healthOmitted":true}' })));
    // Everyday keys are unaffected.
    await assertSucceeds(setDoc(at('plan'), record({ data: '{"week":["soup"]}' })));
    // With health on (a document from before S5: the single switch is all four kinds), all of it.
    await assertSucceeds(updateDoc(doc(as(env, 'alice'), 'users/alice'), { healthSyncConsent: true }));
    await assertSucceeds(setDoc(at('chat'), record({ data: '{"messages":["hi"]}' })));
    await assertSucceeds(setDoc(at('profile'), record({ data: '{"name":"Ana","weightKg":70}' })));
  });
  test('the rules name the same health keys and kinds as policy.dart (review round 3, S5a)', () => {
    const dart = readFileSync(join(here, '..', '..', 'packages', 'sync', 'lib', 'src', 'policy.dart'), 'utf8');
    const rules = readFileSync(join(here, '..', 'firestore.rules'), 'utf8');
    const list = (fn) => {
      const m = rules.match(new RegExp(`function ${fn}\\(\\) \\{\\s*return \\[([^\\]]*)\\]`));
      assert.ok(m, `${fn} not found`);
      return [...m[1].matchAll(/'([^']+)'/g)].map((x) => x[1]).sort();
    };
    // Each health key with its kind (S5a): `'days': KeyRule.health(... kind: HealthKind.notes, ...)`.
    const health = Object.fromEntries(
      [...dart.matchAll(/'([A-Za-z]+)': KeyRule\.health\((?:(?!\n  '[A-Za-z]+': KeyRule)[\s\S])*?kind: HealthKind\.([a-z]+)/g)]
        .map((x) => [x[1], x[2]]),
    );
    const withFields = [...dart.matchAll(/'([A-Za-z]+)': KeyRule\.everyday\((?:(?!\n  '[A-Za-z]+': KeyRule)[\s\S])*?healthFields:/g)]
      .map((x) => x[1])
      .sort();
    const kindsMap = rules.match(/function healthRecordKinds\(\) \{\s*return \{([^}]*)\}/);
    assert.ok(kindsMap, 'healthRecordKinds not found');
    const ruleKinds = Object.fromEntries([...kindsMap[1].matchAll(/'([^']+)': '([^']+)'/g)].map((x) => [x[1], x[2]]));
    assert.equal([...dart.matchAll(/KeyRule\.health\(/g)].length - 1, Object.keys(health).length, 'every health key has a kind');
    assert.deepEqual(ruleKinds, health);
    assert.deepEqual(list('healthFieldKeys'), withFields);
    // The four kinds, as the enum declares them.
    const kinds = dart.match(/enum HealthKind \{([\s\S]*?);\n/)[1].replace(/\/\/\/.*\n/g, '').match(/[a-z]+/g);
    assert.deepEqual(list('allHealthKinds'), [...kinds].sort());
  });
  test('serverTimestamp helper is what clients must use', async () => {
    // Documents the contract: the REQUEST_TIME transform satisfies `== request.time`.
    await assertSucceeds(setDoc(doc(as(env, 'alice'), path), record({ serverUpdatedAt: serverTimestamp() })));
  });
});

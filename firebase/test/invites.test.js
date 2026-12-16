// invites/{code} and joining (phase spec "join" and "invites"; 0014 "Invite -> 7-day expiry";
// 0014 decision 7: each joining adult consents for themself).
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  limit,
  query,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
  where,
} from 'firebase/firestore';
import {
  CODE_EXPIRED,
  CODE_H1,
  CODE_H2,
  anon,
  as,
  assertFails,
  assertSucceeds,
  days,
  inDays,
  makeEnv,
  member,
  put,
  seed,
} from './helpers.js';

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

const NEW_CODE = 'QQQQQQQQQQQQQQQQQQQQQQQQQ4';
const invite = (uid, extra = {}) => ({ householdId: 'h1', createdBy: uid, expiresAt: inDays(7), ...extra });
const joinDoc = (code, extra = {}) => member('adult', { name: 'Carol', initials: 'C', invite: code, ...extra });

describe('reading invites', () => {
  test('any signed-in user gets a valid invite by its code', async () => {
    await assertSucceeds(getDoc(doc(as(env, 'carol'), `invites/${CODE_H1}`)));
  });
  test('signed-out cannot get it', async () => {
    await assertFails(getDoc(doc(anon(env), `invites/${CODE_H1}`)));
  });
  test('invites cannot be listed (no guessing by enumeration)', async () => {
    await assertFails(getDocs(collection(as(env, 'carol'), 'invites')));
    await assertFails(getDocs(query(collection(as(env, 'carol'), 'invites'), limit(1))));
    await assertFails(getDocs(query(collection(as(env, 'carol'), 'invites'), where('householdId', '==', 'h1'))));
  });
  test('members list their own household\'s invites, only with a householdId query (review of B1)', async () => {
    // Needed so removing a member can revoke the open invites they could reuse.
    const listed = await assertSucceeds(getDocs(query(collection(as(env, 'bob'), 'invites'), where('householdId', '==', 'h1'))));
    if (listed.size !== 2) throw new Error(`expected h1's 2 invites, got ${listed.size}`);
    await assertFails(getDocs(collection(as(env, 'alice'), 'invites')));
    await assertFails(getDocs(query(collection(as(env, 'alice'), 'invites'), limit(5))));
  });
  test('a member of another household cannot list this household\'s invites', async () => {
    await assertFails(getDocs(query(collection(as(env, 'dave'), 'invites'), where('householdId', '==', 'h1'))));
    await assertFails(getDocs(query(collection(anon(env), 'invites'), where('householdId', '==', 'h1'))));
  });
  test('an expired invite reads as refused for a non-member', async () => {
    await assertFails(getDoc(doc(as(env, 'carol'), `invites/${CODE_EXPIRED}`)));
  });
  test('a member of its household can still read an expired invite (to clean up)', async () => {
    await assertSucceeds(getDoc(doc(as(env, 'bob'), `invites/${CODE_EXPIRED}`)));
  });
  test('a wrong code is refused the same way (no oracle for guessing)', async () => {
    await assertFails(getDoc(doc(as(env, 'carol'), 'invites/ABCDEFGHIJKLMNOPQRSTUVWXY7')));
  });
});

describe('creating invites', () => {
  test('a member creates an invite for their household, 7 days', async () => {
    await assertSucceeds(setDoc(doc(as(env, 'bob'), `invites/${NEW_CODE}`), invite('bob')));
  });
  test('a shorter expiry is fine', async () => {
    await assertSucceeds(setDoc(doc(as(env, 'alice'), `invites/${NEW_CODE}`), invite('alice', { expiresAt: inDays(1) })));
  });
  test('more than 7 days is refused', async () => {
    await assertFails(setDoc(doc(as(env, 'alice'), `invites/${NEW_CODE}`), invite('alice', { expiresAt: inDays(8) })));
    await assertFails(
      setDoc(
        doc(as(env, 'alice'), `invites/${NEW_CODE}`),
        invite('alice', { expiresAt: Timestamp.fromMillis(Date.now() + days(7) + 60 * 60 * 1000) }),
      ),
    );
  });
  test('an already expired invite is refused', async () => {
    await assertFails(setDoc(doc(as(env, 'alice'), `invites/${NEW_CODE}`), invite('alice', { expiresAt: inDays(-1) })));
  });
  test('expiresAt must be a timestamp', async () => {
    await assertFails(setDoc(doc(as(env, 'alice'), `invites/${NEW_CODE}`), invite('alice', { expiresAt: '2026-12-20' })));
  });
  test('a non-member cannot create an invite for a household', async () => {
    await assertFails(setDoc(doc(as(env, 'carol'), `invites/${NEW_CODE}`), invite('carol')));
    await assertFails(setDoc(doc(as(env, 'dave'), `invites/${NEW_CODE}`), invite('dave')));
  });
  test('createdBy must be the creator', async () => {
    await assertFails(setDoc(doc(as(env, 'bob'), `invites/${NEW_CODE}`), invite('alice')));
  });
  test('short or malformed codes are refused (must be 128-bit base32)', async () => {
    await assertFails(setDoc(doc(as(env, 'alice'), 'invites/ABC123'), invite('alice')));
    await assertFails(setDoc(doc(as(env, 'alice'), 'invites/abcdefghijklmnopqrstuvwxy2'), invite('alice')));
    await assertFails(setDoc(doc(as(env, 'alice'), 'invites/ABCDEFGHIJKLMNOPQRSTUVWXY0'), invite('alice')));
  });
  test('extra fields are refused', async () => {
    await assertFails(setDoc(doc(as(env, 'alice'), `invites/${NEW_CODE}`), invite('alice', { uses: 0 })));
  });
  test('an existing invite cannot be overwritten or extended', async () => {
    await assertFails(setDoc(doc(as(env, 'alice'), `invites/${CODE_H1}`), invite('alice', { expiresAt: inDays(7) })));
    await assertFails(updateDoc(doc(as(env, 'alice'), `invites/${CODE_EXPIRED}`), { expiresAt: inDays(7) }));
  });
  test('cannot take over another household\'s code', async () => {
    await assertFails(setDoc(doc(as(env, 'alice'), `invites/${CODE_H2}`), invite('alice')));
  });
});

describe('revoking invites', () => {
  test('the creator deletes their invite', async () => {
    await put(env, `invites/${NEW_CODE}`, invite('bob'));
    await assertSucceeds(deleteDoc(doc(as(env, 'bob'), `invites/${NEW_CODE}`)));
  });
  test('the owner deletes a member\'s invite', async () => {
    await put(env, `invites/${NEW_CODE}`, invite('bob'));
    await assertSucceeds(deleteDoc(doc(as(env, 'alice'), `invites/${NEW_CODE}`)));
  });
  test('another member who is not owner cannot', async () => {
    await assertFails(deleteDoc(doc(as(env, 'bob'), `invites/${CODE_H1}`)));
  });
  test('a non-member cannot', async () => {
    await assertFails(deleteDoc(doc(as(env, 'carol'), `invites/${CODE_H1}`)));
    await assertFails(deleteDoc(doc(as(env, 'dave'), `invites/${CODE_H1}`)));
  });
});

describe('joining', () => {
  test('a signed-in user joins with a valid invite for this household', async () => {
    const carol = as(env, 'carol');
    await assertSucceeds(setDoc(doc(carol, 'households/h1/members/carol'), joinDoc(CODE_H1)));
    // ...and is now a member.
    await assertSucceeds(getDoc(doc(carol, 'households/h1')));
    await assertSucceeds(getDocs(collection(carol, 'households/h1/list')));
  });
  test('join without an invite is refused', async () => {
    const d = joinDoc(CODE_H1);
    delete d.invite;
    await assertFails(setDoc(doc(as(env, 'carol'), 'households/h1/members/carol'), d));
  });
  test('join with an expired invite is refused', async () => {
    await assertFails(setDoc(doc(as(env, 'carol'), 'households/h1/members/carol'), joinDoc(CODE_EXPIRED)));
  });
  test('join with a made-up code is refused', async () => {
    await assertFails(setDoc(doc(as(env, 'carol'), 'households/h1/members/carol'), joinDoc('MMMMMMMMMMMMMMMMMMMMMMMMM5')));
  });
  test('an invite for another household does not open this one', async () => {
    await assertFails(setDoc(doc(as(env, 'carol'), 'households/h1/members/carol'), joinDoc(CODE_H2)));
    // A member of h1 cannot use h1's invite to get into h2 either.
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h2/members/bob'), joinDoc(CODE_H1)));
  });
  test('an invite made by someone in two households opens only the one it names', async () => {
    // alice is also a member of h2 (one person may belong to several households).
    await put(env, 'households/h2/members/alice', { ...member('adult'), joinedAt: Timestamp.now(), consentAt: Timestamp.now() });
    await assertFails(setDoc(doc(as(env, 'carol'), 'households/h2/members/carol'), joinDoc(CODE_H1)));
    await assertSucceeds(setDoc(doc(as(env, 'carol'), 'households/h1/members/carol'), joinDoc(CODE_H1)));
  });
  test('the same invite still opens its own household', async () => {
    await assertSucceeds(setDoc(doc(as(env, 'carol'), 'households/h2/members/carol'), joinDoc(CODE_H2)));
  });
  test('one can only join as oneself', async () => {
    await assertFails(setDoc(doc(as(env, 'carol'), 'households/h1/members/erin'), joinDoc(CODE_H1)));
    await assertFails(setDoc(doc(anon(env), 'households/h1/members/carol'), joinDoc(CODE_H1)));
  });
  test('joining as owner is refused', async () => {
    await assertFails(setDoc(doc(as(env, 'carol'), 'households/h1/members/carol'), joinDoc(CODE_H1, { role: 'owner' })));
  });
  test('consent and join time must be stamped by the server', async () => {
    await assertFails(
      setDoc(doc(as(env, 'carol'), 'households/h1/members/carol'), joinDoc(CODE_H1, { consentAt: Timestamp.now() })),
    );
    await assertFails(
      setDoc(doc(as(env, 'carol'), 'households/h1/members/carol'), joinDoc(CODE_H1, { joinedAt: Timestamp.now() })),
    );
    const noConsent = joinDoc(CODE_H1);
    delete noConsent.consentAt;
    await assertFails(setDoc(doc(as(env, 'carol'), 'households/h1/members/carol'), noConsent));
  });
  test('a join doc refuses forbidden fields', async () => {
    await assertFails(setDoc(doc(as(env, 'carol'), 'households/h1/members/carol'), joinDoc(CODE_H1, { weight: 70 })));
    await assertFails(setDoc(doc(as(env, 'carol'), 'households/h1/members/carol'), joinDoc(CODE_H1, { kcal: 1800 })));
  });
  test('an existing member cannot re-create (overwrite) their doc to change role', async () => {
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/members/bob'), joinDoc(CODE_H1, { role: 'owner' })));
  });
  test('a revoked invite no longer lets anyone join', async () => {
    await assertSucceeds(deleteDoc(doc(as(env, 'alice'), `invites/${CODE_H1}`)));
    await assertFails(setDoc(doc(as(env, 'carol'), 'households/h1/members/carol'), joinDoc(CODE_H1)));
  });
  test('a member who was removed cannot rejoin with an invite they made earlier (review of B1)', async () => {
    const BOBS = 'BBBBBBBBBBBBBBBBBBBBBBBBB2';
    await assertSucceeds(setDoc(doc(as(env, 'bob'), `invites/${BOBS}`), invite('bob', { expiresAt: inDays(2) })));
    await assertSucceeds(deleteDoc(doc(as(env, 'alice'), 'households/h1/members/bob')));
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/members/bob'), joinDoc(BOBS, { name: 'Bob', initials: 'B' })));
    // ...nor hand it to someone else.
    await assertFails(setDoc(doc(as(env, 'carol'), 'households/h1/members/carol'), joinDoc(BOBS)));
  });
  test('an invite stops working when its maker leaves', async () => {
    await assertSucceeds(deleteDoc(doc(as(env, 'alice'), 'households/h1/members/alice')));
    await assertFails(setDoc(doc(as(env, 'carol'), 'households/h1/members/carol'), joinDoc(CODE_H1)));
  });
  test('the owner finds and revokes a removed member\'s invites', async () => {
    const BOBS = 'BBBBBBBBBBBBBBBBBBBBBBBBB2';
    await assertSucceeds(setDoc(doc(as(env, 'bob'), `invites/${BOBS}`), invite('bob', { expiresAt: inDays(2) })));
    const alice = as(env, 'alice');
    const open = await assertSucceeds(getDocs(query(collection(alice, 'invites'), where('householdId', '==', 'h1'))));
    for (const d of open.docs) await assertSucceeds(deleteDoc(d.ref));
    const after = await assertSucceeds(getDocs(query(collection(alice, 'invites'), where('householdId', '==', 'h1'))));
    if (after.size !== 0) throw new Error('invites left after revoking');
  });
  test('serverTimestamp fields satisfy the join', async () => {
    await assertSucceeds(
      setDoc(
        doc(as(env, 'carol'), 'households/h1/members/carol'),
        joinDoc(CODE_H1, { joinedAt: serverTimestamp(), consentAt: serverTimestamp() }),
      ),
    );
  });
});

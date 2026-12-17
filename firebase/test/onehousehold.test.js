// F1 (phase 5): one household per person and "removed means removed", enforced by the rules rather than
// the client (review of A4: "a modified client could still join twice"; review of B1: "a removed member
// can still rejoin with an invite made by someone still in the household").
//   - users/{uid}.householdId is the index: a member doc is created only in the write that points it at
//     that household, and it moves away only once the person's member doc there is gone.
//   - households/{hid}/removed/{uid}: written by the owner with the removal; no join while it exists.
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  query,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
  where,
  writeBatch,
} from 'firebase/firestore';
import {
  CODE_H1,
  CODE_H2,
  as,
  assertFails,
  assertSucceeds,
  inDays,
  joinBatch,
  leaveBatch,
  makeEnv,
  member,
  put,
  removeBatch,
  seed,
} from './helpers.js';

const H3 = 'carol_k3J9xQ2mVb7Lp4Rt';
const BH = 'bob_Q7wE4rT1yU8iO3pA';
const joinDoc = (code, extra = {}) => member('adult', { name: 'Carol', initials: 'C', invite: code, ...extra });
const home = (uid) => ({ name: 'Casa', createdBy: uid, createdAt: serverTimestamp(), hidePrices: false });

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

describe('one household per person (F1)', () => {
  test('a join must point users/{uid}.householdId at the household in the same write', async () => {
    const carol = as(env, 'carol');
    // The member doc alone is refused, with or without a user doc.
    await assertFails(joinBatch(carol, 'h1', 'carol', joinDoc(CODE_H1), { user: null }));
    await assertSucceeds(setDoc(doc(carol, 'users/carol'), { createdAt: Timestamp.now() }));
    await assertFails(joinBatch(carol, 'h1', 'carol', joinDoc(CODE_H1), { user: null }));
    // Pointing the index at another household does not count.
    const b = writeBatch(carol);
    b.set(doc(carol, 'households/h1/members/carol'), joinDoc(CODE_H1));
    b.set(doc(carol, 'users/carol'), { householdId: 'h2' }, { merge: true });
    await assertFails(b.commit());
    await assertSucceeds(joinBatch(carol, 'h1', 'carol', joinDoc(CODE_H1), { user: 'merge' }));
  });
  test('a member of one household cannot join a second one', async () => {
    const carol = as(env, 'carol');
    await assertSucceeds(joinBatch(carol, 'h2', 'carol', joinDoc(CODE_H2)));
    await assertFails(joinBatch(carol, 'h1', 'carol', joinDoc(CODE_H1), { user: 'merge' }));
    // Not by clearing the index first, nor by deleting the user doc, nor with the member doc alone.
    await assertFails(updateDoc(doc(carol, 'users/carol'), { householdId: null }));
    await assertFails(deleteDoc(doc(carol, 'users/carol')));
    await assertFails(joinBatch(carol, 'h1', 'carol', joinDoc(CODE_H1), { user: null }));
    // Leaving first works.
    await assertSucceeds(leaveBatch(carol, 'h2', 'carol'));
    await assertSucceeds(joinBatch(carol, 'h1', 'carol', joinDoc(CODE_H1), { user: 'merge' }));
  });
  test('a member cannot create a second household', async () => {
    const bob = as(env, 'bob');
    await assertFails(joinBatch(bob, BH, 'bob', member('owner'), { user: 'merge', household: home('bob') }));
    await assertFails(joinBatch(bob, BH, 'bob', member('owner'), { user: null, household: home('bob') }));
    await assertSucceeds(leaveBatch(bob, 'h1', 'bob'));
    await assertSucceeds(joinBatch(bob, BH, 'bob', member('owner'), { user: 'merge', household: home('bob') }));
  });
  test('creating a household needs the index too', async () => {
    const carol = as(env, 'carol');
    await assertFails(joinBatch(carol, H3, 'carol', member('owner'), { user: null, household: home('carol') }));
    await assertSucceeds(joinBatch(carol, H3, 'carol', member('owner'), { household: home('carol') }));
  });
  test('the index cannot name a household the person is not in', async () => {
    const carol = as(env, 'carol');
    await assertFails(setDoc(doc(carol, 'users/carol'), { createdAt: Timestamp.now(), householdId: 'h1' }));
    await assertSucceeds(setDoc(doc(carol, 'users/carol'), { createdAt: Timestamp.now(), householdId: null }));
    await assertFails(updateDoc(doc(carol, 'users/carol'), { householdId: 'h1' }));
    // A value that is not a household id shape is refused (it is used to build a path).
    await assertFails(updateDoc(doc(carol, 'users/carol'), { householdId: 'h1/members/alice' }));
  });
  test('leaving: the index is cleared with the member doc, or after it', async () => {
    const bob = as(env, 'bob');
    await assertSucceeds(leaveBatch(bob, 'h1', 'bob'));
    const alice = as(env, 'alice');
    await assertSucceeds(deleteDoc(doc(alice, 'households/h1/members/alice')));
    await assertSucceeds(updateDoc(doc(alice, 'users/alice'), { householdId: null }));
  });
  test('consent writes leave the index alone and still work while in a household', async () => {
    await assertSucceeds(updateDoc(doc(as(env, 'bob'), 'users/bob'), { healthSyncConsent: true, syncConsentAt: null }));
  });
  test('a person the owner removed is free to join another household (stale index)', async () => {
    await assertSucceeds(removeBatch(as(env, 'alice'), 'h1', 'bob'));
    const bob = as(env, 'bob');
    // The owner cannot touch bob's private tree, so bob's index still names h1; it no longer binds him.
    await assertSucceeds(joinBatch(bob, 'h2', 'bob', joinDoc(CODE_H2, { name: 'Bob', initials: 'B' }), { user: 'merge' }));
  });
  test('a removed person may clear the stale index and delete the user doc', async () => {
    await assertSucceeds(removeBatch(as(env, 'alice'), 'h1', 'bob'));
    await assertSucceeds(deleteDoc(doc(as(env, 'bob'), 'users/bob')));
  });
  test('a household id written by the index cannot be another person\'s doc path', async () => {
    await assertFails(setDoc(doc(as(env, 'carol'), 'users/carol'), { createdAt: Timestamp.now(), householdId: '' }));
  });
});

describe('removed means removed (F1)', () => {
  test('the owner removes only together with the removed marker', async () => {
    const alice = as(env, 'alice');
    await assertFails(removeBatch(alice, 'h1', 'bob', { marker: false }));
    await assertFails(deleteDoc(doc(alice, 'households/h1/members/bob')));
    await assertSucceeds(removeBatch(alice, 'h1', 'bob'));
  });
  test('a removed member cannot rejoin with an invite someone still in the household made', async () => {
    await assertSucceeds(removeBatch(as(env, 'alice'), 'h1', 'bob'));
    const bob = as(env, 'bob');
    await assertFails(joinBatch(bob, 'h1', 'bob', joinDoc(CODE_H1, { name: 'Bob', initials: 'B' }), { user: 'merge' }));
    // A fresh invite from the owner does not open it either.
    const FRESH = 'FFFFFFFFFFFFFFFFFFFFFFFFF2';
    await assertSucceeds(
      setDoc(doc(as(env, 'alice'), `invites/${FRESH}`), { householdId: 'h1', createdBy: 'alice', expiresAt: inDays(7) }),
    );
    await assertFails(joinBatch(bob, 'h1', 'bob', joinDoc(FRESH, { name: 'Bob', initials: 'B' }), { user: 'merge' }));
    // Others still join with the same invite.
    await assertSucceeds(joinBatch(as(env, 'carol'), 'h1', 'carol', joinDoc(CODE_H1)));
  });
  test('the owner lifts the block, and the person may join again', async () => {
    const alice = as(env, 'alice');
    await assertSucceeds(removeBatch(alice, 'h1', 'bob'));
    const list = await assertSucceeds(getDocs(collection(alice, 'households/h1/removed')));
    if (list.size !== 1 || list.docs[0].id !== 'bob') throw new Error('the owner should see one block, for bob');
    await assertSucceeds(deleteDoc(doc(alice, 'households/h1/removed/bob')));
    await assertSucceeds(
      joinBatch(as(env, 'bob'), 'h1', 'bob', joinDoc(CODE_H1, { name: 'Bob', initials: 'B' }), { user: 'merge' }),
    );
  });
  test('a member who left by themself is not blocked', async () => {
    await assertSucceeds(leaveBatch(as(env, 'bob'), 'h1', 'bob'));
    await assertSucceeds(
      joinBatch(as(env, 'bob'), 'h1', 'bob', joinDoc(CODE_H1, { name: 'Bob', initials: 'B' }), { user: 'merge' }),
    );
  });
  test('only the owner reads, writes or lifts markers; the removed person may only read their own', async () => {
    await put(env, 'households/h1/members/erin', { ...member('adult'), joinedAt: Timestamp.now(), consentAt: Timestamp.now() });
    await assertSucceeds(removeBatch(as(env, 'alice'), 'h1', 'erin'));
    for (const uid of ['bob', 'erin', 'carol', 'dave']) {
      const db = as(env, uid);
      if (uid !== 'erin') await assertFails(getDoc(doc(db, 'households/h1/removed/erin')));
      await assertFails(getDocs(collection(db, 'households/h1/removed')));
      await assertFails(deleteDoc(doc(db, 'households/h1/removed/erin')));
    }
    // Review round 2: the removed person may read their own marker, so the app can say honestly that they cannot
    // join again (instead of "the invite expired, ask for a new one"). Never anyone else's, never the list.
    await assertSucceeds(getDoc(doc(as(env, 'erin'), 'households/h1/removed/erin')));
    await assertFails(getDoc(doc(as(env, 'erin'), 'households/h1/removed/bob')));
    // A person who was never removed reads that no marker exists (an absent doc), which tells them nothing new.
    await assertSucceeds(getDoc(doc(as(env, 'carol'), 'households/h1/removed/carol')));
    // A plain member cannot block someone either.
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/removed/alice'), { removedAt: serverTimestamp() }));
  });
  test('the marker holds the server time and nothing else, and only for a member being removed', async () => {
    const alice = as(env, 'alice');
    const withReason = writeBatch(alice);
    withReason.delete(doc(alice, 'households/h1/members/bob'));
    withReason.set(doc(alice, 'households/h1/removed/bob'), { removedAt: serverTimestamp(), reason: 'argued' });
    await assertFails(withReason.commit());
    const deviceClock = writeBatch(alice);
    deviceClock.delete(doc(alice, 'households/h1/members/bob'));
    deviceClock.set(doc(alice, 'households/h1/removed/bob'), { removedAt: Timestamp.now() });
    await assertFails(deviceClock.commit());
    // Not for someone who is not a member, nor for the owner herself.
    await assertFails(setDoc(doc(alice, 'households/h1/removed/carol'), { removedAt: serverTimestamp() }));
    await assertFails(setDoc(doc(alice, 'households/h1/removed/alice'), { removedAt: serverTimestamp() }));
  });
  test('once the owner has left, the remaining adults may read and lift markers (and clean them up)', async () => {
    await put(env, 'households/h1/members/erin', { ...member('adult'), joinedAt: Timestamp.now(), consentAt: Timestamp.now() });
    await assertSucceeds(removeBatch(as(env, 'alice'), 'h1', 'erin'));
    await assertSucceeds(leaveBatch(as(env, 'alice'), 'h1', 'alice'));
    const bob = as(env, 'bob');
    await assertSucceeds(getDocs(collection(bob, 'households/h1/removed')));
    await assertSucceeds(deleteDoc(doc(bob, 'households/h1/removed/erin')));
  });
});

describe('invites around removal, leaving and account deletion (F1)', () => {
  test('each person lists the invites they made themself, wherever they are now', async () => {
    const BOBS = 'BBBBBBBBBBBBBBBBBBBBBBBBB2';
    await assertSucceeds(setDoc(doc(as(env, 'bob'), `invites/${BOBS}`), { householdId: 'h1', createdBy: 'bob', expiresAt: inDays(2) }));
    await assertSucceeds(removeBatch(as(env, 'alice'), 'h1', 'bob'));
    const bob = as(env, 'bob');
    const mine = await assertSucceeds(getDocs(query(collection(bob, 'invites'), where('createdBy', '==', 'bob'))));
    if (mine.size !== 1) throw new Error(`expected bob's one invite, got ${mine.size}`);
    await assertSucceeds(deleteDoc(mine.docs[0].ref));
    // Not someone else's.
    await assertFails(getDocs(query(collection(bob, 'invites'), where('createdBy', '==', 'alice'))));
    await assertFails(getDocs(query(collection(as(env, 'carol'), 'invites'), where('createdBy', '==', 'alice'))));
  });
  test('a dead invite (its maker left) may be cleaned up by any member; a live one only by its maker or the owner', async () => {
    const BOBS = 'BBBBBBBBBBBBBBBBBBBBBBBBB2';
    await put(env, 'households/h1/members/erin', { ...member('adult'), joinedAt: Timestamp.now(), consentAt: Timestamp.now() });
    await assertSucceeds(setDoc(doc(as(env, 'bob'), `invites/${BOBS}`), { householdId: 'h1', createdBy: 'bob', expiresAt: inDays(2) }));
    await assertFails(deleteDoc(doc(as(env, 'erin'), `invites/${BOBS}`)));
    await assertFails(deleteDoc(doc(as(env, 'erin'), `invites/${CODE_H1}`)));
    await assertSucceeds(leaveBatch(as(env, 'bob'), 'h1', 'bob'));
    await assertFails(deleteDoc(doc(as(env, 'carol'), `invites/${BOBS}`)));
    await assertSucceeds(deleteDoc(doc(as(env, 'erin'), `invites/${BOBS}`)));
  });
});

// households/{hid} and households/{hid}/members/{uid}: membership, create, leave, removal
// (phase spec "Household"; 0014 decisions 3, 7, 8; research/household H6).
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  collection,
  collectionGroup,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
  writeBatch,
} from 'firebase/firestore';
import {
  FORBIDDEN,
  anon,
  as,
  assertFails,
  assertSucceeds,
  eaterCard,
  leaveBatch,
  makeEnv,
  member,
  put,
  removeBatch,
  seed,
} from './helpers.js';

// Household ids are `{creator uid}_{random}` (review of B1).
const H3 = 'carol_k3J9xQ2mVb7Lp4Rt';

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

const household = (uid, extra = {}) => ({
  name: 'Casa noua',
  createdBy: uid,
  createdAt: serverTimestamp(),
  hidePrices: false,
  ...extra,
});

// With the creator's one-household index (F1): `user` 'create' (no user doc yet), 'merge' or null.
function createHousehold(db, hid, uid, { home = household(uid), owner = member('owner'), user = 'create', founded = true } = {}) {
  const b = writeBatch(db);
  if (home) b.set(doc(db, `households/${hid}`), home);
  // The founded/once marker (review round 1): a household id is founded once.
  if (founded) b.set(doc(db, `households/${hid}/founded/once`), founded === true ? {} : founded);
  if (owner) b.set(doc(db, `households/${hid}/members/${uid}`), owner);
  if (user === 'create') b.set(doc(db, `users/${uid}`), { createdAt: Timestamp.now(), householdId: hid });
  if (user === 'merge') b.set(doc(db, `users/${uid}`), { householdId: hid }, { merge: true });
  return b.commit();
}

describe('create a household', () => {
  test('signed-in user creates household + own owner doc in one batch', async () => {
    await assertSucceeds(createHousehold(as(env, 'carol'), H3, 'carol'));
  });
  test('household alone (no owner doc) is refused', async () => {
    await assertFails(createHousehold(as(env, 'carol'), H3, 'carol', { owner: null, user: null }));
  });
  test('owner doc alone (no household) is refused', async () => {
    await assertFails(createHousehold(as(env, 'carol'), H3, 'carol', { home: null }));
  });
  test('createdBy must be the creator', async () => {
    await assertFails(createHousehold(as(env, 'carol'), H3, 'carol', { home: household('alice') }));
  });
  test('createdAt must be server time', async () => {
    await assertFails(createHousehold(as(env, 'carol'), H3, 'carol', { home: household('carol', { createdAt: Timestamp.now() }) }));
  });
  test('signed-out cannot create', async () => {
    await assertFails(createHousehold(anon(env), H3, 'carol'));
  });
  test('cannot take over an existing household by "creating" it again', async () => {
    await assertFails(createHousehold(as(env, 'carol'), 'h1', 'carol'));
    await assertSucceeds(createHousehold(as(env, 'carol'), H3, 'carol'));
    // Not even its own creator: a create over an existing doc is refused.
    await assertFails(createHousehold(as(env, 'carol'), H3, 'carol', { owner: null, user: 'merge' }));
  });
  test('the household id must start with the creator\'s uid (review of B1)', async () => {
    await assertFails(createHousehold(as(env, 'carol'), 'h3', 'carol'));
    await assertFails(createHousehold(as(env, 'carol'), 'alice_k3J9xQ2mVb7Lp4Rt', 'carol'));
    await assertFails(createHousehold(as(env, 'carol'), 'carol_short', 'carol'));
    await assertFails(createHousehold(as(env, 'carol'), 'carolx_k3J9xQ2mVb7Lp4Rt', 'carol'));
    await assertFails(createHousehold(as(env, 'carol'), 'carol_k3J9xQ2mVb7Lp4Rt_x', 'carol'));
  });
  test('a uid that is not plain alphanumeric cannot act as a regex in the id check', async () => {
    await assertFails(createHousehold(as(env, '.*'), 'alice_k3J9xQ2mVb7Lp4Rt', '.*'));
  });
  test('nobody can re-create a deleted household to read what was left in it (review of B1)', async () => {
    // alice's household, deleted by its owner while bob, an eater card and a list item remain
    // (Firestore keeps subcollections when the parent doc is deleted).
    const AH = 'alice_Zq8Wn3Kd5Tj2Hs6F';
    await assertSucceeds(leaveBatch(as(env, 'alice'), 'h1', 'alice'));
    await assertSucceeds(createHousehold(as(env, 'alice'), AH, 'alice', { user: 'merge' }));
    await put(env, `households/${AH}/members/bob`, { ...member('adult'), joinedAt: Timestamp.now(), consentAt: Timestamp.now() });
    await put(env, `households/${AH}/eaters/kid1`, { ...eaterCard('alice'), consentAt: Timestamp.now() });
    await assertSucceeds(deleteDoc(doc(as(env, 'alice'), `households/${AH}`)));
    for (const [uid, user] of [['carol', 'create'], ['dave', 'merge'], ['bob', 'merge']]) {
      await assertFails(createHousehold(as(env, uid), AH, uid, { user }));
    }
    for (const uid of ['carol', 'dave']) {
      await assertFails(getDocs(collection(as(env, uid), `households/${AH}/eaters`)));
      await assertFails(getDocs(collection(as(env, uid), `households/${AH}/members`)));
    }
  });
  test('a creator who deleted the household while others stayed cannot found it again (review round 1)', async () => {
    const AH = 'alice_Zq8Wn3Kd5Tj2Hs6F';
    await assertSucceeds(leaveBatch(as(env, 'alice'), 'h1', 'alice'));
    await assertSucceeds(createHousehold(as(env, 'alice'), AH, 'alice', { user: 'merge' }));
    await put(env, `households/${AH}/members/bob`, { ...member('adult'), joinedAt: Timestamp.now(), consentAt: Timestamp.now() });
    await put(env, `households/${AH}/eaters/kid1`, { ...eaterCard('bob'), consentAt: Timestamp.now() });
    await assertSucceeds(deleteDoc(doc(as(env, 'alice'), `households/${AH}`)));
    await assertSucceeds(leaveBatch(as(env, 'alice'), AH, 'alice'));
    await assertFails(getDoc(doc(as(env, 'alice'), `households/${AH}/eaters/kid1`)));
    // The marker cannot be removed, and the id cannot be founded again with or without it.
    await assertFails(deleteDoc(doc(as(env, 'alice'), `households/${AH}/founded/once`)));
    await assertFails(createHousehold(as(env, 'alice'), AH, 'alice', { user: 'merge' }));
    await assertFails(createHousehold(as(env, 'alice'), AH, 'alice', { user: 'merge', founded: false }));
    await assertFails(getDoc(doc(as(env, 'alice'), `households/${AH}/eaters/kid1`)));
  });
  test('the founded marker comes only with a new household, empty, and is never changed', async () => {
    await assertFails(createHousehold(as(env, 'carol'), H3, 'carol', { founded: false }));
    await assertFails(createHousehold(as(env, 'carol'), H3, 'carol', { founded: { by: 'carol' } }));
    await assertFails(setDoc(doc(as(env, 'carol'), `households/${H3}/founded/once`), {}));
    await assertSucceeds(createHousehold(as(env, 'carol'), H3, 'carol'));
    await assertSucceeds(getDoc(doc(as(env, 'carol'), `households/${H3}/founded/once`)));
    await assertFails(getDoc(doc(as(env, 'dave'), `households/${H3}/founded/once`)));
    await assertFails(setDoc(doc(as(env, 'carol'), `households/${H3}/founded/once`), {}));
    await assertFails(deleteDoc(doc(as(env, 'carol'), `households/${H3}/founded/once`)));
  });
  test('cannot write an owner doc into an existing household', async () => {
    await assertFails(setDoc(doc(as(env, 'carol'), 'households/h1/members/carol'), member('owner')));
  });
  test('founding doc must be role owner', async () => {
    await assertFails(createHousehold(as(env, 'carol'), H3, 'carol', { owner: member('adult') }));
  });
  for (const [field, value] of Object.entries(FORBIDDEN)) {
    test(`household doc refuses forbidden field ${field}`, async () => {
      await assertFails(createHousehold(as(env, 'carol'), H3, 'carol', { home: household('carol', { [field]: value }) }));
    });
  }
  test('household doc refuses bad name and hidePrices types', async () => {
    await assertFails(createHousehold(as(env, 'carol'), H3, 'carol', { home: household('carol', { name: '' }) }));
    await assertFails(createHousehold(as(env, 'carol'), H3, 'carol', { home: household('carol', { hidePrices: 'no' }) }));
  });
});

describe('read a household', () => {
  test('members read the household doc', async () => {
    await assertSucceeds(getDoc(doc(as(env, 'alice'), 'households/h1')));
    await assertSucceeds(getDoc(doc(as(env, 'bob'), 'households/h1')));
  });
  test('non-member cannot read it', async () => {
    await assertFails(getDoc(doc(as(env, 'carol'), 'households/h1')));
    await assertFails(getDoc(doc(as(env, 'dave'), 'households/h1')));
  });
  test('signed-out cannot read it', async () => {
    await assertFails(getDoc(doc(anon(env), 'households/h1')));
  });
  test('nobody can list all households', async () => {
    await assertFails(getDocs(collection(as(env, 'alice'), 'households')));
  });
  test('members list the members of their household', async () => {
    await assertSucceeds(getDocs(collection(as(env, 'bob'), 'households/h1/members')));
  });
  test('non-member cannot list or read members', async () => {
    await assertFails(getDocs(collection(as(env, 'carol'), 'households/h1/members')));
    await assertFails(getDoc(doc(as(env, 'dave'), 'households/h1/members/alice')));
  });
  test('collection-group queries over members are refused', async () => {
    await assertFails(getDocs(collectionGroup(as(env, 'alice'), 'members')));
  });
});

describe('update a household', () => {
  test('any member switches hidePrices', async () => {
    await assertSucceeds(updateDoc(doc(as(env, 'bob'), 'households/h1'), { hidePrices: true }));
  });
  test('owner renames', async () => {
    await assertSucceeds(updateDoc(doc(as(env, 'alice'), 'households/h1'), { name: 'Casa' }));
  });
  test('non-owner member cannot rename', async () => {
    await assertFails(updateDoc(doc(as(env, 'bob'), 'households/h1'), { name: 'Casa lui Bob' }));
  });
  test('non-member cannot update', async () => {
    await assertFails(updateDoc(doc(as(env, 'carol'), 'households/h1'), { hidePrices: true }));
  });
  test('createdBy cannot change, even for the owner', async () => {
    await assertFails(updateDoc(doc(as(env, 'alice'), 'households/h1'), { createdBy: 'bob' }));
  });
  test('cannot add forbidden fields on update', async () => {
    for (const [field, value] of Object.entries(FORBIDDEN)) {
      await assertFails(updateDoc(doc(as(env, 'alice'), 'households/h1'), { [field]: value }));
    }
  });
});

describe('delete a household', () => {
  test('owner deletes the household', async () => {
    await assertSucceeds(deleteDoc(doc(as(env, 'alice'), 'households/h1')));
  });
  test('non-owner member cannot while the owner is a member', async () => {
    await assertFails(deleteDoc(doc(as(env, 'bob'), 'households/h1')));
  });
  test('after the owner left, a remaining member may delete it', async () => {
    await assertSucceeds(deleteDoc(doc(as(env, 'alice'), 'households/h1/members/alice')));
    await assertSucceeds(deleteDoc(doc(as(env, 'bob'), 'households/h1')));
  });
  test('non-member cannot delete', async () => {
    await assertFails(deleteDoc(doc(as(env, 'carol'), 'households/h1')));
    await assertFails(deleteDoc(doc(as(env, 'dave'), 'households/h1')));
  });
});

describe('member docs', () => {
  test('member updates own name, initials, labels', async () => {
    await assertSucceeds(
      updateDoc(doc(as(env, 'bob'), 'households/h1/members/bob'), { name: 'Bob', initials: 'BB', labels: ['personal rule'] }),
    );
  });
  test('member re-confirms consent (server time)', async () => {
    await assertSucceeds(updateDoc(doc(as(env, 'bob'), 'households/h1/members/bob'), { consentAt: serverTimestamp() }));
  });
  test('consentAt cannot be set from a device clock', async () => {
    await assertFails(updateDoc(doc(as(env, 'bob'), 'households/h1/members/bob'), { consentAt: Timestamp.now() }));
  });
  test('member cannot promote self to owner', async () => {
    await assertFails(updateDoc(doc(as(env, 'bob'), 'households/h1/members/bob'), { role: 'owner' }));
  });
  test('member cannot change joinedAt or invite', async () => {
    await assertFails(updateDoc(doc(as(env, 'bob'), 'households/h1/members/bob'), { joinedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(as(env, 'bob'), 'households/h1/members/bob'), { invite: 'AAAAAAAAAAAAAAAAAAAAAAAAA2' }));
  });
  test('member cannot write another member\'s doc, not even the owner', async () => {
    await assertFails(updateDoc(doc(as(env, 'bob'), 'households/h1/members/alice'), { labels: [] }));
    await assertFails(updateDoc(doc(as(env, 'alice'), 'households/h1/members/bob'), { labels: [] }));
  });
  for (const [field, value] of Object.entries(FORBIDDEN)) {
    test(`member doc refuses forbidden field ${field}`, async () => {
      await assertFails(updateDoc(doc(as(env, 'bob'), 'households/h1/members/bob'), { [field]: value }));
    });
  }
  test('member doc refuses reasons and screening-like extras', async () => {
    await assertFails(updateDoc(doc(as(env, 'bob'), 'households/h1/members/bob'), { reasons: ['pregnant'] }));
    await assertFails(updateDoc(doc(as(env, 'bob'), 'households/h1/members/bob'), { numbersOff: true }));
  });
  test('labels must be a short list', async () => {
    await assertFails(updateDoc(doc(as(env, 'bob'), 'households/h1/members/bob'), { labels: 'no peanuts' }));
    await assertFails(
      updateDoc(doc(as(env, 'bob'), 'households/h1/members/bob'), { labels: Array.from({ length: 13 }, (_, i) => `l${i}`) }),
    );
  });
  test('name and initials are bounded text', async () => {
    await assertFails(updateDoc(doc(as(env, 'bob'), 'households/h1/members/bob'), { name: '' }));
    await assertFails(updateDoc(doc(as(env, 'bob'), 'households/h1/members/bob'), { initials: 'ABCD' }));
  });
});

describe('leave and removal', () => {
  test('a member leaves (deletes own doc)', async () => {
    await assertSucceeds(deleteDoc(doc(as(env, 'bob'), 'households/h1/members/bob')));
  });
  test('the owner may leave too', async () => {
    await assertSucceeds(deleteDoc(doc(as(env, 'alice'), 'households/h1/members/alice')));
  });
  test('owner removes another member', async () => {
    await assertSucceeds(removeBatch(as(env, 'alice'), 'h1', 'bob'));
  });
  test('non-owner cannot remove another member', async () => {
    await put(env, 'households/h1/members/erin', { ...member('adult'), joinedAt: Timestamp.now(), consentAt: Timestamp.now() });
    await assertFails(deleteDoc(doc(as(env, 'bob'), 'households/h1/members/erin')));
    await assertFails(deleteDoc(doc(as(env, 'bob'), 'households/h1/members/alice')));
  });
  test('owner of another household cannot remove members here', async () => {
    await assertFails(deleteDoc(doc(as(env, 'dave'), 'households/h1/members/bob')));
  });
  test('non-member cannot remove anyone', async () => {
    await assertFails(deleteDoc(doc(as(env, 'carol'), 'households/h1/members/bob')));
  });
  test('a removed member loses access to every household doc', async () => {
    await assertSucceeds(getDoc(doc(as(env, 'bob'), 'households/h1/list/milk')));
    await assertSucceeds(removeBatch(as(env, 'alice'), 'h1', 'bob'));
    const bob = as(env, 'bob');
    await assertFails(getDoc(doc(bob, 'households/h1')));
    await assertFails(getDocs(collection(bob, 'households/h1/members')));
    await assertFails(getDocs(collection(bob, 'households/h1/list')));
    await assertFails(getDocs(collection(bob, 'households/h1/pantry')));
    await assertFails(getDocs(collection(bob, 'households/h1/plan')));
    await assertFails(getDocs(collection(bob, 'households/h1/eaters')));
    await assertFails(updateDoc(doc(bob, 'households/h1/list/milk'), { ticked: true, updatedAt: serverTimestamp() }));
  });
  test('an owner who left cannot come back as owner without an invite', async () => {
    const alice = as(env, 'alice');
    await assertSucceeds(deleteDoc(doc(alice, 'households/h1/members/alice')));
    await assertFails(setDoc(doc(alice, 'households/h1/members/alice'), member('owner')));
  });
  test('a removed member cannot write their doc back without a valid invite', async () => {
    await assertSucceeds(removeBatch(as(env, 'alice'), 'h1', 'bob'));
    const back = member('adult');
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/members/bob'), back));
  });
  test('a member who left loses access the same way', async () => {
    await assertSucceeds(deleteDoc(doc(as(env, 'bob'), 'households/h1/members/bob')));
    await assertFails(getDoc(doc(as(env, 'bob'), 'households/h1')));
    await assertFails(getDocs(collection(as(env, 'bob'), 'households/h1/list')));
  });
});

// Shared household docs: list, pantry, plan, eater cards. Members only; allow-listed fields only, so no
// intake numbers and no who-added / who-ticked field (0013 Q11; 0014 decisions 2, 3, 8; research 3.4, 3.5).
import { after, before, beforeEach, describe, test } from 'node:test';
import { collection, deleteDoc, doc, getDoc, getDocs, serverTimestamp, setDoc, Timestamp, updateDoc } from 'firebase/firestore';
import {
  FORBIDDEN,
  anon,
  as,
  assertFails,
  assertSucceeds,
  eaterCard,
  listItem,
  makeEnv,
  pantryItem,
  planEntry,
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

// One table drives the common allow/deny cases for every shared collection.
const kinds = [
  { coll: 'list', existing: 'milk', make: () => listItem() },
  { coll: 'pantry', existing: 'rice', make: () => pantryItem() },
  { coll: 'plan', existing: 'p1', make: () => planEntry() },
  { coll: 'eaters', existing: 'kid1', make: (uid) => eaterCard(uid) },
];

for (const { coll, existing, make } of kinds) {
  describe(`households/{hid}/${coll}`, () => {
    test('members read and list', async () => {
      await assertSucceeds(getDoc(doc(as(env, 'bob'), `households/h1/${coll}/${existing}`)));
      await assertSucceeds(getDocs(collection(as(env, 'alice'), `households/h1/${coll}`)));
    });
    test('non-member cannot read or list', async () => {
      await assertFails(getDoc(doc(as(env, 'carol'), `households/h1/${coll}/${existing}`)));
      await assertFails(getDocs(collection(as(env, 'carol'), `households/h1/${coll}`)));
    });
    test('a member of another household cannot read or list', async () => {
      await assertFails(getDoc(doc(as(env, 'dave'), `households/h1/${coll}/${existing}`)));
      await assertFails(getDocs(collection(as(env, 'dave'), `households/h1/${coll}`)));
    });
    test('signed-out cannot read', async () => {
      await assertFails(getDoc(doc(anon(env), `households/h1/${coll}/${existing}`)));
    });
    test('members create and overwrite', async () => {
      await assertSucceeds(setDoc(doc(as(env, 'bob'), `households/h1/${coll}/new1`), make('bob')));
      await assertSucceeds(setDoc(doc(as(env, 'alice'), `households/h1/${coll}/${existing}`), make('alice')));
    });
    test('non-member and other household cannot write', async () => {
      await assertFails(setDoc(doc(as(env, 'carol'), `households/h1/${coll}/new1`), make('carol')));
      await assertFails(setDoc(doc(as(env, 'dave'), `households/h1/${coll}/new1`), make('dave')));
      await assertFails(setDoc(doc(anon(env), `households/h1/${coll}/new1`), make('x')));
    });
    test('members delete; non-members cannot', async () => {
      await assertFails(deleteDoc(doc(as(env, 'carol'), `households/h1/${coll}/${existing}`)));
      await assertFails(deleteDoc(doc(as(env, 'dave'), `households/h1/${coll}/${existing}`)));
      await assertSucceeds(deleteDoc(doc(as(env, 'bob'), `households/h1/${coll}/${existing}`)));
    });
    for (const [field, value] of Object.entries(FORBIDDEN)) {
      test(`refuses forbidden field ${field} (create and update)`, async () => {
        await assertFails(setDoc(doc(as(env, 'bob'), `households/h1/${coll}/new1`), { ...make('bob'), [field]: value }));
        await assertFails(
          setDoc(doc(as(env, 'bob'), `households/h1/${coll}/${existing}`), { ...make('bob'), [field]: value }),
        );
      });
    }
    test('refuses other intake-number spellings', async () => {
      for (const field of ['calories', 'protein', 'portion', 'eatenBy', 'createdBy', 'updatedBy']) {
        await assertFails(setDoc(doc(as(env, 'bob'), `households/h1/${coll}/new1`), { ...make('bob'), [field]: 1 }));
      }
    });
    test('refuses a doc with a required field missing', async () => {
      const d = make('bob');
      delete d[Object.keys(d)[0]];
      await assertFails(setDoc(doc(as(env, 'bob'), `households/h1/${coll}/new1`), d));
    });
  });
}

describe('shopping list specifics', () => {
  const p = 'households/h1/list/milk';
  test('ticking is a plain bool, idempotent', async () => {
    await assertSucceeds(updateDoc(doc(as(env, 'bob'), p), { ticked: true, updatedAt: serverTimestamp() }));
    await assertSucceeds(updateDoc(doc(as(env, 'alice'), p), { ticked: true, updatedAt: serverTimestamp() }));
  });
  test('a tick without fresh server time is refused', async () => {
    await assertFails(updateDoc(doc(as(env, 'bob'), p), { ticked: true }));
    await assertFails(updateDoc(doc(as(env, 'bob'), p), { ticked: true, updatedAt: Timestamp.now() }));
  });
  test('ticked must be a bool (no name smuggled in)', async () => {
    await assertFails(updateDoc(doc(as(env, 'bob'), p), { ticked: 'bob', updatedAt: serverTimestamp() }));
  });
  test('price is optional, an integer in bani, or null', async () => {
    const noPrice = listItem();
    delete noPrice.price;
    await assertSucceeds(setDoc(doc(as(env, 'bob'), 'households/h1/list/n1'), noPrice));
    await assertSucceeds(setDoc(doc(as(env, 'bob'), 'households/h1/list/n2'), listItem({ price: null })));
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/list/n3'), listItem({ price: 8.99 })));
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/list/n4'), listItem({ price: -1 })));
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/list/n5'), listItem({ price: '8,99 lei' })));
  });
  test('soft delete (deleted: true) is allowed', async () => {
    await assertSucceeds(updateDoc(doc(as(env, 'bob'), p), { deleted: true, updatedAt: serverTimestamp() }));
  });
  test('bounded text', async () => {
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/list/n1'), listItem({ name: '' })));
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/list/n1'), listItem({ amount: 'x'.repeat(41) })));
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/list/n1'), listItem({ amount: 2 })));
  });
});

describe('pantry specifics', () => {
  test('state is have, low or out', async () => {
    for (const state of ['have', 'low', 'out']) {
      await assertSucceeds(setDoc(doc(as(env, 'bob'), 'households/h1/pantry/n1'), pantryItem({ state })));
    }
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/pantry/n1'), pantryItem({ state: 'eaten' })));
  });
  test('updatedAt must be server time', async () => {
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/pantry/n1'), pantryItem({ updatedAt: Timestamp.now() })));
  });
});

describe('plan specifics', () => {
  test('slot is a meal slot', async () => {
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/plan/n1'), planEntry({ slot: 'brunch' })));
  });
  test('date is YYYY-MM-DD', async () => {
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/plan/n1'), planEntry({ date: '20.12.2026' })));
  });
  test('servings is a positive, bounded number', async () => {
    await assertSucceeds(setDoc(doc(as(env, 'bob'), 'households/h1/plan/n1'), planEntry({ servings: 2.5 })));
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/plan/n1'), planEntry({ servings: 0 })));
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/plan/n1'), planEntry({ servings: 51 })));
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/plan/n1'), planEntry({ servings: '4' })));
  });
  test('per-person portions cannot be written', async () => {
    await assertFails(
      setDoc(doc(as(env, 'bob'), 'households/h1/plan/n1'), planEntry({ portions: { alice: 1.5, bob: 1 } })),
    );
  });
  test('eaters must be a list', async () => {
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/plan/n1'), planEntry({ eaters: 'alice' })));
  });
});

describe('eater card consent', () => {
  test('a member writes a card confirming consent as themself, stamped now', async () => {
    await assertSucceeds(setDoc(doc(as(env, 'bob'), 'households/h1/eaters/kid2'), eaterCard('bob')));
  });
  test('consent fields are required', async () => {
    const noBy = eaterCard('bob');
    delete noBy.consentBy;
    const noAt = eaterCard('bob');
    delete noAt.consentAt;
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/eaters/kid2'), noBy));
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/eaters/kid2'), noAt));
  });
  test('cannot confirm consent in someone else\'s name', async () => {
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/eaters/kid2'), eaterCard('alice')));
  });
  test('consentAt must be stamped by the server', async () => {
    await assertFails(
      setDoc(doc(as(env, 'bob'), 'households/h1/eaters/kid2'), eaterCard('bob', { consentAt: Timestamp.now() })),
    );
  });
  test('editing a card re-confirms consent as the editor', async () => {
    const p = 'households/h1/eaters/kid1';
    await assertFails(updateDoc(doc(as(env, 'bob'), p), { allergies: ['milk'] }));
    await assertSucceeds(
      updateDoc(doc(as(env, 'bob'), p), { allergies: ['milk'], consentBy: 'bob', consentAt: serverTimestamp() }),
    );
  });
  test('food facts only: no logs, weight, numbers or screening', async () => {
    for (const field of ['weight', 'height', 'kcal', 'logs', 'screening', 'conditions', 'medicines']) {
      await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/eaters/kid2'), { ...eaterCard('bob'), [field]: 1 }));
    }
  });
  test('field types', async () => {
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/eaters/kid2'), eaterCard('bob', { fasting: 'yes' })));
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/eaters/kid2'), eaterCard('bob', { allergies: 'peanuts' })));
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/eaters/kid2'), eaterCard('bob', { nickname: '' })));
    await assertFails(setDoc(doc(as(env, 'bob'), 'households/h1/eaters/kid2'), eaterCard('bob', { ageBand: 7 })));
  });
});

describe('closed paths', () => {
  test('unknown household subcollections are closed to members', async () => {
    await assertFails(setDoc(doc(as(env, 'alice'), 'households/h1/meals/m1'), { name: 'x' }));
    await assertFails(getDocs(collection(as(env, 'alice'), 'households/h1/meals')));
  });
  test('unknown top-level collections are closed', async () => {
    await assertFails(setDoc(doc(as(env, 'alice'), 'stuff/x'), { a: 1 }));
    await assertFails(getDoc(doc(as(env, 'alice'), 'stuff/x')));
  });
});

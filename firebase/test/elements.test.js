// Review round 2: the shared-doc allow-lists also hold INSIDE list fields and free-text fields. Before this, the
// rules checked only top-level keys and list sizes, so a modified client could put an intake number, a screening
// result or an added-by field inside members.labels, eaters.allergies/avoid or plan.eaters, and an exact age in
// eaters.ageBand (0013 Q11; 0014 decisions 2, 3 and 8; research/household/README.md section 3.5).
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import { after, before, beforeEach, describe, test } from 'node:test';
import assert from 'node:assert/strict';
import { Timestamp, doc, setDoc, updateDoc } from 'firebase/firestore';
import { FORBIDDEN, as, assertFails, assertSucceeds, eaterCard, makeEnv, planEntry, seed } from './helpers.js';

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

// assertFails, naming the element when the write went through.
async function refused(write, field, bad) {
  try {
    await assertFails(write);
  } catch (e) {
    throw new Error(`${field} took ${JSON.stringify(bad).slice(0, 60)}`);
  }
}

const bobMember = () => doc(as(env, 'bob'), 'households/h1/members/bob');
const bobCard = () => doc(as(env, 'bob'), 'households/h1/eaters/kid2');
const bobPlan = () => doc(as(env, 'bob'), 'households/h1/plan/n1');

// Elements that must never get into a shared list: a FORBIDDEN-style map, a bare number, a very long string.
const sneaky = [
  { ...FORBIDDEN },
  { kcal: 520, weightKg: 72.5, screening: 'scoff:2', addedBy: 'alice' },
  1800,
  72.5,
  -3,
  1e21,
  true,
  null,
  Timestamp.fromMillis(Date.UTC(2019, 2, 7)),
  'x'.repeat(100000),
];

describe('member labels come only from the app\'s fixed options', () => {
  test('the options are accepted', async () => {
    await assertSucceeds(updateDoc(bobMember(), { labels: ['Personal rule', 'No peanuts', 'Meat-free days'] }));
    await assertSucceeds(updateDoc(bobMember(), { labels: [] }));
  });
  test('maps, numbers, long text and free wording are refused inside labels', async () => {
    for (const bad of [...sneaky, 'weight 72.5kg', 'Fasting days', 'no peanuts']) {
      await assertFails(updateDoc(bobMember(), { labels: ['No peanuts', bad] }));
    }
  });
  test('the rules list matches the app\'s options word for word', () => {
    const dart = readFileSync(join(here, '..', '..', 'packages', 'sync', 'lib', 'src', 'household.dart'), 'utf8');
    const rules = readFileSync(join(here, '..', 'firestore.rules'), 'utf8');
    const dartList = (name) => {
      const m = dart.match(new RegExp(`const ${name} = \\[([\\s\\S]*?)\\];`));
      assert.ok(m, `${name} not found in household.dart`);
      const body = m[1].replace(/\/\/.*$/gm, '');
      return [...body.matchAll(/'((?:[^'\\]|\\.)*)'|"([^"]*)"/g)].map((x) => (x[1] ?? x[2]).replace(/\\'/g, "'"));
    };
    const rulesList = (fn) => {
      const m = rules.match(new RegExp(`function ${fn}\\(\\) \\{\\s*return \\[([\\s\\S]*?)\\];`));
      assert.ok(m, `${fn} not found in firestore.rules`);
      return [...m[1].matchAll(/"([^"]*)"|'([^']*)'/g)].map((x) => x[1] ?? x[2]);
    };
    assert.deepEqual(rulesList('householdLabels'), [...dartList('neutralHouseholdLabels'), ...dartList('specificHouseholdLabels')]);
    assert.deepEqual(rulesList('eaterAgeBands'), dartList('eaterAgeBands'));
  });
});

describe('eater cards: a band, not an age; allergies and skips are short lines of text', () => {
  test('the four bands are accepted', async () => {
    for (const band of ['0-4', '5-9', '10-15', '16+']) {
      await assertSucceeds(setDoc(bobCard(), eaterCard('bob', { ageBand: band })));
    }
  });
  test('an exact age or a weight in ageBand is refused', async () => {
    for (const band of ['7y3m 24.5kg', '7', '7 years', '5-10']) {
      await assertFails(setDoc(bobCard(), eaterCard('bob', { ageBand: band })));
    }
  });
  test('allergies and skips: plain text items are accepted', async () => {
    await assertSucceeds(setDoc(bobCard(), eaterCard('bob', { allergies: ['peanuts', 'egg', 'alune', 'E220'], avoid: [] })));
    await assertSucceeds(setDoc(bobCard(), eaterCard('bob', { allergies: ['2 eggs', 'y'.repeat(60)] })));
    await assertSucceeds(setDoc(bobCard(), eaterCard('bob', { allergies: [], avoid: ['raw onion', 'ceapă crudă'] })));
  });
  test('maps, numbers, empty and very long items are refused inside allergies and skips', async () => {
    for (const bad of [...sneaky, '', 'y'.repeat(61), '1800', '72.5']) {
      await refused(setDoc(bobCard(), eaterCard('bob', { allergies: ['peanuts', bad] })), 'allergies', bad);
      await refused(setDoc(bobCard(), eaterCard('bob', { avoid: [bad] })), 'avoid', bad);
    }
  });
});

describe('plan eaters are ids only', () => {
  test('member and eater-card ids are accepted', async () => {
    await assertSucceeds(setDoc(bobPlan(), planEntry({ eaters: ['alice', 'kid1', 'emq8x2_a-b'] })));
    await assertSucceeds(setDoc(bobPlan(), planEntry({ eaters: [] })));
  });
  test('maps, numbers and text are refused inside plan eaters', async () => {
    for (const bad of [{ uid: 'bob', kcal: 900, addedBy: 'bob' }, ...sneaky, 'bob 900 kcal', '', '900', 'z'.repeat(129)]) {
      await refused(setDoc(bobPlan(), planEntry({ eaters: ['alice', bad] })), 'plan eaters', bad);
    }
  });
});

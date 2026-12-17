// The same contract for both stores: MemoryStore (tests) and D1Store (the
// deployed Worker), the latter over node:sqlite with the real schema.sql.
import assert from 'node:assert/strict';
import { describe, test } from 'node:test';

import { D1Store, MAX_SUBSCRIPTIONS, MemoryStore } from '../src/store.js';
import { defaultSettings } from '../src/validate.js';
import { sqliteD1 } from './helpers.js';

const sub = (n) => ({ endpoint: `https://fcm.googleapis.com/fcm/send/${n}`, p256dh: `p${n}`, auth: `a${n}` });
const settings = defaultSettings('Europe/Bucharest');

for (const [name, make] of [
  ['MemoryStore', () => new MemoryStore()],
  ['D1Store (node:sqlite)', () => new D1Store(sqliteD1())],
]) {
  describe(name, () => {
    test('person: put keeps the first since, updates settings and seenAt', async () => {
      const s = make();
      assert.equal(await s.getPerson('p1'), null);
      await s.putPerson({ pid: 'p1', settings, since: '2026-12-01', nowMs: 1 });
      await s.putPerson({ pid: 'p1', settings: { ...settings, budget: 2 }, since: '2026-12-16', nowMs: 2 });
      const p = await s.getPerson('p1');
      assert.equal(p.since, '2026-12-01');
      assert.equal(p.settings.budget, 2);
      assert.equal(p.seenAt, 2);
      await s.touch('p1', 3);
      assert.equal((await s.getPerson('p1')).seenAt, 3);
    });

    test('subscriptions: upsert by endpoint, capped per person, moved between people', async () => {
      const s = make();
      await s.putPerson({ pid: 'p1', settings, since: '2026-12-01', nowMs: 1 });
      for (let i = 0; i < MAX_SUBSCRIPTIONS + 2; i++) await s.addSubscription('p1', sub(i), 10 + i);
      assert.equal(await s.countSubscriptions('p1'), MAX_SUBSCRIPTIONS);
      const kept = (await s.subscriptionsFor(['p1'])).get('p1').map((x) => x.endpoint);
      assert.ok(!kept.includes(sub(0).endpoint) && !kept.includes(sub(1).endpoint), 'the oldest are dropped');
      // The same browser signed in as someone else: the endpoint moves.
      await s.putPerson({ pid: 'p2', settings, since: '2026-12-01', nowMs: 1 });
      await s.addSubscription('p2', sub(6), 100);
      assert.equal(await s.countSubscriptions('p1'), MAX_SUBSCRIPTIONS - 1);
      assert.equal(await s.countSubscriptions('p2'), 1);
      assert.equal(await s.removeSubscription('p1', sub(6).endpoint), false, 'nobody removes another person’s device');
      assert.equal(await s.removeSubscription('p2', sub(6).endpoint), true);
      await s.removeEndpoint(sub(5).endpoint);
      assert.equal(await s.countSubscriptions('p1'), MAX_SUBSCRIPTIONS - 2);
    });

    test('review: lastLog only moves forward (settings refresh or noteLog), other settings untouched', async () => {
      const s = make();
      await s.putPerson({ pid: 'p1', settings: { ...settings, lastLog: '2026-12-15' }, since: '2026-12-01', nowMs: 1 });
      // A device that has not synced yet sends an older lastLog, or none.
      await s.putPerson({ pid: 'p1', settings: { ...settings, budget: 2, lastLog: '2026-12-10' }, since: 'x', nowMs: 2 });
      assert.equal((await s.getPerson('p1')).settings.lastLog, '2026-12-15');
      assert.equal((await s.getPerson('p1')).settings.budget, 2);
      await s.putPerson({ pid: 'p1', settings: { ...settings, budget: 3, lastLog: null }, since: 'x', nowMs: 3 });
      assert.equal((await s.getPerson('p1')).settings.lastLog, '2026-12-15');
      await s.putPerson({ pid: 'p1', settings: { ...settings, budget: 3, lastLog: '2026-12-16' }, since: 'x', nowMs: 4 });
      assert.equal((await s.getPerson('p1')).settings.lastLog, '2026-12-16');
      await s.noteLog('p1', '2026-12-14', 5);
      assert.equal((await s.getPerson('p1')).settings.lastLog, '2026-12-16');
      await s.noteLog('p1', '2026-12-17', 6);
      const p = await s.getPerson('p1');
      assert.equal(p.settings.lastLog, '2026-12-17');
      assert.equal(p.settings.budget, 3);
      assert.equal(p.seenAt, 6);
      assert.deepEqual(Object.keys(p.settings).sort(), Object.keys(settings).sort());
      await s.noteLog('nobody', '2026-12-17', 7);
      assert.equal(await s.getPerson('nobody'), null);
    });

    test('ownerOf names the person a device belongs to', async () => {
      const s = make();
      assert.equal(await s.ownerOf(sub(1).endpoint), null);
      await s.addSubscription('p1', sub(1), 1);
      assert.equal(await s.ownerOf(sub(1).endpoint), 'p1');
    });

    test('listPeople returns only people with a device', async () => {
      const s = make();
      await s.putPerson({ pid: 'p1', settings, since: '2026-12-01', nowMs: 1 });
      await s.putPerson({ pid: 'p2', settings, since: '2026-12-01', nowMs: 1 });
      await s.addSubscription('p2', sub(1), 1);
      assert.deepEqual((await s.listPeople()).map((p) => p.pid), ['p2']);
      assert.deepEqual((await s.listPeople())[0].settings, settings);
    });

    test('claim is once only; release lets it be claimed again', async () => {
      const s = make();
      assert.equal(await s.claim('p1', '2026-12-16', 'capture:dinner', 1), true);
      assert.equal(await s.claim('p1', '2026-12-16', 'capture:dinner', 2), false);
      assert.deepEqual(await s.history('2026-12-16'), [{ pid: 'p1', date: '2026-12-16', key: 'capture:dinner' }]);
      assert.deepEqual(await s.history('2026-12-17'), []);
      await s.release('p1', '2026-12-16', 'capture:dinner');
      assert.equal(await s.claim('p1', '2026-12-16', 'capture:dinner', 3), true);
    });

    test('skips are idempotent and read from a date', async () => {
      const s = make();
      await s.addSkip('p1', '2026-12-16', 'capture');
      await s.addSkip('p1', '2026-12-16', 'capture');
      await s.addSkip('p1', '2026-12-14', 'all');
      assert.deepEqual(await s.skipsFrom('2026-12-15'), [{ pid: 'p1', date: '2026-12-16', slot: 'capture' }]);
    });

    test('deletePerson removes everything held about them, and only them', async () => {
      const s = make();
      for (const pid of ['p1', 'p2']) {
        await s.putPerson({ pid, settings, since: '2026-12-01', nowMs: 1 });
        await s.addSubscription(pid, sub(pid), 1);
        await s.addSkip(pid, '2026-12-16', 'capture');
        await s.claim(pid, '2026-12-16', 'capture:dinner', 1);
      }
      await s.deletePerson('p1');
      assert.deepEqual(await s.dump('p1'), { person: null, subs: [], skips: [], sent: [] });
      const other = await s.dump('p2');
      assert.ok(other.person && other.subs.length === 1 && other.skips.length === 1 && other.sent.length === 1);
    });

    test('deletePerson with keepSent keeps only the sent log (review round 2)', async () => {
      const s = make();
      await s.putPerson({ pid: 'p1', settings, since: '2026-12-01', nowMs: 1 });
      await s.addSubscription('p1', sub('p1'), 1);
      await s.addSkip('p1', '2026-12-16', 'capture');
      await s.claim('p1', '2026-12-16', 'capture:dinner', 1);
      await s.deletePerson('p1', { keepSent: true });
      const left = await s.dump('p1');
      assert.equal(left.person, null);
      assert.deepEqual(left.subs, []);
      assert.deepEqual(left.skips, []);
      assert.equal(left.sent.length, 1);
      assert.deepEqual(await s.history('2026-12-16'), [{ pid: 'p1', date: '2026-12-16', key: 'capture:dinner' }]);
    });

    test('prune drops old rows and people not seen for long', async () => {
      const s = make();
      await s.putPerson({ pid: 'old', settings, since: '2026-09-01', nowMs: 100 });
      await s.addSubscription('old', sub('old'), 100);
      await s.putPerson({ pid: 'new', settings, since: '2026-12-01', nowMs: 10_000 });
      await s.addSubscription('new', sub('new'), 10_000);
      await s.addSkip('new', '2026-10-01', 'all');
      await s.addSkip('new', '2026-12-16', 'all');
      await s.claim('new', '2026-10-01', 'capture:dinner', 1);
      await s.claim('new', '2026-12-16', 'capture:dinner', 1);
      await s.prune({ beforeDate: '2026-11-11', staleBeforeMs: 5_000 });
      assert.deepEqual(await s.dump('old'), { person: null, subs: [], skips: [], sent: [] });
      const n = await s.dump('new');
      assert.deepEqual(n.skips.map((x) => x.date), ['2026-12-16']);
      assert.deepEqual(n.sent.map((x) => x.date), ['2026-12-16']);
      assert.equal(n.subs.length, 1);
    });
  });
}

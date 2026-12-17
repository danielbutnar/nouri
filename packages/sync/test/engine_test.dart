// The sync engine against an in-memory server with Firestore's precondition semantics (MemorySyncRemote), with
// several simulated devices. The same scenarios run against the real emulator in sync_emulator_test.dart.
import 'dart:convert';

import 'package:nouri_sync/nouri_sync.dart';
import 'package:test/test.dart';

const versions = {
  'profile': 1,
  'today': 1,
  'plan': 1,
  'settings': 3,
  'chat': 3,
  'days': 1,
  'safety': 1,
  'dictationHint': 1,
  'water': 1,
};

const everyday = SyncConsent(everyday: true);
const everything = SyncConsent(everyday: true, health: true);

class Device {
  final String name;
  final MemorySyncRemote server;
  final store = MemorySyncStore();
  late SyncEngine engine;

  Device(this.name, this.server, {SyncConsent consent = everyday, Map<String, int> versions = versions}) {
    engine = SyncEngine(
      remote: server,
      store: store,
      policy: SyncPolicy.nouri(versions: versions),
      consent: consent,
      pullOverlap: Duration.zero,
    );
  }

  Future<void> save(String key, Map<String, Object?> data, {int version = 1}) async {
    await store.writeRecord(key, jsonEncode({'version': version, 'savedAt': '$name-save', 'data': data}));
    await engine.markDirty(key);
  }

  Map<String, Object?>? data(String key) {
    final text = store.readRecord(key);
    return text == null ? null : (jsonDecode(text) as Map)['data'] as Map<String, Object?>;
  }

  int? version(String key) {
    final text = store.readRecord(key);
    return text == null ? null : (jsonDecode(text) as Map)['version'] as int;
  }

  Future<SyncReport> sync() => engine.sync();
}

Map<String, Object?>? serverData(MemorySyncRemote server, String key) {
  final d = server.docs[key];
  if (d == null || d.data.isEmpty) return null;
  return jsonDecode(d.data) as Map<String, Object?>;
}

const profile = {
  'name': 'Ana',
  'city': 'Cluj',
  'consent': {'body': true, 'conditionsAndMedicines': true},
  'heightCm': 168.0,
  'weightKg': 61.5,
  'conditions': ['diabetes2'],
  'medicines': ['metformin'],
  'pregnancy': 'no',
  'fasting': 'orthodox',
  'goals': ['energy'],
};

void main() {
  late MemorySyncRemote server;
  setUp(() => server = MemorySyncRemote());

  group('push', () {
    test('first sync pushes every syncable record in one commit; an idle sync writes nothing', () async {
      final a = Device('a', server);
      await a.save('today', {'meals': []});
      await a.save('plan', {'days': 7});
      await a.save('settings', {'numbers': true}, version: 3);
      final r = await a.sync();
      expect(r.outcome, SyncOutcome.ok);
      expect(r.writes, 3);
      expect(server.writes, 3);
      expect(server.docs.keys, unorderedEquals(['today', 'plan', 'settings']));
      expect(server.docs['settings']!.version, 3);

      final idle = await a.sync();
      expect(idle.outcome, SyncOutcome.ok);
      expect(idle.writes, 0);
      expect(server.writes, 3);
      expect(a.engine.pendingKeys, isEmpty);
    });

    test('a save of unchanged data (only savedAt differs) is not pushed again', () async {
      final a = Device('a', server);
      await a.save('plan', {'days': 7});
      await a.sync();
      await a.store.writeRecord(
        'plan',
        jsonEncode({
          'version': 1,
          'savedAt': 'later',
          'data': {'days': 7},
        }),
      );
      await a.engine.markDirty('plan');
      final r = await a.sync();
      expect(r.writes, 0);
      expect(a.store.readMeta('plan')!.dirty, isFalse);
    });

    test('writes are batched by the server limit', () async {
      server = MemorySyncRemote(maxBatch: 2);
      final a = Device('a', server);
      for (final key in ['today', 'plan', 'water']) {
        await a.save(key, {'k': key});
      }
      await a.save('settings', {'k': 's'}, version: 3);
      await a.save('profile', {'name': 'A'});
      final r = await a.sync();
      expect(r.writes, 5);
      expect(server.docs.length, 5);
    });

    test('device-only and unclassified keys never reach the server', () async {
      final a = Device('a', server, consent: everything, versions: {...versions, 'mystery': 1});
      await a.save('safety', {'emergency': true});
      await a.save('dictationHint', {'seen': true});
      await a.save('mystery', {'x': 1});
      await a.save('account', {'methods': {}});
      final r = await a.sync();
      expect(r.writes, 0);
      expect(server.docs, isEmpty);
    });

    test('a key without a known version is not synced', () async {
      final a = Device('a', server, versions: const {'today': 1});
      await a.save('plan', {'days': 7});
      expect((await a.sync()).writes, 0);
    });

    test('sync consent off: nothing read or written', () async {
      final a = Device('a', server, consent: SyncConsent.off);
      await a.save('plan', {'days': 7});
      final r = await a.sync();
      expect(r.outcome, SyncOutcome.disabled);
      expect(server.writes + server.reads, 0);
    });

    test('a record over the server limit is reported, not pushed', () async {
      final a = Device('a', server);
      await a.save('plan', {'big': 'x' * (SyncEngine.maxDataLength + 1)});
      await a.save('today', {'meals': []});
      final r = await a.sync();
      expect(r.tooLarge, ['plan']);
      expect(server.docs.keys, ['today']);
    });
  });

  group('two devices', () {
    group('a one-day record across midnight (review round 1)', () {
      const lunch = {'dish': 'ciorba', 'time': '13:00'};
      const dinner = {'dish': 'tocana', 'time': '23:40'};
      const breakfast = {'dish': 'omleta', 'time': '08:00'};

      test("yesterday's late dinner never lands on another phone's new day", () async {
        final a = Device('a', server), b = Device('b', server);
        await a.save('today', {'date': '2026-12-16', 'lunch': lunch});
        await a.sync();
        await b.sync();
        await a.save('today', {'date': '2026-12-16', 'lunch': lunch, 'dinner': dinner});
        await b.save('today', {'date': '2026-12-17', 'breakfast': breakfast});
        await b.sync();
        await a.sync();
        await b.sync();
        expect(a.data('today'), {'date': '2026-12-17', 'breakfast': breakfast});
        expect(b.data('today'), {'date': '2026-12-17', 'breakfast': breakfast});
        expect(serverData(server, 'today'), {'date': '2026-12-17', 'breakfast': breakfast});
      });

      test("the new day's breakfast is kept when the old day reaches the server first", () async {
        final a = Device('a', server), b = Device('b', server);
        await a.save('today', {'date': '2026-12-16', 'lunch': lunch});
        await a.sync();
        await b.sync();
        await b.save('today', {'date': '2026-12-17', 'breakfast': breakfast});
        await a.save('today', {'date': '2026-12-16', 'lunch': lunch, 'dinner': dinner});
        await a.sync();
        await b.sync();
        await a.sync();
        expect(b.data('today'), {'date': '2026-12-17', 'breakfast': breakfast});
        expect(a.data('today'), {'date': '2026-12-17', 'breakfast': breakfast});
      });

      test('the same day still merges field by field', () async {
        final a = Device('a', server), b = Device('b', server);
        await a.save('today', {'date': '2026-12-17'});
        await a.sync();
        await b.sync();
        await a.save('today', {'date': '2026-12-17', 'breakfast': breakfast});
        await b.save('today', {'date': '2026-12-17', 'lunch': lunch});
        await a.sync();
        await b.sync();
        await a.sync();
        expect(a.data('today'), {'date': '2026-12-17', 'breakfast': breakfast, 'lunch': lunch});
      });
    });

    test('a record from one device arrives on another', () async {
      final a = Device('a', server), b = Device('b', server);
      await a.save('plan', {'days': 7});
      await a.sync();
      final r = await b.sync();
      expect(r.changedLocally, ['plan']);
      expect(r.writes, 0);
      expect(b.data('plan'), {'days': 7});
      expect((await b.sync()).writes, 0);
      expect((await a.sync()).writes, 0);
    });

    test('offline edits of different fields on both devices: nothing is lost', () async {
      final a = Device('a', server), b = Device('b', server);
      await a.save('settings', {'numbers': true, 'language': 'ro', 'store': 'lidl'}, version: 3);
      await a.sync();
      await b.sync();
      // Both offline: A changes language, B changes store.
      await a.save('settings', {'numbers': true, 'language': 'en', 'store': 'lidl'}, version: 3);
      await b.save('settings', {'numbers': true, 'language': 'ro', 'store': 'kaufland'}, version: 3);
      await a.sync();
      final rb = await b.sync();
      expect(rb.changedLocally, ['settings']);
      expect(b.data('settings'), {'numbers': true, 'language': 'en', 'store': 'kaufland'});
      await a.sync();
      expect(a.data('settings'), {'numbers': true, 'language': 'en', 'store': 'kaufland'});
      expect(serverData(server, 'settings'), {'numbers': true, 'language': 'en', 'store': 'kaufland'});
      // Converged: idle from here.
      expect((await a.sync()).writes + (await b.sync()).writes, 0);
    });

    test('offline edits of the same field: the device that syncs last wins, the same on every device', () async {
      final a = Device('a', server), b = Device('b', server);
      await a.save('settings', {'store': 'lidl'}, version: 3);
      await a.sync();
      await b.sync();
      await a.save('settings', {'store': 'mega'}, version: 3);
      await b.save('settings', {'store': 'kaufland'}, version: 3);
      await a.sync();
      await b.sync(); // B arrives last.
      await a.sync();
      expect(a.data('settings'), {'store': 'kaufland'});
      expect(b.data('settings'), {'store': 'kaufland'});
      expect(serverData(server, 'settings'), {'store': 'kaufland'});
    });

    test('first sync of a device that already has data: union, its own values win where both differ', () async {
      final a = Device('a', server), b = Device('b', server);
      await a.save('settings', {'store': 'lidl', 'language': 'ro'}, version: 3);
      await a.sync();
      await b.save('settings', {'store': 'mega', 'numbers': false}, version: 3);
      await b.sync();
      expect(b.data('settings'), {'store': 'mega', 'numbers': false, 'language': 'ro'});
      await a.sync();
      expect(a.data('settings'), b.data('settings'));
    });

    test('three devices editing lists of meals offline converge without loss', () async {
      final devices = [Device('a', server), Device('b', server), Device('c', server)];
      await devices[0].save('today', {
        'meals': [
          {'id': 'm1', 'portion': 1},
        ],
      });
      for (final d in devices) {
        await d.sync();
      }
      for (final (i, d) in devices.indexed) {
        await d.save('today', {
          'meals': [
            {'id': 'm1', 'portion': 1},
            {'id': 'n$i', 'portion': i},
          ],
        });
      }
      for (var round = 0; round < 2; round++) {
        for (final d in devices) {
          expect((await d.sync()).outcome, SyncOutcome.ok);
        }
      }
      final ids = [for (final m in devices[0].data('today')!['meals'] as List) (m as Map)['id']];
      expect(ids, unorderedEquals(['m1', 'n0', 'n1', 'n2']));
      expect(devices[1].data('today'), devices[0].data('today'));
      expect(devices[2].data('today'), devices[0].data('today'));
      expect(serverData(server, 'today'), devices[0].data('today'));
    });

    test('a write that lands between pull and push is merged and pushed again', () async {
      final a = Device('a', server), b = Device('b', server);
      await a.save('settings', {'x': 0, 'y': 0}, version: 3);
      await a.sync();
      await b.sync();
      await a.save('settings', {'x': 1, 'y': 0}, version: 3);
      var slipped = false;
      server.beforeCommit = (_) async {
        if (slipped) return;
        slipped = true;
        server.put('settings', data: jsonEncode({'x': 0, 'y': 2}), version: 3);
      };
      final r = await a.sync();
      expect(r.outcome, SyncOutcome.ok);
      expect(a.data('settings'), {'x': 1, 'y': 2});
      expect(serverData(server, 'settings'), {'x': 1, 'y': 2});
    });

    test('a record that keeps conflicting gives up after maxAttempts and stays pending', () async {
      final a = Device('a', server);
      await a.save('plan', {'n': 0});
      await a.sync();
      await a.save('plan', {'n': 1, 'mine': true});
      var n = 0;
      server.beforeCommit = (_) async => server.put('plan', data: jsonEncode({'n': 100 + n++}));
      final r = await a.sync();
      expect(r.outcome, SyncOutcome.conflictsLeft);
      expect(r.conflicts, ['plan']);
      expect(n, a.engine.maxAttempts);
      server.beforeCommit = null;
      final r2 = await a.sync();
      expect(r2.outcome, SyncOutcome.ok);
      expect(serverData(server, 'plan'), {'n': 1, 'mine': true});
    });

    test('a server copy removed meanwhile is created again', () async {
      final a = Device('a', server);
      await a.save('plan', {'n': 0});
      await a.sync();
      server.docs.remove('plan');
      await a.save('plan', {'n': 1});
      final r = await a.sync();
      expect(r.outcome, SyncOutcome.ok);
      expect(serverData(server, 'plan'), {'n': 1});
    });
  });

  group('deletes', () {
    test('delete everywhere: tombstones on the server, other devices wipe on the next pull', () async {
      final a = Device('a', server), b = Device('b', server);
      await a.save('plan', {'days': 7});
      await a.save('today', {'meals': []});
      await a.sync();
      await b.sync();
      expect(b.data('plan'), isNotNull);

      final r = await a.engine.deleteEverywhere();
      expect(r.outcome, SyncOutcome.ok);
      expect(r.writes, 2);
      expect(a.store.recordKeys, isEmpty);
      for (final d in server.docs.values) {
        expect(d.deleted, isTrue);
        expect(d.data, isEmpty);
      }
      final rb = await b.sync();
      expect(rb.changedLocally, unorderedEquals(['plan', 'today']));
      expect(b.store.readRecord('plan'), isNull);
      expect(b.store.readRecord('today'), isNull);
      expect(rb.writes, 0);
      expect((await a.sync()).writes, 0);
    });

    test('delete everywhere wins over an offline edit made on a device that had synced', () async {
      final a = Device('a', server), b = Device('b', server);
      await a.save('plan', {'days': 7});
      await a.sync();
      await b.sync();
      await b.save('plan', {'days': 5}); // offline
      await a.engine.deleteEverywhere();
      await b.sync();
      expect(b.store.readRecord('plan'), isNull);
      expect(server.docs['plan']!.deleted, isTrue);
    });

    test('a tombstone wipes a record this device synced before, even if it no longer syncs that key', () async {
      final a = Device('a', server, consent: everything), b = Device('b', server, consent: everything);
      await a.save('chat', {
        'typed': ['hi'],
      }, version: 3);
      await a.sync();
      await b.sync();
      expect(b.data('chat'), isNotNull);
      await a.engine.deleteEverywhere();
      b.engine.consent = everyday;
      // B's health switch is off now; the pull still honours the tombstone.
      await b.sync();
      expect(b.store.readRecord('chat'), isNull);
    });

    test('a record a device never synced survives a tombstone and is pushed over it', () async {
      final a = Device('a', server), b = Device('b', server);
      await a.save('plan', {'days': 7});
      await a.sync();
      await a.engine.deleteEverywhere();
      await b.save('plan', {'days': 3}); // B never synced before
      await b.sync();
      expect(b.data('plan'), {'days': 3});
      expect(server.docs['plan']!.deleted, isFalse);
      expect(serverData(server, 'plan'), {'days': 3});
    });

    test('after deleting everywhere, new data from the same device syncs again', () async {
      final a = Device('a', server), b = Device('b', server);
      await a.save('plan', {'days': 7});
      await a.sync();
      await b.sync();
      await a.engine.deleteEverywhere();
      await b.sync();
      await a.save('plan', {'days': 2});
      expect((await a.sync()).outcome, SyncOutcome.ok);
      await b.sync();
      expect(b.data('plan'), {'days': 2});
    });

    test('withdrawing consent deletes the server copy and keeps every device copy', () async {
      final a = Device('a', server), b = Device('b', server);
      await a.save('plan', {'days': 7});
      await a.sync();
      await b.sync();
      final r = await a.engine.withdrawConsent();
      expect(r.outcome, SyncOutcome.ok);
      expect(server.docs, isEmpty);
      expect(a.data('plan'), {'days': 7});
      expect(a.store.metaKeys, isEmpty);
      expect(a.store.lastPull, isNull);
      expect(a.engine.consent, SyncConsent.off);
      expect((await a.sync()).outcome, SyncOutcome.disabled);
      await b.sync();
      expect(b.data('plan'), {'days': 7}, reason: 'a removed document is not a tombstone');
    });

    test('account gone: a record saved after a tombstone never reached the server and is kept', () async {
      final a = Device('a', server);
      await a.save('plan', {'days': 7});
      await a.sync();
      await a.engine.deleteEverywhere();
      await a.save('plan', {'days': 3}); // saved offline after the delete, not pushed yet
      await a.engine.forgetSyncedData();
      expect(a.data('plan'), {'days': 3});
    });

    test('account gone: forgetSyncedData removes synced records only', () async {
      final a = Device('a', server);
      await a.save('plan', {'days': 7});
      await a.save('safety', {'hold': true});
      await a.sync();
      final r = await a.engine.forgetSyncedData();
      expect(r.changedLocally, ['plan']);
      expect(a.store.readRecord('plan'), isNull);
      expect(a.store.readRecord('safety'), isNotNull);
      expect(a.store.metaKeys, isEmpty);
      expect(a.engine.consent, SyncConsent.off);
    });
  });

  group('health consent', () {
    test('off: health fields never reach the server and stay on the device', () async {
      final a = Device('a', server);
      await a.save('profile', profile);
      await a.save('chat', {
        'typed': ['I have a headache'],
      }, version: 3);
      await a.save('days', {'d1': 'unwell'});
      await a.sync();
      expect(serverData(server, 'profile'), {
        'name': 'Ana',
        'city': 'Cluj',
        'consent': {'body': true, 'conditionsAndMedicines': true},
        'goals': ['energy'],
        healthOmittedField: true,
      });
      expect(server.docs.keys, ['profile']);
      expect(a.data('profile'), profile);
      expect((await a.sync()).writes, 0);
    });

    test('off: a merge keeps this device health fields; another device receives none', () async {
      final a = Device('a', server), b = Device('b', server);
      await a.save('profile', profile);
      await a.sync();
      await b.save('profile', {'name': 'Ana', 'heightCm': 170.0});
      await b.sync();
      expect(b.data('profile')!['heightCm'], 170.0, reason: 'B keeps its own health field');
      expect(b.data('profile')!['weightKg'], isNull, reason: 'A health fields never travelled');
      expect(b.data('profile')!['city'], 'Cluj');
      await a.save('profile', {...profile, 'city': 'Iași'});
      await a.sync();
      await b.sync();
      expect(b.data('profile')!['city'], 'Iași');
      expect(b.data('profile')!['heightCm'], 170.0);
      await a.sync();
      expect(a.data('profile')!['heightCm'], 168.0);
      expect(serverData(server, 'profile')!.keys, isNot(contains('heightCm')));
    });

    test('on: health fields and health records sync', () async {
      final a = Device('a', server, consent: everything), b = Device('b', server, consent: everything);
      await a.save('profile', profile);
      await a.save('chat', {
        'typed': ['hi'],
      }, version: 3);
      await a.sync();
      await b.sync();
      expect(b.data('profile'), profile);
      expect(b.data('chat'), {
        'typed': ['hi'],
      });
    });

    test('withdrawn: health records removed from the server, health fields stripped, devices keep theirs', () async {
      final a = Device('a', server, consent: everything), b = Device('b', server, consent: everything);
      await a.save('profile', profile);
      await a.save('chat', {
        'typed': ['hi'],
      }, version: 3);
      await a.save('days', {'d1': 'good'});
      await a.sync();
      await b.sync();
      final r = await a.engine.withdrawHealthConsent();
      expect(r.outcome, SyncOutcome.ok);
      expect(a.engine.consent, everyday);
      expect(server.docs.keys, ['profile']);
      final remote = serverData(server, 'profile')!;
      for (final f in nouriKeyRules['profile']!.healthFields) {
        expect(remote.containsKey(f), isFalse, reason: f);
      }
      expect(a.data('profile'), profile);
      expect(a.data('chat'), isNotNull);
      b.engine.consent = everyday;
      await b.sync();
      expect(b.data('profile'), profile, reason: 'B keeps its own copy');
      expect(b.data('chat'), isNotNull);
      expect(serverData(server, 'profile')!.containsKey('weightKg'), isFalse);
      expect((await a.sync()).writes + (await b.sync()).writes, 0);
    });

    test('a device whose health switch is off removes health records it synced before', () async {
      final a = Device('a', server, consent: everything);
      await a.save('chat', {
        'typed': ['hi'],
      }, version: 3);
      await a.sync();
      a.engine.consent = everyday;
      await a.sync();
      expect(server.docs.containsKey('chat'), isFalse);
      expect(a.data('chat'), isNotNull);
    });
  });

  group('health consent (review of A2)', () {
    test('a device without health consent does not take another device health fields onto itself', () async {
      final a = Device('a', server, consent: everything), b = Device('b', server);
      await a.save('profile', profile);
      await a.sync();
      await b.sync();
      for (final f in nouriKeyRules['profile']!.healthFields) {
        expect(b.data('profile')!.containsKey(f), isFalse, reason: f);
      }
      expect(b.data('profile')!['city'], 'Cluj');
      expect(b.data('profile')!.containsKey(healthOmittedField), isFalse, reason: 'the marker never reaches a record');
    });

    test('switches that disagree between devices never delete health answers on either device', () async {
      final a = Device('a', server, consent: everything), b = Device('b', server);
      await a.save('profile', profile);
      await a.sync();
      await b.save('profile', {'name': 'Ana', 'city': 'Cluj', 'heightCm': 170.0});
      for (var i = 0; i < 3; i++) {
        await b.sync();
        await a.sync();
      }
      expect(a.data('profile')!['weightKg'], 61.5);
      expect(a.data('profile')!['conditions'], ['diabetes2']);
      expect(b.data('profile')!['heightCm'], 170.0);
      expect(b.data('profile')!.containsKey('weightKg'), isFalse);
    });

    test('a device that has not yet learned of a health withdrawal keeps its own health answers', () async {
      final a = Device('a', server, consent: everything), b = Device('b', server, consent: everything);
      await a.save('profile', profile);
      await a.sync();
      await b.sync();
      await a.engine.withdrawHealthConsent();
      await b.sync(); // B still has health consent on: the stripped server copy must not read as a deletion.
      expect(b.data('profile'), profile);
      b.engine.consent = everyday; // B learns of the withdrawal: the server copy is stripped again.
      await b.sync();
      expect(serverData(server, 'profile')!.containsKey('weightKg'), isFalse);
      expect(b.data('profile'), profile);
      expect(a.data('profile'), profile);
      expect((await a.sync()).writes + (await b.sync()).writes, 0, reason: 'consistent switches settle');
    });

    test('health records seen while the health switch was off arrive once it is on', () async {
      final a = Device('a', server, consent: everything), b = Device('b', server);
      await a.save('days', {'d1': 'good'});
      await a.save('plan', {'days': 7});
      await a.sync();
      await b.sync();
      expect(b.data('days'), isNull);
      expect(b.data('plan'), {'days': 7});
      b.engine.consent = everything;
      await b.sync();
      expect(b.data('days'), {'d1': 'good'});
    });

    test('food preferences (avoid reasons, allergens) are health data', () async {
      final a = Device('a', server, versions: {...versions, 'foodPreferences': 1});
      await a.save('foodPreferences', {
        'foods': {
          'tuna': {'choice': 'avoid', 'reason': 'allergy'},
        },
        'allergens': {'milk': 'intolerance'},
      });
      await a.sync();
      expect(server.docs.containsKey('foodPreferences'), isFalse);
      a.engine.consent = everything;
      await a.sync();
      expect(server.docs.containsKey('foodPreferences'), isTrue);
    });
  });

  group('record format versions', () {
    test('a newer remote version is left untouched; the local copy is kept and not pushed', () async {
      final a = Device('a', server);
      await a.save('plan', {'old': true});
      await a.sync();
      server.put('plan', data: jsonEncode({'shape': 'v2'}), version: 2);
      final before = server.docs['plan']!.updateTime;
      await a.save('plan', {'old': false});
      final r = await a.sync();
      expect(r.newerRemote, ['plan']);
      expect(r.writes, 0);
      expect(server.docs['plan']!.updateTime, before);
      expect(a.data('plan'), {'old': false});
      expect((await a.sync()).writes, 0);

      // The app is updated and knows version 2: the record is fetched again and taken (newer format wins whole).
      final upgraded = SyncEngine(
        remote: server,
        store: a.store,
        policy: SyncPolicy.nouri(versions: Map.of(versions)..['plan'] = 2),
        consent: everyday,
        pullOverlap: Duration.zero,
      );
      final r2 = await upgraded.sync();
      expect(r2.outcome, SyncOutcome.ok);
      expect(a.data('plan'), {'shape': 'v2'});
      expect(a.version('plan'), 2);
      expect(r2.writes, 0);
    });

    test('a device holding a newer format than the server pushes it over the older one', () async {
      final a = Device('a', server, versions: {...versions, 'plan': 2});
      server.put('plan', data: jsonEncode({'old': 1}));
      await a.save('plan', {'new': 2}, version: 2);
      await a.sync();
      expect(server.docs['plan']!.version, 2);
      expect(serverData(server, 'plan'), {'new': 2});
    });
  });

  group('errors', () {
    test('offline is reported, nothing changes', () async {
      final a = Device('a', server);
      await a.save('plan', {'days': 7});
      server.failWith = const FirestoreException(FirestoreErrorKind.network, 'network');
      final r = await a.sync();
      expect(r.outcome, SyncOutcome.offline);
      expect(a.engine.pendingKeys, ['plan']);
      server.failWith = null;
      expect((await a.sync()).writes, 1);
    });

    test('auth failures map to signedOut and accountGone', () async {
      final a = Device('a', server);
      server.failWith = const AuthException(AuthErrorKind.accountGone, 'USER_NOT_FOUND');
      expect((await a.sync()).outcome, SyncOutcome.accountGone);
      server.failWith = const AuthException(AuthErrorKind.sessionExpired, 'INVALID_REFRESH_TOKEN');
      expect((await a.sync()).outcome, SyncOutcome.signedOut);
      server.failWith = StateError('Not signed in.');
      expect((await a.sync()).outcome, SyncOutcome.signedOut);
      server.failWith = const FirestoreException(FirestoreErrorKind.permissionDenied, 'PERMISSION_DENIED');
      expect((await a.sync()).outcome, SyncOutcome.failed);
    });

    test('an unreadable local record is neither pushed nor overwritten', () async {
      final a = Device('a', server);
      await a.store.writeRecord('plan', 'not json');
      server.put('plan', data: jsonEncode({'days': 1}));
      final r = await a.sync();
      expect(r.writes, 0);
      expect(a.store.readRecord('plan'), 'not json');
    });

    test('an unexpected error is reported as failed and does not stop later operations', () async {
      final a = Device('a', server);
      await a.save('plan', {'days': 7});
      server.failWith = const FormatException('malformed answer');
      final r = await a.sync();
      expect(r.outcome, SyncOutcome.failed);
      expect(r.error, isA<FormatException>());
      server.failWith = null;
      final again = await a.sync();
      expect(again.outcome, SyncOutcome.ok);
      expect(again.writes, 1);
    });

    test('an Error thrown inside an operation reaches its caller but does not wedge the queue', () async {
      final a = Device('a', server);
      server.failWith = ArgumentError('bug');
      await expectLater(a.sync(), throwsArgumentError);
      server.failWith = null;
      expect((await a.sync()).outcome, SyncOutcome.ok);
    });

    test('a conflict while withdrawing health consent is reported, and the next sync finishes the job', () async {
      final a = Device('a', server, consent: everything), b = Device('b', server, consent: everything);
      await a.save('profile', profile);
      await a.sync();
      server.beforeCommit = (_) async {
        server.beforeCommit = null;
        server.put('profile', data: jsonEncode({...profile, 'city': 'Iași'}));
      };
      // Make the direct strip path run: A has no local copy.
      await a.store.deleteRecord('profile');
      final r = await a.engine.withdrawHealthConsent();
      expect(r.outcome, SyncOutcome.conflictsLeft);
      expect((await a.sync()).outcome, SyncOutcome.ok);
      expect(serverData(server, 'profile')!.containsKey('weightKg'), isFalse);
      expect(b.engine.consent, everything);
    });

    test('operations never overlap', () async {
      final a = Device('a', server);
      await a.save('plan', {'days': 7});
      final results = await Future.wait([a.sync(), a.sync(), a.engine.withdrawConsent()]);
      expect(results.map((r) => r.outcome), [SyncOutcome.ok, SyncOutcome.ok, SyncOutcome.ok]);
      expect(results[0].writes, 1);
      expect(results[1].writes, 0);
      expect(server.docs, isEmpty);
    });
  });

  group('first sync with data on both sides (F2)', () {
    test('neverSynced until the first sync, and again after consent is withdrawn', () async {
      final a = Device('a', server);
      await a.save('plan', {'days': 7});
      expect(a.engine.neverSynced, isTrue);
      await a.sync();
      expect(a.engine.neverSynced, isFalse);
      await a.engine.withdrawConsent();
      expect(a.engine.neverSynced, isTrue);
    });

    test('firstSyncDifferences names the records both hold that differ, and writes nothing', () async {
      final a = Device('a', server), b = Device('b', server);
      await a.save('plan', {'days': 7});
      await a.save('settings', {'store': 'lidl'}, version: 3);
      await a.save('water', {'glasses': 3});
      await a.sync();
      await b.save('plan', {'days': 7}); // The same: no question for it.
      await b.save('settings', {'store': 'mega'}, version: 3);
      await b.save('today', {'meals': []}); // Not in the account.
      final writes = server.writes;
      final r = await b.engine.firstSyncDifferences(everyday);
      expect(r.outcome, SyncOutcome.ok);
      expect(r.conflicts, ['settings']);
      expect(server.writes, writes);
      expect(b.engine.neverSynced, isTrue);
      expect(b.data('settings'), {'store': 'mega'});
    });

    test(
      'firstSyncDifferences ignores tombstones, records it may not sync and health fields it may not hold',
      () async {
        final a = Device('a', server, consent: everything), b = Device('b', server);
        await a.save('profile', {...profile});
        await a.save('days', {'notes': 'x'}); // A health record.
        await a.sync();
        await a.engine.deleteEverywhere();
        await a.save('profile', {...profile});
        await a.sync();
        // B has the same everyday profile but other health answers, and its own day notes: nothing it could compare
        // differs under everyday consent.
        await b.save('profile', {...profile, 'weightKg': 80.0, 'conditions': <String>[]});
        await b.save('days', {'notes': 'y'});
        expect((await b.engine.firstSyncDifferences(everyday)).conflicts, isEmpty);
        expect((await b.engine.firstSyncDifferences(everything)).conflicts, ['profile']);
      },
    );

    test('firstSyncDifferences offline reports offline', () async {
      final b = Device('b', server);
      await b.save('plan', {'days': 7});
      server.failWith = const FirestoreException(FirestoreErrorKind.network, 'offline');
      expect((await b.engine.firstSyncDifferences(everyday)).outcome, SyncOutcome.offline);
    });

    test(
      "syncPreferringRemote: the account's records replace this device's whole; its own extras are pushed",
      () async {
        final a = Device('a', server), b = Device('b', server);
        await a.save('settings', {'store': 'lidl', 'language': 'ro'}, version: 3);
        await a.save('plan', {'days': 7});
        await a.sync();
        await b.save('settings', {'store': 'mega', 'numbers': false}, version: 3);
        await b.save('today', {'meals': []});
        final r = await b.engine.syncPreferringRemote(everyday);
        expect(r.outcome, SyncOutcome.ok);
        // Whole record, not a merge: B's "numbers" is gone, unlike the default first sync above.
        expect(b.data('settings'), {'store': 'lidl', 'language': 'ro'});
        expect(b.data('plan'), {'days': 7});
        expect(b.data('today'), {'meals': []});
        expect(r.changedLocally, unorderedEquals(['settings', 'plan']));
        expect(r.pushed, ['today']);
        expect(serverData(server, 'settings'), {'store': 'lidl', 'language': 'ro'});
        expect(b.engine.neverSynced, isFalse);
        // From here on, ordinary syncs: idle on both, then a change on B reaches A.
        expect((await b.sync()).writes, 0);
        await a.sync();
        expect(a.data('today'), {'meals': []});
        await b.save('settings', {'store': 'penny', 'language': 'ro'}, version: 3);
        await b.sync();
        await a.sync();
        expect(a.data('settings'), {'store': 'penny', 'language': 'ro'});
      },
    );

    test('syncPreferringRemote keeps the health fields this device may not sync, and its health records', () async {
      final a = Device('a', server), b = Device('b', server);
      await a.save('profile', {...profile});
      await a.sync(); // Everyday only: the server copy has no health fields.
      await b.save('profile', {...profile, 'name': 'Ioana', 'weightKg': 70.0});
      await b.save('days', {'notes': 'y'});
      await b.engine.syncPreferringRemote(everyday);
      expect(b.data('profile')!['name'], 'Ana');
      expect(b.data('profile')!['weightKg'], 70.0);
      expect(b.data('days'), {'notes': 'y'});
      expect(server.docs.containsKey('days'), isFalse);
      expect(serverData(server, 'profile')!.containsKey('weightKg'), isFalse);
    });

    test('syncPreferringRemote: a tombstone in the account does not delete what this device never synced', () async {
      final a = Device('a', server), b = Device('b', server);
      await a.save('plan', {'days': 7});
      await a.sync();
      await a.engine.deleteEverywhere();
      await b.save('plan', {'days': 3});
      await b.engine.syncPreferringRemote(everyday);
      expect(b.data('plan'), {'days': 3});
      expect(serverData(server, 'plan'), {'days': 3});
      expect(server.docs['plan']!.deleted, isFalse);
    });

    test('syncPreferringRemote leaves a record newer than this app alone on both sides', () async {
      final a = Device('a', server, versions: {...versions, 'plan': 2}), b = Device('b', server);
      await a.save('plan', {'days': 7, 'v2': true}, version: 2);
      await a.sync();
      await b.save('plan', {'days': 3});
      final r = await b.engine.syncPreferringRemote(everyday);
      expect(r.newerRemote, ['plan']);
      expect(b.data('plan'), {'days': 3});
      expect(serverData(server, 'plan'), {'days': 7, 'v2': true});
    });

    test('syncPreferringRemote with everyday consent off does nothing', () async {
      final b = Device('b', server);
      await b.save('plan', {'days': 3});
      expect((await b.engine.syncPreferringRemote(SyncConsent.off)).outcome, SyncOutcome.disabled);
      expect(server.docs, isEmpty);
      expect(server.reads, 0);
    });
  });

  group('store', () {
    test('KeyValueSyncStore keeps metadata under its prefix, apart from records', () async {
      final kv = MemoryKeyValueStore();
      final store = KeyValueSyncStore(records: kv);
      await store.writeRecord('plan', '{}');
      await store.writeMeta('plan', const SyncMeta(baseData: '{}', baseUpdateTime: 't', baseVersion: 1, dirty: true));
      await store.setLastPull(DateTime.utc(2026, 12, 16, 10));
      expect(kv.values.keys, unorderedEquals(['plan', 'nouri-sync.plan', 'nouri-sync.@lastPull']));
      expect(store.recordKeys, ['plan']);
      expect(store.metaKeys, ['plan']);
      final meta = store.readMeta('plan')!;
      expect(meta.baseUpdateTime, 't');
      expect(meta.dirty, isTrue);
      expect(store.lastPull, DateTime.utc(2026, 12, 16, 10));
      await store.writeMeta('plan', null);
      await store.setLastPull(null);
      expect(kv.values.keys, ['plan']);
    });

    test('corrupt metadata reads as no base', () {
      expect(SyncMeta.decode('{').hasBase, isFalse);
    });
  });
}

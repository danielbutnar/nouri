// Health consent per kind (S5a; docs/phases/phase-5-sync.md S5.5 and the test plan S5.7, U1-U8): the policy, the
// markers, the engine's merge and withdrawal per kind, the account document's migration from the single "Health
// answers" switch, and a seeded random run over the 16 kind sets. Against MemorySyncRemote, which refuses what
// firebase/firestore.rules refuse ([healthKindsNeeded]); the same paths run on the emulator in
// account_emulator_test.dart and sync_emulator_test.dart.
import 'dart:convert';
import 'dart:math';

import 'package:nouri_sync/nouri_sync.dart';
import 'package:test/test.dart';

import 'engine_test.dart' as e show Device, serverData, versions;

/// Every subset of the four kinds (16).
final List<Set<HealthKind>> kindSets = [
  for (var mask = 0; mask < 16; mask++)
    {
      for (final (i, k) in HealthKind.values.indexed)
        if (mask & (1 << i) != 0) k,
    },
];

/// A profile with every field, health and everyday.
const fullProfile = <String, Object?>{
  'name': 'Ana',
  'birthDate': '1990-03-04',
  'city': 'Cluj',
  'consent': {'body': true, 'conditionsAndMedicines': true},
  'goals': ['energy'],
  'eatingAnswered': true,
  'sex': 'female',
  'referenceSex': 'female',
  'heightCm': 168.0,
  'weightKg': 61.5,
  'pregnancy': 'no',
  'conditions': ['bingeEating', 'diabetes2'],
  'otherCondition': 'x',
  'medicines': ['metformin'],
  'noMedicines': false,
  'limits': ['salt'],
  'noLimits': false,
  'eatingScreen': {'answers': 'negative'},
  'eatingPattern': 'vegetarian',
  'fasting': 'orthodox',
};

const _profileRule = 'profile';

/// The engine tests' record versions plus the other health records.
const versions = {...e.versions, 'approaches': 1, 'foodPreferences': 1, 'typedChat': 1};

class Device extends e.Device {
  Device(super.name, super.server, {super.consent}) : super(versions: versions);
}

Map<String, Object?>? serverData(MemorySyncRemote server, String key) => e.serverData(server, key);

SyncConsent consentOf(Set<HealthKind> kinds) => SyncConsent(everyday: true, health: kinds);

Set<String> fieldsOf(HealthKind kind) => {
  for (final e in nouriKeyRules[_profileRule]!.healthFields.entries)
    if (e.value == kind) e.key,
};

// ---- The merge of a client from before S5 (A2 era, round 3 rules), kept as a fixture (S5.7 U3) ----

/// What an old client pushed: with "Health answers" off, every health field stripped and `@healthOmitted` last.
Map<String, Object?> oldPayload(Map<String, Object?> data, {required bool health}) {
  if (health) return data;
  final fields = nouriKeyRules[_profileRule]!.healthFields.keys.toSet();
  return {
    for (final e in data.entries)
      if (!fields.contains(e.key)) e.key: e.value,
    healthOmittedField: true,
  };
}

/// How an old client applied a remote profile with no local base: it read `@healthOmitted: true` as "no health
/// fields sent", removed only that marker, and kept its own health fields when either side had health off.
Map<String, Object?> oldApply(Map<String, Object?> local, Map<String, Object?> rawRemote, {required bool health}) {
  final remote = {...rawRemote}..remove(healthOmittedField);
  final fields = nouriKeyRules[_profileRule]!.healthFields.keys.toSet();
  final healthCounts = health && rawRemote[healthOmittedField] != true;
  if (healthCounts) return remote;
  return {
    for (final e in remote.entries)
      if (!fields.contains(e.key)) e.key: e.value,
    for (final f in fields)
      if (local.containsKey(f)) f: local[f],
  };
}

void main() {
  const policy = SyncPolicy.nouri(versions: versions);

  group('U1 the kinds', () {
    test('every health field and every health record has exactly one kind; everyday keys none', () {
      for (final e in nouriKeyRules.entries) {
        final rule = e.value;
        switch (rule.syncClass) {
          case SyncClass.health:
            expect(rule.kind, isNotNull, reason: e.key);
            expect(rule.healthFields, isEmpty, reason: e.key);
          case SyncClass.everyday:
            expect(rule.kind, isNull, reason: e.key);
          case SyncClass.deviceOnly:
            expect(rule.kind, isNull, reason: e.key);
            expect(rule.healthFields, isEmpty, reason: e.key);
        }
      }
      // The kinds of S5.5's table, field by field.
      expect(fieldsOf(HealthKind.body), {'sex', 'referenceSex', 'heightCm', 'weightKg', 'pregnancy'});
      expect(fieldsOf(HealthKind.conditions), {
        'conditions',
        'otherCondition',
        'medicines',
        'noMedicines',
        'limits',
        'noLimits',
        'eatingScreen',
      });
      expect(fieldsOf(HealthKind.food), {'eatingPattern', 'fasting'});
      expect(fieldsOf(HealthKind.notes), isEmpty);
      expect({for (final e in nouriKeyRules.entries) e.key: e.value.kind}..removeWhere((_, k) => k == null), {
        'foodPreferences': HealthKind.food,
        'days': HealthKind.notes,
        'chat': HealthKind.notes,
        'typedChat': HealthKind.notes,
        'approaches': HealthKind.conditions,
        // X2: only that numbers are hidden after an eating check-in, with the eating screen's kind.
        'numbersHold': HealthKind.conditions,
      });
    });

    test('S5.9 R2: the eating screen and a reported binge-eating disorder are always one kind', () {
      final f = nouriKeyRules[_profileRule]!.healthFields;
      expect(f['eatingScreen'], f['conditions']);
      expect(nouriKeyRules['approaches']!.kind, f['conditions']);
    });

    test('the vocabulary: names, parsing, display order', () {
      expect(HealthKind.names(HealthKind.all), ['body', 'conditions', 'food', 'notes']);
      expect(HealthKind.names({HealthKind.notes, HealthKind.body}), ['body', 'notes']);
      expect(HealthKind.parse(['food', 'nope', 3, 'body', 'food']), {HealthKind.food, HealthKind.body});
      expect(HealthKind.parse('body'), isEmpty);
      expect(const SyncConsent(health: HealthKind.all).kinds, isEmpty, reason: 'a kind needs everyday on');
      expect(consentOf({HealthKind.body}), consentOf({HealthKind.body}));
      expect(consentOf({HealthKind.body}) == consentOf({HealthKind.food}), isFalse);
      expect(SyncConsent.all.allHealth, isTrue);
      expect(consentOf({HealthKind.body, HealthKind.food}).without({HealthKind.food}), consentOf({HealthKind.body}));
    });

    test('a health record syncs only with its own kind', () {
      for (final kinds in kindSets) {
        final c = consentOf(kinds);
        expect(policy.syncs('days', c), kinds.contains(HealthKind.notes), reason: '$kinds');
        expect(policy.syncs('chat', c), kinds.contains(HealthKind.notes), reason: '$kinds');
        expect(policy.syncs('profile', c), isTrue);
        expect(policy.syncs('plan', c), isTrue);
        expect(policy.syncs('safety', c), isFalse);
      }
    });
  });

  group('U2 redact, payload and keepLocalHealth over the 16 kind sets', () {
    for (final kinds in kindSets) {
      test('kinds ${HealthKind.names(kinds)}', () {
        final c = consentOf(kinds);
        final payload = policy.payload(_profileRule, fullProfile, c);
        final healthFields = nouriKeyRules[_profileRule]!.healthFields;
        // Exactly the consented kinds' fields, every everyday field.
        for (final f in fullProfile.keys) {
          final kind = healthFields[f];
          expect(payload.containsKey(f), kind == null || kinds.contains(kind), reason: f);
        }
        final profileKinds = kinds.intersection({HealthKind.body, HealthKind.conditions, HealthKind.food});
        if (kinds.length == 4) {
          expect(payload.containsKey(healthOmittedField), isFalse);
          expect(payload.containsKey(healthSentField), isFalse);
          expect(healthKindsSent(payload), HealthKind.all);
        } else {
          final keys = payload.keys.toList();
          if (profileKinds.isEmpty) {
            expect(keys.last, healthOmittedField);
            expect(payload.containsKey(healthSentField), isFalse);
          } else {
            expect(keys.sublist(keys.length - 2), [healthOmittedField, healthSentField]);
            expect(payload[healthSentField], HealthKind.names(profileKinds));
          }
          expect(healthKindsSent(payload), profileKinds);
        }
        // What this device pushes is what the rules accept for an account with these kinds.
        expect(kinds.containsAll(healthKindsNeeded(_profileRule, jsonEncode(payload))), isTrue);
        // And nothing more: any kind fewer and the rules refuse it, unless the push carries none of that kind.
        for (final k in kinds) {
          final fewer = {...kinds}..remove(k);
          // An unmarked push (all four) needs all four; otherwise notes is not a profile kind.
          final carries = kinds.length == 4 || k != HealthKind.notes;
          expect(
            fewer.containsAll(healthKindsNeeded(_profileRule, jsonEncode(payload))),
            !carries,
            reason: 'without $k',
          );
        }
        // redact leaves the input alone.
        expect(fullProfile.containsKey('weightKg'), isTrue);
        // keepLocalHealth: the merged record's fields of a kind off are this device's.
        final local = {'name': 'Ana', 'heightCm': 150.0, 'fasting': 'none', 'conditions': <String>[]};
        final merged = policy.keepLocalHealth(_profileRule, fullProfile, local, c);
        for (final e in healthFields.entries) {
          if (kinds.contains(e.value)) {
            expect(merged[e.key], fullProfile[e.key], reason: e.key);
          } else {
            expect(merged[e.key], local[e.key], reason: e.key);
            expect(merged.containsKey(e.key), local.containsKey(e.key), reason: e.key);
          }
        }
      });
    }

    test('the rules-side reading of a pushed text (healthKindsNeeded) and the merge-side one agree', () {
      String text(Map<String, Object?> m) => jsonEncode(m);
      expect(healthKindsNeeded('profile', text({'name': 'A'})), HealthKind.all, reason: 'unmarked: every kind');
      expect(healthKindsNeeded('profile', text({'name': 'A', healthOmittedField: true})), isEmpty);
      expect(
        healthKindsNeeded(
          'profile',
          text({
            'name': 'A',
            healthOmittedField: true,
            healthSentField: ['body', 'food'],
          }),
        ),
        {HealthKind.body, HealthKind.food},
      );
      expect(
        healthKindsNeeded(
          'profile',
          text({
            healthOmittedField: true,
            healthSentField: ['body', 'heart'],
          }),
        ),
        HealthKind.all,
        reason: 'an unknown kind name is refused',
      );
      // A field value cannot fake the trailing markers: its quotes are escaped.
      expect(healthKindsNeeded('profile', text({'name': '","@healthOmitted":true}'})), HealthKind.all);
      expect(
        healthKindsNeeded('profile', text({'x': '"@healthOmitted":true,"@healthSent":["body"]}'})),
        HealthKind.all,
      );
      expect(healthKindsNeeded('days', text({'x': 1}), deleted: true), isEmpty);
      expect(healthKindsNeeded('days', text({'x': 1})), {HealthKind.notes});
      expect(healthKindsNeeded('approaches', text({'x': 1})), {HealthKind.conditions});
      expect(healthKindsNeeded('plan', text({'x': 1})), isEmpty);
    });
  });

  group('U3 markers between new and old clients', () {
    late MemorySyncRemote server;
    setUp(() => server = MemorySyncRemote());

    test(
      'a device with kinds {body} merging an old client\'s record (plain marker) keeps its own eating answers',
      () async {
        final a = Device('a', server, consent: consentOf({HealthKind.body}));
        await a.save('profile', fullProfile);
        await a.sync();
        // An old client with "Health answers" off pushes over it: name changed, every health field stripped.
        final d = server.docs['profile']!;
        await server.commit([
          RemoteWrite.put(
            'profile',
            version: 1,
            savedAt: 'old',
            data: jsonEncode(oldPayload({...fullProfile, 'name': 'Ana M'}, health: false)),
            ifUpdateTime: d.updateTime,
          ),
        ]);
        expect((await a.sync()).outcome, SyncOutcome.ok);
        final mine = a.data('profile')!;
        expect(mine['name'], 'Ana M');
        for (final f in nouriKeyRules['profile']!.healthFields.keys) {
          expect(mine[f], fullProfile[f], reason: '$f kept, the old client sent no kind');
        }
        // A's push carries body again, marked.
        expect(serverData(server, 'profile')![healthSentField], ['body']);
      },
    );

    test('an old client merging a new record deletes nothing, and its push back never reads as kinds sent', () {
      for (final kinds in kindSets.where((k) => k.length < 4)) {
        final pushed = policy.payload('profile', {...fullProfile, 'name': 'Ana N'}, consentOf(kinds));
        for (final oldHealth in [false, true]) {
          // The old device's own copy (with its own health answers).
          final oldLocal = {...fullProfile, 'heightCm': 150.0, 'fasting': 'none'};
          final merged = oldApply(oldLocal, pushed, health: oldHealth);
          for (final f in nouriKeyRules['profile']!.healthFields.keys) {
            expect(merged[f], oldLocal[f], reason: '$f: the old client keeps its own (${HealthKind.names(kinds)})');
          }
          expect(merged['name'], 'Ana N');
          // It copied the unknown @healthSent as an ordinary field; its push puts `@healthOmitted` after it.
          final back = oldPayload(merged, health: false);
          expect(healthKindsSent(back), isEmpty, reason: 'a leaked @healthSent is not last: no kind sent');
          expect(healthKindsNeeded('profile', jsonEncode(back)), isEmpty, reason: 'the rules read it as plain');
          // A new device merging it strips the leaked field.
          expect(withoutHealthMarkers(back).containsKey(healthSentField), isFalse);
        }
      }
    });

    test('a new device merging the old client\'s leaked copy keeps its own fields and cleans the leak', () async {
      final a = Device('a', server, consent: consentOf({HealthKind.body, HealthKind.food}));
      await a.save('profile', fullProfile);
      await a.sync();
      final pushed = serverData(server, 'profile')!;
      final leaked = oldPayload(oldApply(const {}, pushed, health: false), health: false);
      expect(leaked.keys.toList().reversed.take(2), [healthOmittedField, healthSentField]);
      final d = server.docs['profile']!;
      await server.commit([
        RemoteWrite.put('profile', version: 1, savedAt: 'old', data: jsonEncode(leaked), ifUpdateTime: d.updateTime),
      ]);
      await a.sync();
      expect(a.data('profile')!['heightCm'], 168.0, reason: 'the leak did not delete body');
      expect(a.data('profile')!['fasting'], 'orthodox');
      expect(a.data('profile')!.containsKey(healthSentField), isFalse);
      expect(serverData(server, 'profile')![healthSentField], ['body', 'food']);
      expect(serverData(server, 'profile')!.keys.last, healthSentField);
    });
  });

  group('engine per kind', () {
    late MemorySyncAccount account;
    late MemorySyncRemote server;
    setUp(() {
      account = MemorySyncAccount();
      server = account.records;
    });

    test(
      'E1 (memory): two devices with different kinds push alternately and never delete each other\'s fields',
      () async {
        account.stored = consentOf({HealthKind.body, HealthKind.food});
        final a = Device('a', server, consent: consentOf({HealthKind.body}));
        final b = Device('b', server, consent: consentOf({HealthKind.food}));
        await a.save('profile', fullProfile);
        await b.save('profile', {...fullProfile, 'heightCm': 170.0, 'fasting': 'none', 'weightKg': 70.0});
        for (var i = 0; i < 3; i++) {
          await a.save('profile', {...a.data('profile')!, 'name': 'A$i'});
          expect((await a.sync()).outcome, SyncOutcome.ok);
          await b.save('profile', {...b.data('profile')!, 'city': 'B$i'});
          expect((await b.sync()).outcome, SyncOutcome.ok);
        }
        await a.sync();
        final pa = a.data('profile')!, pb = b.data('profile')!;
        expect(pa['name'], 'A2');
        expect(pb['city'], 'B2');
        expect(pa['city'], 'B2');
        // Body is A's on both? No: B does not sync body, so B keeps its own; A keeps its own fasting.
        expect(pa['heightCm'], 168.0);
        expect(pb['heightCm'], 170.0);
        expect(pa['fasting'], 'orthodox');
        expect(pb['fasting'], 'none');
        for (final f in [...fieldsOf(HealthKind.conditions)]) {
          expect(pa[f], fullProfile[f], reason: f);
          expect(pb[f], fullProfile[f], reason: f);
        }
      },
    );

    test('E2 (memory): with kinds {food}, days is refused by the server and foodPreferences accepted', () async {
      account.stored = consentOf({HealthKind.food});
      expect(
        () => server.commit([const RemoteWrite.put('days', version: 1, savedAt: '', data: '{"x":1}')]),
        throwsA(isA<FirestoreException>()),
      );
      await server.commit([const RemoteWrite.put('foodPreferences', version: 1, savedAt: '', data: '{"x":1}')]);
      // And a device whose consent is stale (it still thinks notes is on) is refused, reports failed, keeps its data.
      final stale = Device('s', server, consent: consentOf({HealthKind.notes, HealthKind.food}));
      await stale.save('days', {'x': 2});
      final r = await stale.sync();
      expect(r.outcome, SyncOutcome.failed);
      expect(server.docs.containsKey('days'), isFalse);
      expect(stale.data('days'), {'x': 2});
    });

    test('E3 (memory): a profile naming a kind the account lacks is refused', () async {
      account.stored = consentOf({HealthKind.body});
      final c = consentOf({HealthKind.body, HealthKind.conditions});
      final text = jsonEncode(policy.payload('profile', fullProfile, c));
      expect(
        () => server.commit([RemoteWrite.put('profile', version: 1, savedAt: '', data: text)]),
        throwsA(isA<FirestoreException>()),
      );
      final ok = jsonEncode(policy.payload('profile', fullProfile, consentOf({HealthKind.body})));
      await server.commit([RemoteWrite.put('profile', version: 1, savedAt: '', data: ok)]);
    });

    test(
      'U4: withdrawing {conditions} removes approaches and the conditions fields, keeps body, on every device',
      () async {
        account.stored = consentOf(HealthKind.all);
        final a = Device('a', server, consent: SyncConsent.all), b = Device('b', server, consent: SyncConsent.all);
        await a.save('profile', fullProfile);
        await a.save('approaches', {
          'choices': {'diabetes2': true},
        });
        await a.save('days', {'x': 1});
        await a.sync();
        await b.sync();
        expect(b.data('approaches'), isNotNull);
        // The account first (as the app does), then the server copy.
        account.stored = consentOf({HealthKind.body, HealthKind.food, HealthKind.notes});
        final r = await a.engine.withdrawHealthConsent({HealthKind.conditions});
        expect(r.outcome, SyncOutcome.ok);
        expect(a.engine.consent, consentOf({HealthKind.body, HealthKind.food, HealthKind.notes}));
        expect(server.docs.containsKey('approaches'), isFalse);
        expect(server.docs.containsKey('days'), isTrue);
        final remote = serverData(server, 'profile')!;
        for (final f in fieldsOf(HealthKind.conditions)) {
          expect(remote.containsKey(f), isFalse, reason: f);
        }
        for (final f in [...fieldsOf(HealthKind.body), ...fieldsOf(HealthKind.food)]) {
          expect(remote[f], fullProfile[f], reason: f);
        }
        expect(remote[healthSentField], ['body', 'food']);
        // Every device keeps its own.
        expect(a.data('profile'), fullProfile);
        expect(a.data('approaches'), isNotNull);
        b.engine.consent = account.stored!;
        expect((await b.sync()).outcome, SyncOutcome.ok);
        expect(b.data('profile'), fullProfile);
        expect(b.data('approaches'), isNotNull, reason: 'kept on the other device');
      },
    );

    test(
      'withdrawing a kind on a device that does not hold the record strips the server copy to what it carried',
      () async {
        account.stored = consentOf({HealthKind.body, HealthKind.food});
        final a = Device('a', server, consent: consentOf({HealthKind.body}));
        await a.save('profile', fullProfile);
        await a.sync();
        expect(serverData(server, 'profile')![healthSentField], ['body']);
        // Another device that never held the profile withdraws food: the server copy keeps body, and its markers
        // never claim food (it did not carry food: another device would read the missing fields as deleted).
        account.stored = consentOf({HealthKind.body});
        final c = Device('c', server, consent: consentOf({HealthKind.body, HealthKind.food}));
        await c.engine.withdrawHealthConsent({HealthKind.food});
        final remote = serverData(server, 'profile')!;
        expect(remote['heightCm'], 168.0);
        expect(remote[healthSentField], ['body']);
        // Withdrawing body too strips body; the marker becomes plain.
        account.stored = consentOf({});
        await c.engine.withdrawHealthConsent({HealthKind.body});
        final stripped = serverData(server, 'profile')!;
        expect(stripped.containsKey('heightCm'), isFalse);
        expect(stripped.keys.last, healthOmittedField);
        expect(stripped.containsKey(healthSentField), isFalse);
      },
    );

    test('a kind switched off on another device: this device stops pushing it and retracts its records', () async {
      account.stored = SyncConsent.all;
      final a = Device('a', server, consent: SyncConsent.all);
      await a.save('profile', fullProfile);
      await a.save('chat', {'date': '2026-12-17', 'x': 1});
      await a.sync();
      account.stored = consentOf({HealthKind.body});
      a.engine.consent = account.stored!;
      await a.save('profile', {...a.data('profile')!, 'name': 'Ana B'});
      expect((await a.sync()).outcome, SyncOutcome.ok);
      expect(server.docs.containsKey('chat'), isFalse, reason: 'retracted');
      final remote = serverData(server, 'profile')!;
      expect(remote['name'], 'Ana B');
      expect(remote.containsKey('fasting'), isFalse);
      expect(remote.containsKey('conditions'), isFalse);
      expect(remote['heightCm'], 168.0);
      expect(a.data('chat'), isNotNull);
      expect(a.data('profile')!['fasting'], 'orthodox');
    });

    test('U5: syncPreferringRemote offline leaves every local record untouched', () async {
      account.stored = consentOf({HealthKind.body});
      final a = Device('a', server);
      await a.save('settings', {'language': 'ro'}, version: 3);
      final before = a.store.readRecord('settings');
      server.failWith = const FirestoreException(FirestoreErrorKind.network, 'offline', 'offline');
      final r = await a.engine.syncPreferringRemote(consentOf({HealthKind.body}));
      expect(r.outcome, SyncOutcome.offline);
      expect(a.store.readRecord('settings'), before);
      expect(a.store.recordKeys, ['settings']);
      expect(a.engine.neverSynced, isTrue);
    });

    test('U7: the pull cursor stays before a record skipped only because its kind is off', () async {
      account.stored = consentOf({HealthKind.body, HealthKind.notes});
      final a = Device('a', server, consent: consentOf({HealthKind.body, HealthKind.notes}));
      final b = Device('b', server, consent: consentOf({HealthKind.body}));
      await a.save('days', {'x': 1});
      await a.save('plan', {'days': 2});
      await a.sync();
      await b.sync();
      expect(b.data('plan'), {'days': 2});
      expect(b.data('days'), isNull);
      await a.save('plan', {'days': 3});
      await a.sync();
      await b.sync();
      expect(b.data('days'), isNull);
      // Notes switched on for B: the days record arrives without a full re-read.
      b.engine.consent = consentOf({HealthKind.body, HealthKind.notes});
      await b.sync();
      expect(b.data('days'), {'x': 1});
    });

    test(
      'U8: for every kind set, a restored profile carries the eating screen and conditions together or neither',
      () async {
        for (final kinds in kindSets) {
          final acc = MemorySyncAccount()..stored = consentOf(kinds);
          final a = Device('a', acc.records, consent: consentOf(kinds));
          await a.save('profile', fullProfile);
          expect((await a.sync()).outcome, SyncOutcome.ok, reason: '$kinds');
          final f = Device('f', acc.records, consent: consentOf(kinds));
          expect((await f.engine.syncPreferringRemote(consentOf(kinds))).outcome, SyncOutcome.ok);
          final p = f.data('profile')!;
          expect(p.containsKey('eatingScreen'), p.containsKey('conditions'), reason: '$kinds');
          expect(p.containsKey('eatingScreen'), kinds.contains(HealthKind.conditions), reason: '$kinds');
          if (p.containsKey('conditions')) expect(p['conditions'], contains('bingeEating'));
          // eatingAnswered is everyday: a device without the screen knows it was answered elsewhere (round 1).
          expect(p['eatingAnswered'], isTrue);
        }
      },
    );
  });

  group('U6 the account document: migration from the single switch', () {
    final t0 = DateTime.utc(2026, 12, 1);
    final t1 = DateTime.utc(2026, 12, 2);

    test('a document from before S5: true is every kind, false or nothing is none, off is off', () {
      expect(consentOfFields(null), SyncConsent.off);
      expect(consentOfFields({'createdAt': t0}), SyncConsent.off);
      expect(consentOfFields({'syncConsentAt': null, 'healthSyncConsent': true}), SyncConsent.off);
      expect(consentOfFields({'syncConsentAt': t0, 'healthSyncConsent': true}), SyncConsent.all);
      expect(readsSingleSwitch({'syncConsentAt': t0, 'healthSyncConsent': true}), isTrue);
      expect(consentOfFields({'syncConsentAt': t0, 'healthSyncConsent': false}), const SyncConsent(everyday: true));
      expect(consentOfFields({'syncConsentAt': t0}), const SyncConsent(everyday: true));
      expect(readsSingleSwitch({'syncConsentAt': t0, 'healthSyncConsent': false}), isFalse);
    });

    test('kinds written since the last switch-on count; all four with the single switch off is none (S5.9 R3)', () {
      Map<String, Object?> doc(List<String> kinds, bool single, {DateTime? at}) => {
        'syncConsentAt': t0,
        'healthSyncConsent': single,
        'healthKinds': kinds,
        'healthKindsAt': at ?? t0,
      };
      expect(consentOfFields(doc(['body'], false)), consentOf({HealthKind.body}));
      expect(consentOfFields(doc(['body', 'food'], false, at: t1)), consentOf({HealthKind.body, HealthKind.food}));
      expect(consentOfFields(doc([], false)), consentOf({}));
      expect(consentOfFields(doc(HealthKind.names(HealthKind.all), true)), SyncConsent.all);
      expect(readsSingleSwitch(doc(HealthKind.names(HealthKind.all), true)), isFalse);
      // An old client switched "Health answers" off: every kind stops.
      expect(consentOfFields(doc(HealthKind.names(HealthKind.all), false)), consentOf({}));
    });

    test('kinds from before an old client switched sync off and on again do not count (S5a)', () {
      // Kinds {body} chosen at t0; an old client switched sync off, then on at t1 without health.
      final d = {
        'syncConsentAt': t1,
        'healthSyncConsent': false,
        'healthKinds': ['body'],
        'healthKindsAt': t0,
      };
      expect(consentOfFields(d), consentOf({}));
      // ... or with its single switch on: every kind, as it showed.
      expect(consentOfFields({...d, 'healthSyncConsent': true}), SyncConsent.all);
    });

    test('consentFields writes the single switch true exactly with all four kinds', () {
      for (final kinds in kindSets) {
        final f = consentFields(consentOf(kinds));
        expect(f['healthSyncConsent'], kinds.length == 4, reason: '$kinds');
        expect(f['healthKinds'], HealthKind.names(kinds));
        // Read back (stamped at the switch-on time), it is the same consent.
        expect(consentOfFields({...f, 'syncConsentAt': t0, 'healthKindsAt': t0}), consentOf(kinds));
      }
      expect(consentFields(const SyncConsent(health: HealthKind.all))['healthKinds'], isEmpty);
    });

    test('nobody shares more than before: for every old state, the mapped kinds equal the old coverage', () {
      // The old switch covered exactly every health field and record; all four kinds cover exactly the same.
      final coveredByAll = {
        for (final e in nouriKeyRules.entries)
          if (e.value.syncClass == SyncClass.health) e.key,
        ...nouriKeyRules['profile']!.healthFields.keys,
      };
      final kindsCover = {
        for (final e in nouriKeyRules.entries)
          if (e.value.kind != null) e.key,
        for (final e in nouriKeyRules['profile']!.healthFields.entries) e.key,
      };
      expect(kindsCover, coveredByAll);
      for (final old in [true, false]) {
        final c = consentOfFields({'syncConsentAt': t0, 'healthSyncConsent': old});
        for (final key in nouriKeyRules.keys) {
          final before = policy.syncs(key, const SyncConsent(everyday: true)) || old;
          if (policy.syncs(key, c)) expect(before, isTrue, reason: key);
        }
        final payload = policy.payload('profile', fullProfile, c);
        for (final f in nouriKeyRules['profile']!.healthFields.keys) {
          expect(payload.containsKey(f), old, reason: '$f (old switch $old)');
        }
      }
    });

    test(
      'MemorySyncAccount: an old client\'s switch-off stops every kind; its switch-on over partial kinds is refused',
      () async {
        final account = MemorySyncAccount()..stored = consentOf({HealthKind.body});
        // An old client cannot switch "Health answers" on over a per-kind choice it cannot show (S5.9 R3).
        expect(() => account.writeSingleSwitch(everyday: true, health: true), throwsA(isA<FirestoreException>()));
        expect(await account.readConsent(), consentOf({HealthKind.body}));
        // All four, then an old client switches health off: none.
        account.stored = SyncConsent.all;
        account.writeSingleSwitch(everyday: true, health: false);
        expect(await account.readConsent(), consentOf({}));
        // Kinds {body}; an old client switches sync off and on (health off): none, not body.
        account.stored = consentOf({HealthKind.body});
        account.writeSingleSwitch(everyday: false, health: false);
        expect(await account.readConsent(), SyncConsent.off);
        account.writeSingleSwitch(everyday: true, health: false);
        expect(await account.readConsent(), consentOf({}));
        expect(account.healthFromSingleSwitch, isFalse);
        // ... or with health on (allowed: its kinds are from before the switch-on): every kind, as it showed.
        account.writeSingleSwitch(everyday: false, health: false);
        account.writeSingleSwitch(everyday: true, health: true);
        expect(await account.readConsent(), SyncConsent.all);
        expect(account.healthFromSingleSwitch, isTrue);
        // A new client's write makes the kinds current again.
        await account.writeConsent(consentOf({HealthKind.food}));
        expect(await account.readConsent(), consentOf({HealthKind.food}));
        expect(account.healthFromSingleSwitch, isFalse);
      },
    );

    test('a deletion that fails half-way puts the kinds back as they were', () async {
      final account = MemorySyncAccount()..stored = consentOf({HealthKind.body, HealthKind.notes});
      account.midDelete = () async => throw StateError('offline');
      await expectLater(account.deleteEverything(), throwsStateError);
      expect(await account.readConsent(), consentOf({HealthKind.body, HealthKind.notes}));
    });
  });

  test('seeded random run over kind sets: no device loses a health field, the server never holds a kind it '
      'should not', () async {
    final rnd = Random(20261217);
    final healthFields = nouriKeyRules['profile']!.healthFields;
    for (var run = 0; run < 300; run++) {
      final account = MemorySyncAccount()..stored = consentOf(kindSets[rnd.nextInt(16)]);
      final devices = [for (var i = 0; i < 3; i++) Device('d$i', account.records)];
      // What each device has held of each health field, ever: a field may change value only by a sync of its kind,
      // and is never removed (no step deletes a field).
      for (final (i, d) in devices.indexed) {
        d.engine.consent = account.stored!;
        await d.save('profile', {
          'name': 'n$i',
          for (final f in healthFields.keys)
            if (rnd.nextBool()) f: '$f-$i',
        });
      }
      for (var step = 0; step < 12; step++) {
        final d = devices[rnd.nextInt(devices.length)];
        final before = d.data('profile')!;
        switch (rnd.nextInt(4)) {
          case 0:
            // Edit an everyday field and maybe a health field.
            final f = healthFields.keys.elementAt(rnd.nextInt(healthFields.length));
            await d.save('profile', {...before, 'name': 'e$run-$step', if (rnd.nextBool()) f: '$f-$run-$step'});
          case 1:
            // The person changes the kinds on this device: the account first, then the withdrawal.
            final next = consentOf(kindSets[rnd.nextInt(16)]);
            final removed = account.stored!.health.difference(next.health);
            account.stored = next;
            d.engine.consent = consentOf({...next.health, ...removed});
            await d.engine.withdrawHealthConsent(removed);
            d.engine.consent = next;
            // Every device syncs once before the kinds change again (see the residual test below).
            for (final o in devices) {
              o.engine.consent = await account.readConsent();
              expect((await o.sync()).outcome, SyncOutcome.ok);
            }
          default:
            // A sync, with the account's consent read first (as the app does).
            d.engine.consent = (await account.readConsent());
            final r = await d.sync();
            expect(r.outcome, SyncOutcome.ok, reason: 'run $run step $step: $r');
        }
        final after = d.data('profile')!;
        for (final f in healthFields.keys) {
          if (before.containsKey(f)) expect(after.containsKey(f), isTrue, reason: 'run $run step $step: $f lost');
        }
        // The server copy carries only kinds the account allows (the remote enforces it; checked here too).
        final remote = serverData(account.records, 'profile');
        if (remote != null) {
          final carried = {for (final f in remote.keys) ?healthFields[f]};
          expect(account.stored!.kinds.containsAll(carried), isTrue, reason: 'run $run step $step: $carried');
        }
      }
    }
  });
}

// Defence in depth (slice X2, docs/phases/phase-5-sync.md): firebase/firestore.rules takes record data only under the
// keys nouriKeyRules syncs (everyday or health). This test fails when the rules' `syncedKeys()` list and the policy
// disagree, in either direction: a key classified device-only that the rules would accept, or a synced key the rules
// would refuse. firebase/test/keys.test.js proves the same list against the emulator.
import 'dart:io';

import 'package:nouri_sync/nouri_sync.dart';
import 'package:test/test.dart';

List<String> _rulesList(String rules, String function) {
  final m = RegExp('function $function\\(\\) \\{\\s*return \\[([^\\]]*)\\]').firstMatch(rules);
  expect(m, isNotNull, reason: '$function() not found in firebase/firestore.rules');
  return [for (final k in RegExp("'([^']+)'").allMatches(m!.group(1)!)) k.group(1)!];
}

void main() {
  // `dart test` runs from packages/sync.
  final rules = File('../../firebase/firestore.rules').readAsStringSync();

  test('the rules accept data under exactly the keys the policy syncs (X2)', () {
    final listed = _rulesList(rules, 'syncedKeys');
    final synced = {
      for (final e in nouriKeyRules.entries)
        if (e.value.syncClass != SyncClass.deviceOnly) e.key,
    };
    final deviceOnly = {
      for (final e in nouriKeyRules.entries)
        if (e.value.syncClass == SyncClass.deviceOnly) e.key,
    };
    expect(listed.toSet(), hasLength(listed.length), reason: 'no key twice');
    expect(listed.toSet(), synced, reason: 'firebase/firestore.rules syncedKeys() and policy.dart nouriKeyRules');
    expect(listed.toSet().intersection(deviceOnly), isEmpty);
    expect(
      deviceOnly,
      containsAll(['safety', 'dictationHint', 'account', 'notifications', 'aiHelper', 'eatingCheckIn']),
    );
  });

  test('the records rule checks the list on every write', () {
    expect(
      rules,
      contains(
        "allow create, update: if isSelf(uid) && key.matches('^[A-Za-z0-9._-]{1,100}\$') && validRecord()\n"
        '          && (key in syncedKeys() || incoming().deleted == true)\n',
      ),
    );
  });
}

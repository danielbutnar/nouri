// The record versions sync knows (data/sync/record_versions.dart) cover
// every RecordType the app defines, and the sync policy (packages/sync
// policy.dart) classifies every one of their keys.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/sync/record_versions.dart';
import 'package:nouri_sync/nouri_sync.dart';

void main() {
  test('every RecordType in lib/ is listed, with its own version', () {
    final keys = <String>{};
    final definition = RegExp(r"RecordType(?:<[^>]*>)?\(\s*key:\s*'([^']+)',\s*version:\s*([^,]+),", multiLine: true);
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      for (final m in definition.allMatches(file.readAsStringSync())) {
        // The legacy dislikes record (food_prefs_state.dart) only reads an old copy of `settings`.
        if (m.group(2)!.contains('<<')) continue;
        keys.add(m.group(1)!);
      }
    }
    expect(keys, isNotEmpty);
    expect(appRecordVersions.keys.toSet(), keys);
  });

  test('the policy knows every key (none falls to "not classified")', () {
    for (final key in appRecordVersions.keys) {
      expect(nouriKeyRules, contains(key), reason: key);
    }
  });

  test('safety, the dictation hint and the sign-in interest never leave the device', () {
    final policy = SyncPolicy.nouri(versions: appRecordVersions);
    const all = SyncConsent(everyday: true, health: HealthKind.all);
    for (final key in ['safety', 'dictationHint', 'account']) {
      expect(policy.syncs(key, all), isFalse, reason: key);
    }
    expect(policy.syncs('today', const SyncConsent(everyday: true)), isTrue);
    expect(policy.syncs('foodPreferences', const SyncConsent(everyday: true)), isFalse);
  });
}

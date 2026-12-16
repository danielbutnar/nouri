import 'dart:io';

import 'package:nouri_sync/nouri_sync.dart';
import 'package:test/test.dart';

void main() {
  const policy = SyncPolicy.nouri(
    versions: {'profile': 1, 'plan': 1, 'chat': 3, 'safety': 1, 'dictationHint': 1, 'mystery': 1},
  );
  const everyday = SyncConsent(everyday: true);
  const all = SyncConsent(everyday: true, health: true);

  test('which keys sync under which consent', () {
    expect(policy.syncs('plan', SyncConsent.off), isFalse);
    expect(policy.syncs('plan', const SyncConsent(health: true)), isFalse, reason: 'health needs everyday too');
    expect(policy.syncs('plan', everyday), isTrue);
    expect(policy.syncs('profile', everyday), isTrue);
    expect(policy.syncs('chat', everyday), isFalse);
    expect(policy.syncs('chat', all), isTrue);
    for (final c in [everyday, all]) {
      expect(policy.syncs('safety', c), isFalse);
      expect(policy.syncs('dictationHint', c), isFalse);
      expect(policy.syncs('mystery', c), isFalse, reason: 'unclassified keys are device-only');
      expect(policy.syncs('today', c), isFalse, reason: 'no known version');
    }
  });

  test('every rule gives a reason; safety and per-device hints are device-only', () {
    for (final e in nouriKeyRules.entries) {
      expect(e.value.reason.trim(), isNotEmpty, reason: e.key);
      if (e.value.healthFields.isNotEmpty) expect(e.value.syncClass, SyncClass.everyday, reason: e.key);
    }
    expect(nouriKeyRules['safety']!.syncClass, SyncClass.deviceOnly);
    expect(nouriKeyRules['dictationHint']!.syncClass, SyncClass.deviceOnly);
    expect(
      nouriKeyRules['profile']!.healthFields,
      containsAll(['heightCm', 'weightKg', 'conditions', 'otherCondition', 'medicines', 'limits', 'eatingScreen']),
    );
  });

  test('every record key the app stores is classified', () {
    final appLib = Directory('../../app/lib');
    if (!appLib.existsSync()) return markTestSkipped('app/lib not found next to packages/sync');
    final keys = <String>{};
    final pattern = RegExp(r"RecordType(?:<[^>]*>)?\(\s*key:\s*'([^']+)'", multiLine: true);
    for (final f in appLib.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      keys.addAll(pattern.allMatches(f.readAsStringSync()).map((m) => m.group(1)!));
    }
    expect(keys, isNotEmpty);
    expect(keys.difference(nouriKeyRules.keys.toSet()), isEmpty, reason: 'classify new keys in policy.dart');
  });

  test('redact strips health fields without health consent and leaves the input alone', () {
    final data = {'name': 'Ana', 'weightKg': 60, 'conditions': <String>[]};
    expect(policy.redact('profile', data, everyday), {'name': 'Ana'});
    expect(policy.redact('profile', data, all), data);
    expect(policy.redact('plan', {'weightKg': 1}, everyday), {'weightKg': 1}, reason: 'fields are per key');
    expect(data.keys, ['name', 'weightKg', 'conditions']);
  });

  test('keepLocalHealth puts back this device health fields and drops remote ones', () {
    final merged = {'name': 'B', 'weightKg': 99};
    final local = {'name': 'A', 'weightKg': 60, 'heightCm': 170};
    expect(policy.keepLocalHealth('profile', merged, local, everyday), {'name': 'B', 'weightKg': 60, 'heightCm': 170});
    expect(policy.keepLocalHealth('profile', merged, {'name': 'A'}, everyday), {'name': 'B'});
    expect(policy.keepLocalHealth('profile', merged, local, all), merged);
  });
}

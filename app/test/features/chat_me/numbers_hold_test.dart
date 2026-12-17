// Phase 5 X2: an eating check-in (0003 part 4.4, phase 4) hides numbers on
// every device of the person, not only on the phone where it opened. The
// check-in itself, with what opened it, stays on that phone; only the bare
// hold (`numbersHold`, kind "conditions") syncs. Each device here is its own
// store; "syncing" copies the hold's record text as the engine writes it,
// then invalidates the records as SyncController does after a merge.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/data/sync/record_versions.dart';
import 'package:nouri/features/chat_me/eating_check_in_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../support/seed.dart';

/// A device: its own store and app state, on the fixed test clock.
({MemoryUserDataRepository store, ProviderContainer c}) _device() {
  final store = setUpStore();
  final c = ProviderContainer(overrides: testOverrides(store: store, demo: false));
  addTearDown(c.dispose);
  return (store: store, c: c);
}

/// What the sync engine does with a pulled record: writes its text and reloads every slice.
void _arrive(({MemoryUserDataRepository store, ProviderContainer c}) device, String text) {
  device.store.documents['numbersHold'] = text;
  device.c.invalidate(userRecordsProvider);
}

/// A hold record as another device saved it, [minutes] after the test clock.
String _hold(bool held, {int minutes = 1}) => jsonEncode({
  'version': 1,
  'savedAt': demoNow.add(Duration(minutes: minutes)).toIso8601String(),
  'data': {'held': held},
});

Map<String, Object?>? _data(MemoryUserDataRepository store, String key) =>
    storedJson(store, key)?['data'] as Map<String, Object?>?;

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('on the phone where it opens nothing changes, and the hold carries only "held"', () async {
    final a = _device();
    expect(a.c.read(numbersShownProvider), isTrue);
    a.c.read(eatingCheckInProvider.notifier).open('purging');
    await _settle();
    expect(a.c.read(numbersShownProvider), isFalse);
    expect(_data(a.store, 'eatingCheckIn')?['trigger'], 'purging', reason: 'the check-in keeps its trigger here');
    expect(_data(a.store, 'numbersHold'), {'held': true});
    expect(a.store.documents['numbersHold'], isNot(contains('purging')));
    // The phase 4 way back is unchanged: no tap counts before the questions were answered again.
    expect(a.c.read(eatingCheckInProvider.notifier).close(gates: a.c.read(gatesProvider)), isFalse);
    a.c.read(eatingCheckInProvider.notifier).answered();
    await _settle();
    expect(_data(a.store, 'numbersHold'), {'held': true}, reason: 'answering again does not end the hold');
    expect(a.c.read(eatingCheckInProvider.notifier).close(gates: a.c.read(gatesProvider)), isTrue);
    await _settle();
    expect(a.c.read(numbersShownProvider), isTrue);
    expect(_data(a.store, 'numbersHold'), {'held': false});
  });

  test('a second device hides numbers too and asks the questions again before its own tap', () async {
    final a = _device(), b = _device();
    a.c.read(eatingCheckInProvider.notifier).open('purging');
    await _settle();
    expect(b.c.read(numbersShownProvider), isTrue);
    _arrive(b, a.store.documents['numbersHold']!);
    expect(b.c.read(eatingCheckInProvider).open, isTrue);
    expect(b.c.read(eatingCheckInProvider).trigger, isNull, reason: 'what opened it never reaches B');
    expect(b.c.read(numbersShownProvider), isFalse);
    await _settle();
    expect(_data(b.store, 'eatingCheckIn')?['openedAt'], isNotNull, reason: 'B keeps it through a restart');
    // The same way back on B: refused until the questions were answered again there.
    expect(b.c.read(eatingCheckInProvider.notifier).close(gates: b.c.read(gatesProvider)), isFalse);
    b.c.read(eatingCheckInProvider.notifier).answered();
    expect(b.c.read(eatingCheckInProvider.notifier).close(gates: b.c.read(gatesProvider)), isTrue);
    await _settle();
    expect(b.c.read(numbersShownProvider), isTrue);
    expect(_data(b.store, 'numbersHold'), {'held': false});
  });

  test('ended on another device after it opened: ended here too', () async {
    final a = _device();
    a.c.read(eatingCheckInProvider.notifier).open('purging');
    await _settle();
    _arrive(a, _hold(false));
    expect(a.c.read(eatingCheckInProvider).open, isFalse);
    expect(a.c.read(numbersShownProvider), isTrue);
    await _settle();
    expect(_data(a.store, 'eatingCheckIn'), isEmpty, reason: 'stored as ended');
  });

  test('a "not held" older than the open check-in never ends it (tighten only)', () async {
    final a = _device();
    a.c.read(eatingCheckInProvider.notifier).open('purging');
    await _settle();
    _arrive(a, _hold(false, minutes: -1));
    expect(a.c.read(eatingCheckInProvider).open, isTrue);
    expect(a.c.read(numbersShownProvider), isFalse);
    // Nor an unreadable record.
    _arrive(a, 'not json');
    expect(a.c.read(eatingCheckInProvider).open, isTrue);
  });

  test('a check-in opened before X2 (no hold yet) tells the other devices at the next start', () async {
    final store = setUpStore();
    await UserRecords(store).save(eatingCheckInRecord, EatingCheckIn(openedAt: demoNow, trigger: 'purging'));
    expect(store.documents, isNot(contains('numbersHold')));
    final c = ProviderContainer(overrides: testOverrides(store: store, demo: false));
    addTearDown(c.dispose);
    expect(c.read(numbersShownProvider), isFalse);
    await _settle();
    expect(_data(store, 'numbersHold'), {'held': true});
  });

  group('sync policy', () {
    final policy = SyncPolicy.nouri(versions: appRecordVersions);
    test('the hold syncs only with the "conditions" kind; the check-in never', () {
      expect(nouriKeyRules['numbersHold']!.syncClass, SyncClass.health);
      expect(nouriKeyRules['numbersHold']!.kind, HealthKind.conditions);
      expect(policy.syncs('numbersHold', const SyncConsent(everyday: true)), isFalse);
      expect(
        policy.syncs('numbersHold', const SyncConsent(everyday: true, health: {HealthKind.body, HealthKind.notes})),
        isFalse,
      );
      expect(policy.syncs('numbersHold', const SyncConsent(everyday: true, health: {HealthKind.conditions})), isTrue);
      expect(policy.syncs('eatingCheckIn', SyncConsent.all), isFalse);
    });
  });
}

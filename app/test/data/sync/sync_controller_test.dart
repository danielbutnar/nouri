// The sync controller (data/sync/sync_controller.dart) with two or three
// simulated devices on one fake Firebase: consent, sync both ways, local
// saves pushed after the debounce, health answers on and off, switching sync
// off, delete everywhere, account deletion and what another device does when
// it learns of it, a sign-in that ended, offline, sign-out, and the default
// build without a backend.
import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/data/sync/sync_controller.dart';
import 'package:nouri/data/sync/sync_storage.dart';
import 'package:nouri/features/account/account_card.dart';
import 'package:nouri/features/account/account_sheets.dart';
import 'package:nouri/features/account/account_state.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/conditions/approaches_state.dart';
import 'package:nouri/features/habits/habit_state.dart';
import 'package:nouri/features/today_log/water_state.dart';
import 'package:nouri/features/voice/dictation.dart';
import 'package:nouri/platform/push/push_api.dart';
import 'package:nouri/platform/push/push_controller.dart';
import 'package:nouri/data/sync/record_versions.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../support/seed.dart';
import '../../support/sync_fakes.dart';

const _everyday = SyncConsent(everyday: true);

/// The account's server side, with a sync run held half-way while [gate] is set: after it read the consent
/// ([holdPull] false) or inside the engine, after the pull and before the push ([holdPull] true). A run is then under
/// way for as long as the test wants.
class _GatedAccount implements SyncAccount {
  _GatedAccount(this.inner) : records = _GatedRemote(inner.records);

  final MemorySyncAccount inner;
  Completer<void>? gate;
  bool holdPull = false;
  bool waiting = false;

  @override
  final _GatedRemote records;

  Future<void> _hold() async {
    final g = gate;
    if (g == null) return;
    waiting = true;
    await g.future;
    waiting = false;
  }

  @override
  bool get healthFromSingleSwitch => inner.healthFromSingleSwitch;

  @override
  Future<SyncConsent> readConsent() async {
    final consent = await inner.readConsent();
    if (!holdPull) await _hold();
    return consent;
  }

  @override
  Future<void> writeConsent(SyncConsent consent) => inner.writeConsent(consent);

  @override
  String? get consentEpoch => inner.consentEpoch;

  @override
  bool get deleting => inner.deleting;

  @override
  bool get found => inner.found;

  /// Called after the records are deleted and before deleteEverything returns (the household, invites and user doc
  /// requests, then the auth delete, are still to come in the real client).
  Future<void> Function()? midDelete;

  @override
  Future<void> deleteEverything({Future<void> Function()? beforeDelete}) async {
    await inner.deleteEverything(beforeDelete: beforeDelete);
    await midDelete?.call();
  }
}

class _GatedRemote implements SyncRemote {
  _GatedRemote(this.inner);

  final MemorySyncRemote inner;
  late _GatedAccount account;

  @override
  Future<List<RemoteRecord>> changedSince(DateTime? since) async {
    final changed = await inner.changedSince(since);
    if (account.holdPull) await account._hold();
    return changed;
  }

  @override
  Future<List<RemoteRecord>> all() => inner.all();

  @override
  Future<RemoteRecord?> get(String key) => inner.get(key);

  @override
  Future<List<RemoteWriteResult>> commit(List<RemoteWrite> writes) => inner.commit(writes);

  @override
  int get maxBatch => inner.maxBatch;
}

const _all = SyncConsent(everyday: true, health: HealthKind.all);

class _Phone {
  _Phone(this.device) : app = device.container() {
    addTearDown(app.dispose);
    app.read(syncControllerProvider);
  }

  final FakeDevice device;
  final ProviderContainer app;

  SyncController get sync => app.read(syncControllerProvider.notifier);
  SyncState get state => app.read(syncControllerProvider);

  Future<void> signUp([String email = 'ana@example.org']) async {
    expect(await device.auth.createAccount(email: email, password: 'secret12'), SignInResult.signedIn);
    await sync.ready();
  }

  Future<void> signIn([String email = 'ana@example.org']) async {
    expect(await device.auth.signInWithEmail(email: email, password: 'secret12'), SignInResult.signedIn);
    await sync.ready();
  }

  Future<SyncReport?> syncNow() async {
    final r = await sync.syncNow();
    await settle();
    return r;
  }

  Map<String, Object?>? data(String key) {
    final text = device.store.read(key);
    return text == null ? null : (jsonDecode(text) as Map)['data'] as Map<String, Object?>;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeFirebase server;
  setUp(() => server = FakeFirebase());

  String uid() => server.accounts.values.first.uid;
  Map<String, Object?>? remote(String key) {
    final text = server.records(uid())[key];
    return text == null ? null : jsonDecode(text) as Map<String, Object?>;
  }

  test('the default build has no backend: local-only sign-in and sync off, no storage needed', () {
    final app = ProviderContainer(overrides: testOverrides());
    addTearDown(app.dispose);
    expect(app.read(authRepositoryProvider), isA<LocalOnlyAuthRepository>());
    expect(app.read(syncControllerProvider), const SyncState());
    expect(app.read(syncControllerProvider).configured, isFalse);
    expect(() => app.read(syncStorageProvider), throwsA(anything));
  });

  test('signed in, sync stays off until consent; nothing reaches the server before', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.syncNow();
    expect(a.state.active, isFalse);
    expect(a.state.phase, SyncPhase.off);
    expect(server.records(uid()), isEmpty);
    expect(server.account(uid()).stored, isNull);
  });

  test('while this phone\'s sync is off, a run does not ask Firebase Auth about the account (review of A3)', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    final before = a.device.auth.checks;
    await a.syncNow();
    await a.syncNow();
    expect(a.device.auth.checks, before, reason: 'no accounts:lookup while nothing can be pushed');
    expect(a.state.phase, SyncPhase.off);
    // Sync on: every run checks first, so nothing is pushed into an account deleted elsewhere.
    await a.sync.turnOn(_everyday);
    expect(a.device.auth.checks, greaterThan(before));
  });

  test('a phone signed in with sync off still learns of the deletion once its session fails', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    final b = _Phone(FakeDevice(server));
    await b.signIn();
    await b.syncNow();
    expect(b.state.deviceOn, isFalse);
    final id = uid();
    expect(await a.device.auth.reauthenticate(password: 'secret12'), SignInResult.done);
    expect(await a.sync.deleteAccount(removeLocal: false), SignInResult.done);
    // B's id token outlives the account by up to an hour; then the refresh fails (live: USER_NOT_FOUND).
    server.account(id).failWith = const AuthException(AuthErrorKind.accountGone, 'USER_NOT_FOUND');
    await b.syncNow();
    expect(b.state.notice, AccountNotice.accountGone);
    expect(b.device.auth.status, isA<LocalOnly>());
  });

  test('turning sync on stores consent for the account and pushes everyday data without health fields', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    expect(await a.sync.turnOn(_everyday), SyncActionResult.done);
    await settle();
    expect(server.account(uid()).stored, _everyday);
    expect(a.state.active, isTrue);
    expect(a.state.phase, SyncPhase.idle);
    expect(a.state.lastSynced, isNotNull);
    expect(server.records(uid()).keys, containsAll(['today', 'water', 'settings', 'profile']));
    // Health records and fields stay on the phone without the health switch.
    expect(server.records(uid()).keys, isNot(contains('foodPreferences')));
    expect(remote('profile')!.keys, isNot(contains('eatingScreen')));
    expect(remote('profile')![healthOmittedField], isTrue);
    // Never synced: device-only keys.
    expect(server.records(uid()).keys, isNot(contains('safety')));
  });

  test('a second device signs in, takes the account\'s switches, and receives the data', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    final b = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
    await b.signIn();
    expect(await b.sync.fetchConsent(), _everyday);
    await b.sync.turnOn(_everyday);
    await settle();
    expect(b.data('water'), a.data('water'));
    expect(b.data('today'), a.data('today'));
    // The profile arrived without the health fields, which stay on A only.
    expect(b.data('profile')!.keys, isNot(contains('eatingScreen')));
    expect(a.data('profile')!.keys, contains('eatingScreen'));
  });

  test('edits on both devices meet: each save is pushed after the debounce, and the other pulls it', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    final b = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
    await b.signIn();
    await b.sync.turnOn(_everyday);
    await settle();
    final water = a.app.read(todayWaterProvider);

    // A saves: the scheduler waits for a quiet moment (3 s), then syncs.
    a.app.read(waterLogProvider.notifier).addMl(250);
    await settle();
    final debounce = a.device.pending.where((t) => t.duration == const Duration(seconds: 3));
    expect(debounce, isNotEmpty);
    debounce.last.fire();
    await settle();
    // B changes a setting meanwhile and syncs: it pulls A's water and pushes its setting.
    b.app.read(settingsProvider.notifier).toggleNumbers();
    await settle();
    await b.syncNow();
    expect(b.app.read(todayWaterProvider), water + 250);
    await a.syncNow();
    expect(a.app.read(settingsProvider).numbers, b.app.read(settingsProvider).numbers);
    expect(a.app.read(todayWaterProvider), water + 250);
  });

  test('app resume asks for a sync (debounced)', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    for (final t in a.device.pending) {
      t.cancel();
    }
    a.sync.poke();
    expect(a.device.pending.single.duration, const Duration(seconds: 3));
  });

  group('health consent per kind (S5a)', () {
    test('the stored state of before S5 maps "Health answers" on to every kind and off to none (D6)', () {
      expect(savedConsent({'everyday': true, 'health': true}), (_all, true));
      expect(savedConsent({'everyday': true, 'health': false}), (_everyday, false));
      expect(savedConsent({'everyday': true}), (_everyday, false));
      expect(savedConsent({'everyday': false, 'health': true}), (const SyncConsent(health: HealthKind.all), false));
      expect(
        savedConsent({
          'everyday': true,
          'kinds': ['body', 'x'],
        }),
        (const SyncConsent(everyday: true, health: {HealthKind.body}), false),
      );
    });

    test('a phone updated from before S5: every kind until the account says otherwise, never more', () async {
      final a = _Phone(FakeDevice(server));
      await a.signUp();
      await a.sync.turnOn(_all);
      await settle();
      // The phone's stored state and the account document as a version from before S5 left them.
      await a.device.storage.writeAccount('sync', jsonEncode({'deviceOn': true, 'everyday': true, 'health': true}));
      final account = server.account(uid());
      account.doc = {
        'createdAt': DateTime.utc(2026, 12, 1),
        'syncConsentAt': account.doc!['syncConsentAt'],
        'healthSyncConsent': true,
      };
      final updated = _Phone(a.device);
      expect(updated.state.consent, _all);
      expect(updated.state.kindsNoticeDue, isTrue);
      await updated.sync.ready();
      await updated.syncNow();
      expect(updated.state.consent, _all);
      expect(updated.state.showKindsNotice, isTrue);
      // The person (on any device) keeps only body: this phone follows the account, and the notice goes.
      await account.writeConsent(const SyncConsent(everyday: true, health: {HealthKind.body}));
      await updated.syncNow();
      expect(updated.state.consent, const SyncConsent(everyday: true, health: {HealthKind.body}));
      expect(updated.state.showKindsNotice, isFalse);
      final saved = jsonDecode(updated.device.storage.readAccount('sync')!) as Map;
      expect(saved['kinds'], ['body']);
      expect(saved.containsKey('health'), isFalse);
    });

    test('the stored "Health answers" on never widens an account whose switch is off', () async {
      final a = _Phone(FakeDevice(server));
      await a.signUp();
      await a.sync.turnOn(_everyday);
      await settle();
      await a.device.storage.writeAccount('sync', jsonEncode({'deviceOn': true, 'everyday': true, 'health': true}));
      final updated = _Phone(a.device);
      await updated.sync.ready();
      await updated.syncNow();
      expect(updated.state.consent, _everyday);
      expect(remote('profile')!.keys, isNot(contains('eatingScreen')));
      expect(server.records(uid()).keys, isNot(contains('foodPreferences')));
    });

    test('kinds switched on and off one by one: only that kind leaves the account; turnOn withdraws the kinds it '
        'drops', () async {
      final a = _Phone(FakeDevice(server));
      await a.signUp();
      await a.sync.turnOn(const SyncConsent(everyday: true, health: {HealthKind.food, HealthKind.notes}));
      await settle();
      expect(server.records(uid()).keys, contains('foodPreferences'));
      expect(await a.sync.setHealthKind(HealthKind.notes, false), SyncActionResult.done);
      await settle();
      expect(server.account(uid()).stored, const SyncConsent(everyday: true, health: {HealthKind.food}));
      expect(server.records(uid()).keys, contains('foodPreferences'));
      expect(remote('profile')![healthSentField], ['food']);
      expect(await a.sync.setHealthKind(HealthKind.body, true), SyncActionResult.done);
      await settle();
      expect(remote('profile')![healthSentField], ['body', 'food']);
      // Turning on again with fewer kinds (a consent sheet) removes the dropped one from the account.
      await a.sync.turnOn(const SyncConsent(everyday: true, health: {HealthKind.body}));
      await settle();
      expect(server.records(uid()).keys, isNot(contains('foodPreferences')));
      expect(remote('profile')![healthSentField], ['body']);
      expect(a.data('foodPreferences'), isNotNull);
    });
  });

  test('health answers: on syncs them, off deletes them from the account and keeps them on the phone', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    expect(await a.sync.setHealthKinds(HealthKind.all), SyncActionResult.done);
    await settle();
    expect(server.account(uid()).stored, _all);
    expect(remote('profile')!.keys, contains('eatingScreen'));
    expect(server.records(uid()).keys, contains('foodPreferences'));

    expect(await a.sync.setHealthKinds(const {}), SyncActionResult.done);
    await settle();
    expect(server.account(uid()).stored, _everyday);
    expect(remote('profile')!.keys, isNot(contains('eatingScreen')));
    expect(server.records(uid()).keys, isNot(contains('foodPreferences')));
    expect(a.data('profile')!.keys, contains('eatingScreen'));
    expect(a.data('foodPreferences'), isNotNull);
  });

  test('withdrawing "conditions and medicines" while syncing deletes the approaches on the account and every phone '
      '(review round 3)', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_all);
    await settle();
    final approaches = jsonEncode({
      'version': 1,
      'savedAt': '2026-12-16T10:00:00.000',
      'data': {
        'choices': {
          'diabetes2': {'startedOn': '2026-12-01'},
        },
      },
    });
    await a.app.read(userDataProvider).write('approaches', approaches);
    await a.syncNow();
    expect(remote('approaches'), isNotNull);
    final b = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
    await b.signIn();
    await b.sync.turnOn(_all);
    await settle();
    expect(b.data('approaches'), isNotNull);
    // A withdraws the consent: the app removes the record on the phone (profile_state.dart, approaches_state.dart).
    await a.app.read(userRecordsProvider).remove(approachesRecord);
    await a.syncNow();
    final doc = server.account(uid()).records.docs['approaches']!;
    expect((doc.deleted, doc.data), (true, ''), reason: 'a tombstone: nothing of the condition is left');
    await b.syncNow();
    expect(b.data('approaches'), isNull);
    // A new phone that takes the account's data gets no approach back without a new Start (0015 decision 2).
    final c = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
    await c.signIn();
    expect(await c.sync.turnOn(_all, start: FirstSyncChoice.account), SyncActionResult.done);
    await settle();
    expect(c.data('approaches'), isNull);
  });

  test('consent with health on a new device: turning health off there withdraws it for the account', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_all);
    await settle();
    expect(server.records(uid()).keys, contains('foodPreferences'));
    final b = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
    await b.signIn();
    expect(await b.sync.fetchConsent(), _all);
    await b.sync.turnOn(_everyday);
    await settle();
    expect(server.account(uid()).stored, _everyday);
    expect(server.records(uid()).keys, isNot(contains('foodPreferences')));
    expect(b.data('foodPreferences'), isNull);
  });

  test('switching sync off deletes the account copy; the other device hears it and keeps its own', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    final b = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
    await b.signIn();
    await b.sync.turnOn(_everyday);
    await settle();
    expect(await a.sync.turnOff(), SyncActionResult.done);
    expect(server.records(uid()), isEmpty);
    expect(server.account(uid()).stored, SyncConsent.off);
    expect(a.state.active, isFalse);
    await b.syncNow();
    expect(b.state.active, isFalse);
    expect(b.state.notice, AccountNotice.syncOffElsewhere);
    expect(b.data('water'), isNotNull);
    expect(a.data('water'), isNotNull);
  });

  test('switched off elsewhere, then on again here: every record goes back to the account (review round 1)', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    final b = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
    await b.signIn();
    await b.sync.turnOn(_everyday);
    await settle();
    final before = server.records(uid()).keys.toSet();
    expect(before, isNotEmpty);
    expect(await a.sync.turnOff(), SyncActionResult.done);
    await b.syncNow();
    expect(b.state.notice, AccountNotice.syncOffElsewhere);
    expect(await b.sync.turnOn(_everyday), SyncActionResult.done);
    await settle();
    expect(b.state.phase, SyncPhase.idle);
    expect(server.records(uid()).keys, containsAll(before));
    final c = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
    await c.signIn();
    await c.sync.turnOn(_everyday);
    await settle();
    expect(c.data('water'), b.data('water'));
  });

  test(
    'switched off and on again elsewhere while a third phone slept: its records go back too (review round 2)',
    () async {
      final a = _Phone(FakeDevice(server));
      await a.signUp();
      await a.sync.turnOn(_everyday);
      final b = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
      await b.signIn();
      await b.sync.turnOn(_everyday);
      final c = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
      await c.signIn();
      await c.sync.turnOn(_everyday);
      await settle();
      // Only C holds the habit; B does not open Nouri before the off/on.
      c.app.read(habitProvider.notifier).save(cue: 'after coffee', action: 'a glass of water');
      await c.syncNow();
      expect(server.records(uid()).keys, contains('habit'));
      expect(await a.sync.turnOff(), SyncActionResult.done);
      await b.syncNow();
      expect(await b.sync.turnOn(_everyday), SyncActionResult.done);
      await settle();
      expect(server.records(uid()).keys, isNot(contains('habit')));
      // C wakes up: the account's sync is on (again), its habit equals its old base.
      await c.syncNow();
      expect(server.records(uid()).keys, contains('habit'), reason: "C's record is back in the account");
      final d = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
      await d.signIn();
      await d.sync.turnOn(_everyday);
      await settle();
      expect(d.data('habit'), c.data('habit'));
    },
  );

  test('sync off and on, then "Delete all my data" here: a phone that slept through both does not undo it '
      '(review round 3)', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    final b = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
    await b.signIn();
    await b.sync.turnOn(_everyday);
    await settle();
    b.app.read(habitProvider.notifier).save(cue: 'after coffee', action: 'a glass of water');
    await b.syncNow();
    await a.syncNow();
    expect(server.records(uid()).keys, contains('habit'));
    // A: off and on again (a new epoch), then delete everywhere. B sleeps through it all.
    expect(await a.sync.turnOff(), SyncActionResult.done);
    expect(await a.sync.turnOn(_everyday), SyncActionResult.done);
    await settle();
    expect(await a.sync.deleteEverywhere(), SyncActionResult.done);
    await settle();
    expect(server.records(uid()), isEmpty);
    // B wakes up: its bases are detached for the new epoch, and the tombstones still wipe what it had synced.
    await b.syncNow();
    expect(server.records(uid()), isEmpty, reason: 'nothing pushed back over the tombstones');
    expect(b.data('habit'), isNull);
    await a.syncNow();
    expect(a.data('habit'), isNull);
  });

  test(
    '"Delete all my data" while syncing: deleted here, tombstones in the account, wiped on the other device',
    () async {
      final a = _Phone(FakeDevice(server));
      await a.signUp();
      await a.sync.turnOn(_everyday);
      final b = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
      await b.signIn();
      await b.sync.turnOn(_everyday);
      await settle();
      expect(b.data('water'), isNotNull);
      expect(await a.sync.deleteEverywhere(), SyncActionResult.done);
      expect(a.device.store.keys, isEmpty);
      expect(server.records(uid()), isEmpty);
      await b.syncNow();
      expect(b.data('water'), isNull);
      expect(b.data('today'), isNull);
    },
  );

  test('"Delete all my data" while syncing and offline deletes nothing', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    await settle();
    final before = {...a.device.store.documents};
    server.account(uid()).records.failWith = const FirestoreException(FirestoreErrorKind.network, 'network');
    expect(await a.sync.deleteEverywhere(), SyncActionResult.offline);
    expect(a.device.store.documents, before);
  });

  for (final removeLocal in [false, true]) {
    test('deleting the account (${removeLocal ? 'and' : 'keeping'} this phone\'s data): the server is empty, '
        'the other device learns, removes the synced copy and keeps what never synced', () async {
      final a = _Phone(FakeDevice(server));
      await a.signUp();
      await a.sync.turnOn(_everyday);
      final bStore = MemoryUserDataRepository();
      final b = _Phone(FakeDevice(server, store: bStore));
      await b.signIn();
      await b.sync.turnOn(_everyday);
      await settle();
      // B has something of its own that never synced: a device-only record.
      await UserRecords(bStore).save(dictationHintRecord, true);
      final id = uid();

      expect(await a.device.auth.reauthenticate(password: 'secret12'), SignInResult.done);
      expect(await a.sync.deleteAccount(removeLocal: removeLocal), SignInResult.done);
      expect(server.records(id), isEmpty);
      expect(server.account(id).deleted, isTrue);
      expect(server.deleted, contains(id));
      expect(a.state.notice, AccountNotice.accountDeleted);
      expect(a.device.auth.status, isA<LocalOnly>());
      expect(a.device.store.keys.isEmpty, removeLocal);
      expect(a.device.storage.meta.keys, isEmpty);

      await b.syncNow();
      expect(b.state.notice, AccountNotice.accountGone);
      expect(b.device.auth.status, isA<LocalOnly>());
      expect(b.data('water'), isNull);
      expect(b.data('today'), isNull);
      expect(bStore.read('dictationHint'), isNotNull);
      expect(b.device.storage.meta.keys, isEmpty);
    });
  }

  test(
    'a phone that syncs while the account is being deleted still removes the synced copy (review round 4)',
    () async {
      final a = _Phone(FakeDevice(server));
      await a.signUp();
      await a.sync.turnOn(_everyday);
      final b = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
      await b.signIn();
      await b.sync.turnOn(_everyday);
      await settle();
      expect(b.data('today'), isNotNull);
      final id = uid();
      // B's run comes between "sync off" and the deletion of the records and the sign-in account.
      server.account(id).midDelete = () async {
        await b.syncNow();
        expect(b.state.notice, isNot(AccountNotice.syncOffElsewhere));
      };
      expect(await a.device.auth.reauthenticate(password: 'secret12'), SignInResult.done);
      expect(await a.sync.deleteAccount(removeLocal: false), SignInResult.done);
      await b.syncNow();
      expect(b.state.notice, AccountNotice.accountGone);
      expect(b.device.auth.status, isA<LocalOnly>());
      expect(b.data('today'), isNull);
      expect(b.data('water'), isNull);
    },
  );

  test('a deletion that fails after sync was switched off switches it back on and blames no other device '
      '(review round 4)', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    final b = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
    await b.signIn();
    await b.sync.turnOn(_everyday);
    await settle();
    final id = uid();
    server.account(id).midDelete = () async =>
        throw const FirestoreException(FirestoreErrorKind.network, 'offline while leaving the household');
    expect(await a.device.auth.reauthenticate(password: 'secret12'), SignInResult.done);
    expect(await a.sync.deleteAccount(removeLocal: false), SignInResult.offline);
    expect(server.account(id).stored?.everyday, isTrue);
    for (final phone in [a, b]) {
      await phone.syncNow();
      expect(phone.state.notice, isNull);
      expect(phone.state.active, isTrue);
      expect(phone.state.phase, SyncPhase.idle);
    }
    expect(server.records(id), isNotEmpty);
  });

  test(
    'a deletion left unfinished pauses sync on every phone, says so, and keeps the bases (review round 4)',
    () async {
      final a = _Phone(FakeDevice(server));
      await a.signUp();
      await a.sync.turnOn(_everyday);
      final b = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
      await b.signIn();
      await b.sync.turnOn(_everyday);
      await settle();
      final id = uid();
      // The deletion stopped after "sync off" and its undo failed too (the phone went offline for good).
      final account = server.account(id);
      account.stored = SyncConsent.off;
      account.deletingStored = true;
      final metaBefore = b.device.storage.meta.keys.toSet();
      await b.syncNow();
      expect(b.state.notice, AccountNotice.deletionUnfinished);
      expect(b.state.active, isFalse);
      expect(b.device.storage.meta.keys.toSet(), metaBefore);
      expect(noticeText(b.state.notice!), contains('Delete my account'));
    },
  );

  test(
    'the reminder server out of reach does not block deleting the account; the person is told (review round 4)',
    () async {
      var called = 0;
      final device = FakeDevice(server)
        ..extra = [
          pushBeforeDeleteProvider.overrideWithValue(() async {
            called++;
            throw const PushException(PushErrorKind.network);
          }),
        ];
      final a = _Phone(device);
      await a.signUp();
      await a.sync.turnOn(_everyday);
      await settle();
      final id = uid();
      expect(await a.device.auth.reauthenticate(password: 'secret12'), SignInResult.done);
      expect(await a.sync.deleteAccount(removeLocal: false), SignInResult.done);
      expect(called, 1);
      expect(server.records(id), isEmpty);
      expect(server.deleted, contains(id));
      expect(a.sync.reminderServerMissed, isTrue);
      expect(deletedToast(reminderServerMissed: true), contains('reminder server'));
      expect(deletedToast(reminderServerMissed: true), contains('two months'));
    },
  );

  test('deleting the account offline deletes nothing', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    await settle();
    server.account(uid()).failWith = const FirestoreException(FirestoreErrorKind.network, 'network');
    expect(await a.sync.deleteAccount(removeLocal: false), SignInResult.offline);
    expect(server.deleted, isEmpty);
    expect(server.records(uid()), isNotEmpty);
    expect(a.device.auth.status, isA<SignedIn>());
  });

  test('a sign-in that ended (not a deletion) keeps the data and says so', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    await settle();
    server.revoked.add(a.device.auth);
    await a.syncNow();
    expect(a.state.notice, AccountNotice.sessionEnded);
    expect(a.device.auth.status, isA<LocalOnly>());
    expect(a.data('water'), isNotNull);
    // Signing in again carries on from the same bases.
    server.revoked.clear();
    final metaBefore = a.device.storage.meta.keys.toSet();
    await a.signIn();
    expect(a.device.storage.meta.keys.toSet(), metaBefore);
    expect(a.state.active, isTrue);
  });

  test('offline: the status says so and nothing is lost', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    await settle();
    server.offline = true;
    await a.syncNow();
    expect(a.state.phase, SyncPhase.offline);
    server.offline = false;
    server.account(uid()).records.failWith = const FirestoreException(FirestoreErrorKind.network, 'network');
    await a.syncNow();
    expect(a.state.phase, SyncPhase.offline);
    server.account(uid()).records.failWith = null;
    await a.syncNow();
    expect(a.state.phase, SyncPhase.idle);
  });

  test('an unexpected error shows as an error and sync carries on', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    await settle();
    server.account(uid()).records.failWith = const FirestoreException(FirestoreErrorKind.permissionDenied, 'DENIED');
    await a.syncNow();
    expect(a.state.phase, SyncPhase.error);
    expect(a.state.problem, isNotNull);
    server.account(uid()).records.failWith = null;
    await a.syncNow();
    expect(a.state.phase, SyncPhase.idle);
    expect(a.state.problem, isNull);
  });

  test('a save made while a run is pushing starts from what the run just pulled (review round 1)', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    await settle();
    final b = _Phone(FakeDevice(server, store: MemoryUserDataRepository()));
    await b.signIn();
    await b.sync.turnOn(_everyday);
    await settle();
    final before = b.app.read(settingsProvider).numbers;
    a.app.read(settingsProvider.notifier).toggleNumbers();
    await settle();
    await a.syncNow();
    final remote = server.account(uid()).records;
    b.app.read(waterLogProvider.notifier).addMl(250);
    await settle();
    final gate = Completer<void>();
    var held = false;
    remote.beforeCommit = (_) async {
      held = true;
      await gate.future;
    };
    final run = b.sync.syncNow();
    for (var i = 0; i < 50 && !held; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(held, isTrue);
    b.app.read(settingsProvider.notifier).setReminders(1);
    await settle();
    remote.beforeCommit = null;
    gate.complete();
    await run;
    await settle();
    await b.syncNow();
    await a.syncNow();
    final settings = jsonDecode(remote.docs['settings']!.data) as Map;
    expect(settings['reminders'], 1);
    expect(settings['numbers'], !before, reason: "A's change survives B's unrelated edit");
    expect(a.app.read(settingsProvider).numbers, !before);
    expect(b.app.read(settingsProvider).numbers, !before);
  });

  test(
    'one unauthenticated answer while the account is fine: an error to retry, sync carries on (review round 1)',
    () async {
      final a = _Phone(FakeDevice(server));
      await a.signUp();
      await a.sync.turnOn(_everyday);
      await settle();
      final remote = server.account(uid()).records;
      remote.failWith = const FirestoreException(FirestoreErrorKind.unauthenticated, 'UNAUTHENTICATED');
      final r = await a.syncNow();
      remote.failWith = null;
      expect(r!.outcome, SyncOutcome.failed);
      expect(a.state.phase, SyncPhase.error);
      a.app.read(settingsProvider.notifier).toggleNumbers();
      await settle();
      expect(a.device.pending, isNotEmpty, reason: 'a save still schedules a sync');
      for (final t in a.device.pending.toList()) {
        t.fire();
      }
      await settle();
      expect(server.records(uid())['settings'], contains('"numbers":${a.app.read(settingsProvider).numbers}'));
      expect(a.state.phase, SyncPhase.idle);
    },
  );

  test('a run that throws shows an error, not "Syncing…" for ever', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    await settle();
    server.account(uid()).records.failWith = ArgumentError('boom');
    await a.syncNow();
    expect(a.state.phase, SyncPhase.error);
  });

  for (final remove in [false, true]) {
    test('sign out ${remove ? 'and remove' : 'keeping'} this phone\'s data', () async {
      final a = _Phone(FakeDevice(server));
      await a.signUp();
      await a.sync.turnOn(_everyday);
      await settle();
      await a.sync.signOut(removeData: remove);
      expect(a.device.auth.status, isA<LocalOnly>());
      expect(a.device.store.keys.isEmpty, remove);
      expect(a.device.storage.meta.keys.isEmpty, remove);
      // The account and its server copy are not touched.
      expect(server.records(uid()), isNotEmpty);
      expect(server.account(uid()).stored, _everyday);
    });
  }

  test('signing in as someone else on a phone with no data of anyone\'s starts from no bases', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    await settle();
    expect(a.device.storage.meta.keys, isNotEmpty);
    await a.sync.signOut(removeData: true);
    await a.signUp('mihai@example.org');
    expect(a.device.storage.meta.keys.where((k) => k != '${SyncStorage.metaPrefix}@lastPull'), isEmpty);
    expect(a.state.active, isFalse);
    expect(a.state.foreignData, isFalse);
  });

  group('a shared phone (F2)', () {
    String uidOf(String email) => server.accounts[email]!.uid;

    /// Ana syncs on this phone and signs out keeping her data; Mihai signs in on it.
    Future<_Phone> anaThenMihai({bool mihaiHasData = false}) async {
      if (mihaiHasData) {
        // Mihai's own phone, synced already.
        final m = _Phone(FakeDevice(server));
        await m.signUp('mihai@example.org');
        _edit(m.device.store, 'profile', (d) => {...d, 'name': 'Mihai'});
        await m.sync.turnOn(_everyday);
        await settle();
        await m.sync.signOut(removeData: false);
      }
      final p = _Phone(FakeDevice(server));
      await p.signUp();
      await p.sync.turnOn(_everyday);
      await settle();
      await p.sync.signOut(removeData: false);
      if (mihaiHasData) {
        await p.signIn('mihai@example.org');
      } else {
        await p.signUp('mihai@example.org');
      }
      await settle();
      return p;
    }

    test("another account never gets this phone's data: sync stays off, Ana's bases stay", () async {
      final p = await anaThenMihai();
      final mihai = uidOf('mihai@example.org');
      expect(p.state.foreignData, isTrue);
      expect(p.state.active, isFalse);
      final bases = p.device.storage.meta.keys.toSet();
      expect(bases, isNotEmpty);
      expect(await p.sync.turnOn(_everyday), SyncActionResult.failed);
      await p.syncNow();
      expect(server.records(mihai), isEmpty);
      expect(server.account(mihai).stored, isNull);
      // A save on the phone is not pushed either.
      p.app.read(waterLogProvider.notifier).addMl(250);
      await settle();
      for (final t in p.device.pending) {
        t.fire();
      }
      await settle();
      expect(server.records(mihai), isEmpty);
      expect(p.device.storage.meta.keys.toSet(), bases);
    });

    test('Ana signing in again carries on with her bases, no question', () async {
      final p = await anaThenMihai();
      await p.sync.signOut(removeData: false);
      await p.signIn();
      expect(p.state.foreignData, isFalse);
      expect(p.device.storage.meta.keys, isNotEmpty);
      expect(await p.sync.turnOn(_everyday), SyncActionResult.done);
      await settle();
      expect(p.state.active, isTrue);
      expect(p.state.phase, SyncPhase.idle);
    });

    test("removing this phone's data: Mihai's account data comes in its place; Ana's account is untouched", () async {
      final p = await anaThenMihai(mihaiHasData: true);
      final ana = uidOf('ana@example.org');
      final anaServer = {...server.records(ana)};
      expect(p.state.foreignData, isTrue);
      expect(p.data('profile')!['name'], isNot('Mihai'));
      expect(await p.sync.turnOn(_everyday, removeForeignData: true), SyncActionResult.done);
      await settle();
      expect(p.state.foreignData, isFalse);
      expect(p.state.active, isTrue);
      expect(p.data('profile')!['name'], 'Mihai');
      expect(server.records(ana), anaServer);
      expect(p.device.storage.readAccount('dataOwner'), uidOf('mihai@example.org'));
    });

    test('removing first, offline: nothing is removed and the choice can be made again', () async {
      final p = await anaThenMihai();
      final before = {...p.device.store.documents};
      server.account(uidOf('mihai@example.org')).failWith = const FirestoreException(
        FirestoreErrorKind.network,
        'network',
      );
      expect(await p.sync.turnOn(_everyday, removeForeignData: true), SyncActionResult.offline);
      expect(p.device.store.documents, before);
      expect(p.state.foreignData, isTrue);
    });

    test('"Remove this phone\'s data" without sync: the phone is empty and Mihai\'s; sync can go on', () async {
      final p = await anaThenMihai();
      await p.sync.removeForeignData();
      expect(p.device.store.keys, isEmpty);
      expect(p.device.storage.meta.keys, isEmpty);
      expect(p.state.foreignData, isFalse);
      expect(p.device.storage.readAccount('dataOwner'), uidOf('mihai@example.org'));
      expect(await p.sync.turnOn(_everyday), SyncActionResult.done);
    });

    test('"Delete all my data" on this phone also ends it', () async {
      final p = await anaThenMihai();
      await p.device.store.deleteAll();
      await p.sync.forgetBases();
      expect(p.state.foreignData, isFalse);
      expect(p.device.storage.readAccount('dataOwner'), uidOf('mihai@example.org'));
    });

    test('Mihai\'s account deleted elsewhere: Ana\'s data and bases on the phone stay', () async {
      final p = await anaThenMihai();
      final before = {...p.device.store.documents};
      final bases = p.device.storage.meta.keys.toSet();
      final mihai = uidOf('mihai@example.org');
      server.deleted.add(mihai);
      // Sync is off on this phone: it learns when its session fails (live: USER_NOT_FOUND on refresh).
      server.account(mihai).failWith = const AuthException(AuthErrorKind.accountGone, 'USER_NOT_FOUND');
      await p.syncNow();
      expect(p.state.notice, AccountNotice.accountGone);
      expect(p.device.store.documents, before);
      expect(p.device.storage.meta.keys.toSet(), bases);
      // Ana is still the owner: the next account to sign in is asked too.
      expect(p.device.storage.readAccount('dataOwner'), uidOf('ana@example.org'));
    });

    test('Mihai deleting his account here never deletes Ana\'s data, even when asked to', () async {
      final p = await anaThenMihai();
      final before = {...p.device.store.documents};
      expect(await p.device.auth.reauthenticate(password: 'secret12'), SignInResult.done);
      expect(await p.sync.deleteAccount(removeLocal: true), SignInResult.done);
      expect(p.device.store.documents, before);
      expect(p.device.storage.meta.keys, isNotEmpty);
      await p.signIn();
      expect(p.state.foreignData, isFalse);
    });

    test('an older install (no owner yet) takes the last account opened as the owner', () async {
      final p = await anaThenMihai();
      await p.sync.signOut(removeData: false);
      await p.device.storage.writeAccount('dataOwner', null);
      await p.device.storage.writeAccount('syncUid', uidOf('ana@example.org'));
      await p.signIn('mihai@example.org');
      expect(p.state.foreignData, isTrue);
    });

    test('data made before any sign-in belongs to the first account that signs in', () async {
      final p = _Phone(FakeDevice(server));
      await p.signUp('mihai@example.org');
      expect(p.state.foreignData, isFalse);
      expect(p.device.storage.readAccount('dataOwner'), uidOf('mihai@example.org'));
    });
  });

  group('first sync of a phone with its own answers (F2)', () {
    /// Ana's account with a synced phone; a second phone that went through setup itself, with another name.
    Future<(_Phone, _Phone)> twoPhones() async {
      final a = _Phone(FakeDevice(server));
      await a.signUp();
      await a.sync.turnOn(_everyday);
      await settle();
      final b = _Phone(FakeDevice(server));
      _edit(b.device.store, 'profile', (d) => {...d, 'name': 'Ana on B'});
      await b.signIn();
      return (a, b);
    }

    test('asks before anything changes, when both have answers that differ', () async {
      final (a, b) = await twoPhones();
      final serverBefore = {...server.records(uid())};
      final writes = server.account(uid()).records.writes;
      expect(await b.sync.turnOn(_everyday), SyncActionResult.needsChoice);
      expect(server.records(uid()), serverBefore);
      expect(server.account(uid()).records.writes, writes);
      expect(b.state.active, isFalse);
      expect(b.device.storage.meta.keys.where((k) => !k.endsWith('@lastPull')), isEmpty);
      expect(b.data('profile')!['name'], 'Ana on B');
    });

    test('"Use my account\'s data": the account\'s answers replace this phone\'s, on every device', () async {
      final (a, b) = await twoPhones();
      final name = a.data('profile')!['name'];
      expect(await b.sync.turnOn(_everyday, start: FirstSyncChoice.account), SyncActionResult.done);
      await settle();
      expect(b.data('profile')!['name'], name);
      expect(jsonDecode(server.records(uid())['profile']!)['name'], name);
      expect(b.state.phase, SyncPhase.idle);
      // Health fields this phone does not sync stay its own.
      expect(b.data('profile')!.keys, contains('eatingScreen'));
      await a.syncNow();
      expect(a.data('profile')!['name'], name);
    });

    test('"Keep this phone\'s answers": this phone\'s answers win where they differ', () async {
      final (a, b) = await twoPhones();
      expect(await b.sync.turnOn(_everyday, start: FirstSyncChoice.phone), SyncActionResult.done);
      await settle();
      expect(b.data('profile')!['name'], 'Ana on B');
      await a.syncNow();
      expect(a.data('profile')!['name'], 'Ana on B');
    });

    test('"Use my account\'s data" offline holds until a first sync gets through, even after a restart', () async {
      final (_, b) = await twoPhones();
      final remote = server.account(uid()).records;
      final name = jsonDecode(server.records(uid())['profile']!)['name'];
      remote.failWith = const FirestoreException(FirestoreErrorKind.network, 'network');
      expect(await b.sync.turnOn(_everyday, start: FirstSyncChoice.account), SyncActionResult.done);
      await settle();
      expect(b.state.phase, SyncPhase.offline);
      expect(b.data('profile')!['name'], 'Ana on B');
      // Nouri closed and opened again, back online.
      b.app.dispose();
      remote.failWith = null;
      final again = _Phone(b.device);
      await again.sync.ready();
      await again.syncNow();
      expect(again.data('profile')!['name'], name);
      expect(jsonDecode(server.records(uid())['profile']!)['name'], name);
      expect(again.device.storage.readAccountJson('sync')!.containsKey('startFromAccount'), isFalse);
    });

    test('no question when the answers are the same, the account is empty, or the phone synced before', () async {
      final a = _Phone(FakeDevice(server));
      await a.signUp();
      // Empty account.
      expect(await a.sync.turnOn(_everyday), SyncActionResult.done);
      await settle();
      // Same answers (the same seed on both phones).
      final b = _Phone(FakeDevice(server));
      await b.signIn();
      expect(await b.sync.turnOn(_everyday), SyncActionResult.done);
      await settle();
      // Synced before: switched off and on again on A keeps going without a question... after the account copy is
      // gone (withdrawn), nothing to compare.
      expect(await a.sync.turnOff(), SyncActionResult.done);
      expect(await a.sync.turnOn(_everyday), SyncActionResult.done);
    });

    test('offline when asking: says offline, changes nothing', () async {
      final (_, b) = await twoPhones();
      server.account(uid()).records.failWith = const FirestoreException(FirestoreErrorKind.network, 'network');
      expect(await b.sync.turnOn(_everyday), SyncActionResult.offline);
      expect(b.state.active, isFalse);
    });
  });

  test('the session stays out of the records and the export', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    await settle();
    // The records hold only the app's own record keys: no session, no sync bases.
    expect(appRecordVersions.keys, containsAll(a.device.store.keys));
    expect(a.device.storage.readAccount('session'), isNull, reason: 'the fake keeps no session; see auth tests');
    expect(a.device.storage.account.keys.every((k) => k.startsWith(SyncStorage.accountPrefix)), isTrue);
    expect(a.device.storage.meta.keys.every((k) => k.startsWith(SyncStorage.metaPrefix)), isTrue);
  });

  group('a run under way (review of A3)', () {
    late _Phone a;
    late _GatedAccount gated;

    setUp(() async {
      final device = FakeDevice(server);
      device.accountFor = (id) {
        gated = _GatedAccount(server.account(id));
        gated.records.account = gated;
        return gated;
      };
      a = _Phone(device);
      await a.signUp();
    });

    /// Starts a run and holds it after it read the consent.
    Future<Completer<void>> holdRun() async {
      final gate = gated.gate = Completer<void>();
      unawaited(a.sync.syncNow());
      await settle();
      expect(gated.waiting, isTrue);
      return gate;
    }

    void release(Completer<void> gate) {
      gated.gate = null;
      gate.complete();
    }

    test(
      'a run slower than the 20 s wait still writes nothing back under the deleted account (review round 2)',
      () async {
        await a.sync.turnOn(_everyday);
        await settle();
        a.app.read(waterLogProvider.notifier).addMl(250);
        await settle();
        // The run's pull is held past deleteAccount's wait.
        gated.holdPull = true;
        final gate = gated.gate = Completer<void>();
        unawaited(a.sync.syncNow());
        await settle();
        expect(gated.waiting, isTrue);
        final id = uid();
        expect(await a.device.auth.reauthenticate(password: 'secret12'), SignInResult.done);
        gated.midDelete = () async {
          // The slow pull answers while the deletion's later requests are still in flight (signed in still).
          gated.gate = null;
          gate.complete();
          await Future<void>.delayed(const Duration(milliseconds: 200));
        };
        expect(await a.sync.deleteAccount(removeLocal: false), SignInResult.done);
        await settle();
        expect(server.records(id), isEmpty, reason: 'nothing written back under the deleted account');
      },
      timeout: const Timeout(Duration(seconds: 90)),
    );

    test('deleting the account waits for it, so it cannot write records back under the deleted account', () async {
      await a.sync.turnOn(_everyday);
      await settle();
      // A change not yet pushed, then a run that read the consent before the deletion.
      a.app.read(waterLogProvider.notifier).addMl(250);
      await settle();
      gated.holdPull = true;
      final gate = await holdRun();
      final id = uid();
      expect(await a.device.auth.reauthenticate(password: 'secret12'), SignInResult.done);
      final deleting = a.sync.deleteAccount(removeLocal: false);
      await settle();
      release(gate);
      expect(await deleting, SignInResult.done);
      await settle();
      expect(server.records(id), isEmpty);
      expect(server.account(id).records.docs, isEmpty);
    });

    test('"Sync now" (and the export\'s pull) waits for it and reports a run of its own', () async {
      await a.sync.turnOn(_everyday);
      await settle();
      final gate = await holdRun();
      final asked = a.sync.syncNow();
      await settle();
      release(gate);
      final report = await asked;
      expect(report, isNotNull);
      expect(report!.outcome, SyncOutcome.ok);
    });

    test('turning sync on while a run that read "off" is under way keeps it on', () async {
      final gate = await holdRun();
      final on = a.sync.turnOn(_everyday);
      await settle();
      release(gate);
      expect(await on, SyncActionResult.done);
      await settle();
      expect(a.state.active, isTrue);
      expect(a.state.notice, isNull);
      expect(server.records(uid()), isNotEmpty);
    });
  });
}

/// Changes the data of one record on a device, as a save would (without marking it for sync).
void _edit(
  MemoryUserDataRepository store,
  String key,
  Map<String, Object?> Function(Map<String, Object?> data) change,
) {
  final env = jsonDecode(store.read(key)!) as Map<String, Object?>;
  env['data'] = change((env['data'] as Map).cast<String, Object?>());
  store.documents[key] = jsonEncode(env);
}

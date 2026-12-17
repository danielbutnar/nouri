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
import 'package:nouri/features/account/account_state.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/today_log/water_state.dart';
import 'package:nouri/features/voice/dictation.dart';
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
  Future<SyncConsent> readConsent() async {
    final consent = await inner.readConsent();
    if (!holdPull) await _hold();
    return consent;
  }

  @override
  Future<void> writeConsent(SyncConsent consent) => inner.writeConsent(consent);

  @override
  Future<void> deleteEverything({Future<void> Function()? beforeDelete}) =>
      inner.deleteEverything(beforeDelete: beforeDelete);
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

const _all = SyncConsent(everyday: true, health: true);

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

  test('health answers: on syncs them, off deletes them from the account and keeps them on the phone', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    expect(await a.sync.setHealth(true), SyncActionResult.done);
    await settle();
    expect(server.account(uid()).stored, _all);
    expect(remote('profile')!.keys, contains('eatingScreen'));
    expect(server.records(uid()).keys, contains('foodPreferences'));

    expect(await a.sync.setHealth(false), SyncActionResult.done);
    await settle();
    expect(server.account(uid()).stored, _everyday);
    expect(remote('profile')!.keys, isNot(contains('eatingScreen')));
    expect(server.records(uid()).keys, isNot(contains('foodPreferences')));
    expect(a.data('profile')!.keys, contains('eatingScreen'));
    expect(a.data('foodPreferences'), isNotNull);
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

  test('signing in as someone else on the same phone starts from no bases', () async {
    final a = _Phone(FakeDevice(server));
    await a.signUp();
    await a.sync.turnOn(_everyday);
    await settle();
    expect(a.device.storage.meta.keys, isNotEmpty);
    await a.sync.signOut(removeData: false);
    await a.signUp('mihai@example.org');
    expect(a.device.storage.meta.keys.where((k) => k != '${SyncStorage.metaPrefix}@lastPull'), isEmpty);
    expect(a.state.active, isFalse);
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

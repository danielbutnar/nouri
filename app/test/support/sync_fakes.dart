// Fakes for a build with a backend (phase 5): one fake Firebase (auth
// accounts and the person's Firestore documents, in memory) shared by any
// number of simulated devices, each with its own store, sign-in and sync.
// The sync engine is the real one (packages/sync) over MemorySyncRemote, which
// keeps Firestore's precondition semantics.
import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:nouri/data/demo_mode.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/data/sync/sync_config.dart';
import 'package:nouri/data/sync/sync_controller.dart';
import 'package:nouri/data/sync/sync_storage.dart';
import 'package:nouri/data/sync/syncing_repository.dart';
import 'package:nouri/features/account/account_state.dart';
import 'package:nouri/features/account/google_sign_in.dart';
import 'package:nouri_sync/nouri_sync.dart';

import 'seed.dart';

class FakeAccount {
  FakeAccount({required this.uid, required this.email, required this.password, required this.provider});

  final String uid;
  final String email;
  String? password;
  final String provider;
  bool verified = false;
}

/// The fake Firebase: accounts, and per account a [MemorySyncAccount].
class FakeFirebase {
  final Map<String, FakeAccount> accounts = {};
  final Map<String, MemorySyncAccount> data = {};
  final Set<String> deleted = {};

  /// Sessions the server no longer honours (signed out elsewhere, password changed).
  final Set<FakeAuthRepository> revoked = {};

  /// When true, every call answers "no connection".
  bool offline = false;
  int sentVerifications = 0;
  int sentResets = 0;
  int _next = 0;

  MemorySyncAccount account(String uid) => data.putIfAbsent(uid, MemorySyncAccount.new);

  /// The server records of [uid] as `{key: data}` (live records only).
  Map<String, String> records(String uid) => {
    for (final d in account(uid).records.docs.values)
      if (!d.deleted) d.key: d.data,
  };

  FakeAccount _create(String email, String? password, String provider) {
    final a = FakeAccount(uid: 'uid${++_next}', email: email, password: password, provider: provider);
    accounts[email] = a;
    return a;
  }
}

/// An [AuthRepository] over [FakeFirebase].
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this.server);

  final FakeFirebase server;
  final _changes = StreamController<AccountStatus>.broadcast();
  FakeAccount? _account;

  void _set(FakeAccount? account, {bool created = false}) {
    _account = account;
    createdInThisSession = account != null && created;
    _changes.add(status);
  }

  @override
  bool createdInThisSession = false;

  @override
  bool get available => true;

  @override
  AccountStatus get status {
    final a = _account;
    if (a == null) return const LocalOnly();
    return SignedIn(
      email: a.email,
      method: a.provider == 'google.com' ? SignInMethod.google : SignInMethod.email,
      uid: a.uid,
      emailVerified: a.provider == 'google.com' ? true : a.verified,
    );
  }

  @override
  Stream<AccountStatus> get changes => _changes.stream;

  @override
  Future<SignInResult> signInWithGoogle(String googleIdToken) async {
    if (server.offline) return SignInResult.offline;
    final email = googleIdToken.startsWith('fake:') ? googleIdToken.substring(5) : _emailFromJwt(googleIdToken);
    final existing = server.accounts[email];
    final a = existing ?? server._create(email, null, 'google.com');
    _set(a, created: existing == null);
    return SignInResult.signedIn;
  }

  static String _emailFromJwt(String token) {
    final payload = token.split('.')[1];
    final json = String.fromCharCodes(base64Url.decode(base64Url.normalize(payload)));
    return RegExp(r'"email":"([^"]+)"').firstMatch(json)!.group(1)!;
  }

  @override
  Future<SignInResult> signInWithEmail({required String email, required String password}) async {
    if (server.offline) return SignInResult.offline;
    final a = server.accounts[email];
    if (a == null || a.password != password || server.deleted.contains(a.uid)) return SignInResult.wrongCredentials;
    _set(a);
    return SignInResult.signedIn;
  }

  @override
  Future<SignInResult> createAccount({required String email, required String password}) async {
    if (server.offline) return SignInResult.offline;
    if (server.accounts.containsKey(email)) return SignInResult.emailExists;
    if (password.length < 6) return SignInResult.weakPassword;
    _set(server._create(email, password, 'password'), created: true);
    server.sentVerifications++;
    return SignInResult.signedIn;
  }

  @override
  Future<SignInResult> sendVerificationEmail() async {
    if (server.offline) return SignInResult.offline;
    server.sentVerifications++;
    return SignInResult.done;
  }

  @override
  Future<SignInResult> sendPasswordReset(String email) async {
    if (server.offline) return SignInResult.offline;
    if (server.accounts.containsKey(email)) server.sentResets++;
    return SignInResult.done;
  }

  /// Number of [check] calls (`accounts:lookup` in the real repository).
  int checks = 0;

  @override
  Future<AccountCheck> check() async {
    checks++;
    final a = _account;
    if (a == null) return AccountCheck.signedOut;
    if (server.offline) return AccountCheck.offline;
    if (server.deleted.contains(a.uid)) {
      _set(null);
      return AccountCheck.gone;
    }
    if (server.revoked.contains(this)) {
      _set(null);
      return AccountCheck.signedOut;
    }
    _changes.add(status);
    return AccountCheck.ok;
  }

  @override
  Future<SignInResult> reauthenticate({String? password, String? googleIdToken}) async {
    final a = _account;
    if (a == null) return SignInResult.failed;
    if (server.offline) return SignInResult.offline;
    if (googleIdToken != null) {
      return _emailFromJwt(googleIdToken) == a.email ? SignInResult.done : SignInResult.wrongAccount;
    }
    return password == a.password ? SignInResult.done : SignInResult.wrongCredentials;
  }

  @override
  Future<SignInResult> deleteAccount() async {
    final a = _account;
    if (a == null) return SignInResult.failed;
    if (server.offline) return SignInResult.offline;
    server.deleted.add(a.uid);
    server.accounts.remove(a.email);
    _set(null);
    return SignInResult.done;
  }

  @override
  Future<void> signOut() async => _set(null);
}

/// A [Timer] that never fires by itself; tests run [callback] when they want the scheduled sync.
class ManualTimer implements Timer {
  ManualTimer(this.duration, this.callback);

  final Duration duration;
  final void Function() callback;
  bool _active = true;

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;

  void fire() {
    if (!_active) return;
    _active = false;
    callback();
  }
}

/// One simulated device: its own records, sync storage and sign-in, on the shared [FakeFirebase].
class FakeDevice {
  FakeDevice(
    this.server, {
    MemoryUserDataRepository? store,
    this.emulator = true,
    this.demo = true,
    this.google = const EmulatorGoogleSignIn(),
  }) : store = store ?? demoStore(),
       auth = FakeAuthRepository(server) {
    storage = SyncStorage.memory(this.store);
  }

  final FakeFirebase server;
  final MemoryUserDataRepository store;
  final FakeAuthRepository auth;
  final bool emulator;

  /// The demo build (mockup A's household of three) or the family build.
  final bool demo;
  final GoogleSignIn? google;
  late final SyncStorage storage;
  final List<ManualTimer> timers = [];

  /// Replaces the server side this device opens for an account (tests that hold a request half-way).
  SyncAccount Function(String uid)? accountFor;

  /// Extra overrides for this device's container (e.g. the push Worker's deletion step).
  List<Override> extra = const [];

  /// Timers still waiting.
  List<ManualTimer> get pending => [
    for (final t in timers)
      if (t.isActive) t,
  ];

  List<Override> overrides() => [
    clockProvider.overrideWithValue(() => demoNow),
    demoContentProvider.overrideWithValue(demo),
    firebaseConfigProvider.overrideWithValue(
      emulator ? const FirebaseConfig.emulator() : const FirebaseConfig.live(projectId: 'p', apiKey: 'k'),
    ),
    syncStorageProvider.overrideWithValue(storage),
    authRepositoryProvider.overrideWithValue(auth),
    syncAccountOpenerProvider.overrideWithValue((uid, device) => accountFor?.call(uid) ?? server.account(uid)),
    syncTimingProvider.overrideWithValue(
      SyncTiming(
        timerFactory: (duration, callback) {
          final t = ManualTimer(duration, callback);
          timers.add(t);
          return t;
        },
      ),
    ),
    userDataProvider.overrideWith(
      (ref) => SyncingUserDataRepository(
        store,
        onWrite: (key) => ref.read(syncControllerProvider.notifier).onLocalWrite(key),
      ),
    ),
    googleSignInProvider.overrideWithValue(google),
  ];

  /// A container for this device (logic tests without widgets).
  ProviderContainer container() => ProviderContainer(overrides: [...overrides(), ...extra]);
}

/// Lets queued microtasks and stream events run.
Future<void> settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

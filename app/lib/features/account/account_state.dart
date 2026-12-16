// Accounts (0009, 0014): sign in with Google, or with email and password,
// through Firebase Authentication. The Firebase project does not exist yet
// (Daniel creates it; TASK.md), so this build has no backend: the app runs
// local-only behind [AuthRepository], and the stub says so honestly. It never
// pretends to sign anyone in, and it never takes a password it cannot use:
// nothing about sign-in is sent anywhere or stored, except the person's own
// note that they would like sign-in, kept on this phone.
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/storage/records.dart';

/// The two ways to sign in Nouri will offer (0009: Google and email from
/// day one; Apple once there is a paid Apple developer account).
enum SignInMethod { google, email }

/// Who is using Nouri on this phone.
sealed class AccountStatus {
  const AccountStatus();
}

/// Not signed in: everything stays on this phone (0009: local-first).
class LocalOnly extends AccountStatus {
  const LocalOnly();
}

/// Signed in (only once a real [AuthRepository] exists).
class SignedIn extends AccountStatus {
  const SignedIn({required this.email, required this.method});

  final String email;
  final SignInMethod method;
}

/// How a sign-in attempt ended.
enum SignInResult {
  signedIn,

  /// This build has no sign-in service.
  unavailable,
  cancelled,
  failed,
}

/// The sign-in seam. Firebase Authentication implements it once the project
/// exists (0009); until then [LocalOnlyAuthRepository] does.
abstract interface class AuthRepository {
  /// Whether signing in can work in this build.
  bool get available;

  AccountStatus get status;

  Future<SignInResult> signInWithGoogle();

  /// Email and password with a verification email (0009). Callers ask for a
  /// password only when [available] is true.
  Future<SignInResult> signInWithEmail({required String email, required String password});

  Future<void> signOut();
}

/// No backend yet: never signed in, and every sign-in is [SignInResult.unavailable].
/// It reads nothing it is given and sends nothing anywhere.
class LocalOnlyAuthRepository implements AuthRepository {
  const LocalOnlyAuthRepository();

  @override
  bool get available => false;

  @override
  AccountStatus get status => const LocalOnly();

  @override
  Future<SignInResult> signInWithGoogle() async => SignInResult.unavailable;

  @override
  Future<SignInResult> signInWithEmail({required String email, required String password}) async =>
      SignInResult.unavailable;

  @override
  Future<void> signOut() async {}
}

final authRepositoryProvider = Provider<AuthRepository>((ref) => const LocalOnlyAuthRepository());

/// The person said they would like to sign in once it exists: which way,
/// and on which day. Kept on this phone only.
@immutable
class AccountInterest {
  const AccountInterest({this.methods = const {}});

  final Map<SignInMethod, DateTime> methods;

  bool get any => methods.isNotEmpty;
}

/// Account interest, version 1: `{"methods": {"google": "2026-12-16"}}`.
final accountInterestRecord = RecordType<AccountInterest>(
  key: 'account',
  version: 1,
  encode: (a) => {
    'methods': {for (final e in a.methods.entries) e.key.name: isoDate(e.value)},
  },
  decode: (data) => AccountInterest(
    methods: {
      for (final e in (data['methods'] as Json).entries)
        SignInMethod.values.byName(e.key): parseIsoDate(e.value as String),
    },
  ),
);

final accountInterestProvider = NotifierProvider<AccountInterestController, AccountInterest>(
  AccountInterestController.new,
);

class AccountInterestController extends Notifier<AccountInterest> with PersistedNotifier<AccountInterest> {
  @override
  RecordType<AccountInterest> get record => accountInterestRecord;

  @override
  AccountInterest build() => loadStored() ?? const AccountInterest();

  /// Notes that the person would like to sign in with [method].
  void note(SignInMethod method) {
    if (state.methods.containsKey(method)) return;
    state = AccountInterest(methods: {...state.methods, method: calendarDate(ref.read(clockProvider)())});
  }

  /// Forgets the note.
  void clear() => state = const AccountInterest();
}

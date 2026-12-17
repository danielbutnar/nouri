// Accounts (0009, 0014): sign in with Google, or with email and password,
// through Firebase Authentication (phase 5). The default build has no
// backend (`NOURI_FIREBASE` unset): the app runs local-only behind
// [AuthRepository], and the stub says so honestly. It never pretends to sign
// anyone in, and it never takes a password it cannot use: nothing about
// sign-in is sent anywhere or stored, except the person's own note that they
// would like sign-in, kept on this phone. A build with `NOURI_FIREBASE`
// (emulator or live) signs in for real (firebase_auth_repository.dart).
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/storage/records.dart';
import '../../data/sync/sync_config.dart';
import '../../data/sync/sync_storage.dart';
import 'firebase_auth_repository.dart';

/// The two ways to sign in Nouri offers (0009: Google and email from day
/// one; Apple once there is a paid Apple developer account).
enum SignInMethod { google, email }

/// Who is using Nouri on this phone.
sealed class AccountStatus {
  const AccountStatus();
}

/// Not signed in: everything stays on this phone (0009: local-first).
class LocalOnly extends AccountStatus {
  const LocalOnly();
}

/// Signed in with a real account (a build with `NOURI_FIREBASE` set).
class SignedIn extends AccountStatus {
  const SignedIn({required this.email, required this.method, this.uid = '', this.emailVerified});

  final String email;
  final SignInMethod method;

  /// The account's id (never shown).
  final String uid;

  /// Whether the email address is confirmed; null until the server was asked.
  final bool? emailVerified;

  @override
  bool operator ==(Object other) =>
      other is SignedIn &&
      other.email == email &&
      other.method == method &&
      other.uid == uid &&
      other.emailVerified == emailVerified;

  @override
  int get hashCode => Object.hash(email, method, uid, emailVerified);
}

/// How an account action ended, in the terms the screens explain.
enum SignInResult {
  signedIn,

  /// The action worked (an email sent, the account deleted).
  done,

  /// This build has no sign-in service.
  unavailable,
  cancelled,
  failed,

  /// Wrong email or password. Unknown emails land here too, so Nouri never
  /// reveals which emails have accounts.
  wrongCredentials,
  emailExists,
  weakPassword,
  invalidEmail,
  offline,
  tooManyAttempts,

  /// Deleting the account needs a sign-in in the last few minutes.
  requiresRecentLogin,

  /// The account was deleted (from another device) or disabled.
  accountGone,

  /// Confirming "it's you" with a different Google account.
  wrongAccount,
}

/// What asking the server about the signed-in account found.
enum AccountCheck {
  ok,

  /// The account was deleted or disabled (from another device).
  gone,

  /// The sign-in on this phone no longer works (signed out elsewhere,
  /// password changed); the account itself may still exist.
  signedOut,
  offline,
  failed,
}

/// The sign-in seam. [LocalOnlyAuthRepository] in the default build;
/// [FirebaseAuthRepository] (firebase_auth_repository.dart) when the build
/// sets `NOURI_FIREBASE` (phase 5 spec, "Config").
abstract interface class AuthRepository {
  /// Whether signing in can work in this build.
  bool get available;

  AccountStatus get status;

  /// Every change of [status] (sign-in, sign-out, a session that ended).
  Stream<AccountStatus> get changes;

  /// Signs in with a Google id token (google_sign_in.dart gets one).
  Future<SignInResult> signInWithGoogle(String googleIdToken);

  /// Email and password (0009). Callers ask for a password only when
  /// [available] is true.
  Future<SignInResult> signInWithEmail({required String email, required String password});

  /// Creates an email and password account, signs in and sends the
  /// verification email.
  Future<SignInResult> createAccount({required String email, required String password});

  Future<SignInResult> sendVerificationEmail();

  /// Answers [SignInResult.done] whether or not [email] has an account, so
  /// the screen says the same either way.
  Future<SignInResult> sendPasswordReset(String email);

  /// Asks the server whether the account still exists (and whether its
  /// email is verified).
  Future<AccountCheck> check();

  /// Signs in again as the same person right before deleting the account
  /// (recent login): with [password] for an email account, with
  /// [googleIdToken] for Google.
  Future<SignInResult> reauthenticate({String? password, String? googleIdToken});

  /// Deletes the sign-in account itself. The caller deletes the person's
  /// server data first (phase 5 spec, "Account deletion").
  Future<SignInResult> deleteAccount();

  /// The signed-in account was created in this session on this device (an email sign-up, or a Google sign-in that
  /// made a new account), and the app has not restarted since. Only such an account, when empty, is deleted for a
  /// person under 16 at setup (S5.3 case j, R7).
  bool get createdInThisSession;

  Future<void> signOut();
}

/// No backend: never signed in, and every sign-in is [SignInResult.unavailable].
/// It reads nothing it is given and sends nothing anywhere.
class LocalOnlyAuthRepository implements AuthRepository {
  const LocalOnlyAuthRepository();

  @override
  bool get createdInThisSession => false;

  @override
  bool get available => false;

  @override
  AccountStatus get status => const LocalOnly();

  @override
  Stream<AccountStatus> get changes => const Stream.empty();

  @override
  Future<SignInResult> signInWithGoogle(String googleIdToken) async => SignInResult.unavailable;

  @override
  Future<SignInResult> signInWithEmail({required String email, required String password}) async =>
      SignInResult.unavailable;

  @override
  Future<SignInResult> createAccount({required String email, required String password}) async =>
      SignInResult.unavailable;

  @override
  Future<SignInResult> sendVerificationEmail() async => SignInResult.unavailable;

  @override
  Future<SignInResult> sendPasswordReset(String email) async => SignInResult.unavailable;

  @override
  Future<AccountCheck> check() async => AccountCheck.signedOut;

  @override
  Future<SignInResult> reauthenticate({String? password, String? googleIdToken}) async => SignInResult.unavailable;

  @override
  Future<SignInResult> deleteAccount() async => SignInResult.unavailable;

  @override
  Future<void> signOut() async {}
}

/// The sign-in service of this build: local-only by default, Firebase when
/// `NOURI_FIREBASE` is `emulator` or `live`.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final config = ref.watch(firebaseConfigProvider);
  if (!config.enabled) return const LocalOnlyAuthRepository();
  final auth = FirebaseAuthRepository.open(config, ref.watch(syncStorageProvider));
  ref.onDispose(auth.close);
  return auth;
});

/// [AuthRepository.status], rebuilt on every change.
final accountStatusProvider = NotifierProvider<AccountStatusNotifier, AccountStatus>(AccountStatusNotifier.new);

class AccountStatusNotifier extends Notifier<AccountStatus> {
  @override
  AccountStatus build() {
    final auth = ref.watch(authRepositoryProvider);
    final subscription = auth.changes.listen((status) => state = status);
    ref.onDispose(subscription.cancel);
    return auth.status;
  }
}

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

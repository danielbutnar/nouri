// Sign-in through Firebase Authentication's REST API (packages/sync
// AuthClient; phase 5 spec, "Why REST"). Only the refresh session is kept on
// the device, under `nouri-account.session` (data/sync/sync_storage.dart):
// the refresh token and whose it is, never the password and never the
// short-lived id token. It is not part of the export or of the person's
// records: it is a credential, not their data.
import 'dart:async';
import 'dart:convert';

import 'package:nouri_sync/nouri_sync.dart';

import '../../data/sync/sync_storage.dart';
import 'account_state.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._storage, {required AuthClient Function(AuthSession? session) clientFactory})
    : _newClient = clientFactory {
    _adopt(_newClient(AuthSession.fromJson(_storage.readAccountJson(sessionName))));
  }

  /// Over [config]'s servers.
  factory FirebaseAuthRepository.open(FirebaseConfig config, SyncStorage storage) =>
      FirebaseAuthRepository(storage, clientFactory: (session) => AuthClient(config, session: session));

  static const sessionName = 'session';

  final SyncStorage _storage;
  final AuthClient Function(AuthSession? session) _newClient;
  final StreamController<AccountStatus> _changes = StreamController<AccountStatus>.broadcast();

  late AuthClient _client;
  StreamSubscription<AuthSession?>? _subscription;
  bool? _verified;

  /// The last id token of the session, kept in memory only: when a refresh fails, asking the server about it tells
  /// a deleted account (`USER_NOT_FOUND`) from a sign-in that merely ended. The Auth emulator answers a deleted
  /// account's refresh with `INVALID_REFRESH_TOKEN`, as it does for a revoked one (phase 5 spec, A1 facts).
  AuthSession? _last;

  /// The client of the current session (the sync layer asks it for id tokens).
  AuthClient get client => _client;

  void _adopt(AuthClient client) {
    _subscription?.cancel();
    _client = client;
    final s = client.session;
    if (s != null && s.idToken.isNotEmpty) _last = s;
    _subscription = client.sessionChanges.listen(_onSession);
  }

  void _onSession(AuthSession? s) {
    if (s != null && s.idToken.isNotEmpty) _last = s;
    unawaited(_storage.writeAccount(sessionName, s == null ? null : jsonEncode(s.toJson())));
    _emit();
  }

  void _emit() {
    if (!_changes.isClosed) _changes.add(status);
  }

  @override
  bool get available => true;

  @override
  AccountStatus get status {
    final s = _client.session;
    if (s == null) return const LocalOnly();
    return SignedIn(
      email: s.email ?? '',
      method: s.provider == 'google.com' ? SignInMethod.google : SignInMethod.email,
      uid: s.uid,
      emailVerified: s.provider == 'google.com' ? true : _verified,
    );
  }

  @override
  Stream<AccountStatus> get changes => _changes.stream;

  @override
  bool get createdInThisSession {
    final created = _client.createdUid;
    return created != null && created == _client.session?.uid;
  }

  Future<SignInResult> _run(Future<void> Function() action, {SignInResult success = SignInResult.done}) async {
    try {
      await action();
      return success;
    } on AuthException catch (e) {
      return resultFor(e.kind);
    } on StateError {
      return SignInResult.failed;
    }
  }

  /// How an [AuthErrorKind] reads on screen.
  static SignInResult resultFor(AuthErrorKind kind) => switch (kind) {
    AuthErrorKind.emailExists => SignInResult.emailExists,
    AuthErrorKind.wrongCredentials => SignInResult.wrongCredentials,
    AuthErrorKind.weakPassword => SignInResult.weakPassword,
    AuthErrorKind.invalidEmail => SignInResult.invalidEmail,
    AuthErrorKind.accountGone => SignInResult.accountGone,
    AuthErrorKind.tooManyAttempts => SignInResult.tooManyAttempts,
    AuthErrorKind.network => SignInResult.offline,
    AuthErrorKind.requiresRecentLogin => SignInResult.requiresRecentLogin,
    AuthErrorKind.sessionExpired => SignInResult.requiresRecentLogin,
    AuthErrorKind.unknown => SignInResult.failed,
  };

  @override
  Future<SignInResult> signInWithGoogle(String googleIdToken) => _run(() async {
    _verified = null;
    await _client.signInWithGoogleIdToken(googleIdToken);
  }, success: SignInResult.signedIn);

  @override
  Future<SignInResult> signInWithEmail({required String email, required String password}) => _run(() async {
    _verified = null;
    await _client.signInWithPassword(email: email.trim(), password: password);
    // Whether to show the "verify your email" nudge.
    await _refreshVerified();
  }, success: SignInResult.signedIn);

  @override
  Future<SignInResult> createAccount({required String email, required String password}) => _run(() async {
    _verified = false;
    await _client.signUp(email: email.trim(), password: password);
    _emit();
    try {
      await _client.sendEmailVerification();
    } on AuthException {
      // Signed up all the same; the nudge offers to send it again.
    }
  }, success: SignInResult.signedIn);

  Future<void> _refreshVerified() async {
    try {
      final user = await _client.lookup();
      _verified = user.emailVerified;
      _emit();
    } on AuthException {
      // Unknown for now; asked again on the next check.
    }
  }

  @override
  Future<SignInResult> sendVerificationEmail() => _run(_client.sendEmailVerification);

  @override
  Future<SignInResult> sendPasswordReset(String email) async {
    final result = await _run(() => _client.sendPasswordResetEmail(email.trim()));
    // A live project with email enumeration protection answers success for unknown emails; the Auth emulator answers
    // EMAIL_NOT_FOUND. Both read the same ("if an account exists, we sent an email"; phase 5 spec, A1 facts).
    return result == SignInResult.wrongCredentials ? SignInResult.done : result;
  }

  @override
  Future<AccountCheck> check() async {
    if (_client.session == null) return _last == null ? AccountCheck.signedOut : _probe();
    try {
      final user = await _client.lookup();
      if (_verified != user.emailVerified) {
        _verified = user.emailVerified;
        _emit();
      }
      return AccountCheck.ok;
    } on AuthException catch (e) {
      return switch (e.kind) {
        AuthErrorKind.accountGone => AccountCheck.gone,
        AuthErrorKind.sessionExpired => _probe(),
        AuthErrorKind.network => AccountCheck.offline,
        _ => AccountCheck.failed,
      };
    } on StateError {
      return _probe();
    }
  }

  /// The session ended: asks about the last id token whether the account still exists.
  Future<AccountCheck> _probe() async {
    final last = _last;
    if (last == null) return AccountCheck.signedOut;
    final probe = _newClient(last.copyWith(expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1))));
    try {
      await probe.lookup();
      return AccountCheck.signedOut;
    } on AuthException catch (e) {
      return switch (e.kind) {
        AuthErrorKind.accountGone => AccountCheck.gone,
        AuthErrorKind.network => AccountCheck.offline,
        _ => AccountCheck.signedOut,
      };
    } on Object {
      return AccountCheck.signedOut;
    } finally {
      probe.close();
    }
  }

  @override
  Future<SignInResult> reauthenticate({String? password, String? googleIdToken}) async {
    final current = _client.session;
    if (current == null) return SignInResult.failed;
    // Another Google account is refused before Firebase sees it: signing in with it would create a Firebase account
    // for that person, which nobody asked for (review of A3, seen in the browser against the Auth emulator).
    if (googleIdToken != null) {
      final email = googleTokenEmail(googleIdToken);
      if (email != null && current.email != null && email.toLowerCase() != current.email!.toLowerCase()) {
        return SignInResult.wrongAccount;
      }
    }
    // A separate client, so signing in as someone else by mistake changes nothing here.
    final fresh = _newClient(null);
    try {
      final AuthSession s;
      if (googleIdToken != null) {
        s = await fresh.signInWithGoogleIdToken(googleIdToken);
      } else if (password != null && current.email != null) {
        s = await fresh.signInWithPassword(email: current.email!, password: password);
      } else {
        fresh.close();
        return SignInResult.failed;
      }
      if (s.uid != current.uid) {
        fresh.close();
        return SignInResult.wrongAccount;
      }
    } on AuthException catch (e) {
      fresh.close();
      return resultFor(e.kind);
    }
    final old = _client;
    _adopt(fresh);
    _onSession(fresh.session);
    old.close();
    return SignInResult.done;
  }

  /// The `email` claim of a Google id token, read without checking the signature (Firebase checks it); null when the
  /// token cannot be read. Used only to refuse a token before it is sent.
  static String? googleTokenEmail(String token) {
    try {
      final parts = token.split('.');
      if (parts.length < 2) return null;
      final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
      final email = payload is Map ? payload['email'] : null;
      return email is String && email.isNotEmpty ? email : null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<SignInResult> deleteAccount() => _run(() async {
    await _client.deleteAccount();
    _last = null;
  });

  @override
  Future<void> signOut() async {
    _last = null;
    _verified = null;
    _client.signOut();
  }

  void close() {
    _subscription?.cancel();
    _client.close();
    _changes.close();
  }
}

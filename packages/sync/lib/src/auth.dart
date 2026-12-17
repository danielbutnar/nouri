/// Firebase Auth over its public REST APIs (Identity Toolkit v1 and Secure Token v1), which the Auth emulator also
/// serves. Phase 5 spec, "Why REST, not the FlutterFire plugins".
library;

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'config.dart';

/// What went wrong, in the terms the app shows to the person.
enum AuthErrorKind {
  /// Sign-up with an email that already has an account.
  emailExists,

  /// Wrong email or password. Unknown emails land here too, so the app never reveals which emails have accounts.
  wrongCredentials,

  /// The password is too short for the server.
  weakPassword,

  /// The email address is malformed.
  invalidEmail,

  /// The account was deleted (possibly from another device) or disabled. The app signs out and removes the synced
  /// copy from this device (phase 5 spec, "Account deletion").
  accountGone,

  /// The server is rate-limiting this person or device.
  tooManyAttempts,

  /// No connection, or the server did not answer.
  network,

  /// Account deletion and similar need a sign-in in the last few minutes.
  requiresRecentLogin,

  /// The stored session no longer works (refresh token revoked or expired); sign in again.
  sessionExpired,

  /// Anything else; [AuthException.code] holds the server's code.
  unknown,
}

class AuthException implements Exception {
  final AuthErrorKind kind;

  /// The server's error code (e.g. `EMAIL_EXISTS`), or a short local description for [AuthErrorKind.network].
  final String code;

  const AuthException(this.kind, this.code);

  @override
  String toString() => 'AuthException(${kind.name}: $code)';

  /// Maps an Identity Toolkit / Secure Token error message (`"WEAK_PASSWORD : Password should be…"`) to a kind.
  static AuthErrorKind kindFor(String message) {
    final code = message.split(':').first.trim().split(' ').first.trim();
    return switch (code) {
      'EMAIL_EXISTS' => AuthErrorKind.emailExists,
      'INVALID_LOGIN_CREDENTIALS' || 'INVALID_PASSWORD' || 'EMAIL_NOT_FOUND' => AuthErrorKind.wrongCredentials,
      'WEAK_PASSWORD' => AuthErrorKind.weakPassword,
      'INVALID_EMAIL' || 'MISSING_EMAIL' => AuthErrorKind.invalidEmail,
      'USER_NOT_FOUND' || 'USER_DISABLED' => AuthErrorKind.accountGone,
      'TOO_MANY_ATTEMPTS_TRY_LATER' || 'QUOTA_EXCEEDED' => AuthErrorKind.tooManyAttempts,
      'CREDENTIAL_TOO_OLD_LOGIN_AGAIN' || 'REQUIRES_RECENT_LOGIN' => AuthErrorKind.requiresRecentLogin,
      'TOKEN_EXPIRED' ||
      'INVALID_REFRESH_TOKEN' ||
      'INVALID_ID_TOKEN' ||
      'MISSING_REFRESH_TOKEN' ||
      'INVALID_GRANT_TYPE' => AuthErrorKind.sessionExpired,
      _ => AuthErrorKind.unknown,
    };
  }
}

/// A signed-in person. [toJson] keeps what a device needs to stay signed in across restarts (the refresh token and
/// who it belongs to); it never stores the password. The id token is short-lived and is not persisted.
class AuthSession {
  final String uid;
  final String? email;

  /// `password` or `google.com`.
  final String provider;
  final String idToken;
  final String refreshToken;

  /// When [idToken] stops being accepted (UTC).
  final DateTime expiresAt;

  const AuthSession({
    required this.uid,
    required this.email,
    required this.provider,
    required this.idToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  AuthSession copyWith({String? idToken, String? refreshToken, DateTime? expiresAt}) => AuthSession(
    uid: uid,
    email: email,
    provider: provider,
    idToken: idToken ?? this.idToken,
    refreshToken: refreshToken ?? this.refreshToken,
    expiresAt: expiresAt ?? this.expiresAt,
  );

  /// For local persistence. No id token: a restored session refreshes before its first call.
  Map<String, Object?> toJson() => {'v': 1, 'uid': uid, 'email': email, 'provider': provider, 'refresh': refreshToken};

  /// Restores a session saved by [toJson]; returns null for anything unreadable (the person simply signs in again).
  static AuthSession? fromJson(Object? json) {
    if (json is! Map) return null;
    final uid = json['uid'];
    final refresh = json['refresh'];
    final provider = json['provider'];
    final email = json['email'];
    if (json['v'] != 1 || uid is! String || uid.isEmpty || refresh is! String || refresh.isEmpty) return null;
    return AuthSession(
      uid: uid,
      email: email is String ? email : null,
      provider: provider is String ? provider : 'password',
      idToken: '',
      refreshToken: refresh,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  @override
  String toString() => 'AuthSession($uid, $provider)';
}

/// What `accounts:lookup` says about the signed-in person.
class AuthUser {
  final String uid;
  final String? email;
  final bool emailVerified;
  final bool disabled;

  /// Linked providers, e.g. `['password']` or `['google.com']`.
  final List<String> providers;

  const AuthUser({
    required this.uid,
    required this.email,
    required this.emailVerified,
    required this.disabled,
    required this.providers,
  });
}

/// Calls Firebase Auth and keeps the current [session], refreshing its id token shortly before it expires.
class AuthClient {
  /// An id token is refreshed when less than this is left, so a request never leaves with a token that expires
  /// on the way.
  static const Duration refreshMargin = Duration(minutes: 5);

  /// How long one request may take before it counts as [AuthErrorKind.network].
  final Duration timeout;

  final FirebaseConfig config;
  final http.Client _http;
  final DateTime Function() _now;
  final StreamController<AuthSession?> _changes = StreamController<AuthSession?>.broadcast(sync: true);

  AuthSession? _session;

  /// The refresh in flight and the session it belongs to: only callers of that same session may share it.
  Future<AuthSession>? _refreshing;
  AuthSession? _refreshingFor;

  AuthClient(
    this.config, {
    http.Client? httpClient,
    DateTime Function()? now,
    this._session,
    this.timeout = const Duration(seconds: 30),
  }) : _http = httpClient ?? http.Client(),
       _now = now ?? DateTime.now;

  AuthSession? get session => _session;

  /// The account of the current session when this client created it (an email sign-up, or a Google sign-in that made
  /// a new account); null otherwise, after a sign-out or another sign-in, and after a restart (not persisted). The app
  /// deletes an empty account a person under 16 made during setup (S5.3 case j, R7), and only such an account.
  String? get createdUid => _createdUid;
  String? _createdUid;

  /// Fires after every sign-in, refresh and sign-out (null), so the app can persist [AuthSession.toJson].
  Stream<AuthSession?> get sessionChanges => _changes.stream;

  void _setSession(AuthSession? s) {
    if (s?.uid != _createdUid) _createdUid = null;
    _session = s;
    _changes.add(s);
  }

  /// Forgets the session on this device. (The refresh token stays valid on the server until the account is
  /// deleted or the password changes; Firebase has no client-side revoke.)
  void signOut() => _setSession(null);

  Future<AuthSession> signUp({required String email, required String password}) async {
    final body = await _post(config.identityToolkit('signUp'), {
      'email': email,
      'password': password,
      'returnSecureToken': true,
    });
    return _adopt(body, provider: 'password', created: true);
  }

  Future<AuthSession> signInWithPassword({required String email, required String password}) async {
    final body = await _post(config.identityToolkit('signInWithPassword'), {
      'email': email,
      'password': password,
      'returnSecureToken': true,
    });
    return _adopt(body, provider: 'password');
  }

  /// Signs in with a Google id token (from Google Identity Services on the web, or the platform sign-in). In the
  /// emulator build, [fakeGoogleIdToken] makes one the Auth emulator accepts.
  Future<AuthSession> signInWithGoogleIdToken(String googleIdToken, {String requestUri = 'http://localhost'}) async {
    final body = await _post(config.identityToolkit('signInWithIdp'), {
      'postBody': 'id_token=${Uri.encodeQueryComponent(googleIdToken)}&providerId=google.com',
      'requestUri': requestUri,
      'returnSecureToken': true,
      'returnIdpCredential': true,
    });
    return _adopt(body, provider: 'google.com', created: body['isNewUser'] == true);
  }

  /// An unsigned Google-style id token. The Auth emulator does not check signatures, so this signs in (or creates)
  /// the Google account [email] there. A real project rejects it; never use it outside the emulator.
  static String fakeGoogleIdToken({required String email, String? sub, bool emailVerified = true}) {
    String part(Map<String, Object?> m) => base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
    final header = part({'alg': 'none', 'typ': 'JWT'});
    final payload = part({
      'sub': sub ?? 'fake-google-${email.toLowerCase()}',
      'email': email,
      'email_verified': emailVerified,
      'iss': 'https://accounts.google.com',
    });
    return '$header.$payload.';
  }

  /// Sends the "verify your email" message to the signed-in person.
  Future<void> sendEmailVerification() => _asSignedIn((token) async {
    await _post(config.identityToolkit('sendOobCode'), {'requestType': 'VERIFY_EMAIL', 'idToken': token});
  });

  /// Sends a password reset email. An unknown address is reported as success by a real project with email
  /// enumeration protection; the emulator reports it as [AuthErrorKind.wrongCredentials].
  Future<void> sendPasswordResetEmail(String email) async {
    await _post(config.identityToolkit('sendOobCode'), {'requestType': 'PASSWORD_RESET', 'email': email});
  }

  /// Looks up the signed-in person (e.g. whether their email is verified yet).
  Future<AuthUser> lookup() => _asSignedIn((token) async {
    final body = await _post(config.identityToolkit('lookup'), {'idToken': token});
    final users = body['users'];
    if (users is! List || users.isEmpty || users.first is! Map) {
      throw const AuthException(AuthErrorKind.accountGone, 'USER_NOT_FOUND');
    }
    final u = users.first as Map;
    final providers = [
      for (final p in (u['providerUserInfo'] as List? ?? const []))
        if (p is Map && p['providerId'] is String) p['providerId'] as String,
    ];
    return AuthUser(
      uid: u['localId'] as String,
      email: u['email'] as String?,
      emailVerified: u['emailVerified'] == true,
      disabled: u['disabled'] == true,
      providers: providers,
    );
  });

  /// Deletes the auth account. Callers delete the person's Firestore data first (phase 5 spec, "Account
  /// deletion"); a real project may answer [AuthErrorKind.requiresRecentLogin].
  Future<void> deleteAccount() => _asSignedIn((token) async {
    await _post(config.identityToolkit('delete'), {'idToken': token});
    _setSession(null);
  });

  /// Runs [call] with the current id token. When the server says the account is gone (deleted or disabled, e.g.
  /// from another device), the session it was called for is cleared, as a failed refresh does.
  Future<T> _asSignedIn<T>(Future<T> Function(String idToken) call) async {
    final s = _session;
    final token = await idToken();
    try {
      return await call(token);
    } on AuthException catch (e) {
      if (e.kind == AuthErrorKind.accountGone) {
        // Compared by uid: the refresh inside idToken() may have replaced the session object.
        if (_session != null && _session!.uid == s?.uid) _setSession(null);
      }
      rethrow;
    }
  }

  /// A valid id token for the current session, refreshed first when it expires within [refreshMargin]. Throws
  /// [StateError] when signed out. When the refresh says the account is gone, the session is cleared first.
  Future<String> idToken({bool forceRefresh = false}) async {
    final s = _session;
    if (s == null) throw StateError('Not signed in.');
    if (!forceRefresh && s.idToken.isNotEmpty && s.expiresAt.difference(_now().toUtc()) > refreshMargin) {
      return s.idToken;
    }
    return (await refresh()).idToken;
  }

  /// Swaps the refresh token for a new id token. Concurrent calls for the same session share one request; a
  /// caller after a sign-out and a new sign-in never receives the previous person's token. When the session was
  /// signed out or replaced while the request was in flight, this fails with [StateError] instead of handing out
  /// a token for a session that is no longer signed in here.
  Future<AuthSession> refresh() {
    final s = _session;
    if (s == null) return Future.error(StateError('Not signed in.'));
    final pending = _refreshing;
    if (pending != null && identical(_refreshingFor, s)) return pending;
    late final Future<AuthSession> next;
    next = _refresh(s).whenComplete(() {
      if (identical(_refreshing, next)) {
        _refreshing = null;
        _refreshingFor = null;
      }
    });
    _refreshingFor = s;
    return _refreshing = next;
  }

  Future<AuthSession> _refresh(AuthSession s) async {
    final Map<String, Object?> body;
    try {
      body = await _send(
        http.Request('POST', config.secureToken)
          ..headers['content-type'] = 'application/x-www-form-urlencoded'
          ..bodyFields = {'grant_type': 'refresh_token', 'refresh_token': s.refreshToken},
      );
    } on AuthException catch (e) {
      if (e.kind == AuthErrorKind.accountGone || e.kind == AuthErrorKind.sessionExpired) {
        if (identical(_session, s)) _setSession(null);
      }
      rethrow;
    }
    final next = s.copyWith(
      idToken: body['id_token'] as String,
      refreshToken: body['refresh_token'] as String? ?? s.refreshToken,
      expiresAt: _expiry(body['expires_in']),
    );
    // A sign-out or a different sign-in while the refresh was in flight wins, and its token is not handed out.
    if (!identical(_session, s)) throw StateError('Signed out while the token was being refreshed.');
    _setSession(next);
    return next;
  }

  AuthSession _adopt(Map<String, Object?> body, {required String provider, bool created = false}) {
    final s = AuthSession(
      uid: body['localId'] as String,
      email: body['email'] as String?,
      provider: provider,
      idToken: body['idToken'] as String,
      refreshToken: body['refreshToken'] as String,
      expiresAt: _expiry(body['expiresIn']),
    );
    _createdUid = null;
    _setSession(s);
    if (created) _createdUid = s.uid;
    return s;
  }

  DateTime _expiry(Object? expiresIn) {
    final seconds = int.tryParse('${expiresIn ?? ''}') ?? 3600;
    return _now().toUtc().add(Duration(seconds: seconds));
  }

  Future<Map<String, Object?>> _post(Uri uri, Map<String, Object?> json) => _send(
    http.Request('POST', uri)
      ..headers['content-type'] = 'application/json'
      ..body = jsonEncode(json),
  );

  Future<Map<String, Object?>> _send(http.Request request) async {
    final http.Response response;
    try {
      response = await _http.send(request).then(http.Response.fromStream).timeout(timeout);
    } on http.ClientException catch (e) {
      throw AuthException(AuthErrorKind.network, e.message);
    } on TimeoutException {
      throw const AuthException(AuthErrorKind.network, 'timeout');
    }
    Object? decoded;
    try {
      decoded = response.body.isEmpty ? <String, Object?>{} : jsonDecode(response.body);
    } on FormatException {
      decoded = null;
    }
    if (response.statusCode >= 200 && response.statusCode < 300 && decoded is Map) {
      return decoded.cast<String, Object?>();
    }
    final error = decoded is Map ? decoded['error'] : null;
    final message = error is Map ? '${error['message'] ?? ''}' : '';
    if (message.isEmpty) {
      throw AuthException(
        response.statusCode >= 500 ? AuthErrorKind.network : AuthErrorKind.unknown,
        'HTTP ${response.statusCode}',
      );
    }
    throw AuthException(AuthException.kindFor(message), message.split(':').first.trim());
  }

  /// Closes the HTTP client and the session stream.
  void close() {
    _http.close();
    _changes.close();
  }
}

// FirebaseAuthRepository over a fake Identity Toolkit (package:http's
// MockClient): what is kept on the device (only the refresh session, under
// nouri-account., never the password or the id token), restoring it, the
// error wording, password reset answered the same for unknown emails, telling
// a deleted account from a sign-in that merely ended, and re-authentication
// that cannot switch accounts.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/data/sync/sync_storage.dart';
import 'package:nouri/features/account/account_state.dart';
import 'package:nouri/features/account/firebase_auth_repository.dart';
import 'package:nouri_sync/nouri_sync.dart';

/// A tiny Identity Toolkit: accounts by email, tokens by uid.
class _Identity {
  final accounts = <String, Map<String, Object?>>{}; // email -> {uid, password, verified, provider}
  final deleted = <String>{};
  final revokedRefresh = <String>{};
  final calls = <String>[];
  bool offline = false;

  /// A live project answers a deleted account's refresh with USER_NOT_FOUND; the Auth emulator with
  /// INVALID_REFRESH_TOKEN (phase 5 spec, A1 facts).
  bool live = false;
  int _n = 0;

  http.Response _error(String message) => http.Response(
    jsonEncode({
      'error': {'code': 400, 'message': message},
    }),
    400,
  );

  http.Response _session(Map<String, Object?> a) => http.Response(
    jsonEncode({
      'localId': a['uid'],
      'email': a['email'],
      'idToken': 'id:${a['uid']}',
      'refreshToken': 'refresh:${a['uid']}',
      'expiresIn': '3600',
    }),
    200,
  );

  Map<String, Object?>? _byUid(String uid) => accounts.values.where((a) => a['uid'] == uid).firstOrNull;

  Future<http.Response> handle(http.Request request) async {
    if (offline) throw http.ClientException('offline');
    final path = request.url.path;
    final method = path.substring(path.lastIndexOf(':') + 1);
    calls.add(path.contains('securetoken') ? 'refresh' : method);
    if (path.contains('securetoken')) {
      final token = request.bodyFields['refresh_token']!;
      final uid = token.substring('refresh:'.length);
      if (deleted.contains(uid) && live) return _error('USER_NOT_FOUND');
      if (revokedRefresh.contains(token) || deleted.contains(uid)) return _error('INVALID_REFRESH_TOKEN');
      return http.Response(
        jsonEncode({'id_token': 'id:$uid', 'refresh_token': token, 'expires_in': '3600', 'user_id': uid}),
        200,
      );
    }
    final body = jsonDecode(request.body) as Map<String, Object?>;
    String? uidOf() {
      final t = body['idToken'] as String?;
      return t?.substring('id:'.length);
    }

    switch (method) {
      case 'signUp':
        final email = body['email'] as String;
        if (accounts.containsKey(email)) return _error('EMAIL_EXISTS');
        if ((body['password'] as String).length < 6) return _error('WEAK_PASSWORD : Password should be at least 6');
        final a = accounts[email] = {
          'uid': 'u${++_n}',
          'email': email,
          'password': body['password'],
          'verified': false,
          'provider': 'password',
        };
        return _session(a);
      case 'signInWithPassword':
        final a = accounts[body['email']];
        if (a == null || a['password'] != body['password']) return _error('INVALID_LOGIN_CREDENTIALS');
        return _session(a);
      case 'signInWithIdp':
        final token = Uri.splitQueryString(body['postBody'] as String)['id_token']!;
        final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(token.split('.')[1])))) as Map;
        final email = payload['email'] as String;
        final a = accounts.putIfAbsent(
          email,
          () => {'uid': 'g${++_n}', 'email': email, 'verified': true, 'provider': 'google.com'},
        );
        return _session(a);
      case 'lookup':
        final uid = uidOf()!;
        final a = _byUid(uid);
        if (a == null || deleted.contains(uid)) return _error('USER_NOT_FOUND');
        return http.Response(
          jsonEncode({
            'users': [
              {'localId': uid, 'email': a['email'], 'emailVerified': a['verified']},
            ],
          }),
          200,
        );
      case 'sendOobCode':
        if (body['requestType'] == 'PASSWORD_RESET' && !accounts.containsKey(body['email'])) {
          return _error('EMAIL_NOT_FOUND');
        }
        return http.Response('{}', 200);
      case 'delete':
        deleted.add(uidOf()!);
        return http.Response('{}', 200);
    }
    return _error('UNKNOWN');
  }
}

void main() {
  late _Identity identity;
  late SyncStorage storage;
  late MemoryUserDataRepository records;

  const config = FirebaseConfig.emulator();

  FirebaseAuthRepository open() {
    final repo = FirebaseAuthRepository(
      storage,
      clientFactory: (session) => AuthClient(config, session: session, httpClient: MockClient(identity.handle)),
    );
    addTearDown(repo.close);
    return repo;
  }

  setUp(() {
    identity = _Identity();
    records = MemoryUserDataRepository();
    storage = SyncStorage.memory(records);
  });

  test('keeps only the refresh session, under nouri-account., never the password or the id token', () async {
    final auth = open();
    expect(await auth.createAccount(email: 'ana@example.org', password: 'secret12'), SignInResult.signedIn);
    await Future<void>.delayed(Duration.zero);
    expect(records.documents, isEmpty, reason: 'nothing in the person\'s records (or the export)');
    expect(storage.account.keys, ['nouri-account.session']);
    final saved = storage.readAccount('session')!;
    expect(saved, isNot(contains('secret12')));
    expect(saved, isNot(contains('id:')));
    expect(jsonDecode(saved), containsPair('refresh', 'refresh:u1'));
    // Sign-up sends the verification email; the status knows the email is not verified yet.
    expect(identity.calls, containsAllInOrder(['signUp', 'sendOobCode']));
    expect(auth.status, isA<SignedIn>().having((s) => s.emailVerified, 'verified', false));
  });

  test('a restart restores the session and the first call refreshes it', () async {
    await open().signInWithGoogle(AuthClient.fakeGoogleIdToken(email: 'ana.test@example.com'));
    await Future<void>.delayed(Duration.zero);
    final again = open();
    expect(again.status, isA<SignedIn>().having((s) => s.method, 'method', SignInMethod.google));
    identity.calls.clear();
    expect(await again.check(), AccountCheck.ok);
    expect(identity.calls, ['refresh', 'lookup']);
  });

  test('sign-out forgets the session on this device', () async {
    final auth = open();
    await auth.createAccount(email: 'ana@example.org', password: 'secret12');
    await auth.signOut();
    await Future<void>.delayed(Duration.zero);
    expect(auth.status, isA<LocalOnly>());
    expect(storage.readAccount('session'), isNull);
    expect(await auth.check(), AccountCheck.signedOut);
  });

  test('errors map to plain results', () async {
    final auth = open();
    await auth.createAccount(email: 'ana@example.org', password: 'secret12');
    await auth.signOut();
    expect(await auth.signInWithEmail(email: 'ana@example.org', password: 'nope'), SignInResult.wrongCredentials);
    expect(await auth.signInWithEmail(email: 'who@example.org', password: 'nope'), SignInResult.wrongCredentials);
    expect(await auth.createAccount(email: 'ana@example.org', password: 'secret12'), SignInResult.emailExists);
    expect(await auth.createAccount(email: 'new@example.org', password: '123'), SignInResult.weakPassword);
    identity.offline = true;
    expect(await auth.signInWithEmail(email: 'ana@example.org', password: 'secret12'), SignInResult.offline);
  });

  test('password reset reads the same for known and unknown emails', () async {
    final auth = open();
    await auth.createAccount(email: 'ana@example.org', password: 'secret12');
    expect(await auth.sendPasswordReset('ana@example.org'), SignInResult.done);
    expect(await auth.sendPasswordReset('nobody@example.org'), SignInResult.done);
  });

  test('check: deleted elsewhere is "gone", even when the refresh only says the token is invalid', () async {
    final auth = open();
    await auth.createAccount(email: 'ana@example.org', password: 'secret12');
    expect(await auth.check(), AccountCheck.ok);
    identity.deleted.add('u1');
    // The id token is still fresh: lookup answers USER_NOT_FOUND directly.
    expect(await auth.check(), AccountCheck.gone);
    expect(auth.status, isA<LocalOnly>());
  });

  test('check: after a restart (no id token yet) a deleted account reads as signed out, not gone', () async {
    await open().createAccount(email: 'ana@example.org', password: 'secret12');
    await Future<void>.delayed(Duration.zero);
    identity.deleted.add('u1');
    final again = open();
    // Like the Auth emulator: the refresh answers INVALID_REFRESH_TOKEN, and there is no earlier id token to ask
    // about. (Blind spot, phase 5 spec A3: such a device says "signed out" and keeps its data.)
    expect(await again.check(), AccountCheck.signedOut);
  });

  test('check: after a restart, a live project\'s USER_NOT_FOUND on refresh reads as gone', () async {
    identity.live = true;
    await open().createAccount(email: 'ana@example.org', password: 'secret12');
    await Future<void>.delayed(Duration.zero);
    identity.deleted.add('u1');
    expect(await open().check(), AccountCheck.gone);
  });

  test('check: a revoked refresh with a live account is "signed out"', () async {
    final auth = open();
    await auth.createAccount(email: 'ana@example.org', password: 'secret12');
    await Future<void>.delayed(Duration.zero);
    final again = open();
    identity.revokedRefresh.add('refresh:u1');
    expect(await again.check(), AccountCheck.signedOut);
    expect(again.status, isA<LocalOnly>());
  });

  test('check: offline', () async {
    final auth = open();
    await auth.createAccount(email: 'ana@example.org', password: 'secret12');
    identity.offline = true;
    expect(await auth.check(), AccountCheck.offline);
    expect(auth.status, isA<SignedIn>());
  });

  test('re-authentication: right password; wrong password; another Google account changes nothing', () async {
    final auth = open();
    await auth.createAccount(email: 'ana@example.org', password: 'secret12');
    expect(await auth.reauthenticate(password: 'wrong-one'), SignInResult.wrongCredentials);
    expect(await auth.reauthenticate(password: 'secret12'), SignInResult.done);
    expect((auth.status as SignedIn).uid, 'u1');

    final google = open();
    await google.signInWithGoogle(AuthClient.fakeGoogleIdToken(email: 'ana.test@example.com'));
    final uid = (google.status as SignedIn).uid;
    expect(
      await google.reauthenticate(googleIdToken: AuthClient.fakeGoogleIdToken(email: 'mihai.test@example.com')),
      SignInResult.wrongAccount,
    );
    expect((google.status as SignedIn).uid, uid);
    expect(
      await google.reauthenticate(googleIdToken: AuthClient.fakeGoogleIdToken(email: 'ana.test@example.com')),
      SignInResult.done,
    );
  });

  test('re-authentication with another Google account never reaches Firebase, so no account is made for it', () async {
    final google = open();
    await google.signInWithGoogle(AuthClient.fakeGoogleIdToken(email: 'ana.test@example.com'));
    identity.calls.clear();
    expect(
      await google.reauthenticate(googleIdToken: AuthClient.fakeGoogleIdToken(email: 'Mihai.Test@example.com')),
      SignInResult.wrongAccount,
    );
    expect(identity.calls, isNot(contains('signInWithIdp')));
    expect(identity.accounts.keys, isNot(contains('Mihai.Test@example.com')));
    expect(
      FirebaseAuthRepository.googleTokenEmail(AuthClient.fakeGoogleIdToken(email: 'ana.test@example.com')),
      'ana.test@example.com',
    );
    expect(FirebaseAuthRepository.googleTokenEmail('not a token'), isNull);
  });

  test('delete the account: signed out here, session forgotten', () async {
    final auth = open();
    await auth.createAccount(email: 'ana@example.org', password: 'secret12');
    expect(await auth.deleteAccount(), SignInResult.done);
    await Future<void>.delayed(Duration.zero);
    expect(auth.status, isA<LocalOnly>());
    expect(storage.readAccount('session'), isNull);
    expect(identity.deleted, {'u1'});
  });

  test('status changes are announced', () async {
    final auth = open();
    final seen = <AccountStatus>[];
    final sub = auth.changes.listen(seen.add);
    addTearDown(sub.cancel);
    await auth.createAccount(email: 'ana@example.org', password: 'secret12');
    await auth.signOut();
    await Future<void>.delayed(Duration.zero);
    expect(seen.first, isA<SignedIn>());
    expect(seen.last, isA<LocalOnly>());
  });
}

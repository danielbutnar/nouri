import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nouri_sync/nouri_sync.dart';
import 'package:test/test.dart';

const _config = FirebaseConfig.emulator();

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status, headers: {'content-type': 'application/json'});

http.Response _error(String message, [int status = 400]) => _json({
  'error': {'code': status, 'message': message},
}, status);

Map<String, Object?> _signInBody({String uid = 'u1', String id = 'id-1', String refresh = 'r-1'}) => {
  'localId': uid,
  'email': 'ana@example.org',
  'idToken': id,
  'refreshToken': refresh,
  'expiresIn': '3600',
};

void main() {
  group('AuthException.kindFor', () {
    test('maps every server code the app distinguishes', () {
      final cases = {
        'EMAIL_EXISTS': AuthErrorKind.emailExists,
        'INVALID_LOGIN_CREDENTIALS': AuthErrorKind.wrongCredentials,
        'INVALID_PASSWORD': AuthErrorKind.wrongCredentials,
        'EMAIL_NOT_FOUND': AuthErrorKind.wrongCredentials,
        'WEAK_PASSWORD : Password should be at least 6 characters': AuthErrorKind.weakPassword,
        'INVALID_EMAIL': AuthErrorKind.invalidEmail,
        'USER_NOT_FOUND': AuthErrorKind.accountGone,
        'USER_DISABLED': AuthErrorKind.accountGone,
        'TOO_MANY_ATTEMPTS_TRY_LATER : Too many unsuccessful login attempts.': AuthErrorKind.tooManyAttempts,
        'CREDENTIAL_TOO_OLD_LOGIN_AGAIN': AuthErrorKind.requiresRecentLogin,
        'TOKEN_EXPIRED': AuthErrorKind.sessionExpired,
        'INVALID_REFRESH_TOKEN': AuthErrorKind.sessionExpired,
        'INVALID_ID_TOKEN': AuthErrorKind.sessionExpired,
        'SOMETHING_NEW': AuthErrorKind.unknown,
      };
      cases.forEach((message, kind) => expect(AuthException.kindFor(message), kind, reason: message));
    });
  });

  group('AuthClient requests', () {
    test('signUp posts JSON to accounts:signUp and adopts the session', () async {
      late http.Request seen;
      final now = DateTime.utc(2026, 12, 16, 12);
      final auth = AuthClient(
        _config,
        now: () => now,
        httpClient: MockClient((r) async {
          seen = r;
          return _json(_signInBody());
        }),
      );
      final emitted = <AuthSession?>[];
      auth.sessionChanges.listen(emitted.add);
      final s = await auth.signUp(email: 'ana@example.org', password: 'secret12');
      expect(seen.url.path, '/identitytoolkit.googleapis.com/v1/accounts:signUp');
      expect(seen.url.queryParameters['key'], 'demo-key');
      expect(jsonDecode(seen.body), {'email': 'ana@example.org', 'password': 'secret12', 'returnSecureToken': true});
      expect(s.uid, 'u1');
      expect(s.provider, 'password');
      expect(s.expiresAt, now.add(const Duration(hours: 1)));
      expect(auth.session, same(s));
      expect(emitted, [s]);
    });

    test('Google sign-in sends the id token as postBody and records the provider', () async {
      late Map body;
      final auth = AuthClient(
        _config,
        httpClient: MockClient((r) async {
          body = jsonDecode(r.body) as Map;
          expect(r.url.path, endsWith('accounts:signInWithIdp'));
          return _json(_signInBody());
        }),
      );
      final token = AuthClient.fakeGoogleIdToken(email: 'ana@example.org', sub: 's1');
      final s = await auth.signInWithGoogleIdToken(token);
      expect(body['postBody'], 'id_token=${Uri.encodeQueryComponent(token)}&providerId=google.com');
      expect(body['returnSecureToken'], isTrue);
      expect(s.provider, 'google.com');
    });

    test('createdUid: set by a sign-up or a Google sign-in that made the account, cleared by any other sign-in or '
        'sign-out (S5 review fixes, case j)', () async {
      var newUser = true;
      final auth = AuthClient(
        _config,
        httpClient: MockClient((r) async {
          if (r.url.path.endsWith('signInWithIdp')) return _json({..._signInBody(uid: 'g1'), 'isNewUser': newUser});
          return _json(_signInBody());
        }),
      );
      expect(auth.createdUid, isNull);
      await auth.signUp(email: 'ana@example.org', password: 'secret12');
      expect(auth.createdUid, 'u1');
      await auth.signInWithPassword(email: 'ana@example.org', password: 'secret12');
      expect(auth.createdUid, isNull, reason: 'signed in to an account that existed');
      await auth.signInWithGoogleIdToken(AuthClient.fakeGoogleIdToken(email: 'bea@example.org'));
      expect(auth.createdUid, 'g1');
      auth.signOut();
      expect(auth.createdUid, isNull);
      newUser = false;
      await auth.signInWithGoogleIdToken(AuthClient.fakeGoogleIdToken(email: 'bea@example.org'));
      expect(auth.createdUid, isNull);
      // A restored session (a restart) is never taken for a new account.
      expect(AuthClient(_config, session: auth.session).createdUid, isNull);
    });

    test('fakeGoogleIdToken is an unsigned JWT with the claims the emulator reads', () {
      final token = AuthClient.fakeGoogleIdToken(email: 'Ana@Example.org');
      final parts = token.split('.');
      expect(parts, hasLength(3));
      expect(parts[2], isEmpty);
      final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1])))) as Map;
      expect(payload['email'], 'Ana@Example.org');
      expect(payload['sub'], 'fake-google-ana@example.org');
      expect(payload['email_verified'], isTrue);
    });

    test('email actions, lookup and delete send the right bodies', () async {
      final requests = <http.Request>[];
      final auth = AuthClient(
        _config,
        session: AuthSession(
          uid: 'u1',
          email: 'ana@example.org',
          provider: 'password',
          idToken: 'id-1',
          refreshToken: 'r-1',
          expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
        ),
        httpClient: MockClient((r) async {
          requests.add(r);
          if (r.url.path.endsWith('accounts:lookup')) {
            return _json({
              'users': [
                {
                  'localId': 'u1',
                  'email': 'ana@example.org',
                  'emailVerified': true,
                  'providerUserInfo': [
                    {'providerId': 'password'},
                  ],
                },
              ],
            });
          }
          return _json({});
        }),
      );
      await auth.sendEmailVerification();
      await auth.sendPasswordResetEmail('ana@example.org');
      final user = await auth.lookup();
      await auth.deleteAccount();
      expect(requests.map((r) => r.url.pathSegments.last), [
        'accounts:sendOobCode',
        'accounts:sendOobCode',
        'accounts:lookup',
        'accounts:delete',
      ]);
      expect(jsonDecode(requests[0].body), {'requestType': 'VERIFY_EMAIL', 'idToken': 'id-1'});
      expect(jsonDecode(requests[1].body), {'requestType': 'PASSWORD_RESET', 'email': 'ana@example.org'});
      expect(jsonDecode(requests[3].body), {'idToken': 'id-1'});
      expect(user.emailVerified, isTrue);
      expect(user.providers, ['password']);
      expect(auth.session, isNull);
    });

    test('lookup with no user is accountGone', () async {
      final auth = AuthClient(_config, session: _session(), httpClient: MockClient((_) async => _json({'kind': 'x'})));
      expect(auth.lookup(), throwsA(_kind(AuthErrorKind.accountGone)));
    });
  });

  group('errors', () {
    Future<void> expectKind(http.Response response, AuthErrorKind kind) async {
      final auth = AuthClient(_config, httpClient: MockClient((_) async => response));
      await expectLater(auth.signInWithPassword(email: 'a@b.c', password: 'x'), throwsA(_kind(kind)));
      expect(auth.session, isNull);
    }

    test('server codes become typed errors', () async {
      await expectKind(_error('EMAIL_EXISTS'), AuthErrorKind.emailExists);
      await expectKind(_error('INVALID_LOGIN_CREDENTIALS'), AuthErrorKind.wrongCredentials);
      await expectKind(_error('WEAK_PASSWORD : Password should be at least 6 characters'), AuthErrorKind.weakPassword);
      await expectKind(_error('USER_DISABLED'), AuthErrorKind.accountGone);
      await expectKind(_error('TOO_MANY_ATTEMPTS_TRY_LATER : later'), AuthErrorKind.tooManyAttempts);
      await expectKind(_error('CREDENTIAL_TOO_OLD_LOGIN_AGAIN'), AuthErrorKind.requiresRecentLogin);
    });

    test('the code keeps only the server code, not the prose', () async {
      final auth = AuthClient(_config, httpClient: MockClient((_) async => _error('WEAK_PASSWORD : too short')));
      await expectLater(
        auth.signUp(email: 'a@b.c', password: 'x'),
        throwsA(isA<AuthException>().having((e) => e.code, 'code', 'WEAK_PASSWORD')),
      );
    });

    test('a 5xx without a body, a dropped connection or a timeout is network', () async {
      await expectKind(http.Response('', 503), AuthErrorKind.network);
      await expectKind(http.Response('<html>bad gateway</html>', 502), AuthErrorKind.network);
      final dropped = AuthClient(_config, httpClient: MockClient((_) async => throw http.ClientException('reset')));
      await expectLater(dropped.signUp(email: 'a@b.c', password: 'x'), throwsA(_kind(AuthErrorKind.network)));
      final slow = AuthClient(
        _config,
        timeout: const Duration(milliseconds: 20),
        httpClient: MockClient((_) => Future.delayed(const Duration(seconds: 1), () => _json(_signInBody()))),
      );
      await expectLater(slow.signUp(email: 'a@b.c', password: 'x'), throwsA(_kind(AuthErrorKind.network)));
    });

    test('a 4xx without a JSON error is unknown', () async {
      await expectKind(http.Response('nope', 418), AuthErrorKind.unknown);
    });

    test('an unreachable server is network (real socket)', () async {
      // Port 9 (discard) is closed on any normal machine.
      final auth = AuthClient(const FirebaseConfig.emulator(authPort: 9));
      await expectLater(auth.signUp(email: 'a@b.c', password: 'secret12'), throwsA(_kind(AuthErrorKind.network)));
      auth.close();
    });
  });

  group('token refresh', () {
    test('idToken() returns the current token while it has more than the margin left', () async {
      var now = DateTime.utc(2026, 12, 16, 12);
      var calls = 0;
      final sent = <String>[];
      final auth = AuthClient(
        _config,
        now: () => now,
        session: _session(expiresAt: DateTime.utc(2026, 12, 16, 13)),
        httpClient: MockClient((r) async {
          calls++;
          expect(r.url.path, '/securetoken.googleapis.com/v1/token');
          expect(r.headers['content-type'], startsWith('application/x-www-form-urlencoded'));
          final form = Uri.splitQueryString(r.body);
          expect(form['grant_type'], 'refresh_token');
          sent.add(form['refresh_token']!);
          return _json({
            'id_token': 'id-2',
            'refresh_token': 'r-2',
            'expires_in': '3600',
            'user_id': 'u1',
            'token_type': 'Bearer',
          });
        }),
      );
      expect(await auth.idToken(), 'id-1');
      now = DateTime.utc(2026, 12, 16, 12, 54);
      expect(await auth.idToken(), 'id-1');
      expect(calls, 0);
      now = DateTime.utc(2026, 12, 16, 12, 56);
      expect(await auth.idToken(), 'id-2');
      expect(calls, 1);
      expect(auth.session!.refreshToken, 'r-2');
      expect(auth.session!.expiresAt, DateTime.utc(2026, 12, 16, 13, 56));
      expect(auth.session!.uid, 'u1');
      expect(await auth.idToken(forceRefresh: true), 'id-2');
      expect(calls, 2);
      expect(sent, ['r-1', 'r-2'], reason: 'each refresh uses the newest refresh token');
    });

    test('concurrent callers share one refresh', () async {
      var calls = 0;
      final auth = AuthClient(
        _config,
        session: _session(idToken: ''),
        httpClient: MockClient((r) async {
          calls++;
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return _json({'id_token': 'id-$calls', 'refresh_token': 'r', 'expires_in': '3600'});
        }),
      );
      final tokens = await Future.wait([auth.idToken(), auth.idToken(), auth.idToken()]);
      expect(tokens, ['id-1', 'id-1', 'id-1']);
      expect(calls, 1);
    });

    test('USER_NOT_FOUND on refresh clears the session and reports accountGone', () async {
      final auth = AuthClient(
        _config,
        session: _session(idToken: ''),
        httpClient: MockClient((_) async => _error('USER_NOT_FOUND')),
      );
      final emitted = <AuthSession?>[];
      auth.sessionChanges.listen(emitted.add);
      await expectLater(auth.idToken(), throwsA(_kind(AuthErrorKind.accountGone)));
      expect(auth.session, isNull);
      expect(emitted, [null]);
    });

    test('a revoked refresh token is sessionExpired and signs out', () async {
      final auth = AuthClient(
        _config,
        session: _session(idToken: ''),
        httpClient: MockClient((_) async => _error('TOKEN_EXPIRED')),
      );
      await expectLater(auth.refresh(), throwsA(_kind(AuthErrorKind.sessionExpired)));
      expect(auth.session, isNull);
    });

    test('a network failure on refresh keeps the session for a later retry', () async {
      final auth = AuthClient(
        _config,
        session: _session(idToken: ''),
        httpClient: MockClient((_) async => throw http.ClientException('offline')),
      );
      await expectLater(auth.idToken(), throwsA(_kind(AuthErrorKind.network)));
      expect(auth.session, isNotNull);
    });

    test('a sign-out during a refresh is not undone by it', () async {
      final auth = AuthClient(
        _config,
        session: _session(idToken: ''),
        httpClient: MockClient((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return _json({'id_token': 'id-2', 'refresh_token': 'r', 'expires_in': '3600'});
        }),
      );
      final pending = auth.refresh();
      auth.signOut();
      // The refreshed token belongs to a session that is no longer signed in here: it is not handed out.
      await expectLater(pending, throwsStateError);
      expect(auth.session, isNull);
    });

    test('after sign-out and a new sign-in, a refresh never hands out the previous person\'s token', () async {
      final releaseOld = Completer<void>();
      final refreshed = <String>[];
      final auth = AuthClient(
        _config,
        session: _session(idToken: ''),
        httpClient: MockClient((r) async {
          if (r.url.path.endsWith('accounts:signInWithPassword')) {
            return _json(_signInBody(uid: 'u2', id: 'id-u2', refresh: 'r-u2'));
          }
          final rt = r.bodyFields['refresh_token']!;
          refreshed.add(rt);
          if (rt == 'r-1') {
            await releaseOld.future;
            return _json({'id_token': 'id-u1-new', 'refresh_token': 'r-1', 'expires_in': '3600'});
          }
          return _json({'id_token': 'id-u2-new', 'refresh_token': 'r-u2', 'expires_in': '3600'});
        }),
      );
      final oldCaller = expectLater(auth.idToken(), throwsStateError); // u1's refresh, held in flight
      await Future<void>.delayed(Duration.zero);
      auth.signOut();
      await auth.signInWithPassword(email: 'bo@example.org', password: 'secret12');
      final newToken = auth.idToken(forceRefresh: true); // must not join u1's refresh
      releaseOld.complete();
      expect(await newToken, 'id-u2-new');
      await oldCaller;
      expect(refreshed, ['r-1', 'r-u2']);
      expect(auth.session!.uid, 'u2');
      expect(auth.session!.idToken, 'id-u2-new');
    });

    test('accountGone from lookup or delete clears the session, as a failed refresh does', () async {
      for (final call in <Future<Object?> Function(AuthClient)>[(a) => a.lookup(), (a) => a.deleteAccount()]) {
        final auth = AuthClient(
          _config,
          session: _session(),
          httpClient: MockClient((_) async => _error('USER_NOT_FOUND')),
        );
        await expectLater(
          call(auth),
          throwsA(isA<AuthException>().having((e) => e.kind, 'kind', AuthErrorKind.accountGone)),
        );
        expect(auth.session, isNull);
      }
      // Other failures keep the session.
      final auth = AuthClient(
        _config,
        session: _session(),
        httpClient: MockClient((_) async => _error('CREDENTIAL_TOO_OLD_LOGIN_AGAIN')),
      );
      await expectLater(auth.deleteAccount(), throwsA(isA<AuthException>()));
      expect(auth.session, isNotNull);
    });

    test('signed out: idToken and refresh fail with StateError', () async {
      final auth = AuthClient(_config, httpClient: MockClient((_) async => _json({})));
      expect(auth.idToken(), throwsStateError);
      expect(auth.refresh(), throwsStateError);
    });
  });

  group('AuthSession persistence', () {
    test('toJson keeps the refresh token and identity, never the id token', () {
      final s = _session();
      final json = s.toJson();
      expect(json, {'v': 1, 'uid': 'u1', 'email': 'ana@example.org', 'provider': 'password', 'refresh': 'r-1'});
      expect(jsonEncode(json), isNot(contains('id-1')));
      final back = AuthSession.fromJson(jsonDecode(jsonEncode(json)))!;
      expect(back.uid, 'u1');
      expect(back.email, 'ana@example.org');
      expect(back.provider, 'password');
      expect(back.refreshToken, 'r-1');
      expect(back.idToken, isEmpty);
      expect(back.expiresAt.isBefore(DateTime.now()), isTrue);
    });

    test('fromJson refuses anything unreadable', () {
      for (final bad in <Object?>[
        null,
        'x',
        <String, Object?>{},
        {'v': 2, 'uid': 'u', 'refresh': 'r'},
        {'v': 1, 'uid': '', 'refresh': 'r'},
        {'v': 1, 'uid': 'u', 'refresh': 3},
      ]) {
        expect(AuthSession.fromJson(bad), isNull, reason: '$bad');
      }
    });

    test('a restored session refreshes before its first call', () async {
      var refreshed = false;
      final auth = AuthClient(
        _config,
        session: AuthSession.fromJson(_session().toJson()),
        httpClient: MockClient((r) async {
          refreshed = true;
          return _json({'id_token': 'fresh', 'refresh_token': 'r-1', 'expires_in': '3600'});
        }),
      );
      expect(await auth.idToken(), 'fresh');
      expect(refreshed, isTrue);
    });
  });
}

AuthSession _session({String idToken = 'id-1', DateTime? expiresAt}) => AuthSession(
  uid: 'u1',
  email: 'ana@example.org',
  provider: 'password',
  idToken: idToken,
  refreshToken: 'r-1',
  expiresAt: expiresAt ?? DateTime.now().toUtc().add(const Duration(hours: 1)),
);

Matcher _kind(AuthErrorKind kind) => isA<AuthException>().having((e) => e.kind, 'kind', kind);

// Integration tests against the Firebase Local Emulator Suite (project demo-nouri), covering every client call.
//
// Run for real:  tool/firebase/emulators.sh test
// Or, with the emulators already running (tool/firebase/emulators.sh):  dart test -t emulator
// The hosts come from FIREBASE_AUTH_EMULATOR_HOST / FIRESTORE_EMULATOR_HOST (set by `emulators:exec`), else the
// ports in firebase/firebase.json. When the emulators are not reachable every test here is skipped with a message.
@Tags(['emulator'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:nouri_sync/nouri_sync.dart';
import 'package:test/test.dart';

(String, int) _hostPort(String? env, int fallback) {
  if (env == null || env.isEmpty) return ('127.0.0.1', fallback);
  final i = env.lastIndexOf(':');
  return (env.substring(0, i), int.parse(env.substring(i + 1)));
}

final _auth = _hostPort(Platform.environment['FIREBASE_AUTH_EMULATOR_HOST'], 9099);
final _fs = _hostPort(Platform.environment['FIRESTORE_EMULATOR_HOST'], 8080);
String get _authHost => _auth.$1;
int get _authPort => _auth.$2;
String get _fsHost => _fs.$1;
int get _fsPort => _fs.$2;
final FirebaseConfig _config = FirebaseConfig.emulator(host: _authHost, authPort: _authPort, firestorePort: _fsPort);

/// A record doc as firebase/firestore.rules accepts it under users/{uid}/records/{key}.
Map<String, Object?> _record(String data, {bool deleted = false, String device = 'device-a'}) => {
  'version': 1,
  'savedAt': '2026-12-16T10:00:00.000Z',
  'data': data,
  'deleted': deleted,
  'device': device,
};

// Real synced keys: the rules take record data only under the keys policy.dart syncs (X2).
const _fiveKeys = ['today', 'plan', 'shop', 'water', 'habit'];

FirestoreWrite _putRecord(String uid, String key, String data, {Precondition? precondition, bool deleted = false}) =>
    FirestoreWrite.set(
      'users/$uid/records/$key',
      _record(data, deleted: deleted),
      serverTimestamps: const ['serverUpdatedAt'],
      precondition: precondition,
    );

void main() {
  final admin = http.Client();
  String? unreachable;

  setUpAll(() async {
    if (_fsHost != _authHost) {
      unreachable = 'Auth and Firestore emulators must share a host (got $_authHost and $_fsHost).';
      return;
    }
    try {
      await admin.get(Uri.parse('http://$_authHost:$_authPort/')).timeout(const Duration(seconds: 2));
      await admin.get(Uri.parse('http://$_fsHost:$_fsPort/')).timeout(const Duration(seconds: 2));
    } on Object catch (e) {
      unreachable =
          'Firebase emulators not reachable at $_authHost:$_authPort / $_fsHost:$_fsPort ($e). '
          'Start them with tool/firebase/emulators.sh, or run tool/firebase/emulators.sh test.';
    }
  });

  tearDownAll(admin.close);

  /// Wipes both emulators so each test starts empty. Returns false (and marks the test skipped) when unreachable.
  Future<bool> fresh() async {
    if (unreachable != null) {
      markTestSkipped(unreachable!);
      return false;
    }
    final a = await admin.delete(_config.emulatorAdmin('auth', 'accounts'));
    final f = await admin.delete(_config.emulatorAdmin('firestore', 'databases/(default)/documents'));
    expect([a.statusCode, f.statusCode], [200, 200], reason: 'emulator reset');
    return true;
  }

  AuthClient newAuth({DateTime Function()? now, AuthSession? session}) {
    final a = AuthClient(_config, now: now, session: session);
    addTearDown(a.close);
    return a;
  }

  FirestoreClient firestoreFor(AuthClient auth) {
    final f = FirestoreClient(_config, idToken: () async => auth.session == null ? null : await auth.idToken());
    addTearDown(f.close);
    return f;
  }

  /// The emulator's admin token: bypasses the security rules (for setup and the type round-trip only).
  FirestoreClient ownerFirestore() {
    final f = FirestoreClient(_config, idToken: () async => 'owner');
    addTearDown(f.close);
    return f;
  }

  Future<List<Map>> oobCodes() async {
    final r = await admin.get(_config.emulatorAdmin('auth', 'oobCodes'));
    return ((jsonDecode(r.body) as Map)['oobCodes'] as List).cast<Map>();
  }

  /// Identity Toolkit calls the app never makes (applying an emailed code, disabling a user). [owner] sends the
  /// emulator's admin token.
  Future<Map> identityToolkitAdmin(String method, Map<String, Object?> body, {bool owner = true}) async {
    final r = await admin.post(
      Uri.parse('http://$_authHost:$_authPort/identitytoolkit.googleapis.com/v1/accounts:$method?key=demo-key'),
      headers: {'content-type': 'application/json', if (owner) 'authorization': 'Bearer owner'},
      body: jsonEncode(body),
    );
    expect(r.statusCode, 200, reason: r.body);
    return jsonDecode(r.body) as Map;
  }

  Matcher authKind(AuthErrorKind k) => throwsA(isA<AuthException>().having((e) => e.kind, 'kind', k));
  Matcher fsKind(FirestoreErrorKind k) => throwsA(isA<FirestoreException>().having((e) => e.kind, 'kind', k));

  group('auth (emulator)', () {
    test('sign up, then lookup: password provider, email not verified yet', () async {
      if (!await fresh()) return;
      final auth = newAuth();
      final s = await auth.signUp(email: 'ana@example.org', password: 'secret12');
      expect(s.uid, isNotEmpty);
      expect(s.email, 'ana@example.org');
      expect(s.provider, 'password');
      expect(s.idToken, isNotEmpty);
      expect(s.refreshToken, isNotEmpty);
      expect(s.expiresAt.difference(DateTime.now().toUtc()).inMinutes, inInclusiveRange(55, 60));
      final user = await auth.lookup();
      expect(user.uid, s.uid);
      expect(user.email, 'ana@example.org');
      expect(user.emailVerified, isFalse);
      expect(user.disabled, isFalse);
      expect(user.providers, ['password']);
    });

    test('sign-up errors: email exists, weak password, invalid email', () async {
      if (!await fresh()) return;
      final auth = newAuth();
      await auth.signUp(email: 'ana@example.org', password: 'secret12');
      await expectLater(
        auth.signUp(email: 'ana@example.org', password: 'other123'),
        authKind(AuthErrorKind.emailExists),
      );
      await expectLater(auth.signUp(email: 'bob@example.org', password: '123'), authKind(AuthErrorKind.weakPassword));
      await expectLater(auth.signUp(email: 'not-an-email', password: 'secret12'), authKind(AuthErrorKind.invalidEmail));
    });

    test('sign in with password; wrong password and unknown email are both wrongCredentials', () async {
      if (!await fresh()) return;
      final first = await newAuth().signUp(email: 'ana@example.org', password: 'secret12');
      final auth = newAuth();
      final s = await auth.signInWithPassword(email: 'ana@example.org', password: 'secret12');
      expect(s.uid, first.uid);
      await expectLater(
        auth.signInWithPassword(email: 'ana@example.org', password: 'wrong-pass'),
        authKind(AuthErrorKind.wrongCredentials),
      );
      await expectLater(
        auth.signInWithPassword(email: 'nobody@example.org', password: 'secret12'),
        authKind(AuthErrorKind.wrongCredentials),
      );
      expect(auth.session!.uid, first.uid, reason: 'a failed attempt does not sign the person out');
    });

    test('verification email: sent, applied, then lookup says verified', () async {
      if (!await fresh()) return;
      final auth = newAuth();
      await auth.signUp(email: 'ana@example.org', password: 'secret12');
      await auth.sendEmailVerification();
      final code = (await oobCodes()).lastWhere((c) => c['requestType'] == 'VERIFY_EMAIL');
      expect(code['email'], 'ana@example.org');
      await identityToolkitAdmin('update', {'oobCode': code['oobCode']}, owner: false);
      expect((await auth.lookup()).emailVerified, isTrue);
    });

    test('password reset email: sent, used, new password signs in', () async {
      if (!await fresh()) return;
      await newAuth().signUp(email: 'ana@example.org', password: 'secret12');
      final auth = newAuth();
      await auth.sendPasswordResetEmail('ana@example.org');
      final code = (await oobCodes()).lastWhere((c) => c['requestType'] == 'PASSWORD_RESET');
      await identityToolkitAdmin('resetPassword', {
        'oobCode': code['oobCode'],
        'newPassword': 'newsecret34',
      }, owner: false);
      await expectLater(
        auth.signInWithPassword(email: 'ana@example.org', password: 'secret12'),
        authKind(AuthErrorKind.wrongCredentials),
      );
      expect((await auth.signInWithPassword(email: 'ana@example.org', password: 'newsecret34')).uid, isNotEmpty);
      // The emulator reveals unknown emails here; a live project with enumeration protection answers success.
      await expectLater(auth.sendPasswordResetEmail('nobody@example.org'), authKind(AuthErrorKind.wrongCredentials));
    });

    test('Google sign-in with the fake id token creates, then reuses, one verified account', () async {
      if (!await fresh()) return;
      final auth = newAuth();
      final token = AuthClient.fakeGoogleIdToken(email: 'gina@example.org', sub: 'google-sub-1');
      final s = await auth.signInWithGoogleIdToken(token);
      expect(s.provider, 'google.com');
      expect(s.email, 'gina@example.org');
      final user = await auth.lookup();
      expect(user.emailVerified, isTrue);
      expect(user.providers, contains('google.com'));
      final again = await newAuth().signInWithGoogleIdToken(token);
      expect(again.uid, s.uid);
      final other = await newAuth().signInWithGoogleIdToken(
        AuthClient.fakeGoogleIdToken(email: 'other@example.org', sub: 'google-sub-2'),
      );
      expect(other.uid, isNot(s.uid));
    });

    test('refresh: a new id token that Firestore accepts, emitted for persistence', () async {
      if (!await fresh()) return;
      final auth = newAuth();
      final s = await auth.signUp(email: 'ana@example.org', password: 'secret12');
      final emitted = <AuthSession?>[];
      auth.sessionChanges.listen(emitted.add);
      final next = await auth.refresh();
      expect(next.uid, s.uid);
      expect(next.idToken, isNotEmpty);
      expect(next.refreshToken, isNotEmpty);
      expect(emitted, [next]);
      final fs = firestoreFor(auth);
      await FirestoreSyncAccount(fs, uid: s.uid, device: 'test').writeConsent(const SyncConsent(everyday: true));
      await fs.commit([_putRecord(s.uid, 'today', '{}')]);
    });

    test('auto-refresh: idToken() refreshes when the token is about to expire', () async {
      if (!await fresh()) return;
      var now = DateTime.now().toUtc();
      final auth = newAuth(now: () => now);
      final s = await auth.signUp(email: 'ana@example.org', password: 'secret12');
      var refreshes = 0;
      auth.sessionChanges.listen((_) => refreshes++);
      expect(await auth.idToken(), s.idToken);
      expect(refreshes, 0);
      now = now.add(const Duration(minutes: 56));
      await auth.idToken();
      expect(refreshes, 1);
      expect(auth.session!.expiresAt.isAfter(now.add(const Duration(minutes: 50))), isTrue);
    });

    test('a session restored from toJson refreshes and works (device restart)', () async {
      if (!await fresh()) return;
      final s = await newAuth().signUp(email: 'ana@example.org', password: 'secret12');
      final saved = jsonEncode(s.toJson());
      final restored = newAuth(session: AuthSession.fromJson(jsonDecode(saved)));
      final user = await restored.lookup();
      expect(user.uid, s.uid);
      expect(restored.session!.idToken, isNotEmpty);
      final doc = await firestoreFor(restored).get('users/${s.uid}/records/none');
      expect(doc, isNull);
    });

    test('delete account: session cleared; another device learns on refresh (accountGone)', () async {
      if (!await fresh()) return;
      final deviceA = newAuth();
      final s = await deviceA.signUp(email: 'ana@example.org', password: 'secret12');
      final deviceB = newAuth();
      await deviceB.signInWithPassword(email: 'ana@example.org', password: 'secret12');
      await deviceA.deleteAccount();
      expect(deviceA.session, isNull);
      // A live project answers USER_NOT_FOUND here (accountGone; unit-tested in auth_test.dart). The Auth emulator
      // drops the deleted user's refresh tokens and answers INVALID_REFRESH_TOKEN (sessionExpired). Either way the
      // other device is signed out.
      await expectLater(
        deviceB.refresh(),
        throwsA(
          isA<AuthException>().having(
            (e) => e.kind,
            'kind',
            anyOf(AuthErrorKind.accountGone, AuthErrorKind.sessionExpired),
          ),
        ),
      );
      expect(deviceB.session, isNull);
      await expectLater(
        newAuth().signInWithPassword(email: 'ana@example.org', password: 'secret12'),
        authKind(AuthErrorKind.wrongCredentials),
      );
      expect(s.uid, isNotEmpty);
    });

    test('a disabled account is accountGone on refresh and on sign-in', () async {
      if (!await fresh()) return;
      final auth = newAuth();
      final s = await auth.signUp(email: 'ana@example.org', password: 'secret12');
      await identityToolkitAdmin('update', {'localId': s.uid, 'disableUser': true});
      await expectLater(auth.refresh(), authKind(AuthErrorKind.accountGone));
      expect(auth.session, isNull);
      await expectLater(
        newAuth().signInWithPassword(email: 'ana@example.org', password: 'secret12'),
        authKind(AuthErrorKind.accountGone),
      );
    });

    test('a garbage refresh token is sessionExpired', () async {
      if (!await fresh()) return;
      final auth = newAuth(
        session: AuthSession(
          uid: 'nobody',
          email: null,
          provider: 'password',
          idToken: '',
          refreshToken: 'not-a-token',
          expiresAt: DateTime.utc(2000),
        ),
      );
      await expectLater(auth.idToken(), authKind(AuthErrorKind.sessionExpired));
      expect(auth.session, isNull);
    });
  });

  group('firestore (emulator)', () {
    late AuthClient auth;
    late FirestoreClient fs;
    late String uid;

    Future<bool> signedIn() async {
      if (!await fresh()) return false;
      auth = newAuth();
      uid = (await auth.signUp(email: 'ana@example.org', password: 'secret12')).uid;
      fs = firestoreFor(auth);
      // The rules write records only while the account's sync is on (review round 2).
      await FirestoreSyncAccount(fs, uid: uid, device: 'test').writeConsent(const SyncConsent(everyday: true));
      return true;
    }

    test('get of a missing document is null', () async {
      if (!await signedIn()) return;
      expect(await fs.get('users/$uid/records/today'), isNull);
    });

    test('create with exists:false and REQUEST_TIME; read back with the exact updateTime', () async {
      if (!await signedIn()) return;
      final before = DateTime.now().toUtc().subtract(const Duration(seconds: 5));
      final r = await fs.commit([
        _putRecord(uid, 'today', '{"water":3}', precondition: const Precondition.exists(false)),
      ]);
      expect(r.writeResults, hasLength(1));
      final serverTime = r.writeResults.single.transformResults.single as DateTime;
      expect(serverTime.isAfter(before), isTrue);
      final doc = (await fs.get('users/$uid/records/today'))!;
      expect(doc.id, 'today');
      expect(doc.path, 'users/$uid/records/today');
      expect(doc.updateTime, r.writeResults.single.updateTime);
      expect(doc.fields['data'], '{"water":3}');
      expect(doc.fields['version'], 1);
      expect(doc.fields['deleted'], false);
      expect(doc.fields['serverUpdatedAt'], serverTime);
      await expectLater(
        fs.commit([_putRecord(uid, 'today', '{}', precondition: const Precondition.exists(false))]),
        fsKind(FirestoreErrorKind.conflict),
      );
    });

    test('updateTime precondition: matching base succeeds, stale base is a conflict', () async {
      if (!await signedIn()) return;
      await fs.commit([_putRecord(uid, 'plan', 'v1')]);
      final base = (await fs.get('users/$uid/records/plan'))!;
      final r = await fs.commit([
        _putRecord(uid, 'plan', 'v2', precondition: Precondition.updateTime(base.updateTime)),
      ]);
      expect(r.writeResults.single.updateTime, isNot(base.updateTime));
      await expectLater(
        fs.commit([_putRecord(uid, 'plan', 'v3', precondition: Precondition.updateTime(base.updateTime))]),
        fsKind(FirestoreErrorKind.conflict),
      );
      expect((await fs.get('users/$uid/records/plan'))!.fields['data'], 'v2');
    });

    test('exists:true on a missing document is notFound', () async {
      if (!await signedIn()) return;
      await expectLater(
        fs.commit([_putRecord(uid, 'habit', '{}', precondition: const Precondition.exists(true))]),
        fsKind(FirestoreErrorKind.notFound),
      );
    });

    test('merge updates only the masked fields', () async {
      if (!await signedIn()) return;
      await fs.commit([_putRecord(uid, 'shop', 'old')]);
      await fs.commit([
        FirestoreWrite.merge('users/$uid/records/shop', {'data': 'new'}, serverTimestamps: const ['serverUpdatedAt']),
      ]);
      final doc = (await fs.get('users/$uid/records/shop'))!;
      expect(doc.fields['data'], 'new');
      expect(doc.fields['device'], 'device-a');
    });

    test('deletes: with a precondition, stale precondition conflicts, missing doc is fine', () async {
      if (!await signedIn()) return;
      await fs.commit([_putRecord(uid, 'water', '1')]);
      final base = (await fs.get('users/$uid/records/water'))!;
      await fs.commit([_putRecord(uid, 'water', '2')]);
      await expectLater(
        fs.commit([
          FirestoreWrite.delete('users/$uid/records/water', precondition: Precondition.updateTime(base.updateTime)),
        ]),
        fsKind(FirestoreErrorKind.conflict),
      );
      final current = (await fs.get('users/$uid/records/water'))!;
      await fs.commit([
        FirestoreWrite.delete('users/$uid/records/water', precondition: Precondition.updateTime(current.updateTime)),
      ]);
      expect(await fs.get('users/$uid/records/water'), isNull);
      final r = await fs.commit([FirestoreWrite.delete('users/$uid/records/never')]);
      expect(r.writeResults, hasLength(1));
    });

    test('commit is atomic: one failing precondition applies none of the writes', () async {
      if (!await signedIn()) return;
      await fs.commit([_putRecord(uid, 'settings', 'exists')]);
      await expectLater(
        fs.commit([
          _putRecord(uid, 'reminders', 'new'),
          _putRecord(uid, 'settings', 'again', precondition: const Precondition.exists(false)),
        ]),
        fsKind(FirestoreErrorKind.conflict),
      );
      expect(await fs.get('users/$uid/records/reminders'), isNull);
      final r = await fs.commit([_putRecord(uid, 'reminders', 'new'), _putRecord(uid, 'household', 'new')]);
      expect(r.writeResults, hasLength(2));
    });

    test('runQuery: serverUpdatedAt > lastPull, ordered, limited', () async {
      if (!await signedIn()) return;
      final times = <DateTime>[];
      for (final key in ['today', 'plan', 'shop', 'water', 'habit']) {
        final r = await fs.commit([_putRecord(uid, key, key)]);
        times.add(r.writeResults.single.transformResults.single as DateTime);
      }
      final after = await fs.runQuery(
        parent: 'users/$uid',
        collection: 'records',
        where: FieldFilter('serverUpdatedAt', FilterOp.greaterThan, times[1]),
        orderBy: const [OrderBy('serverUpdatedAt')],
      );
      expect(after.map((d) => d.id), ['shop', 'water', 'habit']);
      final limited = await fs.runQuery(
        parent: 'users/$uid',
        collection: 'records',
        where: FieldFilter('serverUpdatedAt', FilterOp.greaterThan, times[1]),
        orderBy: const [OrderBy('serverUpdatedAt')],
        limit: 2,
      );
      expect(limited.map((d) => d.id), ['shop', 'water']);
      final latestFirst = await fs.runQuery(
        parent: 'users/$uid',
        collection: 'records',
        orderBy: const [OrderBy('serverUpdatedAt', descending: true)],
        limit: 1,
      );
      expect(latestFirst.single.id, 'habit');
      final none = await fs.runQuery(
        parent: 'users/$uid',
        collection: 'records',
        where: FieldFilter('serverUpdatedAt', FilterOp.greaterThan, times[4]),
      );
      expect(none, isEmpty);
    });

    test('listDocuments returns every document across pages', () async {
      if (!await signedIn()) return;
      await fs.commit([for (final (i, key) in _fiveKeys.indexed) _putRecord(uid, key, '$i')]);
      final docs = await fs.listDocuments('users/$uid/records', pageSize: 2);
      expect(docs.map((d) => d.id).toList()..sort(), [..._fiveKeys]..sort());
      await fs.commit([for (final key in _fiveKeys) FirestoreWrite.delete('users/$uid/records/$key')]);
      expect(await fs.listDocuments('users/$uid/records'), isEmpty);
    });

    test('the rules: another person\'s tree is permissionDenied, signed out too', () async {
      if (!await signedIn()) return;
      await fs.commit([_putRecord(uid, 'today', 'mine')]);
      final other = newAuth();
      final otherUid = (await other.signUp(email: 'bob@example.org', password: 'secret12')).uid;
      final otherFs = firestoreFor(other);
      await expectLater(otherFs.get('users/$uid/records/today'), fsKind(FirestoreErrorKind.permissionDenied));
      await expectLater(
        otherFs.commit([_putRecord(uid, 'today', 'theirs')]),
        fsKind(FirestoreErrorKind.permissionDenied),
      );
      await expectLater(otherFs.listDocuments('users/$uid/records'), fsKind(FirestoreErrorKind.permissionDenied));
      await expectLater(
        otherFs.runQuery(parent: 'users/$uid', collection: 'records'),
        fsKind(FirestoreErrorKind.permissionDenied),
      );
      // Bob's own tree: open once Bob's sync is on (review round 2: the rules write records only then).
      await expectLater(
        otherFs.commit([_putRecord(otherUid, 'today', 'bob')]),
        fsKind(FirestoreErrorKind.permissionDenied),
      );
      await FirestoreSyncAccount(otherFs, uid: otherUid, device: 'b').writeConsent(const SyncConsent(everyday: true));
      await otherFs.commit([_putRecord(otherUid, 'today', 'bob')]);
      final anonymous = FirestoreClient(_config, idToken: () async => null);
      addTearDown(anonymous.close);
      await expectLater(anonymous.get('users/$uid/records/today'), fsKind(FirestoreErrorKind.permissionDenied));
      expect((await fs.get('users/$uid/records/today'))!.fields['data'], 'mine');
    });

    test('a malformed id token is refused', () async {
      if (!await fresh()) return;
      final bad = FirestoreClient(_config, idToken: () async => 'not.a.jwt');
      addTearDown(bad.close);
      await expectLater(
        bad.get('users/u1/records/today'),
        throwsA(
          isA<FirestoreException>().having(
            (e) => e.kind,
            'kind',
            // Live Firestore answers 401 UNAUTHENTICATED; the emulator answers 400 "invalid jwt".
            anyOf(FirestoreErrorKind.unauthenticated, FirestoreErrorKind.invalid),
          ),
        ),
      );
    });

    test('every value type round-trips through the server (admin token, outside the rules)', () async {
      if (!await fresh()) return;
      final owner = ownerFirestore();
      final value = <String, Object?>{
        'n': null,
        'b': true,
        'i': -42,
        'big': 9007199254740991,
        'd': 0.1,
        'nan': double.nan,
        'inf': double.infinity,
        's': 'mămăligă ✓',
        't': DateTime.utc(2026, 12, 16, 10, 30, 0, 123, 456),
        'bytes': utf8.encode('bytes'),
        'ref': FirestoreReference('${_config.documentsRoot}/scratch/other'),
        'list': [
          1,
          'two',
          {'three': 3.5},
          null,
        ],
        'map': {
          'nested': {'deep': true},
          'empty': <String, Object?>{},
        },
        'a-b': 'quoted name',
        'x.y': 'dotted name',
      };
      await owner.commit([FirestoreWrite.set('scratch/types', value)]);
      final back = (await owner.get('scratch/types'))!.fields;
      expect(back['nan'], isNaN);
      expect({...back}..remove('nan'), {...value}..remove('nan'));
      await owner.commit([
        FirestoreWrite.merge('scratch/types', {'a-b': 'changed', 'x.y': 'changed too'}, alsoDelete: ['n']),
      ]);
      final merged = (await owner.get('scratch/types'))!.fields;
      expect(merged['a-b'], 'changed');
      expect(merged['x.y'], 'changed too');
      expect(merged.containsKey('n'), isFalse);
      expect(merged['s'], 'mămăligă ✓');
    });

    test('unreachable Firestore is a network error', () async {
      if (!await fresh()) return;
      final dead = FirestoreClient(FirebaseConfig.emulator(host: _fsHost, firestorePort: 9), idToken: () async => null);
      addTearDown(dead.close);
      await expectLater(dead.get('users/u1'), fsKind(FirestoreErrorKind.network));
    });
  });
}

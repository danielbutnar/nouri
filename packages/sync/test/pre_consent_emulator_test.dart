// X1 (docs/phases/phase-5-sync.md, "X1 pre-consent write") against the Firebase Local Emulator Suite: nothing is
// stored for an account before its first consent (0003 part 6). Switching sync off for an account that has no
// `users/{uid}` document writes none (before X1 it created one, `createdAt` alone); a Google sign-in and reading the
// consent write nothing either.
//
// Run for real:  tool/firebase/emulators.sh test
// When the emulators are not reachable every test here is skipped with a message.
@Tags(['emulator'])
library;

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
final FirebaseConfig _config = FirebaseConfig.emulator(host: _auth.$1, authPort: _auth.$2, firestorePort: _fs.$2);

void main() {
  final admin = http.Client();
  String? unreachable;

  setUpAll(() async {
    try {
      await admin.get(Uri.parse('http://${_auth.$1}:${_auth.$2}/')).timeout(const Duration(seconds: 2));
      await admin.get(Uri.parse('http://${_fs.$1}:${_fs.$2}/')).timeout(const Duration(seconds: 2));
    } on Object catch (e) {
      unreachable = 'Firebase emulators not reachable ($e). Run tool/firebase/emulators.sh test.';
    }
  });
  tearDownAll(admin.close);

  /// Read with the emulator's owner token (bypasses the rules).
  Future<FirestoreDocument?> server(String path) async {
    final owner = FirestoreClient(_config, idToken: () async => 'owner');
    try {
      return await owner.get(path);
    } finally {
      owner.close();
    }
  }

  test('a new Google account: reading the consent and switching sync off store nothing', () async {
    if (unreachable != null) {
      markTestSkipped(unreachable!);
      return;
    }
    // Its own account: a run id in the email, so another run against the same emulators cannot share it (X1).
    final mail = 'x1.${DateTime.now().microsecondsSinceEpoch}@example.com';
    final auth = AuthClient(_config);
    final session = await auth.signInWithGoogleIdToken(AuthClient.fakeGoogleIdToken(email: mail));
    final client = FirestoreClient(_config, idToken: () => auth.idToken());
    addTearDown(() {
      client.close();
      auth.close();
    });
    final account = FirestoreSyncAccount(client, uid: session.uid, device: 'test');

    expect(await account.readConsent(), SyncConsent.off);
    await account.writeConsent(SyncConsent.off);
    expect(await server('users/${session.uid}'), isNull);

    // Switching on still creates it, and off afterwards keeps it with sync off.
    await account.writeConsent(const SyncConsent(everyday: true));
    expect((await server('users/${session.uid}'))!.fields['syncConsentAt'], isA<DateTime>());
    await account.writeConsent(SyncConsent.off);
    final doc = await server('users/${session.uid}');
    expect(doc, isNotNull);
    expect(doc!.fields['syncConsentAt'], isNull);
  });
}

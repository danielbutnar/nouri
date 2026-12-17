// SyncAccount against the Firebase Local Emulator Suite (project demo-nouri, firebase/firestore.rules): the account
// document's consent fields pass the rules, and "delete my account everywhere" leaves nothing of the person's on the
// server, household membership included.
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

  late AuthClient auth;
  late FirestoreClient client;
  late FirestoreSyncAccount account;

  Future<bool> fresh() async {
    if (unreachable != null) {
      markTestSkipped(unreachable!);
      return false;
    }
    await admin.delete(_config.emulatorAdmin('auth', 'accounts'));
    await admin.delete(_config.emulatorAdmin('firestore', 'databases/(default)/documents'));
    auth = AuthClient(_config);
    await auth.signUp(email: 'ana@example.org', password: 'secret12');
    client = FirestoreClient(_config, idToken: () => auth.idToken());
    account = FirestoreSyncAccount(client, uid: auth.session!.uid, device: 'test');
    addTearDown(() {
      client.close();
      auth.close();
    });
    return true;
  }

  /// Read with the emulator's owner token (bypasses the rules).
  Future<FirestoreDocument?> server(String path) async {
    final owner = FirestoreClient(_config, idToken: () async => 'owner');
    try {
      return await owner.get(path);
    } finally {
      owner.close();
    }
  }

  test('consent: off without a document; on creates it with server times; off keeps createdAt', () async {
    if (!await fresh()) return;
    final uid = auth.session!.uid;
    expect(await account.readConsent(), SyncConsent.off);

    await account.writeConsent(const SyncConsent(everyday: true));
    var doc = await server('users/$uid');
    expect(doc!.fields['createdAt'], isA<DateTime>());
    expect(doc.fields['syncConsentAt'], isA<DateTime>());
    expect(doc.fields['healthSyncConsent'], false);
    final created = doc.fields['createdAt'];
    expect(await account.readConsent(), const SyncConsent(everyday: true));
    final epoch = account.consentEpoch;
    expect(epoch, isNotNull);

    // Review round 2: the consent time is the epoch other devices compare; the health switch alone keeps it.
    await account.writeConsent(const SyncConsent(everyday: true, health: true));
    expect(await account.readConsent(), const SyncConsent(everyday: true, health: true));
    expect(account.consentEpoch, epoch);

    await account.writeConsent(SyncConsent.off);
    doc = await server('users/$uid');
    expect(doc!.fields['syncConsentAt'], isNull);
    expect(doc.fields['healthSyncConsent'], false);
    expect(doc.fields['createdAt'], created);
    expect(await account.readConsent(), SyncConsent.off);
    expect(account.consentEpoch, isNull);
    // Off then on again: a new epoch.
    await account.writeConsent(const SyncConsent(everyday: true));
    await account.readConsent();
    expect(account.consentEpoch, allOf(isNotNull, isNot(epoch)));
  });

  test('health is never stored on without everyday', () async {
    if (!await fresh()) return;
    await account.writeConsent(const SyncConsent(health: true));
    expect(await account.readConsent(), SyncConsent.off);
    // No account document before: none is written (X1, nothing stored before consent).
    expect(await server('users/${auth.session!.uid}'), isNull);
    // With one (sync was on): health is stored off with sync.
    await account.writeConsent(const SyncConsent(everyday: true));
    await account.writeConsent(const SyncConsent(health: true));
    expect(await account.readConsent(), SyncConsent.off);
    expect((await server('users/${auth.session!.uid}'))!.fields['healthSyncConsent'], false);
  });

  test('deleteEverything removes every record and the account document', () async {
    if (!await fresh()) return;
    final uid = auth.session!.uid;
    await account.writeConsent(const SyncConsent(everyday: true));
    await account.records.commit([
      for (final key in ['today', 'plan', 'settings'])
        RemoteWrite.put(key, version: 1, savedAt: '', data: '{"a":1}', ifAbsent: true),
    ]);
    expect((await account.records.all()).length, 3);
    await account.deleteEverything();
    expect(await account.records.all(), isEmpty);
    expect(await server('users/$uid'), isNull);
    // Idempotent: a second run (e.g. after a failed auth delete) finds nothing and succeeds.
    await account.deleteEverything();
  });

  test('deleteEverything marks the account deleting with sync off, and undoes both when a later step fails '
      '(review round 4)', () async {
    if (!await fresh()) return;
    final uid = auth.session!.uid;
    await account.writeConsent(const SyncConsent(everyday: true, health: true));
    final epochBefore = (await server('users/$uid'))!.fields['syncConsentAt'];
    await account.records.commit([
      const RemoteWrite.put('plan', version: 1, savedAt: '', data: '{"a":1}', ifAbsent: true),
    ]);

    // Listing the records fails (offline half-way): consent was switched off and marked deleting just before.
    final flaky = _FailingClient((r) => r.method == 'GET' && r.url.path.endsWith('/records'));
    final failing = FirestoreSyncAccount(
      FirestoreClient(_config, idToken: () => auth.idToken(), httpClient: flaky),
      uid: uid,
      device: 'test',
    );
    await expectLater(failing.deleteEverything(), throwsA(isA<FirestoreException>()));
    expect(flaky.failed, 1);
    var doc = (await server('users/$uid'))!;
    expect(doc.fields['deleting'], isFalse);
    expect(doc.fields['healthSyncConsent'], isTrue);
    expect(doc.fields['syncConsentAt'], isA<DateTime>());
    expect(doc.fields['syncConsentAt'], isNot(epochBefore), reason: 'a new epoch: devices write their records back');
    expect(await account.readConsent(), const SyncConsent(everyday: true, health: true));
    expect(account.deleting, isFalse);

    // Everything after "sync off" fails, the undo too: the mark stays, and every device reads it.
    final dead = _FailingClient((r) => r.method != 'GET' || r.url.path.endsWith('/records'), afterFirstCommit: true);
    final stuck = FirestoreSyncAccount(
      FirestoreClient(_config, idToken: () => auth.idToken(), httpClient: dead),
      uid: uid,
      device: 'test',
    );
    await expectLater(stuck.deleteEverything(), throwsA(isA<FirestoreException>()));
    expect(await account.readConsent(), SyncConsent.off);
    expect(account.deleting, isTrue);
    // Switching sync on again (the person keeps the account) clears it.
    await account.writeConsent(const SyncConsent(everyday: true));
    expect(await account.readConsent(), const SyncConsent(everyday: true));
    expect(account.deleting, isFalse);
    doc = (await server('users/$uid'))!;
    expect(doc.fields['deleting'], isFalse);
  });

  test('deleteEverything: the last member out also removes the household', () async {
    if (!await fresh()) return;
    final uid = auth.session!.uid;
    final hid = '${uid}_home0123456789abcd';
    await client.commit([
      FirestoreWrite.set(
        'households/$hid',
        {'name': 'Home', 'createdBy': uid, 'hidePrices': false},
        serverTimestamps: const ['createdAt'],
      ),
      FirestoreWrite.set('households/$hid/founded/once', const {}),
      FirestoreWrite.set(
        'households/$hid/members/$uid',
        {'name': 'Ana', 'initials': 'A', 'role': 'owner', 'labels': <Object?>[]},
        serverTimestamps: const ['joinedAt', 'consentAt'],
      ),
      // The one-household index goes in the same commit (rules, F1).
      FirestoreWrite.set('users/$uid', {'householdId': hid}, serverTimestamps: const ['createdAt']),
    ]);
    await account.deleteEverything();
    expect(await server('households/$hid'), isNull);
    expect(await server('households/$hid/members/$uid'), isNull);
    expect(await server('users/$uid'), isNull);
  });
}

/// An HTTP client whose requests matching [fails] throw as a dropped connection would. With [afterFirstCommit], only
/// once a commit went through (so the first "sync off" write reaches the server).
class _FailingClient extends http.BaseClient {
  _FailingClient(this.fails, {this.afterFirstCommit = false});

  final bool Function(http.BaseRequest request) fails;
  final bool afterFirstCommit;
  final _inner = http.Client();
  int failed = 0;
  bool _committed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final armed = !afterFirstCommit || _committed;
    if (armed && fails(request)) {
      failed++;
      throw http.ClientException('dropped', request.url);
    }
    if (request.url.path.endsWith(':commit')) _committed = true;
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}

// The REST clients compiled for the web (BrowserClient, dart2js numbers and dates) against the Firebase Local
// Emulator Suite, as the web build of the app will use them: CORS, a form-encoded token refresh, an exact
// updateTime precondition and an integer round-trip. VM coverage of every call is in emulator_test.dart.
//
// Run with the emulators up (tool/firebase/emulators.sh) on their default ports 9099 / 8080 (firebase/firebase.json;
// CI's sync-emulator job runs it that way). A browser test cannot read the environment, so other ports need an edit:
//   CHROME_EXECUTABLE=<chrome or a wrapper adding --no-sandbox when root> dart test -p chrome -t emulator \
//     test/web_emulator_test.dart
// A plain `dart test` runs on the VM only and skips this file; unreachable emulators skip every test with a message.
@TestOn('browser')
@Tags(['emulator'])
library;

import 'package:http/http.dart' as http;
import 'package:nouri_sync/nouri_sync.dart';
import 'package:test/test.dart';

const _config = FirebaseConfig.emulator();

void main() {
  final admin = http.Client();
  String? unreachable;

  setUpAll(() async {
    try {
      await admin.get(Uri.parse('http://127.0.0.1:9099/')).timeout(const Duration(seconds: 2));
      await admin.get(Uri.parse('http://127.0.0.1:8080/')).timeout(const Duration(seconds: 2));
    } on Object catch (e) {
      unreachable = 'Firebase emulators not reachable at 127.0.0.1:9099 / 8080 ($e). Start tool/firebase/emulators.sh.';
    }
  });

  tearDownAll(admin.close);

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

  test('in the browser: sign up, refresh, write, read back, conditional update, query', () async {
    if (!await fresh()) return;
    final auth = AuthClient(_config);
    addTearDown(auth.close);
    final fs = FirestoreClient(_config, idToken: () async => auth.session == null ? null : await auth.idToken());
    addTearDown(fs.close);

    final s = await auth.signUp(email: 'web@example.org', password: 'secret12');
    final refreshed = await auth.refresh(); // form-encoded POST to securetoken through CORS
    expect(refreshed.idToken, isNotEmpty);
    expect(refreshed.uid, s.uid);
    expect((await auth.lookup()).email, 'web@example.org');

    // Records are written only while the account's sync is on (rules, review round 2); this file was not run since,
    // so it missed that (review round 3: CI now runs it).
    await FirestoreSyncAccount(fs, uid: s.uid, device: 'web').writeConsent(const SyncConsent(everyday: true));

    final path = 'users/${s.uid}/records/today';
    Map<String, Object?> record(String data) => {
      'version': 1,
      'savedAt': '2026-12-16T10:00:00.000Z',
      'data': data,
      'deleted': false,
      'device': 'web',
    };
    await fs.commit([
      FirestoreWrite.set(
        path,
        record('{"a":1}'),
        serverTimestamps: const ['serverUpdatedAt'],
        precondition: const Precondition.exists(false),
      ),
    ]);
    final doc = (await fs.get(path))!;
    expect(doc.fields['version'], 1);
    expect(doc.fields['version'], isA<int>());
    expect(doc.fields['serverUpdatedAt'], isA<DateTime>());

    // The exact updateTime string (nanoseconds) survives dart2js and satisfies the precondition.
    await fs.commit([
      FirestoreWrite.set(
        path,
        record('{"a":2}'),
        serverTimestamps: const ['serverUpdatedAt'],
        precondition: Precondition.updateTime(doc.updateTime),
      ),
    ]);
    // The stale base now conflicts.
    await expectLater(
      fs.commit([
        FirestoreWrite.set(
          path,
          record('{"a":3}'),
          serverTimestamps: const ['serverUpdatedAt'],
          precondition: Precondition.updateTime(doc.updateTime),
        ),
      ]),
      throwsA(isA<FirestoreException>().having((e) => e.kind, 'kind', FirestoreErrorKind.conflict)),
    );

    final pulled = await fs.runQuery(
      parent: 'users/${s.uid}',
      collection: 'records',
      where: FieldFilter('serverUpdatedAt', FilterOp.greaterThan, DateTime.utc(2000)),
      orderBy: const [OrderBy('serverUpdatedAt')],
    );
    expect(pulled.map((d) => d.fields['data']), ['{"a":2}']);

    // Another person's tree is refused in the browser as well.
    await expectLater(
      fs.get('users/someone-else/records/today'),
      throwsA(isA<FirestoreException>().having((e) => e.kind, 'kind', FirestoreErrorKind.permissionDenied)),
    );
  });
}

// The sync engine against the Firebase Local Emulator Suite (project demo-nouri, firebase/firestore.rules), with
// two or three simulated devices of one person: each device has its own AuthClient, FirestoreClient and store.
//
// Run for real:  tool/firebase/emulators.sh test
// When the emulators are not reachable every test here is skipped with a message.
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
final FirebaseConfig _config = FirebaseConfig.emulator(host: _auth.$1, authPort: _auth.$2, firestorePort: _fs.$2);

const _versions = {
  'profile': 1,
  'today': 1,
  'plan': 1,
  'settings': 3,
  'chat': 3,
  'safety': 1,
  'days': 1,
  'foodPreferences': 1,
  'approaches': 1,
};
const _everyday = SyncConsent(everyday: true);

/// Counts what reaches Firestore: commit requests and the writes they carry.
class _CountingClient extends http.BaseClient {
  final http.Client inner = http.Client();
  int commits = 0;
  int writes = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    if (request.url.path.endsWith(':commit') && request is http.Request) {
      commits++;
      writes += ((jsonDecode(request.body) as Map)['writes'] as List).length;
    }
    return inner.send(request);
  }

  @override
  void close() => inner.close();
}

/// A [SyncRemote] that can run something just before a commit (another device's write, to force a real conflict).
class _HookRemote implements SyncRemote {
  final SyncRemote inner;
  Future<void> Function()? beforeCommit;
  _HookRemote(this.inner);

  @override
  int get maxBatch => inner.maxBatch;
  @override
  Future<List<RemoteRecord>> all() => inner.all();
  @override
  Future<List<RemoteRecord>> changedSince(DateTime? since) => inner.changedSince(since);
  @override
  Future<RemoteRecord?> get(String key) => inner.get(key);
  @override
  Future<List<RemoteWriteResult>> commit(List<RemoteWrite> writes) async {
    final hook = beforeCommit;
    beforeCommit = null;
    if (hook != null) await hook();
    return inner.commit(writes);
  }
}

class _Device {
  final String name;
  final AuthClient auth;
  final _CountingClient http = _CountingClient();
  final store = MemorySyncStore();
  late final FirestoreClient firestore;
  late final _HookRemote remote;
  late final SyncEngine engine;

  _Device(this.name, this.auth, {SyncConsent consent = _everyday, Map<String, int> versions = _versions}) {
    firestore = FirestoreClient(_config, idToken: () => auth.idToken(), httpClient: http);
    remote = _HookRemote(FirestoreSyncRemote(firestore, uid: auth.session!.uid, device: 'device-$name'));
    engine = SyncEngine(
      remote: remote,
      store: store,
      policy: SyncPolicy.nouri(versions: versions),
      consent: consent,
    );
  }

  Future<void> save(String key, Map<String, Object?> data, {int version = 1}) async {
    await store.writeRecord(key, jsonEncode({'version': version, 'savedAt': '2026-12-16T10:00:00.000', 'data': data}));
    await engine.markDirty(key);
  }

  Map<String, Object?>? data(String key) {
    final text = store.readRecord(key);
    return text == null ? null : (jsonDecode(text) as Map)['data'] as Map<String, Object?>;
  }

  Future<SyncReport> sync() async {
    final r = await engine.sync();
    expect(r.outcome, SyncOutcome.ok, reason: '$name: $r');
    return r;
  }

  void close() {
    firestore.close();
    auth.close();
  }
}

void main() {
  final admin = http.Client();
  String? unreachable;

  setUpAll(() async {
    try {
      await admin.get(Uri.parse('http://${_auth.$1}:${_auth.$2}/')).timeout(const Duration(seconds: 2));
      await admin.get(Uri.parse('http://${_fs.$1}:${_fs.$2}/')).timeout(const Duration(seconds: 2));
    } on Object catch (e) {
      unreachable =
          'Firebase emulators not reachable ($e). Start them with tool/firebase/emulators.sh, or run '
          'tool/firebase/emulators.sh test.';
    }
  });
  tearDownAll(admin.close);

  late String uid;
  late List<_Device> devices;

  /// Wipes both emulators, signs one person up, and opens [count] devices signed in as them.
  Future<bool> fresh({int count = 2, SyncConsent consent = _everyday}) async {
    if (unreachable != null) {
      markTestSkipped(unreachable!);
      return false;
    }
    final a = await admin.delete(_config.emulatorAdmin('auth', 'accounts'));
    final f = await admin.delete(_config.emulatorAdmin('firestore', 'databases/(default)/documents'));
    expect([a.statusCode, f.statusCode], [200, 200]);
    final first = AuthClient(_config);
    uid = (await first.signUp(email: 'ana@example.org', password: 'secret12')).uid;
    devices = [_Device('a', first, consent: consent)];
    // The rules write records only while the account's sync is on (review round 2).
    if (consent.everyday) {
      await FirestoreSyncAccount(devices.first.firestore, uid: uid, device: 'a').writeConsent(consent);
    }
    for (var i = 1; i < count; i++) {
      final auth = AuthClient(_config);
      await auth.signInWithPassword(email: 'ana@example.org', password: 'secret12');
      devices.add(_Device(String.fromCharCode(97 + i), auth, consent: consent));
    }
    addTearDown(() {
      for (final d in devices) {
        d.close();
      }
    });
    return true;
  }

  /// The server's copy, read with the emulator's admin token (bypasses the rules).
  Future<FirestoreDocument?> serverDoc(String key) async {
    final owner = FirestoreClient(_config, idToken: () async => 'owner');
    try {
      return await owner.get('users/$uid/records/$key');
    } finally {
      owner.close();
    }
  }

  Future<Map<String, Object?>?> serverData(String key) async {
    final doc = await serverDoc(key);
    final data = doc?.fields['data'] as String?;
    return data == null || data.isEmpty ? null : jsonDecode(data) as Map<String, Object?>;
  }

  test('offline edits on two devices: different fields both kept, same field decided by arrival', () async {
    if (!await fresh()) return;
    final [a, b] = devices;
    await a.save('settings', {'language': 'ro', 'store': 'lidl', 'numbers': true}, version: 3);
    await a.sync();
    await b.sync();
    expect(b.data('settings'), {'language': 'ro', 'store': 'lidl', 'numbers': true});

    // Both offline: different fields (language on A, numbers on B), and the same field (store) to different values.
    await a.save('settings', {'language': 'en', 'store': 'mega', 'numbers': true}, version: 3);
    await b.save('settings', {'language': 'ro', 'store': 'kaufland', 'numbers': false}, version: 3);
    await a.sync();
    await b.sync(); // B arrives last: its value of the shared field wins.
    await a.sync();
    const expected = {'language': 'en', 'store': 'kaufland', 'numbers': false};
    expect(a.data('settings'), expected);
    expect(b.data('settings'), expected);
    expect(await serverData('settings'), expected);
    expect((await serverDoc('settings'))!.fields['device'], 'device-b');

    // Idle: zero writes reach the server.
    final before = a.http.writes + b.http.writes;
    final ra = await a.sync(), rb = await b.sync();
    expect(ra.writes + rb.writes, 0);
    expect(a.http.writes + b.http.writes, before);
    expect(a.http.commits + b.http.commits, greaterThan(0));
  });

  test("F2: a phone's first sync asks first; with the account's data chosen, the account's records win", () async {
    if (!await fresh()) return;
    final [a, b] = devices;
    await a.save('settings', {'language': 'ro', 'store': 'lidl'}, version: 3);
    await a.save('plan', {'days': 7});
    await a.sync();
    // B went through setup on its own before signing in.
    await b.save('settings', {'language': 'en', 'numbers': false}, version: 3);
    await b.save('today', {'meals': <Object>[]});
    expect(b.engine.neverSynced, isTrue);
    final writesBefore = b.http.writes;
    final asked = await b.engine.firstSyncDifferences(_everyday);
    expect(asked.outcome, SyncOutcome.ok);
    expect(asked.conflicts, ['settings']);
    expect(b.http.writes, writesBefore, reason: 'asking writes nothing');
    final r = await b.engine.syncPreferringRemote(_everyday);
    expect(r.outcome, SyncOutcome.ok, reason: '$r');
    expect(b.data('settings'), {'language': 'ro', 'store': 'lidl'});
    expect(b.data('plan'), {'days': 7});
    expect(await serverData('settings'), {'language': 'ro', 'store': 'lidl'});
    expect(await serverData('today'), {'meals': <Object>[]});
    // Ordinary syncs from here: A gets B's own record, nothing else changes.
    await a.sync();
    expect(a.data('today'), {'meals': <Object>[]});
    expect(a.data('settings'), {'language': 'ro', 'store': 'lidl'});
    expect((await b.sync()).writes, 0);
  });

  test('a real precondition conflict (a write between pull and push) is merged and retried', () async {
    if (!await fresh()) return;
    final [a, b] = devices;
    await a.save('plan', {'x': 0, 'y': 0});
    await a.sync();
    await b.sync();
    await a.save('plan', {'x': 1, 'y': 0});
    await b.save('plan', {'x': 0, 'y': 2});
    a.remote.beforeCommit = () async => b.sync();
    final r = await a.sync();
    expect(r.pushed, ['plan']);
    expect(r.reads, greaterThanOrEqualTo(2), reason: 'the conflicting doc was fetched');
    expect(a.data('plan'), {'x': 1, 'y': 2});
    expect(await serverData('plan'), {'x': 1, 'y': 2});
    await b.sync();
    expect(b.data('plan'), {'x': 1, 'y': 2});
  });

  test('three devices editing lists offline converge with nothing lost', () async {
    if (!await fresh(count: 3)) return;
    await devices[0].save('today', {
      'meals': [
        {'id': 'm1', 'portion': 1},
      ],
    });
    for (final d in devices) {
      await d.sync();
    }
    for (final (i, d) in devices.indexed) {
      await d.save('today', {
        'meals': [
          {'id': 'm1', 'portion': 1 + i},
          {'id': 'n$i', 'portion': 1},
        ],
      });
    }
    for (var round = 0; round < 2; round++) {
      for (final d in devices) {
        await d.sync();
      }
    }
    final meals = devices[0].data('today')!['meals'] as List;
    expect([for (final m in meals) (m as Map)['id']], unorderedEquals(['m1', 'n0', 'n1', 'n2']));
    expect((meals.first as Map)['portion'], 3, reason: 'device c reached the server last');
    for (final d in devices) {
      expect(d.data('today'), devices[0].data('today'));
    }
    expect(await serverData('today'), devices[0].data('today'));
  });

  test('delete everywhere writes tombstones; the other device wipes on its next pull', () async {
    if (!await fresh()) return;
    final [a, b] = devices;
    await a.save('plan', {'days': 7});
    await a.save('today', {'meals': []});
    await a.sync();
    await b.sync();
    final r = await a.engine.deleteEverywhere();
    expect(r.outcome, SyncOutcome.ok);
    expect(r.writes, 2);
    for (final key in ['plan', 'today']) {
      final doc = (await serverDoc(key))!;
      expect(doc.fields['deleted'], isTrue);
      expect(doc.fields['data'], '');
    }
    final rb = await b.sync();
    expect(rb.changedLocally, unorderedEquals(['plan', 'today']));
    expect(b.store.recordKeys, isEmpty);
    expect(rb.writes, 0);

    // New data afterwards syncs again over the tombstone.
    await a.save('plan', {'days': 1});
    await a.sync();
    await b.sync();
    expect(b.data('plan'), {'days': 1});
  });

  test('health consent off: health fields and health records never reach the server', () async {
    if (!await fresh()) return;
    final [a, b] = devices;
    const profile = {
      'name': 'Ana',
      'city': 'Cluj',
      'heightCm': 168.0,
      'weightKg': 61.5,
      'conditions': ['diabetes2'],
      'medicines': ['metformin'],
      'eatingScreen': {'positive': false},
    };
    await a.save('profile', profile);
    await a.save('chat', {
      'typed': ['I feel dizzy'],
    }, version: 3);
    await a.save('safety', {'emergency': true});
    await a.sync();
    final doc = (await serverDoc('profile'))!;
    final raw = doc.fields['data'] as String;
    expect(jsonDecode(raw), {'name': 'Ana', 'city': 'Cluj', healthOmittedField: true});
    for (final word in ['heightCm', 'weightKg', 'diabetes', 'metformin', 'eatingScreen']) {
      expect(raw, isNot(contains(word)));
    }
    expect(await serverDoc('chat'), isNull);
    expect(await serverDoc('safety'), isNull);
    expect(a.data('profile'), profile, reason: 'kept on the device');

    await b.save('profile', {'name': 'Ana', 'weightKg': 70.0});
    await b.sync();
    expect(b.data('profile'), {'name': 'Ana', 'weightKg': 70.0, 'city': 'Cluj'});
    expect(jsonDecode((await serverDoc('profile'))!.fields['data'] as String), {
      'name': 'Ana',
      'city': 'Cluj',
      healthOmittedField: true,
    });
  });

  test('health consent withdrawn: the server copy loses health data, devices keep theirs', () async {
    if (!await fresh(consent: const SyncConsent(everyday: true, health: HealthKind.all))) return;
    final [a, b] = devices;
    await a.save('profile', {'name': 'Ana', 'weightKg': 61.5});
    await a.save('chat', {
      'typed': ['hi'],
    }, version: 3);
    await a.sync();
    await b.sync();
    expect(await serverData('profile'), {'name': 'Ana', 'weightKg': 61.5});
    final r = await a.engine.withdrawHealthConsent();
    expect(r.outcome, SyncOutcome.ok);
    expect(await serverData('profile'), {'name': 'Ana', healthOmittedField: true});
    expect(await serverDoc('chat'), isNull);
    expect(a.data('profile'), {'name': 'Ana', 'weightKg': 61.5});
    b.engine.consent = _everyday;
    await b.sync();
    expect(b.data('profile'), {'name': 'Ana', 'weightKg': 61.5});
    expect(b.data('chat'), isNotNull);
  });

  test('review of A2: a device not yet told of a health withdrawal keeps its health answers', () async {
    if (!await fresh(consent: const SyncConsent(everyday: true, health: HealthKind.all))) return;
    final [a, b] = devices;
    await a.save('profile', {'name': 'Ana', 'weightKg': 61.5});
    await a.save('days', {'d1': 'good'});
    await a.sync();
    await b.sync();
    await a.engine.withdrawHealthConsent();
    await b.sync(); // still health on here
    expect(b.data('profile'), {'name': 'Ana', 'weightKg': 61.5});
    b.engine.consent = _everyday;
    await b.sync();
    expect(await serverData('profile'), {'name': 'Ana', healthOmittedField: true});
    expect(b.data('profile'), {'name': 'Ana', 'weightKg': 61.5});
    expect(a.data('profile'), {'name': 'Ana', 'weightKg': 61.5});
  });

  test('a record in a newer format is not clobbered by a device that does not know it', () async {
    if (!await fresh()) return;
    final [a, b] = devices;
    await a.save('plan', {'v1': true});
    await a.sync();
    await b.sync();
    // A newer app on device A writes format 2.
    final newer = SyncEngine(
      remote: a.remote,
      store: a.store,
      policy: SyncPolicy.nouri(versions: Map.of(_versions)..['plan'] = 2),
      consent: _everyday,
    );
    await a.save('plan', {'shape': 'v2'}, version: 2);
    expect((await newer.sync()).outcome, SyncOutcome.ok);
    final before = (await serverDoc('plan'))!;
    expect(before.fields['version'], 2);

    await b.save('plan', {'v1': false});
    final r = await b.sync();
    expect(r.newerRemote, ['plan']);
    expect(r.writes, 0);
    final after = (await serverDoc('plan'))!;
    expect(after.updateTime, before.updateTime);
    expect(after.fields['data'], before.fields['data']);
    expect(b.data('plan'), {'v1': false}, reason: 'B keeps its own copy');
    expect((await b.sync()).writes, 0);
  });

  test('withdrawing sync consent deletes the server copy; devices keep theirs', () async {
    if (!await fresh()) return;
    final [a, b] = devices;
    await a.save('plan', {'days': 7});
    await a.save('today', {'meals': []});
    await a.sync();
    await b.sync();
    final r = await a.engine.withdrawConsent();
    expect(r.outcome, SyncOutcome.ok);
    final owner = FirestoreClient(_config, idToken: () async => 'owner');
    addTearDown(owner.close);
    expect(await owner.listDocuments('users/$uid/records'), isEmpty);
    expect(a.data('plan'), {'days': 7});
    await b.sync();
    expect(b.data('plan'), {'days': 7});
  });

  test('review round 2: switched off on A while B is between pull and push: the server copy stays deleted', () async {
    if (!await fresh()) return;
    final [a, b] = devices;
    await a.save('water', {'size': 'glass', 'ml': 250});
    await a.sync();
    await b.sync();
    await b.save('water', {'size': 'glass', 'ml': 500});
    await b.save('plan', {'days': 7});
    // A's "turn off": the account's consent first, then the server copy (SyncController.turnOff).
    b.remote.beforeCommit = () async {
      await FirestoreSyncAccount(a.firestore, uid: uid, device: 'a').writeConsent(SyncConsent.off);
      expect((await a.engine.withdrawConsent()).outcome, SyncOutcome.ok);
    };
    final r = await b.engine.sync();
    expect(r.outcome, SyncOutcome.failed, reason: 'the rules refuse record writes with sync off');
    final owner = FirestoreClient(_config, idToken: () async => 'owner');
    addTearDown(owner.close);
    expect(await owner.listDocuments('users/$uid/records'), isEmpty);
    expect(b.data('plan'), {'days': 7}, reason: 'B keeps its own copy');
  });

  test(
    'review round 3: health switched off on B while A is between pull and push: no health data comes back',
    () async {
      const both = SyncConsent(everyday: true, health: HealthKind.all);
      if (!await fresh(consent: both)) return;
      final [a, b] = devices;
      await a.save('profile', {'name': 'Ana', 'weightKg': 70});
      await a.save('chat', {
        'date': '2026-12-17',
        'messages': ['first'],
      }, version: 3);
      await a.sync();
      await b.sync();
      await a.save('chat', {
        'date': '2026-12-17',
        'messages': ['first', 'I binged last night'],
      }, version: 3);
      await a.save('profile', {'name': 'Ana', 'weightKg': 71});
      // B's "Health answers" off (SyncController.setHealth): the account's consent first, then the server copy.
      a.remote.beforeCommit = () async {
        await FirestoreSyncAccount(b.firestore, uid: uid, device: 'b').writeConsent(_everyday);
        expect((await b.engine.withdrawHealthConsent()).outcome, SyncOutcome.ok);
      };
      final r = await a.engine.sync();
      expect(r.outcome, SyncOutcome.failed, reason: 'the rules refuse health writes with health sync off');
      expect(await serverDoc('chat'), isNull);
      final profile = jsonDecode((await serverDoc('profile'))!.fields['data'] as String) as Map;
      expect(profile.containsKey('weightKg'), isFalse);
      expect(profile['@healthOmitted'], isTrue);
      // A's next run reads the new consent: nothing of the health answers goes up, and A keeps its own.
      a.engine.consent = _everyday;
      await a.sync();
      expect(await serverDoc('chat'), isNull);
      final again = jsonDecode((await serverDoc('profile'))!.fields['data'] as String) as Map;
      expect(again.containsKey('weightKg'), isFalse);
      expect(a.data('profile')!['weightKg'], 71);
      expect((a.data('chat')!['messages'] as List).last, 'I binged last night');
    },
  );

  test('review round 2: account deletion switches sync off first, so a late push is refused', () async {
    if (!await fresh()) return;
    final [a, b] = devices;
    await b.save('plan', {'days': 7});
    // B's run (or a run on A that outlasted the wait) reaches its push while the account's data is being deleted.
    b.remote.beforeCommit = () => FirestoreSyncAccount(a.firestore, uid: uid, device: 'a').deleteEverything();
    final r = await b.engine.sync();
    expect(r.outcome, SyncOutcome.failed);
    final owner = FirestoreClient(_config, idToken: () async => 'owner');
    addTearDown(owner.close);
    expect(await owner.listDocuments('users/$uid/records'), isEmpty);
    expect(await owner.get('users/$uid'), isNull);
  });

  test('account deleted on one device: the other is signed out and forgets the synced data', () async {
    if (!await fresh()) return;
    final [a, b] = devices;
    await a.save('plan', {'days': 7});
    await a.sync();
    await b.save('safety', {'hold': true});
    await b.sync();
    // Device A: delete all data everywhere, then the account (spec "Account deletion").
    await a.engine.withdrawConsent();
    await a.auth.deleteAccount();

    // Device B an hour later: its id token has expired, the refresh fails.
    final later = AuthClient(_config, session: b.auth.session, now: () => DateTime.now().add(const Duration(hours: 2)));
    final fs = FirestoreClient(_config, idToken: () => later.idToken());
    addTearDown(() {
      fs.close();
      later.close();
    });
    final engine = SyncEngine(
      remote: FirestoreSyncRemote(fs, uid: uid, device: 'device-b'),
      store: b.store,
      policy: const SyncPolicy.nouri(versions: _versions),
      consent: _everyday,
    );
    final r = await engine.sync();
    // The Auth emulator answers INVALID_REFRESH_TOKEN (signedOut); a live project answers USER_NOT_FOUND
    // (accountGone). See docs/phases/phase-5-sync.md, A1 facts.
    expect(r.outcome, anyOf(SyncOutcome.signedOut, SyncOutcome.accountGone));
    await engine.forgetSyncedData();
    expect(b.store.readRecord('plan'), isNull);
    expect(b.store.readRecord('safety'), isNotNull, reason: 'device-only data stays');
  });

  group('health consent per kind (S5a, S5.7 E1-E3)', () {
    const body = SyncConsent(everyday: true, health: {HealthKind.body});
    const food = SyncConsent(everyday: true, health: {HealthKind.food});
    const bodyFood = SyncConsent(everyday: true, health: {HealthKind.body, HealthKind.food});
    const profile = {
      'name': 'Ana',
      'heightCm': 168.0,
      'weightKg': 61.5,
      'conditions': ['bingeEating'],
      'eatingScreen': {'a': 1},
      'fasting': 'orthodox',
    };

    test('E1: two devices with different kinds push alternately and never delete each other\'s fields', () async {
      if (!await fresh(consent: bodyFood)) return;
      final [a, b] = devices;
      a.engine.consent = body;
      b.engine.consent = food;
      await a.save('profile', profile);
      await b.save('profile', {...profile, 'heightCm': 170.0, 'fasting': 'none'});
      for (var i = 0; i < 2; i++) {
        await a.save('profile', {...a.data('profile')!, 'name': 'A$i'});
        await a.sync();
        await b.save('profile', {...b.data('profile')!, 'city': 'B$i'});
        await b.sync();
      }
      await a.sync();
      expect(a.data('profile')!['city'], 'B1');
      expect(b.data('profile')!['name'], 'A1');
      expect(a.data('profile')!['heightCm'], 168.0);
      expect(b.data('profile')!['heightCm'], 170.0);
      expect(a.data('profile')!['fasting'], 'orthodox');
      expect(b.data('profile')!['fasting'], 'none');
      for (final d in [a, b]) {
        expect(d.data('profile')!['conditions'], ['bingeEating']);
        expect(d.data('profile')!['eatingScreen'], {'a': 1});
      }
      // The server holds only the account's kinds, never conditions.
      final remote = (await serverData('profile'))!;
      expect(remote.containsKey('conditions'), isFalse);
      expect(remote.containsKey('eatingScreen'), isFalse);
      expect(remote.keys.last, healthSentField);
    });

    test('E2: with kinds {food}, a days write is refused and a foodPreferences write accepted', () async {
      if (!await fresh(consent: food, count: 1)) return;
      final [a] = devices;
      await a.save('foodPreferences', {
        'liked': ['soup'],
      });
      await a.sync();
      expect(await serverData('foodPreferences'), {
        'liked': ['soup'],
      });
      // A device that still thinks notes is on is refused by the rules and keeps its data.
      a.engine.consent = const SyncConsent(everyday: true, health: {HealthKind.food, HealthKind.notes});
      await a.save('days', {'d1': 'good'});
      final r = await a.engine.sync();
      expect(r.outcome, SyncOutcome.failed, reason: '$r');
      expect(await serverDoc('days'), isNull);
      expect(a.data('days'), {'d1': 'good'});
    });

    test('E3: a profile whose @healthSent names a kind the account lacks is refused', () async {
      if (!await fresh(consent: body, count: 1)) return;
      final [a] = devices;
      a.engine.consent = bodyFood;
      await a.save('profile', profile);
      final r = await a.engine.sync();
      expect(r.outcome, SyncOutcome.failed, reason: '$r');
      expect(await serverDoc('profile'), isNull);
      a.engine.consent = body;
      await a.sync();
      final remote = (await serverData('profile'))!;
      expect(remote[healthSentField], ['body']);
      expect(remote.containsKey('fasting'), isFalse);
    });

    test('U4 on the emulator: withdrawing {conditions} removes approaches and the conditions fields only', () async {
      const all = SyncConsent.all;
      if (!await fresh(consent: all)) return;
      final [a, b] = devices;
      await a.save('profile', profile);
      await a.save('approaches', {
        'choices': {'diabetes2': true},
      });
      await a.sync();
      await b.sync();
      final account = FirestoreSyncAccount(a.firestore, uid: uid, device: 'a');
      final left = all.without({HealthKind.conditions});
      await account.writeConsent(left);
      expect(await account.readConsent(), left);
      final r = await a.engine.withdrawHealthConsent({HealthKind.conditions});
      expect(r.outcome, SyncOutcome.ok, reason: '$r');
      expect(await serverDoc('approaches'), isNull);
      final remote = (await serverData('profile'))!;
      expect(remote.containsKey('conditions'), isFalse);
      expect(remote.containsKey('eatingScreen'), isFalse);
      expect(remote['weightKg'], 61.5);
      expect(remote['fasting'], 'orthodox');
      expect(remote[healthSentField], ['body', 'food']);
      b.engine.consent = left;
      await b.sync();
      expect(b.data('profile'), profile);
      expect(b.data('approaches'), isNotNull);
    });
  });
}

// HouseholdClient against the Firebase Local Emulator Suite with the real rules (firebase/firestore.rules, loaded by
// firebase/firebase.json): two and three people, invites, joining with consent, labels, eater cards, the shared list
// and pantry, leaving, the owner removing someone, and what each person can never read.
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

class _Person {
  _Person(this.auth, this.client, this.household);
  final AuthClient auth;
  final FirestoreClient client;
  final HouseholdClient household;
  String get uid => auth.session!.uid;
}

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

  Future<_Person> person(String email, {DateTime Function()? clock}) async {
    final auth = AuthClient(_config);
    await auth.signUp(email: email, password: 'secret12');
    final client = FirestoreClient(_config, idToken: () => auth.idToken());
    addTearDown(() {
      client.close();
      auth.close();
    });
    return _Person(auth, client, HouseholdClient(client, uid: auth.session!.uid, clock: clock));
  }

  Future<bool> fresh() async {
    if (unreachable != null) {
      markTestSkipped(unreachable!);
      return false;
    }
    await admin.delete(_config.emulatorAdmin('auth', 'accounts'));
    await admin.delete(_config.emulatorAdmin('firestore', 'databases/(default)/documents'));
    return true;
  }

  /// Reads with the emulator's owner token (bypasses the rules): what is really stored.
  Future<FirestoreDocument?> server(String path) async {
    final owner = FirestoreClient(_config, idToken: () async => 'owner');
    try {
      return await owner.get(path);
    } finally {
      owner.close();
    }
  }

  Future<List<FirestoreDocument>> serverList(String path) async {
    final owner = FirestoreClient(_config, idToken: () async => 'owner');
    try {
      return await owner.listDocuments(path);
    } finally {
      owner.close();
    }
  }

  Matcher refusedWith(HouseholdErrorKind kind) => isA<HouseholdException>().having((e) => e.kind, 'kind', kind);
  final refused = throwsA(refusedWith(HouseholdErrorKind.refused));

  const ana = MemberProfile(name: 'Ana', initials: 'A', labels: ['No peanuts']);
  const bogdan = MemberProfile(name: 'Bogdan', initials: 'B', labels: ['Personal rule']);

  /// A creates a household and B joins it with an invite.
  Future<(_Person, _Person, String)> twoPeople() async {
    final a = await person('ana@example.org');
    final b = await person('bogdan@example.org');
    final hid = await a.household.create(name: 'Acasă', me: ana);
    final invite = await a.household.invite(hid);
    expect(await b.household.join(invite.code, me: bogdan), hid);
    return (a, b, hid);
  }

  test('create: the creator is owner, the id is tied to them, and the account names the household', () async {
    if (!await fresh()) return;
    final a = await person('ana@example.org');
    final hid = await a.household.create(name: 'Acasă', me: ana);
    expect(hid, matches(RegExp('^${a.uid}_[A-Za-z0-9]{20}\$')));
    expect(await a.household.household(hid), HouseholdInfo(id: hid, name: 'Acasă', createdBy: a.uid));
    expect(await a.household.members(hid), [
      HouseholdMember(uid: a.uid, name: 'Ana', initials: 'A', role: HouseholdRole.owner, labels: const ['No peanuts']),
    ]);
    expect(await a.household.currentHouseholdId(), hid);
    final member = await server('households/$hid/members/${a.uid}');
    expect(member!.fields.keys.toSet(), {'name', 'initials', 'role', 'labels', 'joinedAt', 'consentAt'});
    expect(member.fields['consentAt'], isA<DateTime>());
    expect((await server('users/${a.uid}'))!.fields['householdId'], hid);
    // Nothing for intake numbers, nothing about health: only what the rules allow-list.
    expect((await server('households/$hid'))!.fields.keys.toSet(), {'name', 'createdBy', 'createdAt', 'hidePrices'});
  });

  test('invite: a 26-character base32 code valid 7 days; join stamps consent on the server; B sees labels', () async {
    if (!await fresh()) return;
    final a = await person('ana@example.org');
    final b = await person('bogdan@example.org');
    final hid = await a.household.create(name: 'Acasă', me: ana);
    // A non-member cannot read the household before joining.
    await expectLater(b.household.household(hid), refused);

    final before = DateTime.now().toUtc();
    final invite = await a.household.invite(hid);
    expect(invite.code, matches(RegExp(r'^[A-Z2-7]{26}$')));
    expect(invite.expiresAt.difference(before).inMinutes, closeTo(7 * 24 * 60, 2));
    expect(invite.link('http://127.0.0.1:8000/nouri/'), 'http://127.0.0.1:8000/nouri/#/join/${invite.code}');
    final seen = await b.household.lookupInvite(groupedInviteCode(invite.code).toLowerCase());
    expect(seen!.householdId, hid);
    expect(seen.createdBy, a.uid);

    expect(await b.household.join(invite.link('https://x.example/nouri/'), me: bogdan), hid);
    final doc = await server('households/$hid/members/${b.uid}');
    expect(doc!.fields['role'], 'adult');
    expect(doc.fields['invite'], invite.code);
    expect(doc.fields['consentAt'], isA<DateTime>());
    expect(doc.fields['joinedAt'], isA<DateTime>());
    expect(await b.household.currentHouseholdId(), hid);
    expect((await b.household.household(hid)).name, 'Acasă');
    final members = await b.household.members(hid);
    expect(
      [
        for (final m in members) [m.name, m.role, m.labels],
      ],
      [
        [
          'Ana',
          HouseholdRole.owner,
          ['No peanuts'],
        ],
        [
          'Bogdan',
          HouseholdRole.adult,
          ['Personal rule'],
        ],
      ],
    );
    // Joining twice is refused as "already a member", never a second member doc.
    final again = await a.household.invite(hid);
    await expectLater(b.household.join(again.code, me: bogdan), throwsA(refusedWith(HouseholdErrorKind.alreadyMember)));
    // A member changes their own labels; the role stays.
    await b.household.updateMe(hid, const MemberProfile(name: 'Bogdan', initials: 'B', labels: ['Meat-free days']));
    expect((await a.household.members(hid)).last.labels, ['Meat-free days']);
    // A label no longer offered (the pre-round-1 "Fasting days") is dropped at the save, and the rules accept the
    // rest (review round 2: the rules refuse any label outside the app's options).
    await b.household.updateMe(
      hid,
      const MemberProfile(name: 'Bogdan', initials: 'B', labels: ['Fasting days', 'No fish', 'No fish']),
    );
    expect((await a.household.members(hid)).last.labels, ['No fish']);
    expect((await server('households/$hid/members/${b.uid}'))!.fields['role'], 'adult');
  });

  test('one household per person: a second create or join is refused and changes nothing (review of A4)', () async {
    if (!await fresh()) return;
    final (a, b, hid) = await twoPeople();
    final c = await person('carol@example.org');
    final other = await c.household.create(
      name: 'Altă casă',
      me: const MemberProfile(name: 'Carol', initials: 'C'),
    );
    final toOther = await c.household.invite(other);
    await expectLater(
      b.household.join(toOther.code, me: bogdan),
      throwsA(refusedWith(HouseholdErrorKind.inOtherHousehold)),
    );
    await expectLater(
      b.household.create(name: 'A doua', me: bogdan),
      throwsA(refusedWith(HouseholdErrorKind.inOtherHousehold)),
    );
    expect((await server('users/${b.uid}'))!.fields['householdId'], hid);
    expect(await serverList('households/$other/members'), hasLength(1));
    // Leaving first, B may join the other household; account deletion then finds it.
    await b.household.leave(hid);
    expect(await b.household.join(toOther.code, me: bogdan), other);
    await FirestoreSyncAccount(b.client, uid: b.uid, device: 'b').deleteEverything();
    expect(await server('households/$other/members/${b.uid}'), isNull);
    expect(await server('households/$hid/members/${b.uid}'), isNull);
    expect(await a.household.members(hid), hasLength(1));
  });

  test('a wrong, made-up or expired code cannot be read or used', () async {
    if (!await fresh()) return;
    final a = await person(
      'ana@example.org',
      // A's clock says it is almost 7 days ago, so the invite expires in about 2 seconds of real time.
      clock: () => DateTime.now().subtract(inviteLifetime).add(const Duration(seconds: 2)),
    );
    final b = await person('bogdan@example.org');
    final hid = await a.household.create(name: 'Acasă', me: ana);
    final invite = await a.household.invite(hid);
    expect(await b.household.lookupInvite(invite.code), isNotNull);
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(await b.household.lookupInvite(invite.code), isNull);
    await expectLater(
      b.household.join(invite.code, me: bogdan),
      throwsA(refusedWith(HouseholdErrorKind.inviteInvalid)),
    );
    expect(await b.household.lookupInvite(newInviteCode()), isNull);
    expect(await b.household.lookupInvite('not a code'), isNull);
    await expectLater(b.household.household(hid), refused);
  });

  test("B never reads A's private records, account document or another household", () async {
    if (!await fresh()) return;
    final (a, b, hid) = await twoPeople();
    final aAccount = FirestoreSyncAccount(a.client, uid: a.uid, device: 'a');
    await aAccount.writeConsent(const SyncConsent(everyday: true, health: HealthKind.all));
    await aAccount.records.commit([
      const RemoteWrite.put('profile', version: 1, savedAt: '', data: '{"weightKg":70}', ifAbsent: true),
    ]);
    Future<Object?> denied(Future<Object?> f) async {
      try {
        await f;
        return 'allowed';
      } on FirestoreException catch (e) {
        return e.kind;
      }
    }

    expect(await denied(b.client.get('users/${a.uid}/records/profile')), FirestoreErrorKind.permissionDenied);
    expect(await denied(b.client.listDocuments('users/${a.uid}/records')), FirestoreErrorKind.permissionDenied);
    expect(await denied(b.client.get('users/${a.uid}')), FirestoreErrorKind.permissionDenied);
    // Still a member of A's household: the shared docs are readable.
    expect(await b.household.members(hid), hasLength(2));
  });

  test('shared list: no names, idempotent ticks, tombstones, prices in bani; hidePrices by any adult', () async {
    if (!await fresh()) return;
    final (a, b, hid) = await twoPeople();
    await a.household.putListItem(
      hid,
      const SharedListItem(id: 'lapte', name: 'Lapte', amount: '2 x 1 l', category: 'Lactate', price: 899),
    );
    await a.household.putListItem(hid, const SharedListItem(id: 'paine', name: 'Pâine', category: 'Brutărie'));
    expect(
      [for (final i in await b.household.listItems(hid)) (i.id, i.ticked, i.price)],
      [('lapte', false, 899), ('paine', false, null)],
    );

    await b.household.setTicked(hid, 'lapte', true);
    await b.household.setTicked(hid, 'lapte', true); // twice = once
    final stored = await server('households/$hid/list/lapte');
    expect(stored!.fields, {
      'name': 'Lapte',
      'amount': '2 x 1 l',
      'category': 'Lactate',
      'ticked': true,
      'price': 899,
      'deleted': false,
      'updatedAt': isA<DateTime>(),
    });
    // Nothing on the item says who ticked it.
    expect(stored.fields.values.whereType<String>(), isNot(contains(b.uid)));
    expect((await a.household.listItems(hid)).firstWhere((i) => i.id == 'lapte').ticked, isTrue);
    await a.household.setTicked(hid, 'lapte', false);
    expect((await b.household.listItems(hid)).firstWhere((i) => i.id == 'lapte').ticked, isFalse);

    await b.household.removeListItem(hid, 'paine');
    // Review round 3: gone, not a tombstone that keeps its name readable by every member.
    expect((await a.household.listItems(hid)).map((i) => i.id), isNot(contains('paine')));
    expect(await server('households/$hid/list/paine'), isNull);
    await b.household.removeListItem(hid, 'paine'); // twice is harmless (an outbox replay)
    // Ticking something that was never on the list does not create it.
    await expectLater(b.household.setTicked(hid, 'nope', true), throwsA(isA<HouseholdException>()));

    await b.household.setHidePrices(hid, true);
    expect((await a.household.household(hid)).hidePrices, isTrue);
  });

  test('shared pantry: state changes, and a removed item is deleted (review round 3)', () async {
    if (!await fresh()) return;
    final (a, b, hid) = await twoPeople();
    await a.household.putPantryItem(hid, const SharedPantryItem(id: 'orez', name: 'Orez', category: 'Cereale'));
    await b.household.setPantryState(hid, 'orez', PantryState.low);
    expect((await a.household.pantryItems(hid)).single.state, PantryState.low);
    await a.household.removePantryItem(hid, 'orez');
    expect(await b.household.pantryItems(hid), isEmpty);
    expect(await server('households/$hid/pantry/orez'), isNull);
  });

  test('review round 3: a removed member is told they were removed, until they acknowledge it', () async {
    if (!await fresh()) return;
    final (a, b, hid) = await twoPeople();
    expect(await b.household.currentHousehold(), (id: hid, removed: false));
    await a.household.remove(hid, b.uid);
    expect(await b.household.currentHousehold(), (id: null, removed: true));
    expect(await b.household.currentHouseholdId(), isNull);
    await b.household.acknowledgeRemoval();
    expect(await b.household.currentHousehold(), (id: null, removed: false));
    // Leaving on one's own is not a removal.
    expect(await a.household.currentHousehold(), (id: hid, removed: false));
  });

  test('review round 3: an item switched back to "Only for me" is no longer readable by the other member', () async {
    if (!await fresh()) return;
    final (a, b, hid) = await twoPeople();
    await a.household.putListItem(
      hid,
      const SharedListItem(
        id: 'test-sarcina',
        name: 'Test de sarcina',
        amount: '1 buc',
        category: 'farmacie',
        price: 2599,
      ),
    );
    expect((await b.household.listItems(hid)).map((i) => i.name), contains('Test de sarcina'));
    await a.household.removeListItem(hid, 'test-sarcina');
    final seen = await b.household.listItems(hid);
    expect(seen.map((i) => i.name), isNot(contains('Test de sarcina')));
    expect(seen.map((i) => i.id), isNot(contains('test-sarcina')));
  });

  test('eater cards carry the sharer as consentBy, stamped by the server', () async {
    if (!await fresh()) return;
    final (a, b, hid) = await twoPeople();
    const mia = EaterCardData(id: 'mia', nickname: 'Mia', ageBand: '5-9', allergies: ['peanuts'], avoid: ['onion']);
    await b.household.shareEater(hid, mia);
    expect(await a.household.eaters(hid), [mia]);
    final doc = await server('households/$hid/eaters/mia');
    expect(doc!.fields['consentBy'], b.uid);
    expect(doc.fields['consentAt'], isA<DateTime>());
    await a.household.unshareEater(hid, 'mia');
    expect(await b.household.eaters(hid), isEmpty);
  });

  test('eater card items are cleaned to what the rules accept (review round 2)', () async {
    if (!await fresh()) return;
    final (a, b, hid) = await twoPeople();
    await b.household.shareEater(
      hid,
      EaterCardData(
        id: 'ion',
        nickname: 'Ion',
        ageBand: '10-15',
        allergies: [' peanuts ', 'egg, milk', '', 'E220', 'x' * 80, '1800'],
        avoid: const ['ceapă\ncrudă'],
      ),
    );
    final card = (await a.household.eaters(hid)).single;
    expect(card.allergies, ['peanuts', 'egg  milk', 'E220', 'x' * 60]);
    expect(card.avoid, ['ceapă crudă']);
    // An exact age is refused by the rules.
    await expectLater(
      b.household.shareEater(hid, const EaterCardData(id: 'mia', nickname: 'Mia', ageBand: '7y3m')),
      throwsA(isA<HouseholdException>()),
    );
  });

  test('leaving: no reason, access ends at once, the account forgets the household', () async {
    if (!await fresh()) return;
    final (a, b, hid) = await twoPeople();
    await a.household.putListItem(hid, const SharedListItem(id: 'lapte', name: 'Lapte', category: 'Lactate'));
    final bInvite = await b.household.invite(hid);
    await b.household.leave(hid);
    await expectLater(b.household.listItems(hid), refused);
    await expectLater(b.household.members(hid), refused);
    expect(await b.household.currentHouseholdId(), isNull);
    expect((await server('users/${b.uid}'))!.fields['householdId'], isNull);
    expect([for (final m in await a.household.members(hid)) m.name], ['Ana']);
    // B's own invites went with B.
    expect(await server('invites/${bInvite.code}'), isNull);
    // The household carries on for A.
    expect((await a.household.listItems(hid)).single.name, 'Lapte');
  });

  test(
    'the owner removes a member: a removed marker keeps them out whatever invite they hold, until lifted (F1)',
    () async {
      if (!await fresh()) return;
      final (a, b, hid) = await twoPeople();
      final c = await person('carol@example.org');
      final spare = await b.household.invite(hid); // made by someone who stays
      final forC = await a.household.invite(hid);
      await c.household.join(
        forC.code,
        me: const MemberProfile(name: 'Carol', initials: 'C'),
      );
      final fromC = await c.household.invite(hid);

      // Only the owner removes.
      await expectLater(b.household.remove(hid, c.uid), refused);
      await a.household.remove(hid, c.uid);
      expect([for (final m in await a.household.members(hid)) m.name], ['Ana', 'Bogdan']);
      await expectLater(c.household.listItems(hid), refused);
      expect(await c.household.currentHouseholdId(), isNull);
      // The marker holds the server time and nothing else; only the owner sees it.
      final marker = await server('households/$hid/removed/${c.uid}');
      expect(marker!.fields.keys, ['removedAt']);
      expect(marker.fields['removedAt'], isA<DateTime>());
      expect(await a.household.removedMembers(hid), [c.uid]);
      await expectLater(b.household.removedMembers(hid), refused);
      // C's own invite went; B's stays open for whoever B meant it for, yet does not let C back in.
      expect(await server('invites/${fromC.code}'), isNull);
      expect(await server('invites/${spare.code}'), isNotNull);
      // Told apart from a bad invite (review round 2): "ask for a new one" could never work for C.
      await expectLater(c.household.join(spare.code, me: bogdan), throwsA(refusedWith(HouseholdErrorKind.removed)));
      await expectLater(c.household.lookupInvite(spare.code), throwsA(refusedWith(HouseholdErrorKind.removed)));
      final fresh2 = await a.household.invite(hid);
      await expectLater(c.household.join(fresh2.code, me: bogdan), throwsA(refusedWith(HouseholdErrorKind.removed)));
      // Someone never removed still gets the invite.
      final d = await person('dora@example.org');
      expect((await d.household.lookupInvite(fresh2.code))?.householdId, hid);
      expect(await serverList('households/$hid/members'), hasLength(2));
      // B cannot lift it; the owner can, and then C may join again.
      await expectLater(b.household.liftRemoval(hid, c.uid), refused);
      await a.household.liftRemoval(hid, c.uid);
      expect(
        await c.household.join(
          spare.code,
          me: const MemberProfile(name: 'Carol', initials: 'C'),
        ),
        hid,
      );
    },
  );

  test(
    'a removed person may join another household without tidying first (stale index), and delete the account',
    () async {
      if (!await fresh()) return;
      final (a, b, hid) = await twoPeople();
      final c = await person('carol@example.org');
      final other = await c.household.create(
        name: 'Altă casă',
        me: const MemberProfile(name: 'Carol', initials: 'C'),
      );
      final toOther = await c.household.invite(other);
      await a.household.remove(hid, b.uid);
      // The owner cannot write B's account document: it still names the old household, which no longer binds B.
      expect((await server('users/${b.uid}'))!.fields['householdId'], hid);
      expect(await b.household.join(toOther.code, me: bogdan), other);
      expect((await server('users/${b.uid}'))!.fields['householdId'], other);
      await FirestoreSyncAccount(b.client, uid: b.uid, device: 'b').deleteEverything();
      expect(await server('users/${b.uid}'), isNull);
      expect(await server('households/$other/members/${b.uid}'), isNull);
    },
  );

  test(
    'the rules refuse a second membership written by hand (a modified client), and a member doc alone (F1)',
    () async {
      if (!await fresh()) return;
      final (a, b, hid) = await twoPeople();
      final c = await person('carol@example.org');
      final other = await c.household.create(
        name: 'Altă casă',
        me: const MemberProfile(name: 'Carol', initials: 'C'),
      );
      final toOther = await c.household.invite(other);
      Matcher denied() =>
          throwsA(isA<FirestoreException>().having((e) => e.kind, 'kind', FirestoreErrorKind.permissionDenied));
      final memberDoc = FirestoreWrite.set(
        'households/$other/members/${b.uid}',
        {...bogdan.fields(), 'role': 'adult', 'invite': toOther.code},
        serverTimestamps: const ['joinedAt', 'consentAt'],
      );
      // The member doc alone (the A4 client check skipped): refused.
      await expectLater(b.client.commit([memberDoc]), denied());
      // With the index moved to the other household while still in the first: refused.
      await expectLater(
        b.client.commit([
          memberDoc,
          FirestoreWrite.merge('users/${b.uid}', {'householdId': other}),
        ]),
        denied(),
      );
      // Clearing the index first, or deleting the account document, while still a member: refused.
      await expectLater(
        b.client.commit([
          FirestoreWrite.merge('users/${b.uid}', {'householdId': null}),
        ]),
        denied(),
      );
      await expectLater(b.client.commit([FirestoreWrite.delete('users/${b.uid}')]), denied());
      expect(await serverList('households/$other/members'), hasLength(1));
      expect((await server('users/${b.uid}'))!.fields['householdId'], hid);
      expect(await a.household.members(hid), hasLength(2));
    },
  );

  test('an invite stops working when its maker leaves', () async {
    if (!await fresh()) return;
    final (a, b, hid) = await twoPeople();
    final c = await person('carol@example.org');
    final fromB = await b.household.invite(hid);
    await b.household.leave(hid);
    await expectLater(c.household.join(fromB.code, me: bogdan), throwsA(refusedWith(HouseholdErrorKind.inviteInvalid)));
    expect(await a.household.members(hid), hasLength(1));
  });

  test('the last one out deletes the household with everything under it', () async {
    if (!await fresh()) return;
    final (a, b, hid) = await twoPeople();
    await a.household.putListItem(hid, const SharedListItem(id: 'lapte', name: 'Lapte', category: 'Lactate'));
    await a.household.putPantryItem(hid, const SharedPantryItem(id: 'orez', name: 'Orez', category: 'Cereale'));
    await b.household.shareEater(hid, const EaterCardData(id: 'mia', nickname: 'Mia', ageBand: '5-9'));
    final open = await a.household.invite(hid);
    await a.household.leave(hid); // the owner leaves first; B stays as an equal
    expect(await server('households/$hid'), isNotNull);
    await b.household.leave(hid);
    expect(await server('households/$hid'), isNull);
    for (final c in ['members', 'list', 'pantry', 'eaters', 'plan']) {
      expect(await serverList('households/$hid/$c'), isEmpty, reason: c);
    }
    expect(await server('invites/${open.code}'), isNull);
  });

  test('account deletion of the last member removes the household and its contents', () async {
    if (!await fresh()) return;
    final (a, b, hid) = await twoPeople();
    await a.household.shareEater(hid, const EaterCardData(id: 'mia', nickname: 'Mia', ageBand: '5-9'));
    await a.household.remove(hid, b.uid); // leaves a removed marker behind
    await FirestoreSyncAccount(a.client, uid: a.uid, device: 'a').deleteEverything();
    expect(await server('households/$hid'), isNull);
    for (final c in ['members', 'list', 'pantry', 'eaters', 'plan', 'removed']) {
      expect(await serverList('households/$hid/$c'), isEmpty, reason: c);
    }
    expect(await server('users/${a.uid}'), isNull);
  });

  test('account deletion of a member who stays behind others: their traces leave the household (F1)', () async {
    if (!await fresh()) return;
    final a = await person('ana@example.org');
    final b = await person('bogdan@example.org');
    final c = await person('carol@example.org');
    // First B is in C's household, makes an invite there, and is removed: B can no longer read that household.
    final other = await c.household.create(
      name: 'Altă casă',
      me: const MemberProfile(name: 'Carol', initials: 'C'),
    );
    await b.household.join((await c.household.invite(other)).code, me: bogdan);
    final oldInvite = await b.household.invite(other);
    await c.household.remove(other, b.uid);
    // Then B joins A's household.
    final hid = await a.household.create(name: 'Acasă', me: ana);
    await b.household.join((await a.household.invite(hid)).code, me: bogdan);
    await a.household.shareEater(hid, const EaterCardData(id: 'mia', nickname: 'Mia', ageBand: '5-9'));
    await b.household.shareEater(hid, const EaterCardData(id: 'ion', nickname: 'Ion', ageBand: '10-15'));
    // A shared plan entry naming both members and both cards (no plan screen yet: written as a client would).
    await a.client.commit([
      FirestoreWrite.set('households/$hid/plan/p1', {
        'date': '2026-12-20',
        'slot': 'dinner',
        'dishId': 'ciorba',
        'eaters': [a.uid, b.uid, 'mia', 'ion'],
        'servings': 4,
      }),
    ]);
    final fromB = await b.household.invite(hid);

    var hookSawRecords = false;
    await FirestoreSyncAccount(b.client, uid: b.uid, device: 'b').writeConsent(const SyncConsent(everyday: true));
    await b.client.commit([
      FirestoreWrite.set(
        'users/${b.uid}/records/water',
        {'version': 1, 'savedAt': '', 'data': '{}', 'deleted': false, 'device': 'b'},
        serverTimestamps: const ['serverUpdatedAt'],
      ),
    ]);
    await FirestoreSyncAccount(b.client, uid: b.uid, device: 'b').deleteEverything(
      beforeDelete: () async {
        // The push unsubscribe runs first, while everything (and the id token) is still there.
        hookSawRecords = (await serverList('users/${b.uid}/records')).isNotEmpty;
      },
    );
    expect(hookSawRecords, isTrue);
    expect(await server('users/${b.uid}'), isNull);
    expect(await serverList('users/${b.uid}/records'), isEmpty);
    expect(await server('households/$hid/members/${b.uid}'), isNull);
    expect([for (final e in await a.household.eaters(hid)) e.id], ['mia']);
    expect((await server('households/$hid/plan/p1'))!.fields['eaters'], [a.uid, 'mia']);
    expect(await server('invites/${fromB.code}'), isNull);
    expect(await server('invites/${oldInvite.code}'), isNull);
    expect(await a.household.members(hid), hasLength(1));
  });

  test('removed by the owner: the eater cards the person confirmed and their plan ids go (review round 1)', () async {
    if (!await fresh()) return;
    final (a, b, hid) = await twoPeople();
    await a.household.shareEater(hid, const EaterCardData(id: 'ion', nickname: 'Ion', ageBand: '10-15'));
    await b.household.shareEater(
      hid,
      const EaterCardData(id: 'mia', nickname: 'Mia', ageBand: '5-9', allergies: ['peanuts'], fasting: true),
    );
    await a.client.commit([
      FirestoreWrite.set('households/$hid/plan/p1', {
        'date': '2026-12-20',
        'slot': 'dinner',
        'dishId': 'ciorba',
        'eaters': [a.uid, b.uid, 'mia', 'ion'],
        'servings': 4,
      }),
    ]);
    await a.household.remove(hid, b.uid);
    await FirestoreSyncAccount(b.client, uid: b.uid, device: 'b').deleteEverything();
    final cards = await serverList('households/$hid/eaters');
    expect([for (final d in cards) d.id], ['ion']);
    expect(cards.where((d) => d.fields['consentBy'] == b.uid), isEmpty);
    expect((await server('households/$hid/plan/p1'))!.fields['eaters'], [a.uid, 'ion']);
  });

  test('account deletion: a failing push unsubscribe stops it before anything is deleted', () async {
    if (!await fresh()) return;
    final (_, b, hid) = await twoPeople();
    await expectLater(
      FirestoreSyncAccount(
        b.client,
        uid: b.uid,
        device: 'b',
      ).deleteEverything(beforeDelete: () async => throw StateError('push Worker unreachable')),
      throwsStateError,
    );
    expect(await server('users/${b.uid}'), isNotNull);
    expect(await server('households/$hid/members/${b.uid}'), isNotNull);
  });
}

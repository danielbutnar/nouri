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
    await b.household.updateMe(hid, const MemberProfile(name: 'Bogdan', initials: 'B', labels: ['Fasting days']));
    expect((await a.household.members(hid)).last.labels, ['Fasting days']);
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
    await aAccount.writeConsent(const SyncConsent(everyday: true, health: true));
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
    final paine = (await a.household.listItems(hid)).firstWhere((i) => i.id == 'paine');
    expect(paine.deleted, isTrue);
    // Ticking something that was never on the list does not create it.
    await expectLater(b.household.setTicked(hid, 'nope', true), throwsA(isA<HouseholdException>()));

    await b.household.setHidePrices(hid, true);
    expect((await a.household.household(hid)).hidePrices, isTrue);
  });

  test('shared pantry: state changes and tombstones', () async {
    if (!await fresh()) return;
    final (a, b, hid) = await twoPeople();
    await a.household.putPantryItem(hid, const SharedPantryItem(id: 'orez', name: 'Orez', category: 'Cereale'));
    await b.household.setPantryState(hid, 'orez', PantryState.low);
    expect((await a.household.pantryItems(hid)).single.state, PantryState.low);
    await a.household.removePantryItem(hid, 'orez');
    expect((await b.household.pantryItems(hid)).single.deleted, isTrue);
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

  test('the owner removes a member: open invites are revoked and the old code no longer works', () async {
    if (!await fresh()) return;
    final (a, b, hid) = await twoPeople();
    final c = await person('carol@example.org');
    final spare = await b.household.invite(hid); // made by someone who stays
    final forC = await a.household.invite(hid);
    await c.household.join(
      forC.code,
      me: const MemberProfile(name: 'Carol', initials: 'C'),
    );

    // Only the owner removes.
    await expectLater(b.household.remove(hid, c.uid), refused);
    await a.household.remove(hid, c.uid);
    expect([for (final m in await a.household.members(hid)) m.name], ['Ana', 'Bogdan']);
    await expectLater(c.household.listItems(hid), refused);
    expect(await c.household.currentHouseholdId(), isNull);
    expect(await server('invites/${spare.code}'), isNull);
    expect(await a.household.invites(hid), isEmpty);
    await expectLater(c.household.join(spare.code, me: bogdan), throwsA(refusedWith(HouseholdErrorKind.inviteInvalid)));
    // C leaving afterwards (e.g. from another device) just tidies their account.
    await c.household.leave(hid);
    // And deleting C's account still works although C can no longer read the household.
    await FirestoreSyncAccount(c.client, uid: c.uid, device: 'c').deleteEverything();
    expect(await server('users/${c.uid}'), isNull);
  });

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
    final a = await person('ana@example.org');
    final hid = await a.household.create(name: 'Acasă', me: ana);
    await a.household.shareEater(hid, const EaterCardData(id: 'mia', nickname: 'Mia', ageBand: '5-9'));
    await FirestoreSyncAccount(a.client, uid: a.uid, device: 'a').deleteEverything();
    expect(await server('households/$hid'), isNull);
    expect(await serverList('households/$hid/eaters'), isEmpty);
    expect(await server('users/${a.uid}'), isNull);
  });
}

import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nouri_sync/nouri_sync.dart';
import 'package:test/test.dart';

void main() {
  group('codes', () {
    test('base32 matches RFC 4648 test vectors (no padding)', () {
      const vectors = {
        '': '',
        'f': 'MY',
        'fo': 'MZXQ',
        'foo': 'MZXW6',
        'foob': 'MZXW6YQ',
        'fooba': 'MZXW6YTB',
        'foobar': 'MZXW6YTBOI',
      };
      for (final MapEntry(:key, :value) in vectors.entries) {
        expect(base32(utf8.encode(key)), value, reason: key);
      }
    });

    test('an invite code is 128 random bits: 26 base32 characters, different each time', () {
      final codes = {for (var i = 0; i < 200; i++) newInviteCode()};
      expect(codes, hasLength(200));
      for (final c in codes) {
        expect(c, matches(RegExp(r'^[A-Z2-7]{26}$')));
      }
      // 16 bytes = 128 bits; the last character carries the remaining 3 bits and 2 zero bits.
      expect(base32(List.filled(16, 0xff)), '${'7' * 25}4');
    });

    test('codes are read back from what people type or paste', () {
      final code = newInviteCode(Random(1));
      expect(normalizeInviteCode(code), code);
      expect(normalizeInviteCode(groupedInviteCode(code).toLowerCase()), code);
      expect(normalizeInviteCode('  ${groupedInviteCode(code)} '), code);
      expect(normalizeInviteCode('https://example.org/nouri/#/join/$code'), code);
      expect(normalizeInviteCode('ABC'), isNull);
      expect(normalizeInviteCode('${code}A'), isNull);
      expect(normalizeInviteCode(code.replaceFirst(RegExp('.'), '1')), isNull);
      expect(groupedInviteCode('ABCDEFGHIJ'), 'ABCD-EFGH-IJ');
    });

    test('links sit under the app address', () {
      final invite = HouseholdInvite(code: 'X' * 26, householdId: 'h', createdBy: 'u', expiresAt: DateTime.utc(2027));
      expect(invite.link('https://example.org/nouri/'), 'https://example.org/nouri/#/join/${'X' * 26}');
      expect(invite.link('https://example.org/nouri'), 'https://example.org/nouri/#/join/${'X' * 26}');
      expect(invite.link('https://example.org/nouri/#/household'), 'https://example.org/nouri/#/join/${'X' * 26}');
    });

    test('household ids are the creator uid and 20 random characters', () {
      expect(newHouseholdId('abc123'), matches(RegExp(r'^abc123_[A-Za-z0-9]{20}$')));
    });

    test('member profiles are clipped to the rules\' limits', () {
      final f = MemberProfile(
        name: 'A' * 50,
        initials: 'ABCD',
        labels: [...householdLabels, ...householdLabels],
      ).fields();
      expect((f['name'] as String).length, 40);
      expect(f['initials'], 'ABC');
      expect(f['labels'] as List, hasLength(12));
    });
  });

  test('account deletion offline while leaving the household reports a network error, not a refusal', () async {
    // users/u names a household; the records list is empty; then the connection drops (review of A4: the caller
    // tells "offline" from "failed" by FirestoreException.kind, which the household wrapper used to hide).
    const root = 'projects/demo-nouri/databases/(default)/documents';
    final fs = FirestoreClient(
      const FirebaseConfig.emulator(),
      idToken: () async => 'tok',
      httpClient: MockClient((r) async {
        if (r.method == 'GET' && r.url.path.endsWith('/users/u')) {
          return http.Response(
            jsonEncode({
              'name': '$root/users/u',
              'fields': encodeFields({'householdId': 'u_h'}),
              'createTime': '2026-12-16T10:00:00Z',
              'updateTime': '2026-12-16T10:00:00Z',
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        if (r.url.path.endsWith('/users/u/records')) {
          return http.Response('{}', 200, headers: {'content-type': 'application/json'});
        }
        throw http.ClientException('offline');
      }),
    );
    await expectLater(
      FirestoreSyncAccount(fs, uid: 'u', device: 'd').deleteEverything(),
      throwsA(isA<FirestoreException>().having((e) => e.kind, 'kind', FirestoreErrorKind.network)),
    );
  });

  group('allow-lists inside list fields (review round 2)', () {
    test('labels: only today\'s options, each once, at most 12', () {
      const p = MemberProfile(name: 'B', initials: 'B', labels: ['Fasting days', 'No fish', 'No fish', 'weight 72kg']);
      expect(p.sharedLabels, ['No fish']);
      expect(p.fields()['labels'], ['No fish']);
      expect(const MemberProfile(name: 'B', initials: 'B', labels: householdLabels).sharedLabels, hasLength(12));
    });
    test('reading a member or a card keeps strings only', () {
      final m = HouseholdMember.fromFields('b', {
        'name': 'B',
        'labels': [
          {'kcal': 520},
          1800,
          'No fish',
        ],
      });
      expect(m.labels, ['No fish']);
      final c = EaterCardData.fromFields('k', {
        'nickname': 'Mia',
        'ageBand': '5-9',
        'allergies': [
          {'weightKg': 72.5},
          'peanuts',
        ],
        'avoid': [250, 'onion'],
      });
      expect(c.allergies, ['peanuts']);
      expect(c.avoid, ['onion']);
    });
    test('eater items: cleaned, bounded, never a bare number', () {
      expect(eaterItems([' peanuts ', 'egg, milk', '', 'E220', '2 eggs', '1800', '-3', '72.5', '1.0E21', 'x' * 80]), [
        'peanuts',
        'egg  milk',
        'E220',
        '2 eggs',
        'x' * 60,
      ]);
      expect(eaterItems(List.generate(40, (i) => 'item $i')), hasLength(30));
    });
  });

  group('MemoryHouseholdServer follows the rules', () {
    late MemoryHouseholdServer server;
    late HouseholdService a, b, c;
    setUp(() {
      server = MemoryHouseholdServer();
      a = server.as('a');
      b = server.as('b');
      c = server.as('c');
    });
    const me = MemberProfile(name: 'X', initials: 'X');

    test('join, list, tick, leave', () async {
      final hid = await a.create(name: 'Home', me: me);
      await expectLater(b.listItems(hid), throwsA(isA<HouseholdException>()));
      final invite = await a.invite(hid);
      expect(await b.join(invite.code, me: me), hid);
      await a.putListItem(hid, const SharedListItem(id: 'x', name: 'X', category: 'Y'));
      await b.setTicked(hid, 'x', true);
      expect((await a.listItems(hid)).single.ticked, isTrue);
      await b.leave(hid);
      expect(await b.currentHouseholdId(), isNull);
      await expectLater(b.listItems(hid), throwsA(isA<HouseholdException>()));
    });

    test('expired invites and invites of someone who left do not work', () async {
      var now = DateTime.utc(2026, 12, 1);
      server.now = () => now;
      final hid = await a.create(name: 'Home', me: me);
      final invite = await a.invite(hid);
      now = now.add(const Duration(days: 8));
      await expectLater(b.join(invite.code, me: me), throwsA(isA<HouseholdException>()));
      final fresh = await a.invite(hid);
      await b.join(fresh.code, me: me);
      final fromB = await b.invite(hid);
      await b.leave(hid);
      await expectLater(c.join(fromB.code, me: me), throwsA(isA<HouseholdException>()));
    });

    test('only the owner removes; the removed person cannot rejoin until the owner lifts it (F1)', () async {
      final hid = await a.create(name: 'Home', me: me);
      await b.join((await a.invite(hid)).code, me: me);
      await c.join((await a.invite(hid)).code, me: me);
      final open = await a.invite(hid);
      await c.invite(hid);
      await expectLater(b.remove(hid, 'c'), throwsA(isA<HouseholdException>()));
      await a.remove(hid, 'c');
      // The invites c made are gone; the owner's stay open for the people they were meant for.
      expect(server.invites.values.map((i) => i.createdBy), everyElement('a'));
      expect(server.invites, contains(open.code));
      expect(await c.currentHouseholdId(), isNull);
      expect(server.removedFrom(hid), {'c'});
      await expectLater(
        c.join(open.code, me: me),
        throwsA(isA<HouseholdException>().having((e) => e.kind, 'kind', HouseholdErrorKind.removed)),
      );
      await expectLater(b.removedMembers(hid), throwsA(isA<HouseholdException>()), reason: 'owner only');
      await expectLater(b.liftRemoval(hid, 'c'), throwsA(isA<HouseholdException>()), reason: 'owner only');
      expect(await a.removedMembers(hid), ['c']);
      await a.liftRemoval(hid, 'c');
      expect(await c.join(open.code, me: me), hid);
    });

    test('leaving takes the eater cards the leaver confirmed and their id in the plan with them (F1)', () async {
      final hid = await a.create(name: 'Home', me: me);
      await b.join((await a.invite(hid)).code, me: me);
      await a.shareEater(hid, const EaterCardData(id: 'kidA', nickname: 'Mia', ageBand: '5-9'));
      await b.shareEater(hid, const EaterCardData(id: 'kidB', nickname: 'Ion', ageBand: '10-15'));
      server.putPlanEntry(hid, 'p1', ['a', 'b', 'kidA', 'kidB']);
      await b.leave(hid);
      expect(server.eatersOf(hid).keys, ['kidA']);
      expect(server.planOf(hid)['p1'], ['a', 'kidA']);
    });

    test('removal by the owner takes the removed person\'s eater cards and plan ids too (review round 1)', () async {
      final hid = await a.create(name: 'Home', me: me);
      await b.join((await a.invite(hid)).code, me: me);
      await a.shareEater(hid, const EaterCardData(id: 'kidA', nickname: 'Mia', ageBand: '5-9'));
      await b.shareEater(hid, const EaterCardData(id: 'kidB', nickname: 'Ion', ageBand: '10-15'));
      server.putPlanEntry(hid, 'p1', ['a', 'b', 'kidA', 'kidB']);
      await a.remove(hid, 'b');
      expect(server.eatersOf(hid).keys, ['kidA']);
      expect(server.planOf(hid)['p1'], ['a', 'kidA']);
    });

    test('revokeMyInvites deletes every invite the person made, in any household', () async {
      final first = await a.create(name: 'Home', me: me);
      await b.join((await a.invite(first)).code, me: me);
      await b.invite(first);
      await a.remove(first, 'b');
      final other = await c.create(name: 'Other', me: me);
      await b.join((await c.invite(other)).code, me: me);
      await b.invite(other);
      await b.revokeMyInvites();
      expect(server.invites.values.where((i) => i.createdBy == 'b'), isEmpty);
    });

    test('one household per person: no second create or join while in one (review of A4)', () async {
      Matcher kind(HouseholdErrorKind k) => throwsA(isA<HouseholdException>().having((e) => e.kind, 'kind', k));
      final first = await a.create(name: 'Home', me: me);
      final other = await b.create(name: 'Other', me: me);
      await expectLater(a.create(name: 'Second', me: me), kind(HouseholdErrorKind.inOtherHousehold));
      await expectLater(a.join((await b.invite(other)).code, me: me), kind(HouseholdErrorKind.inOtherHousehold));
      expect(await a.currentHouseholdId(), first);
      expect(server.householdIds, unorderedEquals([first, other]));
      expect((await b.members(other)).map((m) => m.uid), ['b']);
      // After leaving, joining works.
      await a.leave(first);
      expect(await a.join((await b.invite(other)).code, me: me), other);
    });
  });
}

// The content of "Export my data" (0003 part 6): every nouri.* record, as
// readable, versioned JSON.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/ai/ai_settings.dart';
import 'package:nouri/features/chat_me/export/data_export.dart';
import 'package:nouri/features/today_log/water_state.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../support/seed.dart';

void main() {
  group('buildExport', () {
    test('holds every stored record under its nouri.* key, as stored', () {
      final store = demoStore();
      final export = buildExport(store, demoNow);
      final records = export['records']! as Map<String, Object?>;
      expect(records.keys, [for (final key in store.keys.toList()..sort()) 'nouri.$key']);
      for (final key in store.keys) {
        expect(records['nouri.$key'], jsonDecode(store.documents[key]!), reason: key);
      }
      expect(export['recordCount'], store.keys.length);
    });

    test('says what it is: format, version, prefix and when', () {
      final export = buildExport(MemoryUserDataRepository(), demoNow);
      expect(export['format'], exportFormat);
      expect(export['formatVersion'], exportFormatVersion);
      expect(export['keyPrefix'], LocalUserDataRepository.prefix);
      expect(export['exportedAt'], demoNow.toIso8601String());
      expect(export['records'], isEmpty);
      expect(export['recordCount'], 0);
      expect(export['about'], contains('nouri.'));
    });

    test('each record keeps its own version and data, so it can be read back', () {
      final store = MemoryUserDataRepository();
      final records = UserRecords(store, clock: () => demoNow);
      records.save(waterRecord, demoWater(demoNow));
      final exported = (buildExport(store, demoNow)['records']! as Map<String, Object?>)['nouri.water']! as Json;
      expect(exported['version'], waterRecord.version);
      expect(exported['savedAt'], demoNow.toIso8601String());
      final restored = MemoryUserDataRepository({'water': jsonEncode(exported)});
      expect(UserRecords(restored).load(waterRecord)?.days, demoWater(demoNow).days);
    });

    test('a document that is not JSON is kept as text, not dropped', () {
      final store = MemoryUserDataRepository({'odd': 'not json {'});
      final records = buildExport(store, demoNow)['records']! as Map<String, Object?>;
      expect(records['nouri.odd'], 'not json {');
    });
  });

  // Review finding: the family code (the password for the family's AI
  // server) was written into the backup file verbatim.
  test('leaves the AI helper\'s family code out of the file, and keeps the rest', () {
    final store = setUpStore();
    final c = ProviderContainer(overrides: testOverrides(store: store, demo: false));
    addTearDown(c.dispose);
    c
        .read(aiSettingsProvider.notifier)
        .connect(endpoint: 'https://x.example.dev', familyCode: 'secret-family-code-123');
    c.read(aiSettingsProvider.notifier).consent();
    expect(store.documents['aiHelper'], contains('secret-family-code-123'));
    final text = jsonEncode(buildExport(store, demoNow));
    expect(text, isNot(contains('secret-family-code-123')));
    final helper = (buildExport(store, demoNow)['records']! as Map<String, Object?>)['nouri.aiHelper']! as Map;
    final data = helper['data'] as Map;
    expect(data['familyCode'], exportSecretPlaceholder);
    expect(data['endpoint'], 'https://x.example.dev');
    expect(data['consentAt'], isNotNull);
    expect(helper['version'], isNotNull);
  });

  test('exportText is indented JSON that reads back to the same export', () {
    final store = demoStore();
    final text = exportText(store, demoNow);
    expect(text, contains('\n  "format": "nouri-export"'));
    expect(jsonDecode(text), buildExport(store, demoNow));
  });

  group('household section (phase 5 spec, "Export")', () {
    late MemoryHouseholdServer server;
    late String hid;
    setUp(() async {
      server = MemoryHouseholdServer();
      hid = await server
          .as('a')
          .create(
            name: 'Acasă',
            me: const MemberProfile(name: 'Ana', initials: 'A', labels: ['No peanuts']),
          );
      final invite = await server.as('a').invite(hid);
      await server
          .as('b')
          .join(
            invite.code,
            me: const MemberProfile(name: 'Bogdan', initials: 'B'),
          );
      await server
          .as('a')
          .putListItem(hid, const SharedListItem(id: 'l1', name: 'Lapte', category: 'Lactate', price: 699));
      await server.as('a').putListItem(hid, const SharedListItem(id: 'l2', name: 'Pâine', category: 'Brutărie'));
      await server.as('a').removeListItem(hid, 'l2');
      await server.as('a').putPantryItem(hid, const SharedPantryItem(id: 'p1', name: 'Orez', category: 'Cămară'));
      await server
          .as('a')
          .shareEater(hid, const EaterCardData(id: 'm', nickname: 'Mia', ageBand: '5-9', allergies: ['peanuts']));
    });

    test('holds the household, members with their chosen labels, eater cards, list and pantry, fresh', () async {
      final section = await householdExport(server.as('b'), demoNow);
      expect(section['about'], householdExportAbout);
      expect(section['readAt'], demoNow.toIso8601String());
      expect(section['inHousehold'], isTrue);
      expect(section['household'], {'name': 'Acasă', 'hidePrices': false, 'createdByYou': false});
      expect(section['members'], [
        {
          'name': 'Ana',
          'initials': 'A',
          'role': 'owner',
          'labels': ['No peanuts'],
          'you': false,
        },
        {'name': 'Bogdan', 'initials': 'B', 'role': 'adult', 'labels': <String>[], 'you': true},
      ]);
      expect(section['eaterCards'], [
        {
          'id': 'm',
          'nickname': 'Mia',
          'ageBand': '5-9',
          'allergies': ['peanuts'],
          'avoid': <String>[],
          'fasting': false,
        },
      ]);
      // Tombstones are left out; nothing says who added or ticked.
      expect(section['list'], [
        {'id': 'l1', 'name': 'Lapte', 'amount': '', 'category': 'Lactate', 'ticked': false, 'price': 699},
      ]);
      expect(section['pantry'], [
        {'id': 'p1', 'name': 'Orez', 'category': 'Cămară', 'state': 'have'},
      ]);
      // Account ids are not written (the household id holds its creator's).
      expect(jsonEncode(section), isNot(contains('"a"')));
      expect(jsonEncode(section), isNot(contains(hid)));
    });

    test('is fresh: a change on the server since shows in the next export', () async {
      await server.as('a').setTicked(hid, 'l1', true);
      final section = await householdExport(server.as('b'), demoNow);
      expect(((section['list']! as List).single as Map)['ticked'], isTrue);
    });

    test('says so when the person is in no household, or it could not be read', () async {
      expect(await householdExport(server.as('c'), demoNow), containsPair('inHousehold', false));
      server.failWith = const HouseholdException(HouseholdErrorKind.offline);
      final failed = await householdExport(server.as('b'), demoNow);
      expect(failed['readFailed'], isTrue);
      expect(failed['problem'], contains('No connection'));
      expect(failed.containsKey('list'), isFalse);
    });

    test('goes into the file next to the records; without it the file has no household key', () async {
      final section = await householdExport(server.as('b'), demoNow);
      final export = buildExport(demoStore(), demoNow, household: section);
      expect(export['household'], section);
      expect(
        jsonDecode(exportText(demoStore(), demoNow, household: section))['household'],
        jsonDecode(jsonEncode(section)),
      );
      expect(buildExport(demoStore(), demoNow).containsKey('household'), isFalse);
    });
  });

  test('the file is named by the day', () {
    expect(exportFileName(DateTime(2026, 12, 16, 23, 59)), 'nouri-export-2026-12-16.json');
    expect(exportFileName(DateTime(2027, 1, 2, 0, 1)), 'nouri-export-2027-01-02.json');
  });
}

// The content of "Export my data" (0003 part 6): every nouri.* record, as
// readable, versioned JSON.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/private_data/private_data.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/ai/ai_settings.dart';
import 'package:nouri/features/chat_me/export/data_export.dart';
import 'package:nouri/features/today_log/water_state.dart';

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

  // Review finding 25: the private packs (collected prices, share-alike
  // recipes) went into a file the person may share, and "never uploaded"
  // was only a comment.
  group('local-only records', () {
    test('privateData is local-only: the key list a synced store must honour (phase 5)', () {
      expect(localOnlyKeys, {'privateData'});
      expect(localOnlyKeys, contains(privateDataRecord.key));
    });

    test('the export holds a reference to the private packs, never their prices or recipes', () {
      final store = MemoryUserDataRepository({
        'privateData': jsonEncode({
          'version': 1,
          'savedAt': '2026-12-16T09:00:00.000',
          'data': {
            'prices': {
              'format': 'nouri-prices/1',
              'source': 'Made-up source',
              'collectedOn': '2026-12-14',
              'area': 'TESTOPOLIS',
              'stores': {
                'lidl': {
                  'milk': [
                    {'product': 'Lapte test 1L', 'bani': 649, 'seenOn': '2026-12-13'},
                  ],
                },
              },
            },
            'recipes': {
              'format': 'nouri-recipes/1',
              'private': true,
              'recipes': [
                {'id': 'made-up-share-alike', 'steps': 'Secret step text'},
              ],
            },
          },
        }),
        'water': '{"version": 1, "data": {}}',
      });
      final text = exportText(store, demoNow);
      expect(text, isNot(contains('Lapte test')));
      expect(text, isNot(contains('649')));
      expect(text, isNot(contains('Secret step text')));
      expect(text, isNot(contains('TESTOPOLIS')));
      final records = buildExport(store, demoNow)['records']! as Map<String, Object?>;
      final reference = records['nouri.privateData']! as Map<String, Object?>;
      expect(reference['localOnly'], isTrue);
      expect(reference['about'], contains('stays on this device'));
      expect(reference['savedAt'], '2026-12-16T09:00:00.000');
      expect(reference['packs'], [
        {'kind': 'prices', 'format': 'nouri-prices/1', 'source': 'Made-up source', 'collectedOn': '2026-12-14'},
        {'kind': 'recipes', 'format': 'nouri-recipes/1', 'recipeCount': 1},
      ]);
      expect(records['nouri.water'], {'version': 1, 'data': <String, Object?>{}});
    });

    test('an unreadable private record still exports only the reference', () {
      final records =
          buildExport(MemoryUserDataRepository({'privateData': 'not json {'}), demoNow)['records']!
              as Map<String, Object?>;
      expect(records['nouri.privateData'], containsPair('localOnly', true));
      expect((records['nouri.privateData']! as Map)['packs'], isEmpty);
    });
  });

  test('exportText is indented JSON that reads back to the same export', () {
    final store = demoStore();
    final text = exportText(store, demoNow);
    expect(text, contains('\n  "format": "nouri-export"'));
    expect(jsonDecode(text), buildExport(store, demoNow));
  });

  test('the file is named by the day', () {
    expect(exportFileName(DateTime(2026, 12, 16, 23, 59)), 'nouri-export-2026-12-16.json');
    expect(exportFileName(DateTime(2027, 1, 2, 0, 1)), 'nouri-export-2027-01-02.json');
  });
}

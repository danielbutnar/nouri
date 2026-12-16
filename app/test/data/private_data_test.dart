// The private-data path (phase 3 done criterion 4): a price pack or a
// private recipe pack loaded from the person's own file, checked by the
// engine, kept on this device; packs bundled from app/assets/private/ in a
// build made at home; and the one row in Me. Every pack here is made up.
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/private_data/private_data.dart';
import 'package:nouri/data/private_data/private_data_row.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/router.dart';

import '../support/pump.dart';
import '../support/seed.dart';

Map<String, Object?> _prices({Map<String, Object?> extra = const {}}) => {
  'format': 'nouri-prices/1',
  'source': 'Monitorul Prețurilor (Consiliul Concurenței)',
  'sourceUrl': 'https://monitorulpreturilor.info/',
  'collectedOn': '2026-12-14',
  'robotsCheckedOn': '2026-12-14',
  'robotsAllowed': true,
  'stores': {
    'lidl': {
      'milk': [
        {'product': 'Lapte 1.5% 1L', 'sizeValue': 1000, 'sizeUnit': 'ml', 'bani': 649, 'seenOn': '2026-12-13'},
      ],
    },
  },
  ...extra,
};

Map<String, Object?> _recipes({bool private = true}) => {
  'format': 'nouri-recipes/1',
  'private': private,
  'notice': 'Credits',
  'recipes': <Object?>[],
};

/// An asset bundle with a manifest listing [files] (path → text).
class _Bundle extends CachingAssetBundle {
  _Bundle(this.files);

  final Map<String, String> files;

  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      final manifest = {
        for (final path in files.keys)
          path: [
            {'asset': path},
          ],
      };
      return const StandardMessageCodec().encodeMessage(manifest)!;
    }
    final text = files[key];
    if (text == null) throw FlutterError('no asset $key');
    return ByteData.sublistView(utf8.encode(text));
  }
}

/// A device store that refuses documents over [maxDocument] characters, as a
/// full browser store does. Like shared_preferences, its in-memory copy is
/// updated before the device write fails.
class _FullStore extends MemoryUserDataRepository {
  _FullStore({required this.maxDocument});

  final int maxDocument;

  @override
  Future<void> write(String key, String document) async {
    documents[key] = document;
    if (document.length > maxDocument) throw StateError('QuotaExceededError');
  }
}

ProviderContainer _container({MemoryUserDataRepository? store, AssetBundle? bundle}) {
  final container = ProviderContainer(
    overrides: [
      ...testOverrides(store: store ?? MemoryUserDataRepository()),
      privateAssetBundleProvider.overrideWithValue(bundle ?? _Bundle(const {})),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('parsePrivatePackText', () {
    final now = DateTime(2026, 12, 16);

    test('reads a price pack and a private recipe pack', () {
      final prices = parsePrivatePackText(jsonEncode(_prices()), loadedAt: now);
      expect(prices.isPrices, isTrue);
      expect(prices.prices!.collectedOn, DateTime.utc(2026, 12, 14));
      expect(describePack(prices), 'Prices · Monitorul Prețurilor · 14 Dec 2026');
      final recipes = parsePrivatePackText(jsonEncode(_recipes()), loadedAt: now);
      expect(recipes.isPrices, isFalse);
      expect(describePack(recipes), 'Private recipes · 0 recipes · loaded 16 Dec 2026');
    });

    final refused = <String, String>{
      'not JSON': 'hello',
      'a JSON list': '[]',
      'another format': jsonEncode({'format': 'nouri-export'}),
      'the public recipe file': jsonEncode(_recipes(private: false)),
      'a dry-run fixture pack': jsonEncode(_prices(extra: {'fixture': true})),
      'a pack without the robots record': jsonEncode(_prices(extra: {'robotsAllowed': false})),
      'a pack from an unknown chain': jsonEncode(
        _prices(
          extra: {
            'stores': {'cora': {}},
          },
        ),
      ),
    };
    for (final MapEntry(key: why, value: text) in refused.entries) {
      test('refuses $why with a sentence', () {
        expect(
          () => parsePrivatePackText(text, loadedAt: now),
          throwsA(isA<FormatException>().having((e) => e.message, 'message', isNotEmpty)),
        );
      });
    }

    test('refuses a file too big to keep on the phone', () {
      final big = jsonEncode(_prices(extra: {'pad': 'x' * (maxPrivatePackBytes + 1)}));
      expect(() => parsePrivatePackText(big, loadedAt: now), throwsFormatException);
    });
  });

  group('PrivateDataController', () {
    test('starts empty: no price pack, so no prices anywhere', () {
      final data = _container().read(privateDataProvider);
      expect(data.isEmpty, isTrue);
      expect(data.pricePack, isNull);
    });

    test('a loaded file is kept on the device under privateData and read back', () async {
      final store = MemoryUserDataRepository();
      final c = _container(store: store);
      await c.read(privateDataProvider.notifier).loadFile(jsonEncode(_prices()));
      expect(c.read(privateDataProvider).pricePack!.stores.single.name, 'lidl');
      final saved = jsonDecode(store.documents['privateData']!) as Map<String, Object?>;
      expect(saved['version'], 1);
      expect((saved['data']! as Map)['prices'], isA<Map<String, Object?>>());

      final again = _container(store: store);
      expect(again.read(privateDataProvider).prices!.origin, PackOrigin.device);
      await again.read(privateDataProvider.notifier).loadFile(jsonEncode(_recipes()));
      expect(again.read(privateDataProvider).recipePack, isNotNull);
      expect(again.read(privateDataProvider).pricePack, isNotNull, reason: 'one kind does not replace the other');

      await again.read(privateDataProvider.notifier).remove(prices: true);
      expect(again.read(privateDataProvider).pricePack, isNull);
      expect(again.read(privateDataProvider).recipePack, isNotNull);
    });

    test('a refused file changes nothing', () async {
      final store = MemoryUserDataRepository();
      final c = _container(store: store);
      await expectLater(c.read(privateDataProvider.notifier).loadFile('{}'), throwsFormatException);
      expect(store.documents, isEmpty);
    });

    test('a full device store: a sentence, and the screen never shows a pack that is not kept', () async {
      final store = _FullStore(maxDocument: 400);
      final c = _container(store: store);
      await c.read(privateDataProvider.notifier).loadFile(jsonEncode(_recipes()));
      expect(c.read(privateDataProvider).recipePack, isNotNull);
      await expectLater(
        c.read(privateDataProvider.notifier).loadFile(jsonEncode(_prices())),
        throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('could not be kept'))),
      );
      expect(c.read(privateDataProvider).pricePack, isNull);
      expect(c.read(privateDataProvider).recipePack, isNotNull, reason: 'what was kept before stays');
      expect(_container(store: store).read(privateDataProvider).pricePack, isNull);
    });

    test('"Delete all my data" removes the packs with everything else', () async {
      final store = MemoryUserDataRepository();
      final c = _container(store: store);
      await c.read(privateDataProvider.notifier).loadFile(jsonEncode(_prices()));
      await c.read(userRecordsProvider).deleteAll();
      c.invalidate(userRecordsProvider);
      expect(c.read(privateDataProvider).isEmpty, isTrue);
    });

    test('bundled packs under assets/private/ are used; a loaded file wins; a bad one is skipped', () async {
      final bundle = _Bundle({
        'assets/private/README.md': '# Private data',
        'assets/private/prices.json': jsonEncode(
          _prices(extra: {'collectedOn': '2026-12-15', 'robotsCheckedOn': '2026-12-15'}),
        ),
        'assets/private/broken.json': '{"format": "nouri-prices/1"}',
        'assets/data/recipes.json': jsonEncode(_recipes(private: false)),
      });
      final store = MemoryUserDataRepository();
      final c = _container(store: store, bundle: bundle);
      final bundled = await c.read(bundledPrivatePacksProvider.future);
      expect(bundled, hasLength(1));
      expect(c.read(privateDataProvider).prices!.origin, PackOrigin.bundled);
      expect(c.read(privateDataProvider).pricePack!.collectedOn, DateTime.utc(2026, 12, 15));
      await c.read(privateDataProvider.notifier).loadFile(jsonEncode(_prices()));
      expect(c.read(privateDataProvider).prices!.origin, PackOrigin.device);
      expect(c.read(privateDataProvider).pricePack!.collectedOn, DateTime.utc(2026, 12, 14));
    });

    test('the real build bundles no private pack (only the README is in assets/private/)', () async {
      final c = ProviderContainer(overrides: testOverrides(store: MemoryUserDataRepository()));
      addTearDown(c.dispose);
      expect(await c.read(bundledPrivatePacksProvider.future), isEmpty);
    });
  });

  group('Me › Private data', () {
    Future<ProviderContainer> openMe(WidgetTester tester, List<Override> overrides) async {
      tester.view
        ..physicalSize = phone
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final container = ProviderContainer(
        overrides: [
          ...testOverrides(store: demoStore()),
          privateAssetBundleProvider.overrideWithValue(_Bundle(const {})),
          ...overrides,
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const NouriApp(initialLocation: Routes.me),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Private data'), 200, scrollable: find.byType(Scrollable).first);
      return container;
    }

    testWidgets('one row; loading a price file shows its source and date', (tester) async {
      await openMe(tester, [
        privateFilePickerProvider.overrideWithValue(() async => (name: '2026-12-14.json', text: jsonEncode(_prices()))),
      ]);
      expect(find.text('Private data'), findsOneWidget);
      expect(find.text('None loaded · no prices are shown without one'), findsOneWidget);
      await tester.tap(find.text('Private data'));
      await tester.pumpAndSettle();
      expect(find.text('Kept on this phone only; never in the public app'), findsOneWidget);
      await tester.tap(find.text('Load private data file'));
      await tester.pumpAndSettle();
      expect(
        find.text('Loaded 2026-12-14.json: Prices · Monitorul Prețurilor · 14 Dec 2026. It stays on this phone.'),
        findsOneWidget,
      );
      expect(find.text('Remove'), findsOneWidget);
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(find.text('Remove'), findsNothing);
      Navigator.of(tester.element(find.text('Load private data file'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('None loaded · no prices are shown without one'), findsOneWidget);
    });

    testWidgets('the row shows the loaded pack', (tester) async {
      await openMe(tester, [
        privateFilePickerProvider.overrideWithValue(() async => (name: 'p.json', text: jsonEncode(_prices()))),
      ]);
      await tester.tap(find.text('Private data'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Load private data file'));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text('Load private data file'))).pop();
      await tester.pumpAndSettle();
      expect(find.text('Prices · Monitorul Prețurilor · 14 Dec 2026'), findsOneWidget);
    });

    testWidgets('a wrong file is refused with a sentence and nothing is stored', (tester) async {
      final c = await openMe(tester, [
        privateFilePickerProvider.overrideWithValue(
          () async => (name: 'dry-run.json', text: jsonEncode(_prices(extra: {'fixture': true}))),
        ),
      ]);
      await tester.tap(find.text('Private data'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Load private data file'));
      await tester.pumpAndSettle();
      expect(find.text('This is a dry-run pack made from test fixtures, not real prices'), findsOneWidget);
      expect(c.read(privateDataProvider).isEmpty, isTrue);
    });

    testWidgets('where there is no file chooser, it says so plainly', (tester) async {
      await openMe(tester, [privateFilePickerProvider.overrideWithValue(null)]);
      await tester.tap(find.text('Private data'));
      await tester.pumpAndSettle();
      expect(find.text('Load private data file'), findsNothing);
      expect(find.text('Loading a file is not available on this platform yet. Use the web app.'), findsOneWidget);
    });
  });
}

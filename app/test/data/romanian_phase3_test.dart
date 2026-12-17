// The phase-3 screens in Romanian (docs/directions.md 2026-12-15: both
// languages from day one; phase 3, slice "Romanian copy"): with the language
// set to Romanian, the food view, the recipe's Per serving and Source
// sections, the Shop notes and totals, Today's main-meal card, the loading
// and error screens and the Private data sheet show no English words of the
// app's own. Data the app shows as written (the CIQUAL and USDA citations,
// CIQUAL's English and French food names, the recipe source's credit, note
// and changes, a price source's name) is taken out before the check.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/common/format.dart';
import 'package:nouri/data/catalog.dart';
import 'package:nouri/data/private_data/private_data.dart';
import 'package:nouri/data/private_data/private_data_row.dart';
import 'package:nouri/data/repository.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/chat_me/widgets/sheets.dart';
import 'package:nouri/features/plan_recipe/food_detail_state.dart';
import 'package:nouri/features/plan_recipe/plan_state.dart';
import 'package:nouri/features/plan_recipe/widgets/recipe_source.dart';
import 'package:nouri/features/plan_recipe/widgets/recipe_tags.dart';
import 'package:nouri/features/shop/shop_copy.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/features/shop/widgets/totals_bar.dart';
import 'package:nouri/router.dart';
import 'package:nouri/shell/data_loading.dart';

import '../support/seed.dart';

const _sarma = 'sarma-sour-cabbage-rolls';
const _onion = 20034;

/// Words of the app's own English copy. None of them is a Romanian word
/// (so "plan", "total", "file", "store", "are", "data" and "private" are left out).
final _english = RegExp(
  r'\b(the|and|of|your|you|is|not|no|from|per|with|this|to|on|at|yet|price|prices|food|recipe|recipes|'
  r'serving|value|known|loaded|pack|packs|phone|tap|use|free|evening|day|lunch|dinner|tonight|today|pick|'
  r'open|source|sources|licence|changed|checked|cooked|nothing|buy|estimate|estimated|left|items?|none|'
  r'load|remove|getting|ready|could|read|traces|below|nutrients|cancel|save|ingredients|method|'
  r'start|cooking|computed|bands?|aged|cured|fermented|nobody|amounts?|typical|sizes?|summed|whole)\b',
  caseSensitive: false,
);

/// Every text the widgets under [scope] show.
List<String> _texts(WidgetTester tester, [Finder? scope]) {
  final finder = scope == null
      ? find.byWidgetPredicate((w) => w is Text || w is RichText)
      : find.descendant(of: scope, matching: find.byWidgetPredicate((w) => w is Text || w is RichText));
  return [
    for (final w in tester.widgetList(finder))
      switch (w) {
        Text(:final data?) => data,
        Text(:final textSpan?) => textSpan.toPlainText(),
        RichText(:final text) => text.toPlainText(),
        _ => '',
      },
  ];
}

/// The English words left in [texts] once the [data] the app shows as
/// written is taken out.
List<String> _englishLeft(Iterable<String> texts, {Iterable<String> data = const []}) => [
  for (var text in texts)
    if ((text = data.fold(text, (t, d) => d.isEmpty ? t : t.replaceAll(d, ''))) case final rest
        when _english.hasMatch(rest))
      '"$rest" (${_english.allMatches(rest).map((m) => m[0]).join(', ')})',
];

MemoryUserDataRepository _romanian({PlanMeals meals = const PlanMeals(), void Function(UserRecords)? more}) =>
    storeWith((records) {
      unawaited(records.save(settingsRecord, demoSettings().copyWith(language: Language.romanian)));
      unawaited(records.save(planMealsRecord, meals));
      more?.call(records);
    });

/// A tall surface, so every row of a list is built and can be read.
Future<ProviderContainer> _pump(
  WidgetTester tester,
  String location,
  UserDataRepository store, {
  List<Override> extra = const [],
  Size size = const Size(390, 6000),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...testOverrides(store: store, demo: false),
        ...extra,
      ],
      child: NouriApp(initialLocation: location),
    ),
  );
  await _settle(tester);
  return ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// A made-up price pack (never collected data) for [stores] lines.
Map<String, Object?> _pack(Map<String, Object?> lines, {String collectedOn = '2026-12-14'}) => {
  'format': 'nouri-prices/1',
  'source': 'Monitorul Prețurilor (Consiliul Concurenței)',
  'sourceUrl': 'https://monitorulpreturilor.info/',
  'collectedOn': collectedOn,
  'robotsCheckedOn': collectedOn,
  'robotsAllowed': true,
  'stores': {'lidl': lines},
};

class _SlowBundle extends CachingAssetBundle {
  _SlowBundle({this.fail = false});

  final bool fail;

  @override
  Future<ByteData> load(String key) =>
      fail ? Future.error(FlutterError('Unable to load asset: $key')) : Completer<ByteData>().future;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('copy', () {
    test('the check finds English and lets Romanian through', () {
      expect(_englishLeft(['Estimated total']), isNotEmpty);
      expect(_englishLeft(['Total estimat', 'Prețuri din 14 decembrie', 'Rețetele cer un praf']), isEmpty);
    });

    test('Romanian dates, counts and lei', () {
      expect(formatFullDate(DateTime(2026, 12, 14), romanian: true), '14 decembrie 2026');
      expect(formatDayMonthRo(DateTime(2026, 3, 1)), '1 martie');
      expect(romanianCount(3, 'zile'), '3 zile');
      expect(romanianCount(19, 'zile'), '19 zile');
      expect(romanianCount(20, 'zile'), '20 de zile');
      expect(romanianCount(101, 'zile'), '101 zile');
      expect(romanianCount(200, 'zile'), '200 de zile');
      expect(itemCountRo(1), '1 produs');
      expect(itemCountRo(25), '25 de produse');
      expect(formatAmountRo(const Amount.grams(0.6)), 'un praf');
      expect(formatAmountRo(const Amount.grams(1500)), '1,5 kg');
    });

    test('the engine\'s pack labels in Romanian; a product read at a shop stays as it is', () {
      expect(packLabelRo('net 1 kg (typical size)'), 'plasă de 1 kg (mărime obișnuită)');
      expect(packLabelRo('Ceapă galbenă (loose, per piece ≈ 110 g)'), 'Ceapă galbenă (vrac, la bucată ≈ 110 g)');
      expect(packLabelRo('Morcovi (loose, per 100 g)'), 'Morcovi (vrac, câte 100 g)');
      expect(packLabelRo('Lapte 1,5% 1L'), 'Lapte 1,5% 1L');
      // Every typical pack word of the shop classes has a Romanian version.
      final shop = jsonDecode(File('assets/data/shop.json').readAsStringSync()) as Map<String, dynamic>;
      for (final c in shop['classes'] as List) {
        for (final p in (c as Map)['typical_packs'] as List) {
          expect(packWordsRo, contains((p as Map)['label']), reason: '${c['id']}');
        }
      }
    });

    test('the food view\'s nutrients and sources in Romanian', () {
      expect(nutrientNamesRo.keys.toSet(), nutrientNames.keys.toSet());
      for (final id in nutrientNames.keys) {
        expect(_englishLeft([nutrientName(id, romanian: true)]), isEmpty, reason: id);
      }
      const missing = NutrientValue(nutrient: 'iodine_ug', unit: 'ug', kind: NutrientValueKind.missing);
      expect(sourceLabel(missing, overridden: false, romanian: true), 'Necunoscut: niciun tabel nu are o valoare');
      expect(valueLabel(missing, romanian: true), 'Necunoscut');
      expect(sourceLabel(missing, overridden: true, romanian: true), 'Valoarea ta · doar pe acest telefon');
    });

    test('the private data sentences in Romanian; an engine check keeps its detail, said to be English', () {
      for (final message in [
        'This is the public recipe file, not a private pack. Nothing to load.',
        'This is not a Nouri private data file (prices or private recipes).',
        'This file is too big to keep on the phone (over 3 MB).',
        'This file is not JSON, so it is not a Nouri private data file.',
        'This file could not be kept on this phone (its storage may be full). Nothing was changed.',
      ]) {
        final ro = privateErrorText(message, romanian: true);
        expect(_englishLeft([ro]), isEmpty, reason: message);
        expect(privateErrorText(message), message);
      }
      expect(
        privateErrorText('This file could not be read: bad date', romanian: true),
        'Acest fișier nu a putut fi citit (detaliu tehnic, în engleză: bad date).',
      );
      expect(dataLoadingText(failed: false, romanian: true), 'Îți pregătim rețetele');
      expect(_englishLeft([dataLoadingText(failed: true, romanian: true)]), isEmpty);
    });
  });

  group('screens in Romanian', () {
    testWidgets('the food view', (tester) async {
      final app = await _pump(tester, Routes.recipeFood(_sarma, _onion), _romanian());
      final foods = app.read(repositoryProvider).library!.foods;
      final food = foods.food(_onion)!;
      expect(find.text('ALIMENT · LA 100 G PARTE COMESTIBILĂ'), findsOneWidget);
      expect(find.text('Surse'), findsOneWidget);
      final left = _englishLeft(_texts(tester), data: [...foods.sources.values, ?food.nameEn, food.nameFr]);
      expect(left, isEmpty);
      // Typing your own value: the field and the buttons in Romanian.
      await tester.tap(find.byKey(const ValueKey('nutrient-potassium_mg')));
      await tester.pump();
      expect(find.text('Salvează valoarea mea'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('own-potassium_mg')), 'abc');
      await tester.tap(find.text('Salvează valoarea mea'));
      await tester.pump();
      expect(find.textContaining('Scrie un număr de la 0 la 100000 mg la 100 g'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('own-potassium_mg')), '250,5');
      await tester.tap(find.text('Salvează valoarea mea'));
      await _settle(tester);
      expect(find.text('Valoarea ta'), findsOneWidget);
      expect(find.text('250,5 mg'), findsOneWidget);
      expect(_englishLeft(_texts(tester), data: [...foods.sources.values, ?food.nameEn, food.nameFr]), isEmpty);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('the recipe: Per serving and Source, with a loaded price pack', (tester) async {
      final app = await _pump(tester, Routes.recipe(_sarma), _romanian());
      final library = app.read(repositoryProvider).library!;
      final recipe = library.recipes[_sarma]!;
      await app
          .read(privateDataProvider.notifier)
          .loadFile(
            jsonEncode(
              _pack({
                for (final i in recipe.ingredients)
                  if (i.shop != null)
                    i.shop!: [
                      {
                        'product': '${i.shop} 1 kg',
                        'sizeValue': 1000,
                        'sizeUnit': 'g',
                        'bani': 1000,
                        'seenOn': '2026-12-13',
                      },
                    ],
              }),
            ),
          );
      await _settle(tester);
      expect(find.text('Pe porție'), findsOneWidget);
      expect(find.text('Sursă și calitate'), findsOneWidget);
      expect(find.text('Începe să gătești'), findsOneWidget);
      final cost = tester.widget<Text>(find.byKey(const ValueKey('recipe-cost'))).data!;
      expect(cost, contains('≈ 6,13 lei pe porție la Lidl'));
      expect(cost, contains('14 decembrie 2026'));
      final data = [
        ...library.foods.sources.values,
        recipe.source.credit,
        recipe.quality.note,
        ...recipe.source.changes,
        recipe.source.name,
        'Monitorul Prețurilor (Consiliul Concurenței)',
      ];
      expect(_englishLeft(_texts(tester, find.byType(RecipeTagsSection)), data: data), isEmpty);
      expect(_englishLeft(_texts(tester, find.byType(RecipeSourceSection)), data: data), isEmpty);
      // The eyebrow, the quality line and the section headers.
      expect(find.text('REȚETĂ · DIN PLANUL TĂU'), findsOneWidget);
      expect(find.text('Verificată, încă negătită · din ${recipe.source.name}'), findsOneWidget);
      expect(find.text('Ingrediente'), findsOneWidget);
      expect(find.text('Mod de preparare'), findsOneWidget);
      expect(find.text(recipe.subtitle.ro), findsOneWidget);
      expect(find.text(recipe.subtitle.en), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('Plan\'s shopping card', (tester) async {
      await _pump(tester, Routes.plan, _romanian());
      expect(find.textContaining(' · fără prețuri'), findsOneWidget);
      expect(find.textContaining('no prices'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('Plan\'s dish cards and the swap ideas show the recipe\'s Romanian subtitle', (tester) async {
      // Completeness critic (2026-12-17): the engine gave the cards only the
      // English subtitle, although every recipe has subtitle.ro.
      final app = await _pump(tester, Routes.plan, _romanian());
      final library = app.read(repositoryProvider).library!;
      final planned = {
        for (final day in app.read(planProvider))
          for (final meal in day.meals) meal.dishId,
      };
      expect(planned, isNotEmpty);
      // Open the first day with a planned dinner (the plan shows one day).
      final cooking = app.read(planProvider).firstWhere((d) => d.meal(MealSlot.dinner) != null);
      await tester.tap(find.text('${cooking.date.day}').first);
      await _settle(tester);
      final texts = _texts(tester);
      var shown = 0;
      for (final id in planned) {
        final r = library.recipes[id]!;
        if (texts.contains(r.subtitle.ro)) shown++;
        expect(texts, isNot(contains(r.subtitle.en)), reason: '$id: English subtitle on the Romanian Plan');
      }
      expect(shown, greaterThan(0), reason: "the planned dinner's Romanian subtitle is on the card");
      await tester.tap(find.text('Swap').first);
      await _settle(tester);
      final ideas = _texts(tester);
      final romanianLines = library.recipes.values.where((r) => ideas.contains(r.subtitle.ro));
      expect(romanianLines, isNotEmpty, reason: 'swap ideas name their dish in Romanian');
      expect(library.recipes.values.where((r) => ideas.contains(r.subtitle.en)), isEmpty);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('a recipe that left the catalogue', (tester) async {
      await _pump(tester, Routes.recipe('no-such-recipe'), _romanian());
      expect(find.text('Această rețetă nu mai e în Nouri'), findsOneWidget);
      expect(_englishLeft(_texts(tester)), isEmpty);
    });

    testWidgets('Shop without prices: the notes and the totals', (tester) async {
      await _pump(tester, Routes.shop, _romanian());
      expect(find.text('Cumpărături'), findsOneWidget);
      expect(
        find.textContaining('Fără prețuri: pe acest telefon nu e încărcat niciun fișier de prețuri'),
        findsOneWidget,
      );
      expect(find.text('Total estimat'.toUpperCase()), findsOneWidget);
      expect(_englishLeft(_texts(tester)), isEmpty);
    });

    testWidgets('Shop with an old price pack: the stale note, the dated note, the totals, the toast', (tester) async {
      final app = await _pump(tester, Routes.shop, _romanian());
      final library = app.read(repositoryProvider).library!;
      await app
          .read(privateDataProvider.notifier)
          .loadFile(
            jsonEncode(
              _pack(collectedOn: '2026-12-01', {
                for (final id in library.shop.ids)
                  id: [
                    {
                      'product': 'Produs $id 1 kg',
                      'sizeValue': 1000,
                      'sizeUnit': 'g',
                      'bani': 1000,
                      'seenOn': '2026-12-01',
                    },
                  ],
              }),
            ),
          );
      await _settle(tester);
      expect(find.textContaining('Aceste prețuri sunt din 1 decembrie, de acum 15 zile'), findsOneWidget);
      expect(find.textContaining('Prețuri de la Monitorul Prețurilor, culese pe 1 decembrie, la Lidl'), findsOneWidget);
      expect(find.textContaining('Totalul e o estimare, nu ce plătești'), findsOneWidget);
      expect(find.text('Prețuri din 1 decembrie'), findsOneWidget);
      final products = [for (final id in library.shop.ids) 'Produs $id 1 kg'];
      expect(_englishLeft(_texts(tester), data: products), isEmpty);
      expect(_englishLeft(_texts(tester, find.byType(TotalsBar))), isEmpty);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('Today: a free evening, and with the main meal at lunch a free day or the planned lunch', (
      tester,
    ) async {
      await _pump(tester, Routes.today, _romanian(), size: const Size(390, 844));
      // 16 December is a free evening of the real plan.
      expect(find.text('O seară liberă'), findsOneWidget);
      expect(find.text('DISEARĂ · CINĂ'), findsOneWidget);
      expect(find.text('Alege o cină'), findsOneWidget);
      expect(find.text('A free evening'), findsNothing);

      final app = await _pump(
        tester,
        Routes.today,
        _romanian(meals: const PlanMeals(mainAtLunch: true)),
        size: const Size(390, 844),
      );
      final main = app.read(tonightProvider);
      if (main == null) {
        expect(find.text('O zi liberă'), findsOneWidget);
        expect(find.text('AZI · PRÂNZ'), findsOneWidget);
      }
      final library = app.read(repositoryProvider).library!;
      final pick = library.recipes.keys.firstWhere((id) => library.plannerRecipe(id).meals.contains(MealSlot.lunch));
      app.read(planSettingsProvider.notifier).swap(day: 0, slot: MealSlot.lunch, dishId: pick);
      await tester.pump();
      expect(find.text('AZI · PRÂNZ LA ${app.read(tonightProvider)!.time}'), findsOneWidget);
      expect(find.text('Rețetă'), findsOneWidget);
      expect(find.textContaining('TODAY'), findsNothing);
    });

    testWidgets('the loading screen and the error sentence', (tester) async {
      await _pump(
        tester,
        Routes.plan,
        _romanian(),
        extra: [dataAssetBundleProvider.overrideWithValue(_SlowBundle())],
        size: const Size(390, 844),
      );
      expect(find.text('Îți pregătim rețetele'), findsOneWidget);
      expect(_englishLeft(_texts(tester)), isEmpty);
      await _pump(
        tester,
        Routes.plan,
        _romanian(),
        extra: [dataAssetBundleProvider.overrideWithValue(_SlowBundle(fail: true))],
        size: const Size(390, 844),
      );
      expect(find.textContaining('Nouri nu a putut citi rețetele'), findsOneWidget);
      expect(_englishLeft(_texts(tester)), isEmpty);
    });

    // Review finding 8: the failure screen's Romanian buttons opened English
    // sheets, the irreversible delete confirmation among them.
    testWidgets('the failure screen\'s Export and Delete sheets', (tester) async {
      final store = _romanian();
      await _pump(
        tester,
        Routes.plan,
        store,
        extra: [dataAssetBundleProvider.overrideWithValue(_SlowBundle(fail: true))],
        // A small phone: every Romanian label fits.
        size: const Size(320, 640),
      );
      await tester.tap(find.text('Exportă datele mele'));
      await _settle(tester);
      final export = find.byType(ExportSheet);
      expect(export, findsOneWidget);
      expect(find.descendant(of: export, matching: find.text('Exportă datele mele')), findsOneWidget);
      expect(find.descendant(of: export, matching: find.text('Descarcă fișierul')), findsOneWidget);
      expect(find.descendant(of: export, matching: find.text('Copiază totul ca text')), findsOneWidget);
      expect(_englishLeft(_texts(tester, export)), isEmpty);
      await tester.tapAt(const Offset(20, 20));
      await _settle(tester);
      expect(export, findsNothing);

      await tester.tap(find.text('Șterge toate datele mele'));
      await _settle(tester);
      final delete = find.byType(DeleteSheet);
      expect(find.descendant(of: delete, matching: find.text('Ștergi toate datele tale?')), findsOneWidget);
      expect(find.descendant(of: delete, matching: find.text('Păstrează-le')), findsOneWidget);
      expect(_englishLeft(_texts(tester, delete)), isEmpty);
      await tester.tap(find.descendant(of: delete, matching: find.text('Șterge')));
      await _settle(tester);
      expect(store.documents, isEmpty);
      // The toast is chosen before the delete takes the language with it.
      expect(find.text('Am șters. Nu a rămas nimic de-al tău pe acest telefon.'), findsOneWidget);
    });

    test('the Export and Delete words', () {
      final ro = exportSheetWords(count: 3, kb: 2, name: 'nouri-export-2026-12-17.json', romanian: true);
      expect(ro.subtitle, '3 înregistrări pe acest telefon, aproximativ 2 KB.');
      expect(exportSheetWords(count: 1, kb: 1, name: 'f', romanian: true).subtitle, startsWith('1 înregistrare '));
      expect(exportSheetWords(count: 21, kb: 1, name: 'f', romanian: true).subtitle, startsWith('21 de înregistrări'));
      expect(exportSheetWords(count: 0, kb: 0, name: 'f', romanian: true).subtitle, 'Încă nu e nimic salvat.');
      final del = deleteSheetWords(romanian: true);
      expect(
        _englishLeft([
          ro.title,
          ro.subtitle,
          ro.body,
          ro.download,
          ro.copy,
          ro.downloaded,
          ro.downloadFailed,
          ro.copied,
          ro.copyFailed,
          del.title,
          del.body,
          del.keep,
          del.delete,
          del.done,
        ]),
        isEmpty,
      );
      expect(deleteSheetWords().title, 'Delete all my data?');
      expect(exportSheetWords(count: 3, kb: 2, name: 'f').subtitle, '3 records on this phone, about 2 KB.');
    });

    testWidgets('Private data: the row, the sheet, a loaded file and a refused one', (tester) async {
      var file = (name: '2026-12-14.json', text: jsonEncode(_pack(const {})));
      await _pump(
        tester,
        Routes.me,
        _romanian(),
        extra: [privateFilePickerProvider.overrideWithValue(() async => file)],
      );
      expect(find.text('Date private'), findsOneWidget);
      expect(find.text('Niciun fișier încărcat · fără unul nu se arată prețuri'), findsOneWidget);
      await tester.tap(find.text('Date private'));
      await tester.pumpAndSettle();
      final sheet = find.byType(PrivateDataSheet);
      expect(_englishLeft(_texts(tester, sheet)), isEmpty);
      await tester.tap(find.text('Încarcă un fișier de date private'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Am încărcat 2026-12-14.json: Prețuri · Monitorul Prețurilor · 14 decembrie 2026. Rămâne pe acest telefon.',
        ),
        findsOneWidget,
      );
      expect(find.text('Elimină'), findsOneWidget);
      expect(_englishLeft(_texts(tester, sheet)), isEmpty);
      file = (name: 'x.json', text: 'not json');
      await tester.tap(find.text('Încarcă un fișier de date private'));
      await tester.pumpAndSettle();
      expect(find.text('Acest fișier nu e JSON, deci nu e un fișier de date private Nouri.'), findsOneWidget);
      expect(_englishLeft(_texts(tester, sheet)), isEmpty);
    });
  });
}

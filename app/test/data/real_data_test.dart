// The family build on real data (phase 3, done criterion 6): the data files
// load before any screen shows (no flash of demo content), the planner's
// plan from the recipe catalogue is kept from one opening to the next and
// survives ids that left the catalogue, a private recipe pack joins the
// pool on this device, the recipe screen credits its source and licence,
// and the shopping list is summed from the plan with no invented price.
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
import 'package:nouri/data/catalog.dart';
import 'package:nouri/data/demo_dishes.dart';
import 'package:nouri/data/demo_mode.dart';
import 'package:nouri/data/demo_repository.dart';
import 'package:nouri/data/private_data/private_data.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/plan_recipe/plan_screen.dart';
import 'package:nouri/features/plan_recipe/plan_state.dart';
import 'package:nouri/features/shop/shop_state.dart';
import 'package:nouri/router.dart';

import '../support/pump.dart' show phone;
import '../support/seed.dart';

/// The family build's state on [store], as a reload would open it.
ProviderContainer _open(UserDataRepository store) {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => demoNow),
      userDataProvider.overrideWithValue(store),
      demoContentProvider.overrideWithValue(false),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Opens the family build on [location].
Future<void> _pump(
  WidgetTester tester,
  String location, {
  UserDataRepository? store,
  List<Override> extra = const [],
}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...testOverrides(store: store ?? setUpStore(), demo: false),
        ...extra,
      ],
      child: NouriApp(initialLocation: location),
    ),
  );
  // The loading screen's spinner never settles.
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// A bundle whose data files never arrive, or fail.
class _SlowBundle extends CachingAssetBundle {
  _SlowBundle({this.fail = false});

  final bool fail;

  @override
  Future<ByteData> load(String key) =>
      fail ? Future.error(FlutterError('Unable to load asset: $key')) : Completer<ByteData>().future;
}

/// A private recipe pack: copies of public recipes under new ids.
String _privatePack(Map<String, String> ids) {
  final public = jsonDecode(File('assets/data/recipes.json').readAsStringSync()) as Map<String, dynamic>;
  return jsonEncode({
    'format': 'nouri-recipes/1',
    'private': true,
    'notice': 'Made-up credits for a test',
    'recipes': [
      for (final r in public['recipes'] as List)
        if (ids[(r as Map)['id']] case final id?)
          {
            ...r,
            'id': id,
            'source': {...r['source'] as Map, 'licence': 'CC-BY-SA-4.0', 'credit': 'Test Wikibooks, CC BY-SA 4.0'},
          },
    ],
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('plan on real data', () {
    test('the planner plans from the catalogue; the plan is stored and comes back the same', () {
      final store = setUpStore();
      final app = _open(store);
      final library = app.read(repositoryProvider).library!;
      final days = app.read(planProvider);
      expect(days.length, 7);
      final dinners = [for (final d in days) d.meal(MealSlot.dinner)?.dishId];
      expect(dinners.whereType<String>().length, 3, reason: 'three cooking evenings a week (0013 Q3)');
      for (final id in dinners.whereType<String>()) {
        expect(library.recipes, contains(id));
        expect(demoDishes.keys, isNot(contains(id)), reason: 'no demo dish on real data');
      }
      expect((storedJson(store, 'plan')!['data']! as Map)['planned'], isNotNull);
      final again = _open(store).read(planProvider);
      expect([for (final d in again) d.meal(MealSlot.dinner)?.dishId], dinners);
    });

    test('stored ids that left the catalogue are dropped, never a crash', () {
      final store = storeWith(
        (records) => unawaited(
          records.save(planRecord, (
            start: DateTime.utc(2026, 12, 16),
            length: 7,
            swaps: {
              0: {MealSlot.dinner: 'gone-swap'},
            },
            planned: {
              for (var d = 0; d < 7; d++) d: {MealSlot.dinner: 'gone-$d'},
            },
          )),
        ),
      );
      final app = _open(store);
      final library = app.read(repositoryProvider).library!;
      final meals = app.read(planProvider).expand((d) => d.meals).toList();
      expect(meals, isNotEmpty);
      expect(meals.map((m) => m.dishId), everyElement(isIn(library.recipes.keys)));
      expect(app.read(repositoryProvider).dish('gone-swap').name, 'A dish no longer in Nouri');
    });

    test('a swap is kept and the rest of the plan stays', () {
      final app = _open(setUpStore());
      final before = [for (final d in app.read(planProvider)) d.meal(MealSlot.dinner)?.dishId];
      final library = app.read(repositoryProvider).library!;
      final pick = library.recipes.keys.firstWhere(
        (id) => library.recipes[id]!.meals.contains(MealType.dinner) && !before.contains(id),
      );
      app.read(planSettingsProvider.notifier).swap(day: 0, slot: MealSlot.dinner, dishId: pick);
      final after = [for (final d in app.read(planProvider)) d.meal(MealSlot.dinner)?.dishId];
      expect(after[0], pick);
      for (var d = 1; d < 7; d++) {
        if (before[d] != null) expect(after[d], before[d], reason: 'day $d keeps its dinner');
      }
    });

    test('the shopping list is summed from the fixed days, with no price', () {
      final app = _open(setUpStore());
      final cookings = app.read(planProvider).take(fixedDays).expand((d) => d.meals).length;
      final lines = app.read(shoppingLinesProvider);
      expect(lines.isEmpty, cookings == 0);
      for (final line in lines) {
        expect(line.packs.expand((p) => p.prices.values), isEmpty);
      }
      expect(app.read(listPricePackProvider), isNull);
      expect(app.read(shoppingSummaryProvider).hasNoPrices || lines.isEmpty, isTrue);
    });

    test('which meals (0013 Q2): dinner by default; breakfasts and lunch as the main meal only when asked', () {
      expect(const PlanMeals().slots, [MealSlot.dinner]);
      final store = storeWith((records) => unawaited(records.save(planMealsRecord, const PlanMeals(breakfasts: true))));
      final app = _open(store);
      expect(app.read(planMealsProvider).slots, [MealSlot.dinner, MealSlot.breakfast]);
      final library = app.read(repositoryProvider).library!;
      final days = app.read(planProvider);
      final breakfasts = [for (final d in days) ?d.meal(MealSlot.breakfast)?.dishId];
      expect(breakfasts, isNotEmpty, reason: 'breakfast recipes are now planned');
      for (final id in breakfasts) {
        expect(library.plannerRecipe(id).meals, contains(MealSlot.breakfast));
      }
      // Fixed-day breakfasts are shopped too.
      final cooked = {
        for (final c in fixedDayCookings(days.take(fixedDays).toList(), library, const [4])) c.recipe.id,
      };
      expect(cooked.intersection(breakfasts.toSet()), isNotEmpty);

      app.read(planMealsProvider.notifier).set(const PlanMeals(mainAtLunch: true));
      expect((storedJson(store, 'planMeals')!['data']! as Map)['mainAtLunch'], isTrue);
      final lunchDays = app.read(planProvider);
      expect([for (final d in lunchDays) ?d.meal(MealSlot.dinner)], isEmpty, reason: 'the main meal moved to lunch');
      final lunches = [for (final d in lunchDays) ?d.meal(MealSlot.lunch)?.dishId];
      expect(lunches, isNotEmpty);
      for (final id in lunches) {
        expect(library.saltAllows(id), isTrue, reason: 'the main-meal salt limit holds at lunch');
      }
    });

    test('a private recipe pack joins the pool on this device only', () async {
      final store = setUpStore();
      final app = _open(store);
      await app.read(privateDataProvider.notifier).loadFile(_privatePack({'aglio-e-olio': 'private-aglio'}));
      final library = app.read(repositoryProvider).library!;
      expect(library.recipes, contains('private-aglio'));
      expect(library.isPrivate('private-aglio'), isTrue);
      expect(app.read(repositoryProvider).dishes, contains('private-aglio'));
    });
  });

  group('screens on real data', () {
    testWidgets('a loading screen until the data is in, never demo content', (tester) async {
      await _pump(tester, Routes.plan, extra: [dataAssetBundleProvider.overrideWithValue(_SlowBundle())]);
      expect(find.text('Getting your recipes ready'), findsOneWidget);
      expect(find.text('Your plan'), findsNothing);
      for (final dish in demoDishes.values) {
        expect(find.text(dish.name), findsNothing);
      }
    });

    testWidgets('a data file that cannot be read: one plain sentence', (tester) async {
      await _pump(tester, Routes.plan, extra: [dataAssetBundleProvider.overrideWithValue(_SlowBundle(fail: true))]);
      expect(find.textContaining('Nouri could not read its recipes and food data'), findsOneWidget);
    });

    testWidgets('Plan: real dishes, the free evenings and the honest note', (tester) async {
      await _pump(tester, Routes.plan);
      expect(find.textContaining('Three cooking evenings a week from checked recipes'), findsOneWidget);
      expect(find.text('Something easy, leftovers or eating out'), findsWidgets);
      for (final dish in demoDishes.values) {
        expect(find.text(dish.name), findsNothing);
      }
    });

    testWidgets('Plan length sheet: "Add breakfasts" plans a breakfast each day, shown on Plan', (tester) async {
      final store = setUpStore();
      await _pump(tester, Routes.planLength, store: store);
      expect(find.text('Add breakfasts'), findsOneWidget);
      expect(find.text('Main meal at lunch'), findsOneWidget);
      expect(find.textContaining('breakfasts and snacks stay yours'), findsOneWidget);
      await tester.tap(find.text('Add breakfasts'));
      await tester.pump();
      expect(find.textContaining('a breakfast each day'), findsOneWidget);
      await tester.tap(find.text('Apply to plan'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final app = ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
      expect(app.read(planMealsProvider), const PlanMeals(breakfasts: true));
      expect(storedJson(store, 'planMeals'), isNotNull);
      expect(find.textContaining('A breakfast is planned each day'), findsOneWidget);
      final selected = app.read(planProvider)[app.read(planSettingsProvider).selectedDay];
      final breakfast = selected.meal(MealSlot.breakfast);
      expect(breakfast, isNotNull);
      expect(find.text(app.read(repositoryProvider).dish(breakfast!.dishId).name), findsWidgets);
    });

    testWidgets('Plan: medicines are not yet planner rules, and the plan says so to whoever typed one', (tester) async {
      await _pump(tester, Routes.plan);
      expect(find.byKey(const ValueKey('plan-medicines-note')), findsNothing, reason: 'no medicines typed');
      final store = storeWith(
        (records) => unawaited(
          records.save(
            profileRecord,
            demoProfile().copyWith(consent: const Consent(conditionsAndMedicines: true), medicines: const ['warfarin']),
          ),
        ),
      );
      await _pump(tester, Routes.plan, store: store);
      expect(find.text(planMedicinesNote), findsOneWidget);
      expect(planMedicinesNote, contains('does not check recipes against medicines yet'));
    });

    testWidgets('Recipe: credit, licence, the quality note and the CIQUAL citation', (tester) async {
      await _pump(tester, Routes.recipe('aglio-e-olio'));
      expect(find.text('Spaghete cu usturoi și ulei de măsline'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Source and quality'), 300);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.textContaining('Checked, not yet cooked: Nouri checked'), findsOneWidget);
      expect(find.textContaining('From based.cooking'), findsOneWidget);
      expect(find.textContaining('Licence: the Unlicense'), findsOneWidget);
      expect(find.textContaining('Anses. 2025'), findsOneWidget);
    });

    testWidgets('Recipe: an id that left the catalogue says so', (tester) async {
      await _pump(tester, Routes.recipe('no-such-recipe'));
      expect(find.text('This recipe is no longer in Nouri'), findsOneWidget);
    });

    testWidgets('Shop: says plainly that there are no prices, and why', (tester) async {
      await _pump(tester, Routes.shop);
      expect(find.textContaining('No prices: none are loaded on this phone'), findsOneWidget);
      expect(find.textContaining('Example'), findsNothing);
    });

    testWidgets('Shop with a price pack: ≈ estimate, packs from the pack named, an old date shown prominently', (
      tester,
    ) async {
      final store = setUpStore();
      await _pump(tester, Routes.shop, store: store);
      final app = ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
      final lines = app.read(shoppingLinesProvider);
      expect(lines.length, greaterThan(1), reason: 'the seeded plan cooks on days 1 to 3');
      // Every class but the first has a product at Lidl, seen 25 Nov: three
      // weeks before the test's date (16 Dec), so the prices are stale.
      final pack = {
        'format': 'nouri-prices/1',
        'source': 'Monitorul Prețurilor (Consiliul Concurenței)',
        'sourceUrl': 'https://monitorulpreturilor.info/',
        'collectedOn': '2026-11-26',
        'robotsCheckedOn': '2026-11-26',
        'robotsAllowed': true,
        'stores': {
          'lidl': {
            for (final line in lines.skip(1))
              line.id: [
                {
                  'product': 'Test ${line.id} 5 kg',
                  'sizeValue': 5000,
                  'sizeUnit': 'g',
                  'bani': 1000,
                  'seenOn': '2026-11-25',
                },
              ],
          },
        },
      };
      await app.read(privateDataProvider.notifier).loadFile(jsonEncode(pack));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final summary = app.read(shoppingSummaryProvider);
      expect(summary.pricedCount, lines.length - 1);
      expect(summary.priceAgeDays(DateTime.utc(2026, 12, 16)), 21);
      // The list note says which packs were read at a shop (0013 Q10), not
      // "typical sizes" for all of them.
      expect(
        find.textContaining('Packs are the products in your price pack; 1 item has no product there'),
        findsOneWidget,
      );
      expect(find.textContaining('Pack sizes are typical sizes'), findsNothing);
      // An estimate with its date, never "at the till" (0013 Q8).
      expect(find.text('TOTAL AT THE TILL'), findsNothing);
      expect(find.text('ESTIMATE, ${lines.length - 1} OF ${lines.length}'), findsOneWidget);
      expect(find.textContaining('≈ '), findsWidgets);
      expect(find.text('Prices of 25 Nov'), findsOneWidget);
      expect(find.textContaining('not what you pay'), findsOneWidget);
      // Older than 7 days: the date stands out at the top.
      expect(
        find.text(
          'These prices are from 25 Nov, 21 days ago. Shelf prices may have changed since; '
          'a newer price pack can be loaded in Me › Private data.',
        ),
        findsOneWidget,
      );
    });
  });
}

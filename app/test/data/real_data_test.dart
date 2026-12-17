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
import 'package:nouri/design/design.dart' show NouriSheet;
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/food_prefs/food_prefs_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/plan_recipe/plan_screen.dart';
import 'package:nouri/features/plan_recipe/plan_state.dart';
import 'package:nouri/features/shop/shop_state.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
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

    test('main meal at lunch (0013 Q2): Today reads lunch, and its open reason comes from the lunch slot', () {
      // A week of dates: each opens with a new plan starting that day, so
      // both a cooking day and a free day are met.
      final seen = <TonightOpen?>{};
      for (var d = 0; d < 7; d++) {
        final store = storeWith(
          (records) => unawaited(records.save(planMealsRecord, const PlanMeals(mainAtLunch: true))),
        );
        final now = demoNow.add(Duration(days: d));
        final app = ProviderContainer(
          overrides: [
            clockProvider.overrideWithValue(() => now),
            userDataProvider.overrideWithValue(store),
            demoContentProvider.overrideWithValue(false),
          ],
        );
        addTearDown(app.dispose);
        expect(app.read(mainSlotProvider), MealSlot.lunch);
        final today = app.read(planProvider).first;
        final main = app.read(tonightProvider);
        final why = app.read(tonightOpenProvider);
        seen.add(why);
        if (today.meal(MealSlot.lunch) case final lunch?) {
          expect(main?.dishId, lunch.dishId, reason: 'day $d: the planned lunch is today\'s main meal');
          expect(main?.slot, MealSlot.lunch);
          expect(why, isNull);
        } else {
          expect(main, isNull);
          expect(today.free, contains(MealSlot.lunch));
          expect(why, TonightOpen.free, reason: 'day $d: a free lunch is a free day, never "nothing fits"');
        }
      }
      expect(seen, contains(TonightOpen.free), reason: 'a free day was seen');
      // A lunch picked for today (the free day's "Pick a lunch") is today's
      // main meal.
      final store = storeWith(
        (records) => unawaited(records.save(planMealsRecord, const PlanMeals(mainAtLunch: true))),
      );
      final app = _open(store);
      final library = app.read(repositoryProvider).library!;
      final pick = library.recipes.keys.firstWhere((id) => library.plannerRecipe(id).meals.contains(MealSlot.lunch));
      app.read(planSettingsProvider.notifier).swap(day: 0, slot: MealSlot.lunch, dishId: pick);
      expect(app.read(tonightProvider)?.dishId, pick);
      expect(app.read(tonightProvider)?.slot, MealSlot.lunch);
      expect(app.read(tonightOpenProvider), isNull);
    });

    test('"Done cooking" logs the main meal on its own slot', () {
      final store = storeWith(
        (records) => unawaited(records.save(planMealsRecord, const PlanMeals(mainAtLunch: true))),
      );
      final app = _open(store);
      app.read(todayProvider.notifier).logDinnerFromCooking('aglio-e-olio');
      expect(app.read(todayProvider).lunch?.dishId, 'aglio-e-olio');
      expect(app.read(todayProvider).dinner, isNull);
      app.read(planMealsProvider.notifier).set(const PlanMeals());
      app.read(todayProvider.notifier).logDinnerFromCooking('aglio-e-olio');
      expect(app.read(todayProvider).dinner?.dishId, 'aglio-e-olio');
    });

    test('a loaded price pack reaches the planner\'s budget tier (0013 Q14 T5), at the chosen chain', () async {
      final app = _open(setUpStore());
      final library = app.read(repositoryProvider).library!;
      final store = app.read(settingsProvider).store;
      final pack = {
        'format': 'nouri-prices/1',
        'source': 'Walk test pack',
        'sourceUrl': 'https://monitorulpreturilor.info/',
        'collectedOn': '2026-12-14',
        'robotsCheckedOn': '2026-12-14',
        'robotsAllowed': true,
        'stores': {
          store.name: {
            for (final id in library.shop.ids)
              id: [
                {'product': 'Test $id 1 kg', 'sizeValue': 1000, 'sizeUnit': 'g', 'bani': 1000, 'seenOn': '2026-12-13'},
              ],
          },
        },
      };
      await app.read(privateDataProvider.notifier).loadFile(jsonEncode(pack));
      final prices = app.read(privateDataProvider).pricePack!;
      app.read(planSettingsProvider.notifier).apply(length: 7, startOffset: 0);
      final expected = planFromLibrary(
        library,
        start: app.read(planStartProvider),
        length: 7,
        allows: app.read(dishAllowedProvider),
        rules: app.read(dietRulesProvider),
        prices: prices,
        store: store,
      );
      String ids(List<PlanDay> days) => [for (final d in days) d.meal(MealSlot.dinner)?.dishId].join(',');
      expect(ids(app.read(planProvider)), ids(expected.days));
      const tuning = defaultPlannerTuning;
      final budget = 1 + tuning.relaxOrder.length + tuning.tiers.indexWhere((t) => t.id == 'budget');
      expect(expected.result!.objective[budget], isNegative, reason: 'the plan was scored on cost');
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
      // The sheet's own controls (the What-to-plan card on Plan, under the
      // sheet, has the same words).
      Finder inSheet(Finder f) => find.descendant(of: find.byType(NouriSheet), matching: f);
      expect(inSheet(find.text('Plan settings')), findsOneWidget);
      expect(inSheet(find.text('Add breakfasts')), findsOneWidget);
      expect(inSheet(find.text('Add lunch')), findsOneWidget);
      expect(inSheet(find.text('Plan whole days')), findsOneWidget);
      expect(inSheet(find.text('Dinner')), findsOneWidget);
      expect(inSheet(find.text('Lunch')), findsOneWidget);
      expect(inSheet(find.textContaining('breakfasts and snacks stay yours')), findsOneWidget);
      await tester.tap(inSheet(find.text('Add breakfasts')));
      await tester.pump();
      expect(inSheet(find.textContaining('a breakfast each day')), findsOneWidget);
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

    testWidgets('Today with the main meal at lunch: the planned lunch or a free day, never an open dinner', (
      tester,
    ) async {
      final store = storeWith(
        (records) => unawaited(records.save(planMealsRecord, const PlanMeals(mainAtLunch: true))),
      );
      await _pump(tester, Routes.today, store: store);
      final app = ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
      expect(find.textContaining('Dinner is still open'), findsNothing);
      expect(find.textContaining("None of Nouri's dinners"), findsNothing);
      expect(find.textContaining('TONIGHT'), findsNothing);
      expect(find.text('Tonight · dinner'), findsNothing);
      final main = app.read(tonightProvider);
      if (main != null) {
        expect(find.text('TODAY · LUNCH AT ${main.time}'), findsOneWidget);
        expect(find.text(app.read(repositoryProvider).dish(main.dishId).name), findsWidgets);
      } else {
        expect(find.text('A free day'), findsOneWidget);
        expect(find.text('TODAY · LUNCH'), findsOneWidget);
        expect(find.text('Pick a lunch'), findsOneWidget);
      }
      // Once a lunch is picked for today, Today shows it.
      final library = app.read(repositoryProvider).library!;
      final pick = library.recipes.keys.firstWhere((id) => library.plannerRecipe(id).meals.contains(MealSlot.lunch));
      app.read(planSettingsProvider.notifier).swap(day: 0, slot: MealSlot.lunch, dishId: pick);
      await tester.pump();
      expect(find.text('TODAY · LUNCH AT ${app.read(tonightProvider)!.time}'), findsOneWidget);
      expect(find.text(app.read(repositoryProvider).dish(pick).name), findsWidgets);
    });

    testWidgets('Plan with the main meal at lunch: free days, never "free evening" or "tonight"', (tester) async {
      final store = storeWith(
        (records) => unawaited(records.save(planMealsRecord, const PlanMeals(mainAtLunch: true))),
      );
      await _pump(tester, Routes.plan, store: store);
      final app = ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
      expect(find.textContaining('Three cooking days a week, the main meal at lunch, from checked'), findsOneWidget);
      expect(find.textContaining('cooking evenings'), findsNothing);
      final days = app.read(planProvider);
      var freeDays = 0;
      for (var d = 0; d < days.length; d++) {
        app.read(planSettingsProvider.notifier).select(d);
        await tester.pump();
        expect(find.textContaining('free evening'), findsNothing, reason: 'day $d');
        expect(find.textContaining('evening'), findsNothing, reason: 'day $d');
        expect(find.textContaining('tonight'), findsNothing, reason: 'day $d');
        expect(find.textContaining('is still open'), findsNothing, reason: 'day $d');
        if (days[d].free.contains(MealSlot.lunch)) {
          freeDays++;
          expect(find.text('LUNCH · FREE DAY'), findsOneWidget, reason: 'day $d');
          expect(find.textContaining(d == 0 ? 'Want to cook today?' : 'Want to cook that day?'), findsOneWidget);
          expect(find.text('Pick a lunch'), findsOneWidget);
        }
      }
      expect(freeDays, greaterThan(0));
    });

    testWidgets('Plan with breakfasts and no breakfast that fits: the limit note, never "Breakfast is still open"', (
      tester,
    ) async {
      final store = storeWith((records) {
        unawaited(
          records.save(
            profileRecord,
            demoProfile().copyWith(
              eatingPattern: EatingPattern.vegan,
              consent: const Consent(conditionsAndMedicines: true),
              conditions: {Condition.coeliacDisease},
            ),
          ),
        );
        unawaited(records.save(planMealsRecord, const PlanMeals(breakfasts: true)));
      });
      await _pump(tester, Routes.plan, store: store);
      final app = ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
      expect(
        find.text('No breakfast fits your settings yet, so breakfasts stay yours. More recipes are coming.'),
        findsOneWidget,
      );
      for (var d = 0; d < app.read(planProvider).length; d++) {
        app.read(planSettingsProvider.notifier).select(d);
        await tester.pump();
        expect(find.textContaining('Breakfast is still open'), findsNothing, reason: 'day $d');
        expect(find.textContaining('breakfast is still open'), findsNothing, reason: 'day $d');
      }
      // Without breakfasts on, no such note.
      await _pump(tester, Routes.plan);
      expect(find.byKey(const ValueKey('plan-supply-breakfast')), findsNothing);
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

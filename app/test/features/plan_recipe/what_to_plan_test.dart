// What to plan (0013 Q2; Daniel on the live build, 2026-12-17: "It shows only
// dinner"): the What-to-plan card on Plan and Plan settings switch the
// other main meal, breakfasts and whole days on and off; the choice is kept
// on the device (one record per plan, so the household's when there is one);
// Plan, Today and Shop follow the slots that are on; nothing that is off is
// shown, and an empty breakfast is never a gap.
import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Tristate;

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/demo_mode.dart';
import 'package:nouri/data/demo_repository.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/chat_me/widgets/settings_rows.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/plan_recipe/plan_screen.dart';
import 'package:nouri/features/plan_recipe/plan_state.dart';
import 'package:nouri/features/plan_recipe/swap_ideas.dart';
import 'package:nouri/features/plan_recipe/widgets/meal_cards.dart';
import 'package:nouri/features/plan_recipe/widgets/what_to_plan.dart';
import 'package:nouri/features/shop/shop_state.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart' show phone;
import '../../support/seed.dart';

/// The family build's state on [store].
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

/// Opens the family build on [location]; returns its container.
Future<ProviderContainer> _pump(
  WidgetTester tester,
  String location, {
  UserDataRepository? store,
  Size size = phone,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(store: store ?? setUpStore(), demo: false),
      child: NouriApp(initialLocation: location),
    ),
  );
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  return ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
}

/// The screen's own vertical list (not the day strip).
final _vertical = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

MemoryUserDataRepository _with(PlanMeals meals, {Language? language}) => storeWith((records) {
  unawaited(records.save(planMealsRecord, meals));
  if (language != null) unawaited(records.save(settingsRecord, demoSettings().copyWith(language: language)));
});

MealType _typeOf(MealSlot slot) => switch (slot) {
  MealSlot.breakfast => MealType.breakfast,
  MealSlot.lunch => MealType.lunch,
  MealSlot.dinner => MealType.dinner,
  MealSlot.snack => MealType.snack,
};

/// Grams per shopping class of the plan's fixed days, as Shop sums them.
Map<String, double> _grams(ProviderContainer app) {
  final library = app.read(repositoryProvider).library!;
  return gramsByShopClass(
    fixedDayCookingsFor(app.read(planProvider), library, app.read(planEatersProvider)),
    library.shop,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the setting', () {
    test('the slots: main meal first, then the other main meal, then breakfast; whole days is both', () {
      expect(const PlanMeals().slots, [MealSlot.dinner]);
      expect(const PlanMeals(second: true).slots, [MealSlot.dinner, MealSlot.lunch]);
      expect(const PlanMeals(mainAtLunch: true, second: true).slots, [MealSlot.lunch, MealSlot.dinner]);
      expect(const PlanMeals(breakfasts: true).slots, [MealSlot.dinner, MealSlot.breakfast]);
      expect(const PlanMeals().withWholeDays(true).slots, [MealSlot.dinner, MealSlot.lunch, MealSlot.breakfast]);
      expect(const PlanMeals().withWholeDays(true).wholeDays, isTrue);
      expect(const PlanMeals(second: true).wholeDays, isFalse);
      expect(const PlanMeals().withWholeDays(true).withWholeDays(false), const PlanMeals());
    });

    test('a record stored before "second" existed reads as it did', () {
      final store = MemoryUserDataRepository({
        ...setUpStore().documents,
        'planMeals': jsonEncode({
          'version': 1,
          'savedAt': '2026-12-16T09:00:00.000',
          'data': {'breakfasts': true, 'mainAtLunch': false},
        }),
      });
      expect(_open(store).read(planMealsProvider), const PlanMeals(breakfasts: true));
    });

    test('"Add lunch": a lunch every day from lunch recipes, the dinners kept, the choice stored', () {
      final store = setUpStore();
      final app = _open(store);
      final library = app.read(repositoryProvider).library!;
      final dinners = [for (final d in app.read(planProvider)) d.meal(MealSlot.dinner)?.dishId];
      app.read(planMealsProvider.notifier).set(const PlanMeals(second: true));
      expect((storedJson(store, 'planMeals')!['data']! as Map)['second'], isTrue);
      final days = app.read(planProvider);
      expect([for (final d in days) d.meal(MealSlot.dinner)?.dishId], dinners, reason: 'the dinners stay');
      for (final day in days) {
        final lunch = day.meal(MealSlot.lunch);
        expect(lunch, isNotNull, reason: '${day.date}');
        expect(library.recipes[lunch!.dishId]!.meals, contains(MealType.lunch));
        expect(day.meals.where((m) => m.slot == MealSlot.breakfast), isEmpty, reason: 'breakfasts are off');
      }
      // A reload opens the same choice.
      expect(_open(store).read(planMealsProvider), const PlanMeals(second: true));
    });

    // Review of the What-to-plan build (2026-12-17): the planner now keeps
    // the per-meal salt limit at every planned meal, but Swap still offered
    // a breakfast over it (the limit was checked for lunch and dinner only),
    // so a picked idea was silently dropped from the plan.
    test('Swap never offers a breakfast over the per-meal salt limit (the planner would refuse it)', () {
      final app = _open(_with(const PlanMeals(breakfasts: true)));
      final library = app.read(repositoryProvider).library!;
      final date = app.read(planProvider).first.date;
      final eaters = app.read(planEatersProvider);
      // A breakfast and the person's own salt value for one of its foods
      // that put one serving over the per-meal limit (3 g) and still within
      // every eater's daily limit (5 g), so only the per-meal limit acts.
      String? breakfast;
      Map<int, Map<String, double>> overrides = const {};
      search:
      for (final id in catalogSwapPool(library, MealSlot.breakfast, date, eaters: eaters)) {
        for (final line in library.recipes[id]!.ingredients) {
          for (var salt = 0.5; salt <= 40; salt += 0.5) {
            final own = {
              line.food: {'salt_g': salt},
            };
            if (!library.saltAllows(id, overrides: own) &&
                eaters.every((e) => library.eaterAllows(e, id, date, overrides: own))) {
              (breakfast, overrides) = (id, own);
              break search;
            }
          }
        }
      }
      expect(breakfast, isNotNull, reason: 'a breakfast between the per-meal and the daily limit');
      expect(
        catalogSwapPool(library, MealSlot.breakfast, date, eaters: eaters, overrides: overrides),
        isNot(contains(breakfast)),
      );
      // The same filter as the planner: a swap to it is not kept there.
      final plan = planFromLibrary(
        library,
        start: date,
        length: 3,
        swaps: {
          0: {MealSlot.breakfast: breakfast!},
        },
        eaters: eaters,
        overrides: overrides,
        meals: const [MealSlot.dinner, MealSlot.breakfast],
      );
      expect(plan.days.first.meal(MealSlot.breakfast)?.dishId, isNot(breakfast));
    });

    test('whole days: breakfast, lunch and dinner, each from its own recipes; off again removes both', () {
      final app = _open(setUpStore());
      final library = app.read(repositoryProvider).library!;
      app.read(planMealsProvider.notifier).set(const PlanMeals().withWholeDays(true));
      for (final day in app.read(planProvider)) {
        for (final slot in const [MealSlot.lunch, MealSlot.breakfast]) {
          expect(day.meal(slot), isNotNull, reason: '${day.date} $slot');
        }
        for (final meal in day.meals) {
          expect(library.recipes[meal.dishId]!.meals, contains(_typeOf(meal.slot)), reason: meal.dishId);
        }
      }
      app.read(planMealsProvider.notifier).set(const PlanMeals());
      for (final day in app.read(planProvider)) {
        expect([for (final m in day.meals) m.slot], everyElement(MealSlot.dinner));
      }
    });

    test('moving the main meal keeps three cooking days, not every day the other meal was kept', () {
      final app = _open(setUpStore());
      app.read(planMealsProvider.notifier).set(const PlanMeals(second: true));
      expect([for (final d in app.read(planProvider)) ?d.meal(MealSlot.lunch)].length, 7);
      app.read(planMealsProvider.notifier).set(const PlanMeals(second: true, mainAtLunch: true));
      final days = app.read(planProvider);
      expect([for (final d in days) ?d.meal(MealSlot.lunch)].length, defaultCookingSessions, reason: 'main at lunch');
      expect([for (final d in days) ?d.meal(MealSlot.dinner)].length, 7, reason: 'dinner is now the other meal');
      expect(days.where((d) => d.free.contains(MealSlot.lunch)).length, 7 - defaultCookingSessions);
    });

    test('Shop follows the slots: breakfasts add their ingredients, off again takes them away', () {
      final app = _open(setUpStore());
      final off = _grams(app);
      app.read(planMealsProvider.notifier).set(const PlanMeals(breakfasts: true));
      final on = _grams(app);
      final library = app.read(repositoryProvider).library!;
      final breakfasts = [for (final d in app.read(planProvider).take(fixedDays)) ?d.meal(MealSlot.breakfast)?.dishId];
      expect(breakfasts, isNotEmpty);
      for (final id in breakfasts) {
        for (final line in library.recipes[id]!.ingredients) {
          final shop = line.shop;
          if (shop == null || !library.shop.ids.contains(shop)) continue;
          expect(on[shop], greaterThan(off[shop] ?? 0), reason: '$id: $shop');
        }
      }
      expect(app.read(shoppingLinesProvider).length, greaterThanOrEqualTo(1));
      app.read(planMealsProvider.notifier).set(const PlanMeals());
      expect(_grams(app), off);
    });

    test('Today: the other planned meals of the slots that are on, nothing for those that are off', () {
      final app = _open(setUpStore());
      expect(app.read(alsoPlannedTodayProvider), isEmpty);
      app.read(planMealsProvider.notifier).set(const PlanMeals().withWholeDays(true));
      final today = app.read(planProvider).first;
      expect(
        [for (final p in app.read(alsoPlannedTodayProvider)) p.meal],
        // In the order they are eaten (UX review, 2026-12-17).
        [today.meal(MealSlot.breakfast), today.meal(MealSlot.lunch)],
      );
      app.read(planMealsProvider.notifier).set(const PlanMeals(breakfasts: true));
      expect([for (final p in app.read(alsoPlannedTodayProvider)) p.meal.slot], [MealSlot.breakfast]);
    });

    test('a vegan coeliac with whole days: no breakfast fits, said plainly; the lunches still fit', () {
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
        unawaited(records.save(planMealsRecord, const PlanMeals().withWholeDays(true)));
      });
      final app = _open(store);
      final supply = {for (final s in app.read(slotSupplyProvider)) s.slot: s};
      expect(supply[MealSlot.breakfast]?.none, isTrue);
      expect(
        slotSupplyNote(supply[MealSlot.breakfast]!),
        'No breakfast fits your settings yet, so breakfasts stay yours. '
        'More recipes are coming.',
      );
      expect([for (final d in app.read(planProvider)) ?d.meal(MealSlot.breakfast)], isEmpty);
      // Never padded: no lunch or dinner recipe sits in a breakfast slot.
      for (final d in app.read(planProvider)) {
        expect(d.free, isNot(contains(MealSlot.breakfast)));
      }
    });
  });

  group('the card on Plan', () {
    testWidgets('open on the first plan: tapping "Add lunch" plans a lunch, shown on Plan, and keeps the choice', (
      tester,
    ) async {
      final store = setUpStore();
      final app = await _pump(tester, Routes.plan, store: store);
      final card = find.byType(WhatToPlanCard);
      expect(card, findsOneWidget);
      Finder inCard(Finder f) => find.descendant(of: card, matching: f);
      expect(inCard(find.text('WHAT TO PLAN')), findsOneWidget);
      for (final label in ['Dinner', 'Lunch', 'Add lunch', 'Add breakfasts', 'Plan whole days']) {
        expect(inCard(find.text(label)), findsOneWidget, reason: label);
      }
      expect(
        tester.getSemantics(find.bySemanticsLabel('Main meal: Dinner')).flagsCollection.isSelected,
        Tristate.isTrue,
      );
      await tester.tap(inCard(find.text('Add lunch')));
      await _settle(tester);
      expect(app.read(planMealsProvider), const PlanMeals(second: true));
      expect(storedJson(store, 'planMeals'), isNotNull);
      expect(find.textContaining('A lunch is planned each day too, as you asked.'), findsOneWidget);
      final lunch = app.read(planProvider)[app.read(planSettingsProvider).selectedDay].meal(MealSlot.lunch)!;
      await tester.scrollUntilVisible(find.text('LUNCH · ${lunch.time}'), 200, scrollable: _vertical);
      expect(find.text('LUNCH · ${lunch.time}'), findsOneWidget);
      expect(find.text(app.read(repositoryProvider).dish(lunch.dishId).name), findsWidgets);
      // The card stays open while the person is on it; the switch reads on.
      expect(inCard(find.textContaining('and a lunch each day')), findsOneWidget);
    });

    testWidgets('once chosen, the card folds to one line with "Change"', (tester) async {
      await _pump(tester, Routes.plan, store: _with(const PlanMeals(breakfasts: true)));
      final card = find.byType(WhatToPlanCard);
      Finder inCard(Finder f) => find.descendant(of: card, matching: f);
      expect(inCard(find.text('Add lunch')), findsNothing);
      expect(inCard(find.textContaining('and a breakfast each day')), findsOneWidget);
      await tester.tap(inCard(find.text('Change')));
      await tester.pump();
      expect(inCard(find.text('Add lunch')), findsOneWidget);
      await tester.tap(inCard(find.text('Plan whole days')));
      await _settle(tester);
      final app = ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
      expect(app.read(planMealsProvider).wholeDays, isTrue);
      expect(
        inCard(find.text('Nouri plans whole days: breakfast, lunch and dinner. Snacks stay yours.')),
        findsOneWidget,
      );
    });

    testWidgets('main meal at lunch from the card: the switch becomes "Add dinner"', (tester) async {
      final app = await _pump(tester, Routes.plan);
      final card = find.byType(WhatToPlanCard);
      Finder inCard(Finder f) => find.descendant(of: card, matching: f);
      await tester.tap(inCard(find.text('Lunch')));
      await _settle(tester);
      expect(app.read(planMealsProvider), const PlanMeals(mainAtLunch: true));
      expect(inCard(find.text('Add dinner')), findsOneWidget);
      expect(inCard(find.text('Add lunch')), findsNothing);
      expect(find.textContaining('Three cooking days a week, the main meal at lunch'), findsOneWidget);
    });

    testWidgets('in Romanian', (tester) async {
      await _pump(tester, Routes.plan, store: _with(const PlanMeals(), language: Language.romanian));
      final card = find.byType(WhatToPlanCard);
      Finder inCard(Finder f) => find.descendant(of: card, matching: f);
      await tester.tap(inCard(find.text('Schimbă')));
      await tester.pump();
      expect(inCard(find.text('CE PLANIFICĂ NOURI')), findsOneWidget);
      for (final label in ['Cina', 'Prânzul', 'Adaugă prânzul', 'Adaugă micul dejun', 'Planifică zile întregi']) {
        expect(inCard(find.text(label)), findsOneWidget, reason: label);
      }
      for (final label in ['Dinner', 'Add lunch', 'Add breakfasts', 'Plan whole days', 'What to plan']) {
        expect(find.text(label), findsNothing, reason: label);
      }
      await tester.tap(inCard(find.text('Adaugă prânzul')));
      await _settle(tester);
      expect(find.textContaining('În fiecare zi e planificat și un prânz, cum ai cerut.'), findsOneWidget);
    });

    // UX review on a phone (2026-12-17): "Lunch" (the main meal) next to
    // "Add lunch" (a second meal) in one unlabelled row read as the same
    // thing; each group now carries its own visible label.
    testWidgets('the card labels its two groups: "Main meal" and "Also plan"', (tester) async {
      await _pump(tester, Routes.plan);
      final card = find.byType(WhatToPlanCard);
      Finder inCard(Finder f) => find.descendant(of: card, matching: f);
      expect(inCard(find.text('Main meal')), findsOneWidget);
      expect(inCard(find.text('Also plan')), findsOneWidget);
      // Each label sits above its own chips.
      double top(Finder f) => tester.getTopLeft(inCard(f)).dy;
      expect(top(find.text('Main meal')), lessThan(top(find.text('Dinner'))));
      expect(top(find.text('Lunch')), lessThan(top(find.text('Also plan'))));
      expect(top(find.text('Also plan')), lessThan(top(find.text('Add lunch'))));
    });

    testWidgets('the two group labels in Romanian', (tester) async {
      await _pump(tester, Routes.plan, store: _with(const PlanMeals(), language: Language.romanian));
      final card = find.byType(WhatToPlanCard);
      Finder inCard(Finder f) => find.descendant(of: card, matching: f);
      await tester.tap(inCard(find.text('Schimbă')));
      await tester.pump();
      expect(inCard(find.text('Masa principală')), findsOneWidget);
      expect(inCard(find.text('Planifică și')), findsOneWidget);
      expect(find.text('Also plan'), findsNothing);
    });

    testWidgets('no card in the demo (its example week is fixed)', (tester) async {
      tester.view
        ..physicalSize = phone
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: testOverrides(),
          child: const NouriApp(initialLocation: Routes.plan),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(WhatToPlanCard), findsNothing);
    });
  });

  group('the day on Plan', () {
    // UX review on a phone (2026-12-17): with lunch and breakfasts on and a
    // free dinner, the day read lunch (as the large card), breakfast, then
    // the free dinner. The main meal comes first, the others in the order
    // they are eaten, and only the main meal is the large card.
    testWidgets('the main meal first, then breakfast before lunch; the lunch is never the large card', (tester) async {
      final app = await _pump(tester, Routes.plan, store: _with(const PlanMeals().withWholeDays(true)));
      final days = app.read(planProvider);
      for (final index in [0, 1]) {
        final day = days[index];
        app.read(planSettingsProvider.notifier).select(index);
        await _settle(tester);
        final breakfast = find.text('BREAKFAST · ${day.meal(MealSlot.breakfast)!.time}');
        final lunch = find.text('LUNCH · ${day.meal(MealSlot.lunch)!.time}');
        await tester.scrollUntilVisible(breakfast, 200, scrollable: _vertical);
        await tester.scrollUntilVisible(lunch, 200, scrollable: _vertical);
        final dinner = find.textContaining('DINNER · ');
        await tester.dragUntilVisible(dinner, _vertical, const Offset(0, 200));
        expect(tester.getTopLeft(dinner.first).dy, lessThan(tester.getTopLeft(breakfast).dy), reason: 'day $index');
        expect(tester.getTopLeft(breakfast).dy, lessThan(tester.getTopLeft(lunch).dy), reason: 'day $index');
        expect(
          find.ancestor(of: lunch, matching: find.byType(FeaturedMealCard)),
          findsNothing,
          reason: 'day $index',
        );
        await tester.drag(_vertical, const Offset(0, 3000));
        await _settle(tester);
      }
    });

    testWidgets('in Romanian the meal cards name the meal in Romanian ("PRÂNZUL · 13:00")', (tester) async {
      final app = await _pump(
        tester,
        Routes.plan,
        store: _with(const PlanMeals(second: true), language: Language.romanian),
      );
      final day = app.read(planProvider)[app.read(planSettingsProvider).selectedDay];
      final lunch = find.text('PRÂNZUL · ${day.meal(MealSlot.lunch)!.time}');
      await tester.scrollUntilVisible(lunch, 200, scrollable: _vertical);
      expect(lunch, findsOneWidget);
      expect(find.textContaining('LUNCH · '), findsNothing);
    });
  });

  group('Plan settings', () {
    // UX review at 360 x 640 (2026-12-17): with What to plan the sheet was
    // taller than the screen and did not scroll, so "Apply to plan" was out
    // of reach.
    testWidgets('on a small phone the sheet scrolls to "Apply to plan", which applies', (tester) async {
      final app = await _pump(tester, Routes.planLength, size: const Size(360, 640));
      final row = find.byWidgetPredicate(
        (w) => w is SettingsSwitchRow && w.key == const ValueKey('what-to-plan-breakfasts'),
      );
      await tester.ensureVisible(row);
      await tester.pump();
      await tester.tap(row);
      await tester.pump();
      final apply = find.text('Apply to plan');
      await tester.ensureVisible(apply);
      await tester.pump();
      await tester.tap(apply);
      await _settle(tester);
      expect(app.read(planMealsProvider), const PlanMeals(breakfasts: true));
    });
  });

  group('Today', () {
    testWidgets('"Also on today\'s plan" shows the lunch and breakfast switched on, and nothing when off', (
      tester,
    ) async {
      final app = await _pump(tester, Routes.today, store: _with(const PlanMeals().withWholeDays(true)));
      final today = app.read(planProvider).first;
      final repository = app.read(repositoryProvider);
      await tester.scrollUntilVisible(find.text("Also on today's plan"), 200, scrollable: _vertical);
      expect(find.text("Also on today's plan"), findsOneWidget);
      for (final slot in const [MealSlot.lunch, MealSlot.breakfast]) {
        final meal = today.meal(slot)!;
        await tester.scrollUntilVisible(find.byKey(ValueKey('today-planned-${slot.name}')), 200, scrollable: _vertical);
        expect(
          find.descendant(
            of: find.byKey(ValueKey('today-planned-${slot.name}')),
            matching: find.text(repository.dish(meal.dishId).name),
          ),
          findsOneWidget,
        );
      }
    });

    testWidgets('"Also on today\'s plan" lists breakfast before lunch, in the order they are eaten', (tester) async {
      await _pump(tester, Routes.today, store: _with(const PlanMeals().withWholeDays(true)));
      final breakfast = find.byKey(const ValueKey('today-planned-breakfast'));
      final lunch = find.byKey(const ValueKey('today-planned-lunch'));
      await tester.scrollUntilVisible(lunch, 200, scrollable: _vertical);
      expect(tester.getTopLeft(breakfast).dy, lessThan(tester.getTopLeft(lunch).dy));
    });

    testWidgets('dinner only (the default): no "Also on today\'s plan"', (tester) async {
      await _pump(tester, Routes.today);
      expect(find.text("Also on today's plan"), findsNothing);
    });

    testWidgets('in Romanian: "Tot în planul de azi"', (tester) async {
      await _pump(tester, Routes.today, store: _with(const PlanMeals(breakfasts: true), language: Language.romanian));
      await tester.scrollUntilVisible(find.text('Tot în planul de azi'), 200, scrollable: _vertical);
      expect(find.text('Tot în planul de azi'), findsOneWidget);
      expect(find.text("Also on today's plan"), findsNothing);
    });
  });
}

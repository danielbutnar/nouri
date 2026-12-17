// Phase 3 completeness review (2026-12-17): the plan on real data keeps the
// person's eating pattern, their fast days and their conditions (0013 Q14
// hard filters, 0002 #9 Orthodox fasting), from their stored setup answers,
// in the plan and in the swap ideas; pieces are written with their word.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/repository.dart';
import 'package:nouri/data/demo_mode.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/plan_recipe/plan_state.dart';
import 'package:nouri/features/plan_recipe/recipe_format.dart';
import 'package:nouri/features/plan_recipe/swap_ideas.dart';

import '../support/seed.dart';

ProviderContainer _open(UserDataRepository store, {DateTime? now}) {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => now ?? demoNow),
      userDataProvider.overrideWithValue(store),
      demoContentProvider.overrideWithValue(false),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

MemoryUserDataRepository _storeWith(Profile profile) =>
    storeWith((records) => unawaited(records.save(profileRecord, profile)));

void main() {
  test('a vegan is planned no meat, fish, dairy or egg, also in the swap ideas', () {
    final app = _open(_storeWith(demoProfile().copyWith(eatingPattern: EatingPattern.vegan)));
    final library = app.read(repositoryProvider).library!;
    final days = app.read(planProvider);
    final dinners = [for (final d in days) ?d.meal(MealSlot.dinner)?.dishId];
    expect(dinners, isNotEmpty);
    const animal = {FastContent.meat, FastContent.fish, FastContent.dairy, FastContent.egg, FastContent.unknown};
    for (final id in dinners) {
      expect(library.contents(id).intersection(animal), isEmpty, reason: id);
    }
    final ideas = catalogSwapPool(library, MealSlot.dinner, days.first.date, rules: app.read(dietRulesProvider));
    expect(ideas, isNotEmpty);
    for (final id in ideas) {
      expect(library.contents(id).intersection(animal), isEmpty, reason: id);
    }
    // An omnivore's plan on the same day does hold animal foods.
    final omnivore = _open(setUpStore()).read(planProvider);
    final mixed = [for (final d in omnivore) ?d.meal(MealSlot.dinner)?.dishId];
    expect(mixed.any((id) => library.contents(id).intersection(animal).isNotEmpty), isTrue);
  });

  test('an Orthodox faster gets fast-day dishes on fast days (a Friday of the Nativity fast)', () {
    // 18 December 2026 is a Friday of the Nativity fast: strict for a
    // strict faster, oil for a general one.
    for (final fasting in [Fasting.orthodoxStrict, Fasting.orthodoxGeneral]) {
      final app = _open(_storeWith(demoProfile().copyWith(fasting: fasting)), now: DateTime(2026, 12, 14, 9));
      final library = app.read(repositoryProvider).library!;
      final days = app.read(planProvider);
      var fastDinners = 0;
      for (final day in days) {
        final need = fastOn(day.date, fasting);
        final id = day.meal(MealSlot.dinner)?.dishId;
        if (id == null || need == null) continue;
        fastDinners++;
        expect(library.plannerRecipe(id).fast.fits(need), isTrue, reason: '$id on ${isoDate(day.date)}');
      }
      expect(fastDinners, greaterThan(0), reason: 'every day of that week is a fast day');
      final friday = days.indexWhere((d) => d.date == DateTime.utc(2026, 12, 18));
      final ideas = catalogSwapPool(library, MealSlot.dinner, days[friday].date, rules: app.read(dietRulesProvider));
      for (final id in ideas) {
        expect(library.plannerRecipe(id).fast.fits(fastOn(days[friday].date, fasting)!), isTrue, reason: id);
      }
    }
  });

  test('a swap to a meat dish on a fast day is not kept', () {
    final store = _storeWith(demoProfile().copyWith(fasting: Fasting.orthodoxGeneral));
    final app = _open(store, now: DateTime(2026, 12, 18, 9)); // a Friday of the Nativity fast
    final library = app.read(repositoryProvider).library!;
    final meat = library.recipes.keys.firstWhere(
      (id) => library.plannerRecipe(id).meals.contains(MealSlot.dinner) && library.recipes[id]!.fast == FastType.none,
    );
    app.read(planSettingsProvider.notifier).swap(day: 0, slot: MealSlot.dinner, dishId: meat);
    expect(app.read(planProvider).first.meal(MealSlot.dinner)?.dishId, isNot(meat));
  });

  test('coeliac disease keeps gluten out of the plan', () {
    final app = _open(_storeWith(demoProfile().copyWith(conditions: {Condition.coeliacDisease})));
    final library = app.read(repositoryProvider).library!;
    expect(app.read(dietRulesProvider).allAllergens, contains(Allergen.gluten));
    for (final d in app.read(planProvider)) {
      final id = d.meal(MealSlot.dinner)?.dishId;
      if (id == null) continue;
      expect(recipeAllergens(library.recipes[id]!, library.foods), isNot(contains(Allergen.gluten)), reason: id);
    }
  });

  group('"Add breakfasts" with diet rules (0013 Q2)', () {
    MemoryUserDataRepository withBreakfasts(Profile profile) => storeWith((records) {
      unawaited(records.save(profileRecord, profile));
      unawaited(records.save(planMealsRecord, const PlanMeals(breakfasts: true)));
    });

    test('a vegan and a strict faster in the Nativity fast: only fitting breakfasts, varied, every day filled', () {
      const animal = {FastContent.meat, FastContent.fish, FastContent.dairy, FastContent.egg, FastContent.unknown};
      for (final profile in [
        demoProfile().copyWith(eatingPattern: EatingPattern.vegan),
        demoProfile().copyWith(fasting: Fasting.orthodoxStrict),
      ]) {
        final app = _open(withBreakfasts(profile), now: DateTime(2026, 12, 14, 9));
        final library = app.read(repositoryProvider).library!;
        final days = app.read(planProvider);
        for (final day in days) {
          final id = day.meal(MealSlot.breakfast)?.dishId;
          if (id == null) continue;
          if (profile.eatingPattern == EatingPattern.vegan) {
            expect(library.contents(id).intersection(animal), isEmpty, reason: id);
          }
          if (fastOn(day.date, profile.fasting) case final need?) {
            expect(library.plannerRecipe(id).fast.fits(need), isTrue, reason: '$id on ${isoDate(day.date)}');
          }
        }
        // Today's data: 4 breakfasts fit a vegan, and 4 the Nativity fast's
        // strict and oil days together (the loaf, plain oats, granola, tofu
        // with broccoli), so the plan varies them and fills every day. With
        // fewer than the plan's 7 days some repeat, and since 2026-12-17 the
        // plan says so with the count (0013 Q2, Daniel's "It shows only
        // dinner" round): before, it said nothing unless a day was empty or
        // one breakfast filled every day, so "Only 4 breakfasts fit your
        // settings, so some days repeat" was never shown. The note when
        // nothing fits is pinned by the coeliac vegan test below.
        final reason = '${profile.eatingPattern} ${profile.fasting}';
        final planned = {for (final day in days) ?day.meal(MealSlot.breakfast)?.dishId};
        expect(planned.length, greaterThan(1), reason: reason);
        expect([for (final day in days) day.meal(MealSlot.breakfast)], everyElement(isNotNull), reason: reason);
        final supply = app.read(slotSupplyProvider).single;
        expect(supply.slot, MealSlot.breakfast, reason: reason);
        expect(supply.few, isTrue, reason: reason);
        expect(supply.fitting, 4, reason: reason);
        expect(supply.fitting, greaterThanOrEqualTo(planned.length), reason: reason);
        expect(supply.emptyDays, 0, reason: reason);
      }
    });

    test('an omnivore outside a fast gets varied breakfasts, with no limit note', () {
      final app = _open(withBreakfasts(demoProfile()));
      final breakfasts = {for (final d in app.read(planProvider)) ?d.meal(MealSlot.breakfast)?.dishId};
      expect(breakfasts.length, greaterThan(1));
      expect(app.read(slotSupplyProvider), isEmpty);
    });

    test('no breakfast fits at all: the slots stay empty, never a gap, and the note is shown', () {
      // Vegan and coeliac: the fitting breakfasts (a wheat loaf, two oat dishes) are out.
      final app = _open(
        withBreakfasts(
          demoProfile().copyWith(
            eatingPattern: EatingPattern.vegan,
            consent: const Consent(conditionsAndMedicines: true),
            conditions: {Condition.coeliacDisease},
          ),
        ),
      );
      final days = app.read(planProvider);
      expect([for (final d in days) ?d.meal(MealSlot.breakfast)], isEmpty);
      expect(app.read(slotSupplyProvider).single.none, isTrue);
      expect(app.read(slotSupplyProvider).single.slot, MealSlot.breakfast);
    });
  });

  test('pieces carry their word on the recipe screen', () {
    expect(kitchenQuantity(const Amount.pieces(1.5)), '1,5 pieces');
    expect(kitchenQuantity(const Amount.pieces(1)), '1 piece');
  });
}

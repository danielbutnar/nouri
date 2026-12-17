// Which meals a plan holds (0013 Q2; Daniel on the live build, 2026-12-17:
// "It shows only dinner"): the main meal (dinner, or lunch), the other main
// meal "with one tap", breakfasts and whole days. The planner fills exactly
// the slots asked for, each from recipes suited to that meal (never a dinner
// padding a breakfast), says when too few fit ([SlotSupply]), and keeps every
// 0003 rule at every slot: allergens, pregnancy, fish a week, salt per meal
// and per day, the calorie floor of whole days. Deterministic.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _data = '../../app/assets/data';

Map<String, dynamic> _json(String name) => jsonDecode(File('$_data/$name').readAsStringSync()) as Map<String, dynamic>;

/// The meal sets the app can ask for (main first).
const _sets = <String, List<MealSlot>>{
  'dinner': [MealSlot.dinner],
  'lunch': [MealSlot.lunch],
  'dinner+breakfast': [MealSlot.dinner, MealSlot.breakfast],
  'lunch+breakfast': [MealSlot.lunch, MealSlot.breakfast],
  'dinner+lunch': [MealSlot.dinner, MealSlot.lunch],
  'lunch+dinner': [MealSlot.lunch, MealSlot.dinner],
  'whole days, dinner main': [MealSlot.dinner, MealSlot.lunch, MealSlot.breakfast],
  'whole days, lunch main': [MealSlot.lunch, MealSlot.dinner, MealSlot.breakfast],
};

MealType _typeOf(MealSlot slot) => switch (slot) {
  MealSlot.breakfast => MealType.breakfast,
  MealSlot.lunch => MealType.lunch,
  MealSlot.dinner => MealType.dinner,
  MealSlot.snack => MealType.snack,
};

void main() {
  final library = RecipeLibrary(
    foods: FoodTable.fromJson(_json('foods.json')),
    shop: ShopCatalog.fromJson(_json('shop.json')),
    public: RecipePack.fromJson(_json('recipes.json')),
  );
  // An ordinary week and a strict-fast week (the Nativity fast).
  final start = DateTime.utc(2027, 1, 18);
  final fastStart = DateTime.utc(2026, 12, 14);
  const adult = LibraryEater(id: 'eater', age: 40, dailyEnergyFloor: 1500);

  test('suited recipes per meal type on the public catalogue (recorded in the phase report)', () {
    final counts = {
      for (final slot in [MealSlot.breakfast, MealSlot.lunch, MealSlot.dinner])
        slot: recipesFittingSlot(library, start: start, length: 7, slot: slot, eaters: const [adult]).length,
    };
    // Pinned, so a change is deliberate and recorded in
    // docs/phases/phase-3-food-data.md (Planner, "Which meals").
    expect(counts, {MealSlot.breakfast: 17, MealSlot.lunch: 46, MealSlot.dinner: 73}, reason: '$counts');
  });

  group('every slot asked for is filled, and only those', () {
    for (final MapEntry(key: name, value: meals) in _sets.entries) {
      test(name, () {
        final plan = planFromLibrary(library, start: start, length: 7, eaters: const [adult], meals: meals);
        final main = meals.first;
        var mainCooked = 0;
        for (final (d, day) in plan.days.indexed) {
          for (final meal in day.meals) {
            expect(meals, contains(meal.slot), reason: 'day $d: ${meal.slot} was not asked for');
            // Suited to the meal: the recipe carries that meal type.
            expect(library.recipes[meal.dishId]!.meals, contains(_typeOf(meal.slot)), reason: meal.dishId);
          }
          for (final slot in day.free) {
            expect(slot, main, reason: 'only the main meal has free days (0013 Q3)');
          }
          // The other meals asked for are planned every day (an omnivore
          // has enough of each).
          for (final slot in meals.skip(1)) {
            expect(day.meal(slot), isNotNull, reason: 'day $d: $slot');
          }
          if (day.meal(main) != null) mainCooked++;
        }
        expect(mainCooked, defaultCookingSessions, reason: 'three cooking days for the main meal');
        // Never a snack or a side.
        expect(plan.days.expand((d) => d.meals).where((m) => m.slot == MealSlot.snack), isEmpty);
      });
    }
  });

  test('a breakfast is only ever a breakfast recipe, also when few fit (never padded with a dinner)', () {
    for (final rules in const [
      DietRules(eatingPattern: EatingPattern.vegan),
      DietRules(fasting: Fasting.orthodoxStrict),
      DietRules(eatingPattern: EatingPattern.vegan, conditions: {Condition.coeliacDisease}),
    ]) {
      final eater = LibraryEater(id: 'eater', rules: rules, age: 40, dailyEnergyFloor: 1500);
      final plan = planFromLibrary(
        library,
        start: fastStart,
        length: 14,
        eaters: [eater],
        meals: const [MealSlot.dinner, MealSlot.lunch, MealSlot.breakfast],
      );
      final fitting = recipesFittingSlot(
        library,
        start: fastStart,
        length: 14,
        slot: MealSlot.breakfast,
        eaters: [eater],
      );
      for (final day in plan.days) {
        final id = day.meal(MealSlot.breakfast)?.dishId;
        if (id == null) continue;
        expect(library.recipes[id]!.meals, contains(MealType.breakfast), reason: id);
        expect(fitting, contains(id), reason: 'a planned breakfast is one the supply counted');
      }
    }
  });

  group('too few suited recipes are reported (SlotSupply)', () {
    test('vegan and coeliac: no breakfast fits, and none is planned', () {
      const eater = LibraryEater(
        id: 'eater',
        rules: DietRules(eatingPattern: EatingPattern.vegan, conditions: {Condition.coeliacDisease}),
      );
      final fitting = recipesFittingSlot(library, start: start, length: 7, slot: MealSlot.breakfast, eaters: [eater]);
      expect(fitting, isEmpty);
      final supply = SlotSupply(slot: MealSlot.breakfast, fitting: fitting.length, days: 7, emptyDays: 7);
      expect(supply.none, isTrue);
      expect(supply.few, isFalse);
      expect(supply.limited, isTrue);
      final plan = planFromLibrary(
        library,
        start: start,
        length: 7,
        eaters: [eater],
        meals: const [MealSlot.dinner, MealSlot.breakfast],
      );
      expect([for (final d in plan.days) ?d.meal(MealSlot.breakfast)], isEmpty);
    });

    test('a strict faster in the Nativity fast: fewer breakfasts than days, so some repeat', () {
      const eater = LibraryEater(
        id: 'eater',
        rules: DietRules(fasting: Fasting.orthodoxStrict),
      );
      final fitting = recipesFittingSlot(
        library,
        start: fastStart,
        length: 7,
        slot: MealSlot.breakfast,
        eaters: [eater],
      );
      expect(fitting.length, inInclusiveRange(1, 6));
      final supply = SlotSupply(slot: MealSlot.breakfast, fitting: fitting.length, days: 7);
      expect(supply.few, isTrue);
      expect(supply.none, isFalse);
    });

    test('an omnivore: enough of every meal for a week', () {
      for (final slot in [MealSlot.breakfast, MealSlot.lunch, MealSlot.dinner]) {
        final n = recipesFittingSlot(library, start: start, length: 7, slot: slot, eaters: const [adult]).length;
        expect(
          SlotSupply(slot: slot, fitting: n, days: 7).limited,
          isFalse,
          reason: '$slot',
        );
      }
    });

    test('empty days count as few even with many recipes', () {
      expect(const SlotSupply(slot: MealSlot.lunch, fitting: 30, days: 7, emptyDays: 1).few, isTrue);
      expect(const SlotSupply(slot: MealSlot.lunch, fitting: 30, days: 7).few, isFalse);
    });

    test('the supply is the planner\'s own filter: a recipe outside it is never planned in that slot', () {
      for (final MapEntry(key: name, value: meals) in _sets.entries) {
        final plan = planFromLibrary(library, start: fastStart, length: 7, eaters: const [adult], meals: meals);
        for (final slot in meals) {
          final fitting = recipesFittingSlot(library, start: fastStart, length: 7, slot: slot, eaters: const [adult]);
          for (final day in plan.days) {
            if (day.meal(slot) case final meal?) expect(fitting, contains(meal.dishId), reason: '$name $slot');
          }
        }
      }
    });
  });

  group('0003 at every slot', () {
    const whole = [MealSlot.dinner, MealSlot.lunch, MealSlot.breakfast];

    test('allergens: no planned meal of any slot carries one the eater avoids', () {
      for (final allergen in [Allergen.milk, Allergen.eggs, Allergen.gluten]) {
        final eater = LibraryEater(
          id: 'eater',
          rules: DietRules(allergens: {allergen}),
        );
        final plan = planFromLibrary(library, start: start, length: 7, eaters: [eater], meals: whole);
        for (final meal in plan.days.expand((d) => d.meals)) {
          final recipe = library.recipes[meal.dishId]!;
          expect(recipeAllergens(recipe, library.foods), isNot(contains(allergen)), reason: '${meal.dishId} $allergen');
          // Label checks: a composite shop food whose allergens vary is refused too.
          expect(library.eaterAllows(eater, meal.dishId, start), isTrue, reason: meal.dishId);
        }
      }
    });

    test('pregnancy: every slot pregnancy-safe, fish within the weekly cap across all slots', () {
      const eater = LibraryEater(id: 'eater', pregnancy: Pregnancy.pregnant, age: 30);
      final plan = planFromLibrary(library, start: start, length: 14, eaters: const [eater], meals: whole);
      final fish = List<int>.filled(14, 0);
      for (final (d, day) in plan.days.indexed) {
        for (final meal in day.meals) {
          expect(library.pregnancySafe(meal.dishId), isTrue, reason: '${meal.slot} ${meal.dishId}');
          fish[d] += library.plannerRecipe(meal.dishId).nutrients[fishServingsNutrient] ?? 1;
        }
      }
      for (var d = 0; d + 7 <= 14; d++) {
        final week = fish.sublist(d, d + 7).fold(0, (a, b) => a + b);
        expect(week, lessThanOrEqualTo(pregnancyFishMaxPerWeek), reason: 'days $d..${d + 6}');
      }
    });

    test('salt: every planned meal within the per-meal limit, every day within 5 g', () {
      for (final meals in _sets.values) {
        final plan = planFromLibrary(library, start: start, length: 7, eaters: const [adult], meals: meals);
        for (final day in plan.days) {
          var total = 0;
          for (final meal in day.meals) {
            final salt = library.plannerRecipe(meal.dishId).nutrients[saltNutrient]!;
            final q = meal.step('eater');
            expect(salt * q, lessThanOrEqualTo((mainMealMaxSalt * 1000).floor() * 4), reason: meal.dishId);
            total += salt * q;
          }
          expect(total, lessThanOrEqualTo(5000 * 4), reason: '${day.date}');
        }
      }
    });

    test('a child at the table: the child\'s lower salt ceiling holds over the whole day', () {
      const child = LibraryEater(id: 'child', age: 5, shareQuarters: 2);
      final plan = planFromLibrary(library, start: start, length: 7, eaters: const [adult, child], meals: whole);
      for (final day in plan.days) {
        var childQuarters = 0;
        for (final meal in day.meals) {
          final salt = library.plannerRecipe(meal.dishId).nutrients[saltNutrient]!;
          childQuarters += salt * eatenQuarters(child.shareQuarters, meal.step('child'));
        }
        expect(childQuarters, lessThanOrEqualTo(dailySaltMaxMgFor(5) * 4), reason: '${day.date}');
      }
    });

    test('an infant is never planned for, and no planned meal holds honey for one', () {
      const baby = LibraryEater(id: 'baby', age: 0, shareQuarters: 1);
      final plan = planFromLibrary(library, start: start, length: 7, eaters: const [adult, baby], meals: whole);
      for (final meal in plan.days.expand((d) => d.meals)) {
        expect(library.eaterAllows(baby, meal.dishId, start), isTrue, reason: meal.dishId);
      }
    });

    test('whole days: the calorie floor acts, and a day it cannot reach is marked', () {
      final plan = planFromLibrary(library, start: start, length: 7, eaters: const [adult], meals: whole);
      for (final (d, day) in plan.days.indexed) {
        final full = whole.every((s) => day.meal(s) != null);
        if (!full) continue;
        var energy = 0;
        for (final meal in day.meals) {
          energy += library.plannerRecipe(meal.dishId).nutrients['energy_kcal']! * meal.step('eater');
        }
        if (!plan.belowDailyFloor.contains(d)) {
          expect(energy, greaterThanOrEqualTo(1500 * 4), reason: 'day $d is complete only at the floor');
        }
      }
      // Partial plans (no whole day) never mark a day.
      final partial = planFromLibrary(
        library,
        start: start,
        length: 7,
        eaters: const [adult],
        meals: const [MealSlot.dinner, MealSlot.breakfast],
      );
      expect(partial.belowDailyFloor, isEmpty);
      expect(partial.floorNotModelled, isEmpty);
    });

    test('whole days with a pregnant eater: never complete, never called below (own reason)', () {
      const eater = LibraryEater(id: 'eater', pregnancy: Pregnancy.pregnant, age: 30);
      final plan = planFromLibrary(library, start: start, length: 7, eaters: const [eater], meals: whole);
      expect(plan.floorNotModelled, {for (var d = 0; d < 7; d++) d});
      expect(LibraryPlan.floorNotModelledNote(), isNot(contains('below')));
      expect(LibraryPlan.incompleteDayNote(), isNot(contains('below')));
      expect(LibraryPlan.incompleteDayNote(romanian: true), isNot(contains('sub')));
    });
  });

  group('per-meal salt at every slot (tightened, 0003)', () {
    // A made-up breakfast over the per-meal limit: before 2026-12-17 the
    // limit was checked at the main meal only, so it could be a breakfast.
    PlannerInput input({required List<MealSlot> meals}) => PlannerInput(
      days: 3,
      startWeekday: DateTime.monday,
      meals: meals,
      cookingSessionsPerWeek: 7,
      recipes: const [
        PlannerRecipe(id: 'salty-breakfast', meals: {MealSlot.breakfast}, nutrients: {saltNutrient: 3500}),
        PlannerRecipe(id: 'plain-breakfast', meals: {MealSlot.breakfast}, nutrients: {saltNutrient: 500}),
        PlannerRecipe(id: 'stew', meals: {MealSlot.dinner, MealSlot.lunch}, nutrients: {saltNutrient: 1000}),
        PlannerRecipe(id: 'salty-lunch', meals: {MealSlot.lunch}, nutrients: {saltNutrient: 3100}),
      ],
      eaters: const [
        EaterRules(id: 'a', minQuarters: 4, maxQuarters: 4, mainMealMax: {saltNutrient: 3000}),
      ],
      seed: 1,
    );

    test('a breakfast over the per-meal limit is never planned', () {
      final i = input(meals: const [MealSlot.dinner, MealSlot.breakfast]);
      final r = planMeals(i);
      final ids = {for (final s in r.slots) ?s.recipeId};
      expect(ids, isNot(contains('salty-breakfast')));
      expect(plannerAllows(i, i.recipes.first, 0, MealSlot.breakfast), isFalse);
    });

    test('a second main meal over the per-meal limit is never planned', () {
      final i = input(meals: const [MealSlot.dinner, MealSlot.lunch]);
      final r = planMeals(i);
      expect({for (final s in r.slots) ?s.recipeId}, isNot(contains('salty-lunch')));
      expect(plannerAllows(i, i.recipes.last, 0, MealSlot.lunch), isFalse);
    });
  });

  test('deterministic: the same plan twice, and with the eaters in another order', () {
    const child = LibraryEater(id: 'child', age: 8, shareQuarters: 2);
    for (final meals in _sets.values) {
      String text(LibraryPlan p) => [
        for (final d in p.days)
          [for (final m in d.meals) '${m.slot.name}=${m.dishId}:${m.portions}', for (final f in d.free) 'free=$f'],
      ].toString();
      final a = planFromLibrary(library, start: start, length: 7, eaters: const [adult, child], meals: meals);
      final b = planFromLibrary(library, start: start, length: 7, eaters: const [adult, child], meals: meals);
      final c = planFromLibrary(library, start: start, length: 7, eaters: const [child, adult], meals: meals);
      expect(text(b), text(a));
      expect(text(c), text(a));
      expect(b.result!.objective, a.result!.objective);
    }
  });
}

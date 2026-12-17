// Review of the whole-day portions slice (2026-12-17): what the screens
// show and the Shop list buys for an eater ([eatenQuarters]) must be exactly
// what the planner checked against the 0003 limits. A household share of
// 1,5 portions (6 quarters) at a 5/4 step is 7,5 quarters, which the screens
// round up to 2 portions: more than the planner checked, so a daily upper
// limit it kept could be passed on the screen. The planner now only takes a
// step at which the eater's share is a whole number of quarters.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _data = '../../app/assets/data';

Map<String, dynamic> _json(String name) => jsonDecode(File('$_data/$name').readAsStringSync()) as Map<String, dynamic>;

PlannerRecipe _r(String id, MealSlot slot, {required int kcal, required int salt}) =>
    PlannerRecipe(id: id, meals: {slot}, minutes: 30, nutrients: {'energy_kcal': kcal, 'salt_mg': salt});

void main() {
  test('a 1,5 share is never given a step that is not a whole quarter of food', () {
    // Salt: breakfast 830 mg, dinner 2000 mg a serving; daily limit 5 g on
    // a 1,5 share (planner ceiling 5000 × 4 ~/ 6 = 3333 per serving). At 5/4
    // the planner's exact amount is 1,5 × 830 + 1,875 × 2000 = 4995 mg, but
    // the screens say 2 portions of dinner: 1245 + 4000 = 5245 mg > 5 g.
    const share = 6;
    const eater = EaterRules(
      id: 'e',
      minQuarters: 4,
      maxQuarters: 6,
      mainMealEnergy: 450,
      mainMealEnergyMax: 850,
      mainMealMax: {'salt_mg': 3000},
      dailyMax: {'salt_mg': dailySaltMaxMg * 4 ~/ share},
      shareQuarters: share,
    );
    final result = planMeals(
      PlannerInput(
        days: 1,
        startWeekday: DateTime.monday,
        meals: const [MealSlot.dinner, MealSlot.breakfast],
        cookingSessionsPerWeek: 7,
        recipes: [
          _r('dinner', MealSlot.dinner, kcal: 380, salt: 2000),
          _r('breakfast', MealSlot.breakfast, kcal: 300, salt: 830),
        ],
        eaters: [eater],
        goals: const [],
        seed: 1,
      ),
    );
    var saltMg = 0.0;
    for (final s in result.slots) {
      expect(s.recipeId, isNotNull);
      final step = s.portions['e']!;
      expect(share * step % 4, 0, reason: '${s.recipeId} at $step/4 of a 1,5 share');
      final shown = eatenQuarters(share, step);
      saltMg += (s.recipeId == 'dinner' ? 2000 : 830) * shown / 4;
    }
    expect(saltMg, lessThanOrEqualTo(dailySaltMaxMg), reason: 'what the screens show keeps the 5 g limit');
  });

  test('a share of 1 or 2 portions keeps every step; the default share is one portion', () {
    expect(const EaterRules(id: 'e').shareQuarters, 4);
    for (final share in [4, 8]) {
      final eater = EaterRules(
        id: 'e',
        minQuarters: 4,
        mainMealEnergy: 450,
        mainMealEnergyMax: 850,
        shareQuarters: share,
      );
      final result = planMeals(
        PlannerInput(
          days: 1,
          startWeekday: DateTime.monday,
          meals: const [MealSlot.dinner],
          cookingSessionsPerWeek: 7,
          recipes: [_r('a', MealSlot.dinner, kcal: 400, salt: 1000)],
          eaters: [eater],
          goals: const [],
          seed: 1,
        ),
      );
      expect(result.slots.single.portions['e'], 5, reason: 'share $share');
    }
  });

  test('the 0003 daily floor raises a 1,5 share by whole quarters of food only', () {
    const eater = EaterRules(id: 'e', minQuarters: 4, maxQuarters: 6, dailyEnergyFloor: 1500, shareQuarters: 6);
    final result = planMeals(
      PlannerInput(
        days: 1,
        startWeekday: DateTime.monday,
        meals: const [MealSlot.dinner, MealSlot.breakfast, MealSlot.lunch],
        cookingSessionsPerWeek: 7,
        wholeDay: true,
        recipes: [
          _r('d', MealSlot.dinner, kcal: 400, salt: 500),
          _r('b', MealSlot.breakfast, kcal: 300, salt: 500),
          _r('l', MealSlot.lunch, kcal: 400, salt: 500),
        ],
        eaters: const [eater],
        goals: const [],
        seed: 1,
      ),
    );
    final steps = [for (final s in result.slots) s.portions['e']!];
    expect(steps.every((q) => q == 4 || q == 6), isTrue, reason: '$steps');
    expect(steps, contains(6), reason: '1100 kcal a serving-day is under the 1500 floor: a portion grows');
  });

  test('a share outside 1..40 quarters is refused', () {
    PlannerResult plan(int share) => planMeals(
      PlannerInput(
        days: 1,
        startWeekday: DateTime.monday,
        meals: const [MealSlot.dinner],
        cookingSessionsPerWeek: 7,
        recipes: [_r('a', MealSlot.dinner, kcal: 400, salt: 1000)],
        eaters: [EaterRules(id: 'e', shareQuarters: share)],
        goals: const [],
        seed: 1,
      ),
    );
    expect(() => plan(0), throwsArgumentError);
    expect(() => plan(41), throwsArgumentError);
  });

  group('on the real catalogue, with a household', () {
    final library = RecipeLibrary(
      foods: FoodTable.fromJson(_json('foods.json')),
      shop: ShopCatalog.fromJson(_json('shop.json')),
      public: RecipePack.fromJson(_json('recipes.json')),
    );
    final start = DateTime.utc(2026, 12, 1);
    final swaps = {
      0: {MealSlot.dinner: 'cabbage-with-rice'},
    };
    const eaters = [
      LibraryEater(id: 'eater', shareQuarters: 6),
      LibraryEater(id: 'ana'),
      LibraryEater(id: 'mihai', shareQuarters: 2),
    ];

    test('every shown portion is exactly the planned one and keeps the daily salt limit', () {
      final plan = planFromLibrary(
        library,
        start: start,
        length: 7,
        swaps: swaps,
        eaters: eaters,
        meals: const [MealSlot.dinner, MealSlot.breakfast],
      );
      final cabbage = plan.days[0].meal(MealSlot.dinner)!;
      expect(cabbage.dishId, 'cabbage-with-rice');
      expect(cabbage.step('ana'), 5, reason: 'a one-portion share still grows a quarter');
      expect(cabbage.step('eater'), anyOf(4, 6), reason: '1,5 × 5/4 is not a whole quarter');
      expect(cabbage.step('mihai'), anyOf(4, 6), reason: '0,5 × 5/4 is not a whole quarter');
      for (final day in plan.days) {
        for (final e in eaters) {
          var salt = 0.0;
          for (final meal in day.meals) {
            final step = meal.step(e.id);
            expect(e.shareQuarters * step % 4, 0, reason: '${meal.dishId} ${e.id}');
            salt +=
                library.plannerRecipe(meal.dishId).nutrients[saltNutrient]! * eatenQuarters(e.shareQuarters, step) / 4;
          }
          expect(salt, lessThanOrEqualTo(dailySaltMaxMg), reason: '${day.date} ${e.id}');
        }
      }
      // The Shop list buys exactly the shown portions.
      final cooking = fixedDayCookingsFor(
        plan.days,
        library,
        eaters,
      ).firstWhere((c) => c.recipe.id == 'cabbage-with-rice');
      expect(cooking.portionQuarters, [for (final e in eaters) e.shareQuarters * cabbage.step(e.id) ~/ 4]);
    });
  });
}

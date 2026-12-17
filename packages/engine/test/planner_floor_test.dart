// The 0003 daily calorie floor in the planner (phase 3 completeness review,
// 2026-12-17). 0003 part 4.2: Nouri never plans below about 1,200 kcal a day
// (women) or 1,500 (men). The floor acts on a day only when the plan holds
// the whole day (PlannerInput.wholeDay) and every meal of that day is
// planned: portions are raised within the eater's limits, and a day that
// still falls short, or whose energy is not known, is marked
// belowDailyFloor on every slot. The app plans dinner only (wholeDay false),
// where no planned sum is a day's intake and portions never go below 4/4.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _all = {MealSlot.breakfast, MealSlot.lunch, MealSlot.dinner};

PlannerRecipe _r(String id, int kcal, {Set<MealSlot> meals = _all, int? salt}) =>
    PlannerRecipe(id: id, meals: meals, nutrients: {'energy_kcal': kcal, 'salt_g': ?salt}, pregnancySafe: true);

PlannerInput _input(
  List<PlannerRecipe> recipes,
  EaterRules eater, {
  bool wholeDay = true,
  int days = 3,
  int sessions = 7,
  int seed = 1,
}) => PlannerInput(
  days: days,
  recipes: recipes,
  meals: const [MealSlot.dinner, MealSlot.breakfast, MealSlot.lunch],
  cookingSessionsPerWeek: sessions,
  wholeDay: wholeDay,
  eaters: [eater],
  seed: seed,
);

int _dayKcal(PlannerResult plan, List<PlannerRecipe> recipes, int day, String eater) {
  final byId = {for (final r in recipes) r.id: r};
  var quarters = 0;
  for (final s in plan.slots.where((s) => s.day == day && s.recipeId != null)) {
    quarters += byId[s.recipeId]!.nutrients['energy_kcal']! * s.portions[eater]!;
  }
  return quarters;
}

void main() {
  test('a whole-day plan under the floor gets bigger portions until it reaches it', () {
    final recipes = [_r('a', 300), _r('b', 320), _r('c', 340), _r('d', 360)];
    const eater = EaterRules(id: 'p', minQuarters: 4, dailyEnergyFloor: 1200);
    final plan = planMeals(_input(recipes, eater));
    for (var d = 0; d < 3; d++) {
      expect(_dayKcal(plan, recipes, d, 'p'), greaterThanOrEqualTo(1200 * 4), reason: 'day $d');
      expect(plan.slots.where((s) => s.day == d).expand((s) => s.reasons), isNot(contains(PlanReason.belowDailyFloor)));
    }
    expect(plan.slots.any((s) => (s.portions['p'] ?? 4) > 4), isTrue, reason: 'portions were raised');
  });

  test('a day that cannot reach the floor is marked on every slot, never shown as complete', () {
    final recipes = [_r('a', 100), _r('b', 110), _r('c', 120), _r('d', 130)];
    const eater = EaterRules(id: 'p', minQuarters: 4, dailyEnergyFloor: 1200);
    final plan = planMeals(_input(recipes, eater));
    for (final s in plan.slots) {
      expect(s.reasons, contains(PlanReason.belowDailyFloor), reason: 'day ${s.day} ${s.meal}');
      expect(s.portions['p'], 6, reason: 'raised as far as the limits allow');
    }
  });

  test('raising portions never breaks a daily upper limit', () {
    final recipes = [_r('a', 300, salt: 2), _r('b', 320, salt: 2), _r('c', 340, salt: 2), _r('d', 360, salt: 2)];
    const eater = EaterRules(id: 'p', minQuarters: 4, dailyEnergyFloor: 1500, dailyMax: {'salt_g': 7});
    final plan = planMeals(_input(recipes, eater));
    for (var d = 0; d < 3; d++) {
      var salt = 0;
      for (final s in plan.slots.where((s) => s.day == d && s.recipeId != null)) {
        salt += 2 * s.portions['p']!;
      }
      expect(salt, lessThanOrEqualTo(7 * 4), reason: 'day $d');
      // 3 meals at 4/4 is 6 g of the 7 g limit: only 2 quarters can be added,
      // so the day stays under 1,500 kcal and says so.
      expect(plan.slots.where((s) => s.day == d).first.reasons, contains(PlanReason.belowDailyFloor));
    }
  });

  test('a day with a free evening is not a planned day: no floor reason', () {
    final recipes = [_r('a', 100), _r('b', 110), _r('c', 120), _r('d', 130)];
    const eater = EaterRules(id: 'p', minQuarters: 4, dailyEnergyFloor: 1200);
    final plan = planMeals(_input(recipes, eater, days: 7, sessions: 3));
    final freeDays = {
      for (final s in plan.slots)
        if (s.kind == SlotKind.free) s.day,
    };
    expect(freeDays, isNotEmpty);
    for (final s in plan.slots.where((s) => freeDays.contains(s.day))) {
      expect(s.reasons, isNot(contains(PlanReason.belowDailyFloor)));
    }
  });

  test('unknown energy on a whole planned day is marked (an unknown cannot be shown to reach the floor)', () {
    final recipes = [
      const PlannerRecipe(id: 'x', meals: _all, pregnancySafe: true),
      const PlannerRecipe(id: 'y', meals: _all, pregnancySafe: true),
      const PlannerRecipe(id: 'z', meals: _all, pregnancySafe: true),
    ];
    const eater = EaterRules(id: 'p', minQuarters: 4, dailyEnergyFloor: 1200);
    final plan = planMeals(_input(recipes, eater, days: 1));
    expect(plan.slots.expand((s) => s.reasons), contains(PlanReason.belowDailyFloor));
  });

  test('a plan of some meals only (wholeDay false) never applies the floor', () {
    final recipes = [_r('a', 100), _r('b', 110), _r('c', 120), _r('d', 130)];
    const eater = EaterRules(id: 'p', minQuarters: 4, dailyEnergyFloor: 1200);
    final plan = planMeals(_input(recipes, eater, wholeDay: false));
    expect(plan.slots.expand((s) => s.reasons), isNot(contains(PlanReason.belowDailyFloor)));
    expect(plan.slots.every((s) => s.portions['p'] == null || s.portions['p'] == 4), isTrue);
  });

  test('property: every fully planned day of a whole-day plan reaches the floor or is marked', () {
    for (var seed = 0; seed < 200; seed++) {
      final recipes = [
        for (var k = 0; k < 5; k++) _r('r$k', 80 + (seed * 37 + k * 91) % 520, salt: 1 + (seed + k) % 3),
      ];
      final eater = EaterRules(
        id: 'p',
        minQuarters: 3 + seed % 2,
        dailyEnergyFloor: 1200 + (seed % 2) * 300,
        dailyMax: {'salt_g': 6 + seed % 5},
      );
      final plan = planMeals(_input(recipes, eater, days: 2 + seed % 3, seed: seed));
      for (var d = 0; d < 2 + seed % 3; d++) {
        final day = plan.slots.where((s) => s.day == d).toList();
        if (day.any((s) => s.recipeId == null)) continue;
        final marked = day.every((s) => s.reasons.contains(PlanReason.belowDailyFloor));
        final reached = _dayKcal(plan, recipes, d, 'p') >= eater.dailyEnergyFloor! * 4;
        expect(marked || reached, isTrue, reason: 'seed $seed day $d');
        expect(marked && reached, isFalse, reason: 'seed $seed day $d: marked although it reaches the floor');
      }
    }
  });

  test('the app plans dinner only: planFromLibrary never holds a whole day, portions never below 4/4', () {
    Map<String, dynamic> json(String name) =>
        jsonDecode(File('../../app/assets/data/$name').readAsStringSync()) as Map<String, dynamic>;
    final library = RecipeLibrary(
      foods: FoodTable.fromJson(json('foods.json')),
      shop: ShopCatalog.fromJson(json('shop.json')),
      public: RecipePack.fromJson(json('recipes.json')),
    );
    final start = DateTime.utc(2026, 12, 16);
    final plan = planFromLibrary(library, start: start, length: 14, dailyEnergyFloor: 1200);
    expect(plan.days.expand((d) => d.meals).map((m) => m.slot).toSet(), {MealSlot.dinner});
    expect(plan.belowDailyFloor, isEmpty, reason: 'dinner alone is not a day: the floor does not apply');
    // With breakfast, lunch and dinner planned the floor applies: every day
    // the plan fills completely either reaches it or is marked.
    final whole = planFromLibrary(
      library,
      start: start,
      length: 7,
      meals: const [MealSlot.dinner, MealSlot.breakfast, MealSlot.lunch],
      cookingSessionsPerWeek: 7,
      dailyEnergyFloor: 5000,
    );
    final full = [
      for (final (d, day) in whole.days.indexed)
        if (day.meals.length == 3) d,
    ];
    expect(whole.belowDailyFloor, containsAll(full), reason: '5,000 kcal cannot be reached at 6/4 portions');
  });
}

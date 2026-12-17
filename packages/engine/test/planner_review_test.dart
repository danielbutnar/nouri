// Defects found by the independent review of the planner slice (2026-12-16),
// each pinned by a test that failed before the fix.
import 'package:engine/engine.dart';
import 'package:test/test.dart';

PlannerTuning _tuning({int exactLimit = 4096}) => PlannerTuning(
  tiers: defaultPlannerTuning.tiers,
  relaxOrder: defaultPlannerTuning.relaxOrder,
  maxRunDays: defaultPlannerTuning.maxRunDays,
  repeatWindowDays: defaultPlannerTuning.repeatWindowDays,
  weeknightMaxMinutes: defaultPlannerTuning.weeknightMaxMinutes,
  energyNutrient: defaultPlannerTuning.energyNutrient,
  lowCoverage: defaultPlannerTuning.lowCoverage,
  leftoversEnabled: false,
  fridgeDays: defaultPlannerTuning.fridgeDays,
  riceDays: defaultPlannerTuning.riceDays,
  iterationBudget: defaultPlannerTuning.iterationBudget,
  exactLimit: exactLimit,
  dayEnumLimit: defaultPlannerTuning.dayEnumLimit,
);

PlannerRecipe _salty(String id, {int preference = 0, int minutes = 30, int salt = 800}) => PlannerRecipe(
  id: id,
  meals: const {MealSlot.dinner, MealSlot.lunch},
  minutes: minutes,
  preference: preference,
  pregnancySafe: true,
  nutrients: {'salt_mg': salt, 'energy_kcal': 600},
);

/// Park–Miller generator, as in planner_test.dart.
class _Rng {
  _Rng(int seed) : _s = seed % 2147483646 + 1;
  int _s;
  int next(int n) {
    _s = (_s * 48271) % 2147483647;
    return _s % n;
  }
}

void main() {
  group('locked slots', () {
    test('a locked dish is kept when another slot competes for the same daily limit', () {
      // Dinner is locked to "a"; "b" is liked and quicker, but both on one day
      // break the salt limit. Before the fix the exhaustive search dropped the
      // lock (and called it lockedRefused, as if it broke a hard rule).
      for (final exactLimit in [4096, 0]) {
        final plan = planMeals(
          PlannerInput(
            days: 1,
            meals: const [MealSlot.dinner, MealSlot.lunch],
            cookingDays: const {0},
            recipes: [_salty('a', minutes: 60), _salty('b', preference: 5, minutes: 10)],
            eaters: const [
              EaterRules(id: 'e', dailyMax: {'salt_mg': 1000}),
            ],
            locked: const {
              0: {MealSlot.dinner: 'a'},
            },
            tuning: _tuning(exactLimit: exactLimit),
          ),
        );
        final dinner = plan.slots.firstWhere((s) => s.meal == MealSlot.dinner);
        expect((dinner.kind, dinner.recipeId), (SlotKind.cook, 'a'), reason: 'exactLimit $exactLimit');
        expect(dinner.reasons.first, PlanReason.locked);
        final lunch = plan.slots.firstWhere((s) => s.meal == MealSlot.lunch);
        expect(lunch.kind, SlotKind.empty);
      }
    });

    test('the greedy build places locks before other single-candidate slots', () {
      // The main meal (dinner, slot index 0) has one candidate; the locked
      // lunch comes later in slot order. Before the fix the greedy filled the
      // dinner first and the local search never revisits a locked slot.
      final plan = planMeals(
        PlannerInput(
          days: 1,
          meals: const [MealSlot.dinner, MealSlot.lunch],
          cookingDays: const {0},
          recipes: [
            const PlannerRecipe(
              id: 'a',
              meals: {MealSlot.lunch},
              pregnancySafe: true,
              nutrients: {'salt_mg': 800, 'energy_kcal': 600},
            ),
            const PlannerRecipe(
              id: 'b',
              meals: {MealSlot.dinner},
              pregnancySafe: true,
              nutrients: {'salt_mg': 800, 'energy_kcal': 600},
            ),
          ],
          eaters: const [
            EaterRules(id: 'e', dailyMax: {'salt_mg': 1000}),
          ],
          locked: const {
            0: {MealSlot.lunch: 'a'},
          },
          tuning: _tuning(exactLimit: 0),
        ),
      );
      final lunch = plan.slots.firstWhere((s) => s.meal == MealSlot.lunch);
      expect((lunch.kind, lunch.recipeId), (SlotKind.cook, 'a'));
    });

    test('two locks that cannot share a day: one is kept, the other refused, deterministically', () {
      PlannerInput input(List<PlannerRecipe> recipes) => PlannerInput(
        days: 1,
        meals: const [MealSlot.dinner, MealSlot.lunch],
        cookingDays: const {0},
        recipes: recipes,
        eaters: const [
          EaterRules(id: 'e', dailyMax: {'salt_mg': 1000}),
        ],
        locked: const {
          0: {MealSlot.dinner: 'a', MealSlot.lunch: 'b'},
        },
      );
      final one = planMeals(input([_salty('a'), _salty('b')]));
      final two = planMeals(input([_salty('b'), _salty('a')]));
      final kinds = [for (final s in one.slots) s.kind];
      expect(kinds.where((k) => k == SlotKind.cook), hasLength(1));
      expect(kinds.where((k) => k == SlotKind.empty), hasLength(1));
      expect(one.slots.firstWhere((s) => s.kind == SlotKind.empty).reasons, [PlanReason.lockedRefused]);
      expect([for (final s in two.slots) (s.kind, s.recipeId)], [for (final s in one.slots) (s.kind, s.recipeId)]);
    });

    test('property: a lock that passes the hard rules alone is always cooked with its dish', () {
      final rng = _Rng(7);
      for (var c = 0; c < 200; c++) {
        final days = 1 + rng.next(9);
        final recipes = [
          for (var i = 0; i < 2 + rng.next(10); i++)
            PlannerRecipe(
              id: 'r$i',
              meals: {MealSlot.dinner, if (rng.next(2) == 0) MealSlot.lunch},
              minutes: 10 + rng.next(80),
              preference: rng.next(5) - 2,
              varietyKey: ['a', 'b'][rng.next(2)],
              pregnancySafe: true,
              allergens: {if (rng.next(4) == 0) 'milk'},
              nutrients: {'salt_mg': 200 + rng.next(900), 'energy_kcal': 300 + rng.next(600)},
            ),
        ];
        final meals = rng.next(2) == 0 ? const [MealSlot.dinner] : const [MealSlot.dinner, MealSlot.lunch];
        final locked = <int, Map<MealSlot, String>>{
          for (var d = 0; d < days; d++)
            if (rng.next(3) == 0) d: {meals[rng.next(meals.length)]: recipes[rng.next(recipes.length)].id},
        };
        final eater = EaterRules(
          id: 'e',
          allergens: {if (rng.next(3) == 0) 'milk'},
          dailyMax: {'salt_mg': 600 + rng.next(1200)},
        );
        final input = PlannerInput(
          days: days,
          meals: meals,
          recipes: recipes,
          eaters: [eater],
          locked: locked,
          seed: rng.next(1000),
          tuning: _tuning(exactLimit: rng.next(2) == 0 ? 0 : 4096),
        );
        final plan = planMeals(input);
        for (final MapEntry(key: day, value: byMeal) in locked.entries) {
          for (final MapEntry(key: meal, value: id) in byMeal.entries) {
            final r = recipes.firstWhere((r) => r.id == id);
            final fits = r.nutrients['salt_mg']! * eater.minQuarters <= eater.dailyMax['salt_mg']! * 4;
            final slot = plan.slots.firstWhere((s) => s.day == day && s.meal == meal);
            if (plannerAllows(input, r, day, meal) && fits) {
              expect((slot.kind, slot.recipeId), (SlotKind.cook, id), reason: 'case $c day $day');
            } else {
              expect(slot.reasons, [PlanReason.lockedRefused], reason: 'case $c day $day');
            }
          }
        }
      }
    });
  });

  test('only the main meal aims at the main-meal energy; other meals keep the standard portion', () {
    // Before the fix a 300 kcal breakfast was scaled to 6/4 toward a 700 kcal dinner target.
    final plan = planMeals(
      const PlannerInput(
        days: 1,
        meals: [MealSlot.dinner, MealSlot.breakfast],
        cookingDays: {0},
        recipes: [
          PlannerRecipe(id: 'd', nutrients: {'energy_kcal': 400}),
          PlannerRecipe(id: 'b', meals: {MealSlot.breakfast}, nutrients: {'energy_kcal': 300}),
        ],
        eaters: [EaterRules(id: 'e', mainMealEnergy: 600)],
      ),
    );
    final portions = {for (final s in plan.slots) s.recipeId: s.portions['e']};
    expect(portions, {'d': 6, 'b': 4});
  });
}

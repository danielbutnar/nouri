// Whole-day portions slice (2026-12-17): the planner's per-eater portion
// steps reach PlanDay ([Meal.portions]), aim at the main-meal energy band
// (a serving under 450 kcal is raised a quarter at a time, up to 6/4; a
// serving in the band keeps 4/4), never pass the per-serving main-meal salt
// limit or a daily upper limit (0003), and the shopping list sums them.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _data = '../../app/assets/data';

Map<String, dynamic> _json(String name) => jsonDecode(File('$_data/$name').readAsStringSync()) as Map<String, dynamic>;

PlannerRecipe _r(String id, {required int kcal, int salt = 1000}) => PlannerRecipe(
  id: id,
  meals: const {MealSlot.dinner},
  minutes: 30,
  nutrients: {'energy_kcal': kcal, 'salt_mg': salt},
);

PlannerResult _plan(List<PlannerRecipe> recipes, EaterRules eater) => planMeals(
  PlannerInput(
    days: 1,
    startWeekday: DateTime.monday,
    meals: const [MealSlot.dinner],
    cookingSessionsPerWeek: 7,
    recipes: recipes,
    eaters: [eater],
    goals: const [],
    seed: 1,
  ),
);

int _step(PlannerResult result) => result.slots.single.portions['e']!;

void main() {
  group('planner: the main-meal energy band', () {
    const band = EaterRules(id: 'e', minQuarters: 4, mainMealEnergy: 450, mainMealEnergyMax: 850);

    test('a serving in the band keeps the standard portion', () {
      for (final kcal in [450, 500, 600, 700, 850]) {
        expect(_step(_plan([_r('a', kcal: kcal)], band)), 4, reason: '$kcal kcal');
      }
    });

    test('a serving under the band is raised to the smallest step that reaches it, at most 6/4', () {
      expect(_step(_plan([_r('a', kcal: 400)], band)), 5, reason: '400 × 5/4 = 500');
      expect(_step(_plan([_r('a', kcal: 360)], band)), 5, reason: '360 × 5/4 = 450');
      expect(_step(_plan([_r('a', kcal: 300)], band)), 6, reason: '300 × 6/4 = 450');
      expect(_step(_plan([_r('a', kcal: 250)], band)), 6, reason: 'never past 6/4');
    });

    test('a serving above the band is never shrunk below minQuarters', () {
      expect(_step(_plan([_r('a', kcal: 1200)], band)), 4);
    });

    test('a single target (no max) keeps the old behaviour', () {
      const point = EaterRules(id: 'e', minQuarters: 4, mainMealEnergy: 650);
      expect(_step(_plan([_r('a', kcal: 500)], point)), 5, reason: '500 × 5/4 = 625 is closest to 650');
    });

    test('mainMealEnergyMax below mainMealEnergy is refused', () {
      expect(
        () => _plan([_r('a', kcal: 500)], const EaterRules(id: 'e', mainMealEnergy: 500, mainMealEnergyMax: 400)),
        throwsArgumentError,
      );
    });
  });

  group('planner: per-main-meal limits', () {
    const eater = EaterRules(
      id: 'e',
      minQuarters: 4,
      mainMealEnergy: 450,
      mainMealEnergyMax: 850,
      mainMealMax: {'salt_mg': 3000},
    );

    test('a raise stops where the main-meal salt limit would be passed', () {
      // 300 kcal would like 6/4; 2 g salt allows 6/4 (3 g), 2,5 g allows only 4/4 (5/4 = 3,125 g).
      expect(_step(_plan([_r('a', kcal: 300, salt: 2000)], eater)), 6);
      expect(_step(_plan([_r('a', kcal: 300, salt: 2200)], eater)), 5, reason: '2,2 g × 5/4 = 2,75 g; × 6/4 = 3,3 g');
      expect(_step(_plan([_r('a', kcal: 300, salt: 2500)], eater)), 4);
    });

    test('a dish over the limit at the standard portion, or without the value, is not a main meal', () {
      final over = _plan([_r('a', kcal: 600, salt: 3100)], eater);
      expect(over.slots.single.kind, SlotKind.empty);
      final unknown = _plan([
        const PlannerRecipe(id: 'b', meals: {MealSlot.dinner}, minutes: 30, nutrients: {'energy_kcal': 600}),
      ], eater);
      expect(unknown.slots.single.kind, SlotKind.empty);
    });

    test('a daily upper limit still caps the raise', () {
      const daily = EaterRules(
        id: 'e',
        minQuarters: 4,
        mainMealEnergy: 450,
        mainMealEnergyMax: 850,
        dailyMax: {'salt_mg': 1100},
      );
      expect(_step(_plan([_r('a', kcal: 300, salt: 1000)], daily)), 4, reason: '1 g × 5/4 > 1,1 g');
    });
  });

  group('eaten quarters', () {
    test('share × step / 4, rounded up to a whole quarter', () {
      expect(eatenQuarters(4, 4), 4);
      expect(eatenQuarters(4, 5), 5);
      expect(eatenQuarters(4, 6), 6);
      expect(eatenQuarters(6, 5), 8, reason: '1,5 × 5/4 = 1,875 → 2 portions');
      expect(eatenQuarters(2, 5), 3, reason: '0,5 × 5/4 = 0,625 → ¾');
      expect(eatenQuarters(2, 4), 2);
    });

    test('a meal\'s pot follows each eater\'s own step', () {
      const meal = Meal(slot: MealSlot.dinner, dishId: 'x', time: '19:00', portions: {'me': 5});
      const eaters = [LibraryEater(id: 'me'), LibraryEater(id: 'ana', shareQuarters: 6)];
      expect(mealPotQuarters(meal, eaters), [5, 6]);
      expect(meal.step('ana'), standardQuarters);
    });
  });

  group('on the real catalogue', () {
    final library = RecipeLibrary(
      foods: FoodTable.fromJson(_json('foods.json')),
      shop: ShopCatalog.fromJson(_json('shop.json')),
      public: RecipePack.fromJson(_json('recipes.json')),
    );
    final start = DateTime.utc(2026, 12, 1);
    // Swapped-in main meals under 450 kcal a serving: cabbage with rice
    // (about 405 kcal, 1,6 g salt) can grow; gypsy soup (about 280 kcal,
    // 2,5 g salt) cannot, as 5/4 would pass 3 g of salt.
    final swaps = {
      0: {MealSlot.dinner: 'cabbage-with-rice'},
      1: {MealSlot.dinner: 'gypsy-soup'},
    };

    test('a low-energy main meal is raised, within the main-meal salt limit, and the step reaches PlanDay', () {
      final plan = planFromLibrary(library, start: start, length: 7, swaps: swaps);
      final cabbage = plan.days[0].meal(MealSlot.dinner)!;
      final gypsy = plan.days[1].meal(MealSlot.dinner)!;
      expect(cabbage.dishId, 'cabbage-with-rice');
      expect(cabbage.step('eater'), 5);
      expect(gypsy.dishId, 'gypsy-soup');
      expect(gypsy.step('eater'), 4, reason: 'salt, not energy, decides here');
      for (final day in plan.days) {
        for (final meal in day.meals) {
          final per = library.plannerRecipe(meal.dishId).nutrients;
          expect(per['salt_mg']! * meal.step('eater'), lessThanOrEqualTo(3000 * 4), reason: meal.dishId);
          final kcal = per['energy_kcal'];
          if (kcal != null && kcal >= 450) expect(meal.step('eater'), 4, reason: '${meal.dishId} is in the band');
        }
      }
    });

    test('the shopping list sums the chosen portions', () {
      final plan = planFromLibrary(library, start: start, length: 7, swaps: swaps);
      const eaters = [LibraryEater(id: 'eater')];
      final chosen = fixedDayCookingsFor(plan.days, library, eaters);
      final standard = fixedDayCookings(plan.days, library, const [4]);
      expect([for (final c in chosen) c.recipe.id], [for (final c in standard) c.recipe.id]);
      final cabbage = chosen.firstWhere((c) => c.recipe.id == 'cabbage-with-rice');
      expect(cabbage.portionQuarters, [5]);
      final grams = gramsByShopClass([cabbage], library.shop);
      final base = gramsByShopClass([
        PlannedCooking(recipe: cabbage.recipe, portionQuarters: const [4]),
      ], library.shop);
      for (final MapEntry(:key, :value) in base.entries) {
        expect(grams[key], closeTo(value * 5 / 4, 1e-9), reason: key);
      }
    });

    test('the plan is the same from one run to the next, portions included', () {
      String key(LibraryPlan p) => [
        for (final d in p.days)
          for (final m in d.meals) '${m.dishId}:${m.portions}',
      ].join(',');
      expect(
        key(planFromLibrary(library, start: start, length: 7, swaps: swaps)),
        key(planFromLibrary(library, start: start, length: 7, swaps: swaps)),
      );
    });

    test('plannedMealOf finds the first planned meal of a dish', () {
      final plan = planFromLibrary(library, start: start, length: 7, swaps: swaps);
      expect(plannedMealOf(plan.days, 'cabbage-with-rice')?.step('eater'), 5);
      expect(plannedMealOf(plan.days, 'no-such-dish'), isNull);
    });
  });
}

// 0013 Q14: on the web the planner runs in time slices, yielding to the
// screen between them, without changing the result. PlannerRun, the async
// planMealsInSlices and LibraryPlanRun must give the plan of planMeals /
// planFromLibrary bit for bit, whatever the slice size.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

import '../tool/src/planner_bytes.dart';

int _s = 4242;
int _next(int n) {
  _s = (_s * 48271) % 2147483647;
  return _s % n;
}

/// A generated input: up to 14 days, 5..64 recipes, one or two meals, caps,
/// limits, fast days and use-soon items, so both the exhaustive and the
/// large-neighbourhood paths run.
PlannerInput _case() {
  final days = 1 + _next(14);
  return PlannerInput(
    days: days,
    startWeekday: 1 + _next(7),
    recipes: [
      for (var i = 0; i < 5 + _next(60); i++)
        PlannerRecipe(
          id: 'r$i',
          meals: {MealSlot.dinner, if (_next(2) == 0) MealSlot.lunch},
          minutes: 10 + _next(100),
          costBani: _next(10) == 0 ? null : 300 + _next(4000),
          nutrients: {'energy_kcal': 300 + _next(700), 'protein_g': _next(60), 'salt_mg': _next(3000)},
          allergens: {if (_next(4) == 0) 'milk'},
          fast: RecipeFast.values[_next(4)],
          preference: _next(7) - 3,
          varietyKey: 'k${_next(5)}',
          useSoon: {if (_next(4) == 0) 'spinach'},
        ),
    ],
    meals: _next(3) == 0 ? const [MealSlot.dinner, MealSlot.lunch] : const [MealSlot.dinner],
    cookingSessionsPerWeek: _next(8),
    eaters: [
      EaterRules(
        id: 'a',
        allergens: {if (_next(2) == 0) 'milk'},
        fastDays: {
          for (var d = 0; d < days; d++)
            if (_next(4) == 0) d: RecipeFast.values[_next(3)],
        },
        dailyMax: {if (_next(3) == 0) 'salt_mg': 2000 + _next(3000)},
        mainMealEnergy: 500 + _next(400),
      ),
    ],
    goals: const [
      NutrientGoal(id: 'energy_kcal', min: 500, max: 750),
      NutrientGoal(id: 'protein_g', min: 25, max: 45),
    ],
    useSoonItems: {'spinach': _next(days)},
    seed: _next(1000000),
  );
}

void main() {
  group('PlannerRun', () {
    test('every slice size gives the plan of planMeals, bit for bit (80 cases)', () {
      var sliced = 0;
      for (var c = 0; c < 80; c++) {
        final input = _case();
        final whole = plannerResultText(planMeals(input));
        for (final size in [1, 7, 100, defaultSliceEvaluations, maxSafeInteger]) {
          final run = PlannerRun(input);
          var slices = 1;
          while (!run.step(evaluations: size)) {
            slices++;
          }
          if (slices > 1) sliced++;
          expect(plannerResultText(run.result), whole, reason: 'case $c, slices of $size');
        }
      }
      expect(sliced, greaterThan(80), reason: 'most runs really were cut into slices');
    });

    test('a slice stops after the evaluations asked for, overrunning by one search step at most', () {
      for (var c = 0; c < 20; c++) {
        final input = _case();
        final run = PlannerRun(input);
        var before = run.evaluations;
        while (!run.step(evaluations: 10)) {
          final made = run.evaluations - before;
          expect(made, greaterThanOrEqualTo(10));
          expect(made, lessThanOrEqualTo(10 + input.tuning.exactLimit + input.tuning.dayEnumLimit));
          before = run.evaluations;
        }
      }
    });

    test('the result is not there before the run is done; a done run stays done', () {
      final input = _case();
      final run = PlannerRun(input);
      if (!run.step(evaluations: 1)) {
        expect(run.done, isFalse);
        expect(() => run.result, throwsStateError);
      }
      while (!run.step()) {}
      final first = plannerResultText(run.result);
      expect(run.step(), isTrue);
      expect(plannerResultText(run.result), first);
    });

    test('out-of-range input throws when the run is started, as planMeals does', () {
      expect(() => PlannerRun(const PlannerInput(days: 0, startWeekday: 1, recipes: [])), throwsArgumentError);
    });

    test('planMealsInSlices pauses between slices and gives the same plan', () async {
      for (var c = 0; c < 20; c++) {
        final input = _case();
        var pauses = 0;
        final result = await planMealsInSlices(
          input,
          sliceEvaluations: 20,
          pause: () async {
            pauses++;
          },
        );
        expect(plannerResultText(result), plannerResultText(planMeals(input)), reason: 'case $c');
        final run = PlannerRun(input);
        var expected = 0;
        while (!run.step(evaluations: 20)) {
          expected++;
        }
        expect(pauses, expected, reason: 'one pause between two slices');
      }
    });
  });

  group('LibraryPlanRun on the public catalogue', () {
    Map<String, dynamic> json(String name) =>
        jsonDecode(File('../../app/assets/data/$name').readAsStringSync()) as Map<String, dynamic>;
    final library = RecipeLibrary(
      foods: FoodTable.fromJson(json('foods.json')),
      shop: ShopCatalog.fromJson(json('shop.json')),
      public: RecipePack.fromJson(json('recipes.json')),
    );
    const three = [MealSlot.dinner, MealSlot.breakfast, MealSlot.lunch];

    test('in slices, the same plan and days as planFromLibrary (7 and 14 days, dinner and 3 meals)', () async {
      for (final (length, meals) in [
        (7, const [MealSlot.dinner]),
        (14, const [MealSlot.dinner]),
        (7, three),
      ]) {
        for (final start in [DateTime.utc(2026, 12, 16), DateTime.utc(2027, 3, 1)]) {
          const rules = DietRules(fasting: Fasting.orthodoxStrict);
          final whole = planFromLibrary(library, start: start, length: length, rules: rules, meals: meals);
          var pauses = 0;
          final sliced = await startLibraryPlan(library, start: start, length: length, rules: rules, meals: meals)
              .inSlices(
                sliceEvaluations: 200,
                pause: () async {
                  pauses++;
                },
              );
          // The whole-plan enumeration (small candidate products) is one step.
          if (!whole.result!.exact) expect(pauses, greaterThan(0), reason: 'more than one slice of 200');
          expect(plannerResultText(sliced!.result!), plannerResultText(whole.result!));
          expect(sliced.planned, whole.planned);
          expect(
            [for (final d in sliced.days) d.meals.map((m) => m.dishId).join(',')],
            [for (final d in whole.days) d.meals.map((m) => m.dishId).join(',')],
          );
        }
      }
    });

    test('edge cases (seeds at both ends, locks, empty pool, fast days, diets, leftovers): '
        'slices of one evaluation give the same plan', () {
      final lines = edgePlanLines(library);
      expect(lines.length, greaterThanOrEqualTo(34));
      for (var i = 0; i < lines.length; i += 2) {
        final whole = lines[i], sliced = lines[i + 1];
        final name = whole.substring(0, whole.indexOf(' '));
        expect(sliced, startsWith('$name-sliced '));
        expect(sliced.substring(sliced.indexOf(' ')), whole.substring(whole.indexOf(' ')), reason: name);
      }
      String plan(String name) => lines.firstWhere((l) => l.startsWith('$name '));
      // An empty pool gives empty slots, never an error or a dish.
      expect(plan('empty-pool'), isNot(contains(',cook,')));
      expect(plan('empty-pool'), contains('nothingFits'));
      // Locked days keep the person's dishes; a missing locked id is dropped.
      expect(plan('locked-days'), contains('locked'));
      expect(plan('locked-days'), isNot(contains('no-such-recipe')));
      expect(RegExp(',locked').allMatches(plan('all-locked')).length, 7);
      // Leftovers really ran in the leftover case.
      expect(plan('leftovers-3meals-floor'), contains(',leftover,'));
      // Every seed gives a full plan (a cook slot on the locked day 6 at least).
      for (final l in lines.where((l) => l.startsWith('seed='))) {
        expect(l, contains('6,dinner,cook,'));
      }
    });

    test('a cancelled run stops between slices and gives nothing', () async {
      var pauses = 0;
      final plan = await startLibraryPlan(library, start: DateTime.utc(2026, 12, 16), length: 14).inSlices(
        sliceEvaluations: 10,
        pause: () async {
          pauses++;
        },
        cancelled: () => pauses >= 2,
      );
      expect(plan, isNull);
      expect(pauses, 2);
    });
  });
}

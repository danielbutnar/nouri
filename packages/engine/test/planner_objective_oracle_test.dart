// An independent check of the planner's objective (phase 3 completeness
// critic, 2026-12-17). The release gate's "exact solver" is the planner's
// own exhaustive search, so a bug in its objective code would hit both
// sides. Here the objective is written again from its specification (the
// planner library's doc, 0013 Q7 and Q14), sharing no scoring code with
// `planner.dart`: an oracle that enumerates every assignment of the cooking
// slots by brute force, scores each one, and checks that
// - the objective the planner reports for its plan is the oracle's score of
//   that plan (the planner scores what it claims), and
// - no assignment beats the planner's plan on the oracle's score (on small
//   generated cases, and on 7-day dinner plans of the real catalogue).
//
// Scope: one eater with allergens and fast days, no daily upper limits, no
// locks, no use-soon items, leftovers off (as the app runs it). Those parts
// are covered by `planner_test.dart`'s independent hard-rule validator.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// One cooking slot of a plan: its day, its meal and whether it is the main meal.
typedef _Slot = ({int day, MealSlot meal, bool main});

class _Oracle {
  _Oracle(this.input) {
    final cooking = input.cookingDays ?? defaultCookingDays(input.days, input.cookingSessionsPerWeek);
    for (var d = 0; d < input.days; d++) {
      for (final (k, m) in input.meals.indexed) {
        if (k == 0 && !cooking.contains(d)) continue; // a free main meal is not a variable
        slots.add((day: d, meal: m, main: k == 0));
      }
    }
    final known = [for (final r in input.recipes) ?r.costBani];
    final dearest = known.isEmpty ? 0 : known.reduce(max);
    for (final r in input.recipes) {
      costOf[r.id] = r.costBani ?? dearest;
    }
    for (final s in slots) {
      candidates.add([
        for (final r in input.recipes)
          if (allowed(r, s)) r,
      ]);
    }
  }

  final PlannerInput input;
  final slots = <_Slot>[];
  final candidates = <List<PlannerRecipe>>[];
  final costOf = <String, int>{};

  bool allowed(PlannerRecipe r, _Slot s) {
    if (!r.meals.contains(s.meal)) return false;
    for (final e in input.eaters) {
      if (r.allergens.intersection(e.allergens).isNotEmpty) return false;
      final need = e.fastDays[s.day];
      // Strict ⊂ oil ⊂ fish ⊂ none: a dish fits a day whose fast is at least as loose.
      if (need != null && RecipeFast.values.indexOf(r.fast) > RecipeFast.values.indexOf(need)) return false;
    }
    return true;
  }

  bool weekday(int day) => ((input.startWeekday - 1 + day) % 7) < 5;

  int penalty(PlannerRecipe r) {
    var p = 0;
    for (final g in input.goals) {
      final v = r.nutrients[g.id];
      final int off;
      if (v == null) {
        off = g.missingPenalty;
      } else if (v < g.min) {
        off = g.min - v;
      } else if (v > g.max) {
        off = v - g.max;
      } else {
        off = 0;
      }
      p += off * g.weight;
    }
    return p;
  }

  static int floorDiv(int a, int b) => (a / b).floor();

  /// The objective of [plan] (a recipe or null per slot), higher is better.
  List<int> score(List<PlannerRecipe?> plan) {
    final t = input.tuning;
    var empty = 0;
    for (var i = 0; i < slots.length; i++) {
      if (plan[i] == null && candidates[i].isNotEmpty) empty++;
    }
    // Cap: the same variety key on more than maxRunDays days running (main meals).
    PlannerRecipe? mainOn(int day) {
      for (var i = 0; i < slots.length; i++) {
        if (slots[i].day == day && slots[i].main) return plan[i];
      }
      return null;
    }

    var run = 0;
    for (var d = t.maxRunDays; d < input.days; d++) {
      final key = mainOn(d)?.varietyKey ?? '';
      if (key.isEmpty) continue;
      var all = true;
      for (var b = 1; b <= t.maxRunDays; b++) {
        if (mainOn(d - b)?.varietyKey != key) all = false;
      }
      if (all) run++;
    }
    // Cap: the same recipe twice in a day or on two days running.
    var repeat = 0;
    var sameInWindow = 0;
    var sameKeyNextDay = 0;
    for (var i = 0; i < slots.length; i++) {
      for (var j = i + 1; j < slots.length; j++) {
        final a = plan[i], b = plan[j];
        if (a == null || b == null) continue;
        final gap = (slots[j].day - slots[i].day).abs();
        if (a.id == b.id && gap <= 1) repeat++;
        if (a.id == b.id && gap < t.repeatWindowDays) sameInWindow++;
        if (slots[i].main && slots[j].main && gap == 1 && a.varietyKey.isNotEmpty && a.varietyKey == b.varietyKey) {
          sameKeyNextDay++;
        }
      }
    }
    var nutrients = 0, weeknight = 0, budget = 0, time = 0, preferences = 0;
    for (var i = 0; i < slots.length; i++) {
      final r = plan[i];
      if (r == null) continue;
      nutrients -= penalty(r);
      if (slots[i].main && weekday(slots[i].day) && r.minutes > t.weeknightMaxMinutes) weeknight--;
      budget -= costOf[r.id]!;
      time -= r.minutes;
      preferences += r.preference;
    }
    final raw = {
      'nutrients': nutrients,
      'weeknightTime': weeknight,
      'useSoon': 0,
      'budget': budget,
      'time': time,
      'preferences': preferences,
      'variety': -sameInWindow - sameKeyNextDay,
    };
    final caps = {'varietyRun': run, 'repeatNextDay': repeat};
    return [
      -empty,
      for (final c in t.relaxOrder.reversed) -caps[c]!,
      for (final tier in t.tiers) floorDiv(raw[tier.id]! * tier.weight, tier.band),
    ];
  }

  static int compare(List<int> a, List<int> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return a[i].compareTo(b[i]);
    }
    return 0;
  }

  /// The best score over every assignment (each slot: a candidate or empty).
  List<int> best() {
    List<int>? top;
    final plan = List<PlannerRecipe?>.filled(slots.length, null);
    void go(int i) {
      if (i == slots.length) {
        final s = score(plan);
        if (top == null || compare(s, top!) > 0) top = s;
        return;
      }
      for (final r in [...candidates[i], null]) {
        plan[i] = r;
        go(i + 1);
      }
      plan[i] = null;
    }

    go(0);
    return top!;
  }

  /// The planner's plan as the oracle's assignment.
  List<PlannerRecipe?> fromResult(PlannerResult result) {
    final byId = {for (final r in input.recipes) r.id: r};
    return [
      for (final s in slots)
        () {
          final planned = result.slots.singleWhere((p) => p.day == s.day && p.meal == s.meal);
          expect(planned.kind, anyOf(SlotKind.cook, SlotKind.empty));
          return planned.recipeId == null ? null : byId[planned.recipeId]!;
        }(),
    ];
  }
}

PlannerInput _generated(Random rng) {
  final days = 2 + rng.nextInt(3);
  final meals = rng.nextBool() ? const [MealSlot.dinner] : const [MealSlot.dinner, MealSlot.breakfast];
  const keys = ['', 'chicken', 'pork', 'beans'];
  final recipes = [
    for (var i = 0; i < 3 + rng.nextInt(3); i++)
      PlannerRecipe(
        id: 'r$i',
        meals: _mealsOf(rng),
        minutes: 10 + rng.nextInt(80),
        costBani: rng.nextInt(5) == 0 ? null : 300 + rng.nextInt(2500),
        nutrients: {
          if (rng.nextInt(8) != 0) 'energy_kcal': 200 + rng.nextInt(800),
          if (rng.nextInt(8) != 0) 'protein_g': 5 + rng.nextInt(60),
        },
        allergens: {if (rng.nextInt(4) == 0) 'milk'},
        fast: RecipeFast.values[rng.nextInt(4)],
        preference: rng.nextInt(5) - 2,
        varietyKey: keys[rng.nextInt(keys.length)],
      ),
  ];
  return PlannerInput(
    days: days,
    startWeekday: 1 + rng.nextInt(7),
    meals: meals,
    cookingDays: {
      for (var d = 0; d < days; d++)
        if (rng.nextInt(3) != 0) d,
    },
    recipes: recipes,
    eaters: [
      EaterRules(
        id: 'eater',
        allergens: {if (rng.nextBool()) 'milk'},
        fastDays: {
          for (var d = 0; d < days; d++)
            if (rng.nextInt(3) == 0) d: RecipeFast.values[rng.nextInt(3)],
        },
        minQuarters: 4,
        maxQuarters: 4,
      ),
    ],
    goals: const [
      NutrientGoal(id: 'energy_kcal', min: 450, max: 850),
      NutrientGoal(id: 'protein_g', min: 20, max: 60, weight: 10),
    ],
    seed: rng.nextInt(1000000),
  );
}

void main() {
  test('generated small cases: the planner scores what it claims, and nothing beats it', () {
    final rng = Random(20261217);
    var checked = 0;
    for (var n = 0; n < 200; n++) {
      final generated = _generated(rng);
      final input = PlannerInput(
        days: generated.days,
        startWeekday: generated.startWeekday,
        meals: generated.meals,
        cookingDays: generated.cookingDays,
        recipes: generated.recipes,
        eaters: generated.eaters,
        goals: generated.goals,
        seed: generated.seed,
        tuning: _withExactLimit(1000000),
      );
      final oracle = _Oracle(input);
      var product = 1;
      for (final c in oracle.candidates) {
        product *= c.length + 1;
      }
      if (product > 200000) continue;
      final result = planMeals(input);
      expect(result.exact, isTrue, reason: 'case $n is small enough for the planner\'s exact search');
      final mine = oracle.score(oracle.fromResult(result));
      expect(result.objective, mine, reason: 'case $n: the reported objective is the oracle\'s score of the plan');
      expect(_Oracle.compare(oracle.best(), mine), 0, reason: 'case $n: an assignment beats the plan');
      checked++;
    }
    expect(checked, greaterThan(150));
  });

  test('generated cases with the exact search off: the reported objective is still the oracle\'s score', () {
    final rng = Random(17);
    for (var n = 0; n < 100; n++) {
      final input = _generated(rng);
      final heuristic = PlannerInput(
        days: input.days,
        startWeekday: input.startWeekday,
        meals: input.meals,
        cookingDays: input.cookingDays,
        recipes: input.recipes,
        eaters: input.eaters,
        goals: input.goals,
        seed: input.seed,
        tuning: _withExactLimit(0),
      );
      final oracle = _Oracle(heuristic);
      final result = planMeals(heuristic);
      expect(result.exact, isFalse);
      expect(result.objective, oracle.score(oracle.fromResult(result)), reason: 'case $n');
    }
  });

  test('the real catalogue, 7-day dinner plans: equal to the oracle\'s brute-force best', () {
    Map<String, dynamic> json(String name) =>
        jsonDecode(File('../../app/assets/data/$name').readAsStringSync()) as Map<String, dynamic>;
    final library = RecipeLibrary(
      foods: FoodTable.fromJson(json('foods.json')),
      shop: ShopCatalog.fromJson(json('shop.json')),
      public: RecipePack.fromJson(json('recipes.json')),
    );
    final recipes = [
      for (final id in library.recipes.keys)
        // The app's main-meal salt limit is a hard rule outside the planner;
        // the oracle sees the same candidates by leaving those out here.
        if (library.saltAllows(id)) library.plannerRecipe(id),
    ];
    for (final (start, fast) in [
      (DateTime.utc(2026, 12, 14), null),
      (DateTime.utc(2027, 3, 1), RecipeFast.oil),
      (DateTime.utc(2027, 6, 7), RecipeFast.fish),
    ]) {
      final input = PlannerInput(
        days: 7,
        startWeekday: start.weekday,
        recipes: recipes,
        eaters: [
          EaterRules(
            id: 'eater',
            fastDays: {
              if (fast != null) ...{for (var d = 0; d < 7; d += 2) d: fast},
            },
            minQuarters: 4,
            maxQuarters: 4,
          ),
        ],
        goals: mainMealGoals,
        seed: start.year * 10000 + start.month * 100 + start.day,
      );
      final oracle = _Oracle(input);
      expect(oracle.slots.length, 3, reason: '3 cooking evenings in 7 days');
      final result = planMeals(input);
      final mine = oracle.score(oracle.fromResult(result));
      expect(result.objective, mine, reason: '$start');
      expect(_Oracle.compare(oracle.best(), mine), 0, reason: '$start: an assignment beats the plan');
    }
  }, timeout: const Timeout(Duration(minutes: 5)));
}

Set<MealSlot> _mealsOf(Random rng) {
  final m = {if (rng.nextInt(6) != 0) MealSlot.dinner, if (rng.nextInt(3) == 0) MealSlot.breakfast};
  return m.isEmpty ? {MealSlot.dinner} : m;
}

PlannerTuning _withExactLimit(int limit) {
  const t = defaultPlannerTuning;
  return PlannerTuning(
    tiers: t.tiers,
    relaxOrder: t.relaxOrder,
    maxRunDays: t.maxRunDays,
    repeatWindowDays: t.repeatWindowDays,
    weeknightMaxMinutes: t.weeknightMaxMinutes,
    energyNutrient: t.energyNutrient,
    lowCoverage: t.lowCoverage,
    leftoversEnabled: t.leftoversEnabled,
    fridgeDays: t.fridgeDays,
    riceDays: t.riceDays,
    iterationBudget: t.iterationBudget,
    exactLimit: limit,
    dayEnumLimit: t.dayEnumLimit,
  );
}

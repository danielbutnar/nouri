// Prints a fingerprint of generated plans, so the VM and the web build can be
// compared (0013 Q14: byte-identical plans on every platform).
//
//   dart run tool/planner_fingerprint.dart
//   dart compile js tool/planner_fingerprint.dart -o /tmp/fp.js && node /tmp/fp.js
//
// Both must print the same lines. (print, not dart:io, so it also compiles to JS.)
// ignore_for_file: avoid_print
import 'package:engine/engine.dart';

int _s = 12345;
int _next(int n) {
  _s = (_s * 48271) % 2147483647;
  return _s % n;
}

void main() {
  var all = 0;
  for (var c = 0; c < 60; c++) {
    final days = 1 + _next(14);
    final recipes = [
      for (var i = 0; i < 5 + _next(60); i++)
        PlannerRecipe(
          id: 'r$i',
          meals: {MealSlot.dinner, if (_next(2) == 0) MealSlot.lunch},
          minutes: 10 + _next(100),
          costBani: _next(10) == 0 ? null : 300 + _next(4000),
          nutrients: {'energy_kcal': 300 + _next(700), 'protein_g': _next(60), 'salt_mg': _next(3000)},
          allergens: {if (_next(4) == 0) 'milk'},
          fast: RecipeFast.values[_next(4)],
          pregnancySafe: _next(5) > 0,
          containsRice: _next(5) == 0,
          preference: _next(7) - 3,
          varietyKey: 'k${_next(5)}',
          useSoon: {if (_next(4) == 0) 'spinach'},
        ),
    ];
    final input = PlannerInput(
      days: days,
      startWeekday: 1 + _next(7),
      recipes: recipes,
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
        const EaterRules(id: 'b', mainMealEnergy: 750),
      ],
      goals: const [
        NutrientGoal(id: 'energy_kcal', min: 500, max: 750),
        NutrientGoal(id: 'protein_g', min: 25, max: 45),
      ],
      useSoonItems: {'spinach': _next(days)},
      seed: _next(1000000),
    );
    final plan = planMeals(input);
    final text = [
      for (final s in plan.slots)
        '${s.day}.${s.meal.name}.${s.kind.name}.${s.recipeId}.${[for (final e in s.portions.entries) '${e.key}${e.value}'].join()}.${[for (final r in s.reasons) r.name].join(',')}',
    ].join('|');
    final h = seedHash(c, text);
    all = (all * 131 + h) % seedPrime;
    print('$c ${plan.objective.join(',')} ${plan.iterations} ${plan.evaluations} $h');
  }
  print('all $all');
}

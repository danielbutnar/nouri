// The planner gate set as text, for comparing the plans of the Dart VM and
// the JavaScript build byte for byte (0013 Q14: every platform makes the
// same plan). Pure Dart (no dart:io), so it also compiles to JavaScript.
import 'package:engine/engine.dart';

/// Every field of [r] as one line: slots (day, meal, kind, recipe,
/// portions, use-soon items, reasons, leftover day), then the objective and
/// the search counters. Integers only.
String plannerResultText(PlannerResult r) => [
  for (final s in r.slots)
    [
      s.day,
      s.meal.name,
      s.kind.name,
      s.recipeId ?? '-',
      [for (final e in s.portions.entries) '${e.key}=${e.value}'].join('+'),
      s.usesSoon.join('+'),
      [for (final x in s.reasons) x.name].join('+'),
      s.leftoverFromDay ?? '-',
    ].join(','),
  'objective=${r.objective.join(',')}',
  'iterations=${r.iterations}',
  'evaluations=${r.evaluations}',
  'exact=${r.exact}',
  'max=${r.maxIntermediate}',
].join('|');

/// The plans of the gate set (the dates and diet rules of `measureGates`):
/// per date a 7-day dinner plan, a 14-day one, a 7-day plan of 3 meals (also
/// run in slices of 50 evaluations, which must give the same line) and the
/// exact solver's 7-day plan. One line per plan.
List<String> gatePlanLines(RecipeLibrary library, {required int dates, PlannerTuning? exact}) {
  final lines = <String>[];
  for (var k = 0; k < dates; k++) {
    final start = DateTime.utc(2026, 12, 16).add(Duration(days: 15 * k));
    final rules = k.isOdd ? const DietRules(fasting: Fasting.orthodoxStrict) : DietRules.none;
    final date = start.toIso8601String().substring(0, 10);
    String text(LibraryPlan p) => plannerResultText(p.result!);
    lines
      ..add('$date d7 ${text(planFromLibrary(library, start: start, length: 7, rules: rules))}')
      ..add('$date d14 ${text(planFromLibrary(library, start: start, length: 14, rules: rules))}');
    const three = [MealSlot.dinner, MealSlot.breakfast, MealSlot.lunch];
    lines.add('$date d7x3 ${text(planFromLibrary(library, start: start, length: 7, rules: rules, meals: three))}');
    final sliced = startLibraryPlan(library, start: start, length: 7, rules: rules, meals: three);
    while (!sliced.step(evaluations: 50)) {}
    lines.add('$date d7x3-sliced ${text(sliced.plan)}');
    if (exact != null) {
      lines.add('$date exact ${text(planFromLibrary(library, start: start, length: 7, rules: rules, tuning: exact))}');
    }
  }
  return lines;
}

/// The planner tuning with leftovers on (off in the knowledge file today), so
/// the leftover stage runs in the byte comparison too.
PlannerTuning leftoverTuning([PlannerTuning base = defaultPlannerTuning]) => PlannerTuning(
  tiers: base.tiers,
  relaxOrder: base.relaxOrder,
  maxRunDays: base.maxRunDays,
  repeatWindowDays: base.repeatWindowDays,
  weeknightMaxMinutes: base.weeknightMaxMinutes,
  energyNutrient: base.energyNutrient,
  lowCoverage: base.lowCoverage,
  leftoversEnabled: true,
  fridgeDays: base.fridgeDays,
  riceDays: base.riceDays,
  iterationBudget: base.iterationBudget,
  exactLimit: base.exactLimit,
  dayEnumLimit: base.dayEnumLimit,
);

/// Edge cases for determinism (review of the Q14 gates, 2026-12-17): seeds
/// at both ends of their range, locked days, an empty pool, fast days,
/// vegan and vegetarian people, coeliac disease, a pregnant eater, leftovers
/// on, and every one of them also run in slices of one evaluation, which
/// must give the same line. One line per plan.
List<String> edgePlanLines(RecipeLibrary library) {
  final lines = <String>[];
  final ids = library.recipes.keys.toList();
  final dinners = [
    for (final id in ids)
      if (library.plannerRecipe(id).meals.contains(MealSlot.dinner)) id,
  ];
  const three = [MealSlot.dinner, MealSlot.breakfast, MealSlot.lunch];
  final easter = DateTime.utc(2027, 4, 19); // Orthodox Lent, Holy Week
  final start = DateTime.utc(2026, 12, 16);

  String text(PlannerResult r) => plannerResultText(r);
  void both(String name, LibraryPlanRun Function() make) {
    final whole = make().complete();
    final sliced = make();
    while (!sliced.step(evaluations: 1)) {}
    lines
      ..add('$name ${text(whole.result!)}')
      ..add('$name-sliced ${text(sliced.plan.result!)}');
  }

  final cases = <String, LibraryPlanRun Function()>{
    'vegan-7': () => startLibraryPlan(
      library,
      start: start,
      length: 7,
      rules: const DietRules(eatingPattern: EatingPattern.vegan),
    ),
    'vegan-3meals-lent': () => startLibraryPlan(
      library,
      start: easter,
      length: 7,
      meals: three,
      rules: const DietRules(eatingPattern: EatingPattern.vegan, fasting: Fasting.orthodoxMonastic),
    ),
    'vegetarian-coeliac-14': () => startLibraryPlan(
      library,
      start: start,
      length: 14,
      rules: const DietRules(eatingPattern: EatingPattern.vegetarian, conditions: {Condition.coeliacDisease}),
    ),
    'pregnant-lent-14': () => startLibraryPlan(
      library,
      start: easter,
      length: 14,
      pregnant: true,
      rules: const DietRules(fasting: Fasting.orthodoxGeneral),
    ),
    'empty-pool': () => startLibraryPlan(library, start: start, length: 7, allows: (_) => false),
    'one-recipe-pool': () =>
        startLibraryPlan(library, start: start, length: 14, meals: three, allows: (id) => id == dinners.first),
    'locked-days': () => startLibraryPlan(
      library,
      start: start,
      length: 7,
      swaps: {
        0: {MealSlot.dinner: dinners[0]},
        1: {MealSlot.dinner: dinners[0]},
        3: {MealSlot.dinner: dinners[dinners.length ~/ 2]},
      },
      planned: {
        2: {MealSlot.dinner: ''},
        4: {MealSlot.dinner: dinners.last},
        5: {MealSlot.dinner: 'no-such-recipe'},
      },
    ),
    'all-locked': () => startLibraryPlan(
      library,
      start: start,
      length: 7,
      swaps: {
        for (var d = 0; d < 7; d++) d: {MealSlot.dinner: dinners[d * 3 % dinners.length]},
      },
    ),
    // The app's other slot sets (0013 Q2, 2026-12-17): lunch as the main
    // meal, the other main meal added, breakfasts, whole days with either
    // main meal, a strict fast and a household with a child.
    'lunch-main-14': () => startLibraryPlan(library, start: start, length: 14, meals: const [MealSlot.lunch]),
    'dinner-lunch-7': () =>
        startLibraryPlan(library, start: start, length: 7, meals: const [MealSlot.dinner, MealSlot.lunch]),
    'lunch-dinner-breakfast-strict-7': () => startLibraryPlan(
      library,
      start: start,
      length: 7,
      meals: const [MealSlot.lunch, MealSlot.dinner, MealSlot.breakfast],
      rules: const DietRules(fasting: Fasting.orthodoxStrict),
    ),
    'whole-days-household-14': () => startLibraryPlan(
      library,
      start: start,
      length: 14,
      meals: const [MealSlot.dinner, MealSlot.lunch, MealSlot.breakfast],
      eaters: const [
        LibraryEater(id: 'adult', age: 40, dailyEnergyFloor: 1500),
        LibraryEater(id: 'child', age: 6, shareQuarters: 2),
      ],
    ),
    'leftovers-3meals-floor': () => startLibraryPlan(
      library,
      start: start,
      length: 7,
      meals: three,
      dailyEnergyFloor: 1200,
      tuning: leftoverTuning(),
    ),
  };
  for (final MapEntry(key: name, value: make) in cases.entries) {
    both(name, make);
  }

  // Seeds at both ends of their range, on the catalogue's dinner recipes.
  final recipes = [for (final id in dinners) library.plannerRecipe(id)];
  for (final seed in [0, 1, -1, 2147483646, 2147483647, -2147483648, maxSafeInteger, -maxSafeInteger]) {
    final input = PlannerInput(
      days: 14,
      startWeekday: DateTime.thursday,
      recipes: recipes,
      eaters: [
        EaterRules(
          id: 'a',
          fastDays: {for (var d = 0; d < 14; d += 3) d: RecipeFast.values[d % RecipeFast.values.length]},
          mainMealEnergy: 650,
        ),
      ],
      goals: mainMealGoals,
      locked: {
        6: {MealSlot.dinner: dinners[1]},
      },
      seed: seed,
    );
    final run = PlannerRun(input);
    while (!run.step(evaluations: 1)) {}
    lines
      ..add('seed=$seed ${text(planMeals(input))}')
      ..add('seed=$seed-sliced ${text(run.result)}');
  }
  return lines;
}

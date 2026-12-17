import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// A small deterministic generator for test cases (Park–Miller, modulo a prime).
class _Rng {
  _Rng(int seed) : _s = seed % 2147483646 + 1;
  int _s;
  int next(int n) {
    _s = (_s * 48271) % 2147483647;
    return _s % n;
  }

  bool chance(int percent) => next(100) < percent;
}

PlannerRecipe _r(
  String id, {
  int minutes = 30,
  int? cost = 1000,
  int kcal = 600,
  Set<String> allergens = const {},
  Set<String> foods = const {},
  RecipeFast fast = RecipeFast.none,
  bool pregnancySafe = true,
  bool rice = false,
  int preference = 0,
  String key = '',
  Set<String> useSoon = const {},
  Set<MealSlot> meals = const {MealSlot.dinner},
  Map<String, int>? nutrients,
}) => PlannerRecipe(
  id: id,
  meals: meals,
  minutes: minutes,
  costBani: cost,
  nutrients: nutrients ?? {'energy_kcal': kcal, 'protein_g': kcal ~/ 20, 'salt_mg': 1500},
  allergens: allergens,
  foods: foods,
  fast: fast,
  pregnancySafe: pregnancySafe,
  containsRice: rice,
  preference: preference,
  varietyKey: key,
  useSoon: useSoon,
);

PlannerTuning _tuning({bool leftovers = false, int exactLimit = 4096, int dayEnumLimit = 512, int budget = 400}) =>
    PlannerTuning(
      tiers: defaultPlannerTuning.tiers,
      relaxOrder: defaultPlannerTuning.relaxOrder,
      maxRunDays: defaultPlannerTuning.maxRunDays,
      repeatWindowDays: defaultPlannerTuning.repeatWindowDays,
      weeknightMaxMinutes: defaultPlannerTuning.weeknightMaxMinutes,
      energyNutrient: defaultPlannerTuning.energyNutrient,
      lowCoverage: defaultPlannerTuning.lowCoverage,
      leftoversEnabled: leftovers,
      fridgeDays: defaultPlannerTuning.fridgeDays,
      riceDays: defaultPlannerTuning.riceDays,
      iterationBudget: budget,
      exactLimit: exactLimit,
      dayEnumLimit: dayEnumLimit,
    );

final _recipes = [
  for (var i = 0; i < 12; i++)
    _r(
      'r${i.toString().padLeft(2, '0')}',
      minutes: 20 + 10 * (i % 5),
      cost: 800 + 150 * (i % 7),
      kcal: 450 + 40 * (i % 6),
      key: ['legume', 'fish', 'poultry', 'veg'][i % 4],
      fast: RecipeFast.values[i % 4],
      allergens: i % 3 == 0 ? {'milk'} : {},
    ),
];

/// Independent check of every hard rule on a result (not the engine's own predicate).
List<String> _violations(PlannerInput input, PlannerResult result) {
  final byId = {for (final r in input.recipes) r.id: r};
  final problems = <String>[];
  final sums = <(int, String, String), int>{};
  for (final s in result.slots) {
    if (s.kind == SlotKind.free || s.kind == SlotKind.empty) {
      if (s.recipeId != null) problems.add('day ${s.day}: ${s.kind} with a dish');
      continue;
    }
    final r = byId[s.recipeId]!;
    if (!r.meals.contains(s.meal)) problems.add('day ${s.day}: ${r.id} not a ${s.meal.name}');
    for (final e in input.eaters) {
      if (e.neverAgain.contains(r.id)) problems.add('day ${s.day}: never-again ${r.id} for ${e.id}');
      if (r.allergens.intersection(e.allergens).isNotEmpty) problems.add('day ${s.day}: allergen for ${e.id}');
      if (r.foods.intersection(e.avoidFoods).isNotEmpty) problems.add('day ${s.day}: avoided food for ${e.id}');
      if (e.pregnant && !r.pregnancySafe) problems.add('day ${s.day}: not pregnancy-safe for ${e.id}');
      final fast = e.fastDays[s.day];
      if (fast != null && r.fast.index > fast.index) problems.add('day ${s.day}: breaks the ${fast.name} fast');
      final q = s.portions[e.id];
      if (q == null || q < e.minQuarters || q > e.maxQuarters) problems.add('day ${s.day}: portion $q for ${e.id}');
      for (final id in e.dailyMax.keys) {
        final v = r.nutrients[id];
        if (v == null) {
          problems.add('day ${s.day}: unknown $id under a limit');
        } else {
          sums[(s.day, e.id, id)] = (sums[(s.day, e.id, id)] ?? 0) + v * (q ?? 4);
        }
      }
    }
  }
  for (final MapEntry(key: (day, eater, id), value: sum) in sums.entries) {
    final max = input.eaters.firstWhere((e) => e.id == eater).dailyMax[id]!;
    if (sum > max * 4) problems.add('day $day: $id over the limit for $eater');
  }
  return problems;
}

/// The best objective by brute force over every cooking slot's options
/// (each recipe passing the test's own hard filter, or empty).
List<int> _bruteForce(PlannerInput input) {
  final cook = plannerCookSlots(input);
  final options = [
    for (final (day, meal) in cook)
      [
        for (final r in input.recipes)
          if (r.meals.contains(meal) &&
              input.eaters.every(
                (e) =>
                    r.allergens.intersection(e.allergens).isEmpty &&
                    !e.neverAgain.contains(r.id) &&
                    (e.fastDays[day] == null || r.fast.index <= e.fastDays[day]!.index),
              ))
            r.id,
        null,
      ],
  ];
  final scorer = PlannerScorer(input);
  List<int>? best;
  final pick = List<String?>.filled(cook.length, null);
  void walk(int k) {
    if (k == cook.length) {
      final assignment = <int, Map<MealSlot, String>>{};
      for (final (i, (day, meal)) in cook.indexed) {
        if (pick[i] != null) (assignment[day] ??= {})[meal] = pick[i]!;
      }
      final s = scorer.score(assignment);
      if (best == null || compareObjective(s, best!) > 0) best = s;
      return;
    }
    for (final o in options[k]) {
      pick[k] = o;
      walk(k + 1);
    }
  }

  walk(0);
  return best!;
}

PlannerInput _randomCase(
  _Rng rng, {
  required int days,
  required int recipes,
  PlannerTuning? tuning,
  bool extreme = false,
}) {
  final v = extreme ? maxPlannerValue : 1000;
  final list = [
    for (var i = 0; i < recipes; i++)
      _r(
        'x$i',
        minutes: extreme ? maxPlannerValue : 10 + rng.next(80),
        cost: rng.chance(15) ? null : rng.next(v) + 1,
        nutrients: {
          'energy_kcal': extreme ? maxPlannerValue : 300 + rng.next(600),
          if (!rng.chance(10)) 'protein_g': rng.next(extreme ? v : 60),
          'salt_mg': rng.next(extreme ? v : 3000),
        },
        allergens: {if (rng.chance(30)) 'milk', if (rng.chance(20)) 'gluten'},
        foods: {if (rng.chance(20)) 'pork'},
        fast: RecipeFast.values[rng.next(4)],
        pregnancySafe: rng.chance(80),
        rice: rng.chance(20),
        preference: extreme ? -maxPlannerValue : rng.next(5) - 2,
        key: ['a', 'b', 'c'][rng.next(3)],
        useSoon: {if (rng.chance(30)) 'spinach', if (rng.chance(20)) 'cabbage'},
        meals: {MealSlot.dinner, if (rng.chance(50)) MealSlot.lunch},
      ),
  ];
  final eaters = [
    EaterRules(
      id: 'ana',
      allergens: {if (rng.chance(50)) 'milk'},
      avoidFoods: {if (rng.chance(30)) 'pork'},
      neverAgain: {if (rng.chance(30)) 'x0'},
      pregnant: rng.chance(30),
      fastDays: {
        for (var d = 0; d < days; d++)
          if (rng.chance(30)) d: RecipeFast.values[rng.next(3)],
      },
      dailyMax: {if (rng.chance(40)) 'salt_mg': extreme ? maxPlannerValue : 1500 + rng.next(3000)},
      mainMealEnergy: rng.chance(70) ? 500 + rng.next(300) : null,
      minQuarters: rng.chance(20) ? 4 : 3,
    ),
    if (rng.chance(50)) EaterRules(id: 'bogdan', allergens: {if (rng.chance(30)) 'gluten'}, mainMealEnergy: 700),
  ];
  return PlannerInput(
    days: days,
    startWeekday: 1 + rng.next(7),
    recipes: list,
    eaters: eaters,
    meals: rng.chance(25) ? const [MealSlot.dinner, MealSlot.lunch] : const [MealSlot.dinner],
    cookingSessionsPerWeek: rng.next(8),
    goals: [
      NutrientGoal(id: 'energy_kcal', min: 500, max: 750, weight: extreme ? maxGoalWeight : 1),
      if (rng.chance(50)) NutrientGoal(id: 'protein_g', min: 25, max: 45, weight: extreme ? maxGoalWeight : 2),
    ],
    useSoonItems: {if (rng.chance(60)) 'spinach': rng.next(days), if (rng.chance(40)) 'cabbage': rng.next(days)},
    seed: rng.next(1000),
    tuning: tuning ?? defaultPlannerTuning,
  );
}

void main() {
  group('seed hash', () {
    test('is fixed by the engine, not by the platform', () {
      expect(seedHash(0, ''), 0);
      expect(seedHash(0, 'a'), 98);
      expect(seedHash(0, 'ab'), (98 * 131 + 99) % seedPrime);
      expect(seedHash(1, 'ciorba'), seedHash(1, 'ciorba'));
      expect(seedHash(1, 'ciorba'), isNot(seedHash(2, 'ciorba')));
      expect(seedHash(-5, 'x'), seedHash(seedPrime - 5, 'x'));
      expect(seedHashInt(3, 4), isNot(seedHashInt(3, 5)));
    });

    test('stays in range for long text and extreme seeds', () {
      final long = List.filled(5000, '\u{FFFF}').join();
      for (final seed in [maxSafeInteger, -maxSafeInteger, 0, 123456789]) {
        final h = seedHash(seed, long);
        expect(h, inInclusiveRange(0, seedPrime - 1));
        expect(seedHashInt(seed, maxSafeInteger), inInclusiveRange(0, seedPrime - 1));
      }
      // The largest intermediate: (p - 1) * 131 + 65536 + 1.
      expect((seedPrime - 1) * 131 + 65537, lessThan(maxSafeInteger));
    });
  });

  group('tuning', () {
    test('the knowledge file equals the default the engine mirrors', () {
      final file = File('../../knowledge/planning/planner.json');
      final tuning = PlannerTuning.fromJson(jsonDecode(file.readAsStringSync()) as Map<String, Object?>);
      final d = defaultPlannerTuning;
      expect(
        [for (final t in tuning.tiers) (t.id, t.weight, t.band)],
        [for (final t in d.tiers) (t.id, t.weight, t.band)],
      );
      expect(tuning.relaxOrder, d.relaxOrder);
      expect(
        [
          tuning.maxRunDays,
          tuning.repeatWindowDays,
          tuning.weeknightMaxMinutes,
          tuning.lowCoverage,
          tuning.fridgeDays,
          tuning.riceDays,
          tuning.iterationBudget,
          tuning.exactLimit,
          tuning.dayEnumLimit,
        ],
        [
          d.maxRunDays,
          d.repeatWindowDays,
          d.weeknightMaxMinutes,
          d.lowCoverage,
          d.fridgeDays,
          d.riceDays,
          d.iterationBudget,
          d.exactLimit,
          d.dayEnumLimit,
        ],
      );
      expect((tuning.energyNutrient, tuning.leftoversEnabled), (d.energyNutrient, d.leftoversEnabled));
      expect(d.tiers.map((t) => t.id), plannerTierIds, reason: 'the default order is 0013 Q7');
    });

    test('rejects unknown tiers, bad bands and incomplete relaxation orders', () {
      Map<String, Object?> base() =>
          jsonDecode(File('../../knowledge/planning/planner.json').readAsStringSync()) as Map<String, Object?>;
      final unknown = base()
        ..['tiers'] = [
          {'id': 'calories'},
        ];
      final band = base()
        ..['tiers'] = [
          {'id': 'budget', 'band': 0},
        ];
      final relax = base()..['relaxOrder'] = ['varietyRun'];
      final missing = base()..remove('maxRunDays');
      for (final json in [unknown, band, relax, missing]) {
        expect(() => PlannerTuning.fromJson(json), throwsFormatException);
      }
    });
  });

  group('slots', () {
    test('a week has 3 cooking evenings spread out and 4 free ones (Q2, Q3)', () {
      final plan = planMeals(PlannerInput(days: 7, recipes: _recipes));
      expect(plan.slots, hasLength(7));
      expect(
        [for (final s in plan.slots) s.kind],
        [SlotKind.free, SlotKind.cook, SlotKind.free, SlotKind.cook, SlotKind.free, SlotKind.cook, SlotKind.free],
      );
      expect(plan.slots.every((s) => s.meal == MealSlot.dinner), isTrue);
      expect(
        plan.slots.where((s) => s.kind == SlotKind.free).every((s) => s.reasons.single == PlanReason.free),
        isTrue,
      );
    });

    test('14 days give 6 sessions; 2 sessions and explicit days are honoured', () {
      int cooked(PlannerInput input) => planMeals(input).slots.where((s) => s.kind == SlotKind.cook).length;
      expect(cooked(PlannerInput(days: 14, recipes: _recipes)), 6);
      expect(cooked(PlannerInput(days: 7, recipes: _recipes, cookingSessionsPerWeek: 2)), 2);
      expect(cooked(PlannerInput(days: 7, recipes: _recipes, cookingSessionsPerWeek: 0)), 0);
      final days = planMeals(PlannerInput(days: 7, recipes: _recipes, cookingDays: {0, 6}));
      expect(
        [
          for (final s in days.slots)
            if (s.kind == SlotKind.cook) s.day,
        ],
        [0, 6],
      );
    });

    test('extra meals are planned every day; a locked slot is cooked with its dish', () {
      final plan = planMeals(
        PlannerInput(
          days: 3,
          recipes: [
            for (final r in _recipes) _r(r.id, meals: {MealSlot.dinner, MealSlot.lunch}, key: r.varietyKey),
          ],
          meals: const [MealSlot.dinner, MealSlot.lunch],
          locked: const {
            0: {MealSlot.dinner: 'r05'},
          },
        ),
      );
      expect(plan.slots, hasLength(6));
      expect(plan.slots.where((s) => s.meal == MealSlot.lunch).every((s) => s.kind == SlotKind.cook), isTrue);
      final locked = plan.slots.first;
      expect((locked.kind, locked.recipeId, locked.reasons.first), (SlotKind.cook, 'r05', PlanReason.locked));
    });

    test('an empty recipe list gives empty slots with a reason, never a dish', () {
      final plan = planMeals(const PlannerInput(days: 7, recipes: []));
      final cook = plan.slots.where((s) => s.kind != SlotKind.free);
      expect(cook, hasLength(3));
      expect(cook.every((s) => s.kind == SlotKind.empty && s.reasons.single == PlanReason.nothingFits), isTrue);
    });

    test('rejects inputs out of range', () {
      expect(() => planMeals(PlannerInput(days: 0, recipes: _recipes)), throwsArgumentError);
      expect(() => planMeals(PlannerInput(days: 29, recipes: _recipes)), throwsArgumentError);
      expect(() => planMeals(PlannerInput(days: 7, recipes: [_r('a'), _r('a')])), throwsArgumentError);
      expect(
        () => planMeals(PlannerInput(days: 7, recipes: [_r('a', minutes: maxPlannerValue + 1)])),
        throwsArgumentError,
      );
      expect(
        () => planMeals(
          PlannerInput(
            days: 7,
            recipes: _recipes,
            eaters: const [EaterRules(id: 'a', minQuarters: 2)],
          ),
        ),
        throwsArgumentError,
      );
    });
  });

  group('hard rules', () {
    test('allergen, avoid, never-again and pregnancy rules of every eater apply', () {
      final input = PlannerInput(
        days: 7,
        cookingSessionsPerWeek: 7,
        recipes: [
          _r('milk', allergens: {'milk'}, preference: 9),
          _r('pork', foods: {'pork'}, preference: 9),
          _r('never', preference: 9),
          _r('raw', pregnancySafe: false, preference: 9),
          _r('ok1'),
          _r('ok2'),
        ],
        eaters: const [
          EaterRules(id: 'ana', allergens: {'milk'}, pregnant: true),
          EaterRules(id: 'bogdan', avoidFoods: {'pork'}, neverAgain: {'never'}),
        ],
      );
      final plan = planMeals(input);
      expect(plan.slots.map((s) => s.recipeId).toSet(), {'ok1', 'ok2'});
      expect(_violations(input, plan), isEmpty);
    });

    test('fast days follow the lattice strict ⊂ oil ⊂ fish ⊂ none', () {
      expect(RecipeFast.strict.fits(RecipeFast.strict), isTrue);
      expect(RecipeFast.oil.fits(RecipeFast.strict), isFalse);
      expect(RecipeFast.oil.fits(RecipeFast.fish), isTrue);
      expect(RecipeFast.none.fits(RecipeFast.fish), isFalse);
      final plan = planMeals(
        PlannerInput(
          days: 3,
          cookingSessionsPerWeek: 7,
          recipes: [
            _r('meat', preference: 9),
            _r('fish', fast: RecipeFast.fish),
            _r('beans', fast: RecipeFast.strict),
          ],
          eaters: const [
            EaterRules(id: 'ana', fastDays: {0: RecipeFast.strict, 1: RecipeFast.fish}),
          ],
        ),
      );
      expect(plan.slots[0].recipeId, 'beans');
      expect(plan.slots[1].recipeId, isIn(['fish', 'beans']));
      expect(plan.slots[2].recipeId, 'meat');
    });

    test('a slot nothing fits stays empty while the others are planned', () {
      final plan = planMeals(
        PlannerInput(
          days: 2,
          cookingSessionsPerWeek: 7,
          recipes: [_r('meat')],
          eaters: const [
            EaterRules(id: 'ana', fastDays: {1: RecipeFast.strict}),
          ],
        ),
      );
      expect(plan.slots[0].recipeId, 'meat');
      expect(plan.slots[1].kind, SlotKind.empty);
      expect(plan.slots[1].reasons, [PlanReason.nothingFits]);
    });

    test('a locked dish that breaks a hard rule is refused, not planned', () {
      final plan = planMeals(
        PlannerInput(
          days: 1,
          recipes: [
            _r('milk', allergens: {'milk'}),
            _r('ok'),
          ],
          eaters: const [
            EaterRules(id: 'ana', allergens: {'milk'}),
          ],
          locked: const {
            0: {MealSlot.dinner: 'milk'},
          },
        ),
      );
      expect(plan.slots.single.kind, SlotKind.empty);
      expect(plan.slots.single.reasons, [PlanReason.lockedRefused]);
    });

    test('daily upper limits hold at the chosen portion; an unknown amount is refused', () {
      final input = PlannerInput(
        days: 1,
        cookingSessionsPerWeek: 7,
        recipes: [
          _r('salty', nutrients: {'energy_kcal': 800, 'salt_mg': 2000}, preference: 9),
          _r('unknown', nutrients: {'energy_kcal': 800}, preference: 9),
        ],
        eaters: const [
          EaterRules(id: 'ana', dailyMax: {'salt_mg': 1800}, mainMealEnergy: 1000),
        ],
      );
      final plan = planMeals(input);
      expect(plan.slots.single.recipeId, 'salty');
      // 5/4 would be 2500 mg; 3/4 is the only step within 1800 mg.
      expect(plan.slots.single.portions, {'ana': 3});
      expect(_violations(input, plan), isEmpty);
    });

    test('property: no hard rule is ever broken (300 generated cases)', () {
      final rng = _Rng(20261216);
      for (var c = 0; c < 300; c++) {
        final leftovers = c.isOdd;
        final input = _randomCase(
          rng,
          days: 1 + rng.next(14),
          recipes: rng.next(25),
          tuning: _tuning(leftovers: leftovers, budget: 60),
        );
        final plan = planMeals(input);
        expect(_violations(input, plan), isEmpty, reason: 'case $c');
        expect(plan.slots.any((s) => s.reasons.contains(PlanReason.failedRecheck)), isFalse, reason: 'case $c');
        expect(plan.slots, hasLength(input.days * input.meals.length));
      }
    });
  });

  group('scoring', () {
    test('use-soon items pull a dish before their last day (T4) with a positive reason', () {
      final plan = planMeals(
        PlannerInput(
          days: 2,
          cookingSessionsPerWeek: 7,
          recipes: [
            _r('a', key: 'x'),
            _r('b', key: 'y'),
            _r('spinach-pie', key: 'z', useSoon: {'spinach'}),
          ],
          useSoonItems: const {'spinach': 0},
        ),
      );
      expect(plan.slots[0].recipeId, 'spinach-pie');
      expect(plan.slots[0].reasons, contains(PlanReason.usesSoon));
      expect(plan.slots[0].usesSoon, ['spinach']);
    });

    test('a long use-up dish goes to the weekend, not a weeknight (time band above T4)', () {
      final plan = planMeals(
        PlannerInput(
          days: 7,
          startWeekday: DateTime.monday,
          cookingDays: const {2, 5},
          recipes: [
            _r('stew', minutes: 120, key: 'a', useSoon: {'spinach'}),
            _r('omelette', minutes: 15, key: 'b'),
          ],
          useSoonItems: const {'spinach': 6},
        ),
      );
      expect(plan.slots[2].recipeId, 'omelette');
      expect(plan.slots[2].reasons, contains(PlanReason.quickWeeknight));
      expect(plan.slots[5].recipeId, 'stew');
      expect(plan.slots[5].reasons, containsAll([PlanReason.longOnWeekend, PlanReason.usesSoon]));
    });

    test('the same dish is not planned two days running while another fits', () {
      final plan = planMeals(
        PlannerInput(
          days: 4,
          cookingSessionsPerWeek: 7,
          recipes: [
            _r('fav', preference: 50, key: 'a'),
            _r('other', key: 'b'),
          ],
        ),
      );
      final ids = [for (final s in plan.slots) s.recipeId];
      for (var d = 1; d < ids.length; d++) {
        expect(ids[d], isNot(ids[d - 1]));
      }
      expect(plan.slots.any((s) => s.reasons.contains(PlanReason.relaxedRepeatNextDay)), isFalse);
    });

    test('with one dish only, the cap is relaxed and said so', () {
      final plan = planMeals(PlannerInput(days: 2, cookingSessionsPerWeek: 7, recipes: [_r('only')]));
      expect(plan.slots.every((s) => s.recipeId == 'only'), isTrue);
      expect(plan.slots.every((s) => s.reasons.contains(PlanReason.relaxedRepeatNextDay)), isTrue);
    });

    test('portion steps aim at each eater\'s main-meal energy in quarters', () {
      final plan = planMeals(
        PlannerInput(
          days: 1,
          cookingSessionsPerWeek: 7,
          recipes: [_r('dish', kcal: 600)],
          eaters: const [
            EaterRules(id: 'ana', mainMealEnergy: 450),
            EaterRules(id: 'bogdan', mainMealEnergy: 900),
            EaterRules(id: 'child', mainMealEnergy: 100),
            EaterRules(id: 'floor', mainMealEnergy: 100, minQuarters: 4),
            EaterRules(id: 'none'),
          ],
        ),
      );
      expect(plan.slots.single.portions, {'ana': 3, 'bogdan': 6, 'child': 3, 'floor': 4, 'none': 4});
    });
  });

  group('leftovers', () {
    test('are off until the knowledge file enables them', () {
      final plan = planMeals(PlannerInput(days: 7, recipes: _recipes));
      expect(plan.slots.where((s) => s.kind == SlotKind.leftover), isEmpty);
    });

    test('go to the next free main meal within the fridge window, keeping one free slot a week', () {
      final plan = planMeals(PlannerInput(days: 7, recipes: _recipes, tuning: _tuning(leftovers: true)));
      final kinds = [for (final s in plan.slots) s.kind];
      expect(kinds.where((k) => k == SlotKind.cook), hasLength(3));
      expect(kinds.where((k) => k == SlotKind.leftover), hasLength(3));
      expect(kinds.where((k) => k == SlotKind.free), hasLength(1));
      for (final s in plan.slots.where((s) => s.kind == SlotKind.leftover)) {
        final from = plan.slots[s.leftoverFromDay!];
        expect(from.recipeId, s.recipeId);
        expect(s.day - from.day, inInclusiveRange(1, 2));
        expect(s.portions, from.portions);
      }
      final off = planMeals(
        PlannerInput(days: 7, recipes: _recipes, leftovers: false, tuning: _tuning(leftovers: true)),
      );
      expect(off.slots.where((s) => s.kind == SlotKind.leftover), isEmpty);
    });

    test('rice keeps 1 day, and a leftover never lands on a day its rules refuse', () {
      final rice = planMeals(
        PlannerInput(
          days: 3,
          cookingDays: const {0},
          recipes: [_r('pilaf', rice: true)],
          tuning: _tuning(leftovers: true),
        ),
      );
      expect([for (final s in rice.slots) s.kind], [SlotKind.cook, SlotKind.leftover, SlotKind.free]);
      final fast = planMeals(
        PlannerInput(
          days: 3,
          cookingDays: const {0},
          recipes: [_r('meat')],
          eaters: const [
            EaterRules(id: 'ana', fastDays: {1: RecipeFast.strict}),
          ],
          tuning: _tuning(leftovers: true),
        ),
      );
      expect([for (final s in fast.slots) s.kind], [SlotKind.cook, SlotKind.free, SlotKind.leftover]);
    });
  });

  group('determinism', () {
    test('same input, same plan; recipe and eater order do not matter', () {
      final rng = _Rng(7);
      for (var c = 0; c < 40; c++) {
        final input = _randomCase(rng, days: 1 + rng.next(14), recipes: 5 + rng.next(30), tuning: _tuning(budget: 80));
        final shuffled = PlannerInput(
          days: input.days,
          startWeekday: input.startWeekday,
          recipes: input.recipes.reversed.toList(),
          eaters: input.eaters.reversed.toList(),
          meals: input.meals,
          cookingSessionsPerWeek: input.cookingSessionsPerWeek,
          goals: input.goals.reversed.toList(),
          useSoonItems: Map.fromEntries(input.useSoonItems.entries.toList().reversed),
          seed: input.seed,
          tuning: input.tuning,
        );
        String show(PlannerResult r) =>
            [for (final s in r.slots) '${s.day}${s.meal.name}${s.kind.name}${s.recipeId}${s.portions}${s.reasons}']
                .join('|');
        final a = planMeals(input), b = planMeals(input), c2 = planMeals(shuffled);
        expect(show(b), show(a), reason: 'case $c');
        expect(show(c2), show(a), reason: 'case $c, reordered');
        expect((b.iterations, b.evaluations), (a.iterations, a.evaluations));
      }
    });

    test('another seed can pick another dish among equals ("show me another")', () {
      final recipes = [for (var i = 0; i < 20; i++) _r('same$i', key: 'k$i')];
      final picks = {
        for (var seed = 0; seed < 10; seed++)
          planMeals(PlannerInput(days: 1, cookingSessionsPerWeek: 7, recipes: recipes, seed: seed))
              .slots
              .single
              .recipeId,
      };
      expect(picks.length, greaterThan(1));
    });
  });

  group('exactness', () {
    test('equals an exhaustive solver on every case up to 3 days × 4 recipes', () {
      final rng = _Rng(42);
      for (var c = 0; c < 150; c++) {
        final input = _randomCase(rng, days: 1 + rng.next(3), recipes: 1 + rng.next(4));
        final small = PlannerInput(
          days: input.days,
          startWeekday: input.startWeekday,
          recipes: input.recipes,
          eaters: [
            for (final e in input.eaters)
              EaterRules(id: e.id, allergens: e.allergens, neverAgain: e.neverAgain, fastDays: e.fastDays),
          ],
          cookingSessionsPerWeek: 7,
          goals: input.goals,
          useSoonItems: input.useSoonItems,
          seed: input.seed,
        );
        final plan = planMeals(small);
        expect(plan.exact, isTrue);
        expect(compareObjective(plan.objective, _bruteForce(small)), 0, reason: 'case $c');
      }
    });

    test('the heuristic alone (no whole-plan search) stays within the recorded gap', () {
      // Recorded on 2026-12-16 over these 120 cases of 4-5 days × 5-6 recipes
      // (tuning as default, whole-plan search off): the empty and cap tiers
      // always equal the exhaustive optimum; the whole objective was equal in
      // 111 cases; the nutrient tier (T3) gap was 0 in 117 cases and 33%, 33%
      // and 50% in the other 3 (median 0, 95th percentile 0). The 0013 Q14
      // gate is median ≤ 5% and 95th percentile ≤ 10%.
      final rng = _Rng(99);
      final gaps = <int>[];
      var equal = 0;
      for (var c = 0; c < 120; c++) {
        final input = _randomCase(rng, days: 4 + rng.next(2), recipes: 5 + rng.next(2));
        final small = PlannerInput(
          days: input.days,
          startWeekday: input.startWeekday,
          recipes: input.recipes,
          eaters: [
            for (final e in input.eaters)
              EaterRules(id: e.id, allergens: e.allergens, neverAgain: e.neverAgain, fastDays: e.fastDays),
          ],
          cookingSessionsPerWeek: 7,
          goals: input.goals,
          useSoonItems: input.useSoonItems,
          seed: input.seed,
          tuning: _tuning(exactLimit: 0),
        );
        final plan = planMeals(small);
        expect(plan.exact, isFalse);
        final best = _bruteForce(small);
        expect(compareObjective(plan.objective, best), lessThanOrEqualTo(0));
        expect(plan.objective.sublist(0, 3), best.sublist(0, 3), reason: 'case $c: empty and cap tiers');
        if (compareObjective(plan.objective, best) == 0) equal++;
        final t3 = 3; // after -empty and the two caps
        gaps.add(
          best[t3] == 0 ? (plan.objective[t3] == 0 ? 0 : 100) : (best[t3] - plan.objective[t3]) * 100 ~/ best[t3].abs(),
        );
      }
      gaps.sort();
      expect(gaps[gaps.length ~/ 2], 0, reason: 'median T3 gap');
      expect(gaps[gaps.length * 95 ~/ 100], lessThanOrEqualTo(10), reason: '95th percentile T3 gap');
      expect(equal, greaterThanOrEqualTo(105), reason: 'whole objective equal in most cases (recorded: 111)');
    });
  });

  group('integer bounds', () {
    test('the worst case allowed by the input limits stays below 2^53', () {
      final input = PlannerInput(
        days: 28,
        meals: const [MealSlot.dinner, MealSlot.lunch, MealSlot.breakfast, MealSlot.snack],
        recipes: const [],
        tuning: PlannerTuning(
          tiers: [for (final id in plannerTierIds) TierSpec(id, weight: maxPlannerWeight)],
          relaxOrder: plannerCapIds,
          maxRunDays: 2,
          repeatWindowDays: 7,
          weeknightMaxMinutes: 45,
          energyNutrient: 'energy_kcal',
          lowCoverage: 5,
          leftoversEnabled: true,
          fridgeDays: 2,
          riceDays: 1,
          iterationBudget: 1,
          exactLimit: 0,
          dayEnumLimit: 0,
        ),
      );
      expect(28 * 4, maxPlannerSlots);
      expect(plannerBound(input), lessThan(maxSafeInteger));
    });

    test('property: every scorer intermediate stays within ±2^53 at extreme values', () {
      final rng = _Rng(53);
      final heavy = PlannerTuning(
        tiers: [for (final id in plannerTierIds) TierSpec(id, weight: maxPlannerWeight)],
        relaxOrder: plannerCapIds,
        maxRunDays: 2,
        repeatWindowDays: 28,
        weeknightMaxMinutes: 45,
        energyNutrient: 'energy_kcal',
        lowCoverage: 5,
        leftoversEnabled: true,
        fridgeDays: 2,
        riceDays: 1,
        iterationBudget: 20,
        exactLimit: 0,
        dayEnumLimit: 64,
      );
      var largest = 0;
      for (var c = 0; c < 40; c++) {
        final input = _randomCase(rng, days: 20 + rng.next(9), recipes: 3 + rng.next(10), extreme: true, tuning: heavy);
        final plan = planMeals(input);
        expect(plan.maxIntermediate, lessThanOrEqualTo(maxSafeInteger), reason: 'case $c');
        expect(plan.maxIntermediate, lessThanOrEqualTo(plannerBound(input)), reason: 'case $c');
        expect(plan.objective.every((v) => v.abs() <= maxSafeInteger), isTrue);
        if (plan.maxIntermediate > largest) largest = plan.maxIntermediate;
      }
      // The probe saw values far beyond 32 bits, so the bound is really exercised.
      expect(largest, greaterThan(1000000000000));
    });
  });

  group('performance', () {
    test('14 days over 300 recipes: within the iteration budget and well under 1 s', () {
      final rng = _Rng(300);
      final recipes = [
        for (var i = 0; i < 300; i++)
          _r(
            'p${i.toString().padLeft(3, '0')}',
            minutes: 10 + rng.next(110),
            cost: rng.chance(10) ? null : 500 + rng.next(3000),
            kcal: 300 + rng.next(700),
            allergens: {if (rng.chance(15)) 'milk'},
            fast: RecipeFast.values[rng.next(4)],
            key: 'k${rng.next(12)}',
            preference: rng.next(5) - 2,
            useSoon: {if (rng.chance(10)) 'spinach', if (rng.chance(10)) 'cabbage'},
          ),
      ];
      final input = PlannerInput(
        days: 14,
        cookingSessionsPerWeek: 7,
        recipes: recipes,
        eaters: [
          const EaterRules(
            id: 'ana',
            allergens: {'milk'},
            mainMealEnergy: 600,
            fastDays: {3: RecipeFast.strict, 10: RecipeFast.oil},
          ),
          const EaterRules(id: 'bogdan', mainMealEnergy: 800),
        ],
        goals: const [
          NutrientGoal(id: 'energy_kcal', min: 500, max: 750),
          NutrientGoal(id: 'protein_g', min: 25, max: 45),
        ],
        useSoonItems: const {'spinach': 2, 'cabbage': 5},
      );
      final watch = Stopwatch()..start();
      final plan = planMeals(input);
      watch.stop();
      expect(plan.iterations, lessThanOrEqualTo(defaultPlannerTuning.iterationBudget));
      expect(plan.slots.where((s) => s.kind == SlotKind.cook), hasLength(14));
      expect(_violations(input, plan), isEmpty);
      // Work is counted, not timed. Recorded 2026-12-16 on the CI VM: 30
      // iterations, 10,272 evaluations, 64 ms. The worst case is bounded by
      // the budget: iterations × dayEnumLimit evaluations.
      expect(plan.evaluations, lessThan(40000));
      expect(watch.elapsedMilliseconds, lessThan(1000));

      // 0013 Q14's other shape: 7 days × 3 meals over the same recipes.
      final three = [
        for (final r in recipes)
          _r(
            r.id,
            minutes: r.minutes,
            kcal: 500,
            key: r.varietyKey,
            meals: const {MealSlot.dinner, MealSlot.lunch, MealSlot.breakfast},
          ),
      ];
      final watch3 = Stopwatch()..start();
      final plan3 = planMeals(
        PlannerInput(
          days: 7,
          recipes: three,
          meals: const [MealSlot.dinner, MealSlot.lunch, MealSlot.breakfast],
          cookingSessionsPerWeek: 7,
        ),
      );
      watch3.stop();
      expect(plan3.slots.where((s) => s.kind == SlotKind.cook), hasLength(21));
      expect(plan3.iterations, lessThanOrEqualTo(defaultPlannerTuning.iterationBudget));
      expect(watch3.elapsedMilliseconds, lessThan(1000));
    });
  });
}

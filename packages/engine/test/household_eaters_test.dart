// Household eaters and daily caps (phase 3, criterion 5; 0013 Q14 "for
// households, every eater's hard rules"; 0014 point 6; 0003 part 5): every
// household member's hard rules reach the planner, a dish must pass all of
// them, and the 0003 daily upper limits (salt; caffeine in pregnancy and
// while breastfeeding) are checked on each eater's own share, an unknown
// amount never counting as under a limit.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _data = '../../app/assets/data';

Map<String, dynamic> _json(String name) => jsonDecode(File('$_data/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final foods = FoodTable.fromJson(_json('foods.json'));
  final shop = ShopCatalog.fromJson(_json('shop.json'));
  final publicJson = _json('recipes.json');
  final public = RecipePack.fromJson(publicJson);
  final library = RecipeLibrary(foods: foods, shop: shop, public: public);
  // An ordinary fortnight with no fast for anyone who does not fast.
  final start = DateTime.utc(2026, 9, 7);

  List<(DateTime, String)> dinners(LibraryPlan plan) => [
    for (final d in plan.days)
      if (d.meal(MealSlot.dinner) case final m?) (d.date, m.dishId),
  ];

  const owner = Member(id: ownerId, name: 'You', initials: 'Tu', role: MemberRole.owner, portions: 1);
  const coeliacChild = Member(
    id: 'child',
    name: 'Child',
    initials: 'C',
    role: MemberRole.eaterCard,
    portions: 0.5,
    age: 8,
    conditions: {Condition.coeliacDisease},
  );
  const veganAdult = Member(
    id: 'ana',
    name: 'Ana',
    initials: 'A',
    role: MemberRole.adult,
    portions: 1,
    eatingPattern: EatingPattern.vegan,
  );

  /// A private pack: copies of the public dinners [ids] under new ids
  /// (`<id>-cocoa`) with 20 g of cocoa added (a caffeine source whose amount
  /// the food table does not give).
  RecipePack withCocoa(List<String> ids) {
    final raw = [
      for (final r in publicJson['recipes'] as List)
        if (ids.contains((r as Map)['id'])) jsonDecode(jsonEncode(r)) as Map<String, dynamic>,
    ];
    for (final r in raw) {
      r['id'] = '${r['id']}-cocoa';
      (r['ingredients'] as List).add({
        'food': 'ciqual:18100',
        'taxon': 'cocoa',
        'shop': 'cocoa',
        'g': 20,
        'measure': {'value': 2, 'unit': 'tbsp'},
        'name': {'ro': 'cacao', 'en': 'cocoa powder'},
        'optional': false,
      });
      r.remove('computed');
    }
    return RecipePack.fromJson({'format': recipeFormat, 'private': true, 'recipes': raw});
  }

  group('householdEaters', () {
    test('the owner first with their profile rules and share; others with their own facts', () {
      final eaters = householdEaters(
        [veganAdult, coeliacChild, owner.copyWith(portions: 1.5)],
        owner: LibraryEater(
          id: 'eater',
          rules: const DietRules(allergens: {Allergen.fish}),
          pregnancy: Pregnancy.pregnant,
          allows: (id) => true,
        ),
      );
      expect([for (final e in eaters) e.id], ['eater', 'ana', 'child']);
      expect(eaters[0].shareQuarters, 6);
      expect(eaters[0].rules.allergens, {Allergen.fish});
      expect(eaters[0].pregnant, isTrue);
      expect(eaters[0].allows, isNotNull);
      expect(eaters[1].rules.eatingPattern, EatingPattern.vegan);
      expect(eaters[1].shareQuarters, 4);
      expect(eaters[1].allows, isNull);
      expect(eaters[2].rules.allAllergens, {Allergen.gluten}, reason: 'coeliac disease rules out gluten');
      expect(eaters[2].shareQuarters, 2);
    });

    test('the owner is present even when the members list has none', () {
      final eaters = householdEaters([coeliacChild], owner: const LibraryEater(id: 'eater', shareQuarters: 4));
      expect([for (final e in eaters) e.id], ['eater', 'child']);
    });

    test('member food facts survive a share change', () {
      final moved = stepMemberShare(veganAdult, 1);
      expect(moved.portions, 1.5);
      expect(moved.eatingPattern, EatingPattern.vegan);
      expect(stepMemberShare(coeliacChild, 1).conditions, {Condition.coeliacDisease});
    });
  });

  group('daily limits', () {
    test('salt for everyone; caffeine 200 mg in pregnancy and while breastfeeding only', () {
      expect(const LibraryEater(id: 'a').dailyLimits, {saltNutrient: 5000});
      expect(const LibraryEater(id: 'a', pregnancy: Pregnancy.tryingToConceive).dailyLimits, {saltNutrient: 5000});
      for (final p in [Pregnancy.pregnant, Pregnancy.breastfeeding]) {
        expect(LibraryEater(id: 'a', pregnancy: p).dailyLimits, {saltNutrient: 5000, caffeineNutrient: 200});
      }
    });

    test('on the eater\'s own share, rounded down (never loosened)', () {
      const e = LibraryEater(id: 'a', pregnancy: Pregnancy.pregnant, shareQuarters: 6);
      expect(e.plannerDailyMax, {saltNutrient: 3333, caffeineNutrient: 133});
      const half = LibraryEater(id: 'b', pregnancy: Pregnancy.pregnant, shareQuarters: 2);
      expect(half.plannerDailyMax, {saltNutrient: 10000, caffeineNutrient: 400});
      expect(const LibraryEater(id: 'c').plannerDailyMax, {saltNutrient: 5000});
    });
  });

  group('caffeine sources', () {
    test('cocoa and chocolate are sources; the public dinners have none', () {
      expect(caffeineSources(library.recipes['plesniak']!, foods).map((i) => i.name.en), ['cocoa powder']);
      for (final id in library.recipes.keys) {
        if (library.plannerRecipe(id).meals.contains(MealSlot.dinner)) {
          expect(library.plannerRecipe(id).nutrients[caffeineNutrient], 0, reason: id);
        }
      }
    });

    test('a source leaves caffeine unknown (missing, never 0)', () {
      final lib = RecipeLibrary(foods: foods, shop: shop, public: public, private: withCocoa(['aglio-e-olio']));
      expect(lib.skipped, isEmpty);
      expect(lib.plannerRecipe('aglio-e-olio-cocoa').nutrients.containsKey(caffeineNutrient), isFalse);
      expect(lib.plannerRecipe('aglio-e-olio').nutrients[caffeineNutrient], 0);
    });
  });

  group('household plan on the real catalogue', () {
    final household = householdEaters([owner, veganAdult, coeliacChild], owner: const LibraryEater(id: 'eater'));

    test('a coeliac child and a vegan adult: every dinner keeps both', () {
      final plan = planFromLibrary(library, start: start, length: 14, eaters: household);
      final planned = dinners(plan);
      expect(planned, isNotEmpty, reason: 'vegan, gluten-free dinners exist');
      const vegan = DietRules(eatingPattern: EatingPattern.vegan);
      const coeliac = DietRules(conditions: {Condition.coeliacDisease});
      for (final (date, id) in planned) {
        expect(library.keeps(id, vegan, date), isTrue, reason: '$id on $date is not vegan');
        expect(library.keeps(id, coeliac, date), isTrue, reason: '$id on $date has gluten');
        expect(recipeAllergens(library.recipes[id]!, foods), isNot(contains(Allergen.gluten)), reason: id);
      }
      // The same fortnight for the owner alone plans dishes the others may
      // not have: the household's rules are what removed them.
      final alone = dinners(planFromLibrary(library, start: start, length: 14));
      expect(alone.any((d) => !library.keeps(d.$2, vegan, d.$1) || !library.keeps(d.$2, coeliac, d.$1)), isTrue);
    });

    test('a swap one eater may not have is not kept', () {
      final meat = library.recipes.keys.firstWhere(
        (id) =>
            library.plannerRecipe(id).meals.contains(MealSlot.dinner) &&
            !library.keeps(id, const DietRules(eatingPattern: EatingPattern.vegan), start) &&
            library.saltAllows(id),
      );
      final alone = planFromLibrary(
        library,
        start: start,
        length: 7,
        swaps: {
          0: {MealSlot.dinner: meat},
        },
      );
      expect(alone.days[0].meal(MealSlot.dinner)?.dishId, meat);
      final shared = planFromLibrary(
        library,
        start: start,
        length: 7,
        eaters: household,
        swaps: {
          0: {MealSlot.dinner: meat},
        },
      );
      expect(shared.days[0].meal(MealSlot.dinner)?.dishId, isNot(meat));
    });

    test('a fasting member: their fast days hold for the whole table', () {
      const faster = Member(
        id: 'bunica',
        name: 'Bunica',
        initials: 'B',
        role: MemberRole.adult,
        portions: 1,
        fasting: Fasting.orthodoxStrict,
      );
      // The Nativity fast: every day is a fast day for a strict faster.
      final fastStart = DateTime.utc(2026, 12, 14);
      final eaters = householdEaters([owner, faster], owner: const LibraryEater(id: 'eater'));
      final plan = planFromLibrary(library, start: fastStart, length: 7, eaters: eaters);
      const strict = DietRules(fasting: Fasting.orthodoxStrict);
      for (final (date, id) in dinners(plan)) {
        expect(library.keeps(id, strict, date), isTrue, reason: '$id on $date breaks the fast');
      }
      expect(dinners(plan), isNotEmpty);
    });

    test('same household in another order, same plan', () {
      final a = planFromLibrary(library, start: start, length: 7, eaters: household);
      final b = planFromLibrary(library, start: start, length: 7, eaters: [household[0], household[2], household[1]]);
      expect(dinners(a), dinners(b));
    });

    test('the single-eater arguments and eaters are not mixed', () {
      expect(
        () => planFromLibrary(library, start: start, length: 7, eaters: household, pregnant: true),
        throwsArgumentError,
      );
      expect(() => planFromLibrary(library, start: start, length: 7, eaters: const []), throwsArgumentError);
    });
  });

  group('caffeine cap through the planner', () {
    final lib = RecipeLibrary(
      foods: foods,
      shop: shop,
      public: public,
      private: withCocoa(['aglio-e-olio', 'lenten-chili']),
    );
    final cocoaIds = [
      for (final id in lib.recipes.keys)
        if (id.endsWith('-cocoa')) id,
    ];

    test('the cocoa copies are pregnancy-safe dinners, so only the cap can refuse them', () {
      expect(cocoaIds, isNotEmpty);
      for (final id in cocoaIds) {
        expect(lib.pregnancySafe(id), isTrue, reason: id);
        expect(lib.plannerRecipe(id).meals, contains(MealSlot.dinner));
        expect(lib.saltAllows(id), isTrue, reason: id);
      }
    });

    for (final pregnancy in [Pregnancy.pregnant, Pregnancy.breastfeeding]) {
      test('${pregnancy.name}: a dish with an unknown caffeine amount is never planned or kept', () {
        final swap = {
          0: {MealSlot.dinner: cocoaIds.first},
        };
        final free = planFromLibrary(lib, start: start, length: 7, swaps: swap);
        expect(free.days[0].meal(MealSlot.dinner)?.dishId, cocoaIds.first, reason: 'no cap: the swap is kept');
        final capped = planFromLibrary(
          lib,
          start: start,
          length: 14,
          swaps: swap,
          eaters: [LibraryEater(id: 'eater', pregnancy: pregnancy)],
        );
        for (final (_, id) in dinners(capped)) {
          expect(cocoaIds, isNot(contains(id)));
        }
        expect(dinners(capped), isNotEmpty);
      });
    }

    test('a pregnant household member caps the whole table', () {
      const pregnantMember = Member(
        id: 'ana',
        name: 'Ana',
        initials: 'A',
        role: MemberRole.adult,
        portions: 1,
        pregnancy: Pregnancy.pregnant,
      );
      final eaters = householdEaters([owner, pregnantMember], owner: const LibraryEater(id: 'eater'));
      final plan = planFromLibrary(
        lib,
        start: start,
        length: 7,
        eaters: eaters,
        swaps: {
          0: {MealSlot.dinner: cocoaIds.first},
        },
      );
      expect(plan.days[0].meal(MealSlot.dinner)?.dishId, isNot(cocoaIds.first));
    });
  });

  group('daily caps in the planner (known amounts, shares, missing values)', () {
    PlannerRecipe dish(String id, MealSlot meal, {int? caffeine, int salt = 1000}) => PlannerRecipe(
      id: id,
      meals: {meal},
      pregnancySafe: true,
      nutrients: {saltNutrient: salt, caffeineNutrient: ?caffeine},
    );

    PlannerResult plan(List<PlannerRecipe> recipes, LibraryEater e, {List<MealSlot> meals = const [MealSlot.dinner]}) =>
        planMeals(
          PlannerInput(
            days: 1,
            startWeekday: 1,
            meals: meals,
            cookingDays: const {0},
            recipes: recipes,
            eaters: [
              EaterRules(id: e.id, pregnant: e.pregnant, dailyMax: e.plannerDailyMax, minQuarters: 4, maxQuarters: 4),
            ],
            seed: 1,
          ),
        );

    String? chosen(PlannerResult r, MealSlot meal) => r.slots.firstWhere((s) => s.meal == meal).recipeId;

    const pregnant = LibraryEater(id: 'p', pregnancy: Pregnancy.pregnant);

    test('a missing caffeine value is refused under the cap, accepted without one', () {
      final r = [dish('unknown', MealSlot.dinner)];
      expect(chosen(plan(r, pregnant), MealSlot.dinner), isNull);
      expect(chosen(plan(r, const LibraryEater(id: 'x')), MealSlot.dinner), 'unknown');
    });

    test('a missing salt value is refused for everyone', () {
      final r = [
        const PlannerRecipe(
          id: 'no-salt-value',
          meals: {MealSlot.dinner},
          pregnancySafe: true,
          nutrients: {caffeineNutrient: 0},
        ),
      ];
      expect(chosen(plan(r, const LibraryEater(id: 'x')), MealSlot.dinner), isNull);
    });

    test('the day\'s planned meals together stay within 200 mg', () {
      final r = [
        dish('coffee-breakfast', MealSlot.breakfast, caffeine: 150),
        dish('mocha-dinner', MealSlot.dinner, caffeine: 150),
        dish('plain-dinner', MealSlot.dinner, caffeine: 0),
      ];
      final result = plan(r, pregnant, meals: const [MealSlot.dinner, MealSlot.breakfast]);
      expect(chosen(result, MealSlot.breakfast), 'coffee-breakfast');
      expect(chosen(result, MealSlot.dinner), 'plain-dinner');
      final free = plan(r, const LibraryEater(id: 'x'), meals: const [MealSlot.dinner, MealSlot.breakfast]);
      expect(free.slots.where((s) => s.recipeId != null), hasLength(2));
    });

    test('a larger share lowers the ceiling: 150 mg a serving at 1,5 portions is 225 mg', () {
      final r = [dish('mocha-dinner', MealSlot.dinner, caffeine: 150)];
      expect(chosen(plan(r, pregnant), MealSlot.dinner), 'mocha-dinner');
      const big = LibraryEater(id: 'p', pregnancy: Pregnancy.pregnant, shareQuarters: 6);
      expect(chosen(plan(r, big), MealSlot.dinner), isNull);
    });

    test('salt: 5 g a day over the planned meals', () {
      final r = [
        dish('salty-breakfast', MealSlot.breakfast, salt: 2500),
        dish('salty-dinner', MealSlot.dinner, salt: 2800),
      ];
      final result = plan(r, const LibraryEater(id: 'x'), meals: const [MealSlot.dinner, MealSlot.breakfast]);
      expect(result.slots.where((s) => s.recipeId != null), hasLength(1));
    });
  });

  test('own values can only raise the salt a daily limit sees', () {
    final id = library.recipes.keys.firstWhere(
      (id) => library.plannerRecipe(id).nutrients[saltNutrient] != null && library.recipes[id]!.ingredients.length > 2,
    );
    final food = library.recipes[id]!.ingredients.first.food;
    final base = library.plannerRecipe(id).nutrients[saltNutrient]!;
    final higher = library.plannerRecipe(
      id,
      overrides: {
        food: {'salt_g': 50.0},
      },
    );
    expect(higher.nutrients[saltNutrient], greaterThan(base));
    final lower = library.plannerRecipe(
      id,
      overrides: {
        food: {'salt_g': 0.0},
      },
    );
    expect(lower.nutrients[saltNutrient], base, reason: 'a lower own value never loosens the limit');
  });
}

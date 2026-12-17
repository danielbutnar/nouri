// Independent review of phase 3 round 1, fix group "safety" (findings 1, 2,
// 7, 8, 9, 18, 19, 20, 21, 22). Each test fails without its fix. Rules only
// tighten (0003); an unknown is never taken as safe.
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
  final library = RecipeLibrary(foods: foods, shop: shop, public: RecipePack.fromJson(publicJson));
  final rawById = {for (final r in (publicJson['recipes'] as List).cast<Map<String, dynamic>>()) r['id'] as String: r};

  /// A copy of public recipe [id] as recipe [newId] (no computed block).
  Map<String, dynamic> copy(String id, String newId) => (jsonDecode(jsonEncode(rawById[id])) as Map<String, dynamic>)
    ..remove('computed')
    ..['id'] = newId;

  RecipeLibrary withPrivate(List<Map<String, dynamic>> recipes) => RecipeLibrary(
    foods: foods,
    shop: shop,
    public: RecipePack.fromJson(publicJson),
    private: RecipePack.fromJson({'format': recipeFormat, 'private': true, 'recipes': recipes}),
  );

  Map<String, dynamic> line(int food, String taxon, String shopClass, num g, {bool optional = false}) => {
    'food': 'ciqual:$food',
    'taxon': taxon,
    'shop': shopClass,
    'g': g,
    'measure': {'value': g, 'unit': 'g'},
    'name': {'ro': taxon, 'en': taxon},
    'optional': optional,
  };

  final wine = {
    'food': 'ciqual:5214',
    'taxon': 'cooking-wine',
    'shop': 'cooking-wine',
    'g': 99,
    'measure': {'value': 100, 'unit': 'ml'},
    'name': {'ro': 'vin roșu sec', 'en': 'dry red wine'},
    'optional': false,
  };
  final monday = DateTime.utc(2026, 12, 14);

  group('finding 1 and 20: salt limits count optional lines, on every recipe', () {
    test('every public recipe the planner can plan is shown under 3 g with its optional lines', () {
      for (final r in library.recipes.values) {
        if (r.meals.every((m) => m == MealType.side)) continue;
        final bound = saltUpperBound(r, foods);
        expect(bound, isNotNull, reason: r.id);
        expect(bound, lessThanOrEqualTo(mainMealMaxSalt), reason: r.id);
        final withOptional = nutrientsPerServing(r, foods, withOptional: true)['salt_g']!.amount ?? 0;
        expect(bound, greaterThanOrEqualTo(withOptional - 1e-9), reason: '${r.id}: optional lines counted');
        final salt = library.plannerRecipe(r.id).nutrients[saltNutrient];
        expect(salt, greaterThanOrEqualTo((withOptional * 1000).floor()), reason: '${r.id}: planner salt_mg');
      }
    });

    test('a side-only recipe is never planned and its known salt is under 3 g too', () {
      for (final r in library.recipes.values.where((r) => r.meals.every((m) => m == MealType.side))) {
        expect(library.plannerRecipe(r.id).meals, isEmpty, reason: r.id);
        final floor = nutrientsPerServing(r, foods, withOptional: true)['salt_g']!.amount ?? 0;
        expect(floor, lessThanOrEqualTo(mainMealMaxSalt), reason: r.id);
      }
    });

    test('bacon-and-cabbage-soup, bread included, is under 3 g', () {
      final r = library.recipes['bacon-and-cabbage-soup']!;
      expect(r.ingredients.where((i) => i.optional), isNotEmpty);
      expect(saltUpperBound(r, foods), lessThanOrEqualTo(mainMealMaxSalt));
    });

    test('a salty "to serve" line makes a dinner refused and fails the launch set', () {
      final raw = copy('bacon-and-cabbage-soup', 'x-salty-serve');
      (raw['ingredients'] as List).add(line(28727, 'bacon', 'bacon', 200, optional: true));
      final r = CatalogRecipe.fromMap(raw);
      expect(nutrientsPerServing(r, foods)['salt_g']!.amount, lessThan(mainMealMaxSalt), reason: 'without it');
      expect(mainMealSaltRefusal(r, foods), isNotNull);
      expect(launchSetErrors(r, foods), contains(contains('salt')));
      final lib = withPrivate([raw]);
      expect(lib.saltAllows('x-salty-serve'), isFalse);
    });

    test('a breakfast above 3 g fails the launch set (not only its floor is checked)', () {
      final raw = copy('plain-oats', 'x-salty-breakfast');
      (raw['ingredients'] as List).add(line(28727, 'bacon', 'bacon', 400));
      final r = CatalogRecipe.fromMap(raw);
      expect(launchSetErrors(r, foods), contains(contains('salt')));
    });
  });

  group('finding 2: breastfeeding gets the 0003 food-safety hard rules', () {
    final raw = copy('plain-oats', 'x-oats-with-wine');
    (raw['ingredients'] as List).add(wine);
    raw['fast'] = 'oil';
    raw['meals'] = ['breakfast'];
    raw['pregnancy_safe'] = false;
    final lib = withPrivate([raw]);

    test('a wine dish is refused for a breastfeeding eater, allowed otherwise', () {
      expect(lib.skipped, isEmpty);
      expect(pregnancyHazards(lib.recipes['x-oats-with-wine']!, foods), contains(PregnancyHazard.alcohol));
      const feeding = LibraryEater(id: 'b', pregnancy: Pregnancy.breastfeeding);
      expect(feeding.foodSafetyRules, isTrue);
      expect(lib.eaterAllows(feeding, 'x-oats-with-wine', monday), isFalse);
      expect(lib.eaterAllows(const LibraryEater(id: 'n'), 'x-oats-with-wine', monday), isTrue);
      expect(const LibraryEater(id: 't', pregnancy: Pregnancy.tryingToConceive).foodSafetyRules, isFalse);
    });

    test('the planner never plans a pregnancy-unsafe dish for a breastfeeding eater', () {
      final plan = planFromLibrary(
        lib,
        start: monday,
        length: 14,
        meals: const [MealSlot.dinner, MealSlot.breakfast],
        eaters: const [LibraryEater(id: 'b', pregnancy: Pregnancy.breastfeeding)],
      );
      final ids = plan.days.expand((d) => d.meals).map((m) => m.dishId).toSet();
      expect(ids, isNotEmpty);
      for (final id in ids) {
        expect(lib.pregnancySafe(id), isTrue, reason: id);
      }
    });
  });

  // Updated when the sourced low-mercury list arrived
  // (research/verification/v6-low-mercury-fish.md): the list is no longer
  // empty, and the two public fish dishes (farmed salmon, anchovies) are
  // pregnancy-safe again. Tuna and every fish off the list stay refused.
  group('finding 7: fish is limited to low-mercury kinds, failing closed', () {
    test('tuna, pike and every fish line off the sourced list are a pregnancy hazard', () {
      expect(lowMercuryFishTaxa, isNot(contains('tuna')));
      expect(lowMercuryFishTaxa, isNot(contains('canned-tuna')));
      for (final (food, taxon) in [(26039, 'canned-tuna'), (26053, 'tuna'), (27011, 'pike')]) {
        final raw = copy('plain-oats', 'x-$taxon')..['pregnancy_safe'] = false;
        (raw['ingredients'] as List).add(line(food, taxon, 'canned-tuna', 80));
        expect(
          pregnancyHazards(CatalogRecipe.fromMap(raw), foods),
          contains(PregnancyHazard.fishNotKnownLowMercury),
          reason: taxon,
        );
      }
      for (final id in ['finnish-salmon-soup', 'spaghetti-alla-puttanesca']) {
        expect(pregnancyHazards(library.recipes[id]!, foods), isEmpty, reason: id);
        expect(library.pregnancySafe(id), isTrue, reason: id);
      }
    });

    test('every pregnancy-safe public recipe with a fish line has only low-mercury fish lines', () {
      for (final r in library.recipes.values) {
        if (!library.pregnancySafe(r.id)) continue;
        for (final i in r.ingredients) {
          if (!fastContents(i, foods).contains(FastContent.fish)) continue;
          expect(isLowMercuryFishLine(i, foods.food(i.food)), isTrue, reason: '${r.id} ${i.taxon}');
        }
      }
    });
  });

  group('finding 8: wine is not a strict-fast content', () {
    test('a strict-fast dish with wine fits an oil day at most', () {
      final raw = copy('plain-oats', 'x-oats-wine');
      final before = CatalogRecipe.fromMap(raw);
      expect(fastFit(before, foods), FastType.strict);
      (raw['ingredients'] as List).add(wine);
      final r = CatalogRecipe.fromMap(raw);
      expect(fastContents(r.ingredients.last, foods), contains(FastContent.alcohol));
      expect(fastFit(r, foods), FastType.oil);
      expect(FastType.oil.fitsDay(FastType.strict), isFalse);
      final errors = checkRecipe(r, foods, shopClasses: shop.ids);
      expect(errors, contains(contains('fast: set to "strict" but the ingredients allow "oil"')));
    });

    test('beer counts too, by its food-list id and its alcohol value', () {
      final raw = copy('plain-oats', 'x-oats-beer');
      (raw['ingredients'] as List).add(line(5001, 'beer', 'beer', 100));
      expect(fastFit(CatalogRecipe.fromMap(raw), foods), FastType.oil);
    });
  });

  group('finding 9: allergens of composite shop foods fail closed', () {
    final tax = FoodTaxonomy.standard;

    test('stock cubes, stocks made with them, sausages and bread vary by product', () {
      for (final id in ['stock-cube', 'chicken-stock', 'beef-stock', 'smoked-sausage', 'bacon', 'ham', 'white-bread']) {
        expect(tax.allergensVary(id), isTrue, reason: id);
      }
      for (final id in ['carrot', 'chicken-breast', 'rice', 'milk', 'wheat-flour']) {
        expect(tax.allergensVary(id), isFalse, reason: id);
      }
      expect(tax.labelCheck, isNotEmpty);
      for (final id in tax.labelCheck) {
        expect(tax.contains(id), isTrue, reason: id);
      }
    });

    test('a dish with a stock cube is refused for an avoider and a coeliac eater, kept for others', () {
      const id = 'bacon-and-cabbage-soup';
      final r = library.recipes[id]!;
      expect(recipeAllergensUnknown(r), isTrue);
      expect(recipeAllergens(r, foods), isNot(contains(Allergen.sesame)));
      const sesame = LibraryEater(
        id: 's',
        rules: DietRules(allergens: {Allergen.sesame}),
      );
      const coeliac = LibraryEater(
        id: 'c',
        rules: DietRules(conditions: {Condition.coeliacDisease}),
      );
      expect(library.eaterAllows(sesame, id, monday), isFalse);
      expect(library.eaterAllows(coeliac, id, monday), isFalse);
      expect(library.eaterAllows(const LibraryEater(id: 'n'), id, monday), isTrue);
      expect(recipeAllergensUnknown(library.recipes['plain-oats']!), isFalse);
      expect(library.eaterAllows(sesame, 'plain-oats', monday), isTrue);
    });

    // Per allergen since the engine safety review (2026-12-17): a label-check
    // dish is refused only for avoiders of an allergen it may carry.
    test('a plan for an eater who avoids an allergen holds no dish that may carry it', () {
      final plan = planFromLibrary(
        library,
        start: monday,
        length: 14,
        rules: const DietRules(allergens: {Allergen.sesame}),
      );
      for (final m in plan.days.expand((d) => d.meals)) {
        final r = library.recipes[m.dishId]!;
        expect(recipeAllergensMayCarry(r), isNot(contains(Allergen.sesame)), reason: m.dishId);
        expect(recipeAllergens(r, foods), isNot(contains(Allergen.sesame)), reason: m.dishId);
      }
    });
  });

  group('finding 18: every eater has the 0003 calorie floor before whole days', () {
    test('the floor is derived per eater, never lowered by a missing answer', () {
      expect(dailyEnergyFloorFor(sex: Sex.female, age: 30), 1200);
      expect(dailyEnergyFloorFor(sex: Sex.male, age: 30), 1500);
      expect(dailyEnergyFloorFor(age: 30), 1500);
      expect(dailyEnergyFloorFor(sex: Sex.other, age: 30), 1500);
      expect(dailyEnergyFloorFor(sex: Sex.female, age: 15), isNull);
      expect(dailyEnergyFloorFor(sex: Sex.female), isNull);
      // Breastfeeding keeps the adult floor (engine safety review 2026-12-17:
      // null took the floor away from someone 0003 allows no deficit).
      expect(dailyEnergyFloorFor(sex: Sex.female, age: 30, pregnancy: Pregnancy.breastfeeding), 1200);
      final eaters = householdEaters(const [
        Member(id: 'a', name: 'A', initials: 'A', role: MemberRole.adult, portions: 1, age: 40),
        Member(id: 'k', name: 'K', initials: 'K', role: MemberRole.eaterCard, portions: 0.5, age: 6),
      ], owner: const LibraryEater(id: 'eater', dailyEnergyFloor: 1200));
      expect(eaters.map((e) => e.dailyEnergyFloor), [1200, 1500, null]);
    });

    test('a second eater\'s floor reaches the planner', () {
      final whole = planFromLibrary(
        library,
        start: monday,
        length: 7,
        meals: const [MealSlot.dinner, MealSlot.breakfast, MealSlot.lunch],
        cookingSessionsPerWeek: 7,
        eaters: const [
          LibraryEater(id: 'a', dailyEnergyFloor: 1200),
          LibraryEater(id: 'b', dailyEnergyFloor: 5000),
        ],
      );
      final full = [
        for (final (d, day) in whole.days.indexed)
          if (day.meals.length == 3) d,
      ];
      expect(full, isNotEmpty);
      expect(whole.belowDailyFloor, containsAll(full), reason: '5,000 kcal for the second eater cannot be reached');
    });

    test('a whole day with an eater whose floor is not known is never complete', () {
      final whole = planFromLibrary(
        library,
        start: monday,
        length: 7,
        meals: const [MealSlot.dinner, MealSlot.breakfast, MealSlot.lunch],
        cookingSessionsPerWeek: 7,
        eaters: const [
          LibraryEater(id: 'a', dailyEnergyFloor: 1200),
          LibraryEater(id: 'child', age: 6),
        ],
      );
      final planned = {
        for (final (d, day) in whole.days.indexed)
          if (day.meals.isNotEmpty) d,
      };
      // A child's floor is not modelled: its own reason, never "below"
      // (engine safety review 2026-12-17); still never a complete day.
      expect(whole.floorNotModelled, containsAll(planned));
      final dinner = planFromLibrary(
        library,
        start: monday,
        length: 7,
        eaters: const [LibraryEater(id: 'child')],
      );
      expect(dinner.belowDailyFloor, isEmpty, reason: 'dinner alone is not a day');
      expect(dinner.floorNotModelled, isEmpty, reason: 'dinner alone is not a day');
    });
  });

  test('finding 19: a main meal whose energy is incomplete is a main meal only when its floor reaches 250 kcal', () {
    final raw = copy('plain-oats', 'x-light-dinner')..['meals'] = ['dinner', 'breakfast'];
    // A line with no energy value makes the sum a floor.
    final noEnergy = foods.foods.firstWhere((f) => foods.nutrientsFor(f.code, 100)['energy_kcal']!.amount == null);
    raw['ingredients'] = [...(raw['ingredients'] as List).take(1), line(noEnergy.code, 'stock-cube', 'stock-cube', 1)];
    final r = CatalogRecipe.fromMap(raw);
    final energy = nutrientsPerServing(r, foods)['energy_kcal']!;
    expect(energy.isComplete, isFalse);
    expect(energy.amount ?? 0, lessThan(mainMealMinKcal));
    final lib = withPrivate([raw]);
    expect(lib.skipped, isEmpty);
    expect(lib.plannerRecipe('x-light-dinner').meals, isNot(contains(MealSlot.dinner)));
    expect(lib.plannerRecipe('x-light-dinner').meals, contains(MealSlot.breakfast));
    expect(launchSetErrors(r, foods), contains(contains('needs at least $mainMealMinKcal kcal')));
  });

  test('finding 21: a child\'s salt ceiling follows EFSA 2019 by age', () {
    expect(dailySaltMaxMgFor(null), 5000);
    expect(dailySaltMaxMgFor(0), 500);
    expect(dailySaltMaxMgFor(2), 2750);
    expect(dailySaltMaxMgFor(5), 3250);
    expect(dailySaltMaxMgFor(9), 4250);
    expect(dailySaltMaxMgFor(14), 5000);
    expect(dailySaltMaxMgFor(40), 5000);
    expect(const LibraryEater(id: 'k', age: 3).dailyLimits[saltNutrient], 2750);
    final eaters = householdEaters(const [
      Member(id: 'k', name: 'K', initials: 'K', role: MemberRole.eaterCard, portions: 0.5, age: 5),
    ], owner: const LibraryEater(id: 'eater'));
    expect(eaters.last.dailyLimits[saltNutrient], 3250);
  });

  test('finding 22: the bounds on a person\'s own value per 100 g are the engine\'s', () {
    expect(maxPer100g('g'), 100);
    expect(maxPer100g('kcal'), 900);
    expect(parseOwnValue('12,5', 'g'), 12.5);
    expect(parseOwnValue('101', 'g'), isNull);
    expect(isPlausibleOwnValue(-1, 'mg'), isFalse);
    final code = library.recipes['plain-oats']!.ingredients.first.food;
    expect(() => foods.nutrientsFor(code, 100, overrides: {'salt_g': 150}), throwsArgumentError);
    expect(foods.nutrientsFor(code, 100, overrides: {'salt_g': 1})['salt_g']!.amount, 1);
  });
}

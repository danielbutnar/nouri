// Independent review of the phase 3 "safety" fix group (findings 1, 2, 7, 8,
// 9, 18-22): edge cases that try to break each rule. Rules only tighten
// (0003); an unknown is never taken as safe.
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
  final tax = FoodTaxonomy.standard;
  final monday = DateTime.utc(2026, 12, 14);

  Map<String, dynamic> copy(String id, String newId) => (jsonDecode(jsonEncode(rawById[id])) as Map<String, dynamic>)
    ..remove('computed')
    ..['id'] = newId;

  Map<String, dynamic> line(int food, String? taxon, num g, {bool optional = false}) => {
    'food': 'ciqual:$food',
    'taxon': taxon,
    'shop': taxon,
    'g': g,
    'measure': {'value': g, 'unit': 'g'},
    'name': {'ro': '$taxon', 'en': '$taxon'},
    'optional': optional,
  };

  CatalogRecipe oatsWith(List<Map<String, dynamic>> extra, {List<Map<String, dynamic>> steps = const []}) {
    final raw = copy('plain-oats', 'x-probe');
    (raw['ingredients'] as List).addAll(extra);
    (raw['steps'] as List).addAll(steps);
    return CatalogRecipe.fromMap(raw);
  }

  const feeding = LibraryEater(id: 'b', pregnancy: Pregnancy.breastfeeding);
  const pregnant = LibraryEater(id: 'p', pregnancy: Pregnancy.pregnant);

  group('finding 2: breastfeeding, every hazard', () {
    test('each 0003 part 5 hazard is found, whatever the line', () {
      final cases = <PregnancyHazard, CatalogRecipe>{
        PregnancyHazard.liver: oatsWith([line(40107, 'liver', 50)]),
        PregnancyHazard.unpasteurisedCheese: oatsWith([line(12001, 'burduf', 30)]),
        PregnancyHazard.coldSmokedFish: oatsWith([line(26036, 'smoked-salmon', 30)]),
        PregnancyHazard.alcohol: oatsWith([line(1023, 'spirits', 10)]),
        PregnancyHazard.fishNotKnownLowMercury: oatsWith([line(27011, 'pike', 80)]),
        PregnancyHazard.undercookedMeatOrFish: oatsWith(
          const [],
          steps: [
            {'ro': 'Servește carnea în sânge.', 'en': 'Serve the steak rare.', 'timer_min': 0},
          ],
        ),
        PregnancyHazard.rawEgg: oatsWith(
          [line(22000, 'chicken-egg', 50)],
          steps: [
            {'ro': 'Adaugă gălbenușul crud.', 'en': 'Stir in the raw egg yolk: a raw egg.', 'timer_min': 0},
          ],
        ),
      };
      for (final MapEntry(key: hazard, value: r) in cases.entries) {
        expect(pregnancyHazards(r, foods), contains(hazard), reason: hazard.name);
      }
    });

    test('in the public set, a dish a breastfeeding eater may have has no hazard and is marked safe', () {
      for (final id in library.recipes.keys) {
        final r = library.recipes[id]!;
        final allowed = library.eaterAllows(feeding, id, monday);
        if (allowed) {
          expect(pregnancyHazards(r, foods), isEmpty, reason: id);
          expect(r.pregnancySafe, isTrue, reason: id);
        }
        expect(allowed, library.eaterAllows(pregnant, id, monday), reason: '$id: the same food rules as pregnancy');
      }
    });

    test('a household member who breastfeeds gets the rules as well as the owner', () {
      final eaters = householdEaters(const [
        Member(
          id: 'm',
          name: 'M',
          initials: 'M',
          role: MemberRole.adult,
          portions: 1,
          age: 30,
          pregnancy: Pregnancy.breastfeeding,
        ),
      ], owner: const LibraryEater(id: 'eater'));
      expect(eaters.last.foodSafetyRules, isTrue);
      // The adult floor, never none (engine safety review 2026-12-17); a
      // member has no recorded sex, so the higher one.
      expect(eaters.last.dailyEnergyFloor, 1500);
      final plan = planFromLibrary(library, start: monday, length: 14, eaters: eaters);
      for (final m in plan.days.expand((d) => d.meals)) {
        expect(library.pregnancySafe(m.dishId), isTrue, reason: m.dishId);
      }
    });
  });

  group('finding 7: every fish in the food list and in the food table', () {
    // Updated when the sourced low-mercury list arrived
    // (research/verification/v6-low-mercury-fish.md): the ids in
    // lowMercuryFishTaxa are now allowed on mercury; every other one stays a
    // hazard, as before.
    test('every food-list id under fish and seafood but the low-mercury ones is a hazard, even on a food row '
        'that is not fish', () {
      final fishIds = [
        for (final n in tax.nodes)
          if (tax.ancestors(n.id).any((a) => a.id == 'fish-seafood') || n.id == 'fish-seafood') n.id,
      ];
      expect(fishIds, containsAll(['tuna', 'pike', 'salmon', 'canned-tuna', 'shrimp', 'mussels', 'sturgeon']));
      expect(fishIds, containsAll(lowMercuryFishTaxa));
      for (final id in fishIds.where((id) => !lowMercuryFishTaxa.contains(id))) {
        // ciqual:20009 is a carrot: only the food-list id says fish.
        expect(
          pregnancyHazards(oatsWith([line(20009, id, 50)]), foods),
          contains(PregnancyHazard.fishNotKnownLowMercury),
          reason: id,
        );
      }
    });

    test('every fish and seafood row of the food table is a hazard without a food-list id', () {
      var n = 0;
      for (final f in foods.foods.where(
        (f) => const {'0405', '0406', '0407', '0408', '0409'}.contains(f.subgroupCode),
      )) {
        n++;
        expect(
          pregnancyHazards(oatsWith([line(f.code, null, 50)]), foods),
          contains(PregnancyHazard.fishNotKnownLowMercury),
          reason: '${f.code} ${f.nameEn}',
        );
      }
      expect(n, greaterThan(50));
      // Swordfish and shark, the species EFSA names, are among them.
      expect(foods.food(26082), isNotNull);
    });
  });

  group('finding 8: wine, beer and brandy in a fast dish', () {
    test('any alcoholic line caps a strict dish at an oil day; a fish dish stays a fish day', () {
      for (final (code, taxon) in [(1023, 'spirits'), (5219, 'spirits'), (5001, 'beer'), (5214, 'cooking-wine')]) {
        final r = oatsWith([line(code, taxon, 20)]);
        expect(fastFit(r, foods), FastType.oil, reason: '$code $taxon');
      }
      // Every food of the table with alcohol is an alcoholic line by its value.
      for (final f in foods.foods) {
        final a = foods.nutrientsFor(f.code, 100)['alcohol_g'];
        if (a != null && a.kind == NutrientValueKind.value && a.amount! >= 0.5) {
          expect(
            isAlcoholLine(oatsWith([line(f.code, null, 10)]).ingredients.last, foods),
            isTrue,
            reason: '${f.code}',
          );
        }
      }
      expect(fastFit(oatsWith([line(5214, 'cooking-wine', 20), line(27011, 'pike', 80)]), foods), FastType.fish);
    });

    test('an optional glass of wine counts too', () {
      expect(fastFit(oatsWith([line(5214, 'cooking-wine', 20, optional: true)]), foods), FastType.oil);
    });
  });

  group('finding 9: composite foods, every allergen', () {
    // Per allergen since the engine safety review (2026-12-17): refused for
    // every allergen the dish's label-check foods may carry, as before for
    // those; an avoider of fish or shellfish, which none of them can hold,
    // keeps it (the old all-or-nothing rule left a peanut avoider one dish).
    test('composite shop foods vary by product, so a dish with one is refused for each allergen they may carry', () {
      for (final id in [
        'stock-cube', 'chicken-stock', 'smoked-sausage', 'ham', 'bacon', 'white-bread', 'breadcrumbs', 'biscuits', //
        'mayonnaise', 'ketchup', 'mustard', 'margarine', 'hummus', 'falafel', 'gnocchi', 'egg-noodles', 'lasagne',
        'processed-cheese', 'ice-cream', 'hazelnut-spread', 'zacusca', 'oat-drink', 'sarmale', 'ciorba-de-perisoare',
      ]) {
        expect(tax.allergensVary(id), isTrue, reason: id);
      }
      const id = 'bacon-and-cabbage-soup';
      expect(recipeAllergensUnknown(library.recipes[id]!), isTrue);
      const shellfishOrFish = {Allergen.fish, Allergen.crustaceans, Allergen.molluscs};
      for (final a in Allergen.values) {
        final eater = LibraryEater(
          id: 'a',
          rules: DietRules(allergens: {a}),
        );
        expect(library.eaterAllows(eater, id, monday), shellfishOrFish.contains(a), reason: a.name);
      }
    });
  });

  test('finding 19: a dish with no known energy at all is never a main meal', () {
    final noEnergy = foods.foods.where((f) => foods.nutrientsFor(f.code, 100)['energy_kcal']!.amount == null).first;
    final raw = copy('plain-oats', 'x-no-energy')
      ..['meals'] = ['dinner', 'breakfast']
      ..['ingredients'] = [line(noEnergy.code, 'stock-cube', 1)..['shop'] = 'stock-cube'];
    final r = CatalogRecipe.fromMap(raw);
    expect(nutrientsPerServing(r, foods)['energy_kcal']!.amount, anyOf(isNull, 0));
    expect(launchSetErrors(r, foods), contains(contains('kcal')));
  });

  group('finding 21: children', () {
    test('a plan never gives a young child more salt in a day than their ceiling, at their share', () {
      const child = LibraryEater(id: 'k', age: 2, shareQuarters: 2);
      final plan = planFromLibrary(
        library,
        start: monday,
        length: 14,
        meals: const [MealSlot.dinner, MealSlot.breakfast, MealSlot.lunch],
        cookingSessionsPerWeek: 7,
        eaters: const [
          LibraryEater(id: 'a', age: 40),
          child,
        ],
      );
      expect(plan.days.expand((d) => d.meals), isNotEmpty);
      for (final day in plan.days) {
        var salt = 0.0;
        for (final m in day.meals) {
          final mg = library.plannerRecipe(m.dishId).nutrients[saltNutrient];
          expect(mg, isNotNull, reason: m.dishId);
          salt += mg! * child.shareQuarters / 4 * m.step(child.id) / 4;
        }
        expect(salt, lessThanOrEqualTo(dailySaltMaxMgFor(2) + 1), reason: '${day.date}');
      }
    });
  });

  group('finding 22: the bounds on own values', () {
    test('micrograms are bounded however the unit is spelt, and the food table spells it µg', () {
      final units = {for (final n in foods.nutrients) n.unit};
      for (final unit in units) {
        expect(maxPer100g(unit), isNotNull, reason: 'unit "$unit" has no bound');
      }
      for (final unit in ['ug', '\u00b5g', '\u03bcg', 'mcg']) {
        expect(maxPer100g(unit), 100000000, reason: unit);
        expect(parseOwnValue('100000001', unit), isNull, reason: unit);
      }
      final folate = foods.nutrients.firstWhere((n) => n.id == 'folate_ug');
      expect(isPlausibleOwnValue(2e8, folate.unit), isFalse);
      final code = library.recipes['plain-oats']!.ingredients.first.food;
      expect(() => foods.nutrientsFor(code, 100, overrides: {'folate_ug': 2e8}), throwsArgumentError);
    });

    test('a stored value is checked by its nutrient id', () {
      for (final n in foods.nutrients) {
        expect(unitOfNutrientId(n.id), isNotNull, reason: n.id);
        expect(maxPer100g(unitOfNutrientId(n.id)!), maxPer100g(n.unit), reason: n.id);
      }
      expect(isPlausibleOwnValueFor('salt_g', 150), isFalse);
      expect(isPlausibleOwnValueFor('salt_g', 2), isTrue);
      expect(isPlausibleOwnValueFor('energy_kcal', 901), isFalse);
      expect(isPlausibleOwnValueFor('folate_ug', -1), isFalse);
    });
  });
}

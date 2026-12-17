// Computed tags of a recipe serving (0008 point 3; research/recipes/
// computed-tags.md): potassium and vitamin K1 bands, the tyramine flag, the
// cost per serving from a price pack, and the food rules a medicine rule can
// ask for. Prices here are made up.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _data = '../../app/assets/data';

const _tyramineCount = 31;
const _k1UnknownCount = 40; // 38 before the 11 classic staples (2026-12-17)
const _potassiumUnknownCount = 3;

Map<String, dynamic> _json(String name) => jsonDecode(File('$_data/$name').readAsStringSync()) as Map<String, dynamic>;

ServingNutrient _n(String id, double? amount, {List<int> missing = const []}) => ServingNutrient(
  nutrient: id,
  unit: 'x',
  amount: amount,
  missingFrom: missing,
  traceFrom: const [],
  belowLimitFrom: const [],
  sources: const {'ciqual'},
);

Map<String, dynamic> _pack(Map<String, Object?> stores) => {
  'format': 'nouri-prices/1',
  'source': 'Monitorul Prețurilor (Consiliul Concurenței)',
  'sourceUrl': 'https://monitorulpreturilor.info/',
  'collectedOn': '2026-12-16',
  'robotsCheckedOn': '2026-12-16',
  'robotsAllowed': true,
  'stores': stores,
};

void main() {
  final foods = FoodTable.fromJson(_json('foods.json'));
  final shop = ShopCatalog.fromJson(_json('shop.json'));
  final publicJson = _json('recipes.json');
  final library = RecipeLibrary(foods: foods, shop: shop, public: RecipePack.fromJson(publicJson));

  CatalogRecipe edited(String id, void Function(Map<String, dynamic> r) edit) {
    final raw = jsonDecode(
      jsonEncode((publicJson['recipes'] as List).firstWhere((r) => (r as Map)['id'] == id)),
    ) as Map<String, dynamic>;
    edit(raw);
    return RecipePack.fromJson({
      'format': recipeFormat,
      'private': true,
      'recipes': [raw],
    }).recipes[id]!;
  }

  group('bands', () {
    test('limits: 15 % and 30 % of the EU reference values, vitamin K very high from 150 µg', () {
      expect(potassiumLimits.moderate, 2000 * 0.15);
      expect(potassiumLimits.high, 2000 * 0.30);
      expect(vitaminK1Limits.moderate, 75 * 0.15);
      expect(vitaminK1Limits.high, 75 * 0.30);
      expect(vitaminK1Limits.veryHigh, 150);
      expect(potassiumLimits.veryHigh, isNull);
      expect(potassiumLimits.bandOf(299.9), NutrientBand.low);
      expect(potassiumLimits.bandOf(300), NutrientBand.moderate);
      expect(potassiumLimits.bandOf(600), NutrientBand.high);
      expect(potassiumLimits.bandOf(100000), NutrientBand.high);
      expect(vitaminK1Limits.bandOf(150), NutrientBand.veryHigh);
    });

    test('a complete sum gets its band', () {
      final tag = bandTag({'potassium_mg': _n('potassium_mg', 120)}, potassiumLimits);
      expect(tag.band, NutrientBand.low);
      expect(tag.isFloor, isFalse);
    });

    test('a floor below high is not known, never low', () {
      final tag = bandTag({
        'potassium_mg': _n('potassium_mg', 120, missing: [2]),
      }, potassiumLimits);
      expect(tag.band, isNull);
      expect(tag.isFloor, isTrue);
      expect(
        bandTag({
          'potassium_mg': _n('potassium_mg', 450, missing: [2]),
        }, potassiumLimits).band,
        isNull,
      );
    });

    test('a floor already high is high (it can only be higher)', () {
      expect(
        bandTag({
          'vit_k1_ug': _n('vit_k1_ug', 30, missing: [0]),
        }, vitaminK1Limits).band,
        NutrientBand.high,
      );
      expect(
        bandTag({
          'vit_k1_ug': _n('vit_k1_ug', 200, missing: [0]),
        }, vitaminK1Limits).band,
        NutrientBand.veryHigh,
      );
    });

    test('no value at all is not known', () {
      expect(
        bandTag({
          'vit_k1_ug': _n('vit_k1_ug', null, missing: [0, 1]),
        }, vitaminK1Limits).band,
        isNull,
      );
    });

    test('on the real catalogue: every band agrees with the engine sum, unknowns are floors', () {
      for (final id in library.recipes.keys) {
        final tags = library.tags(id);
        for (final tag in [tags.potassium, tags.vitaminK1]) {
          final per = library.perServing(id)[tag.limits.nutrient]!;
          expect(tag.amount, per.amount, reason: id);
          if (tag.band == null) expect(tag.isFloor || tag.amount == null, isTrue, reason: id);
          if (tag.band != null && tag.isFloor) {
            expect(tag.amount, greaterThanOrEqualTo(tag.limits.high), reason: id);
          }
        }
      }
    });
  });

  group('tyramine', () {
    test('every flagged food is in the food list', () {
      for (final id in tyramineFoods.keys) {
        expect(FoodTaxonomy.standard.contains(id), isTrue, reason: id);
      }
    });

    test('sarmale in sour cabbage are flagged for the sauerkraut', () {
      final hits = library.tags('sarma-sour-cabbage-rolls').tyramine;
      expect(hits.map((h) => h.foodId), contains('sauerkraut'));
      expect(hits.first.kind, 'fermented vegetable');
      expect(hits.first.gramsPerServing, greaterThan(0));
    });

    test('a food made of a flagged food is flagged through it (sarmale contain sauerkraut)', () {
      final r = edited('sarma-sour-cabbage-rolls', (raw) {
        for (final ing in raw['ingredients'] as List) {
          if ((ing as Map)['taxon'] == 'sauerkraut') ing['taxon'] = 'sarmale';
        }
      });
      expect(tyramineHits(r).map((h) => h.foodId), contains('sauerkraut'));
    });

    test('a dish without aged, cured or fermented food is not flagged', () {
      final plain = library.recipes.keys.where((id) => !library.tags(id).hasTyramine).toList();
      expect(plain, isNotEmpty);
      for (final id in plain) {
        for (final ing in library.recipes[id]!.ingredients) {
          expect(tyramineFoods.containsKey(ing.taxon), isFalse, reason: '$id ${ing.taxon}');
        }
      }
    });
  });

  group('cost per serving', () {
    // Every class of the recipe at 1 ban a gram (1,000 bani for 1 kg) at Lidl.
    Map<String, Object?> allAt(CatalogRecipe r, int baniPerKg, {Set<String> skip = const {}}) => {
      for (final i in r.ingredients)
        if (i.shop != null && !skip.contains(i.shop))
          i.shop!: [
            {
              'product': '${i.shop} 1 kg',
              'sizeValue': 1000,
              'sizeUnit': 'g',
              'bani': baniPerKg,
              'seenOn': '2026-12-14',
            },
          ],
    };
    final recipe = library.recipes['sarma-sour-cabbage-rolls']!;
    final usedGrams = recipe.ingredients.where((i) => !i.optional && i.shop != null).fold(0.0, (s, i) => s + i.grams);

    test('no price pack: no cost, never a made-up price', () {
      expect(library.costPerServing(recipe.id, null), isNull);
    });

    test('at one chain: the grams used times the lowest unit price, per serving, dated and sourced', () {
      final pack = PricePack.fromJson(_pack({'lidl': allAt(recipe, 1000)}));
      final cost = library.costPerServing(recipe.id, pack, store: Store.lidl)!;
      expect(cost.bani, (usedGrams / recipe.servings).round());
      expect(cost.isComplete, isTrue);
      expect(cost.store, Store.lidl);
      expect(cost.collectedOn, DateTime.utc(2026, 12, 16));
      expect(cost.oldestSeenOn, DateTime.utc(2026, 12, 14));
      expect(cost.source, contains('Monitorul Prețurilor'));
    });

    test('a class without a price leaves the cost unknown and names the line', () {
      final missingClass = recipe.ingredients.firstWhere((i) => !i.optional && i.shop != null).shop!;
      final pack = PricePack.fromJson(
        _pack({
          'lidl': allAt(recipe, 1000, skip: {missingClass}),
        }),
      );
      final cost = library.costPerServing(recipe.id, pack, store: Store.lidl)!;
      expect(cost.bani, isNull);
      expect(cost.missingFrom, isNotEmpty);
      for (final line in cost.missingFrom) {
        expect(recipe.ingredients[line].shop, missingClass);
      }
      expect(cost.knownBani, lessThan((usedGrams / recipe.servings).round()));
      // Another chain with no prices at all: nothing is known.
      expect(library.costPerServing(recipe.id, pack, store: Store.kaufland)!.knownBani, 0);
    });

    test('without a chain: the median of the chains\' lowest unit prices', () {
      final three = PricePack.fromJson(
        _pack({'lidl': allAt(recipe, 1000), 'kaufland': allAt(recipe, 2000), 'penny': allAt(recipe, 4000)}),
      );
      expect(library.costPerServing(recipe.id, three)!.bani, (usedGrams * 2 / recipe.servings).round());
      final two = PricePack.fromJson(_pack({'lidl': allAt(recipe, 1000), 'kaufland': allAt(recipe, 3000)}));
      expect(library.costPerServing(recipe.id, two)!.bani, (usedGrams * 2 / recipe.servings).round());
    });

    test('the planner\'s budget tier (0013 Q14 T5) gets the cost per serving from a loaded pack, none without', () {
      final everyClass = <String, Object?>{for (final r in library.recipes.values) ...allAt(r, 1000)};
      final pack = PricePack.fromJson(_pack({'lidl': everyClass}));
      for (final id in library.recipes.keys) {
        expect(library.plannerRecipe(id).costBani, isNull, reason: id);
        expect(
          library.plannerRecipe(id, prices: pack, store: Store.lidl).costBani,
          library.costPerServing(id, pack, store: Store.lidl)!.bani,
          reason: id,
        );
      }
      expect(library.plannerRecipe(recipe.id, prices: pack, store: Store.lidl).costBani, isPositive);
      // The cached recipe is not changed by a priced read.
      expect(library.plannerRecipe(recipe.id).costBani, isNull);

      const tuning = defaultPlannerTuning;
      final budget = 1 + tuning.relaxOrder.length + tuning.tiers.indexWhere((t) => t.id == 'budget');
      final start = DateTime.utc(2026, 12, 16);
      final unpriced = planFromLibrary(library, start: start, length: 7);
      final priced = planFromLibrary(library, start: start, length: 7, prices: pack, store: Store.lidl);
      expect(unpriced.result!.objective[budget], 0, reason: 'no pack: every cost unknown, the tier is flat');
      expect(priced.result!.objective[budget], isNegative, reason: 'a loaded pack gives the tier a cost');
      // A pack whose chain has no prices leaves the tier flat again.
      final elsewhere = planFromLibrary(library, start: start, length: 7, prices: pack, store: Store.kaufland);
      expect(elsewhere.result!.objective[budget], 0);
    });

    test('a priced piece without a piece weight is not guessed', () {
      final r = library.recipes['sarma-sour-cabbage-rolls']!;
      final line = r.ingredients.firstWhere((i) => i.shop != null && shop[i.shop!]!.gramsPerPiece == null);
      final prices = allAt(r, 1000)
        ..[line.shop!] = [
          {'product': 'x 1 buc', 'sizeValue': 1, 'sizeUnit': 'piece', 'bani': 100, 'seenOn': '2026-12-14'},
        ];
      final cost = library.costPerServing(r.id, PricePack.fromJson(_pack({'lidl': prices})), store: Store.lidl)!;
      expect(cost.bani, isNull);
      expect(cost.missingFrom.map((i) => r.ingredients[i].shop), contains(line.shop));
    });
  });

  group('food rules (for medicine rules; none bundled yet)', () {
    RecipeTags tags({NutrientBand? k, NutrientBand? p, bool tyramine = false}) => RecipeTags(
      potassium: BandTag(limits: potassiumLimits, band: p, amount: 1, missingFrom: const []),
      vitaminK1: BandTag(limits: vitaminK1Limits, band: k, amount: 1, missingFrom: const []),
      tyramine: [if (tyramine) const TyramineHit(line: 0, foodId: 'salami', kind: 'k', gramsPerServing: 10)],
    );

    test('no rule keeps every dish', () {
      expect(keepsFoodRules(tags(tyramine: true), const {}), isTrue);
    });

    test('each rule only removes dishes; an unknown amount under a limit is refused', () {
      expect(keepsFoodRules(tags(tyramine: true), {RecipeFoodRule.avoidTyramine}), isFalse);
      expect(keepsFoodRules(tags(k: NutrientBand.low, p: NutrientBand.low), {RecipeFoodRule.avoidTyramine}), isTrue);
      expect(keepsFoodRules(tags(k: NutrientBand.veryHigh), {RecipeFoodRule.noVeryHighVitaminK}), isFalse);
      expect(keepsFoodRules(tags(k: NutrientBand.high), {RecipeFoodRule.noVeryHighVitaminK}), isTrue);
      expect(keepsFoodRules(tags(), {RecipeFoodRule.noVeryHighVitaminK}), isFalse);
      expect(keepsFoodRules(tags(p: NutrientBand.high), {RecipeFoodRule.limitPotassium}), isFalse);
      expect(keepsFoodRules(tags(p: NutrientBand.moderate), {RecipeFoodRule.limitPotassium}), isTrue);
      expect(keepsFoodRules(tags(), {RecipeFoodRule.limitPotassium}), isFalse);
    });

    test('a vitamin K1 floor below very high is refused: the missing lines could carry it over', () {
      RecipeTags k1(double amount, {List<int> missing = const []}) => recipeTags(library.recipes.values.first, {
        'potassium_mg': _n('potassium_mg', 10),
        'vit_k1_ug': _n('vit_k1_ug', amount, missing: missing),
      });
      final floor = k1(30, missing: [0]);
      expect(floor.vitaminK1.band, NutrientBand.high);
      expect(floor.vitaminK1.isExact, isFalse);
      expect(keepsFoodRules(floor, {RecipeFoodRule.noVeryHighVitaminK}), isFalse);
      // Complete and high: kept; a floor already very high: exact, refused.
      expect(keepsFoodRules(k1(30), {RecipeFoodRule.noVeryHighVitaminK}), isTrue);
      expect(k1(200, missing: [0]).vitaminK1.isExact, isTrue);
      expect(keepsFoodRules(k1(200, missing: [0]), {RecipeFoodRule.noVeryHighVitaminK}), isFalse);
      // Potassium has no band above high: a high floor is exact.
      expect(
        bandTag({
          'potassium_mg': _n('potassium_mg', 700, missing: [1]),
        }, potassiumLimits).isExact,
        isTrue,
      );
    });

    test('a rule through DietRules removes the flagged dishes from what the library keeps', () {
      final rules = DietRules(medicine: (r, _) => keepsFoodRules(library.tags(r.id), {RecipeFoodRule.avoidTyramine}));
      final date = DateTime.utc(2026, 12, 16);
      for (final id in library.recipes.keys) {
        if (library.tags(id).hasTyramine) expect(library.keeps(id, rules, date), isFalse, reason: id);
      }
    });
  });

  group("the person's own values (0006 point 1)", () {
    // A recipe with potassium known on every line.
    final id = library.recipes.keys.firstWhere((id) => library.perServing(id)['potassium_mg']!.isComplete);
    final recipe = library.recipes[id]!;
    final line = recipe.ingredients.firstWhere((i) => !i.optional && i.edibleGrams > 0);

    test('a value for a food of the recipe changes its numbers and is summed as the person\'s', () {
      final table = library.perServing(id)['potassium_mg']!.amount!;
      final own = {
        line.food: {'potassium_mg': 5000.0},
      };
      final mine = library.perServing(id, overrides: own)['potassium_mg']!;
      expect(mine.amount, greaterThan(table));
      expect(mine.sources, contains(userSource));
      expect(library.tags(id, overrides: own).potassium.band, NutrientBand.high);
      // The cached numbers (plan, other people) stay the table's.
      expect(library.perServing(id)['potassium_mg']!.amount, table);
      expect(library.perServing(id)['potassium_mg']!.sources, isNot(contains(userSource)));
    });

    test('energy values move the dish range and name the source', () {
      final ranged = library.recipes.keys.firstWhere((i) => library.dish(i).nutrientSource != null);
      final food = library.recipes[ranged]!.ingredients.firstWhere((i) => !i.optional && i.edibleGrams > 0).food;
      final own = {
        food: {'energy_kcal': 900.0, 'protein_g': 100.0},
      };
      final plain = library.dish(ranged);
      final mine = library.dishFor(ranged, own);
      expect(mine.perPortion.kcal.max, greaterThan(plain.perPortion.kcal.max));
      expect(mine.nutrientSource, contains('your own values'));
      expect(plain.nutrientSource, isNot(contains('your own values')));
      expect(identical(library.dish(ranged), plain), isTrue);
    });

    test('values for other foods or unknown nutrients are left out, never an error', () {
      final other = foods.foods.firstWhere((f) => recipe.ingredients.every((i) => i.food != f.code)).code;
      expect(
        library.ownValuesFor(id, {
          other: {'potassium_mg': 1.0},
          line.food: {'no_such_nutrient': 3.0, 'potassium_mg': double.nan},
        }),
        isEmpty,
      );
      expect(
        identical(
          library.dishFor(id, {
            other: {'energy_kcal': 1.0},
          }),
          library.dish(id),
        ),
        isTrue,
      );
      expect(
        library
            .perServing(
              id,
              overrides: {
                line.food: {'no_such_nutrient': 3.0},
              },
            )['potassium_mg']!
            .amount,
        library.perServing(id)['potassium_mg']!.amount,
      );
    });
  });

  // The public-set counts the phase record quotes (docs/phases/phase-3-food-data.md, Recipes, "Computed tags"),
  // pinned so the record cannot drift from the engine (completeness critic, 2026-12-17: it said 111 recipes).
  test('public set: tyramine, vitamin K1 not known and potassium not known, as the phase record says', () {
    final ids = library.recipes.keys.toList();
    final tags = [for (final id in ids) library.tags(id)];
    expect(ids, hasLength(126)); // 115 plus the 11 classic staples (phase 3b, wired 2026-12-17)
    expect(tags.where((t) => t.hasTyramine).length, _tyramineCount);
    expect(tags.where((t) => !t.vitaminK1.isKnown).length, _k1UnknownCount);
    expect(tags.where((t) => !t.potassium.isKnown).length, _potassiumUnknownCount);
  });
}

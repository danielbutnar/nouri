// Computed tags of a recipe serving (0008 point 3; research/recipes/
// computed-tags.md): potassium and vitamin K1 bands, the tyramine flag, the
// cost per serving from a price pack, and the food rules a medicine rule can
// ask for. Prices here are made up.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _data = '../../app/assets/data';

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

    test('a rule through DietRules removes the flagged dishes from what the library keeps', () {
      final rules = DietRules(medicine: (r, _) => keepsFoodRules(library.tags(r.id), {RecipeFoodRule.avoidTyramine}));
      final date = DateTime.utc(2026, 12, 16);
      for (final id in library.recipes.keys) {
        if (library.tags(id).hasTyramine) expect(library.keeps(id, rules, date), isFalse, reason: id);
      }
    });
  });
}

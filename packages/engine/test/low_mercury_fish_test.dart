// The sourced low-mercury fish list (0003 part 5; research/verification/
// v6-low-mercury-fish.md): only the LOW verdicts are allowed in pregnancy and
// while breastfeeding; every other fish id and fish food stays refused, and
// the listeria and raw-fish rules still refuse smoked or raw low-mercury fish.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _data = '../../app/assets/data';
const _note = '../../research/verification/v6-low-mercury-fish.md';

Map<String, dynamic> _json(String name) => jsonDecode(File('$_data/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final foods = FoodTable.fromJson(_json('foods.json'));
  final shop = ShopCatalog.fromJson(_json('shop.json'));
  final publicJson = _json('recipes.json');
  final library = RecipeLibrary(foods: foods, shop: shop, public: RecipePack.fromJson(publicJson));
  final rawById = {for (final r in (publicJson['recipes'] as List).cast<Map<String, dynamic>>()) r['id'] as String: r};
  final tax = FoodTaxonomy.standard;
  final monday = DateTime.utc(2026, 12, 14);
  const fishSubgroups = {'0405', '0406', '0407', '0408', '0409', '0904'};
  const eaters = [
    LibraryEater(id: 'p', pregnancy: Pregnancy.pregnant),
    LibraryEater(id: 'b', pregnancy: Pregnancy.breastfeeding),
  ];

  Map<String, dynamic> line(int food, String? taxon, num g) => {
    'food': 'ciqual:$food',
    'taxon': taxon,
    'shop': taxon == null ? 'salmon' : (shop.ids.contains(taxon) ? taxon : 'salmon'),
    'g': g,
    'measure': {'value': g, 'unit': 'g'},
    'name': {'ro': '$taxon', 'en': '$taxon'},
    'optional': false,
  };

  /// plain-oats (pregnancy-safe, no fish) with [extra] lines, marked
  /// pregnancy-safe unless [safe] is false (a recipe marked safe with a
  /// hazard fails the build check and is left out of a library).
  Map<String, dynamic> oatsWith(
    String id,
    List<Map<String, dynamic>> extra, {
    List<Map<String, String>>? steps,
    bool safe = true,
  }) {
    final raw = (jsonDecode(jsonEncode(rawById['plain-oats'])) as Map<String, dynamic>)
      ..remove('computed')
      ..['id'] = id
      ..['pregnancy_safe'] = safe
      ..['fast'] = 'fish';
    (raw['ingredients'] as List).addAll(extra);
    if (steps != null) {
      (raw['steps'] as List).addAll([
        for (final s in steps) {...s, 'timer_min': 0},
      ]);
    }
    return raw;
  }

  RecipeLibrary withPrivate(List<Map<String, dynamic>> recipes) => RecipeLibrary(
    foods: foods,
    shop: shop,
    public: RecipePack.fromJson(publicJson),
    private: RecipePack.fromJson({'format': recipeFormat, 'private': true, 'recipes': recipes}),
  );

  bool allowedForAll(RecipeLibrary lib, String id) => eaters.every((e) => lib.eaterAllows(e, id, monday));

  final fishIds = [
    for (final n in tax.nodes)
      if (n.id == 'fish-seafood' || tax.ancestors(n.id).any((a) => a.id == 'fish-seafood')) n.id,
  ];

  // One LOW CIQUAL food per LOW id, cooked or raw-to-be-cooked, not smoked.
  const lowFoodFor = {
    'trout': 27008,
    'salmon': 26036,
    'pollock': 26006,
    'mackerel': 26051,
    'sardines': 26065,
    'anchovies': 26079,
    'shrimp': 10021,
    'crab': 10039,
    'lobster': 10010,
    'crayfish': 10030,
    'squid': 10001,
    'octopus': 10018,
  };

  group('the list is the research note, nothing more', () {
    final note = File(_note).readAsStringSync();

    test('the food-list ids are the note\'s LOW ids', () {
      final m = RegExp(r'\*\*LOW ids \((\d+)\):\*\* ([^\n]+)').firstMatch(note)!;
      final ids = m.group(2)!.replaceAll('.', '').split(',').map((s) => s.trim()).toSet();
      expect(ids.length, int.parse(m.group(1)!));
      expect(lowMercuryFishTaxa, ids);
      expect(fishIds, containsAll(lowMercuryFishTaxa));
    });

    test('the CIQUAL foods are the LOW rows of the note\'s appendix, all fish or seafood foods', () {
      final rows = RegExp(r'^\| (\d+) \| LOW \|', multiLine: true).allMatches(note).map((m) => int.parse(m.group(1)!));
      expect(lowMercuryFishFoods, rows.toSet());
      for (final code in lowMercuryFishFoods) {
        final f = foods.food(code);
        expect(f, isNotNull, reason: '$code');
        expect(fishSubgroups, contains(f!.subgroupCode), reason: '$code ${f.nameEn}');
      }
    });
  });

  group('independent review: what slipped past the gates', () {
    test('mussels and cockles are not clearly low in mercury, so they are refused', () {
      expect(lowMercuryFishTaxa, isNot(contains('mussels')));
      for (final code in [10013, 10014, 10026, 10028, 10034, 10081]) {
        expect(lowMercuryFishFoods, isNot(contains(code)), reason: '$code');
      }
      for (final (food, taxon) in [(10014, 'mussels'), (10013, 'mussels'), (10014, 'shrimp'), (10034, 'squid')]) {
        final r = CatalogRecipe.fromMap(oatsWith('x', [line(food, taxon, 80)]));
        expect(pregnancyHazards(r, foods), contains(PregnancyHazard.fishNotKnownLowMercury), reason: '$food $taxon');
      }
    });

    test('a mixed dish naming fish is a fish line: refused under a LOW id and with no id', () {
      const dishes = {
        26270: 'Pizza, tuna',
        25431: 'Sandwich, baguette, tuna',
        25513: 'Large round sandwich with lettuce, tuna, anchovy',
        25601: 'Tuna salad, with vegetables, canned',
        25456: 'Sushi or maki, with seafood products',
        25242: 'Paella (fruits de mer, colin)',
        25904: 'Soup, fish and/or crustacean',
        11194: 'Fish sauce',
        8933: 'Fish quenelle, raw',
        10082: 'Mussels, in a broth',
      };
      for (final MapEntry(key: code, value: what) in dishes.entries) {
        final f = foods.food(code)!;
        expect(fishSubgroups, isNot(contains(f.subgroupCode)), reason: what);
        expect(isFishOrSeafoodFood(f), isTrue, reason: what);
        for (final taxon in ['salmon', 'anchovies', 'shrimp', null]) {
          final r = CatalogRecipe.fromMap(oatsWith('x', [line(code, taxon, 80)]));
          expect(pregnancyHazards(r, foods), contains(PregnancyHazard.fishNotKnownLowMercury), reason: '$what $taxon');
        }
      }
      final lib = withPrivate([
        oatsWith('x-pizza', [line(26270, 'salmon', 80)], safe: false),
      ]);
      expect(lib.skipped, isEmpty);
      for (final e in eaters) {
        expect(lib.eaterAllows(e, 'x-pizza', monday), isFalse, reason: '${e.pregnancy}');
      }
    });

    test('a smoked or raw fish dish outside the fish groups is still refused as smoked or raw', () {
      final smoked = pregnancyHazards(CatalogRecipe.fromMap(oatsWith('x', [line(25488, 'salmon', 80)])), foods);
      expect(smoked, contains(PregnancyHazard.coldSmokedFish));
      final sushi = pregnancyHazards(CatalogRecipe.fromMap(oatsWith('x', [line(25456, 'salmon', 80)])), foods);
      expect(sushi, contains(PregnancyHazard.undercookedMeatOrFish));
    });

    test('foods that only borrow a fish word are not fish', () {
      // Oyster mushroom, gooseberry (groseille à maquereau), tomato and
      // aubergine "caviar", roebuck venison.
      for (final code in [20114, 13020, 11215, 25624, 14000]) {
        final f = foods.food(code)!;
        expect(isFishOrSeafoodFood(f), isFalse, reason: '$code ${f.nameEn}');
        final r = CatalogRecipe.fromMap(oatsWith('x', [line(code, null, 30)]));
        expect(pregnancyHazards(r, foods), isNot(contains(PregnancyHazard.fishNotKnownLowMercury)), reason: '$code');
      }
    });

    test('a misspelt, unknown or child-less fish id on a LOW food fails closed', () {
      // Not kebab case: the recipe does not even parse.
      for (final taxon in ['Salmon', 'salmon ']) {
        expect(() => CatalogRecipe.fromMap(oatsWith('x', [line(26036, taxon, 80)])), throwsA(anything), reason: taxon);
      }
      for (final taxon in ['salmn', 'wild-salmon', 'fish-seafood', 'sea-fish', 'preserved-fish']) {
        final r = CatalogRecipe.fromMap(oatsWith('x', [line(26036, taxon, 80)]));
        expect(pregnancyHazards(r, foods), contains(PregnancyHazard.fishNotKnownLowMercury), reason: taxon);
      }
    });

    test('a fish id whose CIQUAL food is missing from the table is judged by its id alone', () {
      for (final (taxon, refused) in [('tuna', true), ('cod', true), ('salmon', false)]) {
        final r = CatalogRecipe.fromMap(oatsWith('x', [line(99999999, taxon, 80)]));
        expect(pregnancyHazards(r, foods).contains(PregnancyHazard.fishNotKnownLowMercury), refused, reason: taxon);
      }
    });
  });

  group('pregnancy and breastfeeding', () {
    test('every LOW id on a LOW food is allowed', () {
      expect(lowFoodFor.keys.toSet(), lowMercuryFishTaxa.difference({'smoked-salmon', 'smoked-mackerel'}));
      final recipes = [
        for (final MapEntry(key: taxon, value: food) in lowFoodFor.entries)
          oatsWith('x-$taxon', [line(food, taxon, 80)]),
      ];
      final lib = withPrivate(recipes);
      expect(lib.skipped, isEmpty);
      for (final taxon in lowFoodFor.keys) {
        expect(pregnancyHazards(lib.recipes['x-$taxon']!, foods), isEmpty, reason: taxon);
        expect(allowedForAll(lib, 'x-$taxon'), isTrue, reason: taxon);
      }
    });

    test('every other fish and seafood id is refused, on a fish food and on a food that is not fish', () {
      final others = fishIds.where((id) => !lowMercuryFishTaxa.contains(id)).toList();
      expect(others, containsAll(['tuna', 'canned-tuna', 'cod', 'hake', 'herring', 'pike', 'carp', 'catfish']));
      expect(others, containsAll(['sprats', 'plaice', 'clams', 'oysters', 'sea-bass', 'sea-bream', 'fish-roe']));
      for (final id in others) {
        for (final food in [26036, 20009]) {
          final r = CatalogRecipe.fromMap(oatsWith('x', [line(food, id, 80)]));
          expect(pregnancyHazards(r, foods), contains(PregnancyHazard.fishNotKnownLowMercury), reason: '$id $food');
        }
      }
    });

    test('generic tuna and canned tuna are refused for both eaters', () {
      final lib = withPrivate([
        oatsWith('x-tuna', [line(26053, 'tuna', 80)], safe: false),
        oatsWith('x-canned-tuna', [line(26039, 'canned-tuna', 80)], safe: false),
      ]);
      expect(lib.skipped, isEmpty);
      for (final id in ['x-tuna', 'x-canned-tuna']) {
        expect(pregnancyHazards(lib.recipes[id]!, foods), contains(PregnancyHazard.fishNotKnownLowMercury));
        for (final e in eaters) {
          expect(lib.eaterAllows(e, id, monday), isFalse, reason: '$id ${e.pregnancy}');
        }
        expect(lib.eaterAllows(const LibraryEater(id: 'n'), id, monday), isTrue, reason: id);
      }
    });

    test('every fish food off the list is refused, even under a LOW id', () {
      var n = 0;
      for (final f in foods.foods.where((f) => fishSubgroups.contains(f.subgroupCode))) {
        if (lowMercuryFishFoods.contains(f.code)) continue;
        n++;
        for (final taxon in ['salmon', null]) {
          final r = CatalogRecipe.fromMap(oatsWith('x', [line(f.code, taxon, 50)]));
          expect(
            pregnancyHazards(r, foods),
            contains(PregnancyHazard.fishNotKnownLowMercury),
            reason: '${f.code} ${f.nameEn} $taxon',
          );
        }
      }
      expect(n, greaterThan(150));
      // Swordfish (26082) and fresh tuna (26053) are among them.
      expect(lowMercuryFishFoods, isNot(contains(26082)));
      expect(lowMercuryFishFoods, isNot(contains(26053)));
    });

    test('a LOW fish food with no food-list id is still refused', () {
      final r = CatalogRecipe.fromMap(oatsWith('x', [line(26036, null, 80)]));
      expect(pregnancyHazards(r, foods), contains(PregnancyHazard.fishNotKnownLowMercury));
    });

    test('smoked or raw low-mercury fish is still refused by the listeria and raw rules', () {
      final cases = {
        'smoked-salmon id': (oatsWith('x', [line(26036, 'smoked-salmon', 50)]), PregnancyHazard.coldSmokedFish),
        'smoked-mackerel id': (oatsWith('x', [line(26051, 'smoked-mackerel', 50)]), PregnancyHazard.coldSmokedFish),
        'smoked salmon food': (oatsWith('x', [line(26037, 'salmon', 50)]), PregnancyHazard.coldSmokedFish),
        'smoked trout food': (oatsWith('x', [line(27029, 'trout', 50)]), PregnancyHazard.coldSmokedFish),
        'smoked mackerel food': (oatsWith('x', [line(26087, 'mackerel', 50)]), PregnancyHazard.coldSmokedFish),
        'salmon carpaccio food': (oatsWith('x', [line(25537, 'salmon', 50)]), PregnancyHazard.undercookedMeatOrFish),
        'marinated anchovy food': (
          oatsWith('x', [line(26700, 'anchovies', 50)]),
          PregnancyHazard.undercookedMeatOrFish,
        ),
        'raw salmon in the steps': (
          oatsWith(
            'x',
            [line(26036, 'salmon', 50)],
            steps: [
              {'ro': 'Servește somonul ca sashimi.', 'en': 'Serve the salmon as sashimi.'},
            ],
          ),
          PregnancyHazard.undercookedMeatOrFish,
        ),
      };
      for (final MapEntry(key: name, value: (raw, hazard)) in cases.entries) {
        final hazards = pregnancyHazards(CatalogRecipe.fromMap(raw), foods);
        expect(hazards, contains(hazard), reason: name);
        expect(hazards, isNot(contains(PregnancyHazard.fishNotKnownLowMercury)), reason: name);
      }
      // Marked safe by hand, the build check refuses it: the hazard is computed.
      final marked = CatalogRecipe.fromMap(oatsWith('x-smoked', [line(26037, 'salmon', 50)]));
      expect(checkRecipe(marked, foods, shopClasses: shop.ids), contains(contains('pregnancy_safe: true')));
      final lib = withPrivate([
        oatsWith('x-smoked', [line(26037, 'salmon', 50)], safe: false),
      ]);
      expect(lib.skipped, isEmpty);
      for (final e in eaters) {
        expect(lib.eaterAllows(e, 'x-smoked', monday), isFalse, reason: '${e.pregnancy}');
      }
    });

    test('the public salmon soup and puttanesca are pregnancy-safe and can be planned for both eaters', () {
      for (final id in ['finnish-salmon-soup', 'spaghetti-alla-puttanesca']) {
        expect(library.pregnancySafe(id), isTrue, reason: id);
        expect(allowedForAll(library, id), isTrue, reason: id);
      }
    });
  });
}

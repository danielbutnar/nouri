// Romanian staples and fast-day (de post) dinners in the public recipe set
// (phase 3 done criterion 2; 0008 points 1-2 with Daniel's direction:
// established recipes, not written in-house). Counted on 2026-12-17 and pinned
// here, so a staple leaving or joining the public set is a deliberate change
// recorded in docs/phases/phase-3-food-data.md (Recipes, "Romanian staples").
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Public recipes that are a Romanian staple dish (the same dish, whatever
/// the source calls it), with the source each came from.
const _staples = {
  'corn-polenta': 'based.cooking', // mămăligă, before batch r
  'bean-ciorba-with-smoked-ribs': 'ReteteFit', // ciorbă de fasole cu afumătură
  'potato-ciorba-with-smoked-ribs': 'ReteteFit', // ciorbă de cartofi
  'peas-with-smoked-sausage': 'ReteteFit', // mâncare de mazăre
  'creamy-chicken-and-mushroom-tocanita': 'ReteteFit', // tocăniță de pui
  'sarma-sour-cabbage-rolls': 'FOODITY', // sarmale în foi de varză murată
  'fasole-batuta': 'International Jewish Cook Book', // fasole bătută (1918, "Slaitta (Roumanian)")
  'cabbage-with-rice': 'Jewish Cookery', // varză cu orez (1874)
};

/// Staples whose salt is only a floor (`salt_floor` stand-ins): sides, never
/// a main meal (0003: an unknown amount is never under a limit).
const _saltFloorSides = {'sarma-sour-cabbage-rolls', 'bean-ciorba-with-smoked-ribs', 'potato-ciorba-with-smoked-ribs'};

/// Staples that fit a fast day (strict or oil).
const _fastStaples = {'corn-polenta', 'fasole-batuta', 'cabbage-with-rice'};

/// Batch r: imported on 2026-12-17 for this criterion.
const _batchR = {
  'bean-ciorba-with-smoked-ribs',
  'potato-ciorba-with-smoked-ribs',
  'peas-with-smoked-sausage',
  'creamy-chicken-and-mushroom-tocanita',
  'sarma-sour-cabbage-rolls',
  'fasolada',
  'fasole-batuta',
  'cabbage-with-rice',
  'kidney-beans-with-peppers-and-tomatoes',
};

const _permissive = {'public-domain', 'CC0-1.0', 'Unlicense', 'MIT', 'CC-BY-3.0', 'CC-BY-4.0'};

void main() {
  Map<String, dynamic> json(String name) =>
      jsonDecode(File('../../app/assets/data/$name').readAsStringSync()) as Map<String, dynamic>;
  final recipesJson = json('recipes.json');
  final raw = {for (final r in (recipesJson['recipes'] as List).cast<Map<String, dynamic>>()) r['id'] as String: r};
  final library = RecipeLibrary(
    foods: FoodTable.fromJson(json('foods.json')),
    shop: ShopCatalog.fromJson(json('shop.json')),
    public: RecipePack.fromJson(recipesJson),
  );
  bool isDinner(String id) => library.plannerRecipe(id).meals.contains(MealSlot.dinner);
  String fast(String id) => raw[id]!['fast'] as String;

  test('8 Romanian staples are in the public set (1 before batch r); 5 are planned as a dinner', () {
    expect(_staples.length, 8);
    for (final id in _staples.keys) {
      expect(raw, contains(id), reason: id);
      // Completeness critic (2026-12-17): a salt floor is never taken as the
      // value under the main-meal limit, so the three whose salt is only a
      // floor (sour cabbage brine, smoked ribs) are sides until a reviewed
      // upper bound exists.
      expect(isDinner(id), !_saltFloorSides.contains(id), reason: '$id planned as a dinner?');
      expect((raw[id]!['source'] as Map)['name'], contains(_staples[id]), reason: id);
    }
    expect(_staples.keys.where((id) => !_batchR.contains(id)), ['corn-polenta']);
  });

  test('the fast-day staples fit an oil fast day; the others do not', () {
    for (final id in _staples.keys) {
      expect(['strict', 'oil'].contains(fast(id)), _fastStaples.contains(id), reason: id);
    }
  });

  test('fast-day dinners: 16 in the public set (12 before batch r: 1 strict, 10 oil, 1 fish)', () {
    final fastDinners = {
      for (final id in raw.keys)
        if (fast(id) != 'none' && isDinner(id)) id,
    };
    expect(fastDinners.length, 16);
    expect(fastDinners.difference(_batchR).length, 12);
    expect({for (final id in fastDinners) fast(id)}.toList()..sort(), ['fish', 'oil', 'strict']);
    expect(fastDinners.intersection(_batchR), {
      'fasolada',
      'fasole-batuta',
      'cabbage-with-rice',
      'kidney-beans-with-peppers-and-tomatoes',
    });
  });

  test('batch r is in the permissive lane only, credited, and marked changed', () {
    final notice = File('../../knowledge/recipes/open/NOTICE.md').readAsStringSync();
    for (final id in _batchR) {
      final source = raw[id]!['source'] as Map;
      expect(_permissive, contains(source['licence']), reason: id);
      expect(source['changed'], isTrue, reason: id);
      expect(notice, contains('`$id`'), reason: id);
      expect(File('../../knowledge/recipes/open/$id.yaml').existsSync(), isTrue, reason: id);
    }
    // Public-domain recipes name the historic book and its year; CC BY ones name the licence.
    for (final id in _batchR) {
      final source = raw[id]!['source'] as Map;
      final credit = source['credit'] as String;
      if (source['licence'] == 'public-domain') expect(credit, matches(RegExp(r'\([\w ]+, 1[89]\d\d\)')), reason: id);
      if (source['licence'] == 'CC-BY-4.0') expect(credit, contains('CC BY 4.0'), reason: id);
    }
  });

  test('no batch r recipe is a share-alike or private-lane source', () {
    const notPublic = ['wikibooks', 'unitools', 'open-recipe-corpus', 'food.com', 'foodcom'];
    for (final id in _batchR) {
      final text = jsonEncode(raw[id]!['source']).toLowerCase();
      for (final word in notPublic) {
        expect(text, isNot(contains(word)), reason: '$id: $word');
      }
    }
  });

  test('every batch r main meal passes the main-meal limits (250 kcal or more, 3 g salt or less, shown)', () {
    for (final id in _batchR.difference(_saltFloorSides)) {
      final per = library.perServing(id);
      expect(per['energy_kcal']!.amount, greaterThanOrEqualTo(250), reason: id);
      expect(per['salt_g']!.amount, lessThanOrEqualTo(3), reason: id);
      expect(library.saltAllows(id), isTrue, reason: id);
    }
    for (final id in _saltFloorSides) {
      expect(library.saltAllows(id), isFalse, reason: id);
      expect((raw[id]!['meals'] as List), ['side'], reason: id);
    }
  });

  // Independent review (2026-12-17): edge cases the counts above do not catch.

  test('a salt_floor stand-in leaves salt as a floor, never a complete value under the limit', () {
    for (final id in _batchR) {
      // A drained-away line (`discarded`, fasolada's soaking salt) also
      // leaves salt as a floor: some of it may stay in the food.
      final hasFloor = (raw[id]!['ingredients'] as List).any(
        (i) => (i as Map)['salt_floor'] == true || i['discarded'] == true && i['food'] == 'ciqual:11017',
      );
      final salt = library.perServing(id)['salt_g']!;
      // Sour cabbage brine and smoked cures carry salt CIQUAL's raw stand-in
      // does not: the "3 g or less" above is then only a floor, and the
      // recipe screen must say "at least".
      expect(salt.isComplete, !hasFloor, reason: id);
    }
    for (final id in ['sarma-sour-cabbage-rolls', 'bean-ciorba-with-smoked-ribs', 'potato-ciorba-with-smoked-ribs']) {
      expect(library.perServing(id)['salt_g']!.isComplete, isFalse, reason: id);
    }
  });

  test('salt the source leaves to taste over an already salty sausage is a pinch, not a teaspoon', () {
    final salt = (raw['peas-with-smoked-sausage']!['ingredients'] as List).cast<Map>().where(
      (i) => i['food'] == 'ciqual:11017',
    );
    expect(salt.single['g'], lessThanOrEqualTo(0.5));
    expect(library.perServing('peas-with-smoked-sausage')['salt_g']!.amount, lessThan(2.5));
  });

  test('servings are the source\'s where it gives them', () {
    const sourceServings = {
      'bean-ciorba-with-smoked-ribs': 14,
      'potato-ciorba-with-smoked-ribs': 14,
      'peas-with-smoked-sausage': 12,
      'creamy-chicken-and-mushroom-tocanita': 8,
      'sarma-sour-cabbage-rolls': 4,
      'fasolada': 5,
    };
    for (final e in sourceServings.entries) {
      expect(raw[e.key]!['servings'], e.value, reason: e.key);
    }
  });

  test('every public recipe with dried red kidney beans boils them hard for 10 minutes first (0003)', () {
    final withDried = [
      for (final r in raw.values)
        if ((r['ingredients'] as List).any((i) => (i as Map)['food'] == 'ciqual:20525')) r,
    ];
    expect(withDried.map((r) => r['id']), contains('kidney-beans-with-peppers-and-tomatoes'));
    for (final r in withDried) {
      final steps = (r['steps'] as List).cast<Map>();
      expect(
        steps.any((s) => RegExp(r'boil hard for 10 minutes').hasMatch(s['en'] as String)),
        isTrue,
        reason: '${r['id']}: lectin',
      );
      expect(steps.any((s) => RegExp(r'fiarbă tare 10 minute').hasMatch(s['ro'] as String)), isTrue, reason: r['id']);
    }
  });

  test('the pork-rib lines count only the edible part, and no smoked meat is in a fast-day dish', () {
    for (final id in _batchR) {
      final r = raw[id]!;
      for (final i in (r['ingredients'] as List).cast<Map>()) {
        if (i['taxon'] == 'pork-ribs') expect(i['edible'], 0.7, reason: id);
        if (r['fast'] != 'none' && i['optional'] != true) {
          expect(['pork-ribs', 'smoked-sausage', 'bacon', 'mixed-mince'], isNot(contains(i['taxon'])), reason: id);
        }
      }
    }
  });
}

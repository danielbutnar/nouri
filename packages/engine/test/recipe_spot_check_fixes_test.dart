// Phase 3 completeness critic, spot-check of 20 public recipes (seed 17,
// 2026-12-17): plesniak's plum butter maps to plum jam (an exact CIQUAL
// food) and not the blackberry stand-in; fasolada's soaking salt is drained
// away, so it is bought but not eaten (`discarded`, salt shown as a floor);
// tiroler-groestl's pork chops are bought on the bone (edible 0.75, USDA
// SR28 10036); pilaf's lamb is bought boneless.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

import '../tool/src/recipe_build.dart';

const _repo = '../..';

Map<String, dynamic> _json(String name) =>
    jsonDecode(File('$_repo/app/assets/data/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final foods = FoodTable.fromJson(_json('foods.json'));
  final library = RecipeLibrary(
    foods: foods,
    shop: ShopCatalog.fromJson(_json('shop.json')),
    public: RecipePack.fromJson(_json('recipes.json')),
  );
  CatalogRecipe recipe(String id) => library.recipes[id]!;
  final open = readRecipeDir('$_repo/knowledge/recipes/open');
  Map<String, Object?> yaml(String stem) =>
      jsonDecode(jsonEncode(open.firstWhere((f) => f.stem == stem).map)) as Map<String, Object?>;

  test('plesniak: plum butter is CIQUAL plum jam, not the blackberry stand-in', () {
    final jam = recipe('plesniak').ingredients.firstWhere((i) => i.shop == 'jam');
    expect(jam.food, 31053);
    expect(jam.name.en, startsWith('plum butter'));
    expect(recipe('plesniak').ingredients.map((i) => i.food), isNot(contains(30990)));
  });

  group('fasolada: the soaking salt is drained away', () {
    final r = recipe('fasolada');
    final soak = r.ingredients.singleWhere((i) => i.name.en == 'salt (in the soaking water)');

    test('bought, not eaten: salt is a floor without it', () {
      expect(soak.discarded, isTrue);
      expect(soak.optional, isFalse, reason: 'it is still bought and used');
      final salt = library.perServing('fasolada')['salt_g']!;
      expect(salt.isComplete, isFalse, reason: 'some may stay in the beans: a floor');
      final eaten = [
        for (final i in r.ingredients)
          if (!i.optional && !i.discarded) i,
      ];
      var sum = 0.0;
      for (final i in eaten) {
        final v = foods.nutrientsFor(i.food, i.edibleGrams / r.servings)['salt_g'];
        if (v?.kind == NutrientValueKind.value) sum += v!.amount!;
      }
      expect(salt.amount, closeTo(sum, 1e-9));
      // Counting it would add 6 g / 5 servings = 1.2 g of salt a serving.
      expect(salt.amount!, lessThan(1.2));
    });

    test('the recipe line says it is thrown away', () {
      final line = library
          .recipe('fasolada')
          .ingredients
          .firstWhere((i) => i.nameEn.startsWith('salt (in the soaking'));
      expect(line.nameEn, endsWith(discardedNoteEn));
      expect(line.name, endsWith(discardedNoteRo));
    });

    test('still on the shopping list', () {
      expect(
        gramsByShopClass([
          PlannedCooking(recipe: r, portionQuarters: const [4, 4, 4, 4, 4]),
        ], library.shop)['salt'],
        6,
      );
    });

    test('a discarded line is checked: true only, not optional, no edible', () {
      final y = yaml('fasolada');
      expect(recipeSchemaErrors(y), isEmpty);
      final line = (y['ingredients']! as List).cast<Map<String, Object?>>().firstWhere((i) => i['discarded'] == true);
      line['discarded'] = false;
      expect(recipeSchemaErrors(y), contains(contains('discarded')));
      line
        ..['discarded'] = true
        ..['optional'] = true;
      expect(recipeSchemaErrors(y), contains(contains('not optional')));
      line
        ..['optional'] = false
        ..['edible'] = 0.5;
      expect(recipeSchemaErrors(y), contains(contains('no edible fraction')));
    });
  });

  test('tiroler-groestl: pork chops bought on the bone, edible 0.75', () {
    final chops = recipe('tiroler-groestl').ingredients.singleWhere((i) => i.food == 28100);
    expect(chops.edible, 0.75);
    expect(chops.grams, 500);
    expect(chops.edibleGrams, 375);
    expect(chops.name.en, contains('bone-in'));
  });

  test('pilaf: the lamb is bought boneless, so every gram counts', () {
    final lamb = recipe('pilaf').ingredients.singleWhere((i) => i.food == 21504);
    expect(lamb.edible, isNull);
    expect(lamb.name.en, startsWith('boneless'));
    expect(namesBoneIn(lamb.name.en), isFalse);
  });
}

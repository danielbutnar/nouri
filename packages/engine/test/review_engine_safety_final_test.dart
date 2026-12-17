// Final verification of the engine safety fixes (2026-12-17). Finding 3
// (honey under 1 year) had no test for its name path: a line whose CIQUAL
// food is honey but which carries no food-list id was found only by the
// food's name ("Miel", "Honey"), and removing "honey" and "miel" from the
// word list left every test green. This test fails without those words.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _data = '../../app/assets/data';

Map<String, dynamic> _json(String name) => jsonDecode(File('$_data/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final foods = FoodTable.fromJson(_json('foods.json'));
  final library = RecipeLibrary(
    foods: foods,
    shop: ShopCatalog.fromJson(_json('shop.json')),
    public: RecipePack.fromJson(_json('recipes.json')),
  );

  CatalogRecipe probe(Food f) {
    final base = library.recipes['sultana-and-walnut-loaf']!;
    return CatalogRecipe(
      id: 'probe',
      name: base.name,
      subtitle: base.subtitle,
      source: base.source,
      quality: base.quality,
      servings: 1,
      minutes: base.minutes,
      level: base.level,
      meals: base.meals,
      fast: base.fast,
      pregnancySafe: base.pregnancySafe,
      equipment: base.equipment,
      ingredients: [
        CatalogIngredient(
          food: f.code,
          taxon: null,
          shop: null,
          grams: 20,
          measure: base.ingredients.first.measure,
          name: base.ingredients.first.name,
          optional: false,
        ),
      ],
      steps: base.steps,
      availableInRomania: base.availableInRomania,
      romaniaNote: base.romaniaNote,
    );
  }

  group('finding 3: honey under 1 year, found by the food name alone', () {
    test('a line with no food-list id whose CIQUAL food is honey is a honey source', () {
      final honey = [
        for (final f in foods.foods)
          if (RegExp(r'^miel\b', caseSensitive: false).hasMatch(f.nameFr) ||
              RegExp(r'^honey\b', caseSensitive: false).hasMatch(f.nameEn ?? ''))
            f,
      ];
      expect(honey, isNotEmpty);
      for (final f in honey) {
        expect(honeySources(probe(f), foods), isNotEmpty, reason: f.nameFr);
      }
    });

    test('a plain food with no food-list id is not taken for honey', () {
      final apple = foods.foods.firstWhere((f) => RegExp(r'^pomme\b', caseSensitive: false).hasMatch(f.nameFr));
      expect(honeySources(probe(apple), foods), isEmpty, reason: apple.nameFr);
    });
  });
}

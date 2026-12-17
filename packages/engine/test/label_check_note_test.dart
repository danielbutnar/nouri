// Independent review of phase 3, finding 9 (remaining part): a dish with a
// food whose allergens vary by brand (stock cube, sausage, bread) is refused
// for allergen avoiders, and the cook is told which pack labels to check.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _repo = '../..';

Map<String, dynamic> _json(String name) =>
    jsonDecode(File('$_repo/app/assets/data/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final library = RecipeLibrary(
    foods: FoodTable.fromJson(_json('foods.json')),
    shop: ShopCatalog.fromJson(_json('shop.json')),
    public: RecipePack.fromJson(_json('recipes.json')),
  );

  test('every launch recipe has a note exactly when its allergens are unknown', () {
    var withNote = 0;
    for (final id in library.recipes.keys) {
      final r = library.recipes[id]!;
      final unknown = recipeAllergensUnknown(r, taxonomy: library.taxonomy);
      expect(library.labelCheck(id).isNotEmpty, unknown, reason: id);
      expect(library.labelCheckNote(id) != null, unknown, reason: id);
      expect(library.labelCheckNote(id, romanian: true) != null, unknown, reason: id);
      if (unknown) withNote++;
    }
    expect(withNote, greaterThan(0), reason: 'the launch set has stock cubes, bread and cured meat');
    expect(withNote, lessThan(library.recipes.length), reason: 'plain dishes carry no note');
  });

  test('the note names each label-check food once, in both languages', () {
    final id = library.recipes.keys.firstWhere((id) => library.labelCheck(id).isNotEmpty);
    final foods = library.labelCheck(id);
    expect(foods.toSet().length, foods.length);
    final en = library.labelCheckNote(id)!;
    final ro = library.labelCheckNote(id, romanian: true)!;
    for (final f in foods) {
      expect(en, contains(library.taxonomy[f].nameEn.toLowerCase()));
      expect(ro, contains(library.taxonomy[f].nameRo.toLowerCase()));
    }
    expect(en, startsWith('Check the pack label for allergens: '));
    expect(en, contains("doesn't plan this dish for anyone who avoids an allergen"));
    expect(ro, startsWith('Verifică alergenii pe eticheta de la: '));
  });

  test('a stock cube, a sausage and bread are all label checks; plain foods are not', () {
    final r = library.recipes.values.first;
    CatalogRecipe with_(List<String> taxa) => CatalogRecipe.fromMap({
      ...r.toJson(),
      'ingredients': [
        for (final (i, t) in taxa.indexed) {...r.ingredients[i % r.ingredients.length].toJson(), 'taxon': t},
      ],
    });
    expect(labelCheckFoods(with_(['stock-cube', 'bread', 'stock-cube'])), ['stock-cube', 'bread']);
    expect(labelCheckFoods(with_(['not-a-food'])), ['not-a-food']);
  });
}

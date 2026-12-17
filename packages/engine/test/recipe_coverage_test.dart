// Which public recipes the app can show (phase 3 completeness review,
// 2026-12-17). On real data the app plans dinner only, and the swap ideas
// take recipes for the slot being swapped, so a recipe without the dinner
// meal type is never shown: the side dishes (under the 250 kcal main-meal
// floor, or a part of a meal), breakfasts, snacks and sweets. Nothing yet
// pairs a side with a main. This test pins that list, so a recipe leaving
// or joining it is a deliberate change recorded in
// docs/phases/phase-3-food-data.md (Recipes, "Not shown in the app").
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _neverShown = {
  // Side dishes only.
  'apple-and-carrot-coleslaw', 'blistered-green-peppers', 'braised-green-beans', 'chicken-soup',
  'courgette-and-egg-stir-fry', 'cream-of-mushroom-soup', 'garlic-broccoli', 'garlic-cauliflower',
  'garlic-celery-stir-fry', 'hamburger-patties-all-beef', 'lentejas', 'perfect-potato-salad', 'pumpkin-soup',
  'red-lentil-dahl', 'roast-aubergine-with-garlic', 'spaghetti-sauce', 'stracciatella-soup', 'tabouleh',
  'tomato-and-egg-stir-fry', 'turkish-red-lentil-soup', 'ukrainian-borscht',
  // Side and breakfast or snack.
  'basic-bread', 'beer-bread', 'frittata', 'steamed-egg-custard', 'turmeric-flatbread',
  // Breakfast or snack (sweets included): breakfast and snacks are not planned on real data yet.
  'apple-crumble', 'carrot-cake', 'french-crepes', 'hummus-with-yogurt-and-lemon', 'kaiserschmarrn',
  'milk-oats-with-fried-egg', 'overnight-oats', 'plesniak', 'quarkbaellchen', 'risengroed', 'sernik',
  'soft-scrambled-eggs', 'sultana-and-walnut-loaf', 'two-ingredient-pancakes',
};

void main() {
  Map<String, dynamic> json(String name) =>
      jsonDecode(File('../../app/assets/data/$name').readAsStringSync()) as Map<String, dynamic>;
  final library = RecipeLibrary(
    foods: FoodTable.fromJson(json('foods.json')),
    shop: ShopCatalog.fromJson(json('shop.json')),
    public: RecipePack.fromJson(json('recipes.json')),
  );

  test('the public recipes without a dinner slot are exactly the documented list', () {
    final noDinner = {
      for (final id in library.recipes.keys)
        if (!library.plannerRecipe(id).meals.contains(MealSlot.dinner)) id,
    };
    expect(noDinner, _neverShown);
    expect(library.recipes.length, 102);
    expect(_neverShown.length, 40, reason: '40 of 102 public recipes are never shown in the app yet');
  });

  test('a side dish is never planned for any slot', () {
    for (final id in library.recipes.keys) {
      if (library.recipes[id]!.meals.contains(MealType.side) &&
          !library.recipes[id]!.meals.any((m) => m != MealType.side)) {
        expect(library.plannerRecipe(id).meals, isEmpty, reason: id);
      }
    }
  });

  test('28 dinner plans of 14 days never place a recipe from the list', () {
    final placed = <String>{};
    for (var k = 0; k < 28; k++) {
      final plan = planFromLibrary(library, start: DateTime.utc(2026, 12, 16).add(Duration(days: 13 * k)), length: 14);
      placed.addAll(plan.days.expand((d) => d.meals).map((m) => m.dishId));
    }
    expect(placed.intersection(_neverShown), isEmpty);
  });

  test('the ginger and cumin chicken is a main now (4 servings, over the main-meal floor)', () {
    expect(library.plannerRecipe('exotic-ginger-cumin-chicken').meals, contains(MealSlot.dinner));
    expect(library.perServing('exotic-ginger-cumin-chicken')['energy_kcal']!.amount, greaterThan(250));
  });
}

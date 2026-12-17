// Which public recipes the app can show (phase 3 completeness review,
// 2026-12-17). On real data the app plans one main meal a day (dinner, or
// lunch in one tap) and, when the person adds them, breakfasts (0013 Q2);
// the swap ideas take recipes for the slot being swapped. So a recipe with
// no main-meal or breakfast slot is never shown: the side dishes (under the
// 250 kcal main-meal floor, or a part of a meal) and the snacks and sweets
// (0013 Q2: snacks are never planned). Nothing yet pairs a side with a main.
// This test pins both lists, so a recipe leaving or joining one is a
// deliberate change recorded in docs/phases/phase-3-food-data.md (Recipes,
// "Not shown in the app").
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Shown only when the person adds breakfasts (Plan length sheet, "Add
/// breakfasts"; 0013 Q2 keeps breakfasts unplanned by default).
/// (`flatbread-quiche` and `vegetable-omelette-with-egg-whites`, ReteteFit,
/// 2026-12-17, are also lunches: shown when the main meal is at lunch.)
const _breakfastOnly = {
  'basic-bread',
  'flatbread-quiche',
  'french-crepes',
  'frittata',
  'granola',
  'kaiserschmarrn',
  'milk-oats-with-fried-egg',
  'overnight-oats',
  'plain-oats',
  'risengroed',
  'soft-scrambled-eggs',
  'steamed-egg-custard',
  'sultana-and-walnut-loaf',
  'two-ingredient-pancakes',
  'vegetable-omelette-with-egg-whites',
};

/// Breakfasts that are also a main meal (ReteteFit's tofu with broccoli and
/// rice, which its author eats in the morning; 2026-12-17).
const _breakfastAndMain = {'tofu-with-broccoli-and-rice'};

const _neverShown = {
  // Side dishes only.
  'apple-and-carrot-coleslaw', 'blistered-green-peppers', 'braised-green-beans', 'chicken-soup',
  'courgette-and-egg-stir-fry', 'cream-of-mushroom-soup', 'garlic-broccoli', 'garlic-cauliflower',
  'garlic-celery-stir-fry', 'hamburger-patties-all-beef', 'lentejas', 'perfect-potato-salad', 'pumpkin-soup',
  'red-lentil-dahl', 'roast-aubergine-with-garlic', 'spaghetti-sauce', 'stracciatella-soup', 'tabouleh',
  'tomato-and-egg-stir-fry', 'turkish-red-lentil-soup', 'ukrainian-borscht',
  // Sides because their salt is only a floor (`salt_floor` stand-ins: sour
  // cabbage brine, smoked ribs), so it cannot be shown under the 3 g
  // main-meal limit (completeness critic, 2026-12-17).
  'sarma-sour-cabbage-rolls', 'bean-ciorba-with-smoked-ribs', 'potato-ciorba-with-smoked-ribs',
  // A side because its source says so: plain mămăligă "is not to be eaten
  // alone" (based.cooking tags it side; completeness critic, 2026-12-17).
  'corn-polenta',
  // Classic staples, Nouri's version (phase 3b, wired 2026-12-17) that are
  // side dishes by their own `meals` (a spread, two soups, braised cabbage).
  'zacusca', 'ciorba-de-perisoare', 'bors-de-legume', 'varza-calita', 'salata-de-vinete',
  // Snacks and sweets only (two are also sides): snacks are never planned.
  'apple-crumble', 'beer-bread', 'carrot-cake', 'hummus-with-yogurt-and-lemon', 'plesniak', 'quarkbaellchen',
  'sernik', 'turmeric-flatbread',
};

void main() {
  Map<String, dynamic> json(String name) =>
      jsonDecode(File('../../app/assets/data/$name').readAsStringSync()) as Map<String, dynamic>;
  final library = RecipeLibrary(
    foods: FoodTable.fromJson(json('foods.json')),
    shop: ShopCatalog.fromJson(json('shop.json')),
    public: RecipePack.fromJson(json('recipes.json')),
  );

  test('the public recipes without a dinner slot are exactly the documented lists', () {
    final noDinner = {
      for (final id in library.recipes.keys)
        if (!library.plannerRecipe(id).meals.contains(MealSlot.dinner)) id,
    };
    expect(noDinner, {..._neverShown, ..._breakfastOnly});
    final noSlot = {
      for (final id in noDinner)
        if (!library.plannerRecipe(id).meals.any((m) => m != MealSlot.snack)) id,
    };
    expect(noSlot, _neverShown);
    expect(library.recipes.length, 126); // 115 plus the 11 classic staples (2026-12-17)
    expect(_breakfastOnly.length, 15, reason: '15 breakfasts are shown once the person adds breakfasts');
    expect(_neverShown.length, 38, reason: '38 of 126 public recipes are never shown in the app yet');
    for (final id in _breakfastAndMain) {
      expect(library.plannerRecipe(id).meals, containsAll([MealSlot.breakfast, MealSlot.dinner]), reason: id);
    }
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

  test('with breakfasts added, 28 plans of 14 days place breakfasts from the list and never a side or snack', () {
    final placed = <String>{};
    for (var k = 0; k < 28; k++) {
      final plan = planFromLibrary(
        library,
        start: DateTime.utc(2026, 12, 16).add(Duration(days: 13 * k)),
        length: 14,
        meals: const [MealSlot.dinner, MealSlot.breakfast],
      );
      placed.addAll([for (final d in plan.days) ?d.meal(MealSlot.breakfast)?.dishId]);
    }
    expect(placed, isNotEmpty);
    expect(placed.difference({..._breakfastOnly, ..._breakfastAndMain}), isEmpty);
    expect(placed.intersection(_neverShown), isEmpty);
  });

  test('the ginger and cumin chicken is a main now (4 servings, over the main-meal floor)', () {
    expect(library.plannerRecipe('exotic-ginger-cumin-chicken').meals, contains(MealSlot.dinner));
    expect(library.perServing('exotic-ginger-cumin-chicken')['energy_kcal']!.amount, greaterThan(250));
  });
}

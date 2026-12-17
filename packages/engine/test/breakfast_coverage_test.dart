// Fast-day and vegan breakfasts (whole-day portions slice, 2026-12-17;
// 0008 with Daniel's direction: established permissive collections only,
// never written in-house). Before: 1 of 12 breakfasts (basic-bread) fitted a
// strict fast or a vegan pattern. Two based.cooking breakfasts were added
// (Unlicense, editor-curated): plain-oats (strict fast, vegan) and granola
// (oil fast, vegan). The counts are pinned so a change is deliberate and
// recorded in docs/phases/phase-3-food-data.md (Recipes).
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _data = '../../app/assets/data';

Map<String, dynamic> _json(String name) => jsonDecode(File('$_data/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final library = RecipeLibrary(
    foods: FoodTable.fromJson(_json('foods.json')),
    shop: ShopCatalog.fromJson(_json('shop.json')),
    public: RecipePack.fromJson(_json('recipes.json')),
  );
  final breakfasts = [
    for (final id in library.recipes.keys)
      if (library.plannerRecipe(id).meals.contains(MealSlot.breakfast)) id,
  ];

  Set<String> fitting(DietRules rules, DateTime date) => {
    for (final id in breakfasts)
      if (library.eaterAllows(LibraryEater(id: 'e', rules: rules), id, date)) id,
  };

  // A Friday of the Nativity fast (strict) and a Thursday of it (oil).
  final strictDay = DateTime.utc(2026, 12, 18);
  final oilDay = DateTime.utc(2026, 12, 17);
  const faster = DietRules(fasting: Fasting.orthodoxStrict);
  const vegan = DietRules(eatingPattern: EatingPattern.vegan);

  // Second ReteteFit pass (completeness critic, 2026-12-17): the author's
  // tofu with broccoli and rice (strict fast, vegan; eaten in the morning),
  // vegetable omelette and flatbread quiche. Was 14 breakfasts, 2 strict,
  // 3 oil, 3 vegan.
  test('17 breakfasts in all', () {
    expect(breakfasts.length, 17);
  });

  test('a strict fast day has 3 breakfasts, an oil fast day 4', () {
    expect(fitting(faster, strictDay), {'basic-bread', 'plain-oats', 'tofu-with-broccoli-and-rice'});
    expect(fitting(faster, oilDay), {'basic-bread', 'plain-oats', 'granola', 'tofu-with-broccoli-and-rice'});
  });

  test('a vegan has 4 breakfasts', () {
    expect(fitting(vegan, strictDay.add(const Duration(days: 30))), {
      'basic-bread',
      'plain-oats',
      'granola',
      'tofu-with-broccoli-and-rice',
    });
  });

  test('a coeliac vegan has none: oats count as gluten', () {
    const coeliacVegan = DietRules(eatingPattern: EatingPattern.vegan, conditions: {Condition.coeliacDisease});
    // Oats carry the gluten allergen in the food list (cross-contact), so
    // nothing fits; the Plan's breakfast note says so.
    expect(fitting(coeliacVegan, DateTime.utc(2027, 1, 20)), isEmpty);
  });

  test('the new breakfasts are permissive, credited and from an established collection', () {
    for (final id in ['plain-oats', 'granola']) {
      final r = library.recipes[id]!;
      expect(r.source.licence, 'Unlicense', reason: id);
      expect(r.source.name, 'based.cooking', reason: id);
      expect(r.quality.signal, QualitySignal.editorCurated, reason: id);
      expect(r.source.changed, isTrue, reason: id);
    }
  });
}

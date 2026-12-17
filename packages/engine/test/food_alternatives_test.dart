// 0006 point 1 ("pick the other available source"): where a reviewed USDA
// pair has a value beside CIQUAL's, foods.json carries it as an alternative
// (`a`). The table never sums it; only the person can pick it, on the food
// view, as their own value. And a person's own value can tighten the
// main-meal salt limit, never loosen it (0003).
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _repo = '../..';

Map<String, dynamic> _json(String name) =>
    jsonDecode(File('$_repo/app/assets/data/$name').readAsStringSync()) as Map<String, dynamic>;

Map<String, dynamic> _fixture() =>
    jsonDecode(File('test/fixtures/foods_fixture.json').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final foodsJson = _json('foods.json');
  final foods = FoodTable.fromJson(foodsJson);

  group('alternatives in foods.json', () {
    final withAlt = [
      for (final f in foods.foods)
        if (f.alternatives.isNotEmpty) f,
    ];

    test('some paired foods offer one', () {
      expect(withAlt, isNotEmpty);
    });

    test('each stands beside a CIQUAL value, comes from a cited USDA record and is never guarded', () {
      for (final f in withAlt) {
        for (final MapEntry(key: id, value: alt) in f.alternatives.entries) {
          final cell = f.cells[id]!;
          expect(cell.kind, isNot(NutrientValueKind.missing), reason: '${f.code} $id');
          expect(cell.source, 'ciqual', reason: '${f.code} $id');
          expect(cell.guarded, isFalse);
          expect(alt.source, matches(RegExp(r'^usda:\d+$')));
          expect(alt.per100g, greaterThanOrEqualTo(0));
        }
      }
    });

    test('the table never uses them: amounts stay CIQUAL\'s', () {
      for (final f in withAlt) {
        final values = foods.nutrientsFor(f.code, 100);
        for (final id in f.alternatives.keys) {
          expect(values[id]!.source, 'ciqual');
        }
      }
    });

    test('a fortification-guarded nutrient is never offered (folate of dry pasta)', () {
      final pasta = foods.food(9810)!;
      expect(pasta.alternatives, isNotEmpty);
      expect(pasta.alternatives.containsKey('folate_ug'), isFalse);
    });

    test('a bad alternative is refused when the table loads', () {
      Map<String, dynamic> withA(Object a) {
        final json = _fixture();
        final tomato = (json['foods'] as List).cast<Map<String, dynamic>>().firstWhere((f) => f['c'] == 20385);
        tomato['a'] = a;
        return json;
      }

      expect(
        FoodTable.fromJson(
          withA({
            'energy_kcal': [20, 'usda:170457'],
          }),
        ).food(20385)!.alternatives,
        isNotEmpty,
      );
      expect(
        () => FoodTable.fromJson(
          withA({
            'no_such': [1, 'usda:1'],
          }),
        ),
        throwsFormatException,
      );
      expect(
        () => FoodTable.fromJson(
          withA({
            'energy_kcal': [1, 'nowhere:1'],
          }),
        ),
        throwsFormatException,
      );
      expect(
        () => FoodTable.fromJson(
          withA({
            'energy_kcal': [1, 'user:1'],
          }),
        ),
        throwsFormatException,
      );
      expect(
        () => FoodTable.fromJson(
          withA({
            'energy_kcal': [-1, 'usda:1'],
          }),
        ),
        throwsFormatException,
      );
      expect(
        () => FoodTable.fromJson(
          withA({
            'iodine_ug': [1, 'usda:1'],
          }),
        ),
        throwsFormatException,
        reason: 'missing',
      );
    });
  });

  group('your value and the salt limit: the stricter wins', () {
    final library = RecipeLibrary(
      foods: foods,
      shop: ShopCatalog.fromJson(_json('shop.json')),
      public: RecipePack.fromJson(_json('recipes.json')),
    );
    const salt = 11017;
    const onion = 20034;
    final ids = [
      for (final id in library.recipes.keys)
        if (library.recipes[id]!.ingredients.any((i) => i.food == onion && !i.optional && !i.discarded)) id,
    ];
    // An onion label read as 20 g of salt per 100 g: far saltier than the table's.
    final high = {
      onion: {'salt_g': 20.0},
    };

    test('a lower own value never lets through a dish the tables refuse', () {
      // Salt as "0 g per 100 g": the table still decides for a dish above the limit.
      final low = {
        salt: {'salt_g': 0.0, 'sodium_mg': 0.0},
      };
      for (final id in library.recipes.keys) {
        if (!library.saltAllows(id)) expect(library.saltAllows(id, overrides: low), isFalse, reason: id);
      }
    });

    test('a higher own value can refuse a dish the tables allow', () {
      final allowed = ids.where(library.saltAllows).toList();
      expect(allowed, isNotEmpty);
      expect(allowed.where((id) => !library.saltAllows(id, overrides: high)), isNotEmpty);
    });

    test('the planner never plans a main meal over the limit on either', () {
      final plan = planFromLibrary(library, start: DateTime.utc(2026, 12, 21), length: 7, overrides: high);
      for (final day in plan.days) {
        for (final meal in day.meals) {
          expect(library.saltAllows(meal.dishId, overrides: high), isTrue, reason: meal.dishId);
        }
      }
    });
  });
}

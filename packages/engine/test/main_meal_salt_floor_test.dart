// The main-meal salt limit on a floor (phase 3 completeness critic,
// 2026-12-17): a salt sum that is only a floor (a `salt_floor` stand-in, a
// line whose food has no salt value, a drained line) is never taken as the
// value under the 3 g main-meal limit. The most a serving can hold
// (`saltUpperBound`) must be under it; a `salt_floor` stand-in has no
// reviewed bound, so a recipe with one is never planned as a main meal
// (0003: an unknown amount is never shown to be under a limit).
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _data = '../../app/assets/data';

Map<String, dynamic> _json(String name) => jsonDecode(File('$_data/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final foods = FoodTable.fromJson(_json('foods.json'));
  final shop = ShopCatalog.fromJson(_json('shop.json'));
  final publicJson = _json('recipes.json');
  final library = RecipeLibrary(foods: foods, shop: shop, public: RecipePack.fromJson(publicJson));
  final rawById = {for (final r in (publicJson['recipes'] as List).cast<Map<String, dynamic>>()) r['id'] as String: r};

  /// A copy of public recipe [id] as a private recipe [newId], tagged a dinner.
  Map<String, dynamic> copy(String id, String newId) => (jsonDecode(jsonEncode(rawById[id])) as Map<String, dynamic>)
    ..remove('computed')
    ..['id'] = newId
    ..['meals'] = ['dinner', 'lunch'];

  RecipeLibrary withPrivate(List<Map<String, dynamic>> recipes) => RecipeLibrary(
    foods: foods,
    shop: shop,
    public: RecipePack.fromJson(publicJson),
    private: RecipePack.fromJson({'format': recipeFormat, 'private': true, 'recipes': recipes}),
  );

  bool hasSaltFloorLine(CatalogRecipe r) => r.ingredients.any((i) => i.saltFloor && !i.optional);

  test('no public main meal has a salt floor without an upper bound under the limit', () {
    for (final id in library.recipes.keys) {
      final r = library.recipes[id]!;
      final main = r.meals.any((m) => m == MealType.dinner || m == MealType.lunch);
      if (!main) continue;
      expect(mainMealSaltRefusal(r, foods), isNull, reason: id);
      expect(hasSaltFloorLine(r), isFalse, reason: '$id: a salt_floor line is never a main meal');
      final bound = saltUpperBound(r, foods);
      expect(bound, isNotNull, reason: id);
      expect(bound, lessThanOrEqualTo(mainMealMaxSalt), reason: id);
      expect(bound, greaterThanOrEqualTo(library.perServing(id)['salt_g']!.amount ?? 0), reason: id);
      expect(library.saltAllows(id), isTrue, reason: id);
    }
  });

  test('the bound equals the salt when every line has a salt value', () {
    // Optional lines included: the bound counts them (review of phase 3, finding 1).
    for (final id in library.recipes.keys) {
      final salt = nutrientsPerServing(library.recipes[id]!, foods, withOptional: true)['salt_g']!;
      if (!salt.isComplete) continue;
      expect(saltUpperBound(library.recipes[id]!, foods), closeTo(salt.amount ?? 0, 1e-9), reason: id);
    }
  });

  test('a line without a salt value adds its sodium as salt (baking powder)', () {
    final r = library.recipes['crustless-potato-quiche']!;
    final per = library.perServing(r.id)['salt_g']!;
    expect(per.isComplete, isFalse, reason: 'CIQUAL gives baking powder sodium but no salt');
    final powder = r.ingredients.singleWhere((i) => i.food == 11046);
    final sodium = foods.nutrientsFor(11046, powder.edibleGrams / r.servings)['sodium_mg']!.amount!;
    expect(saltUpperBound(r, foods), closeTo(per.amount! + sodium * 2.5 / 1000, 1e-9));
    expect(library.saltAllows(r.id), isTrue);
  });

  test('a drained line counts all its salt in the bound (fasolada)', () {
    final r = library.recipes['fasolada']!;
    final per = library.perServing(r.id)['salt_g']!;
    final drained = r.ingredients.singleWhere((i) => i.discarded);
    final all = foods.nutrientsFor(drained.food, drained.edibleGrams / r.servings)['salt_g']!.amount!;
    expect(saltUpperBound(r, foods), closeTo(per.amount! + all, 1e-9));
    expect(library.saltAllows(r.id), isTrue);

    // 30 g of soaking salt a serving drained: the floor stays low, the bound does not.
    final salty = copy('fasolada', 'private-drained-salty');
    for (final i in (salty['ingredients'] as List).cast<Map<String, dynamic>>()) {
      if (i['discarded'] == true) {
        i['g'] = 150;
        (i['measure'] as Map)['value'] = 150;
      }
    }
    final lib = withPrivate([salty]);
    expect(lib.skipped, isEmpty);
    expect(lib.perServing('private-drained-salty')['salt_g']!.amount, lessThan(mainMealMaxSalt));
    expect(lib.saltAllows('private-drained-salty'), isFalse);
  });

  test('a recipe with a salt_floor line is never planned as a main meal, whatever its floor', () {
    // The public sarma and rib ciorbe are sides; as private dinners they are refused all the same.
    final ids = ['sarma-sour-cabbage-rolls', 'bean-ciorba-with-smoked-ribs', 'potato-ciorba-with-smoked-ribs'];
    for (final id in ids) {
      expect(library.recipes[id]!.meals, [MealType.side], reason: id);
      expect(hasSaltFloorLine(library.recipes[id]!), isTrue, reason: id);
      final floor = library.perServing(id)['salt_g']!;
      expect(floor.isComplete, isFalse, reason: id);
      expect(floor.amount, lessThan(mainMealMaxSalt), reason: '$id: its floor alone would pass');
      expect(saltUpperBound(library.recipes[id]!, foods), isNull, reason: id);
      expect(mainMealSaltRefusal(library.recipes[id]!, foods), contains('not known'), reason: id);
      expect(launchSetErrors(CatalogRecipe.fromMap(copy(id, 'x-$id')), foods), contains(contains('tag it side')));
    }
    final lib = withPrivate([for (final id in ids) copy(id, 'private-$id')]);
    expect(lib.skipped, isEmpty);
    for (final id in ids) {
      expect(lib.plannerRecipe('private-$id').meals, contains(MealSlot.dinner));
      expect(lib.saltAllows('private-$id'), isFalse, reason: id);
      // Even a person's own low salt value for the stand-in food does not let it through.
      final stand = lib.recipes['private-$id']!.ingredients.firstWhere((i) => i.saltFloor).food;
      expect(
        lib.saltAllows(
          'private-$id',
          overrides: {
            stand: {'salt_g': 0.0, 'sodium_mg': 0.0},
          },
        ),
        isFalse,
      );
    }
    for (final meals in [
      [MealSlot.dinner],
      [MealSlot.lunch, MealSlot.dinner],
    ]) {
      for (var s = 0; s < 14; s++) {
        final plan = planFromLibrary(
          lib,
          start: DateTime.utc(2026, 12, 1 + s),
          length: 7,
          meals: meals,
          allows: (id) => id.startsWith('private-'),
          swaps: {
            0: {meals.first: 'private-sarma-sour-cabbage-rolls'},
          },
        );
        for (final day in plan.days) {
          for (final meal in day.meals) {
            if (meal.slot == meals.first) expect(meal.dishId, isNot(startsWith('private-')), reason: meal.dishId);
          }
        }
      }
    }
  });
}

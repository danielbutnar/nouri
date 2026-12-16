import 'package:engine/engine.dart';
import 'package:test/test.dart';

final _wed16 = DateTime.utc(2026, 12, 16);

const _rotation = [
  {MealSlot.breakfast: 'ovaz', MealSlot.lunch: 'supa', MealSlot.dinner: 'fasole'},
  {MealSlot.breakfast: 'omleta', MealSlot.lunch: 'fasole', MealSlot.dinner: 'pastrav'},
  {MealSlot.breakfast: 'zacusca', MealSlot.lunch: 'vinete', MealSlot.dinner: 'pui'},
  {MealSlot.breakfast: 'ovaz', MealSlot.lunch: 'pui', MealSlot.dinner: 'ciorba'},
  {MealSlot.breakfast: 'papanasi', MealSlot.lunch: 'ciorba', MealSlot.dinner: 'sarmale'},
  {MealSlot.breakfast: 'ovaz', MealSlot.lunch: 'sarmale', MealSlot.dinner: 'supa'},
  {MealSlot.breakfast: 'omleta', MealSlot.lunch: 'supa', MealSlot.dinner: 'pastrav'},
];

const _breakfasts = ['ovaz', 'omleta', 'zacusca', 'papanasi'];
const _mains = ['pastrav', 'pui', 'supa', 'vinete', 'fasole', 'ciorba', 'sarmale'];
const _pools = {MealSlot.breakfast: _breakfasts, MealSlot.lunch: _mains, MealSlot.dinner: _mains};

List<PlanDay> _plan(
  bool Function(String) allows, {
  int length = 14,
  Map<int, Map<MealSlot, String>> swaps = const {},
}) => buildPlan(
  start: _wed16,
  length: length,
  rotation: _rotation,
  swaps: swaps,
  rotationStart: _wed16,
  allows: allows,
  pools: _pools,
);

Iterable<String> _dishes(List<PlanDay> plan) => plan.expand((d) => d.meals.map((m) => m.dishId));

void main() {
  group('buildPlan with food preferences', () {
    test('allowing everything changes nothing', () {
      final plain = buildPlan(start: _wed16, length: 14, rotation: _rotation, rotationStart: _wed16);
      final filtered = _plan((_) => true);
      expect(_dishes(filtered), _dishes(plain));
    });

    test('a refused dish never appears, on any day or slot', () {
      final plan = _plan((id) => id != 'pastrav' && id != 'ovaz');
      expect(_dishes(plan), isNot(contains('pastrav')));
      expect(_dishes(plan), isNot(contains('ovaz')));
      // Every slot is still filled: the pools have other dishes.
      for (final day in plan) {
        expect(day.meals, hasLength(3));
      }
    });

    test('a replacement avoids the same dish two days running and twice in a day where it can', () {
      final plan = _plan((id) => id != 'pastrav');
      for (var k = 0; k < plan.length; k++) {
        final ids = plan[k].meals.map((m) => m.dishId).toList();
        final dinner = plan[k].meal(MealSlot.dinner)!.dishId;
        if (_rotation[k % 7][MealSlot.dinner] == 'pastrav') {
          expect(ids.where((id) => id == dinner), hasLength(1), reason: 'day $k');
          if (k > 0) expect(dinner, isNot(plan[k - 1].meal(MealSlot.dinner)!.dishId), reason: 'day $k');
        }
      }
    });

    test('a refused swap falls back to the rotation dish', () {
      final plan = _plan(
        (id) => id != 'sarmale',
        swaps: {
          1: {MealSlot.dinner: 'sarmale'},
        },
      );
      expect(plan[1].meal(MealSlot.dinner)!.dishId, 'pastrav');
    });

    test('an allowed swap is kept', () {
      final plan = _plan(
        (id) => id != 'pastrav',
        swaps: {
          1: {MealSlot.dinner: 'sarmale'},
        },
      );
      expect(plan[1].meal(MealSlot.dinner)!.dishId, 'sarmale');
    });

    test('with nothing allowed for a slot, the slot stays empty', () {
      final plan = _plan((id) => !_breakfasts.contains(id), length: 3);
      for (final day in plan) {
        expect(day.meal(MealSlot.breakfast), isNull);
        expect(day.meal(MealSlot.dinner), isNotNull);
      }
    });

    test('the same inputs give the same plan', () {
      bool allows(String id) => id != 'pui' && id != 'ciorba';
      expect(_dishes(_plan(allows)), _dishes(_plan(allows)));
    });

    test('works when the plan starts before the rotation', () {
      final plan = buildPlan(
        start: DateTime.utc(2026, 12, 10),
        length: 3,
        rotation: _rotation,
        rotationStart: _wed16,
        allows: (id) => id != 'fasole',
        pools: _pools,
      );
      expect(_dishes(plan), isNot(contains('fasole')));
    });
  });

  group('swapOptions with food preferences', () {
    test('never offers a refused dish', () {
      expect(swapOptions(pool: _mains, current: 'pui', allows: (id) => id != 'supa'), ['pastrav', 'vinete', 'fasole']);
    });

    test('liked dishes come first; ties keep pool order', () {
      final score = {'fasole': 2, 'vinete': 1};
      expect(swapOptions(pool: _mains, current: 'pui', score: (id) => score[id] ?? 0), ['fasole', 'vinete', 'pastrav']);
    });

    test('rankByScore is stable', () {
      expect(rankByScore(['a', 'b', 'c', 'd'], (id) => id == 'c' ? 1 : 0), ['c', 'a', 'b', 'd']);
    });
  });

  group('recipes link to the food list', () {
    test('foods lists ingredient foods, then what the recipe also contains', () {
      const recipe = Recipe(
        dishId: 'x',
        servings: 1,
        ingredients: [
          Ingredient(id: 'a', name: 'A', nameEn: '', amount: Amount(1, Unit.g), grams: 1, food: 'rice'),
          Ingredient(id: 'b', name: 'B', nameEn: '', amount: Amount(1, Unit.g), grams: 1),
        ],
        steps: [],
        alsoContains: ['dill'],
      );
      expect(recipe.foods, ['rice', 'dill']);
    });
  });

  test('scaling keeps the food links', () {
    const recipe = Recipe(
      dishId: 'x',
      servings: 2,
      ingredients: [Ingredient(id: 'a', name: 'A', nameEn: '', amount: Amount(2, Unit.g), grams: 2, food: 'rice')],
      steps: [],
      alsoContains: ['dill'],
    );
    expect(scaleRecipe(recipe, 4).foods, ['rice', 'dill']);
  });
}

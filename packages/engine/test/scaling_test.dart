import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _recipe = Recipe(
  dishId: 'fasole',
  servings: 3,
  ingredients: [
    Ingredient(id: 'fasole', name: 'Fasole', nameEn: 'beans', amount: Amount.grams(600), grams: 600, atHome: true),
    Ingredient(id: 'ceapa', name: 'Ceapă', nameEn: 'onions', amount: Amount.pieces(2), grams: 300, atHome: true),
    Ingredient(id: 'rosii', name: 'Roșii', nameEn: 'tomatoes', amount: Amount.grams(400), grams: 400),
  ],
  steps: [RecipeStep('Soften the onions.', timerMinutes: 8), RecipeStep('Add the beans.')],
);

const _you = Member(id: 'you', name: 'You', initials: 'Tu', role: MemberRole.owner, portions: 1.5);
const _ana = Member(id: 'ana', name: 'Ana', initials: 'A', role: MemberRole.adult, portions: 1);
const _mihai = Member(id: 'mihai', name: 'Mihai', initials: 'M', role: MemberRole.eaterCard, portions: 0.5);

void main() {
  group('scaleRecipe', () {
    test('3 to 6 servings doubles every amount and gram weight', () {
      final scaled = scaleRecipe(_recipe, 6);
      expect(scaled.servings, 6);
      expect(scaled.ingredients.map((i) => i.amount), [
        const Amount.grams(1200),
        const Amount.pieces(4),
        const Amount.grams(800),
      ]);
      expect(scaled.ingredients.map((i) => i.grams), [1200, 600, 800]);
    });

    test('3 to 1 serving divides by three', () {
      final scaled = scaleRecipe(_recipe, 1);
      expect(scaled.ingredients.first.amount.value, closeTo(200, 1e-9));
      expect(scaled.ingredients[1].amount.value, closeTo(2 / 3, 1e-9));
    });

    test('the same servings keeps every amount', () {
      final scaled = scaleRecipe(_recipe, 3);
      expect(scaled.ingredients.map((i) => i.amount), _recipe.ingredients.map((i) => i.amount));
    });

    test('steps, names, ids and at-home marks are unchanged', () {
      final scaled = scaleRecipe(_recipe, 5);
      expect(scaled.steps, same(_recipe.steps));
      expect(scaled.dishId, 'fasole');
      expect(scaled.ingredients.map((i) => (i.id, i.name, i.nameEn, i.atHome)), [
        ('fasole', 'Fasole', 'beans', true),
        ('ceapa', 'Ceapă', 'onions', true),
        ('rosii', 'Roșii', 'tomatoes', false),
      ]);
    });

    test('0, negative and non-finite servings are refused', () {
      for (final servings in [0.0, -1.0, double.nan, double.infinity]) {
        expect(() => scaleRecipe(_recipe, servings), throwsArgumentError, reason: '$servings');
      }
    });

    test('a recipe written for 0 servings cannot be scaled', () {
      const broken = Recipe(dishId: 'x', servings: 0, ingredients: [], steps: []);
      expect(() => scaleRecipe(broken, 3), throwsArgumentError);
    });
  });

  group('potPortions', () {
    test('you 1,5 + Ana 1 + Mihai 0,5 is a pot for 3', () {
      expect(potPortions([_you, _ana, _mihai]), 3);
    });

    test('an empty household is an empty pot', () {
      expect(potPortions(const []), 0);
    });
  });

  group('servingsForPot', () {
    test('a pot for 3 is 3 servings', () {
      expect(servingsForPot([_you, _ana, _mihai]), 3);
    });

    test('a half portion rounds up to a whole serving', () {
      expect(servingsForPot([_you, _ana]), 3);
      expect(servingsForPot([_mihai]), 1);
    });

    test('stays within 1 and 8 servings', () {
      expect(servingsForPot(const []), minServings);
      expect(servingsForPot(List.filled(4, _you.copyWithPortions(3))), maxServings);
    });
  });

  group('stepServings', () {
    test('moves by one', () {
      expect(stepServings(3, 1), 4);
      expect(stepServings(3, -1), 2);
    });

    test('never goes below 1 or above 8', () {
      expect(stepServings(1, -1), 1);
      expect(stepServings(8, 1), 8);
    });
  });

  test('ingredientsAtHome counts the at-home marks', () {
    expect(ingredientsAtHome(_recipe), 2);
    expect(ingredientsAtHome(const Recipe(dishId: 'x', servings: 1, ingredients: [], steps: [])), 0);
  });

  group('kitchenAmount', () {
    Amount g(double v) => kitchenAmount(Amount.grams(v));

    test('grams from 100 round to the nearest 10', () {
      expect(g(200), const Amount.grams(200));
      expect(g(133.3), const Amount.grams(130));
      expect(g(266.7), const Amount.grams(270));
      expect(g(1333.3), const Amount.grams(1330));
    });

    test('grams under 100 round to the nearest 5, never under 5', () {
      expect(g(83.3), const Amount.grams(85));
      expect(g(10), const Amount.grams(10));
      expect(g(1.2), const Amount.grams(5));
    });

    test('millilitres follow the same rule', () {
      expect(kitchenAmount(const Amount.millilitres(16.7)), const Amount.millilitres(15));
    });

    test('countable units round to the nearest half, never under a half', () {
      expect(kitchenAmount(const Amount.pieces(2 / 3)), const Amount.pieces(0.5));
      expect(kitchenAmount(const Amount.pieces(1.33)), const Amount.pieces(1.5));
      expect(kitchenAmount(const Amount(5.3, Unit.clove)), const Amount(5.5, Unit.clove));
      expect(kitchenAmount(const Amount(0.1, Unit.tbsp)), const Amount(0.5, Unit.tbsp));
    });

    test('zero stays zero', () {
      expect(g(0), const Amount.grams(0));
      expect(kitchenAmount(const Amount.pieces(0)), const Amount.pieces(0));
    });
  });
}

extension on Member {
  Member copyWithPortions(double portions) =>
      Member(id: id, name: name, initials: initials, role: role, portions: portions);
}

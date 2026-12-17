// Recipe model, schema check and the facts the engine computes from a recipe
// (decision 0008 point 3): nutrients per serving, allergens, fast-day fit,
// pregnancy hazards and the consistency check, on a small food table.

import 'package:engine/engine.dart';
import 'package:test/test.dart';

Map<String, dynamic> _food(int code, String en, List<String> g, List<Object?> v) => {
  'c': code,
  'fr': en,
  'en': en,
  'g': g,
  'v': v,
};

FoodTable _table() => FoodTable.fromJson({
  'format': 'nouri-foods/1',
  'sources': {
    'ciqual': {'citation': 'Anses. 2025. Ciqual test fixture.'},
  },
  'nutrients': [
    {'id': 'energy_kcal', 'unit': 'kcal'},
    {'id': 'protein_g', 'unit': 'g'},
    {'id': 'iodine_ug', 'unit': 'µg'},
  ],
  'foods': [
    _food(18066, 'Water, municipal', ['06', '0601', '000000'], [0, 0, 1]),
    _food(20034, 'Onion, raw', ['02', '0201', '020101'], [40, 1, null]),
    _food(17440, 'Sunflower oil', ['09', '0902', '000000'], [900, 0, 'tr']),
    _food(16400, 'Butter', ['09', '0901', '000000'], [750, 0.7, '<2']),
    _food(22000, 'Egg, raw', ['04', '0410', '041002'], [140, 12.5, 30]),
    _food(19024, 'Milk, whole', ['05', '0501', '050101'], [62, 3.3, 15]),
    _food(36017, 'Chicken, breast, raw', ['04', '0402', '040203'], [110, 23, null]),
    _food(26006, 'Alaska pollock, raw', ['04', '0406', '000000'], [73, 16, 50]),
    _food(24020, 'Liver, calf, raw', ['04', '0402', '040208'], [130, 20, null]),
    _food(12807, 'Cheese, from goat\'s milk, from raw milk', ['05', '0503', '050301'], [286, 20, null]),
    _food(11017, 'Salt, white', ['10', '1004', '000000'], [0, 0, null]),
    _food(25947, 'Broth or stock, poultry', ['01', '0102', '000000'], [7, 1, null]),
    _food(9436, 'Wheat flour, type 55', ['03', '0304', '000000'], [350, 10, null]),
  ],
});

Map<Object?, Object?> _ing(
  int code,
  String? taxon,
  String? shop,
  num g, {
  String unit = 'g',
  num? value,
  String en = 'x',
  bool optional = false,
}) => {
  'food': 'ciqual:$code',
  'taxon': taxon,
  'shop': shop,
  'g': g,
  'measure': {'value': value ?? g, 'unit': unit},
  'name': {'ro': en, 'en': en},
  'optional': optional,
};

Map<Object?, Object?> _recipe({
  String fast = 'strict',
  bool pregnancySafe = true,
  List<Map<Object?, Object?>>? ingredients,
  List<Map<Object?, Object?>>? steps,
  String licence = 'Unlicense',
  String credit = 'Someone (public domain)',
  int servings = 2,
}) => {
  'id': 'test-soup',
  'name': {'ro': 'Supă', 'en': 'Soup'},
  'subtitle': {'ro': 'Ceapă', 'en': 'Onion'},
  'source': {
    'name': 'Test',
    'url': 'https://example.org/soup',
    'licence': licence,
    'credit': credit,
    'changed': true,
    'changes': ['Translated.'],
  },
  'quality': {'signal': 'editor-curated', 'note': 'Curated.'},
  'servings': servings,
  'minutes': 30,
  'level': 'easy',
  'meals': ['dinner'],
  'fast': fast,
  'pregnancy_safe': pregnancySafe,
  'equipment': ['pot'],
  'ingredients':
      ingredients ??
      [
        _ing(20034, 'onion', 'onion', 200, en: 'onion'),
        _ing(18066, null, null, 1000, unit: 'ml', value: 1000, en: 'water'),
        _ing(11017, null, 'salt', 4, en: 'salt'),
      ],
  'steps':
      steps ??
      [
        {'ro': 'Toacă ceapa.', 'en': 'Chop the onion.', 'timer_min': 0},
        {'ro': 'Fierbe ceapa în apă.', 'en': 'Boil the onion in the water.', 'timer_min': 20},
        {'ro': 'Sare și servește.', 'en': 'Salt and serve.', 'timer_min': 0},
      ],
  'romania': {'available': true, 'note': ''},
};

const _shops = {'onion', 'salt', 'sunflower-oil', 'butter', 'chicken-egg', 'milk', 'chicken-breast', 'white-fish'};

void main() {
  final table = _table();

  group('schema', () {
    test('a complete recipe has no errors and reads into the model', () {
      expect(recipeSchemaErrors(_recipe()), isEmpty);
      final r = CatalogRecipe.fromMap(_recipe());
      expect(r.id, 'test-soup');
      expect(r.fast, FastType.strict);
      expect(r.level, Level.easy);
      expect(r.meals, [MealType.dinner]);
      expect(r.ingredients.first.food, 20034);
      expect(r.ingredients[1].shop, isNull);
      expect(r.steps[1].timerMinutes, 20);
      expect(r.source.isPermissive, isTrue);
      expect(r.quality.ladder, 'checked-not-cooked');
    });

    test('round-trips through toJson', () {
      final r = CatalogRecipe.fromMap(_recipe());
      expect(recipeSchemaErrors(r.toJson()), isEmpty);
      expect(CatalogRecipe.fromMap(r.toJson()).toJson(), r.toJson());
    });

    test('missing and unknown fields are errors, so a typo never drops a field', () {
      final m = _recipe()..remove('fast');
      m['pregancy_safe'] = true;
      final errors = recipeSchemaErrors(m);
      expect(errors, contains('recipe: missing "fast"'));
      expect(errors, contains('recipe: unknown field "pregancy_safe"'));
      expect(() => CatalogRecipe.fromMap(m), throwsA(isA<RecipeFormatException>()));
    });

    test('fewer than 3 steps, an empty translation and a bad food reference are errors', () {
      final m = _recipe(
        steps: [
          {'ro': 'Fierbe.', 'en': '', 'timer_min': 0},
        ],
        ingredients: [_ing(20034, 'onion', 'onion', 10)..['food'] = '20034'],
      );
      final errors = recipeSchemaErrors(m).join('\n');
      expect(errors, contains('need at least 3 real steps'));
      expect(errors, contains('food: must be ciqual:<code>'));
    });

    test('an unknown licence and a changed recipe without changes are errors', () {
      final m = _recipe(licence: 'CC-BY-NC-4.0');
      (m['source'] as Map)['changes'] = <String>[];
      final errors = recipeSchemaErrors(m).join('\n');
      expect(errors, contains('source.licence'));
      expect(errors, contains('a changed recipe must say what changed'));
    });

    test('licence lanes: CC BY-SA is known but not permissive', () {
      expect(permissiveLicences, containsAll(['Unlicense', 'MIT', 'CC0-1.0', 'CC-BY-4.0', 'public-domain']));
      expect(permissiveLicences.contains('CC-BY-SA-4.0'), isFalse);
      expect(shareAlikeLicences, contains('CC-BY-SA-4.0'));
    });

    test('the fast lattice: strict fits every day, none fits only non-fast days', () {
      expect(FastType.strict.fitsDay(FastType.strict), isTrue);
      expect(FastType.oil.fitsDay(FastType.strict), isFalse);
      expect(FastType.oil.fitsDay(FastType.fish), isTrue);
      expect(FastType.none.fitsDay(FastType.fish), isFalse);
      expect(FastType.none.fitsDay(FastType.none), isTrue);
    });
  });

  group('nutrients per serving', () {
    test('sums the lines per serving, keeps sources, and counts traces and gaps', () {
      final r = CatalogRecipe.fromMap(
        _recipe(
          fast: 'oil',
          ingredients: [
            _ing(20034, 'onion', 'onion', 200),
            _ing(17440, 'sunflower-oil', 'sunflower-oil', 20),
            _ing(18066, null, null, 1000, unit: 'ml', value: 1000),
          ],
        ),
      );
      final n = nutrientsPerServing(r, table);
      // (200 g onion × 40 + 20 g oil × 900) / 100 / 2 servings.
      expect(n['energy_kcal']!.amount, closeTo((80 + 180) / 2, 1e-9));
      expect(n['energy_kcal']!.isComplete, isTrue);
      expect(n['energy_kcal']!.sources, {'ciqual'});
      // Iodine: onion has none (missing), oil has traces, water 1 µg/100 g.
      final iodine = n['iodine_ug']!;
      expect(iodine.amount, closeTo(10 / 2, 1e-9));
      expect(iodine.missingFrom, [0]);
      expect(iodine.traceFrom, [1]);
      expect(iodine.isComplete, isFalse);
    });

    test('optional lines count only when asked', () {
      final r = CatalogRecipe.fromMap(
        _recipe(
          fast: 'none',
          ingredients: [_ing(20034, 'onion', 'onion', 100), _ing(16400, 'butter', 'butter', 20, optional: true)],
        ),
      );
      expect(nutrientsPerServing(r, table)['energy_kcal']!.amount, closeTo(20, 1e-9));
      expect(nutrientsPerServing(r, table, withOptional: true)['energy_kcal']!.amount, closeTo(20 + 75, 1e-9));
      expect(nutrientsPerServing(r, table, withOptional: true)['iodine_ug']!.belowLimitFrom, [1]);
    });
  });

  group('fast-day fit', () {
    FastType fit(List<Map<Object?, Object?>> ings) =>
        fastFit(CatalogRecipe.fromMap(_recipe(fast: 'none', ingredients: ings)), table);

    test('no animal food and no oil is strict; oil makes it oil', () {
      expect(fit([_ing(20034, 'onion', 'onion', 100)]), FastType.strict);
      expect(
        fit([_ing(20034, 'onion', 'onion', 100), _ing(17440, 'sunflower-oil', 'sunflower-oil', 10)]),
        FastType.oil,
      );
    });

    test('fish allows fish days only; dairy, eggs and meat fit no fast day', () {
      expect(fit([_ing(26006, 'pollock', 'white-fish', 100)]), FastType.fish);
      expect(fit([_ing(19024, 'milk', 'milk', 100)]), FastType.none);
      expect(fit([_ing(22000, 'chicken-egg', 'chicken-egg', 50)]), FastType.none);
      expect(fit([_ing(36017, 'chicken-breast', 'chicken-breast', 100)]), FastType.none);
      expect(fit([_ing(16400, 'butter', 'butter', 10)]), FastType.none);
    });

    test('an optional animal ingredient still counts (the app cannot know it is left out)', () {
      expect(fit([_ing(20034, 'onion', 'onion', 100), _ing(19024, 'milk', 'milk', 50, optional: true)]), FastType.none);
    });

    test('a composite food is judged by its food-list id; without one it is unknown, so not fast', () {
      expect(fit([_ing(25947, 'whole-chicken', 'salt', 100)]), FastType.none);
      expect(fit([_ing(25947, null, 'salt', 100)]), FastType.none);
      expect(fit([_ing(25947, 'stock-cube', 'salt', 100)]), FastType.strict);
    });

    test('a recipe tagged strict that contains dairy fails the check (0008 point 3)', () {
      final r = CatalogRecipe.fromMap(
        _recipe(fast: 'strict', ingredients: [_ing(20034, 'onion', 'onion', 100), _ing(19024, 'milk', 'milk', 50)]),
      );
      final errors = checkRecipe(r, table, shopClasses: _shops);
      expect(errors.single, contains('fast: set to "strict" but the ingredients allow "none"'));
    });

    test('a recipe tagged none that fits a fast day also fails, so the planner can offer it', () {
      final r = CatalogRecipe.fromMap(_recipe(fast: 'none'));
      expect(checkRecipe(r, table, shopClasses: _shops).single, contains('allow "strict"'));
    });
  });

  group('allergens', () {
    test('from the food list and from the CIQUAL group of the food', () {
      final r = CatalogRecipe.fromMap(
        _recipe(
          fast: 'none',
          ingredients: [
            _ing(9436, 'wheat-flour', 'onion', 100),
            _ing(22000, null, 'chicken-egg', 50),
            _ing(19024, null, 'milk', 100),
            _ing(26006, 'pollock', 'white-fish', 100),
          ],
        ),
      );
      final a = recipeAllergens(r, table);
      expect(a, containsAll([Allergen.gluten, Allergen.eggs, Allergen.milk, Allergen.lactose, Allergen.fish]));
      expect(a.contains(Allergen.peanuts), isFalse);
    });

    test('lactose-free milk keeps milk but not lactose through its food-list id', () {
      final r = CatalogRecipe.fromMap(
        _recipe(fast: 'none', ingredients: [_ing(19024, 'lactose-free-milk', 'milk', 100)]),
      );
      expect(recipeAllergens(r, table), contains(Allergen.milk));
      expect(recipeAllergens(r, table).contains(Allergen.lactose), isFalse);
    });
  });

  group('pregnancy hazards', () {
    test('liver and raw-milk cheese are found from the food', () {
      final r = CatalogRecipe.fromMap(
        _recipe(fast: 'none', ingredients: [_ing(24020, null, 'onion', 100), _ing(12807, 'goat-cheese', 'milk', 50)]),
      );
      expect(pregnancyHazards(r, table), {PregnancyHazard.liver, PregnancyHazard.unpasteurisedCheese});
    });

    test('a raw or runny egg in the steps is found; a fully set egg is not', () {
      final eggs = [_ing(22000, 'chicken-egg', 'chicken-egg', 100)];
      final runny = _recipe(
        fast: 'none',
        ingredients: eggs,
        steps: [
          {'ro': 'Fierbe apa.', 'en': 'Boil the water.', 'timer_min': 0},
          {'ro': 'Ouă moi.', 'en': 'Cook the eggs soft-boiled, 4 minutes.', 'timer_min': 4},
          {'ro': 'Servește.', 'en': 'Serve.', 'timer_min': 0},
        ],
      );
      expect(pregnancyHazards(CatalogRecipe.fromMap(runny), table), {PregnancyHazard.rawEgg});
      final set = _recipe(fast: 'none', ingredients: eggs);
      expect(pregnancyHazards(CatalogRecipe.fromMap(set), table), isEmpty);
    });

    test('pregnancy_safe: true with a hazard fails the check; false is always allowed', () {
      final ings = [_ing(24020, 'liver', 'onion', 100)];
      final bad = CatalogRecipe.fromMap(_recipe(fast: 'none', ingredients: ings));
      expect(checkRecipe(bad, table, shopClasses: _shops).single, contains('pregnancy_safe: true but'));
      final ok = CatalogRecipe.fromMap(_recipe(fast: 'none', pregnancySafe: false, ingredients: ings));
      expect(checkRecipe(ok, table, shopClasses: _shops), isEmpty);
    });
  });

  group('consistency check', () {
    test('a clean recipe passes', () {
      expect(checkRecipe(CatalogRecipe.fromMap(_recipe()), table, shopClasses: _shops), isEmpty);
    });

    test('unknown food, food-list id and shopping class are errors', () {
      final r = CatalogRecipe.fromMap(
        _recipe(
          ingredients: [
            _ing(99999, 'onion', 'onion', 10),
            _ing(20034, 'no-such-food', 'onion', 10),
            _ing(20034, 'onion', 'no-such-class', 10, en: 'y'),
          ],
        ),
      );
      final errors = checkRecipe(r, table, shopClasses: _shops).join('\n');
      expect(errors, contains('ciqual:99999 is not in the food table'));
      expect(errors, contains('taxon "no-such-food" is not in the food list'));
      expect(errors, contains('shopping class "no-such-class" does not exist'));
    });

    test('only water may have no shopping class; a composite food needs a food-list id', () {
      final r = CatalogRecipe.fromMap(
        _recipe(ingredients: [_ing(20034, 'onion', null, 10), _ing(25947, null, 'salt', 10)]),
      );
      final errors = checkRecipe(r, table, shopClasses: _shops).join('\n');
      expect(errors, contains('only water may have no shopping class'));
      expect(errors, contains('needs a food-list id'));
    });

    test('grams must agree with a measure in g, kg or ml', () {
      final r = CatalogRecipe.fromMap(
        _recipe(
          ingredients: [
            _ing(20034, 'onion', 'onion', 200, value: 150),
            _ing(18066, null, null, 50, unit: 'l', value: 1),
          ],
        ),
      );
      final errors = checkRecipe(r, table, shopClasses: _shops).join('\n');
      expect(errors, contains('150.0 g measured but g is 200.0'));
      expect(errors, contains('1.0 l cannot weigh 50.0 g'));
    });

    test('a share-alike credit must name its licence; a step longer than the recipe fails', () {
      final m = _recipe(licence: 'CC-BY-SA-4.0', credit: 'Wikibooks authors');
      (m['steps'] as List)[1] = {'ro': 'Fierbe.', 'en': 'Boil it all.', 'timer_min': 45};
      final errors = checkRecipe(CatalogRecipe.fromMap(m), table, shopClasses: _shops).join('\n');
      expect(errors, contains('must name the licence (CC BY-SA)'));
      expect(errors, contains('one step alone takes 45'));
    });
  });

  group('RecipePack', () {
    Map<String, dynamic> pack(bool private, String licence) => {
      'format': recipeFormat,
      'private': private,
      'notice': 'credits',
      'recipes': [
        {
          ..._recipe(licence: licence, credit: 'Wikibooks authors, CC BY-SA 4.0'),
          'computed': {'fast_fit': 'strict'},
        },
      ],
    };

    test('a public file loads permissive recipes and ignores the computed block', () {
      final p = RecipePack.fromJson(pack(false, 'Unlicense'));
      expect(p.isPrivate, isFalse);
      expect(p.recipes.keys, ['test-soup']);
      expect(p.notice, 'credits');
    });

    test('a public file refuses a share-alike recipe; a private pack accepts it', () {
      expect(() => RecipePack.fromJson(pack(false, 'CC-BY-SA-4.0')), throwsFormatException);
      expect(RecipePack.fromJson(pack(true, 'CC-BY-SA-4.0')).recipes, hasLength(1));
    });

    test('an unknown format is refused', () {
      expect(() => RecipePack.fromJson({'format': 'nouri-recipes/0', 'recipes': []}), throwsFormatException);
    });
  });
}

// The UniTools World Recipes importer (decision 0008, recipes batch c) on a
// fixture written for this test (no downloaded recipe text): licence check,
// units, "to taste" and optional lines, step minutes, the CC BY-SA candidate
// (private store only) and that the photo field is never read.

import 'dart:convert';

import 'package:test/test.dart';

import '../tool/recipes/src/import_common.dart';
import '../tool/recipes/src/unitools.dart';

const _mapYaml = '''
units:
  mass: {g: 1, kg: 1000}
  volume_ml: {ml: 1, l: 1000, tbsp: 15, tsp: 5}
  count: {piece: piece, clove: clove, pinch: pinch}
descriptors: [chopped]
foods:
  - {id: onion, names: [onion, onions], ro: ceapă, en: onion, ciqual: 20034, taxon: onion, shop: onion, per: {piece: 110}, density: 0.67}
  - {id: garlic, names: [garlic], ro: usturoi, en: garlic, ciqual: 11000, taxon: garlic, shop: garlic, per: {clove: 5}}
  - {id: oil, names: [vegetable oil], ro: ulei, en: oil, ciqual: 17440, taxon: sunflower-oil, shop: sunflower-oil, density: 0.92}
  - {id: beans, names: [white beans], ro: fasole, en: beans, ciqual: 20501, taxon: white-beans, shop: white-beans, density: 0.8}
  - {id: salt, names: [salt], ro: sare, en: salt, ciqual: 11017, taxon: null, shop: salt, per: {pinch: 0.4}, taste_g: 1.5}
  - {id: pepper, names: [black pepper], ro: piper, en: pepper, ciqual: 11015, taxon: black-pepper, shop: black-pepper, taste_g: 0.2}
  - {id: salt-and-pepper, names: [salt and pepper], ro: sare și piper, en: salt and pepper, expands: [salt, pepper]}
''';

Map<String, Object?> _ing(String name, num? qty, String unit, {String? note}) => {
  'id': name.toLowerCase().replaceAll(' ', '-'),
  'name': {'ru': 'x', 'en': name},
  'quantity': qty,
  'unit': unit,
  'scaling': 'linear',
  'note': note == null ? null : {'ru': 'x', 'en': note},
};

String _dataset({String licence = 'CC BY-SA 4.0', String unit = 'g'}) => jsonEncode({
  'name': 'UniTools World Recipes',
  'version': '2.0.0',
  'license': licence,
  'recipes': [
    {
      'slug': 'test-beans',
      'country': 'MK',
      'name': {'ru': 'x', 'en': 'Test beans'},
      'nativeName': 'Тест',
      'summary': {'ru': 'x', 'en': 'Beans.'},
      'category': 'main',
      'diets': ['vegan'],
      'difficulty': 'easy',
      'baseServings': 6,
      'prepMinutes': 20,
      'cookMinutes': 120,
      'nutritionPerServing': {'calories': 1, 'protein': 1, 'fat': 1, 'carbs': 1},
      'ingredients': [
        _ing('White beans', 500, unit, note: 'soaked overnight'),
        _ing('Onions', 3, 'piece'),
        _ing('Garlic', 2, 'clove'),
        _ing('Vegetable oil', 100, 'ml'),
        _ing('Salt and pepper', null, 'toTaste'),
        _ing('Truffle', 5, 'g', note: 'optional'),
      ],
      'steps': [
        {
          'text': {'ru': 'x', 'en': 'Drain the soaked beans and cover them with water.'},
          'minutes': 5,
        },
        {
          'text': {'ru': 'x', 'en': 'Boil the beans for an hour until soft.'},
          'minutes': 60,
        },
        {
          'text': {'ru': 'x', 'en': 'Fry the onion and garlic in the oil, then mix in.'},
          'minutes': null,
        },
      ],
      'photo': {'url': 'https://example.invalid/photo.jpg', 'author': 'someone', 'license': 'CC BY 4.0'},
    },
  ],
});

void main() {
  final map = IngredientMap.parse(_mapYaml);

  test('parses amounts, units, "to taste", optional notes and step minutes', () {
    final data = parseUnitools(_dataset());
    expect(data.version, '2.0.0');
    final r = data.recipes.single;
    expect(r.slug, 'test-beans');
    expect(r.servings, 6);
    expect(r.minutes, 140);
    expect(r.lines.map((l) => (l.quantity, l.unit)), [
      (500, 'g'),
      (3, null),
      (2, 'clove'),
      (100, 'ml'),
      (null, null),
      (5, 'g'),
    ]);
    expect(r.lines.last.optional, isTrue);
    expect(r.stepMinutes, [5, 60, 0]);
  });

  test('refuses a licence other than CC BY-SA 4.0 and an unknown unit', () {
    expect(() => parseUnitools(_dataset(licence: 'CC BY 4.0')), throwsA(isA<ImportError>()));
    expect(() => parseUnitools(_dataset(unit: 'cup')), throwsA(isA<ImportError>()));
  });

  test('becomes a share-alike candidate that passes the filter; the photo is not carried', () {
    final data = parseUnitools(_dataset());
    final c = unitoolsCandidate(data.recipes.single, map, version: data.version, commit: 'abc123');
    expect(c.id, 'ut-test-beans');
    expect(c.licence, 'CC-BY-SA-4.0');
    expect(c.credit, allOf(contains('UniTools'), contains('theunitools.com'), contains('CC BY-SA 4.0')));
    expect(c.url, contains('abc123'));
    expect(c.signal, 'editor-curated');
    // The optional truffle is unmapped and left out; everything else maps.
    expect(qualityProblems(c), isEmpty);
    final grams = {for (final l in c.lines.where((l) => l.problem == null)) l.entry!.id: l.grams};
    expect(grams['beans'], 500);
    expect(grams['onion'], 330);
    expect(grams['garlic'], 10);
    expect(grams['oil'], closeTo(92, 0.01));
    expect(grams['salt'], 9);
    final yaml = candidateYaml(c);
    expect(yaml, isNot(contains('photo')));
    expect(yaml, isNot(contains('example.invalid')));
  });
}

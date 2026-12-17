// Food.com private importer (phase 3 done criterion 3) on synthetic CSV
// fixtures written for this test in the Kaggle "Food.com Recipes and
// Interactions" layout. No Food.com data is in the repo.

import 'dart:io';

import 'package:test/test.dart';

import '../tool/recipes/foodcom_import.dart';
import '../tool/recipes/src/foodcom.dart';
import '../tool/recipes/src/import_common.dart';

const _mapYaml = '''
units:
  mass: {g: 1}
  volume_ml: {ml: 1}
  count: {piece: piece}
descriptors: [chopped, fresh]
foods:
  - {id: onion, names: [onion, onions], ro: ceapă, en: onion, ciqual: 20034, taxon: onion, shop: onion}
  - {id: lentils, names: [lentils, red lentils], ro: linte, en: lentils, ciqual: 20535, taxon: red-lentils, shop: red-lentils}
  - {id: oil, names: [olive oil], ro: ulei, en: oil, ciqual: 17270, taxon: olive-oil, shop: olive-oil}
  - {id: salt, names: [salt], ro: sare, en: salt, ciqual: 11017, taxon: null, shop: salt, taste_g: 1.5}
  - {id: lime, names: [lime], ro: lime, en: lime, ciqual: 13009, taxon: lime, shop: lemon, availability: big-cities}
''';

// Synthetic recipes. 1: good. 2: low mean. 3: too few ratings. 4: unmapped
// ingredient. 5: big-city ingredient. 6: near-duplicate of 1. 7: two steps.
const _recipesCsv =
    '''name,id,minutes,contributor_id,submitted,tags,nutrition,n_steps,steps,description,ingredients,n_ingredients
red lentil soup,1,40,9,2005-01-01,"['soups']","[1]",3,"['chop the onion finely', 'fry it in the olive oil', ""add the lentils and simmer, don't stir""]",nice,"['onion', 'red lentils', 'olive oil', 'salt']",4
plain lentils,2,30,9,2005-01-01,[],[],3,"['rinse the lentils well', 'boil them in water', 'season them with salt']",x,"['lentils', 'salt']",2
onion lentils,3,30,9,2005-01-01,[],[],3,"['slice the onions thinly', 'cook them slowly until soft', 'add the lentils at the end']",x,"['onions', 'lentils']",2
mystery stew,4,30,9,2005-01-01,[],[],3,"['brown the kangaroo meat', 'add the onion and cook', 'simmer for an hour']",x,"['kangaroo', 'onion']",2
lime lentils,5,30,9,2005-01-01,[],[],3,"['cook the lentils until soft', 'squeeze the lime over', 'season and serve warm']",x,"['lentils', 'lime']",2
red lentil soup again,6,40,9,2005-01-01,[],[],3,"['chop the onion finely', 'fry it in the olive oil', 'add the lentils and simmer']",x,"['onion', 'red lentils', 'olive oil', 'salt']",4
quick onion,7,10,9,2005-01-01,[],[],2,"['fry the onion in olive oil', 'add salt and serve']",x,"['onion', 'olive oil', 'salt']",3
''';

String _interactions() {
  final b = StringBuffer('user_id,recipe_id,date,rating,review\n');
  void add(int recipe, int rating, int times) {
    for (var i = 0; i < times; i++) {
      b.writeln('${recipe * 1000 + i},$recipe,2010-01-01,$rating,"ok, fine"');
    }
  }

  add(1, 5, 28); // mean 4.9 from 30 ratings
  add(1, 4, 2);
  add(1, 0, 10); // reviews without stars: not counted
  add(2, 4, 30); // mean 4.0
  add(3, 5, 10); // too few
  add(4, 5, 30);
  add(5, 5, 30);
  add(6, 5, 30);
  add(7, 5, 30);
  return b.toString();
}

void main() {
  final map = IngredientMap.parse(_mapYaml);

  test('Python list literals as Food.com stores them', () {
    expect(parsePythonStringList("['a', 'b c']"), ['a', 'b c']);
    expect(parsePythonStringList('''["don't", 'x']'''), ["don't", 'x']);
    expect(parsePythonStringList('[]'), isEmpty);
    expect(() => parsePythonStringList('a, b'), throwsFormatException);
  });

  test('ratings: stars 1-5 only; a 0 is a review without stars and is not counted', () {
    final r = ratingSummary(_interactions());
    expect(r[1]!.$2, 30);
    expect(r[1]!.$1, closeTo((28 * 5 + 2 * 4) / 30, 1e-9));
    expect(r[3]!.$2, 10);
  });

  test('the defaults and their recorded reasons', () {
    expect(defaultMinMeanRating, 4.5);
    expect(defaultMinRatings, 25);
  });

  test('keeps only well-rated, often-rated recipes with mapped ingredients sold everywhere in Romania', () {
    final results = filterFoodcom(parseFoodcom(_recipesCsv, _interactions()), map);
    final byId = {for (final r in results) r.recipe.id: r};
    expect(byId[1]!.kept, isTrue);
    expect(byId[1]!.recipe.steps.last, "add the lentils and simmer, don't stir");
    expect(byId[2]!.reasons.single, startsWith('mean rating 4.00 < 4.5'));
    expect(byId[3]!.reasons.single, '10 ratings < 25');
    expect(byId[4]!.reasons, contains('unmapped: "kangaroo"'));
    expect(byId[5]!.reasons, contains('not sold everywhere in Romania: lime'));
    expect(byId[6]!.reasons.single, startsWith('near-duplicate of foodcom-1'));
    expect(byId[7]!.reasons.single, 'fewer than 3 real steps (2)');
    expect(results.where((r) => r.kept).length, 1);
  });

  test('thresholds are arguments', () {
    final results = filterFoodcom(parseFoodcom(_recipesCsv, _interactions()), map, minMeanRating: 3.5, minRatings: 5);
    final kept = {for (final r in results.where((r) => r.kept)) r.recipe.id};
    expect(kept, containsAll([1, 2, 3]));
  });

  group('runFoodcomImport', () {
    late Directory tmp;
    setUp(() {
      tmp = Directory.systemTemp.createTempSync('nouri-foodcom-');
      File('${tmp.path}/RAW_recipes.csv').writeAsStringSync(_recipesCsv);
      File('${tmp.path}/RAW_interactions.csv').writeAsStringSync(_interactions());
    });
    tearDown(() => tmp.deleteSync(recursive: true));

    test('writes drafts with a source field and the manual next step to a private folder', () {
      final out = '${tmp.path}/private/foodcom';
      final kept = runFoodcomImport(input: tmp.path, out: out, map: map, repoRoot: findRepoRoot()!);
      expect(kept, 1);
      final draft = File('$out/foodcom-1.yaml').readAsStringSync();
      expect(draft, contains('url: "https://www.food.com/recipe/1"'));
      expect(draft, contains('signal: rated'));
      expect(draft, contains('mean 4.93 stars from 30 ratings'));
      expect(draft, contains('NEXT MANUAL STEP'));
      expect(File('$out/REPORT.md').readAsStringSync(), contains('`foodcom-2` dropped: mean rating 4.00'));
    });

    test('refuses an output path inside the repository', () {
      final repo = findRepoRoot()!;
      expect(
        () => runFoodcomImport(input: tmp.path, out: '$repo/app/assets/private/foodcom', map: map, repoRoot: repo),
        throwsA(isA<ImportError>()),
      );
      expect(Directory('$repo/app/assets/private/foodcom').existsSync(), isFalse);
    });

    test('refuses a missing input', () {
      expect(
        () => runFoodcomImport(input: '${tmp.path}/nope', out: '${tmp.path}/o', map: map, repoRoot: findRepoRoot()!),
        throwsA(isA<ImportError>()),
      );
    });
  });
}

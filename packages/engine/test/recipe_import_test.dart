// The recipe importers (phase 3 done criterion 2) on fixtures written for
// these tests (no downloaded recipe text): ingredient-line parsing, exact
// mapping through the reviewed map, conversion to grams, the quality filter,
// the based.cooking / open-recipe-corpus / Romanian Wikibooks parsers, the
// private-output guard and the private recipe pack tool.

import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

import '../tool/build_private_recipes.dart';
import '../tool/recipes/src/based_cooking.dart';
import '../tool/recipes/src/import_common.dart';
import '../tool/recipes/src/open_recipe_corpus.dart';
import '../tool/recipes/src/ro_wikibooks.dart';
import '../tool/src/recipe_build.dart';

const _mapYaml = '''
units:
  mass: {g: 1, grams: 1, kg: 1000, oz: 28.35, lb: 453.6, pound: 453.6}
  volume_ml: {ml: 1, l: 1000, dl: 100, cup: 240, cups: 240, tbsp: 15, tablespoons: 15, tsp: 5, teaspoon: 5, lingura: 15, linguri: 15}
  count: {piece: piece, clove: clove, cloves: clove, can: can, cans: can, pinch: pinch, bunch: bunch}
descriptors: [chopped, large, small, finely, fresh, dried, tocata]
foods:
  - {id: onion, names: [onion, onions, ceapa, cebula], ro: ceapă, en: onion, ciqual: 20034, taxon: onion, shop: onion, per: {piece: 110}, density: 0.67}
  - {id: garlic, names: [garlic, garlic cloves, usturoi, czosnek], ro: usturoi, en: garlic, ciqual: 11000, taxon: garlic, shop: garlic, per: {clove: 5, piece: 5}}
  - {id: oil, names: [olive oil, oil, ulei, olej], ro: ulei, en: oil, ciqual: 17270, taxon: olive-oil, shop: olive-oil, density: 0.92}
  - {id: lentils, names: [lentils, red lentils, linte, soczewica], ro: linte, en: lentils, ciqual: 20535, taxon: red-lentils, shop: red-lentils, density: 0.8}
  - {id: tomatoes, names: [chopped tomatoes, tinned chopped tomatoes, rosii], ro: roșii, en: tomatoes, ciqual: 20137, taxon: tomato, shop: canned-tomatoes, per: {can: 400}, density: 1.0}
  - {id: spaghetti, names: [spaghetti, pasta], ro: paste, en: pasta, ciqual: 9810, taxon: dried-pasta, shop: dried-pasta}
  - {id: salt, names: [salt, sare, sol], ro: sare, en: salt, ciqual: 11017, taxon: null, shop: salt, per: {pinch: 0.4}, taste_g: 1.5}
  - {id: pepper, names: [pepper, black pepper, piper, pieprz], ro: piper, en: pepper, ciqual: 11015, taxon: black-pepper, shop: black-pepper, taste_g: 0.2}
  - {id: salt-and-pepper, names: [salt and pepper], ro: sare și piper, en: salt and pepper, expands: [salt, pepper]}
  - {id: water, names: [water, apa, woda], ro: apă, en: water, ciqual: 18066, taxon: null, shop: null, density: 1.0, taste_g: 0}
  - {id: lime, names: [lime], ro: lime, en: lime, ciqual: 13009, taxon: lime, shop: lemon, availability: big-cities, per: {piece: 60}}
''';

void main() {
  final map = IngredientMap.parse(_mapYaml);

  group('ingredient lines', () {
    ParsedLine p(String s) => parseIngredientLine(s, map.units);

    test('amount, unit and name in the usual orders', () {
      expect(
        [p('2 cups red lentils').quantity, p('2 cups red lentils').unit, p('2 cups red lentils').name],
        [2, 'cups', 'red lentils'],
      );
      expect(p('1 1/2 cup lentils').quantity, 1.5);
      expect(p('½ teaspoon salt').quantity, 0.5);
      expect(p('4-6 garlic cloves').quantity, 5);
      expect(p('500g spaghetti').unit, 'g');
      expect(p('Lentils, 2 cups').name, 'Lentils');
      expect(p('Water *3 dl*').quantity, 3);
      expect(p('Water *3 dl*').name, 'Water');
      expect(p('o ceapă').quantity, 1);
    });

    test('a metric amount in brackets or after a slash wins over a US one', () {
      final a = p('1 pound (500g) spaghetti');
      expect([a.quantity, a.unit, a.name], [500, 'g', 'spaghetti']);
      final b = p('32 oz / 950ml water');
      expect([b.quantity, b.unit], [950, 'ml']);
      // A bracket that is a condition, not the amount, is ignored.
      expect(p('400g lentils (500g if dry)').quantity, 400);
    });

    test('can sizes and "2 x 400g" become grams', () {
      final a = p('2 x 400g tinned chopped tomatoes');
      expect([a.quantity, a.unit, a.name], [800, 'g', 'chopped tomatoes']);
      final b = p('1 15oz can chopped tomatoes');
      expect(b.quantity, closeTo(425.25, 0.01));
    });

    test('"T" is a tablespoon and "t" a teaspoon', () {
      expect(p('2T oil').unit, 'tbsp');
      expect(p('1t salt').unit, 'tsp');
    });

    test('optional notes and "juice of" lines', () {
      expect(p('(optional) 1 tsp pepper').optional, isTrue);
      expect(p('(optional) 1 tsp pepper').quantity, 1);
      expect(p('juice of 1 lemon').name, 'lemon juice');
      expect(p('8 cups water + 2 cups water').quantity, 8);
      expect(splitCombinedLine('8 cups broth + 2 cups water'), ['8 cups broth', '2 cups water']);
    });
  });

  group('mapping and grams', () {
    List<MappedLine> m(List<String> lines, {int servings = 4}) =>
        mapLines([for (final l in lines) parseIngredientLine(l, map.units)], map, servings);

    test('exact names only, after folding and dropping descriptor words; no fuzzy match', () {
      expect(map.find('Ceapă tocată')?.id, 'onion');
      expect(map.find('2 large onions'.substring(2))?.id, 'onion');
      expect(map.find('Thyme or Oregano'), isNull);
      expect(map.find('olive oil or butter')?.id, 'oil');
      expect(map.find('onnion'), isNull);
    });

    test('grams from mass, volume (density) and counted units', () {
      final lines = m(['200 g lentils', '1 cup red lentils', '2 tablespoons olive oil', '3 garlic cloves', '1 onion']);
      expect(lines.map((l) => l.grams), [200, closeTo(192, 0.01), closeTo(27.6, 0.01), 15, 110]);
      expect(lines.map((l) => l.measureUnit), ['g', 'cup', 'tbsp', 'piece', 'piece']);
      expect(lines.every((l) => l.problem == null), isTrue);
    });

    test('"to taste" only for seasonings, sized per serving; combined lines expand', () {
      final lines = m(['salt and pepper', 'onion'], servings: 4);
      expect(lines.map((l) => l.entry?.id), ['salt', 'pepper', 'onion']);
      expect(lines[0].grams, 6);
      expect(lines[2].problem, 'no amount for "onion"');
    });

    test('an unmapped line is a problem, unless it is optional (then it is left out)', () {
      final lines = m(['100 g chorizo', '50 g chorizo (optional)']);
      expect(lines[0].problem, 'unmapped: "chorizo"');
      expect(lines[1].problem, startsWith('optional, unmapped (left out)'));
    });

    test('the map refuses a name listed for two foods', () {
      expect(
        () => IngredientMap.parse(_mapYaml.replaceFirst('names: [garlic,', 'names: [onion, garlic,')),
        throwsA(isA<ImportError>()),
      );
    });
  });

  group('quality filter', () {
    Candidate c(String id, List<String> lines, {List<String>? steps, String? signal = 'editor-curated'}) => Candidate(
      id: id,
      title: id,
      lang: 'en',
      sourceName: 'test',
      url: 'https://example.org/$id',
      licence: 'Unlicense',
      credit: 'test',
      signal: signal,
      signalNote: signal == null ? '' : 'curated',
      servings: 4,
      minutes: 30,
      lines: mapLines([for (final l in lines) parseIngredientLine(l, map.units)], map, 4),
      steps:
          steps ??
          ['Chop the onion and the garlic.', 'Fry them gently in the oil.', 'Add the lentils and simmer them well.'],
    );

    test('a complete recipe passes', () {
      expect(qualityProblems(c('soup', ['1 onion', '200 g lentils', '1 tbsp olive oil', 'salt'])), isEmpty);
    });

    test('missing amounts, short steps, no signal and unmapped ingredients fail', () {
      final problems = qualityProblems(
        c('bad', ['onion', '100 g chorizo'], steps: ['Cook.', 'Eat it all up now please.'], signal: null),
      );
      expect(problems, contains('no amount for "onion"'));
      expect(problems, contains('unmapped: "chorizo"'));
      expect(problems, contains('fewer than 3 real steps (1)'));
      expect(problems, contains('no quality signal'));
    });

    test('an ingredient not sold everywhere in Romania fails', () {
      expect(qualityProblems(c('lime-soup', ['1 onion', '1 lime'])), contains(startsWith('not sold everywhere')));
    });

    test('a near-duplicate of a kept recipe fails', () {
      final a = c('soup-a', ['1 onion', '200 g lentils', '1 tbsp olive oil']);
      final b = c('soup-b', ['2 onions', '300 g lentils', '2 tbsp olive oil']);
      expect(qualityProblems(b, kept: [a]), contains(startsWith('near-duplicate of soup-a')));
      expect(jaccard({'a', 'b'}, {'b', 'c'}), closeTo(1 / 3, 1e-9));
    });

    test('the draft YAML carries the source fields and the verdict', () {
      final yaml = candidateYaml(c('soup', ['1 onion', '200 g lentils']), problems: const []);
      expect(yaml, contains('licence: Unlicense'));
      expect(yaml, contains('food: ciqual:20034'));
      expect(yaml, contains('# Quality filter: passed.'));
    });
  });

  group('based.cooking', () {
    const md = '''---
title: "Test lentil soup"
tags: ['soup', 'lentils']
date: 2021-03-21
author: someone
---

Intro text.

- ⏲️ Prep time: 10 min
- 🍳 Cook time: 1 hr 20 min
- 🍽️ Servings: 4

## Ingredients

- 1 [onion](/onion)
- 200 g lentils
- salt

## Directions

1. Chop the onion finely.
2. Fry it gently in a pot.
3. Add the lentils and water and simmer.
''';

    test('parses front matter, times, servings, ingredients and steps', () {
      final r = parseBasedCooking('test-soup', md);
      expect(r.title, 'Test lentil soup');
      expect(r.date, '2021-03-21');
      expect(r.author, 'someone');
      expect(r.tags, ['soup', 'lentils']);
      expect(r.servings, 4);
      expect(r.minutes, 90);
      expect(r.ingredients, ['1 [onion](/onion)', '200 g lentils', 'salt']);
      expect(r.steps, hasLength(3));
    });

    test('becomes an Unlicense candidate with an editor-curated signal that passes', () {
      final cand = basedCookingCandidate(parseBasedCooking('test-soup', md), map);
      expect(cand.licence, 'Unlicense');
      expect(cand.signal, 'editor-curated');
      expect(cand.signalNote, contains('since 2021-03-21'));
      expect(cand.url, 'https://based.cooking/test-soup/');
      expect(qualityProblems(cand), isEmpty);
    });

    test('parseMinutes reads hours and minutes', () {
      expect(parseMinutes('1 hour 20 min'), 80);
      expect(parseMinutes('≈ 30 min'), 30);
      expect(parseMinutes('2 to 4 hours'), 120);
      expect(parseMinutes('soon'), isNull);
    });
  });

  group('open-recipe-corpus', () {
    final recipes = [
      {
        'id': 'plwb:1',
        'servings': 4,
        'time_min': {'prep': 10, 'cook': 30},
        'ingredients': [
          {'qty': 200, 'unit': 'g'},
          {'qty': 1, 'unit': 'pcs'},
          {'qty': null, 'unit': 'to_taste'},
        ],
        'provenance': {
          'source': 'pl-wikibooks',
          'url': 'https://pl.wikibooks.org/wiki/X',
          'history_url': 'https://pl.wikibooks.org/w/index.php?curid=1&action=history',
          'revision': 123,
          'attribution': 'Autorzy Wikibooks',
          'license': 'CC-BY-SA-4.0',
        },
      },
      {
        'id': 'plws:2',
        'servings': 2,
        'ingredients': <Object>[],
        'provenance': {'source': 'pl-wikisource', 'url': 'u', 'license': 'CC-BY-SA-4.0'},
      },
    ].map(jsonEncode).join('\n');
    final texts = [
      {
        'id': 'plwb:1',
        'name': 'Zupa testowa',
        'ingredients': [
          {'name': 'soczewica'},
          {'name': 'cebula'},
          {'name': 'sól'},
        ],
        'steps': [
          'Opłucz soczewicę dokładnie w zimnej wodzie.',
          'Pokrój cebulę w drobną kostkę.',
          'Gotuj wszystko razem do miękkości.',
        ],
      },
    ].map(jsonEncode).join('\n');

    test('joins amounts and Polish text, Wikibooks records only', () {
      final parsed = parseCorpus(recipes, texts);
      expect(parsed.map((r) => r.id), ['plwb:1']);
      final r = parsed.single;
      expect(r.minutes, 40);
      expect(r.lines.map((l) => l.name), ['soczewica', 'cebula', 'sól']);
      expect(r.lines[2].quantity, isNull);
    });

    test('becomes a CC BY-SA candidate linked to the exact revision', () {
      final cand = corpusCandidate(parseCorpus(recipes, texts).single, map);
      expect(cand.licence, 'CC-BY-SA-4.0');
      expect(cand.url, 'https://pl.wikibooks.org/w/index.php?oldid=123');
      expect(cand.credit, contains('CC BY-SA 4.0'));
      expect(cand.id, 'pl-zupa-testowa');
      expect(qualityProblems(cand), isEmpty);
    });
  });

  group('Romanian Wikibooks', () {
    const page = '''{{Navigare CarteDeBucate}}
{{Infocaseta Rețetă
|timp_pregătire = 1 h 30 min
}}
== Ingrediente ==
*2 linguri ulei
*o ceapă
*200 g linte
*sare
== Mod de preparare ==
*Se toacă ceapa foarte mărunt.
*Se călește ceapa în ulei până devine aurie.
*Se adaugă lintea, apa și sarea și se fierbe bine.
[[Categorie:Bucătărie românească]]
''';

    test('parses sections, list lines and the infobox time', () {
      final r = parseWikiRecipe('Carte de bucate:Linte', page);
      expect(r.title, 'Linte');
      expect(r.ingredients, ['2 linguri ulei', 'o ceapă', '200 g linte', 'sare']);
      expect(r.steps, hasLength(3));
      expect(r.minutes, 90);
    });

    test('becomes a CC BY-SA candidate whose note quotes the page history', () {
      final cand = wikiCandidate(
        parseWikiRecipe('Carte de bucate:Linte', page),
        map,
        history: const PageHistory(revisionId: 77, edits: 5, editors: 3, since: '2008-01-02'),
      );
      expect(cand.url, 'https://ro.wikibooks.org/w/index.php?oldid=77');
      expect(cand.signalNote, contains('since 2008-01-02: 5 edits by 3 editors'));
      expect(cand.lines.map((l) => l.grams), [closeTo(27.6, 0.01), 110, 200, 6]);
      expect(qualityProblems(cand), isEmpty);
    });

    test('pages flagged as copied from elsewhere are skipped', () {
      expect(copiedFlag('{{copyvio}}\n== Ingrediente =='), contains('copyvio'));
      expect(copiedFlag('Rețetă preluată de pe un forum.'), contains('preluat'));
      expect(copiedFlag('Sursa: http://example.org/reteta'), isNotNull);
      expect(copiedFlag(page), isNull);
    });

    test('stripWiki removes links, templates and markup', () {
      expect(stripWiki("'''Ceapa''' [[Carte de bucate:Ceapă|ceapă]] {{x}}"), 'Ceapa ceapă');
    });

    test('the page history gives edits, distinct editors and the first edit date', () {
      final h = parseHistory(
        '{"query":{"pages":[{"revisions":[{"user":"a","timestamp":"2007-04-23T10:00:00Z"},'
        '{"user":"b","timestamp":"2010-01-01T00:00:00Z"},{"user":"a","timestamp":"2011-01-01T00:00:00Z"}]}]}}',
        9,
      );
      expect([h.revisionId, h.edits, h.editors, h.since], [9, 3, 2, '2007-04-23']);
    });
  });

  group('private output guard', () {
    test('refuses a path inside the repository or any git working tree', () {
      final repo = findRepoRoot()!;
      expect(() => refuseRepoPath('$repo/app/assets/private/x.json', repoRoot: repo), throwsA(isA<ImportError>()));
      expect(() => refuseRepoPath('$repo/knowledge/recipes/by-sa', repoRoot: repo), throwsA(isA<ImportError>()));
      final tmp = Directory.systemTemp.createTempSync('nouri-guard-');
      addTearDown(() => tmp.deleteSync(recursive: true));
      expect(() => refuseRepoPath('${tmp.path}/out', repoRoot: repo), returnsNormally);
      Directory('${tmp.path}/.git').createSync();
      expect(() => refuseRepoPath('${tmp.path}/out/pack.json'), throwsA(isA<ImportError>()));
    });

    test('writeCandidates refuses a private draft folder inside the repo', () {
      final repo = findRepoRoot()!;
      expect(
        () => writeCandidates('$repo/knowledge/recipes/drafts', const [], private: true, repoRoot: repo),
        throwsA(isA<ImportError>()),
      );
      expect(Directory('$repo/knowledge/recipes/drafts').existsSync(), isFalse);
    });
  });

  group('private recipe pack tool', () {
    final repo = findRepoRoot()!;
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('nouri-pack-'));
    tearDown(() => tmp.deleteSync(recursive: true));

    String bySaRecipe(String licence) =>
        File('$repo/knowledge/recipes/open/lentejas.yaml')
            .readAsStringSync()
            .replaceFirst('id: lentejas', 'id: by-sa-lentejas')
            .replaceFirst('licence: Unlicense', 'licence: $licence')
            .replaceFirst(RegExp(r'credit: ".*"'), 'credit: "Test authors, CC BY-SA 4.0"');

    test('builds a private pack outside the repo from share-alike recipes', () {
      final source = Directory('${tmp.path}/by-sa')..createSync();
      File('${source.path}/by-sa-lentejas.yaml').writeAsStringSync(bySaRecipe('CC-BY-SA-4.0'));
      File('${source.path}/NOTICE.md').writeAsStringSync('These recipe files are CC BY-SA 4.0.');
      final out = '${tmp.path}/packs/pack.json';
      expect(buildPrivatePack(repo: repo, source: source.path, out: out), 1);
      final pack = RecipePack.fromJson(jsonDecode(File(out).readAsStringSync()) as Map<String, dynamic>);
      expect(pack.isPrivate, isTrue);
      expect(pack.notice, contains('CC BY-SA 4.0'));
      expect(pack.recipes.keys, ['by-sa-lentejas']);
    });

    test('a main meal under 250 kcal or above 3 g salt a serving becomes a side in the pack, and is reported', () {
      final source = Directory('${tmp.path}/by-sa')..createSync();
      // Lentejas: 228 kcal a serving, so as a dinner it is too light.
      File('${source.path}/by-sa-lentejas.yaml')
          .writeAsStringSync(bySaRecipe('CC-BY-SA-4.0').replaceFirst('meals: [side]', 'meals: [dinner, lunch]'));
      // Lenten chili (591 kcal, 2.8 g salt a serving) with 20 g of salt added: too salty.
      File('${source.path}/by-sa-lenten-chili.yaml').writeAsStringSync(
        File('$repo/knowledge/recipes/open/lenten-chili.yaml')
            .readAsStringSync()
            .replaceFirst('id: lenten-chili', 'id: by-sa-lenten-chili')
            .replaceFirst(RegExp(r'licence: \S+'), 'licence: CC-BY-SA-4.0')
            .replaceFirst(RegExp(r'credit: ".*"'), 'credit: "Test authors, CC BY-SA 4.0"')
            .replaceFirst(
              'ingredients:\n',
              'ingredients:\n  - {food: ciqual:11017, taxon: null, shop: salt, g: 20, measure: {value: 20, unit: g}, '
                  'name: {ro: "sare", en: "salt"}, optional: false}\n',
            ),
      );
      // Lenten chili as written: a fine main meal, kept.
      File('${source.path}/by-sa-chili-kept.yaml').writeAsStringSync(
        File('$repo/knowledge/recipes/open/lenten-chili.yaml')
            .readAsStringSync()
            .replaceFirst('id: lenten-chili', 'id: by-sa-chili-kept')
            .replaceFirst(RegExp(r'licence: \S+'), 'licence: CC-BY-SA-4.0')
            .replaceFirst(RegExp(r'credit: ".*"'), 'credit: "Test authors, CC BY-SA 4.0"'),
      );
      File('${source.path}/NOTICE.md').writeAsStringSync('These recipe files are CC BY-SA 4.0.');
      final out = '${tmp.path}/packs/pack.json';
      final retagged = <String>[];
      expect(buildPrivatePack(repo: repo, source: source.path, out: out, retagged: retagged), 3);
      expect(retagged, hasLength(2));
      expect(retagged.join('\n'), contains('by-sa-lentejas (dinner, lunch → side: 228 kcal a serving, under 250)'));
      expect(retagged.join('\n'), contains('by-sa-lenten-chili'));
      expect(retagged.join('\n'), contains('g salt a serving, above 3.0 g'));
      final pack = RecipePack.fromJson(jsonDecode(File(out).readAsStringSync()) as Map<String, dynamic>);
      expect(pack.recipes['by-sa-lentejas']!.meals, [MealType.side]);
      expect(pack.recipes['by-sa-lentejas']!.source.changes.last, contains('a side dish, not a main meal'));
      expect(pack.recipes['by-sa-lenten-chili']!.meals, isNot(contains(MealType.dinner)));
      expect(pack.recipes['by-sa-chili-kept']!.meals, contains(MealType.dinner));
      // The private store's files are not changed.
      expect(File('${source.path}/by-sa-lentejas.yaml').readAsStringSync(), contains('meals: [dinner, lunch]'));
    });

    test('refuses an output path inside the repo', () {
      final source = Directory('${tmp.path}/by-sa')..createSync();
      File('${source.path}/NOTICE.md').writeAsStringSync('x');
      expect(
        () => buildPrivatePack(repo: repo, source: source.path, out: '$repo/app/assets/private/pack.json'),
        throwsA(isA<ImportError>()),
      );
    });

    test('refuses a permissive recipe (it belongs in knowledge/recipes/open) and a missing NOTICE', () {
      final source = Directory('${tmp.path}/by-sa')..createSync();
      File('${source.path}/by-sa-lentejas.yaml').writeAsStringSync(bySaRecipe('Unlicense'));
      expect(
        () => buildPrivatePack(repo: repo, source: source.path, out: '${tmp.path}/p.json'),
        throwsA(isA<RecipeBuildError>()),
      );
      File('${source.path}/NOTICE.md').writeAsStringSync('x');
      expect(
        () => buildPrivatePack(repo: repo, source: source.path, out: '${tmp.path}/p.json'),
        throwsA(isA<RecipeBuildError>()),
      );
    });

    test('the public build refuses a share-alike recipe in knowledge/recipes/open', () {
      final table = FoodTable.fromJson(
        jsonDecode(File('$repo/app/assets/data/foods.json').readAsStringSync()) as Map<String, dynamic>,
      );
      final shop = buildShop(File('$repo/knowledge/shop/classes.yaml').readAsStringSync());
      final f = File('${tmp.path}/by-sa-lentejas.yaml')..writeAsStringSync(bySaRecipe('CC-BY-SA-4.0'));
      expect(
        () => checkRecipes(readRecipeDir(f.parent.path), table: table, shopIds: shop.ids, publicOnly: true),
        throwsA(isA<RecipeBuildError>().having((e) => e.errors.join(), 'errors', contains('not permissive'))),
      );
    });
  });
}

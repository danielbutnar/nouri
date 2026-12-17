// Independent review of the recipes core (decision 0008, phase 3 done
// criterion 2). Each test pins a defect the review found or an edge case the
// first tests did not cover:
// - stock lines (chicken, beef) carried the whole-chicken id, so the celery of
//   a stock cube was not declared;
// - alcohol (0003: no alcohol in pregnancy) and rare / raw meat or fish steps
//   were not computed hazards, only hand-set;
// - a household measure could carry any weight (1 kg of salt as "1 tsp");
// - a symbolic link from the private store into a git working tree got past
//   the private-output guard;
// - a Food.com recipe (no licence, private use only) could not be written in
//   the schema at all, so it could never reach a private pack.

import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

import '../tool/build_private_recipes.dart';
import '../tool/recipes/src/import_common.dart' show ImportError, IngredientMap, findRepoRoot, refuseRepoPath;
import '../tool/src/recipe_build.dart';

final _repo = findRepoRoot()!;

FoodTable _foods() => FoodTable.fromJson(
  jsonDecode(File('$_repo/app/assets/data/foods.json').readAsStringSync()) as Map<String, dynamic>,
);

Set<String> _shopIds() => buildShop(File('$_repo/knowledge/shop/classes.yaml').readAsStringSync()).ids;

/// A committed recipe as a plain map, to change one field at a time.
Map<String, Object?> _open(String id) =>
    readRecipeDir('$_repo/knowledge/recipes/open')
        .firstWhere((f) => f.stem == id)
        .map
        .map((k, v) => MapEntry(k, jsonDecode(jsonEncode(v))));

CatalogRecipe _recipe(Map<String, Object?> map) => CatalogRecipe.fromMap(map);

void main() {
  final table = _foods();
  final shops = _shopIds();
  final tax = FoodTaxonomy.standard;

  group('stock declares the celery of a stock cube', () {
    test('chicken and beef stock are meat with celery in the food list', () {
      for (final id in ['chicken-stock', 'beef-stock']) {
        expect(tax.contains(id), isTrue, reason: id);
        expect(tax.allergensOf(id), contains(Allergen.celery), reason: id);
        expect(tax.topGroup(id).id, 'meat', reason: id);
      }
    });

    test('every committed recipe with a stock line declares celery and is not a fast dish', () {
      for (final f in readRecipeDir('$_repo/knowledge/recipes/open')) {
        final r = _recipe(f.map);
        final stock = r.ingredients.where((i) => i.shop == 'stock-cube').toList();
        if (stock.isEmpty) continue;
        expect(recipeAllergens(r, table), contains(Allergen.celery), reason: r.id);
        for (final line in stock) {
          expect(line.taxon, isNot('whole-chicken'), reason: '${r.id}: ${line.name.en}');
        }
        if (stock.any((i) => i.taxon == 'chicken-stock' || i.taxon == 'beef-stock')) {
          expect(fastFit(r, table), FastType.none, reason: r.id);
        }
      }
    });

    test('the ingredient map gives every stock a food-list id that carries celery', () {
      final map = IngredientMap.parse(File('$_repo/knowledge/recipes/ingredient_map.yaml').readAsStringSync());
      for (final name in ['chicken stock', 'beef stock', 'vegetable stock', 'supa de pui', 'rosol']) {
        final entry = map.find(name);
        expect(entry, isNotNull, reason: name);
        expect(tax.allergensOf(entry!.taxon!), contains(Allergen.celery), reason: name);
      }
      expect(map.find('beef stock')!.taxon, 'beef-stock');
    });
  });

  group('pregnancy: alcohol and undercooked meat or fish (0003)', () {
    test('wine or beer in a recipe is an alcohol hazard, from the food list and from the food value', () {
      final traybake = _recipe(_open('lemon-and-oregano-chicken-traybake'));
      expect(pregnancyHazards(traybake, table), contains(PregnancyHazard.alcohol));
      final crepes = _recipe(_open('french-crepes'));
      expect(pregnancyHazards(crepes, table), contains(PregnancyHazard.alcohol));
      // The same wine line without its food-list id is still caught by the alcohol in the food.
      final map = _open('lemon-and-oregano-chicken-traybake');
      for (final i in map['ingredients']! as List) {
        if ((i as Map)['taxon'] == 'cooking-wine') i['taxon'] = null;
      }
      expect(pregnancyHazards(_recipe(map), table), contains(PregnancyHazard.alcohol));
    });

    test('a recipe with wine marked pregnancy-safe fails the check', () {
      final map = _open('lemon-and-oregano-chicken-traybake')..['pregnancy_safe'] = true;
      expect(checkRecipe(_recipe(map), table, shopClasses: shops), contains(contains('alcohol')));
    });

    test('a rare or raw meat or fish step is a hazard; "cooked through" is not', () {
      final map = _open('schnitzel');
      expect(pregnancyHazards(_recipe(map), table), isNot(contains(PregnancyHazard.undercookedMeatOrFish)));
      final steps = map['steps']! as List;
      (steps.last as Map)['en'] = 'Serve the steak rare, with lemon.';
      expect(pregnancyHazards(_recipe(map), table), contains(PregnancyHazard.undercookedMeatOrFish));
      (steps.last as Map)['en'] = 'Serve with lemon.';
      (steps.last as Map)['ro'] = 'Servește carnea în sânge.';
      expect(pregnancyHazards(_recipe(map), table), contains(PregnancyHazard.undercookedMeatOrFish));
    });
  });

  group('plausible amounts', () {
    List<String> withLine(String recipeId, int index, {num? g, num? value, String? unit}) {
      final map = _open(recipeId);
      final line = (map['ingredients']! as List)[index] as Map;
      if (g != null) line['g'] = g;
      final measure = line['measure'] as Map;
      if (value != null) measure['value'] = value;
      if (unit != null) measure['unit'] = unit;
      return checkRecipe(_recipe(map), table, shopClasses: shops);
    }

    int saltLine(String id) => (_open(id)['ingredients']! as List).indexWhere((i) => (i as Map)['shop'] == 'salt');

    test('1 kg of salt written as 1 tsp fails', () {
      final i = saltLine('pilaf');
      expect(withLine('pilaf', i, g: 1000, value: 1, unit: 'tsp'), contains(contains('1.0 tsp cannot weigh 1000')));
    });

    test('1 kg of salt written in grams fails on salt per serving', () {
      final i = saltLine('pilaf');
      expect(withLine('pilaf', i, g: 1000, value: 1000, unit: 'g'), contains(contains('salt:')));
    });

    test('a pinch of 20 g, a clove of 200 g and a tbsp of 100 g fail; the committed amounts pass', () {
      final i = saltLine('shakshouka');
      expect(withLine('shakshouka', i, g: 20, value: 1, unit: 'pinch'), isNotEmpty);
      final garlic = (_open('aglio-e-olio')['ingredients']! as List).indexWhere(
        (l) => ((l as Map)['measure'] as Map)['unit'] == 'clove',
      );
      expect(withLine('aglio-e-olio', garlic, g: 200), contains(contains('clove cannot weigh')));
      final oil = (_open('pilaf')['ingredients']! as List).indexWhere((l) => (l as Map)['shop'] == 'sunflower-oil');
      expect(withLine('pilaf', oil, g: 100, value: 1, unit: 'tbsp'), contains(contains('tbsp cannot weigh')));
      for (final f in readRecipeDir('$_repo/knowledge/recipes/open')) {
        expect(checkRecipe(_recipe(f.map), table, shopClasses: shops), isEmpty, reason: f.stem);
      }
    });

    test('servings wrong by a factor (a pot of 10 written as 1 serving) fails on energy', () {
      final map = _open('shepherds-pie')..['servings'] = 1;
      expect(checkRecipe(_recipe(map), table, shopClasses: shops), contains(contains('energy:')));
    });
  });

  group('private output guard', () {
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('nouri-guard-'));
    tearDown(() => tmp.deleteSync(recursive: true));

    test('a symbolic link from outside into a git working tree is refused', () {
      final work = Directory('${tmp.path}/work')..createSync();
      Directory('${work.path}/.git').createSync();
      Directory('${work.path}/sub').createSync();
      final link = Link('${tmp.path}/private')..createSync('${work.path}/sub');
      expect(() => refuseRepoPath('${link.path}/packs/pack.json'), throwsA(isA<ImportError>()));
      expect(() => refuseRepoPath('${link.path}/pack.json'), throwsA(isA<ImportError>()));
    });

    test('a symbolic link into the repository is refused, a plain private folder is not', () {
      final link = Link('${tmp.path}/into-repo')..createSync('$_repo/app/assets');
      expect(() => refuseRepoPath('${link.path}/private/p.json', repoRoot: _repo), throwsA(isA<ImportError>()));
      expect(() => refuseRepoPath('${tmp.path}/private/packs/p.json', repoRoot: _repo), returnsNormally);
    });

    test('".." cannot climb back into the repository', () {
      expect(
        () => refuseRepoPath('${tmp.path}/../../${_repo.substring(1)}/x.json', repoRoot: _repo),
        throwsA(isA<ImportError>()),
      );
    });
  });

  group('licence lanes', () {
    test(
      'a Food.com recipe (no licence) is valid in the schema, refused by a public file, loaded by a private pack',
      () {
        final map = _open('lentejas');
        (map['source']! as Map)
          ..['licence'] = 'LicenseRef-none-private-use'
          ..['credit'] = 'Food.com recipe 1; no licence: private use only (0008)';
        map['id'] = 'foodcom-1';
        expect(recipeSchemaErrors(map), isEmpty);
        final r = _recipe(map);
        expect(r.source.isPermissive, isFalse);
        expect(r.source.isPrivateUse, isTrue);
        Map<String, dynamic> pack(bool private) => {
          'format': recipeFormat,
          'private': private,
          'notice': 'Food.com: private use only.',
          'recipes': [map],
        };
        expect(() => RecipePack.fromJson(pack(false)), throwsFormatException);
        expect(RecipePack.fromJson(pack(true)).recipes.keys, ['foodcom-1']);
      },
    );

    test('the private pack tool builds a Food.com recipe outside the repo', () {
      final tmp = Directory.systemTemp.createTempSync('nouri-foodcom-');
      addTearDown(() => tmp.deleteSync(recursive: true));
      final text = File('$_repo/knowledge/recipes/open/lentejas.yaml')
          .readAsStringSync()
          .replaceFirst('id: lentejas', 'id: foodcom-1')
          .replaceFirst('licence: Unlicense', 'licence: LicenseRef-none-private-use')
          .replaceFirst(RegExp(r'credit: ".*"'), 'credit: "Food.com recipe 1; private use only"');
      File('${tmp.path}/foodcom-1.yaml').writeAsStringSync(text);
      File('${tmp.path}/NOTICE.md').writeAsStringSync('Food.com: no licence, private use only.');
      expect(buildPrivatePack(repo: _repo, source: tmp.path, out: '${tmp.path}/out/pack.json'), 1);
    });

    test('the committed public file holds only permissive recipes and says it is not private', () {
      final json = jsonDecode(File('$_repo/app/assets/data/recipes.json').readAsStringSync()) as Map<String, dynamic>;
      expect(json['private'], isFalse);
      final pack = RecipePack.fromJson(json);
      for (final r in pack.recipes.values) {
        expect(r.source.isPermissive, isTrue, reason: r.id);
      }
    });

    test('nothing under knowledge/ or app/assets/ names a share-alike or unlicensed source as its licence', () {
      final bad = RegExp(r'licence:\s*(CC-BY-SA|LicenseRef-none)|"licence":"(CC-BY-SA|LicenseRef-none)');
      for (final dir in ['knowledge', 'app/assets']) {
        for (final f in Directory('$_repo/$dir').listSync(recursive: true).whereType<File>()) {
          if (!(f.path.endsWith('.yaml') || f.path.endsWith('.json'))) continue;
          expect(bad.hasMatch(f.readAsStringSync()), isFalse, reason: f.path);
        }
      }
    });
  });
}

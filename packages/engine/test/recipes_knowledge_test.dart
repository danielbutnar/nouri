// CI check of the recipe knowledge (phase 3 done criterion 2): every recipe
// YAML in knowledge/recipes is valid and consistent with the food table, the
// food list and the shopping classes; the ingredient map points only at real
// foods, food-list ids and classes; nothing share-alike is in the repo; and the
// compiled app/assets/data/recipes.json and shop.json equal a fresh compile.

import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../tool/recipes/src/import_common.dart';
import '../tool/src/recipe_build.dart';

const _repo = '../..';

void main() {
  final table = FoodTable.fromJson(
    jsonDecode(File('$_repo/app/assets/data/foods.json').readAsStringSync()) as Map<String, dynamic>,
  );
  final shop = buildShop(File('$_repo/knowledge/shop/classes.yaml').readAsStringSync());
  final files = readRecipeDir('$_repo/knowledge/recipes/open');

  group('knowledge/recipes/open', () {
    test('holds the launch batch: at least 25 permissive recipes', () {
      expect(files.length, greaterThanOrEqualTo(25));
    });

    for (final f in files) {
      test('${f.stem} passes the schema and every consistency check', () {
        expect(recipeSchemaErrors(f.map), isEmpty);
        final recipe = CatalogRecipe.fromMap(f.map);
        expect(recipe.id, f.stem);
        expect(recipe.source.isPermissive, isTrue, reason: 'only permissive licences may be committed');
        expect(checkRecipe(recipe, table, shopClasses: shop.ids), isEmpty);
        expect(recipe.steps.length, greaterThanOrEqualTo(3));
        expect(recipe.quality.note, isNotEmpty);
      });
    }

    test('dinners come first: most recipes suit dinner, and fast-day dishes are present', () {
      final recipes = [for (final f in files) CatalogRecipe.fromMap(f.map)];
      expect(recipes.where((r) => r.meals.contains(MealType.dinner)).length, greaterThan(recipes.length / 2));
      expect(recipes.where((r) => r.fast != FastType.none), isNotEmpty);
      expect(recipes.where((r) => r.fast == FastType.strict), isNotEmpty);
    });

    test('no near-duplicates: no shared title and no ingredient overlap at the import filter\'s 0.8', () {
      // The filter's rule 6 (README "The import filter"), applied to the whole committed set, not only within one
      // import run: batches drafted by hand or in parallel never went through one shared run.
      final recipes = [for (final f in files) CatalogRecipe.fromMap(f.map)];
      final found = <String>[];
      for (var i = 0; i < recipes.length; i++) {
        for (var j = i + 1; j < recipes.length; j++) {
          final a = recipes[i], b = recipes[j];
          final sim = jaccard(
            {for (final g in a.ingredients) '${g.food}'},
            {for (final g in b.ingredients) '${g.food}'},
          );
          final sameTitle =
              normaliseName(a.name.en) == normaliseName(b.name.en) ||
              normaliseName(a.name.ro) == normaliseName(b.name.ro);
          if (sameTitle || sim >= 0.8) found.add('${a.id} ~ ${b.id} (${sim.toStringAsFixed(2)})');
        }
      }
      expect(found, isEmpty);
    });

    test('every recipe is credited in open/NOTICE.md', () {
      final notice = File('$_repo/knowledge/recipes/open/NOTICE.md').readAsStringSync();
      for (final f in files) {
        expect(notice, contains('`${f.stem}`'), reason: '${f.stem} has no credit line');
      }
    });

    test('no recipe file outside open/, and no share-alike licence anywhere in knowledge/', () {
      for (final f in Directory('$_repo/knowledge').listSync(recursive: true).whereType<File>()) {
        if (!f.path.endsWith('.yaml')) continue;
        final text = f.readAsStringSync();
        expect(text.contains(RegExp(r'licence:\s*CC-BY-SA')), isFalse, reason: '${f.path} is share-alike');
        if (f.path.contains('/knowledge/recipes/') && !f.path.endsWith('ingredient_map.yaml')) {
          expect(f.path, contains('/knowledge/recipes/open/'));
        }
      }
    });
  });

  group('compiled assets', () {
    test('recipes.json and shop.json equal a fresh compile', () {
      final built = buildPublicRecipes(_repo);
      expect(
        built.recipesJson == File('$_repo/app/assets/data/recipes.json').readAsStringSync(),
        isTrue,
        reason: 'app/assets/data/recipes.json is stale: run dart run tool/build_recipes.dart',
      );
      expect(
        built.shopJson == File('$_repo/app/assets/data/shop.json').readAsStringSync(),
        isTrue,
        reason: 'app/assets/data/shop.json is stale: run dart run tool/build_recipes.dart',
      );
    });

    test('recipes.json loads as a public pack and carries the computed tags', () {
      final json = jsonDecode(File('$_repo/app/assets/data/recipes.json').readAsStringSync()) as Map<String, dynamic>;
      final pack = RecipePack.fromJson(json);
      expect(pack.isPrivate, isFalse);
      expect(pack.recipes.length, files.length);
      expect(json['nutrients_per_serving_from'], table.sources['ciqual']);
      for (final raw in json['recipes'] as List) {
        final computed = (raw as Map)['computed'] as Map;
        expect(computed['ladder'], 'checked-not-cooked');
        expect(computed['fast_fit'], raw['fast']);
        expect((computed['per_serving'] as Map).keys, containsAll(['energy_kcal', 'protein_g', 'salt_g']));
      }
    });

    test('shop.json loads; packs are marked typical and every class has its monitor mapping', () {
      final json = jsonDecode(File('$_repo/app/assets/data/shop.json').readAsStringSync()) as Map<String, dynamic>;
      final catalog = ShopCatalog.fromJson(json);
      expect(catalog.ids, shop.ids);
      for (final c in json['classes'] as List) {
        for (final p in (c as Map)['typical_packs'] as List) {
          expect((p as Map)['typical'], isTrue);
        }
      }
      expect(catalog.classes.where((c) => c.monitor == null), isEmpty);
      expect(catalog['onion']!.gramsPerPiece, 110);
    });
  });

  group('knowledge/shop/classes.yaml', () {
    test('ids are the food-list id where one exists, else kebab English', () {
      final tax = FoodTaxonomy.standard;
      final known = {for (final n in tax.nodes) n.id};
      // Classes that are not food-list ids, each a deliberate shopping grouping.
      const ownIds = {
        'garlic-powder',
        'canned-tomatoes',
        'passata',
        'dried-herbs',
        'coriander-seed',
        'white-fish',
        'vanilla-sugar',
        'baking-powder',
        'salt',
        'allspice', // no food-list id; a whole spice sold on its own
        'tomato-juice', // the food-list id is tomato; the juice is bought as a drink
        'filo', // no food-list id; a dough sold on its own
        'coconut-milk', // the food-list id is coconut; the milk is bought in cans
        'pudding-powder', // no food-list id; a baking mix sold on its own
        'potato-starch', // the food-list id is potato; the starch is bought as a baking staple, not as flour
        'maple-syrup', // the food-list id is syrup (any syrup); maple syrup is bought as its own bottle
        'egg-white', // the food-list id is chicken-egg; liquid egg white is bought in cartons
      };
      for (final id in shop.ids) {
        expect(known.contains(id) || ownIds.contains(id), isTrue, reason: '$id is neither a food-list id nor listed');
      }
    });
  });

  group('knowledge/recipes/ingredient_map.yaml', () {
    final map = IngredientMap.parse(File('$_repo/knowledge/recipes/ingredient_map.yaml').readAsStringSync());

    test('every entry points at a real CIQUAL food, food-list id and shopping class', () {
      final tax = FoodTaxonomy.standard;
      for (final e in map.entries.values) {
        if (e.expands.isNotEmpty) continue;
        expect(table.food(e.ciqual!), isNotNull, reason: '${e.id}: ciqual:${e.ciqual}');
        if (e.taxon != null) expect(tax.contains(e.taxon!), isTrue, reason: '${e.id}: taxon ${e.taxon}');
        if (e.shop == null) {
          expect(isWaterFood(table.food(e.ciqual!)!), isTrue, reason: '${e.id}: only water has no class');
        } else {
          expect(shop.ids, contains(e.shop), reason: '${e.id}: shop ${e.shop}');
        }
      }
    });

    test('every recipe line\'s food comes from a reviewed entry (same CIQUAL food, food-list id and class)', () {
      // A line whose food, food-list id and shopping class are not those of
      // one reviewed entry was mapped by hand outside the review. Listed
      // exemptions (none today) would need their reason written here.
      const exemptions = <String>{};
      final reviewed = {
        for (final e in map.entries.values)
          if (e.expands.isEmpty) 'ciqual:${e.ciqual}|${e.taxon}|${e.shop}',
      };
      final unreviewed = [
        for (final f in files)
          for (final i in (f.map['ingredients'] as List).cast<Map>())
            if (!reviewed.contains('${i['food']}|${i['taxon']}|${i['shop']}') &&
                !exemptions.contains('${f.stem}: ${(i['name'] as Map)['en']}'))
              '${f.stem}: ${(i['name'] as Map)['en']} (${i['food']}, ${i['taxon']}, ${i['shop']})',
      ];
      expect(unreviewed, isEmpty);
      // The line the completeness critic found now has its reviewed entry.
      expect(map.find('brown bread')?.ciqual, 7110);
      expect(map.find('wholemeal bread')?.taxon, 'wholemeal-bread');
    });

    test('names are unique across entries (no name can mean two foods)', () {
      // IngredientMap.parse throws on a repeated name; reaching here proves it.
      expect(map.entries.length, greaterThan(100));
    });

    test('lookups are exact: a near-miss name is not mapped', () {
      expect(map.find('onion')?.id, 'onion');
      expect(map.find('2 large onions, finely chopped'.replaceFirst('2 ', ''))?.id, 'onion');
      expect(map.find('onyon'), isNull);
      expect(map.find('chorizo'), isNull);
    });
  });

  group('knowledge/recipes/recipe.schema.json', () {
    test('states the same required fields as the Dart validator', () {
      final schema = jsonDecode(File('$_repo/knowledge/recipes/recipe.schema.json').readAsStringSync()) as Map;
      final required = (schema['required'] as List).cast<String>().toSet();
      final missing = recipeSchemaErrors(const {})
          .where((e) => e.startsWith('recipe: missing'))
          .map((e) => RegExp('"(.*)"').firstMatch(e)![1]!)
          .toSet();
      expect(required, missing);
      final ingredient = (((schema['properties'] as Map)['ingredients'] as Map)['items'] as Map)['required'] as List;
      expect(ingredient.toSet(), {'food', 'taxon', 'shop', 'g', 'measure', 'name', 'optional'});
      final licences = (((schema['properties'] as Map)['source'] as Map)['properties'] as Map)['licence'] as Map;
      expect((licences['enum'] as List).toSet(), knownLicences);
    });
  });

  test('the YAML files parse with the yaml package as plain maps', () {
    for (final f in files) {
      expect(loadYaml(File(f.path).readAsStringSync()), isA<YamlMap>());
    }
  });
}

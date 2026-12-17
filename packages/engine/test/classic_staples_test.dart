// The 11 classic Romanian staples written by Nouri (phase 3b; docs/directions.md 2026-12-17 "Exception for classic
// Romanian staples"; 0008): each is "classic recipe, Nouri's version", the consensus of several established
// versions listed in knowledge/recipes-classic/REFERENCES.md. Phase 3 wired them into knowledge/recipes/open/
// (2026-12-17); this test holds them to the same checks as the public set (schema, food table, food list, shopping
// classes, fast-day and pregnancy tags, main-meal limits), plus: both languages, every ingredient line found through
// the reviewed ingredient map, nutrient totals the engine computes and that add up, references, and the food-safety
// words each dish needs.

import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../tool/recipes/src/import_common.dart';
import '../tool/src/recipe_build.dart';

const _repo = '../..';
const _dir = '$_repo/knowledge/recipes/open';
const _refs = '$_repo/knowledge/recipes-classic';

/// The 11 dishes phase 3 found with no permissive established source (docs/phases/phase-3-food-data.md, Recipes,
/// "Gaps"), by file id.
const _dishes = {
  'zacusca': 'zacuscă',
  'ciulama-de-pui': 'ciulama',
  'iahnie-de-fasole': 'iahnie de fasole',
  'ghiveci-de-legume': 'ghiveci',
  'plachie-de-peste': 'plachie',
  'ardei-umpluti': 'ardei umpluți',
  'ciorba-de-perisoare': 'ciorbă de perișoare',
  'bors-de-legume': 'borș / ciorbă acră',
  'mancare-de-fasole-verde': 'mâncare de fasole verde',
  'varza-calita': 'varză călită',
  'salata-de-vinete': 'salată de vinete',
};

Object? _plain(Object? n) => switch (n) {
  YamlMap m => {for (final e in m.entries) e.key as String: _plain(e.value)},
  YamlList l => [for (final x in l) _plain(x)],
  _ => n,
};

/// The reviewed map (the staples' additions, borș and two extra names, were merged into it on 2026-12-17).
IngredientMap _map() {
  final base = _plain(loadYaml(File('$_repo/knowledge/recipes/ingredient_map.yaml').readAsStringSync())) as Map;
  return IngredientMap.parse(jsonEncode(base));
}

ShopBuild _shop() =>
    buildShop(jsonEncode(_plain(loadYaml(File('$_repo/knowledge/shop/classes.yaml').readAsStringSync())) as Map));

final _romanianLetters = RegExp('[ăâîșțĂÂÎȘȚ]');

void main() {
  final table = FoodTable.fromJson(
    jsonDecode(File('$_repo/app/assets/data/foods.json').readAsStringSync()) as Map<String, dynamic>,
  );
  final shop = _shop();
  final map = _map();
  final files = [
    for (final f in readRecipeDir(_dir))
      if (_dishes.containsKey(f.stem)) f,
  ];
  final references = File('$_refs/REFERENCES.md').readAsStringSync();

  test('exactly the 11 staples, one file each, all in the open set and credited in its NOTICE', () {
    expect({for (final f in files) f.stem}, _dishes.keys.toSet());
    expect(Directory(_refs).listSync().whereType<File>().where((f) => f.path.endsWith('.yaml')), isEmpty);
    final notice = File('$_dir/NOTICE.md').readAsStringSync();
    final section = notice.substring(notice.indexOf("## Classic recipes, Nouri's version"));
    for (final id in _dishes.keys) {
      expect(section, contains('`$id`'), reason: '$id has no line in the NOTICE section');
      expect(section, contains('REFERENCES.md#$id'), reason: '$id: link to its references');
    }
    expect(section, contains('LicenseRef-nouri-own'));
    // No other recipe in the open set carries Nouri's own licence (the exception "does not open in-house recipes in
    // general"); the build allows it for these 11 only.
    expect(classicStapleIds, _dishes.keys.toSet());
    expect({
      for (final f in readRecipeDir(_dir))
        if ((f.map['source'] as Map)['licence'] == 'LicenseRef-nouri-own') f.stem,
    }, _dishes.keys.toSet());
  });

  group('the build allows LicenseRef-nouri-own only for the 11, labelled (independent review, 2026-12-17)', () {
    final zacusca = files.singleWhere((f) => f.stem == 'zacusca').map;
    Map<String, Object?> copy() => jsonDecode(jsonEncode(zacusca)) as Map<String, Object?>;
    List<String> errorsFor(Map<String, Object?> recipe) {
      final tmp = Directory.systemTemp.createTempSync('nouri_own_');
      try {
        File('${tmp.path}/${recipe['id']}.yaml').writeAsStringSync(jsonEncode(recipe));
        checkRecipes(readRecipeDir(tmp.path), table: table, shopIds: shop.ids, publicOnly: true);
        return const [];
      } on RecipeBuildError catch (e) {
        return e.errors;
      } finally {
        tmp.deleteSync(recursive: true);
      }
    }

    test('a staple as committed passes', () => expect(errorsFor(copy()), isEmpty));
    test('an in-house recipe that is not one of the 11 is refused', () {
      final r = copy()..['id'] = 'nouri-house-spread';
      (r['source'] as Map)['url'] = 'https://example.org/knowledge/recipes-classic/REFERENCES.md#nouri-house-spread';
      expect(errorsFor(r).join(), contains('only for the 11 classic staples'));
    });
    test('a staple without the classic-consensus signal is refused', () {
      final r = copy();
      (r['quality'] as Map)['signal'] = 'editor-curated';
      expect(errorsFor(r).join(), contains('classic-consensus'));
    });
    test('a staple without the label or its references link is refused', () {
      final r = copy();
      (r['source'] as Map)['name'] = 'Nouri';
      (r['source'] as Map)['url'] = 'https://example.org/zacusca';
      expect(errorsFor(r).join(), allOf(contains('source.name'), contains('REFERENCES.md')));
    });
  });

  test('the additions are sound: shopping classes build, new map foods exist, stand-ins have no exact food', () {
    expect(shop.ids, contains('bors'));
    for (final id in const ['bors']) {
      final e = map.entries[id]!;
      expect(table.food(e.ciqual!), isNotNull, reason: '${e.id}: ciqual:${e.ciqual}');
      if (e.taxon != null) expect(FoodTaxonomy.standard.contains(e.taxon!), isTrue, reason: '${e.id}: ${e.taxon}');
      expect(shop.ids, contains(e.shop), reason: '${e.id}: shop ${e.shop}');
      for (final s in e.standInSearched) {
        final hits = [
          for (final food in table.foods)
            if ((food.nameEn ?? '').toLowerCase().contains(s)) food.nameEn,
        ];
        expect(hits, isEmpty, reason: '${e.id}: CIQUAL has "$s" now, use the exact food');
      }
    }
  });

  for (final f in files) {
    group(f.stem, () {
      late final CatalogRecipe recipe = CatalogRecipe.fromMap(f.map);

      test('passes the schema and every consistency check of the public set', () {
        expect(recipeSchemaErrors(f.map), isEmpty);
        expect(recipe.id, f.stem);
        expect(recipe.source.isPermissive, isTrue);
        expect(checkRecipe(recipe, table, shopClasses: shop.ids), isEmpty);
        expect(launchSetErrors(recipe, table), isEmpty);
        expect(recipe.steps.length, greaterThanOrEqualTo(3));
      });

      test('is labelled "classic recipe, Nouri\'s version", with its references', () {
        expect(recipe.source.name, "Classic recipe, Nouri's version");
        expect(recipe.source.licence, 'LicenseRef-nouri-own');
        expect(recipe.source.credit, contains("classic recipe, Nouri's version"));
        expect(recipe.source.url, endsWith('knowledge/recipes-classic/REFERENCES.md#${f.stem}'));
        expect(recipe.quality.signal, QualitySignal.classicConsensus);
        expect(recipe.source.changed, isTrue);
        expect(recipe.source.changes, isNotEmpty);
        final start = references.indexOf('\n## ${f.stem}\n');
        expect(start, isNot(-1), reason: 'REFERENCES.md has no "## ${f.stem}" section');
        final end = references.indexOf('\n## ', start + 1);
        final section = references.substring(start, end == -1 ? references.length : end);
        final links = RegExp(r'https?://\S+').allMatches(section).map((m) => m[0]).toSet();
        expect(links.length, greaterThanOrEqualTo(3), reason: 'at least 3 established versions read');
        expect(section.toLowerCase(), contains(_dishes[f.stem]!.split(' / ').first.split(' ').first.toLowerCase()));
      });

      test('is written in both languages', () {
        final m = f.map;
        final ro = <String>[
          (m['name'] as Map)['ro'] as String,
          (m['subtitle'] as Map)['ro'] as String,
          for (final s in (m['steps'] as List).cast<Map>()) s['ro'] as String,
        ];
        final en = <String>[
          (m['name'] as Map)['en'] as String,
          (m['subtitle'] as Map)['en'] as String,
          for (final s in (m['steps'] as List).cast<Map>()) s['en'] as String,
        ];
        expect(ro.join(' '), matches(_romanianLetters), reason: 'the Romanian text has Romanian letters');
        for (var i = 0; i < ro.length; i++) {
          expect(ro[i].trim(), isNotEmpty);
          expect(en[i].trim(), isNotEmpty);
          expect(ro[i] == en[i], isFalse, reason: 'text $i is not translated: ${en[i]}');
        }
        for (final i in recipe.ingredients) {
          expect(i.name.ro.trim(), isNotEmpty);
          expect(i.name.en.trim(), isNotEmpty);
        }
      });

      test('every ingredient line is found through the reviewed ingredient map, with the same food', () {
        for (final (k, i) in recipe.ingredients.indexed) {
          final e = map.find(i.name.en) ?? map.find(i.name.ro);
          expect(e, isNotNull, reason: 'line $k "${i.name.en}" / "${i.name.ro}" is not in the map');
          expect('ciqual:${e!.ciqual}', 'ciqual:${i.food}', reason: 'line $k ${i.name.en}: map says ${e.id}');
          expect(i.taxon, e.taxon, reason: 'line $k ${i.name.en}');
          expect(i.shop, e.shop, reason: 'line $k ${i.name.en}');
          expect(i.saltFloor, e.saltFloor, reason: 'line $k ${i.name.en}: salt_floor as the map says');
          expect(i.edible, e.edible, reason: 'line $k ${i.name.en}: edible as the map says');
          expect(e.availability, Availability.everywhere, reason: 'line $k ${i.name.en}: sold everywhere in Romania');
        }
      });

      test('the engine computes its nutrient totals, and they add up', () {
        final per = nutrientsPerServing(recipe, table, withOptional: true);
        double v(String id) {
          final a = per[id]?.amount;
          expect(a, isNotNull, reason: '$id per serving is not known');
          return a!;
        }

        final kcal = v('energy_kcal'), p = v('protein_g'), fat = v('fat_g'), carb = v('carb_g');
        final fibre = per['fibre_g']?.amount ?? 0;
        expect(kcal, inInclusiveRange(40, 1000), reason: 'kcal a serving');
        final atwater = 4 * p + 4 * carb + 9 * fat + 2 * fibre;
        expect((atwater - kcal).abs() / kcal, lessThan(0.15), reason: 'energy $kcal vs Atwater $atwater');
        final salt = per['salt_g']!;
        expect(salt.amount, isNotNull);
        if (salt.isComplete) expect(salt.amount, inInclusiveRange(0.2, 3.0), reason: 'salt a serving');
        // Allergens are known, except for a bought food whose allergens vary by brand (bread): then the recipe
        // says so, and that is the only cause (a food-list id missing from the list fails checkRecipe).
        final varying = [
          for (final i in recipe.ingredients)
            if (i.taxon != null && FoodTaxonomy.standard.allergensVary(i.taxon!)) i.name.en,
        ];
        expect(recipeAllergensUnknown(recipe), varying.isNotEmpty);
        if (varying.isNotEmpty) {
          expect(recipe.source.changes.join(' '), contains('allergens vary'), reason: '$varying: say so');
        }
      });

      test('carries the food-safety words its kind of dish needs', () {
        final m = f.map;
        final en = [for (final s in (m['steps'] as List).cast<Map>()) s['en'] as String].join(' ');
        final ro = [for (final s in (m['steps'] as List).cast<Map>()) s['ro'] as String].join(' ');
        final names = recipe.ingredients.map((i) => i.name.en.toLowerCase()).join(' | ');
        if (RegExp(r'\bmince|minced\b').hasMatch(names)) {
          expect(en, contains('71 °C'), reason: 'minced meat cooked to 71 °C');
          expect(ro, contains('71 °C'));
        }
        if (RegExp(r'\bchicken\b').hasMatch(names)) {
          expect(en, contains('74 °C'), reason: 'poultry cooked to 74 °C');
          expect(ro, contains('74 °C'));
        }
        if (RegExp(r'\bcarp|fish\b').hasMatch(names)) {
          expect(en, contains('63 °C'), reason: 'fish cooked to 63 °C');
          expect(ro, contains('63 °C'));
        }
        if (RegExp(r'dried (white )?beans|kidney').hasMatch(names)) {
          expect(en, contains('boil'), reason: 'dried beans boiled until fully soft');
        }
        if (const {'zacusca', 'salata-de-vinete'}.contains(f.stem)) {
          // Low-acid vegetables in oil: botulism risk if kept at room temperature (0003 is only ever tightened).
          expect(en.toLowerCase(), contains('fridge'));
          expect(ro.toLowerCase(), contains('frigider'));
        }
        if (const {'hob', 'oven', 'slow-cooker', 'steamer'}.any((e) => recipe.equipment.contains(e))) {
          // A cooked dish goes into the fridge within 2 hours of cooking (0003; orchestrator review of b063718).
          expect(en, matches(RegExp(r'(within|no more than) 2 hours')), reason: 'cooked: the 2-hour cooling rule (EN)');
          expect(ro, contains('cel mult 2 ore'), reason: 'cooked: the 2-hour cooling rule (RO)');
        }
        if (recipe.ingredients.any((i) => i.taxon == 'cooking-wine')) expect(recipe.pregnancySafe, isFalse);
      });
    });
  }
}

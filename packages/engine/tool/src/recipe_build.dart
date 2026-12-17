/// The logic behind `tool/build_recipes.dart` and
/// `tool/build_private_recipes.dart`: recipe YAML (decision 0008) and the
/// shopping classes in, `recipes.json` / a private recipe pack and
/// `shop.json` out. Every recipe is checked against the schema, the food
/// table, the food list and the shopping classes; any error stops the build.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:engine/engine.dart';
import 'package:yaml/yaml.dart';

/// Thrown when a recipe or the shopping classes break a rule. The build stops.
class RecipeBuildError implements Exception {
  RecipeBuildError(this.errors);
  final List<String> errors;
  @override
  String toString() => 'RecipeBuildError:\n  ${errors.join('\n  ')}';
}

/// YAML as plain Dart maps and lists (YamlMap keys stay strings).
Object? plain(Object? node) => switch (node) {
  YamlMap m => <String, Object?>{for (final e in m.entries) e.key.toString(): plain(e.value)},
  YamlList l => [for (final v in l) plain(v)],
  Map m => <String, Object?>{for (final e in m.entries) e.key.toString(): plain(e.value)},
  List l => [for (final v in l) plain(v)],
  _ => node,
};

/// One recipe file read from disk.
class RecipeFile {
  RecipeFile(this.path, this.map);
  final String path;
  final Map<String, Object?> map;

  String get stem => path.split('/').last.replaceFirst(RegExp(r'\.ya?ml$'), '');
}

/// Every `*.yaml` recipe in [dir] (not recursive), sorted by name.
List<RecipeFile> readRecipeDir(String dir) {
  final d = Directory(dir);
  if (!d.existsSync()) return [];
  final files = d.listSync().whereType<File>().where((f) => f.path.endsWith('.yaml')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  return [
    for (final f in files)
      RecipeFile(f.path, (plain(loadYaml(f.readAsStringSync(), sourceUrl: f.uri)) as Map<String, Object?>?) ?? {}),
  ];
}

// ---------------------------------------------------------------------------
// Shopping classes

/// The shopping classes parsed and checked, and the JSON for `shop.json`.
class ShopBuild {
  ShopBuild(this.ids, this.json);
  final Set<String> ids;
  final Map<String, Object?> json;
}

final _kebab = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

/// Parses `knowledge/shop/classes.yaml`. Throws [RecipeBuildError].
ShopBuild buildShop(String yamlText) {
  final doc = plain(loadYaml(yamlText)) as Map<String, Object?>;
  final errors = <String>[];
  final aisles = [for (final a in doc['aisles'] as List) (a as Map)['id'] as String];
  final aisleNames = {for (final a in doc['aisles'] as List) (a as Map)['id']: a['name']};
  final ids = <String>{};
  final classes = <Map<String, Object?>>[];
  for (final raw in doc['classes'] as List) {
    final c = raw as Map<String, Object?>;
    final id = c['id'];
    if (id is! String || !_kebab.hasMatch(id)) {
      errors.add('shop: bad id $id');
      continue;
    }
    if (!ids.add(id)) errors.add('shop: duplicate id $id');
    final name = c['name'];
    if (name is! Map || (name['ro'] as String? ?? '').isEmpty || (name['en'] as String? ?? '').isEmpty) {
      errors.add('shop $id: name needs ro and en');
    }
    if (!aisles.contains(c['aisle'])) errors.add('shop $id: unknown aisle ${c['aisle']}');
    if (c['perishable'] is! bool) errors.add('shop $id: perishable must be true or false');
    final packs = c['typical_packs'];
    if (packs is! List || packs.isEmpty) errors.add('shop $id: needs typical_packs');
    for (final p in (packs as List? ?? const [])) {
      final size = (p as Map)['size'] as Map?;
      if (size == null || size['value'] is! num || !const {'g', 'kg', 'ml', 'l', 'piece'}.contains(size['unit'])) {
        errors.add('shop $id: bad pack $p');
      }
    }
    final gpp = c['grams_per_piece'];
    if (gpp != null && (gpp is! num || gpp <= 0)) errors.add('shop $id: grams_per_piece must be > 0');
    final monitor = c['monitor'];
    if (monitor is! Map) {
      errors.add('shop $id: monitor must be a map');
    } else {
      try {
        MonitorMapping.fromJson(monitor, id);
      } on FormatException catch (e) {
        errors.add(e.message);
      }
    }
    final fromLiquid = c['from_liquid'];
    if (fromLiquid != null) {
      if (fromLiquid is! List || fromLiquid.isEmpty) {
        errors.add('shop $id: from_liquid must be a non-empty list');
      } else {
        for (final e in fromLiquid) {
          if (e is! Map ||
              e['food'] is! int ||
              e['dry'] is! int ||
              e['g_per_g'] is! num ||
              (e['g_per_g'] as num) <= 0 ||
              (e['g_per_g'] as num) >= 1 ||
              e.keys.any((k) => !const {'food', 'dry', 'g_per_g'}.contains(k))) {
            errors.add('shop $id: bad from_liquid entry $e');
          }
        }
      }
    }
    for (final k in c.keys) {
      if (!const {
        'id',
        'name',
        'aisle',
        'perishable',
        'typical_packs',
        'grams_per_piece',
        'monitor',
        'from_liquid',
      }.contains(k)) {
        errors.add('shop $id: unknown field $k');
      }
    }
    classes.add({
      'id': id,
      'name': name,
      'aisle': c['aisle'],
      'perishable': c['perishable'],
      'typical_packs': [
        for (final p in (packs ?? const [])) {...p as Map, 'typical': true},
      ],
      'grams_per_piece': ?gpp,
      'from_liquid': ?fromLiquid,
      'monitor': monitor,
    });
  }
  if (errors.isNotEmpty) throw RecipeBuildError(errors);
  return ShopBuild(ids, {
    'format': shopFormat,
    'about':
        'Shopping classes from knowledge/shop/classes.yaml. Pack sizes are typical sizes, not read at a shop, '
        'and carry no price.',
    'aisles': aisles,
    'aisle_names': aisleNames,
    'classes': classes,
  });
}

// ---------------------------------------------------------------------------
// Recipes

/// Rounds to 3 significant digits (as the food table does).
num round3(double v) {
  if (v == 0 || !v.isFinite) return 0;
  final digits = 3 - (math.log(v.abs()) / math.ln10).floor() - 1;
  final factor = math.pow(10, digits);
  final r = (v * factor).round() / factor;
  return r == r.roundToDouble() && r.abs() < 1e15 ? r.toInt() : r;
}

/// The only recipes that may carry `LicenseRef-nouri-own`: the 11 classic
/// Romanian staples of Daniel's exception (docs/directions.md 2026-12-17;
/// 0008 "Exception"), which "does not open in-house recipes in general".
const classicStapleIds = {
  'ardei-umpluti',
  'bors-de-legume',
  'ciorba-de-perisoare',
  'ciulama-de-pui',
  'ghiveci-de-legume',
  'iahnie-de-fasole',
  'mancare-de-fasole-verde',
  'plachie-de-peste',
  'salata-de-vinete',
  'varza-calita',
  'zacusca',
};

/// Why [recipe] may not carry Nouri's own licence: only the 11
/// [classicStapleIds] may, labelled "Classic recipe, Nouri's version" with
/// the `classic-consensus` signal and a link to their references. Empty for
/// every other licence.
List<String> nouriOwnErrors(CatalogRecipe recipe) {
  if (recipe.source.licence != 'LicenseRef-nouri-own') return const [];
  return [
    if (!classicStapleIds.contains(recipe.id))
      'licence LicenseRef-nouri-own is only for the 11 classic staples (0008 exception), not for ${recipe.id}',
    if (recipe.source.name != "Classic recipe, Nouri's version")
      "licence LicenseRef-nouri-own needs source.name \"Classic recipe, Nouri's version\"",
    if (recipe.quality.signal != QualitySignal.classicConsensus)
      'licence LicenseRef-nouri-own needs quality.signal classic-consensus',
    if (!recipe.source.url.endsWith('knowledge/recipes-classic/REFERENCES.md#${recipe.id}'))
      'licence LicenseRef-nouri-own needs source.url at its section of knowledge/recipes-classic/REFERENCES.md',
  ];
}

/// Checks [files] and returns their recipes. With [publicOnly] a recipe
/// whose licence is not in [permissiveLicences] is an error: the public
/// build can never carry a share-alike or unlicensed recipe.
List<CatalogRecipe> checkRecipes(
  List<RecipeFile> files, {
  required FoodTable table,
  required Set<String> shopIds,
  required bool publicOnly,
}) {
  final errors = <String>[];
  final recipes = <CatalogRecipe>[];
  final ids = <String, String>{};
  for (final f in files) {
    final schema = recipeSchemaErrors(f.map);
    if (schema.isNotEmpty) {
      errors.addAll(schema.map((e) => '${f.path}: $e'));
      continue;
    }
    final recipe = CatalogRecipe.fromMap(f.map);
    if (recipe.id != f.stem) errors.add('${f.path}: id "${recipe.id}" must equal the file name');
    final other = ids[recipe.id];
    if (other != null) errors.add('${f.path}: id ${recipe.id} also used by $other');
    ids[recipe.id] = f.path;
    if (publicOnly && !recipe.source.isPermissive) {
      errors.add(
        '${f.path}: licence ${recipe.source.licence} is not permissive; it may not be committed or deployed '
        '(0002 audit answer C)',
      );
    }
    if (!publicOnly && recipe.source.isPermissive) {
      errors.add('${f.path}: a permissive recipe belongs in knowledge/recipes/open/, not in a private pack');
    }
    errors.addAll(nouriOwnErrors(recipe).map((e) => '${f.path}: $e'));
    errors.addAll(checkRecipe(recipe, table, shopClasses: shopIds).map((e) => '${f.path}: $e'));
    if (publicOnly) errors.addAll(launchSetErrors(recipe, table).map((e) => '${f.path}: $e'));
    recipes.add(recipe);
  }
  if (errors.isNotEmpty) throw RecipeBuildError(errors);
  recipes.sort((a, b) => a.id.compareTo(b.id));
  return recipes;
}

/// The compiled JSON of one recipe: its fields plus what the engine computed.
Map<String, Object?> compiledRecipe(CatalogRecipe r, FoodTable table) {
  final nutrients = nutrientsPerServing(r, table);
  return {
    ...r.toJson(),
    'computed': {
      'ladder': r.quality.ladder,
      'fast_fit': fastFit(r, table).name,
      'allergens': [
        for (final a in Allergen.values)
          if (recipeAllergens(r, table).contains(a)) a.name,
      ],
      'pregnancy_hazards': [for (final h in pregnancyHazards(r, table)) h.name],
      'per_serving': {
        for (final n in nutrients.values)
          n.nutrient: {
            'v': n.amount == null ? null : round3(n.amount!),
            if (n.missingFrom.isNotEmpty) 'missing': n.missingFrom.length,
          },
      },
    },
  };
}

/// The recipe file or pack text: one recipe per line, so a change shows as
/// a small diff; byte-stable for the regeneration test.
String encodeRecipePack({
  required List<CatalogRecipe> recipes,
  required FoodTable table,
  required bool private,
  required String notice,
}) {
  final head = <String, Object?>{
    'format': recipeFormat,
    'private': private,
    'about': private
        ? 'Private recipe pack (share-alike or private-use recipes). Never commit or deploy it.'
        : 'Nouri recipes from openly licensed collections (knowledge/recipes/open). Every recipe is '
              '"checked, not yet cooked" until a person cook-tests it.',
    'notice': notice,
    'nutrients_per_serving_from': table.sources['ciqual'],
  };
  final out = StringBuffer('{\n');
  for (final e in head.entries) {
    out.write('${jsonEncode(e.key)}:${jsonEncode(e.value)},\n');
  }
  out.write('"recipes":[\n');
  for (var i = 0; i < recipes.length; i++) {
    out.write(jsonEncode(compiledRecipe(recipes[i], table)));
    out.write(i == recipes.length - 1 ? '\n' : ',\n');
  }
  out.write(']\n}\n');
  return out.toString();
}

/// `shop.json` text, one class per line.
String encodeShop(Map<String, Object?> json) {
  final out = StringBuffer('{\n');
  for (final e in json.entries) {
    if (e.key == 'classes') {
      final list = e.value! as List;
      out.write('"classes":[\n');
      for (var i = 0; i < list.length; i++) {
        out.write(jsonEncode(list[i]));
        out.write(i == list.length - 1 ? '\n' : ',\n');
      }
      out.write(']\n');
    } else {
      out.write('${jsonEncode(e.key)}:${jsonEncode(e.value)},\n');
    }
  }
  out.write('}\n');
  return out.toString();
}

/// The public build: `recipes.json` and `shop.json` texts from the repo at
/// [repo]. Throws [RecipeBuildError].
({String recipesJson, String shopJson, int count}) buildPublicRecipes(String repo) {
  final table = FoodTable.fromJson(
    jsonDecode(File('$repo/app/assets/data/foods.json').readAsStringSync()) as Map<String, dynamic>,
  );
  final shop = buildShop(File('$repo/knowledge/shop/classes.yaml').readAsStringSync());
  // Every recipe anywhere under knowledge/recipes must be permissive, not only those in open/.
  final strays = <String>[];
  for (final f in Directory('$repo/knowledge/recipes').listSync(recursive: true).whereType<File>()) {
    if (!f.path.endsWith('.yaml') || f.path.endsWith('ingredient_map.yaml')) continue;
    if (!f.path.contains('/knowledge/recipes/open/')) strays.add('${f.path}: recipes live in knowledge/recipes/open/');
  }
  if (strays.isNotEmpty) throw RecipeBuildError(strays);
  final recipes = checkRecipes(
    readRecipeDir('$repo/knowledge/recipes/open'),
    table: table,
    shopIds: shop.ids,
    publicOnly: true,
  );
  final notice = File('$repo/knowledge/recipes/open/NOTICE.md').readAsStringSync();
  return (
    recipesJson: encodeRecipePack(recipes: recipes, table: table, private: false, notice: notice),
    shopJson: encodeShop(shop.json),
    count: recipes.length,
  );
}

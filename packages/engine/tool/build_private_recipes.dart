/// Compiles the share-alike recipes of the private store into a private
/// recipe pack (`nouri-recipes/1`, `"private": true`) that the app loads
/// through its private-data path, like Food.com (0002 audit answer C).
///
/// Run from `packages/engine`:
///
///     dart run tool/build_private_recipes.dart [--source DIR] [--out FILE] [--repo ../..]
///
/// Default source `~/.nouri/private/recipes/by-sa` (recipe YAML in the same
/// schema, plus `NOTICE.md` with the credit lines); default output
/// `~/.nouri/private/packs/nouri-recipes-by-sa.json`. The tool refuses an
/// output path inside the repository or any git working tree, and a
/// permissive recipe (those belong in `knowledge/recipes/open/`).
///
/// The public build's main-meal rules apply here too (phase 3, "Meal
/// rules"): a recipe tagged dinner or lunch with under 250 kcal, more than
/// 3 g salt a serving, or a salt floor that cannot be shown under 3 g
/// ([mainMealSaltRefusal]) is retagged as a side in the pack (never planned as a
/// main meal), with the reason added to its `source.changes`, and each one is
/// reported. The private store's files are not changed.
library;

import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';

import 'recipes/src/import_common.dart';
import 'src/recipe_build.dart';

void main(List<String> args) {
  String option(String name, String fallback) {
    final i = args.indexOf('--$name');
    return i >= 0 && i + 1 < args.length ? args[i + 1] : fallback;
  }

  final repo = option('repo', '../..');
  final source = option('source', '${privateRoot()}/recipes/by-sa');
  final out = option('out', '${privateRoot()}/packs/nouri-recipes-by-sa.json');
  try {
    final retagged = <String>[];
    final count = buildPrivatePack(repo: repo, source: source, out: out, retagged: retagged);
    for (final line in retagged) {
      stdout.writeln('Not a main meal: $line');
    }
    stdout.writeln(
      'Wrote $out ($count recipes, ${retagged.length} main meals retagged as sides). '
      'Private: never commit or deploy it.',
    );
  } on ImportError catch (e) {
    stderr.writeln(e.message);
    exit(3);
  } on RecipeBuildError catch (e) {
    stderr.writeln(e);
    exit(1);
  }
}

/// Builds the pack from [source] into [out]; returns the number of recipes.
/// Main meals that break the main-meal limits are retagged as sides
/// ([retagMainMeals]); one line per recipe goes into [retagged].
/// Throws [ImportError] for an output inside a git working tree or [repo],
/// [RecipeBuildError] for a recipe that fails the checks.
int buildPrivatePack({required String repo, required String source, required String out, List<String>? retagged}) {
  refuseRepoPath(out, repoRoot: repo);
  final notice = File('$source/NOTICE.md');
  if (!notice.existsSync()) throw RecipeBuildError(['$source/NOTICE.md is missing: the credit lines are required']);
  final table = FoodTable.fromJson(
    jsonDecode(File('$repo/app/assets/data/foods.json').readAsStringSync()) as Map<String, dynamic>,
  );
  final shop = buildShop(File('$repo/knowledge/shop/classes.yaml').readAsStringSync());
  final files = readRecipeDir(source);
  final notes = retagMainMeals(files, table);
  retagged?.addAll(notes);
  final recipes = checkRecipes(files, table: table, shopIds: shop.ids, publicOnly: false);
  final text = encodeRecipePack(recipes: recipes, table: table, private: true, notice: notice.readAsStringSync());
  File(out)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(text);
  return recipes.length;
}

/// Applies the public build's main-meal limits ([launchSetErrors]: at least
/// [mainMealMinKcal] kcal and at most [mainMealMaxSalt] g salt a serving,
/// shown by [mainMealSaltRefusal]) to
/// the share-alike recipes in [files], in memory: a recipe tagged dinner or
/// lunch that breaks one loses those tags and becomes a side, and its
/// `source.changes` says why. Returns one report line per retagged recipe.
/// A file that fails the schema is left for [checkRecipes] to report.
List<String> retagMainMeals(List<RecipeFile> files, FoodTable table) {
  final report = <String>[];
  for (final f in files) {
    if (recipeSchemaErrors(f.map).isNotEmpty) continue;
    final recipe = CatalogRecipe.fromMap(f.map);
    final mains = recipe.meals.where((m) => m == MealType.dinner || m == MealType.lunch).toList();
    if (mains.isEmpty) continue;
    final per = nutrientsPerServing(recipe, table);
    final energy = per['energy_kcal']?.amount;
    final salt = mainMealSaltRefusal(recipe, table);
    final reasons = [
      if (energy != null && energy < mainMealMinKcal) '${energy.round()} kcal a serving, under $mainMealMinKcal',
      ?salt,
    ];
    if (reasons.isEmpty) continue;
    final meals = [
      for (final m in f.map['meals']! as List)
        if (m != 'dinner' && m != 'lunch') m,
    ];
    if (!meals.contains('side')) meals.add('side');
    f.map['meals'] = meals;
    final sourceMap = f.map['source']! as Map;
    sourceMap['changed'] = true;
    sourceMap['changes'] = [
      ...(sourceMap['changes'] as List? ?? const []),
      "Nouri's build: a side dish, not a main meal (${reasons.join('; ')}).",
    ];
    report.add('${recipe.id} (${mains.map((m) => m.name).join(', ')} → side: ${reasons.join('; ')})');
  }
  return report;
}

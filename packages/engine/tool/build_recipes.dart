/// Compiles Nouri's openly licensed recipes and the shopping classes into the
/// app's assets (decision 0008, phase 3 done criterion 2).
///
/// Run from `packages/engine`:
///
///     dart run tool/build_recipes.dart [--repo ../..]
///
/// Reads `knowledge/recipes/open/*.yaml`, `knowledge/shop/classes.yaml` and
/// `app/assets/data/foods.json`; writes `app/assets/data/recipes.json` and
/// `app/assets/data/shop.json`. Every recipe is checked (schema, food codes,
/// food-list ids, shopping classes, fast-day and pregnancy tags); a recipe
/// whose licence is not permissive (public domain, CC0, Unlicense, MIT, CC BY,
/// and Nouri's own for the 11 classic staples only: `classicStapleIds`)
/// stops the build, so a share-alike recipe can never reach the public build.
library;

import 'dart:io';

import 'src/recipe_build.dart';

void main(List<String> args) {
  final i = args.indexOf('--repo');
  final repo = i >= 0 && i + 1 < args.length ? args[i + 1] : '../..';
  try {
    final built = buildPublicRecipes(repo);
    File('$repo/app/assets/data/recipes.json').writeAsStringSync(built.recipesJson);
    File('$repo/app/assets/data/shop.json').writeAsStringSync(built.shopJson);
    stdout.writeln('Wrote $repo/app/assets/data/recipes.json (${built.count} recipes) and shop.json');
  } on RecipeBuildError catch (e) {
    stderr.writeln(e);
    exit(1);
  }
}

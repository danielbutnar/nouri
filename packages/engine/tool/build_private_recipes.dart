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
    final count = buildPrivatePack(repo: repo, source: source, out: out);
    stdout.writeln('Wrote $out ($count recipes). Private: never commit or deploy it.');
  } on ImportError catch (e) {
    stderr.writeln(e.message);
    exit(3);
  } on RecipeBuildError catch (e) {
    stderr.writeln(e);
    exit(1);
  }
}

/// Builds the pack from [source] into [out]; returns the number of recipes.
/// Throws [ImportError] for an output inside a git working tree or [repo],
/// [RecipeBuildError] for a recipe that fails the checks.
int buildPrivatePack({required String repo, required String source, required String out}) {
  refuseRepoPath(out, repoRoot: repo);
  final notice = File('$source/NOTICE.md');
  if (!notice.existsSync()) throw RecipeBuildError(['$source/NOTICE.md is missing: the credit lines are required']);
  final table = FoodTable.fromJson(
    jsonDecode(File('$repo/app/assets/data/foods.json').readAsStringSync()) as Map<String, dynamic>,
  );
  final shop = buildShop(File('$repo/knowledge/shop/classes.yaml').readAsStringSync());
  final recipes = checkRecipes(readRecipeDir(source), table: table, shopIds: shop.ids, publicOnly: false);
  final text = encodeRecipePack(recipes: recipes, table: table, private: true, notice: notice.readAsStringSync());
  File(out)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(text);
  return recipes.length;
}

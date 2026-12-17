/// Loading a compiled recipe file (`app/assets/data/recipes.json`) or a
/// private recipe pack: both use the format `nouri-recipes/1`.
library;

import 'catalog.dart';

/// A loaded set of recipes.
class RecipePack {
  RecipePack._(this.recipes, {required this.isPrivate, required this.notice});

  /// Parses the decoded JSON. A public file ([isPrivate] false) may hold only
  /// permissively licensed recipes (0002 audit answer C); a share-alike
  /// recipe in it is a [FormatException], so the public build can never
  /// carry one. Throws [FormatException] or [RecipeFormatException].
  factory RecipePack.fromJson(Map<String, dynamic> json) {
    if (json['format'] != recipeFormat) throw FormatException('Unknown recipe format: ${json['format']}');
    final isPrivate = json['private'] == true;
    final recipes = <String, CatalogRecipe>{};
    for (final raw in json['recipes'] as List) {
      final map = Map<Object?, Object?>.of(raw as Map)..remove('computed');
      final recipe = CatalogRecipe.fromMap(map);
      if (!isPrivate && !recipe.source.isPermissive) {
        throw FormatException('Recipe ${recipe.id} is ${recipe.source.licence}: not allowed in a public recipe file');
      }
      if (recipes.containsKey(recipe.id)) throw FormatException('Duplicate recipe ${recipe.id}');
      recipes[recipe.id] = recipe;
    }
    return RecipePack._(Map.unmodifiable(recipes), isPrivate: isPrivate, notice: json['notice'] as String? ?? '');
  }

  final Map<String, CatalogRecipe> recipes;

  /// True for a private pack (share-alike or private-use recipes), which the
  /// app loads from the person's own files and never ships.
  final bool isPrivate;

  /// Credit lines the app shows with the recipes (licence duty).
  final String notice;
}

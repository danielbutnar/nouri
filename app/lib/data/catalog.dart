// The real data the family build runs on (phase 3, done criterion 6): the
// food table (`assets/data/foods.json`, 0006), the compiled public recipes
// (`assets/data/recipes.json`, 0008) and the shopping classes
// (`assets/data/shop.json`), loaded once at start, plus the private recipe
// pack of this device (data/private_data), if the person loaded one. Only
// openly licensed data is in the assets; share-alike and private-use
// recipes join the pool on this device only.
import 'dart:async';
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'demo_dishes.dart';
import 'demo_mode.dart';
import 'private_data/private_data.dart';
import 'repository.dart';
import 'timing/start_marks.dart';

/// The public data files, parsed by the engine.
@immutable
class PublicData {
  const PublicData({required this.foods, required this.shop, required this.recipes});

  final FoodTable foods;
  final ShopCatalog shop;
  final RecipePack recipes;
}

/// The bundle the data files are read from. Tests replace it.
final dataAssetBundleProvider = Provider<AssetBundle>((ref) => rootBundle);

/// Reads and checks the three data files. Throws when one is missing or
/// breaks its format: the app then says so instead of showing anything.
///
/// The bytes are decoded here, not by `AssetBundle.loadString` (which hands
/// large files to a background isolate that widget tests never finish).
///
/// The marks time the cold start in a release build (`start_marks.dart`,
/// review finding 24): the three files are fetched together, then decoded
/// and parsed.
Future<PublicData> loadPublicData(AssetBundle bundle) async {
  Map<String, dynamic> json(ByteData bytes) =>
      jsonDecode(utf8.decode(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes)))
          as Map<String, dynamic>;

  startMark('nouri-data-fetch');
  final (foods, shop, recipes) = await (
    bundle.load('assets/data/foods.json'),
    bundle.load('assets/data/shop.json'),
    bundle.load('assets/data/recipes.json'),
  ).wait;
  startMark('nouri-data-fetched');
  final data = PublicData(
    foods: FoodTable.fromJson(json(foods)),
    shop: ShopCatalog.fromJson(json(shop)),
    recipes: RecipePack.fromJson(json(recipes)),
  );
  startMark('nouri-data-parsed');
  return data;
}

/// Data already read from a bundle: the files do not change while the app
/// runs, so a new provider scope ("Delete all my data", a test) reuses them.
final _loaded = Expando<PublicData>();

/// The data of [bundle]: read once, then the same object.
FutureOr<PublicData> publicDataFor(AssetBundle bundle) =>
    _loaded[bundle] ?? loadPublicData(bundle).then((data) => _loaded[bundle] = data);

final publicDataProvider = FutureProvider<PublicData>((ref) => publicDataFor(ref.watch(dataAssetBundleProvider)));

/// The recipe catalogue: the public recipes plus this device's private pack.
/// Null until the data files are in.
final recipeLibraryProvider = Provider<RecipeLibrary?>((ref) {
  final data = ref.watch(publicDataProvider).value;
  if (data == null) return null;
  final private = ref.watch(privateDataProvider.select((p) => p.recipePack));
  final library = RecipeLibrary(foods: data.foods, shop: data.shop, public: data.recipes, private: private);
  startMark('nouri-catalogue');
  if (library.skipped.isNotEmpty) {
    debugPrint('Nouri: ${library.skipped.length} recipes left out (${library.skipped.entries.first}).');
  }
  return library;
});

/// Whether the app can show its screens: at once in the demo; in the family
/// build once the data files and any bundled private pack are in, so the
/// plan is never made twice in front of the person. An error when a data
/// file cannot be read.
final appDataProvider = Provider<AsyncValue<void>>((ref) {
  if (ref.watch(demoContentProvider)) return const AsyncData(null);
  final data = ref.watch(publicDataProvider);
  if (data case AsyncError(:final error, :final stackTrace)) return AsyncError(error, stackTrace);
  if (!data.hasValue || ref.watch(bundledPrivatePacksProvider).isLoading) return const AsyncLoading();
  return const AsyncData(null);
});

/// The family build's repository: every dish and recipe from the catalogue.
class CatalogRepository extends NouriRepository {
  CatalogRepository(this.library, {this.overrides = const {}});

  @override
  final RecipeLibrary library;

  /// The person's own values per food (0006 point 1: "their value wins for
  /// them"): every dish range uses them.
  final Map<int, Map<String, double>> overrides;

  late final Map<String, Dish> _dishes = {for (final id in library.recipes.keys) id: library.dishFor(id, overrides)};
  late final Map<String, Recipe> _recipes = {for (final id in library.recipes.keys) id: library.recipe(id)};

  @override
  Map<String, Dish> get dishes => _dishes;

  @override
  Map<String, Recipe> get recipes => _recipes;

  /// The dish [id]. Ids that are not in the catalogue never crash a screen:
  /// the photo-logging example (labelled as an example where it shows)
  /// keeps its example dish, and anything else (a meal logged from a recipe
  /// that has since left the catalogue) gets a plain card with no numbers.
  @override
  Dish dish(String id) => _dishes[id] ?? demoDishes[id] ?? missingDish(id);
}

/// A dish that is no longer in Nouri: no picture, no numbers. It came from
/// the checked catalogue, so it is never labelled an example dish; its
/// numbers are simply not known (no [Dish.nutrientSource]).
Dish missingDish(String id) => Dish(
  id: id,
  name: 'A dish no longer in Nouri',
  subtitle: 'Its recipe has left the catalogue',
  picture: '',
  minutes: 0,
  level: Level.easy,
  perPortion: const NutrientRanges(kcal: NumberRange(0, 0), proteinGrams: NumberRange(0, 0)),
  checked: true,
);

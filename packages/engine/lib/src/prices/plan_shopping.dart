/// From planned recipes to shopping lines (0013 Q1, Q8, Q10): grams per
/// shopping class summed over the plan's fixed days, each eater's portion
/// step and the recipe's servings, then priced from a loaded price pack or,
/// without one, offered in the typical packs with no price at all. The pack
/// choice itself stays the lowest-till-total rule of `shopping.dart`.
library;

import 'dart:math' as math;

import '../models/amount.dart';
import '../models/shopping.dart';
import '../planner/model.dart';
import '../recipes/catalog.dart';
import '../recipes/shop_classes.dart';
import 'pack_size.dart';
import 'price_pack.dart';

/// One cooked dish of the plan: the recipe and each eater's portion in
/// quarters (4 = one serving as written; 3..6 are the planner's steps).
class PlannedCooking {
  const PlannedCooking({required this.recipe, required this.portionQuarters});

  final CatalogRecipe recipe;
  final List<int> portionQuarters;

  /// Servings cooked, as a share of the recipe's own servings.
  double get scale {
    final quarters = portionQuarters.fold(0, (a, b) => a + b);
    return quarters / 4 / recipe.servings;
  }
}

/// The cookings of [slots] that are shopped now: cooked slots on a fixed
/// day (`day < fixedDays`, 0013 Q1), and leftover slots whose cooking day
/// is fixed (their portions are cooked in that session). Free and empty
/// slots, draft days and recipes missing from [recipes] add nothing.
List<PlannedCooking> cookingsForFixedDays(
  Iterable<PlannedSlot> slots, {
  required Map<String, CatalogRecipe> recipes,
  required int fixedDays,
}) => [
  for (final slot in slots)
    if (slot.recipeId != null &&
        (slot.kind == SlotKind.cook && slot.day < fixedDays ||
            slot.kind == SlotKind.leftover && (slot.leftoverFromDay ?? slot.day) < fixedDays))
      if (recipes[slot.recipeId] case final recipe?)
        PlannedCooking(recipe: recipe, portionQuarters: [...slot.portions.values]),
];

/// Grams needed per shopping class across [cookings], optional ingredients
/// and ingredients without a class (water) left out. A line is counted in
/// what its class sells ([ShopClass.boughtGrams]: a litre of reconstituted
/// stock is the dry stock it is made from, never a litre of cubes); a class
/// missing from [shop] keeps the line's grams.
Map<String, double> gramsByShopClass(Iterable<PlannedCooking> cookings, ShopCatalog shop) {
  final grams = <String, double>{};
  for (final cooking in cookings) {
    final scale = cooking.scale;
    for (final ingredient in cooking.recipe.ingredients) {
      final classId = ingredient.shop;
      if (classId == null || ingredient.optional) continue;
      final bought = shop[classId]?.boughtGrams(ingredient.food, ingredient.grams) ?? ingredient.grams;
      grams[classId] = (grams[classId] ?? 0) + bought * scale;
    }
  }
  return grams;
}

/// What [shoppingLinesFor] built, and what it could not.
class PlanShopping {
  const PlanShopping({required this.lines, required this.unknownClasses, required this.unsizedClasses});

  /// One line per class still needed, in the catalogue's aisle order, all in
  /// grams.
  final List<ShoppingLine> lines;

  /// Class ids the recipes name that are not in the catalogue.
  final List<String> unknownClasses;

  /// Classes with a need but no pack that can be expressed in grams (a
  /// piece pack without a piece weight): left off the list and named here.
  final List<String> unsizedClasses;
}

/// Shopping lines for [needGrams] (class id → grams).
///
/// Packs come from [prices] when it has products for the class, each with
/// its price at that chain; a product sold at several chains under the same
/// name and size becomes one pack with a price per chain. Otherwise the
/// class's typical packs are offered with no price, so the list shows the
/// line unpriced and never invents a figure (0013 Q8).
/// Loose food priced per kilogram or litre is offered by the piece (or in
/// 100 g steps), at its share of the per-kg price (0013 Q10). [atHomeGrams] is what
/// is at home per class. All amounts are grams: millilitres convert with the
/// class's grams per millilitre, pieces with its piece weight.
PlanShopping shoppingLinesFor(
  Map<String, double> needGrams, {
  required ShopCatalog catalog,
  PricePack? prices,
  Map<String, double> atHomeGrams = const {},
}) {
  final unknown = [
    for (final id in needGrams.keys)
      if (catalog[id] == null) id,
  ]..sort();
  final unsized = <String>[];
  final lines = <ShoppingLine>[];
  final ordered = catalog.classes.toList()
    ..sort((a, b) => catalog.aisles.indexOf(a.aisle).compareTo(catalog.aisles.indexOf(b.aisle)));
  for (final shopClass in ordered) {
    final need = needGrams[shopClass.id];
    if (need == null || need <= 0) continue;
    final priced = prices == null ? const <Pack>[] : _pricedPacks(prices, shopClass);
    final packs = priced.isNotEmpty ? priced : _typicalPacks(shopClass);
    if (packs.isEmpty) {
      unsized.add(shopClass.id);
      continue;
    }
    final home = atHomeGrams[shopClass.id];
    lines.add(
      ShoppingLine(
        id: shopClass.id,
        aisle: shopClass.aisle,
        name: shopClass.nameRo,
        nameEn: shopClass.nameEn,
        picture: shopClass.id,
        need: Amount.grams(need),
        atHome: home == null ? null : Amount.grams(home),
        packs: packs,
      ),
    );
  }
  return PlanShopping(lines: lines, unknownClasses: unknown, unsizedClasses: unsized);
}

/// Grams in a pack of [size] of [shopClass]: millilitres through the class's
/// density, pieces through its piece weight (null when it has none).
double? productGrams(PackSize size, ShopClass shopClass) => switch (size.unit) {
  SizeUnit.g => size.value,
  SizeUnit.ml => size.value * shopClass.gramsPerMl,
  SizeUnit.piece => shopClass.gramsPerPiece == null ? null : size.value * shopClass.gramsPerPiece!,
};

/// The buying step for loose food priced per kilogram or litre when its
/// class has no piece weight.
const _looseStepGrams = 100.0;

String _fmt(double v) => v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

List<Pack> _pricedPacks(PricePack prices, ShopClass shopClass) {
  final byKey = <String, (String label, double grams, Map<Store, Price> prices)>{};
  for (final MapEntry(key: store, value: products) in prices.productsFor(shopClass.id).entries) {
    for (final p in products) {
      final sized = productGrams(p.size, shopClass);
      if (sized == null || sized <= 0) continue;
      var grams = sized;
      var bani = p.bani;
      var label = p.product;
      // Loose produce priced per kilogram (or litre) is bought by the piece
      // or in small steps, not by the whole kilogram (0013 Q10: "priced per
      // kg"): one step is a piece (the class's piece weight) or 100 g, at
      // its share of the per-kg price, rounded to the nearest ban.
      if (p.size.loose && p.size.unit != SizeUnit.piece) {
        final step = shopClass.gramsPerPiece ?? _looseStepGrams;
        if (step < sized) {
          bani = math.max(1, (p.bani * step / sized).round());
          grams = step;
        }
        label =
            '${p.product} (loose, ${shopClass.gramsPerPiece == null ? 'per ${_fmt(step)} g' : 'per piece ≈ ${_fmt(step)} g'})';
      }
      final key = '${foldName(label)}|$grams';
      final entry = byKey.putIfAbsent(key, () => (label, grams, <Store, Price>{}));
      final old = entry.$3[store];
      // Two products with the same name and size at one chain: the cheaper
      // shelf price stands (the rule picks the lowest till total anyway).
      if (old == null || bani < old.bani) entry.$3[store] = Price(bani, seenOn: p.seenOn);
    }
  }
  final packs = [
    for (final (label, grams, perStore) in byKey.values)
      Pack(label: label, size: Amount.grams(grams), prices: Map.unmodifiable(perStore)),
  ]..sort((a, b) => a.size.value != b.size.value ? a.size.value.compareTo(b.size.value) : a.label.compareTo(b.label));
  return packs;
}

List<Pack> _typicalPacks(ShopClass shopClass) {
  final packs = <Pack>[];
  for (final t in shopClass.typicalPacks) {
    final size = switch (t.unit) {
      'g' => PackSize(t.value, SizeUnit.g),
      'kg' => PackSize(t.value * 1000, SizeUnit.g),
      'ml' => PackSize(t.value, SizeUnit.ml),
      'l' => PackSize(t.value * 1000, SizeUnit.ml),
      'piece' => PackSize(t.value, SizeUnit.piece),
      _ => null,
    };
    final grams = size == null ? null : productGrams(size, shopClass);
    if (grams == null || grams <= 0) continue;
    packs.add(Pack(label: '${t.label} (typical size)', size: Amount.grams(grams), prices: const {}));
  }
  packs.sort((a, b) => a.size.value.compareTo(b.size.value));
  return packs;
}

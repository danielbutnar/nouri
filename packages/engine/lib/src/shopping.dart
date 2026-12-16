// OWNER: shop feature agent. Stub: replace the bodies, keep the file.
import 'models/amount.dart';
import 'models/shopping.dart';

/// Whole packs to buy for one line, after subtracting what is at home.
class PackChoice {
  const PackChoice({required this.pack, required this.count});

  final Pack pack;
  final int count;
}

/// The amount still missing: [need] minus [atHome], never below zero.
Amount missingAmount(Amount need, Amount? atHome) =>
    throw UnimplementedError('TODO(shop): missingAmount');

/// The cheapest whole packs in [store] that cover what [line] is missing,
/// or null when home already covers it. Set [useHome] to false when the user
/// says they ran out.
PackChoice? choosePacks(ShoppingLine line, Store store, {bool useHome = true}) =>
    throw UnimplementedError('TODO(shop): choosePacks');

/// The till price of [choice] in [store], in bani.
int linePriceBani(PackChoice choice, Store store) =>
    throw UnimplementedError('TODO(shop): linePriceBani');

/// Sum of the line prices in bani: the total at the till, or, given only the
/// lines not yet in the basket, the amount left to buy.
int totalBani(Iterable<int> linePrices) =>
    throw UnimplementedError('TODO(shop): totalBani');

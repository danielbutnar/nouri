/// A private price pack (`nouri-prices/1`): dated shelf prices from the
/// Competition Council's Monitorul Prețurilor, collected weekly on the
/// person's own machine (0006 "Prices: Daniel's override"; 0013 Q8, Q10)
/// and loaded into the app from their own files. The public build has
/// none: prices only ever come from a pack the person loaded.
library;

import '../models/amount.dart';
import '../models/shopping.dart';
import 'pack_size.dart';

/// The format id of a price pack.
const pricePackFormat = 'nouri-prices/1';

/// One product as seen at one chain.
class PricedProduct {
  const PricedProduct({
    required this.product,
    required this.size,
    required this.bani,
    required this.seenOn,
    this.productId,
    this.storeCount,
  });

  /// The product name as the monitor lists it.
  final String product;

  /// Pack contents (grams, millilitres or pieces).
  final PackSize size;

  /// The price in bani: the median across the chain's stores in the area.
  final int bani;

  /// The shelf date of the price (the oldest among the stores used).
  final DateTime seenOn;

  /// The monitor's product id, when the collector kept it.
  final int? productId;

  /// How many of the chain's stores the median was taken over.
  final int? storeCount;
}

/// A loaded price pack.
class PricePack {
  PricePack._({
    required this.source,
    required this.sourceUrl,
    required this.collectedOn,
    required this.robotsCheckedOn,
    required this.area,
    required this.isFixture,
    required Map<Store, Map<String, List<PricedProduct>>> stores,
  }) : _stores = stores; // ignore: prefer_initializing_formals

  /// Parses the decoded JSON of a price pack. Throws [FormatException] for
  /// any other format, a pack whose robots.txt check did not allow the
  /// collection, a fixture pack (unless [allowFixture]: tests and dry runs
  /// only, never the app), an unknown chain, a price without a date or a
  /// size, or a shelf date after the collection date.
  factory PricePack.fromJson(Map<String, dynamic> json, {bool allowFixture = false}) {
    if (json['format'] != pricePackFormat) throw FormatException('Not a price pack: ${json['format']}');
    final isFixture = json['fixture'] == true;
    if (isFixture && !allowFixture) {
      throw const FormatException('This is a dry-run pack made from test fixtures, not real prices');
    }
    if (json['robotsAllowed'] != true) {
      throw const FormatException('The pack does not record that robots.txt allowed the collection');
    }
    final source = _string(json, 'source');
    final sourceUrl = _string(json, 'sourceUrl');
    final collectedOn = _date(json['collectedOn'], 'collectedOn');
    final robotsCheckedOn = _date(json['robotsCheckedOn'], 'robotsCheckedOn');
    if (robotsCheckedOn.isAfter(collectedOn)) throw const FormatException('robotsCheckedOn is after collectedOn');
    final rawStores = json['stores'];
    if (rawStores is! Map) throw const FormatException('stores must be an object');
    final byName = {for (final s in Store.values) s.name: s};
    final stores = <Store, Map<String, List<PricedProduct>>>{};
    for (final MapEntry(key: storeName, value: classes) in rawStores.entries) {
      final store = byName[storeName] ?? (throw FormatException('Unknown chain $storeName'));
      if (classes is! Map) throw FormatException('stores.$storeName must be an object');
      final perClass = <String, List<PricedProduct>>{};
      for (final MapEntry(key: classId, value: entries) in classes.entries) {
        if (classId is! String || classId.isEmpty) throw FormatException('Bad class id in $storeName');
        if (entries is! List) throw FormatException('stores.$storeName.$classId must be a list');
        perClass[classId] = [for (final raw in entries) _product(raw, '$storeName.$classId', collectedOn: collectedOn)];
      }
      stores[store] = perClass;
    }
    return PricePack._(
      source: source,
      sourceUrl: sourceUrl,
      collectedOn: collectedOn,
      robotsCheckedOn: robotsCheckedOn,
      area: json['area'] is String ? json['area'] as String : null,
      isFixture: isFixture,
      stores: stores,
    );
  }

  /// "Monitorul Prețurilor (Consiliul Concurenței)": shown with every total.
  final String source;
  final String sourceUrl;

  /// The day the pack was collected.
  final DateTime collectedOn;

  /// The day robots.txt was read and allowed the collection.
  final DateTime robotsCheckedOn;

  /// The area the store medians cover (a UAT name), when recorded.
  final String? area;

  /// Made from test fixtures by a dry run: never real prices.
  final bool isFixture;

  final Map<Store, Map<String, List<PricedProduct>>> _stores;

  /// The chains with at least one price.
  Set<Store> get stores => {
    for (final MapEntry(key: store, value: classes) in _stores.entries)
      if (classes.values.any((l) => l.isNotEmpty)) store,
  };

  /// The shopping classes with at least one price.
  Set<String> get classIds => {
    for (final classes in _stores.values)
      for (final MapEntry(key: id, value: list) in classes.entries)
        if (list.isNotEmpty) id,
  };

  /// How many prices the pack holds.
  int get priceCount => _stores.values.fold(0, (n, c) => n + c.values.fold(0, (m, l) => m + l.length));

  /// The products of [classId] at [store], as listed.
  List<PricedProduct> productsAt(Store store, String classId) =>
      List.unmodifiable(_stores[store]?[classId] ?? const []);

  /// Every product of [classId] at every chain.
  Map<Store, List<PricedProduct>> productsFor(String classId) => {
    for (final MapEntry(key: store, value: classes) in _stores.entries)
      if (classes[classId]?.isNotEmpty ?? false) store: List.unmodifiable(classes[classId]!),
  };
}

PricedProduct _product(Object? raw, String where, {required DateTime collectedOn}) {
  if (raw is! Map) throw FormatException('$where: each price must be an object');
  final json = raw.cast<String, Object?>();
  final product = json['product'];
  if (product is! String || product.trim().isEmpty) throw FormatException('$where: product name missing');
  final value = json['sizeValue'];
  if (value is! num || value <= 0) throw FormatException('$where: sizeValue must be > 0 ($product)');
  final (unit, factor) = switch (json['sizeUnit']) {
    'g' => (SizeUnit.g, 1),
    'kg' => (SizeUnit.g, 1000),
    'ml' => (SizeUnit.ml, 1),
    'l' => (SizeUnit.ml, 1000),
    'piece' => (SizeUnit.piece, 1),
    final other => throw FormatException('$where: unknown sizeUnit $other ($product)'),
  };
  final bani = json['bani'];
  if (bani is! int || bani <= 0) throw FormatException('$where: bani must be a whole number > 0 ($product)');
  final seenOn = _date(json['seenOn'], '$where seenOn');
  if (seenOn.isAfter(collectedOn)) throw FormatException('$where: seenOn is after the collection ($product)');
  return PricedProduct(
    product: product,
    size: PackSize(value.toDouble() * factor, unit, loose: json['loose'] == true),
    bani: bani,
    seenOn: seenOn,
    productId: json['productId'] is int ? json['productId'] as int : null,
    storeCount: json['stores'] is int ? json['stores'] as int : null,
  );
}

String _string(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) throw FormatException('$key missing');
  return value;
}

DateTime _date(Object? value, String what) {
  if (value is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
    throw FormatException('$what must be a date like 2026-12-14, got $value');
  }
  final date = DateTime.utc(
    int.parse(value.substring(0, 4)),
    int.parse(value.substring(5, 7)),
    int.parse(value.substring(8, 10)),
  );
  if (date.toIso8601String().substring(0, 10) != value) throw FormatException('$what is not a real date: $value');
  return date;
}

/// Converts a [PackSize] to an [Amount] in the engine's units.
Amount packSizeAmount(PackSize size) => switch (size.unit) {
  SizeUnit.g => Amount.grams(size.value),
  SizeUnit.ml => Amount.millilitres(size.value),
  SizeUnit.piece => Amount.pieces(size.value),
};

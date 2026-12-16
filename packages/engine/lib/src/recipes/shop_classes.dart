/// Shopping classes (`knowledge/shop/classes.yaml`, compiled to
/// `app/assets/data/shop.json`, format `nouri-shop/1`): what a shopping
/// line is bought as, with typical pack sizes (typical, not read at a shop)
/// and the weight of one piece where a food is sold by the piece.
library;

/// The format id of `shop.json`.
const shopFormat = 'nouri-shop/1';

/// A pack size as usually sold. Labelled typical: not read at a shop.
class TypicalPack {
  const TypicalPack({required this.label, required this.value, required this.unit});

  final String label;
  final double value;

  /// `g`, `kg`, `ml`, `l` or `piece`.
  final String unit;
}

/// One shopping class.
class ShopClass {
  const ShopClass({
    required this.id,
    required this.nameRo,
    required this.nameEn,
    required this.aisle,
    required this.perishable,
    required this.typicalPacks,
    this.gramsPerPiece,
  });

  /// The food-list id where one exists, else kebab English.
  final String id;
  final String nameRo;
  final String nameEn;
  final String aisle;
  final bool perishable;
  final List<TypicalPack> typicalPacks;

  /// Grams of one piece where the food is sold by the piece.
  final double? gramsPerPiece;
}

/// The shopping classes, from the decoded JSON of `shop.json`.
class ShopCatalog {
  ShopCatalog._(this._classes, this.aisles);

  factory ShopCatalog.fromJson(Map<String, dynamic> json) {
    if (json['format'] != shopFormat) throw FormatException('Unknown shop format: ${json['format']}');
    final aisles = [for (final a in json['aisles'] as List) a as String];
    final classes = <String, ShopClass>{};
    for (final raw in json['classes'] as List) {
      final c = raw as Map;
      final id = c['id'] as String;
      if (classes.containsKey(id)) throw FormatException('Duplicate shopping class $id');
      final aisle = c['aisle'] as String;
      if (!aisles.contains(aisle)) throw FormatException('Shopping class $id: unknown aisle $aisle');
      final name = c['name'] as Map;
      classes[id] = ShopClass(
        id: id,
        nameRo: name['ro'] as String,
        nameEn: name['en'] as String,
        aisle: aisle,
        perishable: c['perishable'] as bool,
        typicalPacks: [
          for (final p in (c['typical_packs'] as List? ?? const []))
            TypicalPack(
              label: (p as Map)['label'] as String,
              value: ((p['size'] as Map)['value'] as num).toDouble(),
              unit: (p['size'] as Map)['unit'] as String,
            ),
        ],
        gramsPerPiece: (c['grams_per_piece'] as num?)?.toDouble(),
      );
    }
    return ShopCatalog._(Map.unmodifiable(classes), List.unmodifiable(aisles));
  }

  final Map<String, ShopClass> _classes;

  /// Aisles in shop-walk order.
  final List<String> aisles;

  Iterable<ShopClass> get classes => _classes.values;
  Set<String> get ids => _classes.keys.toSet();
  ShopClass? operator [](String id) => _classes[id];
}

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
    this.monitor,
    this.fromLiquid = const {},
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

  /// How the price collector finds this class among the monitor's products
  /// (0013 Q10), or null when the class is not in the basket.
  final MonitorMapping? monitor;

  /// CIQUAL code of a liquid a recipe measures (reconstituted stock) → the
  /// grams of this class (dry stock) bought for one gram of it
  /// (`from_liquid` in `knowledge/shop/classes.yaml`). Empty for most classes.
  final Map<int, double> fromLiquid;

  /// The grams of this class a recipe line of [grams] of CIQUAL [food]
  /// buys: [grams] itself, or the dry stock a liquid stock is made from.
  double boughtGrams(int food, double grams) => grams * (fromLiquid[food] ?? 1);

  /// Grams per millilitre for packs sold by volume (oil, milk); 1 when the
  /// mapping does not say.
  double get gramsPerMl => monitor?.gramsPerMl ?? 1;
}

/// The `monitor` block of a shopping class: the monitor categories to look
/// in (paths such as `LACTATE > LAPTE`), and patterns over the folded
/// product name (lower case, no diacritics; see `foldName`). A product
/// belongs to the class when it is in one of the categories, matches an
/// include pattern and no exclude pattern.
class MonitorMapping {
  MonitorMapping({
    required this.categories,
    required List<String> include,
    required List<String> exclude,
    this.loose,
    this.gramsPerMl,
  }) : include = [for (final p in include) RegExp(p)],
       exclude = [for (final p in exclude) RegExp(p)];

  /// Parses a `monitor` block; null for an empty one. Throws
  /// [FormatException] for a bad pattern or field.
  static MonitorMapping? fromJson(Object? raw, String classId) {
    if (raw == null || (raw is Map && raw.isEmpty)) return null;
    if (raw is! Map) throw FormatException('shop $classId: monitor must be an object');
    List<String> strings(String key) {
      final v = raw[key] ?? const <Object?>[];
      if (v is! List || v.any((e) => e is! String || e.isEmpty)) {
        throw FormatException('shop $classId: monitor.$key must be a list of strings');
      }
      return v.cast<String>();
    }

    for (final key in raw.keys) {
      if (!const {'categories', 'include', 'exclude', 'loose', 'g_per_ml', 'size_from_name'}.contains(key)) {
        throw FormatException('shop $classId: unknown monitor field $key');
      }
    }
    final categories = strings('categories');
    final include = strings('include');
    if (categories.isEmpty || include.isEmpty) {
      throw FormatException('shop $classId: monitor needs categories and include');
    }
    final loose = raw['loose'];
    if (loose != null && loose != 'kg' && loose != 'piece') {
      throw FormatException('shop $classId: monitor.loose must be kg or piece');
    }
    final gPerMl = raw['g_per_ml'];
    if (gPerMl != null && (gPerMl is! num || gPerMl <= 0)) {
      throw FormatException('shop $classId: monitor.g_per_ml must be > 0');
    }
    try {
      return MonitorMapping(
        categories: categories,
        include: include,
        exclude: strings('exclude'),
        loose: loose as String?,
        gramsPerMl: (gPerMl as num?)?.toDouble(),
      );
    } on FormatException catch (e) {
      throw FormatException('shop $classId: bad monitor pattern (${e.message})');
    }
  }

  final List<String> categories;
  final List<RegExp> include;
  final List<RegExp> exclude;

  /// `kg` or `piece` when the food is also sold loose; `piece` lets a bare
  /// "BUC" unit count as one piece.
  final String? loose;
  final double? gramsPerMl;

  /// Whether [foldedName] (see `foldName`) belongs to this class, ignoring
  /// the category.
  bool matchesName(String foldedName) =>
      include.any((r) => r.hasMatch(foldedName)) && !exclude.any((r) => r.hasMatch(foldedName));
}

/// The shopping classes, from the decoded JSON of `shop.json`.
class ShopCatalog {
  ShopCatalog._(this._classes, this.aisles, this.aisleNames);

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
        monitor: MonitorMapping.fromJson(c['monitor'], id),
        fromLiquid: {
          for (final e in (c['from_liquid'] as List? ?? const []))
            (e as Map)['food'] as int: (e['g_per_g'] as num).toDouble(),
        },
      );
    }
    final names = <String, ({String ro, String en})>{
      for (final MapEntry(:key, :value) in ((json['aisle_names'] as Map?) ?? const {}).entries)
        if (value case {'ro': final String ro, 'en': final String en}) key as String: (ro: ro, en: en),
    };
    return ShopCatalog._(Map.unmodifiable(classes), List.unmodifiable(aisles), Map.unmodifiable(names));
  }

  final Map<String, ShopClass> _classes;

  /// Aisles in shop-walk order.
  final List<String> aisles;

  /// Aisle id → its names (`aisle_names` in shop.json); an aisle without
  /// names is shown by its id.
  final Map<String, ({String ro, String en})> aisleNames;

  Iterable<ShopClass> get classes => _classes.values;
  Set<String> get ids => _classes.keys.toSet();
  ShopClass? operator [](String id) => _classes[id];
}

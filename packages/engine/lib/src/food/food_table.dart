/// Nouri's basic food table (decision 0006): CIQUAL 2025 as the base, gaps
/// filled only through reviewed pairs (USDA), built by
/// `tool/build_foods.dart` into `app/assets/data/foods.json`.
///
/// Every value keeps its source. CIQUAL "traces" and "< x" stay markers, never
/// 0 and never a guess; a missing value stays missing. A person's own value
/// (for example from a pack label) wins for that person only.
library;

/// How a nutrient value is known.
enum NutrientValueKind {
  /// A measured or computed number.
  value,

  /// Present in traces: too little to measure. Not 0.
  trace,

  /// Below a limit ("< x"): [NutrientValue.amount] holds the limit.
  lessThan,

  /// No source gives a value. Not 0.
  missing,
}

/// The source id of a value the person entered (0006: "your value").
const userSource = 'user';

/// One nutrient of the table: id (lower snake case) and its fixed unit.
class FoodNutrient {
  const FoodNutrient(this.id, this.unit);

  final String id;
  final String unit;
}

/// One cell of the table, per 100 g edible part.
class FoodCell {
  const FoodCell({required this.kind, this.per100g, this.source, this.confidence, this.guarded = false});

  final NutrientValueKind kind;

  /// The value per 100 g; the limit for [NutrientValueKind.lessThan]; null for
  /// traces and missing.
  final double? per100g;

  /// `ciqual`, `usda:<fdc_id>`, or [userSource]; null when missing.
  final String? source;

  /// CIQUAL confidence code (A best .. D), when given.
  final String? confidence;

  /// The cell is empty because the fortification guard (0006) kept a foreign
  /// value out; it needs a specialist or Romanian source.
  final bool guarded;
}

/// One food: its CIQUAL code is its id everywhere (`ciqual:<code>` in YAML).
class Food {
  const Food({
    required this.code,
    required this.nameFr,
    required this.nameEn,
    required this.groupCode,
    required this.subgroupCode,
    required this.subsubgroupCode,
    required this.cells,
    this.alternatives = const {},
  });

  final int code;
  final String nameFr;

  /// English name; CIQUAL leaves a few empty.
  final String? nameEn;
  final String groupCode;
  final String subgroupCode;
  final String subsubgroupCode;

  /// Nutrient id -> cell, for every nutrient of the table.
  final Map<String, FoodCell> cells;

  /// Nutrient id -> the other available source's value per 100 g (a
  /// reviewed USDA pair where CIQUAL also has a value). Never summed by the
  /// table; the person may pick it as their own value (0006 point 1).
  final Map<String, FoodCell> alternatives;
}

/// A nutrient for an amount of food, with where it came from.
class NutrientValue {
  const NutrientValue({
    required this.nutrient,
    required this.unit,
    required this.kind,
    this.amount,
    this.source,
    this.confidence,
    this.guarded = false,
  });

  final String nutrient;
  final String unit;
  final NutrientValueKind kind;

  /// The amount for the requested grams; for [NutrientValueKind.lessThan] the
  /// limit scaled to those grams; null for traces and missing.
  final double? amount;
  final String? source;
  final String? confidence;
  final bool guarded;

  bool get isMissing => kind == NutrientValueKind.missing;
  bool get isTrace => kind == NutrientValueKind.trace;
  bool get isLessThan => kind == NutrientValueKind.lessThan;
  bool get isUserValue => source == userSource;
}

/// The food table loaded from `foods.json` (format `nouri-foods/1`).
class FoodTable {
  FoodTable._(this.nutrients, this._foods, this.sources);

  /// Parses the decoded JSON of `foods.json`. Throws [FormatException] when
  /// the data breaks the format.
  factory FoodTable.fromJson(Map<String, dynamic> json) {
    if (json['format'] != 'nouri-foods/1') {
      throw FormatException('Unknown food table format: ${json['format']}');
    }
    final nutrients = [
      for (final n in json['nutrients'] as List) FoodNutrient((n as Map)['id'] as String, n['unit'] as String),
    ];
    final ids = {for (final n in nutrients) n.id};
    if (ids.length != nutrients.length) throw const FormatException('Duplicate nutrient id');
    final sources = <String, String>{
      for (final e in ((json['sources'] as Map?) ?? const {}).entries)
        e.key as String: ((e.value as Map)['citation'] ?? '') as String,
    };
    // CIQUAL's licence requires its citation wherever its values are shown.
    if ((sources['ciqual'] ?? '').trim().isEmpty) throw const FormatException('The table has no CIQUAL citation');
    final foods = <int, Food>{};
    for (final raw in json['foods'] as List) {
      final f = raw as Map;
      final code = f['c'] as int;
      final values = f['v'] as List;
      if (values.length != nutrients.length) {
        throw FormatException('Food $code has ${values.length} values for ${nutrients.length} nutrients');
      }
      final confidence = (f['q'] as String?) ?? '-' * nutrients.length;
      // One code per nutrient: a short or shifted string would put a confidence on the wrong nutrient.
      if (!RegExp('^[ABCD-]{${nutrients.length}}\$').hasMatch(confidence)) {
        throw FormatException('Food $code: confidence codes "$confidence" do not match ${nutrients.length} nutrients');
      }
      final foreign = ((f['s'] as Map?) ?? const {}).cast<String, String>();
      final guarded = {for (final g in (f['gd'] as List?) ?? const []) g as String};
      for (final id in [...foreign.keys, ...guarded]) {
        if (!ids.contains(id)) throw FormatException('Food $code names unknown nutrient $id');
      }
      // Every foreign value must name a source the table can cite (0006: the source of each nutrient is shown).
      for (final s in foreign.values) {
        final m = RegExp(r'^([a-z]+):\d+$').firstMatch(s);
        if (m == null || m[1] == 'ciqual' || m[1] == userSource || !sources.containsKey(m[1])) {
          throw FormatException('Food $code: source "$s" is not a cited source');
        }
      }
      final cells = <String, FoodCell>{};
      for (var i = 0; i < nutrients.length; i++) {
        final id = nutrients[i].id;
        final q = confidence[i];
        final (kind, number) = _parseValue(values[i], code, id);
        if (kind == NutrientValueKind.missing && foreign.containsKey(id)) {
          throw FormatException('Food $code has a source but no value for $id');
        }
        if (kind != NutrientValueKind.missing && guarded.contains(id)) {
          throw FormatException('Food $code: guarded cell $id has a value');
        }
        cells[id] = FoodCell(
          kind: kind,
          per100g: number,
          source: kind == NutrientValueKind.missing ? null : (foreign[id] ?? 'ciqual'),
          confidence: q == '-' ? null : q,
          guarded: guarded.contains(id),
        );
      }
      final alternatives = <String, FoodCell>{};
      for (final MapEntry(:key, :value) in ((f['a'] as Map?) ?? const {}).entries) {
        final id = key as String;
        if (!ids.contains(id)) throw FormatException('Food $code names unknown nutrient $id');
        if (cells[id]!.kind == NutrientValueKind.missing) {
          throw FormatException('Food $code: an alternative for $id, which has no table value to stand beside');
        }
        final pair = value as List;
        final amount = pair[0];
        final source = pair[1];
        final m = source is String ? RegExp(r'^([a-z]+):\d+$').firstMatch(source) : null;
        if (m == null || m[1] == 'ciqual' || m[1] == userSource || !sources.containsKey(m[1])) {
          throw FormatException('Food $code: alternative source "$source" is not a cited source');
        }
        if (amount is! num || !amount.isFinite || amount < 0) {
          throw FormatException('Food $code: alternative $id is not an amount');
        }
        alternatives[id] = FoodCell(
          kind: NutrientValueKind.value,
          per100g: amount.toDouble(),
          source: source as String,
        );
      }
      final groups = (f['g'] as List).cast<String>();
      if (foods.containsKey(code)) throw FormatException('Duplicate food $code');
      foods[code] = Food(
        code: code,
        nameFr: f['fr'] as String,
        nameEn: f['en'] as String?,
        groupCode: groups.isNotEmpty ? groups[0] : '',
        subgroupCode: groups.length > 1 ? groups[1] : '',
        subsubgroupCode: groups.length > 2 ? groups[2] : '',
        cells: Map.unmodifiable(cells),
        alternatives: Map.unmodifiable(alternatives),
      );
    }
    return FoodTable._(List.unmodifiable(nutrients), Map.unmodifiable(foods), Map.unmodifiable(sources));
  }

  /// The nutrients, in table order.
  final List<FoodNutrient> nutrients;
  final Map<int, Food> _foods;

  /// Source id -> citation line the app must show (CIQUAL requires it).
  final Map<String, String> sources;

  Iterable<Food> get foods => _foods.values;
  int get length => _foods.length;

  /// The food with this CIQUAL code, or null.
  Food? food(int code) => _foods[code];

  /// Nutrients in [grams] of food [code], keyed by nutrient id.
  ///
  /// [overrides] holds the person's own values per 100 g (nutrient id ->
  /// value); each wins over the table for this call only and is marked
  /// [userSource]. Nothing is stored here: the caller keeps them per person.
  Map<String, NutrientValue> nutrientsFor(int code, num grams, {Map<String, double> overrides = const {}}) {
    final food = _foods[code];
    if (food == null) throw ArgumentError.value(code, 'code', 'Unknown food');
    if (grams < 0 || !grams.isFinite) throw ArgumentError.value(grams, 'grams', 'Must be a finite amount ≥ 0');
    for (final e in overrides.entries) {
      if (!food.cells.containsKey(e.key)) throw ArgumentError.value(e.key, 'overrides', 'Unknown nutrient');
      if (!isPlausibleOwnValue(e.value, nutrients.firstWhere((n) => n.id == e.key).unit)) {
        throw ArgumentError.value(e.value, 'overrides', 'Not a plausible amount per 100 g');
      }
    }
    final factor = grams / 100;
    return {for (final n in nutrients) n.id: _valueFor(n, food.cells[n.id]!, overrides[n.id], factor)};
  }

  static NutrientValue _valueFor(FoodNutrient n, FoodCell cell, double? override, double factor) {
    if (override != null) {
      return NutrientValue(
        nutrient: n.id,
        unit: n.unit,
        kind: NutrientValueKind.value,
        amount: override * factor,
        source: userSource,
      );
    }
    return NutrientValue(
      nutrient: n.id,
      unit: n.unit,
      kind: cell.kind,
      amount: cell.per100g == null ? null : cell.per100g! * factor,
      source: cell.source,
      confidence: cell.confidence,
      guarded: cell.guarded,
    );
  }
}

(NutrientValueKind, double?) _parseValue(Object? raw, int code, String id) {
  if (raw == null) return (NutrientValueKind.missing, null);
  if (raw is num) {
    if (!raw.isFinite) throw FormatException('Food $code: $id is not a finite number');
    if (raw < 0) throw FormatException('Food $code: negative $id');
    return (NutrientValueKind.value, raw.toDouble());
  }
  if (raw == 'tr') return (NutrientValueKind.trace, null);
  if (raw is String && raw.startsWith('<')) {
    final limit = double.tryParse(raw.substring(1));
    if (limit == null || !limit.isFinite || limit < 0) throw FormatException('Food $code: bad limit for $id: $raw');
    return (NutrientValueKind.lessThan, limit);
  }
  throw FormatException('Food $code: bad value for $id: $raw');
}

/// The most a value per 100 g can be: 100 g of anything (100 g, 100,000 mg,
/// 100,000,000 mcg), 900 kcal (pure fat); null for a unit without a bound.
/// The engine owns these bounds (independent review of phase 3, finding 22):
/// the app's entry field and [FoodTable.nutrientsFor] use the same ones.
/// Micrograms are spelt as the food table spells them (`µg`, U+00B5) or as
/// `μg`, `ug` or `mcg`: before the review of this slice only `ug` was
/// bounded, so every vitamin in µg had no upper bound at all.
double? maxPer100g(String unit) => switch (unit) {
  'g' => 100,
  'mg' => 100000,
  'ug' || '\u00b5g' || '\u03bcg' || 'mcg' => 100000000,
  'kcal' => 900,
  _ => null,
};

/// The unit of the food table's nutrient [id], read from its suffix
/// (`salt_g`, `sodium_mg`, `folate_ug`, `energy_kcal`), or null for an id
/// without one. For a stored value whose food table is not at hand.
String? unitOfNutrientId(String id) {
  for (final unit in const ['kcal', 'mg', 'ug', 'g']) {
    if (id.endsWith('_$unit')) return unit;
  }
  return null;
}

/// [isPlausibleOwnValue] for the nutrient [id] ([unitOfNutrientId]); an id
/// without a known unit is plausible only when finite and at least 0.
bool isPlausibleOwnValueFor(String id, double value) => isPlausibleOwnValue(value, unitOfNutrientId(id) ?? '');

/// Whether [value] can be a person's own amount per 100 g in [unit]: finite,
/// at least 0 and within [maxPer100g].
bool isPlausibleOwnValue(double value, String unit) {
  if (!value.isFinite || value < 0) return false;
  final max = maxPer100g(unit);
  return max == null || value <= max;
}

/// Reads what the person typed ("12,5" or "12.5") as an amount per 100 g;
/// null when it is not a number or not plausible ([isPlausibleOwnValue]).
double? parseOwnValue(String text, String unit) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value != null && isPlausibleOwnValue(value, unit) ? value : null;
}

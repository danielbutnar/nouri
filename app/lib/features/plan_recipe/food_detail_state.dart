// The person's own nutrient values per food (0006 point 1: "the user can
// enter their own value, for example from a pack label, … and their value
// wins for them only, marked 'your value'"). Stored on this device under the
// storage key `foodOverrides`; the engine applies them through
// `FoodTable.nutrientsFor(..., overrides:)`.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/format.dart';
import '../../data/storage/records.dart';

/// Food code → nutrient id → the person's value per 100 g.
typedef FoodOverrides = Map<int, Map<String, double>>;

/// Storage key `foodOverrides`, version 1:
/// `{"foods": {"20047": {"potassium_mg": 250.0}}}`.
final foodOverridesRecord = RecordType<FoodOverrides>(
  key: 'foodOverrides',
  version: 1,
  encode: (overrides) => {
    'foods': {
      for (final MapEntry(key: code, value: values) in overrides.entries)
        if (values.isNotEmpty) '$code': {for (final MapEntry(:key, :value) in values.entries) key: value},
    },
  },
  decode: (data) => {
    for (final MapEntry(key: code, value: values) in (data['foods'] as Json).entries)
      int.parse(code): {
        for (final MapEntry(:key, :value) in (values as Json).entries)
          if (value is num && value.isFinite && value >= 0) key: value.toDouble(),
      },
  },
);

final foodOverridesProvider = NotifierProvider<FoodOverridesController, FoodOverrides>(FoodOverridesController.new);

class FoodOverridesController extends Notifier<FoodOverrides> with PersistedNotifier<FoodOverrides> {
  @override
  RecordType<FoodOverrides> get record => foodOverridesRecord;

  @override
  FoodOverrides build() => loadStored() ?? const {};

  /// The person's values for [code] (empty when none).
  Map<String, double> of(int code) => state[code] ?? const {};

  /// Stores [value] per 100 g as the person's own [nutrient] of [code].
  void set(int code, String nutrient, double value) {
    if (!value.isFinite || value < 0) throw ArgumentError.value(value, 'value', 'Must be a finite amount ≥ 0');
    state = {
      ...state,
      code: {...of(code), nutrient: value},
    };
  }

  /// Goes back to the food tables for [nutrient] of [code].
  void clear(int code, String nutrient) {
    final next = {...of(code)}..remove(nutrient);
    state = {...state, code: next}..removeWhere((_, v) => v.isEmpty);
  }
}

/// Plain names of the table's nutrients (contract ids).
const nutrientNames = {
  'energy_kcal': 'Energy',
  'protein_g': 'Protein',
  'fat_g': 'Fat',
  'sat_fat_g': 'Saturated fat',
  'carb_g': 'Carbohydrate',
  'sugars_g': 'Sugars',
  'fibre_g': 'Fibre',
  'salt_g': 'Salt',
  'sodium_mg': 'Sodium',
  'potassium_mg': 'Potassium',
  'calcium_mg': 'Calcium',
  'iron_mg': 'Iron',
  'magnesium_mg': 'Magnesium',
  'phosphorus_mg': 'Phosphorus',
  'zinc_mg': 'Zinc',
  'iodine_ug': 'Iodine',
  'vit_a_ug': 'Vitamin A',
  'vit_d_ug': 'Vitamin D',
  'vit_e_mg': 'Vitamin E',
  'vit_k1_ug': 'Vitamin K1',
  'vit_k2_ug': 'Vitamin K2',
  'vit_c_mg': 'Vitamin C',
  'vit_b12_ug': 'Vitamin B12',
  'folate_ug': 'Folate',
  'water_g': 'Water',
  'alcohol_g': 'Alcohol',
};

/// The unit as written: `ug` → mcg (the app's fonts have no µ sign).
String unitLabel(String unit) => unit == 'ug' ? 'mcg' : unit;

/// A table amount as text, rounded by the engine ([nutrientDisplayAmount]:
/// whole numbers from 100, one decimal from 10, two below) with a decimal
/// comma ("12,5 g"); a value above 0 that rounds to 0 is "< 0,01". With
/// [lessThan] (a value below a detection limit) it reads "< 12,5 g", and an
/// amount too small to write still reads "< 0,01", never "< < 0,01".
String formatNutrientAmount(double value, String unit, {bool lessThan = false}) {
  final shown = nutrientDisplayAmount(value);
  // A measured amount too small to write is not shown as 0.
  if (shown.belowSmallest) return '< ${formatDecimal(shown.value)} ${unitLabel(unit)}';
  return '${lessThan ? '< ' : ''}${formatDecimal(shown.value)} ${unitLabel(unit)}';
}

/// The most a value per 100 g can be: 100 g of anything (100 g, 100,000 mg,
/// 100,000,000 mcg), 900 kcal (pure fat).
double? maxPer100g(String unit) => switch (unit) {
  'g' => 100,
  'mg' => 100000,
  'ug' => 100000000,
  'kcal' => 900,
  _ => null,
};

/// Reads what the person typed ("12,5" or "12.5"); null when it is not a
/// plausible amount per 100 g.
double? parseOwnValue(String text, String unit) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  if (value == null || !value.isFinite || value < 0) return null;
  final max = maxPer100g(unit);
  if (max != null && value > max) return null;
  return value;
}

/// Where a value comes from, in words, for the food view.
String sourceLabel(NutrientValue v, {required bool overridden}) {
  if (overridden) return 'Your value · on this phone only';
  return switch (v.kind) {
    NutrientValueKind.missing =>
      v.guarded
          ? 'Not known: the US value was kept out (fortified in the US, not in Romania)'
          : 'Not known: no food table has a value',
    NutrientValueKind.trace => 'Traces: too little to measure (${_sourceName(v.source)})',
    NutrientValueKind.lessThan => 'Below the detection limit (${_sourceName(v.source)})',
    NutrientValueKind.value => [
      _sourceName(v.source),
      if (v.confidence != null) 'confidence ${v.confidence}',
    ].join(' · '),
  };
}

/// Where a value comes from when the person picked the other available
/// source on the food view (0006 point 1).
String pickedSourceLabel(NutrientValue other) => 'Your pick: ${_sourceName(other.source)} · on this phone only';

String _sourceName(String? source) => switch (source) {
  'ciqual' => 'CIQUAL 2025',
  final s? when s.startsWith('usda:') => 'USDA FoodData Central (FDC ${s.substring(5)}), reviewed pair',
  _ => source ?? 'unknown source',
};

/// A value as text: the amount, "traces", "< limit" or "Not known".
String valueLabel(NutrientValue v) => switch (v.kind) {
  // The person's own value is shown as they typed it.
  NutrientValueKind.value when v.isUserValue => '${formatDecimal(v.amount!)} ${unitLabel(v.unit)}',
  NutrientValueKind.value => formatNutrientAmount(v.amount!, v.unit),
  NutrientValueKind.trace => 'Traces',
  NutrientValueKind.lessThan => formatNutrientAmount(v.amount!, v.unit, lessThan: true),
  NutrientValueKind.missing => 'Not known',
};

/// The unit an amount is measured in.
///
/// Grams and millilitres are measurable; the rest are countable kitchen units
/// whose weight comes from the knowledge base (0005: the engine converts
/// portions and pieces to grams, never the model).
enum Unit { g, ml, piece, tbsp, clove, slice, sprig, jar, tsp, cup, pinch, can, leaf, bunch }

/// A quantity with its unit, for example 600 g or 2 pieces.
class Amount {
  const Amount(this.value, this.unit) : assert(value >= 0);

  const Amount.grams(double value) : this(value, Unit.g);
  const Amount.millilitres(double value) : this(value, Unit.ml);
  const Amount.pieces(double value) : this(value, Unit.piece);

  final double value;
  final Unit unit;

  Amount operator *(double factor) => Amount(value * factor, unit);

  @override
  bool operator ==(Object other) => other is Amount && other.value == value && other.unit == unit;

  @override
  int get hashCode => Object.hash(value, unit);

  @override
  String toString() => 'Amount($value ${unit.name})';
}

/// A closed range of numbers. Nouri shows nutrients as ranges, never as a
/// single exact figure (0011 point 5).
class NumberRange {
  const NumberRange(this.min, this.max) : assert(min <= max);

  final double min;
  final double max;

  NumberRange operator *(double factor) => NumberRange(min * factor, max * factor);

  @override
  bool operator ==(Object other) => other is NumberRange && other.min == min && other.max == max;

  @override
  int get hashCode => Object.hash(min, max);

  @override
  String toString() => 'NumberRange($min–$max)';
}

/// Energy and protein for one portion, as ranges.
class NutrientRanges {
  const NutrientRanges({required this.kcal, required this.proteinGrams});

  final NumberRange kcal;
  final NumberRange proteinGrams;

  @override
  bool operator ==(Object other) => other is NutrientRanges && other.kcal == kcal && other.proteinGrams == proteinGrams;

  @override
  int get hashCode => Object.hash(kcal, proteinGrams);
}

/// An amount rounded the way the shopping list shows it ([listAmount]).
class ListAmount {
  const ListAmount(this.value, this.unit, {this.isPinch = false});

  /// The rounded value, in [unit]; 0 when [isPinch].
  final double value;
  final Unit unit;

  /// Under 1 g (or 1 ml): too little to weigh, shown as a pinch, never
  /// rounded up to a weighed amount.
  final bool isPinch;

  @override
  bool operator ==(Object other) =>
      other is ListAmount && other.value == value && other.unit == unit && other.isPinch == isPinch;

  @override
  int get hashCode => Object.hash(value, unit, isPinch);

  @override
  String toString() => isPinch ? 'ListAmount(pinch ${unit.name})' : 'ListAmount($value ${unit.name})';
}

/// [amount] rounded for the shopping list (the engine owns the number, the
/// app only writes it out). Grams and millilitres: under 1 a pinch, 1 to
/// under 5 to the whole gram, then to 5 below 100 and to 10 from 100 up, so
/// a small amount is never shown bigger than it is (0.6 g of chilli flakes
/// is a pinch, not 5 g). Other units are kept as they are.
ListAmount listAmount(Amount amount) {
  final v = amount.value;
  if (amount.unit != Unit.g && amount.unit != Unit.ml) return ListAmount(v, amount.unit);
  if (v <= 0) return ListAmount(0, amount.unit);
  if (v < 1) return ListAmount(0, amount.unit, isPinch: true);
  final double rounded;
  if (v < 5) {
    rounded = v.roundToDouble();
  } else if (v < 100) {
    rounded = (v / 5).roundToDouble() * 5;
  } else {
    rounded = (v / 10).roundToDouble() * 10;
  }
  return ListAmount(rounded, amount.unit);
}

/// The smallest nutrient amount written out ([nutrientDisplayAmount]): two
/// decimals.
const nutrientSmallestShown = 0.01;

/// A nutrient amount rounded the way the app shows it (the engine owns the
/// number, the app only writes it out): whole numbers from 100, one decimal
/// from 10, two below. An amount above 0 that would round to 0 is
/// [NutrientDisplayAmount.belowSmallest] ("< 0,01"), never shown as 0.
class NutrientDisplayAmount {
  const NutrientDisplayAmount(this.value, {this.belowSmallest = false});

  /// The rounded value; [nutrientSmallestShown] when [belowSmallest].
  final double value;

  /// Above 0 but under the smallest amount written out.
  final bool belowSmallest;

  @override
  bool operator ==(Object other) =>
      other is NutrientDisplayAmount && other.value == value && other.belowSmallest == belowSmallest;

  @override
  int get hashCode => Object.hash(value, belowSmallest);

  @override
  String toString() => belowSmallest ? 'NutrientDisplayAmount(< $value)' : 'NutrientDisplayAmount($value)';
}

/// [value] rounded for display (see [NutrientDisplayAmount]). Negative or
/// non-finite values are refused: a nutrient amount is never below 0.
NutrientDisplayAmount nutrientDisplayAmount(double value) {
  if (!value.isFinite || value < 0) throw ArgumentError.value(value, 'value', 'A nutrient amount is finite and >= 0');
  final scale = value >= 100 ? 1 : (value >= 10 ? 10 : 100);
  final rounded = (value * scale).round() / scale;
  if (rounded == 0 && value > 0) return const NutrientDisplayAmount(nutrientSmallestShown, belowSmallest: true);
  return NutrientDisplayAmount(rounded);
}

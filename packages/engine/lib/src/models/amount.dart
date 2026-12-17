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

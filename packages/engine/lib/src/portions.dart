// OWNER: today_log feature agent.
import 'models/amount.dart';
import 'models/dish.dart';

/// Cards round energy to this step (kcal).
const kcalStep = 10.0;

/// Cards round protein to this step (g).
const proteinStep = 1.0;

/// Energy and protein ranges for one logged [portion] of [dish], rounded the
/// way cards show them (for example 430–520 kcal for a usual bowl of ciorbă).
///
/// Both ends scale by the portion's factor, then round to the nearest card
/// step (10 kcal, 1 g protein). Rounding never makes the range inverted, so a
/// range that collapses to one step stays a single value (min == max).
///
/// Throws an [ArgumentError] for a factor that is zero, negative or not
/// finite: a portion of nothing is not a meal to log (0003: no silent zeros).
NutrientRanges rangesForPortion(Dish dish, Portion portion) {
  final factor = portion.factor;
  if (!factor.isFinite || factor <= 0) {
    throw ArgumentError.value(factor, 'portion.factor', 'A portion must be larger than zero');
  }
  return NutrientRanges(
    kcal: roundRange(dish.perPortion.kcal * factor, kcalStep),
    proteinGrams: roundRange(dish.perPortion.proteinGrams * factor, proteinStep),
  );
}

/// [rangesForPortion], but only when the dish's numbers have a source:
/// null for example dishes, whose numbers the app must not show (0005: the
/// engine owns every number, and a number without a source is not one).
NutrientRanges? sourcedRangesForPortion(Dish dish, Portion portion) =>
    dish.nutrientSource == null ? null : rangesForPortion(dish, portion);

/// [range] with both ends rounded to the nearest multiple of [step]
/// (halves round up, away from zero).
NumberRange roundRange(NumberRange range, double step) {
  if (!step.isFinite || step <= 0) {
    throw ArgumentError.value(step, 'step', 'A rounding step must be larger than zero');
  }
  double round(double value) => (value / step).round() * step;
  final min = round(range.min);
  final max = round(range.max);
  return NumberRange(min, max < min ? min : max);
}

/// The portion of [portions] whose bowl volume is closest to [volumeMl]
/// (the bowl Nouri remembers from a photo, 0011 point 6). On a tie the
/// smaller bowl wins, so Nouri never rounds a guess up.
///
/// Throws an [ArgumentError] when [portions] is empty.
Portion closestPortion(Iterable<Portion> portions, double volumeMl) {
  if (portions.isEmpty) throw ArgumentError.value(portions, 'portions', 'No portions to choose from');
  return portions.reduce((best, p) {
    final distance = (p.volumeMl - volumeMl).abs();
    final bestDistance = (best.volumeMl - volumeMl).abs();
    return distance < bestDistance || (distance == bestDistance && p.volumeMl < best.volumeMl) ? p : best;
  });
}

// Text for the plan, recipe and cooking screens. Numbers come from the
// engine; these functions only write them out.
import 'package:engine/engine.dart';

import '../../common/format.dart';

/// "45 min", "2 h 30", "3 h".
String dishTime(int minutes) {
  if (minutes < 60) return '$minutes min';
  final rest = minutes % 60;
  return rest == 0 ? '${minutes ~/ 60} h' : '${minutes ~/ 60} h $rest';
}

String levelLabel(Level level) => switch (level) {
  Level.easy => 'Easy',
  Level.medium => 'Medium',
  Level.slowCook => 'Slow cook',
  Level.weekend => 'Weekend',
};

/// "45 min · Easy".
String dishMeta(Dish dish) => '${dishTime(dish.minutes)} · ${levelLabel(dish.level)}';

/// "520–640 kcal".
String kcalRange(NumberRange kcal) => '${kcal.min.round()}–${kcal.max.round()} kcal';

String slotLabel(MealSlot slot) => switch (slot) {
  MealSlot.breakfast => 'Breakfast',
  MealSlot.lunch => 'Lunch',
  MealSlot.dinner => 'Dinner',
  MealSlot.snack => 'Snack',
};

/// "3 servings", "1 serving".
String servingsLabel(int servings) => servings == 1 ? '1 serving' : '$servings servings';

/// "Thu 17".
String dayAndDate(DateTime date) => formatShortDate(date).split(' ').take(2).join(' ');

/// "THU".
String weekdayTag(DateTime date) => formatShortDate(date).split(' ').first.toUpperCase();

/// An amount already rounded by the engine (kitchenAmount), as a cook reads
/// it: "600 g", "1,2 kg", "30 ml", "2 pieces", "1,5 pieces", "2 tbsp",
/// "1 clove". Pieces always carry the word, so a line never ends in a bare
/// number (the name before it may be singular: "chilli pepper 1,5 pieces").
/// Halves use a decimal comma: Instrument Sans has no "½".
String kitchenQuantity(Amount amount) {
  final value = amount.value;
  final number = formatDecimal(value);
  switch (amount.unit) {
    case Unit.g || Unit.ml:
      final large = amount.unit == Unit.g ? 'kg' : 'l';
      return value >= 1000 ? '${formatDecimal(value / 1000)} $large' : '$number ${amount.unit.name}';
    default:
      return '$number ${unitWord(amount.unit, value)}';
  }
}

/// A countable kitchen unit as written after its number: "tbsp", "tsp",
/// "cloves", "leaf", "bunches", "pinch".
String unitWord(Unit unit, double value) {
  final many = value > 1;
  return switch (unit) {
    Unit.tbsp || Unit.tsp => unit.name,
    Unit.leaf => many ? 'leaves' : 'leaf',
    Unit.pinch || Unit.bunch => many ? '${unit.name}es' : unit.name,
    _ => many ? '${unit.name}s' : unit.name,
  };
}

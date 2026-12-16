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
/// it: "600 g", "1,2 kg", "30 ml", "2" (pieces), "1½", "2 tbsp", "1 clove".
String kitchenQuantity(Amount amount) {
  final value = amount.value;
  switch (amount.unit) {
    case Unit.g || Unit.ml:
      final large = amount.unit == Unit.g ? 'kg' : 'l';
      return value >= 1000 ? '${formatDecimal(value / 1000)} $large' : '${value.round()} ${amount.unit.name}';
    case Unit.piece:
      return _halves(value);
    case Unit.tbsp:
      return '${_halves(value)} tbsp';
    case Unit.clove || Unit.slice || Unit.sprig || Unit.jar:
      final name = amount.unit.name;
      return '${_halves(value)} ${value > 1 ? '${name}s' : name}';
  }
}

/// 1.5 -> "1½", 0.5 -> "½", 2 -> "2".
String _halves(double value) {
  final whole = value.floor();
  final half = value - whole >= 0.5;
  return '${whole == 0 && half ? '' : whole}${half ? '½' : ''}';
}

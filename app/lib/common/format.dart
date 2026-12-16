// Romanian number and English date formats used across screens.
// Numbers use a decimal comma ("1,5", "8,99 lei"), as in the mockup.
import 'package:engine/engine.dart';

const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// A price in bani as lei: 899 -> "8,99 lei".
String formatLei(int bani) {
  final lei = bani ~/ 100;
  final rest = (bani % 100).toString().padLeft(2, '0');
  return '$lei,$rest lei';
}

/// A number with a decimal comma and no trailing zeros: 1.5 -> "1,5", 3.0 -> "3".
String formatDecimal(double value) {
  final text = value == value.roundToDouble() ? value.round().toString() : value.toString();
  return text.replaceAll('.', ',');
}

/// "Wednesday 16 December".
String formatLongDate(DateTime date) => '${_weekdays[date.weekday - 1]} ${date.day} ${_months[date.month - 1]}';

/// "Wed 16 Dec".
String formatShortDate(DateTime date) =>
    '${_weekdays[date.weekday - 1].substring(0, 3)} ${date.day} ${_months[date.month - 1].substring(0, 3)}';

/// A cooking time as on cards: 45 -> "45 min", 150 -> "2 h 30", 180 -> "3 h".
String formatMinutes(int minutes) {
  if (minutes < 60) return '$minutes min';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '$hours h' : '$hours h ${rest.toString().padLeft(2, '0')}';
}

/// How demanding a dish is, as on cards ("Easy", "Slow cook").
String formatLevel(Level level) => switch (level) {
  Level.easy => 'Easy',
  Level.medium => 'Medium',
  Level.slowCook => 'Slow cook',
  Level.weekend => 'Weekend',
};

/// A rounded range with an en dash and a unit: "430–520 kcal".
String formatRange(NumberRange range, String unit) =>
    '${formatDecimal(range.min)}–${formatDecimal(range.max)} $unit';

// Romanian number and English date formats used across screens.
// Numbers use a decimal comma ("1,5", "8,99 lei"), as in the mockup.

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
/// "Thursday".
String weekdayName(DateTime date) => _weekdays[date.weekday - 1];

String formatLongDate(DateTime date) => '${_weekdays[date.weekday - 1]} ${date.day} ${_months[date.month - 1]}';

/// "Wed 16 Dec".
String formatShortDate(DateTime date) =>
    '${_weekdays[date.weekday - 1].substring(0, 3)} ${date.day} ${_months[date.month - 1].substring(0, 3)}';

/// "1 May 1990".
String formatFullDate(DateTime date) => '${date.day} ${_months[date.month - 1]} ${date.year}';

// Romanian number formats, and English and Romanian date formats, used
// across screens.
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

/// "1 May 1990"; with [romanian] "1 mai 1990".
String formatFullDate(DateTime date, {bool romanian = false}) =>
    '${date.day} ${(romanian ? romanianMonths : _months)[date.month - 1]} ${date.year}';

/// Romanian month names, lower case as Romanian writes them.
const romanianMonths = [
  'ianuarie',
  'februarie',
  'martie',
  'aprilie',
  'mai',
  'iunie',
  'iulie',
  'august',
  'septembrie',
  'octombrie',
  'noiembrie',
  'decembrie',
];

/// "3 zile", "21 de zile": a Romanian count with its plural noun ("de" from
/// 20 on, and after a hundred or more that ends in 00).
String romanianCount(int n, String plural) {
  final rest = n % 100;
  return (rest >= 20 || (n >= 100 && rest == 0)) ? '$n de $plural' : '$n $plural';
}

/// "14 decembrie": a day and its month in Romanian.
String formatDayMonthRo(DateTime date) => '${date.day} ${romanianMonths[date.month - 1]}';

// Calendar dates. The engine represents a date as UTC midnight of that day
// (see addDays in plan.dart), so a date never shifts with time zones or
// summer time. "Today" is always the device's local date.

/// The calendar date of the local clock time [now], at UTC midnight.
DateTime calendarDate(DateTime now) {
  final local = now.isUtc ? now.toLocal() : now;
  return DateTime.utc(local.year, local.month, local.day);
}

/// [date] as `yyyy-mm-dd`, the form dates are stored in.
String isoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

/// Reads a `yyyy-mm-dd` date written by [isoDate]. Throws a [FormatException]
/// for anything else.
DateTime parseIsoDate(String text) {
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text);
  if (match == null) throw FormatException('Not a yyyy-mm-dd date', text);
  final [year, month, day] = [for (var i = 1; i <= 3; i++) int.parse(match.group(i)!)];
  final date = DateTime.utc(year, month, day);
  if (date.month != month || date.day != day) throw FormatException('No such date', text);
  return date;
}

/// The next local midnight after [now]: when "today" turns into a new day.
DateTime nextLocalMidnight(DateTime now) {
  final local = now.isUtc ? now.toLocal() : now;
  return DateTime(local.year, local.month, local.day + 1);
}

// Orthodox fasts and feasts for cutting-down goals (research/behaviour/
// habits.md "Lapses", "Religious fasting and feasts"; area 07; all C). Used
// only when the profile's fasting is Orthodox.
//
// - No new step-down during one of the four long fasts (the current step
//   holds), and no "stop" or food-distance step starts during one. Wednesday
//   and Friday fast days do not hold steps (design "fasts.dart"; C).
// - Christmas, Orthodox Easter and the person's name day are pre-filled as
//   celebration days, which the person can untick (H "Lapses"; 04 S4).
//
// Dates are calendar dates at UTC midnight (dates.dart).
import '../plan.dart' show addDays, daysBetween;
import '../profile/profile.dart';

/// Orthodox Easter Sunday in [year], as a Gregorian date: the Julian
/// computus (Meeus) plus 13 days, which holds for 1900–2099.
DateTime orthodoxEaster(int year) {
  if (year < 1900 || year > 2099) throw RangeError.range(year, 1900, 2099, 'year');
  final a = year % 4;
  final b = year % 7;
  final c = year % 19;
  final d = (19 * c + 15) % 30;
  final e = (2 * a + 4 * b - d + 34) % 7;
  final month = (d + e + 114) ~/ 31;
  final day = (d + e + 114) % 31 + 1;
  return DateTime.utc(year, month, day + 13);
}

/// The four long fasts.
enum LongFast {
  /// 15 November – 24 December.
  nativity,

  /// Clean Monday (Easter − 48) to Holy Saturday (Easter − 1).
  greatLent,

  /// The Monday after All Saints (Easter + 57) to 28 June. Some years it is
  /// short; it can be empty when Easter is very late.
  apostles,

  /// 1–14 August.
  dormition,
}

/// One long fast, [start] to [end] inclusive.
class FastPeriod {
  const FastPeriod(this.fast, this.start, this.end);

  final LongFast fast;
  final DateTime start;
  final DateTime end;

  /// Whether [date]'s calendar day is inside the fast; a time of day on the
  /// last day still counts.
  bool contains(DateTime date) => daysBetween(start, date) >= 0 && daysBetween(date, end) >= 0;

  @override
  bool operator ==(Object other) =>
      other is FastPeriod && other.fast == fast && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(fast, start, end);
}

/// The long fasts that fall in [year], in calendar order. An empty Apostles'
/// fast is left out.
List<FastPeriod> longFasts(int year) {
  final easter = orthodoxEaster(year);
  final apostlesStart = addDays(easter, 57);
  final apostlesEnd = DateTime.utc(year, 6, 28);
  return [
    FastPeriod(LongFast.greatLent, addDays(easter, -48), addDays(easter, -1)),
    if (!apostlesStart.isAfter(apostlesEnd)) FastPeriod(LongFast.apostles, apostlesStart, apostlesEnd),
    FastPeriod(LongFast.dormition, DateTime.utc(year, 8, 1), DateTime.utc(year, 8, 14)),
    FastPeriod(LongFast.nativity, DateTime.utc(year, 11, 15), DateTime.utc(year, 12, 24)),
  ];
}

/// The long fast [date] falls in, or null.
FastPeriod? longFastOn(DateTime date) {
  for (final period in longFasts(date.year)) {
    if (period.contains(date)) return period;
  }
  return null;
}

/// Whether [date] is in one of the four long fasts. Only these hold steps.
bool inLongFast(DateTime date) => longFastOn(date) != null;

/// Whether [date] is in the last 7 days of a long fast: no new caffeine
/// step then if the person reports feeling unwell (H "Lapses").
bool inLastWeekOfFast(DateTime date) {
  final period = longFastOn(date);
  return period != null && daysBetween(date, period.end) < 7;
}

/// Whether [fasting] is one of the Orthodox patterns, the only ones these
/// dates apply to (H "Religious fasting and feasts").
bool keepsOrthodoxFasts(Fasting? fasting) =>
    fasting == Fasting.orthodoxGeneral || fasting == Fasting.orthodoxStrict || fasting == Fasting.orthodoxMonastic;

/// The celebration days pre-filled for [year]: Christmas, Orthodox Easter
/// and, when the person enters one, their [nameDay] (only its month and day
/// are read; 29 February falls on the 28th in other years). Nouri has no
/// name-day data, so it is never guessed (design S25).
Set<DateTime> celebrationPrefills(int year, {DateTime? nameDay}) => {
  DateTime.utc(year, 12, 25),
  orthodoxEaster(year),
  if (nameDay != null) _sameDay(year, nameDay),
};

DateTime _sameDay(int year, DateTime date) {
  final leap = DateTime.utc(year, 2, 29).month == 2;
  if (date.month == 2 && date.day == 29 && !leap) return DateTime.utc(year, 2, 28);
  return DateTime.utc(year, date.month, date.day);
}

/// The Romanian Orthodox fast-day calendar as the planner uses it (0002 #9,
/// 0013 Q14 hard filter "fast days"): for a date and the person's fasting
/// answer, the fast that day requires, on the lattice strict ⊂ oil ⊂ fish ⊂
/// none of the planner (`RecipeFast`).
///
/// What it knows: Orthodox Easter (Julian computus, revised Julian calendar
/// for the fixed feasts, as the Romanian Orthodox Church keeps them), the four
/// fasting seasons (Great Lent, the Apostles', Dormition and Nativity fasts),
/// Wednesdays and Fridays, the three fixed single fast days (5 January,
/// 29 August, 14 September) and the fast-free weeks. Only the fish days that
/// fall the same way every year are in it: the Annunciation (25 March, when it
/// is not in Holy Week), Palm Sunday and the Transfiguration (6 August).
///
/// What it does not know (said plainly, 0002 #9): the yearly dispensations
/// of the Romanian Patriarchate's calendar (for example the 14 fish days of
/// the 2026 Nativity fast, or fish on weekends of the Apostles' fast). No
/// machine-readable official source was found, so those days are planned
/// one step stricter than the calendar may allow (oil instead of fish), never
/// looser. The Old Calendar (13 days later) is not supported. Cheesefare week
/// (no meat, dairy and eggs allowed) has no level of its own on the lattice,
/// so it is planned as a fish day (stricter: no dairy or eggs either).
///
/// Strictness (the person's answer, 0002 #9): a general faster keeps the fast
/// days but not the no-oil days (every strict day becomes an oil day);
/// strict keeps the calendar as above; monastic also fasts on Mondays and
/// keeps every weekday of the fasting seasons and every ordinary Wednesday,
/// Friday and Monday without oil. Evidence: research/areas/07 [24]–[27]
/// (Orthodox fast days remove meat, dairy and eggs, and on strict days fish,
/// oil and wine; monastic fasting is stricter); the day rules themselves are
/// the Church's, summarised by the OCA fasting outline and basilica.ro ([27]).
/// Ramadan and "other" fasting do not change which dishes fit a dinner (a
/// Ramadan fast ends at sunset), so they add no rule here.
library;

import '../plan.dart';
import '../planner/model.dart';
import '../profile/profile.dart';

/// Orthodox Easter Sunday of [year] as a Gregorian date (UTC midnight), from
/// the Julian computus (Meeus) plus the 13 days between the calendars, which
/// holds for 1900–2099.
DateTime orthodoxEaster(int year) {
  if (year < 1900 || year > 2099) throw ArgumentError.value(year, 'year', 'Only 1900–2099 are supported');
  final a = year % 4;
  final b = year % 7;
  final c = year % 19;
  final d = (19 * c + 15) % 30;
  final e = (2 * a + 4 * b - d + 34) % 7;
  final month = (d + e + 114) ~/ 31;
  final day = (d + e + 114) % 31 + 1;
  return addDays(DateTime.utc(year, month, day), 13);
}

/// The fast [date] requires for someone who answered [fasting], or null when
/// the day has no food rule for them (no fast, a fast-free day, Ramadan,
/// "other").
RecipeFast? fastOn(DateTime date, Fasting? fasting) => switch (fasting) {
  Fasting.orthodoxGeneral => switch (_orthodoxDay(date, monastic: false)) {
    RecipeFast.strict => RecipeFast.oil,
    final other => other,
  },
  Fasting.orthodoxStrict => _orthodoxDay(date, monastic: false),
  Fasting.orthodoxMonastic => _orthodoxDay(date, monastic: true),
  Fasting.none || Fasting.ramadan || Fasting.other || null => null,
};

RecipeFast? _orthodoxDay(DateTime date, {required bool monastic}) {
  final d = DateTime.utc(date.year, date.month, date.day);
  final easter = orthodoxEaster(d.year);
  final off = daysBetween(easter, d);
  final (month, day, weekday) = (d.month, d.day, d.weekday);
  final weekend = weekday == DateTime.saturday || weekday == DateTime.sunday;

  // Fixed single fast days (Theophany eve, the Beheading of St John, the
  // Exaltation of the Cross): strict, whatever the weekday.
  if ((month == 1 && day == 5) || (month == 8 && day == 29) || (month == 9 && day == 14)) return RecipeFast.strict;
  // Fast-free: 25 December – 4 January, Bright Week, the week after
  // Pentecost, the week after the Sunday of the Publican and the Pharisee.
  if ((month == 12 && day >= 25) || (month == 1 && day <= 4)) return null;
  if (off >= 1 && off <= 6) return null;
  if (off >= 50 && off <= 56) return null;
  if (off >= -69 && off <= -64) return null;
  // Cheesefare week: no meat (see the library comment on the lattice).
  if (off >= -55 && off <= -49) return RecipeFast.fish;

  // Great Lent and Holy Week.
  if (off >= -48 && off <= -1) {
    if (off == -7) return RecipeFast.fish; // Palm Sunday
    if (off >= -6) return RecipeFast.strict; // Holy Week
    if (month == 3 && day == 25) return RecipeFast.fish; // the Annunciation
    return weekend ? RecipeFast.oil : RecipeFast.strict;
  }

  final apostles = off >= 57 && (month < 6 || (month == 6 && day <= 28));
  final dormition = month == 8 && day >= 1 && day <= 14;
  final nativity = (month == 11 && day >= 15) || (month == 12 && day <= 24);
  if (month == 12 && day == 24) return RecipeFast.strict; // Christmas Eve
  if (apostles || dormition || nativity) {
    if (dormition && day == 6) return RecipeFast.fish; // the Transfiguration
    if (weekday == DateTime.wednesday || weekday == DateTime.friday) return RecipeFast.strict;
    if (monastic && !weekend) return RecipeFast.strict;
    return RecipeFast.oil;
  }

  // Ordinary Wednesdays and Fridays (and Mondays for monastics).
  if (weekday == DateTime.wednesday || weekday == DateTime.friday || (monastic && weekday == DateTime.monday)) {
    return monastic ? RecipeFast.strict : RecipeFast.oil;
  }
  return null;
}

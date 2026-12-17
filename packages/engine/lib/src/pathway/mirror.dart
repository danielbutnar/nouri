// "What Nouri has noticed" (spine gap SG-6): the pattern mirror. At day 7,
// day 14, then every 28 days, Nouri tells the person back how they actually
// eat, in a few plain lines they can correct. The rule engine decides the
// content here; templates or the model word it (0012 research line 8).
//
// Evidence (grades as the research files give them):
// - Every log gives something personal back; tailored feedback works
//   (research/behaviour/01 S1: A for behaviour, B for retention).
// - Day-7 and day-14 mini-reviews in the first fortnight (01 S11, B/C).
// - "Explains patterns in plain words" (research/behaviour/README stage 2).
// - The person can correct it: the log never overrules what they said
//   (0013 Q12, never silent; Baseline.logShowsFewer).
// - Under the eating-disorder gate, under 18 or before the eating
//   questions: no counts, no amounts, nothing about completeness, no
//   corrections, and nothing about sweets, sweet drinks, caffeine,
//   alcohol, takeaway, eating out or late eating (0003 part 4.1; 0012 §1
//   gate; gaps S2).
// - Positive or neutral only, never a deficit; nothing when nothing is
//   noticed (behaviour.dart's rule for log feedback).
import '../models/plan.dart';
import '../plan.dart' show daysBetween;
import 'baseline.dart';
import 'eating_log.dart';
import 'gates.dart';

/// The days the mirror shows on: day 7 and day 14 of observing, then every
/// [mirrorEveryDays] after day 14.
const mirrorFirstDays = [7, 14];

/// Days between later mirrors (monthly; C).
const mirrorEveryDays = 28;

/// Logged days before the mirror has anything honest to say (grade C).
const mirrorMinLoggedDays = 4;

/// Lines a mirror shows at most (05 S1: 2–3 options; a short card, C).
const mirrorMaxLines = 4;

/// One thing Nouri noticed.
sealed class Noticing {
  const Noticing();
}

/// The usual time of a meal.
class UsualTime extends Noticing {
  const UsualTime(this.slot, this.minute);

  final MealSlot slot;
  final int minute;

  @override
  bool operator ==(Object other) => other is UsualTime && other.slot == slot && other.minute == minute;

  @override
  int get hashCode => Object.hash(slot, minute);
}

/// Where most main meals came from: home, or out and ready-made.
class MainMealsMostly extends Noticing {
  const MainMealsMostly({required this.home, required this.count, required this.of});

  /// Mostly home (else mostly out or ready-made).
  final bool home;

  /// Main meals from there, and main meals with a place told. Hidden when
  /// the mirror is words-only.
  final int count;
  final int of;

  @override
  bool operator ==(Object other) =>
      other is MainMealsMostly && other.home == home && other.count == count && other.of == of;

  @override
  int get hashCode => Object.hash(home, count, of);
}

/// A meal the person has often.
class OftenEats extends Noticing {
  const OftenEats(this.usual);

  final Usual usual;

  @override
  bool operator ==(Object other) => other is OftenEats && other.usual == usual;

  @override
  int get hashCode => usual.hashCode;
}

/// A drink on most logged days.
class DrinkHabit extends Noticing {
  const DrinkHabit(this.kind, this.days);

  final DrinkKind kind;

  /// Days it was logged in the window. Hidden when words-only.
  final int days;

  @override
  bool operator ==(Object other) => other is DrinkHabit && other.kind == kind && other.days == days;

  @override
  int get hashCode => Object.hash(kind, days);
}

/// The part of the day when sweets, sweet drinks, takeaway, late snacks or
/// cravings cluster (the cue map), with the cue chip most often there.
class HabitMoment extends Noticing {
  const HabitMoment(this.moment);

  final CueMoment moment;

  @override
  bool operator ==(Object other) => other is HabitMoment && other.moment == moment;

  @override
  int get hashCode => moment.hashCode;
}

/// The log shows fewer than the person said: which is closer? The person
/// answers; nothing changes until they do.
class WhichIsCloser extends Noticing {
  const WhichIsCloser(this.item, this.said);

  final BaselineItem item;
  final Days said;

  @override
  bool operator ==(Object other) => other is WhichIsCloser && other.item == item && other.said == said;

  @override
  int get hashCode => Object.hash(item, said);
}

/// What the mirror shows.
class Mirror {
  const Mirror({required this.lines, required this.wordsOnly, required this.observedDay});

  final List<Noticing> lines;

  /// No counts: [MainMealsMostly.count], [DrinkHabit.days] are not shown.
  final bool wordsOnly;

  /// The day of observing it is for (7, 14, 42, …).
  final int observedDay;
}

/// The mirror milestone day on [today] for someone observing since
/// [observingSince], or null when today is not one: 7, 14, then 14 + 28k.
/// Missed milestones are not caught up: the next one comes on its day.
int? mirrorMilestone(DateTime observingSince, DateTime today) {
  final day = daysBetween(dayOf(observingSince), dayOf(today)) + 1;
  if (mirrorFirstDays.contains(day)) return day;
  if (day > 14 && (day - 14) % mirrorEveryDays == 0) return day;
  return null;
}

/// The latest milestone on or before [today], so a mirror not yet seen
/// (the app was not opened on the day) still shows once; null before day 7.
int? latestMilestone(DateTime observingSince, DateTime today) {
  final day = daysBetween(dayOf(observingSince), dayOf(today)) + 1;
  if (day < mirrorFirstDays.first) return null;
  if (day < 14) return 7;
  return 14 + ((day - 14) ~/ mirrorEveryDays) * mirrorEveryDays;
}

/// Tags of habit-goal foods: a usual carrying any is left out under the
/// gate (the same set as [restrictionTiles]).
const _goalTags = {EatingTag.sweet, EatingTag.sweetDrink, EatingTag.takeaway, EatingTag.caffeine, EatingTag.alcohol};

/// The mirror due on [today], or null: at the latest milestone not yet
/// [seenMilestone], with at least [mirrorMinLoggedDays] logged days and at
/// least one line to say.
Mirror? mirrorDue({
  required DateTime observingSince,
  required DateTime today,
  required Baseline baseline,
  required EatingLog log,
  required PathGates gates,
  int? seenMilestone,
}) {
  final milestone = latestMilestone(observingSince, today);
  if (milestone == null || (seenMilestone != null && seenMilestone >= milestone)) return null;
  final rows = log.lastDays(today, baselineLookbackDays);
  final logged = EatingLog.loggedDates(rows);
  if (logged.length < mirrorMinLoggedDays) return null;
  final quiet = gates.noRestriction;
  final mainMeals = _mainMeals(rows);
  final lines = <Noticing>[
    // A correction first, so it is never cut by the line limit; none under
    // the gate (it compares the person with a count).
    if (!quiet)
      for (final e in baseline.items.entries)
        if (e.value.logShowsFewer) WhichIsCloser(e.key, e.value.days),
    for (final slot in const [MealSlot.breakfast, MealSlot.lunch, MealSlot.dinner])
      if (baseline.slotMinutes[slot] case final m?) UsualTime(slot, m),
    // Under the gate only "mostly home": "mostly out" includes takeaway.
    if (mainMeals != null && (!quiet || mainMeals.home)) mainMeals,
    for (final slot in const [MealSlot.breakfast, MealSlot.lunch, MealSlot.dinner])
      if (baseline.usuals[slot]?.firstOrNull case final u?)
        if (!quiet || (u.tags.intersection(_goalTags).isEmpty && !u.late)) OftenEats(u),
    ..._drinks(rows, logged.length, quiet: quiet, alcoholAbsent: gates.alcoholAbsent),
    if (!quiet && baseline.cueMoment != null) HabitMoment(baseline.cueMoment!),
  ];
  if (lines.isEmpty) return null;
  return Mirror(lines: lines.take(mirrorMaxLines).toList(), wordsOnly: gates.wordsOnly, observedDay: milestone);
}

/// Main meals with a place told, at least 4, of which most from one kind of
/// place.
MainMealsMostly? _mainMeals(List<EatingEntry> rows) {
  var home = 0;
  var told = 0;
  for (final e in rows) {
    if (e.kind != EntryKind.food || (e.slot != MealSlot.lunch && e.slot != MealSlot.dinner) || e.origin == null) {
      continue;
    }
    told++;
    if (e.origin == FoodOrigin.home) home++;
  }
  if (told < 4) return null;
  if (home * 3 >= told * 2) return MainMealsMostly(home: true, count: home, of: told);
  if ((told - home) * 3 >= told * 2) return MainMealsMostly(home: false, count: told - home, of: told);
  return null;
}

/// Drinks logged on at least half of the logged days. Under the gate, only
/// water and tea (caffeine is a habit goal); alcohol never when it must be
/// absent (that is for the safety rules, not a mirror line).
List<DrinkHabit> _drinks(List<EatingEntry> rows, int loggedDays, {required bool quiet, required bool alcoholAbsent}) {
  final days = <DrinkKind, Set<DateTime>>{};
  for (final e in rows) {
    if (e.drink case final kind?) (days[kind] ??= {}).add(e.date);
  }
  return [
    for (final kind in DrinkKind.values)
      if ((days[kind]?.length ?? 0) * 2 >= loggedDays &&
          (days[kind]?.length ?? 0) > 0 &&
          (!quiet || kind == DrinkKind.water || kind == DrinkKind.tea) &&
          !(alcoholAbsent && kind == DrinkKind.alcohol))
        DrinkHabit(kind, days[kind]!.length),
  ];
}

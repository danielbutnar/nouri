// The behaviour rules from docs/audits/behaviour-v2.md and record 0012:
// the week ring (counted days and rest days), the one personal line Nouri
// gives back after a log, the short recall of yesterday, the "when I ...,
// I will ..." plan check, and the weekly review. Pure and deterministic,
// like the reminder rules (reminders.dart), so every threshold is tested
// here and the app only words the outcome.
//
// Evidence (grades as the research files give them):
// - A day counts when 2 eating occasions are logged, any mode (0012 research
//   line 2; research/behaviour/01 S1, S4: reward coverage, not
//   completeness; C as a target).
// - "Not today" records a rest day, which is a complete day for Nouri (01
//   S8; research/behaviour/README §3; 0012 §3).
// - Every log gives something personal back (0012 research line 3; 01 S1:
//   tailored feedback, A for behaviour). Positive or neutral only, never a
//   deficit, never kcal; nothing when no rule fires (no invented praise).
// - Recall of yesterday in about a minute, "don't remember" a valid answer
//   (02 S3, B for multi-pass recall, C for the short form).
// - If-then plans that say what to do, not what to avoid (03 S1, B; the
//   negation check is a C design choice).
// - A weekly review of about 60 seconds, default Sunday evening (01 S2, B;
//   03 S9, A; 0012 §4).
import 'dates.dart';
import 'food/taxonomy.dart';
import 'plan.dart' show addDays, daysBetween;
import 'reminders.dart' show countedOccasions, silenceDays;

/// How a day shows on the week ring.
enum DayMark {
  /// 2 or more eating occasions logged.
  counted,

  /// The person chose "Not today": a rest day, complete for Nouri.
  rest,

  /// Today, not counted yet: still open.
  open,

  /// An earlier day that did not count. Shown neutral, never as a failure.
  quiet,
}

/// The seven days ending on [today], oldest first, from the eating
/// [occasions] per date and the [restDays].
List<DayMark> weekMarks({
  required DateTime today,
  required Map<DateTime, int> occasions,
  required Set<DateTime> restDays,
}) => [
  for (var k = 6; k >= 0; k--)
    () {
      final date = addDays(today, -k);
      if ((occasions[date] ?? 0) >= countedOccasions) return DayMark.counted;
      if (restDays.contains(date)) return DayMark.rest;
      return k == 0 ? DayMark.open : DayMark.quiet;
    }(),
];

/// Food groups an observation can name: ones the evidence links with
/// long-term health (research/areas, longevity: pulses and fish), so a
/// count of them is a positive note, never a target.
const observedGroups = ['legumes', 'fish-seafood'];

/// Days in a week with a group, from which an observation names it.
const groupDaysToMention = 2;

/// The [observedGroups] among [foods] (taxonomy ids, as recipes link
/// them). Unknown ids are ignored.
Set<String> observedGroupsIn(Iterable<String> foods, FoodTaxonomy taxonomy) => {
  for (final food in foods)
    if (taxonomy.lookup(food) != null && observedGroups.contains(taxonomy.topGroup(food).id))
      taxonomy.topGroup(food).id,
};

/// What Nouri says back after a log.
sealed class LogObservation {
  const LogObservation();
}

/// The first log after [silentDays] quiet days: a warm welcome, never a
/// list of missed days (0012 §3; 01 S5).
class WelcomeBack extends LogObservation {
  const WelcomeBack(this.silentDays);

  final int silentDays;

  @override
  bool operator ==(Object other) => other is WelcomeBack && other.silentDays == silentDays;

  @override
  int get hashCode => silentDays.hashCode;
}

/// This log made today count; [countedThisWeek] includes today.
class DayCounted extends LogObservation {
  const DayCounted(this.countedThisWeek);

  final int countedThisWeek;

  @override
  bool operator ==(Object other) => other is DayCounted && other.countedThisWeek == countedThisWeek;

  @override
  int get hashCode => countedThisWeek.hashCode;
}

/// This log had [group]; [days] in the last 7 (today included) had it.
class GroupDays extends LogObservation {
  const GroupDays(this.group, this.days);

  /// One of [observedGroups].
  final String group;
  final int days;

  @override
  bool operator ==(Object other) => other is GroupDays && other.group == group && other.days == days;

  @override
  int get hashCode => Object.hash(group, days);
}

/// The one observation for a log made on [today], or null when no rule
/// fires.
///
/// - [occasionsBefore] and [occasionsAfter]: today's eating occasions
///   before and after this log.
/// - [occasions]: every stored day's occasions (today's may be either).
/// - [groupsByDay]: the [observedGroups] logged per date, today's
///   including this log; [loggedGroups]: the groups in this log.
/// - [gated]: the eating-disorder or under-18 gate (0012 §1): no
///   completeness wording at all.
LogObservation? logObservation({
  required DateTime today,
  required int occasionsBefore,
  required int occasionsAfter,
  required Map<DateTime, int> occasions,
  required Map<DateTime, Set<String>> groupsByDay,
  required Set<String> loggedGroups,
  required bool gated,
}) {
  if (occasionsBefore == 0) {
    DateTime? last;
    for (final e in occasions.entries) {
      if (e.value > 0 && e.key.isBefore(today) && (last == null || e.key.isAfter(last))) last = e.key;
    }
    if (last != null) {
      final silent = daysBetween(last, today);
      if (silent >= silenceDays) return WelcomeBack(silent);
    }
  }
  if (!gated && occasionsBefore < countedOccasions && occasionsAfter >= countedOccasions) {
    var counted = 1;
    for (var k = 1; k < 7; k++) {
      if ((occasions[addDays(today, -k)] ?? 0) >= countedOccasions) counted++;
    }
    return DayCounted(counted);
  }
  for (final group in observedGroups) {
    if (!loggedGroups.contains(group)) continue;
    var days = 0;
    for (var k = 0; k < 7; k++) {
      final date = addDays(today, -k);
      if (k == 0 || (groupsByDay[date]?.contains(group) ?? false)) days++;
    }
    if (days >= groupDaysToMention) return GroupDays(group, days);
  }
  return null;
}

/// One meal of yesterday, as remembered (02 S3).
enum RecallAnswer {
  usual,
  somethingElse,
  skipped,

  /// A valid answer: it counts nothing against anyone.
  dontRemember,
}

/// Eating occasions a recall adds: a usual or something else each count
/// once; skipped and "don't remember" add nothing.
int recallOccasions(Iterable<RecallAnswer> answers) =>
    answers.where((a) => a == RecallAnswer.usual || a == RecallAnswer.somethingElse).length;

/// Words that turn an if-then plan into an avoidance plan, English and
/// Romanian (folded: no diacritics). Avoidance plans work less well and can
/// backfire (03 S1); Nouri asks for a replacement instead.
const avoidanceWords = {
  'not',
  "don't",
  'dont',
  'no',
  'never',
  'avoid',
  'stop',
  'skip',
  'without',
  "won't",
  'wont',
  'nu',
  'fara',
  'evit',
  'evita',
  'nici',
  'niciodata',
  'renunt',
};

/// The avoidance words in [text], in order (empty when the plan says what
/// to do).
List<String> avoidanceIn(String text) {
  final folded = _fold(text.toLowerCase());
  return [
    for (final word in folded.split(RegExp(r"[^a-z']+")))
      if (avoidanceWords.contains(word)) word,
  ];
}

String _fold(String text) {
  const from = 'ăâîșşțţ';
  const to = 'aaisstt';
  final out = StringBuffer();
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    final i = from.indexOf(char);
    out.write(i < 0 ? char : to[i]);
  }
  return out.toString();
}

/// How a day went with the current habit; no reason is ever asked.
enum HabitTick { yes, partly, notToday }

/// How a day felt, told by the person (02 S10). Optional, one tap.
enum DayRating { good, ok, hard }

/// The review's default day and the hour it shows from (0012 §4: Sunday
/// evening, before 21:30).
const reviewWeekday = DateTime.sunday;
const reviewFromMinute = 17 * 60;
const reviewUntilMinute = 21 * 60 + 30;

/// What the weekly review shows.
class WeeklyReview {
  const WeeklyReview({required this.counted, required this.rest, required this.bestDay});

  /// Counted days in the 7 days ending on the review day.
  final int counted;

  /// Rest days in them.
  final int rest;

  /// The day to ask "what made it easier?" about: the latest day rated
  /// good, else the latest counted day. Null when there is none, and then
  /// the question is not asked.
  final DateTime? bestDay;

  @override
  bool operator ==(Object other) =>
      other is WeeklyReview && other.counted == counted && other.rest == rest && other.bestDay == bestDay;

  @override
  int get hashCode => Object.hash(counted, rest, bestDay);
}

/// The weekly review due at [now], or null: only on [reviewWeekday] between
/// [reviewFromMinute] and [reviewUntilMinute], at least a week after
/// [startedOn], and not once it was [answeredOn] that day.
WeeklyReview? weeklyReview({
  required DateTime now,
  required Map<DateTime, int> occasions,
  required Set<DateTime> restDays,
  required Map<DateTime, DayRating> ratings,
  DateTime? startedOn,
  DateTime? answeredOn,
}) {
  final today = calendarDate(now);
  final minute = now.hour * 60 + now.minute;
  if (today.weekday != reviewWeekday || minute < reviewFromMinute || minute >= reviewUntilMinute) return null;
  if (startedOn == null || daysBetween(startedOn, today) < 6) return null;
  if (answeredOn == today) return null;
  final marks = weekMarks(today: today, occasions: occasions, restDays: restDays);
  DateTime? best;
  for (var k = 0; k < 7 && best == null; k++) {
    final date = addDays(today, -k);
    if (ratings[date] == DayRating.good) best = date;
  }
  for (var k = 0; k < 7 && best == null; k++) {
    if (marks[6 - k] == DayMark.counted) best = addDays(today, -k);
  }
  return WeeklyReview(
    counted: marks.where((m) => m == DayMark.counted).length,
    rest: marks.where((m) => m == DayMark.rest).length,
    bestDay: best,
  );
}

/// How the next week should feel, chosen in the review (0013 Q3; 05 S1:
/// 2–3 options).
enum NextWeek { lighter, same, stretch }

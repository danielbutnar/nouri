// Counting, weekly goals, offers and maintenance for cutting-down goals
// (research/behaviour/habits.md, "H" below: S1, S2, S9, "Sweets and sweet
// drinks", "Less fast food", "Progress feedback", "Lapses", "More fixed
// rules"; design "progress.dart"). Nouri never changes a goal by itself: the
// engine says when to offer, the person decides (H S2).
//
// Evidence (grades as H gives them):
// - A count, a self-set weekly goal and weekly feedback against the
//   person's own baseline (H S1; B, adjacent: 0.42 vs 0.26 [73]; d = 0.40
//   [75]). The target is weekly, so one heavy day never "fails" anything (04
//   S4).
// - Steps of about a quarter of the usual, at most one a day; never a goal
//   of 0 by default (H S2; C).
// - Advance after at least 3 weeks on a step and the goal met in 3 of the
//   last 4; ease after 2 weeks above (H S2; C).
// - No streaks: "days at or under your goal this month" never resets
//   mid-month (H S1; 0012 row 6; B/C, broken streaks lower engagement).
// - Reached, then light contact; drift back is expected [33] (H S9; B).
import 'dart:math' as math;

import '../plan.dart' show addDays, daysBetween;
import 'caffeine.dart';
import 'kinds.dart';

/// Cue chips on a counted tap (H S1: where, with whom, tired, stressed,
/// bored, treat; time is automatic).
enum CueChip { atHome, atWork, out, alone, withOthers, tired, stressed, bored, treat }

/// One tap on the counter (or a counted meal log).
class CountedEvent {
  const CountedEvent({
    required this.date,
    required this.minute,
    this.count = 1,
    this.cues = const {},
    this.lostControl = false,
    this.treatingLow = false,
  });

  final DateTime date;
  final int minute;
  final int count;
  final Set<CueChip> cues;

  /// The "lost control" chip (H "More fixed rules").
  final bool lostControl;

  /// Sugar taken to treat a low: never counted, never a lapse (H
  /// "Hypoglycaemia overrides everything").
  final bool treatingLow;
}

/// Counts per date, without `treatingLow` events (H "Hypoglycaemia
/// overrides everything").
Map<DateTime, int> dailyCounts(Iterable<CountedEvent> events) {
  final out = <DateTime, int>{};
  for (final e in events) {
    if (e.treatingLow) continue;
    out[e.date] = (out[e.date] ?? 0) + e.count;
  }
  return out;
}

/// The days with a "lost control" tag (for `CutDownAccess.of`).
List<DateTime> lostControlDates(Iterable<CountedEvent> events) => [
  for (final e in events)
    if (e.lostControl) e.date,
];

/// A low was logged on or after [stepStart]: the step holds and the "tell
/// your diabetes team" line repeats (H "Cutting sweet drinks on insulin").
bool lowLoggedSince(Iterable<CountedEvent> events, DateTime stepStart) =>
    events.any((e) => e.treatingLow && !e.date.isBefore(stepStart));

/// The weekly step for a usual weekly count: about a quarter, at least 1,
/// at most 7 (one a day) (H S2; C).
int weeklyStep(int usualPerWeek) => (usualPerWeek / 4).round().clamp(1, 7);

/// The first weekly goal suggested: `max(1, usual − step)` (H S2, "Sweets"
/// step 4: 21 → 16, 7 → 5; design E19).
int firstWeeklyTarget(int usualPerWeek) => math.max(1, usualPerWeek - weeklyStep(usualPerWeek));

/// The next weekly goal from [current]: one step down, never under the end
/// goal, and never 0 unless the end goal is "none" (H S2: the lowest
/// suggested goal is 1 a week).
int nextWeeklyTarget({required int current, required int usualPerWeek, required EndGoal end}) {
  final floor = end.point == EndPoint.none ? 0 : math.max(1, end.weekly);
  return math.min(current, math.max(floor, current - weeklyStep(usualPerWeek)));
}

/// Before a cut of about one sweet drink a day or more from the usual
/// count the dose was set on, on insulin or a sulfonylurea: "Tell your
/// diabetes team" (H "Cutting sweet drinks on insulin"; C). The total cut
/// from [usualPerWeek] is compared, not one step (a step is at most 7 a
/// week), and a cut of exactly one a day counts (more protective than H's
/// "more than one").
bool tellTeamBeforeCut({required int usualPerWeek, required int toWeekly}) => usualPerWeek - toWeekly >= 7;

/// Celebration days in a week from which it is "a special week", not
/// judged (H "Lapses"; C).
const specialWeekDays = 3;

/// Whether [date] can be marked a celebration day now ([today]): only in
/// advance. H "Lapses" (04 S4, planned flexibility) has the person mark a
/// day "in advance", and the lapse sheet never offers a celebration after
/// the fact, so a day is markable while it is still to come, or today
/// before its first tap ([tappedOn] says whether [date] has any tap,
/// counted, taken back or a caffeine drink). Unmarking is always allowed:
/// it only puts a day back in the count (design; C).
bool celebrationMarkable({required DateTime date, required DateTime today, required bool tappedOn}) {
  final days = daysBetween(today, date);
  return days > 0 || (days == 0 && !tappedOn);
}

/// One week's count against its goal.
class WeekResult {
  const WeekResult({required this.start, required this.count, required this.goal, required this.celebrationDays});

  /// The first of the 7 days.
  final DateTime start;

  /// Counted, without celebration days.
  final int count;

  /// The weekly goal in effect that week (not prorated for celebrations).
  final int goal;
  final int celebrationDays;

  /// A special week (3 or more celebration days): shown, not judged.
  bool get special => celebrationDays >= specialWeekDays;

  /// Met, not met, or null for a special week.
  bool? get met => special ? null : count <= goal;

  /// Whether this week met [goal] (another step's goal), or null.
  bool? metGoal(int goal) => special ? null : count <= goal;
}

/// The week from [start] (7 days), counting [counts] without
/// [celebrations]; the goal is not prorated (H "Lapses": lenient by design).
WeekResult weekResult({
  required DateTime start,
  required Map<DateTime, int> counts,
  required Set<DateTime> celebrations,
  required int goal,
}) {
  var count = 0;
  var celebrating = 0;
  for (var k = 0; k < 7; k++) {
    final date = addDays(start, k);
    if (celebrations.contains(date)) {
      celebrating++;
    } else {
      count += counts[date] ?? 0;
    }
  }
  return WeekResult(start: start, count: count, goal: goal, celebrationDays: celebrating);
}

/// Full weeks on a step before the next is offered (H S2; C).
const weeksBeforeAdvance = 3;

/// Weeks looked at, and how many must meet the current goal (H S2; C).
const advanceWindow = 4;
const advanceNeeded = 3;

/// Weeks in a row above the goal before "make it easier" (H S2; C).
const easeAfterWeeks = 2;

/// Offer the next step: at least 3 full weeks on the current step, and the
/// current goal met in 3 of the last 4 full weeks (a week on an earlier step
/// counts only if it met the current goal) (H S2). [weeks] are full weeks,
/// oldest first. Never during a low on insulin or a sulfonylurea, or inside
/// a long fast (H "Hypoglycaemia", "Religious fasting").
bool advanceOffered({
  required List<WeekResult> weeks,
  required int currentGoal,
  required int weeksOnStep,
  bool lowSinceStep = false,
  bool fastHoldsSteps = false,
}) {
  if (lowSinceStep || fastHoldsSteps || weeksOnStep < weeksBeforeAdvance) return false;
  final last = weeks.length <= advanceWindow ? weeks : weeks.sublist(weeks.length - advanceWindow);
  return last.where((w) => w.metGoal(currentGoal) ?? false).length >= advanceNeeded;
}

/// Offer "make it easier" (back one step): the last 2 weeks were both on
/// the current goal and above it. Weeks on an earlier step do not count, so
/// it is never offered right after an advance. Never framed as failure (H
/// S2). Special weeks break the run.
bool easeOffered({required List<WeekResult> weeks, required int currentGoal}) {
  if (weeks.length < easeAfterWeeks) return false;
  return weeks
      .sublist(weeks.length - easeAfterWeeks)
      .every((w) => w.goal == currentGoal && w.metGoal(currentGoal) == false);
}

/// Reached: the current weekly goal is the end goal and the advance rule is
/// met on it (H S9).
bool endReached({required int currentGoal, required EndGoal end, required bool advanceMet}) =>
    currentGoal <= end.weekly && advanceMet;

/// The caffeine end target was met in each of the last 4 judged weeks in a
/// row (H S9; C). [weeksMet]: oldest first, null for a special week, which
/// breaks the run.
bool caffeineReached(List<bool?> weeksMet) =>
    weeksMet.length >= caffeineReachedWeeks &&
    weeksMet.sublist(weeksMet.length - caffeineReachedWeeks).every((m) => m == true);

/// Whether the 7 days from [start] met the caffeine [goal], or null for a
/// special week (design "kinds.dart" caffeine end goals; H S9). Celebration
/// days are left out; days without a record are not judged.
///
/// - "Less caffeine overall": the average mg a day is at or under the
///   target (a weekly frame, so one heavy day does not fail it). A drink
///   without a sourced value (instant coffee, green tea) makes the known mg
///   a floor: over the target is not met, at or under is not judged (null),
///   so unknown intake never counts toward "reached".
/// - "Less coffee": the average coffee cups a day is at or under the target.
/// - "No caffeine after lunch": nothing caffeinated after the cut-off for
///   [bedtimeMinute] ([afterCutOff]; decaf excluded) on any day.
/// - "Coffee-free": no coffee cups on any day.
bool? caffeineWeekMet({
  required CaffeineEndGoal goal,
  required DateTime start,
  required Map<DateTime, List<DrinkAt>> days,
  required Set<DateTime> celebrations,
  int bedtimeMinute = defaultBedtimeMinute,
}) {
  final judged = <List<DrinkAt>>[];
  var celebrating = 0;
  for (var k = 0; k < 7; k++) {
    final date = addDays(start, k);
    if (celebrations.contains(date)) {
      celebrating++;
    } else if (days[date] case final drinks?) {
      judged.add(drinks);
    }
  }
  if (celebrating >= specialWeekDays) return null;
  if (judged.isEmpty) return null;
  return switch (goal.goal) {
    CaffeineGoal.lessCaffeine => _lessCaffeineMet(judged, goal.mgPerDay!),
    CaffeineGoal.lessCoffee =>
      judged.map(coffeeCups).reduce((a, b) => a + b) / judged.length <= goal.cupsPerDay! + 1e-9,
    CaffeineGoal.noneAfterLunch => judged.every(
      (d) => d.every((drink) => !drink.caffeinated || !afterCutOff(drink.minute, bedtimeMinute: bedtimeMinute)),
    ),
    CaffeineGoal.coffeeFree => judged.every((d) => coffeeCups(d) == 0),
  };
}

bool? _lessCaffeineMet(List<List<DrinkAt>> judged, double target) {
  final days = judged.map(dayCaffeine).toList();
  final mean = days.map((d) => d.mg).reduce((a, b) => a + b) / days.length;
  if (mean > target + 1e-9) return false;
  return days.any((d) => d.atLeast) ? null : true;
}

/// The regular-eating anchor (H "Sweets" step 3; C): a sweet moment after a
/// gap of 4 h or more without eating on the same day means the first plan
/// offered is a planned snack, before any count or distance step. For every
/// sweets and sweet-drink goal (design S23). [sweetMoments] and
/// [eatingTimes] are wall-clock times. With nothing eaten earlier that day,
/// the gap is counted from 07:00 ([regularEatingDayStartMinute]), so a
/// sweet at 15:00 after no breakfast or lunch is a hunger moment (more
/// protective; C).
bool regularEatingAnchorFirst({required List<DateTime> sweetMoments, required List<DateTime> eatingTimes}) {
  for (final moment in sweetMoments) {
    DateTime? last;
    for (final t in [...eatingTimes, ...sweetMoments]) {
      if (t.year == moment.year && t.month == moment.month && t.day == moment.day && t.isBefore(moment)) {
        if (last == null || t.isAfter(last)) last = t;
      }
    }
    final gap = last == null
        ? moment.hour * 60 + moment.minute - regularEatingDayStartMinute
        : moment.difference(last).inMinutes;
    if (gap >= regularEatingGapMinutes) return true;
  }
  return false;
}

/// The gap that makes a sweet moment a hunger moment (H "Sweets" step 3).
const regularEatingGapMinutes = 4 * 60;

/// Where the day's first gap is counted from when nothing was eaten earlier
/// (C).
const regularEatingDayStartMinute = 7 * 60;

/// The fast-food baseline answers (H "Less fast food" step 2).
enum FastFoodBucket {
  none(0),
  one(1),
  two(2),
  three(3),

  /// 4–6: counted as 5 (midpoint; C).
  fourToSix(5),

  /// 7+: counted as 7 (C).
  sevenPlus(7);

  const FastFoodBucket(this.perWeek);

  final int perWeek;
}

/// The fast-food ladder (H "Less fast food" step 4); each step is offered
/// by the advance rule and taken only when the person agrees.
enum FastFoodStep {
  /// One fewer a week than usual, for at least 3 weeks.
  oneFewer,
  planReplacementNight,

  /// "Better order when you go" (B, one small RCT [54]).
  betterOrder,

  /// The person's own ceiling.
  ownCeiling,
}

/// The first fast-food target: one fewer a week than usual; from a usual of
/// 1 (or 0), "better order" instead of a lower count (H step 3: never zero
/// by default). [weeklyGoal] is null when the step is not a count.
({FastFoodStep step, int? weeklyGoal}) firstFastFoodTarget(int usualPerWeek) => usualPerWeek >= 2
    ? (step: FastFoodStep.oneFewer, weeklyGoal: usualPerWeek - 1)
    : (step: FastFoodStep.betterOrder, weeklyGoal: null);

/// The ladder's next step, or null at the last.
FastFoodStep? nextFastFoodStep(FastFoodStep step) =>
    step.index + 1 < FastFoodStep.values.length ? FastFoodStep.values[step.index + 1] : null;

/// The review week for fast food (H step 6).
const fastFoodReviewWeek = 4;

/// At week 4, "one fewer" not met by the advance rule (fewer than 3 of the
/// first 4 weeks): offer "better order when you go" (H step 6, "has not met
/// 'one fewer' by week 4"; "Measures"). A person between the two rules
/// always gets one of the offers.
bool betterOrderAtReview(List<WeekResult> weeksOnOneFewer) =>
    weeksOnOneFewer.length >= fastFoodReviewWeek &&
    weeksOnOneFewer.take(fastFoodReviewWeek).where((w) => w.met ?? false).length < advanceNeeded;

/// "Days at or under your goal this month": days of [today]'s calendar
/// month up to [today], from the goal's [startedOn], with a count at or
/// under the daily share of [weeklyGoal], celebration days left out. A day
/// with no tap counts as 0, as in [weekResult] ([dailyCounts] keeps no
/// zero days). It never resets mid-month (H S1; 0012 row 6). For per-day
/// goals only: fast food is weekly and is shown by [weekResult].
int daysAtOrUnderThisMonth({
  required Map<DateTime, int> counts,
  required int weeklyGoal,
  required DateTime startedOn,
  required DateTime today,
  Set<DateTime> celebrations = const {},
}) {
  var days = 0;
  for (var date = DateTime.utc(today.year, today.month); !date.isAfter(today); date = addDays(date, 1)) {
    if (daysBetween(startedOn, date) < 0 || celebrations.contains(date)) continue;
    if ((counts[date] ?? 0) * 7 <= weeklyGoal) days++;
  }
  return days;
}

/// Days after the start before the one cue-map insight (H "Progress
/// feedback").
const insightAfterDays = 14;

/// The one personal insight from the cue map: "Most of your sweet drinks
/// are 14:00–16:00 at work."
class CueInsight {
  const CueInsight({required this.fromMinute, required this.toMinute, this.cue});

  final int fromMinute;
  final int toMinute;

  /// The chip on most of those events, if any.
  final CueChip? cue;

  @override
  bool operator ==(Object other) =>
      other is CueInsight && other.fromMinute == fromMinute && other.toMinute == toMinute && other.cue == cue;

  @override
  int get hashCode => Object.hash(fromMinute, toMinute, cue);
}

/// The insight, from 14 days after [startedOn]: over the last 14 days, the
/// 2-hour window holding most (more than half) of the counted occasions,
/// each event weighted by its count, and the chip on more than half of
/// those (H "Progress feedback"; C for the window, the share and the 14
/// days). Windows start on even hours (00:00–02:00, ..., 22:00–24:00), a
/// fixed grid so the line reads as plain times (C).
CueInsight? cueInsight({required List<CountedEvent> events, required DateTime startedOn, required DateTime today}) {
  if (daysBetween(startedOn, today) < insightAfterDays) return null;
  final counted = events.where((e) {
    final ago = daysBetween(e.date, today);
    return !e.treatingLow && e.count > 0 && ago >= 0 && ago < insightAfterDays;
  }).toList();
  if (counted.isEmpty) return null;
  int weight(Iterable<CountedEvent> list) => list.fold(0, (sum, e) => sum + e.count);
  final windows = <int, List<CountedEvent>>{};
  for (final e in counted) {
    windows.putIfAbsent(e.minute ~/ 120, () => []).add(e);
  }
  final top = windows.entries.reduce((a, b) => weight(b.value) > weight(a.value) ? b : a);
  final topWeight = weight(top.value);
  if (topWeight * 2 <= weight(counted)) return null;
  CueChip? cue;
  var cueWeight = 0;
  for (final chip in CueChip.values) {
    final n = weight(top.value.where((e) => e.cues.contains(chip)));
    if (n * 2 > topWeight && n > cueWeight) {
      cue = chip;
      cueWeight = n;
    }
  }
  return CueInsight(fromMinute: top.key * 120, toMinute: top.key * 120 + 120, cue: cue);
}

/// Over-precision (H "More fixed rules"; gaps S2; C): the same day's count
/// edited 3 or more times, on 2 days within 14 days, gives a soft check-in
/// and the SCOFF re-screen offer. [editsPerDay]: edits per counted date.
bool overPrecision(Map<DateTime, int> editsPerDay, DateTime today) =>
    editsPerDay.entries.where((e) {
      final ago = daysBetween(e.key, today);
      return ago >= 0 && ago < 14 && e.value >= 3;
    }).length >=
    2;

/// After the end goal is reached (H S9).
enum MaintenanceMode {
  keepCounting,

  /// One question in the weekly review: "About how many this week?"
  weeklyEstimate,
  stopTracking,
}

/// The default once reached (H S9).
const defaultMaintenance = MaintenanceMode.weeklyEstimate;

/// Drift: 2 weekly estimates in a row above the end goal (or 2 monthly
/// answers "drifting", once a monthly review exists) offers "restart at your
/// last step", never at the baseline, with no lapse wording (H S9).
bool driftOffered({required List<int> weeklyEstimates, required EndGoal end, List<bool> monthlyDrifting = const []}) {
  bool lastTwo<T>(List<T> list, bool Function(T) test) =>
      list.length >= 2 && test(list[list.length - 1]) && test(list[list.length - 2]);
  return lastTwo(weeklyEstimates, (n) => n > end.weekly) || lastTwo(monthlyDrifting, (d) => d);
}

/// Whether a goal counts toward the gaps S2 restriction-risk metric: while
/// any count or estimate is kept, in maintenance too (H S9; the metric is
/// not built yet, design rule 10).
bool countsTowardRestrictionRisk({required bool active, MaintenanceMode? maintenance}) =>
    active || (maintenance != null && maintenance != MaintenanceMode.stopTracking);

/// A counter tap and a meal log within this many minutes count once (H
/// "Cross-counting"; C).
const dedupeMinutes = 30;

/// How many occasions [taps] and [mealLogs] make together: a tap and a log
/// within 30 minutes count once (each pairs at most once).
int dedupedCount({required List<DateTime> taps, required List<DateTime> mealLogs}) {
  final logs = [...mealLogs]..sort();
  final used = List.filled(logs.length, false);
  var pairs = 0;
  for (final tap in [...taps]..sort()) {
    var best = -1;
    for (var i = 0; i < logs.length; i++) {
      if (used[i] || logs[i].difference(tap).inMinutes.abs() > dedupeMinutes) continue;
      if (best < 0 || logs[i].difference(tap).abs() < logs[best].difference(tap).abs()) best = i;
    }
    if (best >= 0) {
      used[best] = true;
      pairs++;
    }
  }
  return taps.length + mealLogs.length - pairs;
}

/// "Count sugar in my tea/coffee" is off by default (H "What counts").
const countSugarInTeaByDefault = false;

/// Up to this volume a container counts as 1 sweet drink; from a bigger
/// bottle the person counts glasses (H "What counts").
const oneContainerMaxMl = 500;

/// Sweet drinks for one container of [volumeMl]: 1 up to 500 mL, else null
/// (the person counts glasses).
int? containerCount(int volumeMl) => volumeMl <= oneContainerMaxMl ? 1 : null;

/// The counters an energy drink counts toward: caffeine always, sweet
/// drinks unless sugar-free (diet drinks do not count) (H "Cross-counting").
/// Only the active goal's counter is shown.
Set<CutDownKind> energyDrinkCounts({required bool sugarFree}) => {
  CutDownKind.caffeine,
  if (!sugarFree) CutDownKind.sweetDrinks,
};

/// Days before an offer shows again after a choice: "Hold this step", "Not
/// yet", "Go back one step", "Make it easier" or a step taken. One change a
/// week (H "Goal structure" steps 3, 4 and 6; S2; C).
const offerPauseDays = 7;

/// The first day an offer may show again after a choice made on [today].
DateTime nextOfferFrom(DateTime today) => addDays(today, offerPauseDays);

/// Whether an offer may show on [today], with offers paused until
/// [offerFrom] (null: not paused).
bool offerOpenOn(DateTime? offerFrom, DateTime today) => offerFrom == null || !today.isBefore(offerFrom);

/// The first day of the goal week holding [today]: weeks run from the
/// goal's [startedOn] (H S1: weekly feedback).
DateTime goalWeekStart({required DateTime startedOn, required DateTime today}) =>
    addDays(startedOn, 7 * (math.max(0, daysBetween(startedOn, today)) ~/ 7));

/// The first days of the full goal weeks from [startedOn] before [today],
/// oldest first. A week is full once its 7th day has passed, so the week
/// holding [today] is never judged (04 S4: a weekly frame).
List<DateTime> fullWeekStarts({required DateTime startedOn, required DateTime today}) => [
  for (var k = 0; addDays(startedOn, 7 * k + 6).isBefore(today); k++) addDays(startedOn, 7 * k),
];

/// "Make it easier" (H S2): one step back up from [current], never above
/// the person's [usualPerWeek]. A step is [weeklyStep], or one a week for
/// fast food (H "Less fast food"). Taken again it goes up again, never back
/// down; at the usual it stays.
int easierWeeklyTarget({required int current, required int usualPerWeek, bool fastFood = false}) =>
    math.max(current, math.min(usualPerWeek, current + (fastFood ? 1 : weeklyStep(usualPerWeek))));

/// The maintenance choices once reached, the default first (H S9).
/// Caffeine has no weekly estimate: its end goals are mg, cups or a time of
/// day, not one weekly count, so "About how many this week?" would have no
/// unit; keep counting comes first there (C).
List<MaintenanceMode> maintenanceModes(CutDownKind kind) => kind == CutDownKind.caffeine
    ? const [MaintenanceMode.keepCounting, MaintenanceMode.stopTracking]
    : const [MaintenanceMode.weeklyEstimate, MaintenanceMode.keepCounting, MaintenanceMode.stopTracking];

/// Caffeine drift in maintenance: the end target not met in the last 2
/// judged weeks in a row ([caffeineWeekMet], oldest first; null weeks are
/// special and skipped), as [driftOffered] for counts (H S9; C).
bool caffeineDriftOffered(List<bool?> weeksMet) {
  final judged = weeksMet.whereType<bool>().toList();
  return judged.length >= 2 && !judged[judged.length - 1] && !judged[judged.length - 2];
}

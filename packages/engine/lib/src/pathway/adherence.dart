// How the active step is going (spine gap SG-14): adherence from the daily
// ticks of an if-then step, or from weekly results (phase 8's cut-down
// weeks), the habit-strength check, and the offers that follow. Every
// offer is a question the person answers; nothing moves on its own.
//
// Evidence (grades as the research files give them):
// - Habit strength with the 4-item Self-Report Behavioural Automaticity
//   Index (SRBAI, 1–7) every 14 days (research/behaviour/03 S2, B for habit
//   formation; 14 days is Nouri's choice, C).
// - Step-down of habit reminders, and the offer of the next rung, when the
//   step is done on at least 5 of 7 days for 3 weeks and SRBAI is at least
//   5 on two checks in a row (0012 §3 "Habit-plan reminders"; 03 S2
//   graduation; C, Nouri design rule). Nouri always asks first.
// - "Add a second change" only after the first is at least 70% for 2 weeks
//   (03 S3, line 148; C).
// - Completion under 40% over 2 weeks offers "make it easier / change the
//   cue" (03 Measures, line 439; C); so do 4 or more "Not today" in 14 days
//   (0012 §3; C).
// - Below 3 of 7 days for 2 weeks offers to step reminders back up (0012
//   §3 "Step-up"; C).
// - Habits take a median of about 2 months, with a huge spread (Singh 2024,
//   0012 research line 6): no offer is ever a deadline.
import '../behaviour.dart' show HabitTick;
import '../dates.dart';
import 'eating_log.dart' show dayOf;
import '../plan.dart' show addDays, daysBetween;
// The 0012 §3 thresholds are the reminder rules' own, shared so the two
// never drift apart.
import '../reminders.dart' show stepDownDays, stepDownWeeks, stepUpBelowDays, stepUpWeeks;

/// Days between habit-strength checks (03 S2: 14, Nouri's choice).
const srbaiEveryDays = 14;

/// The habit-strength score from which a habit counts as formed (03 S2;
/// C).
const srbaiFormed = 5.0;

/// The share for "add a second change" (03 S3; C).
const secondChangeShare = .7;

/// The share under which "make it easier" is offered (03 Measures; C).
const makeEasierShare = .4;

/// "Not today" ticks in 14 days that offer an easier step (0012 §3).
const notTodayEaseCount = 4;

/// The window the share offers look at, in days.
const adherenceWindowDays = 14;

/// One SRBAI check: four answers from 1 ("strongly disagree") to 7.
class SrbaiCheck {
  SrbaiCheck(this.on, List<int> answers) : answers = List.unmodifiable(answers) {
    if (answers.length != 4 || answers.any((a) => a < 1 || a > 7)) {
      throw ArgumentError.value(answers, 'answers', 'Four answers from 1 to 7');
    }
  }

  final DateTime on;
  final List<int> answers;

  double get mean => answers.reduce((a, b) => a + b) / 4;

  Map<String, Object?> toJson() => {'on': isoDate(on), 'answers': answers};

  static SrbaiCheck fromJson(Map<String, Object?> json) =>
      SrbaiCheck(parseIsoDate(json['on'] as String), (json['answers'] as List).cast<int>());

  @override
  bool operator ==(Object other) =>
      other is SrbaiCheck && other.on == on && other.answers.join(',') == answers.join(',');

  @override
  int get hashCode => Object.hash(on, answers.join(','));
}

/// Whether a habit-strength check is due on [today] for a step started on
/// [startedOn]: every [srbaiEveryDays] days, never before the first 14.
bool srbaiDue({required DateTime startedOn, required List<SrbaiCheck> checks, required DateTime today}) {
  final day = dayOf(today);
  if (daysBetween(startedOn, day) < srbaiEveryDays) return false;
  final last = checks
      .where((c) => !c.on.isBefore(startedOn))
      .map((c) => c.on)
      .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
  return last == null || daysBetween(last, day) >= srbaiEveryDays;
}

/// The last two checks since [startedOn], at least [srbaiEveryDays] apart,
/// are both at least [srbaiFormed].
bool srbaiFormedTwice(List<SrbaiCheck> checks, DateTime startedOn) {
  final since = checks.where((c) => !c.on.isBefore(startedOn)).toList()..sort((a, b) => a.on.compareTo(b.on));
  if (since.length < 2) return false;
  final last = since[since.length - 1];
  final previous = since[since.length - 2];
  // Two checks in a row means two 14-day checks, not two answers a day
  // apart (0012 §3).
  return daysBetween(previous.on, last.on) >= srbaiEveryDays &&
      last.mean >= srbaiFormed &&
      previous.mean >= srbaiFormed;
}

/// One week of a step: days done against the week's goal. [done] counts a
/// "partly" as half, so it is a double.
class WeekOutcome {
  const WeekOutcome({required this.start, required this.done, this.target, this.met});

  /// The week's first day.
  final DateTime start;

  /// Days done (ticks), or the count phase 8 reports.
  final double done;

  /// The week's goal in days, when it has one.
  final int? target;

  /// Met or not, when the source says (phase 8's `WeekResult.met`; null for
  /// a special week, which never counts against anyone).
  final bool? met;

  @override
  bool operator ==(Object other) =>
      other is WeekOutcome && other.start == start && other.done == done && other.target == target && other.met == met;

  @override
  int get hashCode => Object.hash(start, done, target, met);
}

/// The value of a tick: yes 1, partly ½, "not today" 0.
double tickValue(HabitTick tick) => switch (tick) {
  HabitTick.yes => 1,
  HabitTick.partly => .5,
  HabitTick.notToday => 0,
};

/// The full weeks (7 days each) of a step started on [startedOn], up to
/// and including the week that ends on [today] or before.
List<WeekOutcome> weeksFromTicks({
  required Map<DateTime, HabitTick> ticks,
  required DateTime startedOn,
  required DateTime today,
  int? target,
}) {
  final day = dayOf(today);
  final out = <WeekOutcome>[];
  for (var start = startedOn; !addDays(start, 6).isAfter(day); start = addDays(start, 7)) {
    var done = 0.0;
    for (var k = 0; k < 7; k++) {
      final tick = ticks[addDays(start, k)];
      if (tick != null) done += tickValue(tick);
    }
    out.add(WeekOutcome(start: start, done: done, target: target));
  }
  return out;
}

/// What the ticks say over the last [adherenceWindowDays] days.
class Adherence {
  const Adherence({required this.share, required this.notToday, required this.days});

  /// Done days over days in the window (yes 1, partly ½). Days before the
  /// step started are not in the window.
  final double share;

  /// "Not today" ticks in the window.
  final int notToday;

  /// Days in the window (fewer than 14 early in a step).
  final int days;

  static Adherence of({required Map<DateTime, HabitTick> ticks, required DateTime startedOn, required DateTime today}) {
    final day = dayOf(today);
    var from = addDays(day, -(adherenceWindowDays - 1));
    if (from.isBefore(startedOn)) from = startedOn;
    final days = daysBetween(from, day) + 1;
    if (days <= 0) return const Adherence(share: 0, notToday: 0, days: 0);
    var done = 0.0;
    var rest = 0;
    for (var k = 0; k < days; k++) {
      final t = ticks[addDays(from, k)];
      if (t == null) continue;
      done += tickValue(t);
      if (t == HabitTick.notToday) rest++;
    }
    return Adherence(share: done / days, notToday: rest, days: days);
  }
}

/// The offers the ticks and checks make now. Each is a question; the app
/// asks at most one at a time, in this order: [makeEasier] first (a hard
/// patch matters most), then [nextRung], then [secondChange].
class StepOffers {
  const StepOffers({
    this.makeEasier = false,
    this.nextRung = false,
    this.stepDownReminders = false,
    this.secondChange = false,
    this.stepUpReminders = false,
  });

  /// "Make it easier, or change the cue?"
  final bool makeEasier;

  /// "This looks easy now. Ready for the next step?"
  final bool nextRung;

  /// "Fewer reminders for this one?" (same rule as [nextRung], 0012 §3).
  final bool stepDownReminders;

  /// "Add a second change?" (03 S3).
  final bool secondChange;

  /// "Reminders back on for this?" (0012 §3).
  final bool stepUpReminders;

  bool get any => makeEasier || nextRung || stepDownReminders || secondChange || stepUpReminders;

  @override
  bool operator ==(Object other) =>
      other is StepOffers &&
      other.makeEasier == makeEasier &&
      other.nextRung == nextRung &&
      other.stepDownReminders == stepDownReminders &&
      other.secondChange == secondChange &&
      other.stepUpReminders == stepUpReminders;

  @override
  int get hashCode => Object.hash(makeEasier, nextRung, stepDownReminders, secondChange, stepUpReminders);

  @override
  String toString() =>
      'StepOffers(easier: $makeEasier, next: $nextRung, stepDown: $stepDownReminders, second: $secondChange, stepUp: $stepUpReminders)';
}

/// The offers for a daily if-then step. [mayStretch] and [mayStart] come
/// from the gates: a hold or a slow pace removes every "more" offer, never
/// the easier one. [lowPeriod] keeps reminders where they are (0012 §3:
/// no step-down during low periods). [queuedOrSecond] is true when a step
/// is already queued.
StepOffers offersFromTicks({
  required Map<DateTime, HabitTick> ticks,
  required List<SrbaiCheck> checks,
  required DateTime startedOn,
  required DateTime today,
  required bool mayStretch,
  required bool mayStart,
  bool lowPeriod = false,
  bool queuedOrSecond = false,
}) {
  final day = dayOf(today);
  final ran = daysBetween(startedOn, day) + 1;
  final a = Adherence.of(ticks: ticks, startedOn: startedOn, today: day);
  final weeks = weeksFromTicks(ticks: ticks, startedOn: startedOn, today: day);
  final full = ran >= adherenceWindowDays;
  final lastThree = weeks.length >= stepDownWeeks ? weeks.sublist(weeks.length - stepDownWeeks) : const <WeekOutcome>[];
  final formed =
      lastThree.length == stepDownWeeks &&
      lastThree.every((w) => w.done >= stepDownDays) &&
      srbaiFormedTwice(checks, startedOn);
  final lastTwo = weeks.length >= stepUpWeeks ? weeks.sublist(weeks.length - stepUpWeeks) : const <WeekOutcome>[];
  // "Not today" 4 or more times in 14 days offers an easier step at once
  // (0012 §3); a low share needs the full 2 weeks (03 Measures).
  final easier = a.notToday >= notTodayEaseCount || (full && a.share < makeEasierShare);
  return StepOffers(
    makeEasier: easier,
    nextRung: formed && mayStretch,
    stepDownReminders: formed && !lowPeriod,
    secondChange:
        full && !easier && a.share >= secondChangeShare && mayStart && mayStretch && !queuedOrSecond && !formed,
    stepUpReminders: lastTwo.length == stepUpWeeks && lastTwo.every((w) => w.done < stepUpBelowDays),
  );
}

/// Weeks judged for a weekly step, from phase 8 (`advanceWindow`,
/// `advanceNeeded`, `easeAfterWeeks`): the next rung after 3 met of the
/// last 4 judged weeks, an easier step after 2 judged weeks in a row not
/// met. A special week ([WeekOutcome.met] null) is skipped, never counted
/// against anyone. Phase 8's own offers win once it is merged; this keeps
/// the spine's view the same.
const weeksAdvanceWindow = 4;
const weeksAdvanceNeeded = 3;
const weeksEaseAfter = 2;

/// The offers for a weekly step (a phase 8 cut-down goal), from its
/// [weeks]. Only the next-rung and easier offers apply; reminders and a
/// second change follow the daily rules.
StepOffers offersFromWeeks({required List<WeekOutcome> weeks, required bool mayStretch}) {
  final judged = [
    for (final w in weeks)
      if (w.met != null) w.met!,
  ];
  final window = judged.length <= weeksAdvanceWindow ? judged : judged.sublist(judged.length - weeksAdvanceWindow);
  final easier = judged.length >= weeksEaseAfter && judged.sublist(judged.length - weeksEaseAfter).every((m) => !m);
  return StepOffers(
    makeEasier: easier,
    nextRung: !easier && mayStretch && window.where((m) => m).length >= weeksAdvanceNeeded,
  );
}

// The weekly review on the path (spine gaps SG-13, SG-23): it shows how the
// active step went against the person's own baseline, then lighter / same /
// stretch moves the step's goal and the plan load. Reminders are a separate
// choice. It builds on the logging review in behaviour.dart.
//
// Evidence (grades as the research files give them):
// - A weekly review of about 60 seconds: what went well, what got in the
//   way, keep, adjust or make easier (research/behaviour/03 S9, A for goal
//   setting with feedback; 01 S2, B; 0012 §4).
// - Progress against the person's own baseline, positive only; no
//   denominator and no numbers under the gate (0012 §1; 0015 D5).
// - Goals move one step at a time, with consent, never above 6 of 7
//   (03 S9, C for the rule; 0013 Q3 for cooking sessions).
// - Stretch is not offered while a hold is on or the pace is steady or
//   slower (0015 D1).
// - Feedback is always about the step, never a compliance score (0013 Q13).
import 'dart:math' as math;

import '../behaviour.dart' show NextWeek, WeeklyReview;
import 'adherence.dart';
import 'gates.dart';
import 'goal.dart';
import 'ladder.dart';
import 'pathway.dart';

/// The most days a week a step's goal asks (03 S9: never above 6 of 7, so
/// missed days are expected). The person may still type 7 on a stepper.
const stepGoalMaxDays = 6;

/// How the active step went this week.
class PathStepProgress {
  const PathStepProgress({required this.done, required this.goal, this.baselineDays, required this.wordsOnly});

  /// Days done this week (ticks; "partly" is half).
  final double done;
  final ProcessGoal goal;

  /// The person's days a week before the step, when known.
  final int? baselineDays;

  /// Say it in words only: no counts, no "of 7" (the gate, or words-only
  /// feedback from a condition).
  final bool wordsOnly;

  /// Better than before the step: more days for an add, plan or swap step,
  /// fewer for a reduction. The positive line to say; false when the
  /// baseline is not known.
  bool get betterThanBaseline => baselineDays != null && (goal.atMost ? done < baselineDays! : done > baselineDays!);

  /// Met the week's goal (an open goal is met by any day done).
  bool get goalMet => goal.metBy(done);
}

/// What the review shows.
class SpineReview {
  const SpineReview({required this.logging, required this.options, this.step});

  /// The logging part: counted days, rest days, best day (behaviour.dart).
  final WeeklyReview logging;

  /// The active step's week, when a step is active.
  final PathStepProgress? step;

  /// The choices for next week, in order. "Lighter" whenever a step is
  /// active (easing is never held back); stretch only when the gates allow
  /// it.
  final List<NextWeek> options;
}

/// The review for the week that ends on the review day, from the logging
/// [review] (null when none is due), the [pathway] and this [week]'s
/// outcome for the active step.
SpineReview? spineReview({
  required WeeklyReview? review,
  required Pathway pathway,
  required PathGates gates,
  WeekOutcome? week,
}) {
  if (review == null) return null;
  final active = pathway.active;
  return SpineReview(
    logging: review,
    step: active == null || week == null
        ? null
        : PathStepProgress(
            done: week.done,
            goal: active.goal,
            baselineDays: active.step.baselineDays,
            wordsOnly: gates.wordsOnly,
          ),
    options: [
      if (active != null) NextWeek.lighter,
      NextWeek.same,
      if (active != null && gates.mayStretch && _canStretch(active)) NextWeek.stretch,
    ],
  );
}

bool _canStretch(ActiveStep active) {
  final days = active.goal.days;
  if (active.goal.open || days == null) return false;
  // A ceiling (a reduction) gets harder going down, to none; a floor going
  // up, to [stepGoalMaxDays], and a swap never past the days the old habit
  // had.
  if (active.goal.atMost) return days > 0;
  return days < _floorCap(active);
}

int _floorCap(ActiveStep active) => active.step.direction == StepDirection.swap
    ? math.min(stepGoalMaxDays, math.max(1, active.step.baselineDays ?? stepGoalMaxDays))
    : stepGoalMaxDays;

/// [pathway] after the person chose [choice] in the review. "Lighter" asks
/// one day fewer for a floor goal (at least 1) and allows one more under a
/// ceiling (never above the baseline); "stretch" the reverse, only when
/// the gates allow it. An open goal stays open. Anything the gates do not
/// allow leaves the path as it was.
Pathway applyNextWeek(Pathway pathway, NextWeek choice, PathGates gates) {
  final active = pathway.active;
  if (active == null || choice == NextWeek.same) return pathway;
  if (choice == NextWeek.stretch && (!gates.mayStretch || !_canStretch(active))) return pathway;
  final days = active.goal.days;
  if (active.goal.open || days == null) return pathway;
  final harder = choice == NextWeek.stretch;
  if (active.goal.atMost) {
    final base = active.step.baselineDays ?? 7;
    final next = harder ? math.max(days - 1, 0) : math.min(days + 1, math.max(base, days));
    return next == days ? pathway : pathway.withGoal(ProcessGoal.atMost(next));
  }
  final next = harder ? math.min(days + 1, _floorCap(active)) : math.max(days - 1, 1);
  return next == days ? pathway : pathway.withGoal(ProcessGoal.days(next));
}

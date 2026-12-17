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
import 'lapse.dart' show smallerGoal;
import 'pathway.dart';

/// How the active step went this week.
class PathStepProgress {
  const PathStepProgress({
    required this.done,
    required this.goal,
    required this.direction,
    this.baselineDays,
    required this.wordsOnly,
    this.special = false,
  });

  /// Days done this week (ticks; "partly" is half), or phase 8's count.
  final double done;
  final ProcessGoal goal;
  final StepDirection direction;

  /// The person's days a week before the step, when known.
  final int? baselineDays;

  /// Say it in words only: no counts, no "of 7" (the gate, or words-only
  /// feedback from a condition).
  final bool wordsOnly;

  /// A special week (phase 8 celebrations): never judged.
  final bool special;

  /// Better than before the step, the positive line to say: fewer under a
  /// ceiling, more days for an add or plan step, and for a swap any swap
  /// at all (none were made before it). False when the baseline is not
  /// known.
  bool get betterThanBaseline {
    if (direction == StepDirection.swap) return done > 0;
    final base = baselineDays;
    if (base == null) return false;
    return goal.atMost ? done < base : done > base;
  }

  /// Met the week's goal (an open goal is met by any day done); null for a
  /// special week.
  bool? get goalMet => special ? null : goal.metBy(done);
}

/// What the review shows.
class SpineReview {
  const SpineReview({required this.logging, required this.options, this.step, this.movesCooking = false});

  /// The logging part: counted days, rest days, best day (behaviour.dart).
  final WeeklyReview logging;

  /// The active step's week, when a step is active.
  final PathStepProgress? step;

  /// The choices for next week, in order. "Lighter" when a smaller goal
  /// exists (easing is never held back by a hold); stretch only when the
  /// gates allow it.
  final List<NextWeek> options;

  /// With no step active, lighter / stretch move the cooking sessions
  /// (0013 Q3: "it rises only with consent, through the weekly review").
  final bool movesCooking;
}

/// The review for the week that ends on the review day, from the logging
/// [review] (null when none is due), the [pathway] and this [week]'s
/// outcome for the active step. [cookingNow] is the plan's current cooking
/// sessions ([PlanHints.cookingSessionsPerWeek]).
SpineReview? spineReview({
  required WeeklyReview? review,
  required Pathway pathway,
  required PathGates gates,
  WeekOutcome? week,
  int? cookingNow,
}) {
  if (review == null) return null;
  final active = pathway.active;
  if (active == null) {
    final cooking = cookingNow;
    return SpineReview(
      logging: review,
      movesCooking: cooking != null,
      options: [
        if (cooking != null && cooking > 1) NextWeek.lighter,
        NextWeek.same,
        if (cooking != null && cooking < stepGoalCap && gates.mayStretch) NextWeek.stretch,
      ],
    );
  }
  return SpineReview(
    logging: review,
    step: week == null
        ? null
        : PathStepProgress(
            done: week.done,
            goal: active.goal,
            direction: active.step.direction,
            baselineDays: active.step.baselineDays,
            wordsOnly: gates.wordsOnly,
            special: week.met == null && active.step.source == StepSource.cutDown,
          ),
    options: [
      if (smallerGoal(active) != null) NextWeek.lighter,
      NextWeek.same,
      if (_mayStretch(active, gates)) NextWeek.stretch,
    ],
  );
}

/// A harder goal for [active] exists and the gates allow it. A phase 8
/// cut-down goal moves by phase 8's own rule (three weeks, never below its
/// end point), so the spine never stretches it. A ceiling stops at 1:
/// "none" is an end point only phase 8 offers where allowed.
bool _mayStretch(ActiveStep active, PathGates gates) {
  if (!gates.mayStretchStep(active.step) || active.step.source == StepSource.cutDown) return false;
  final days = active.goal.days;
  if (active.goal.open || days == null) return false;
  if (active.goal.atMost) return days > 1;
  return days < _floorCap(active);
}

int _floorCap(ActiveStep active) => active.step.direction == StepDirection.swap
    ? math.min(stepGoalCap, math.max(1, active.step.baselineDays ?? stepGoalCap))
    : stepGoalCap;

/// [pathway] after the person chose [choice] in the review. With a step
/// active: "lighter" is one size smaller ([smallerGoal]), "stretch" one
/// size harder, only when the gates allow it. With none, they move the
/// cooking sessions one step from [cookingNow] (at least 1, stretch never
/// above 6). An open goal stays open. Anything the gates do not allow
/// leaves the path as it was.
Pathway applyNextWeek(Pathway pathway, NextWeek choice, PathGates gates, {int? cookingNow}) {
  if (choice == NextWeek.same) return pathway;
  final active = pathway.active;
  if (active == null) {
    final cooking = cookingNow;
    if (cooking == null) return pathway;
    if (choice == NextWeek.lighter) return cooking > 1 ? pathway.chooseCooking(cooking - 1) : pathway;
    return gates.mayStretch && cooking < stepGoalCap ? pathway.chooseCooking(cooking + 1) : pathway;
  }
  if (choice == NextWeek.lighter) {
    final goal = smallerGoal(active);
    return goal == null ? pathway : pathway.withGoal(goal);
  }
  if (!_mayStretch(active, gates)) return pathway;
  final days = active.goal.days!;
  if (active.goal.atMost) return pathway.withGoal(ProcessGoal.atMost(days - 1));
  return pathway.withGoal(ProcessGoal.days(math.min(days + 1, _floorCap(active))));
}

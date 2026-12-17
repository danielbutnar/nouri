// A lapse, a hard patch or a gap acts on the step, not only on reminders
// (spine gap SG-15). One entry point picks the script from the merged gates
// and offers what to do with the step: keep it, make it smaller, or pause
// it. Nothing is ever marked against the person.
//
// Evidence (grades as the research files give them):
// - A lapse is not a relapse; the reaction to it does more damage than the
//   lapse (research/behaviour/04 S3, S4; 0012 research line 4). Normalise,
//   then one next step.
// - Reward the return: a warm welcome, never a list of missed days
//   (01 S5, B); at day 14 a choice to simplify or pause (0012 §5 win-back
//   wording; C).
// - "Make it easier" after repeated "Not today" (0012 §3; C).
// - The script per condition comes from the merged lapse dimension (0015
//   D7; its order is a design choice, C). Never "make up for it" with food
//   (0015 D7 noCompensation, always on).
import 'dart:math' as math;

import '../conditions/dimensions.dart' show LapseScript;
import '../reminders.dart' show silenceDays;
import 'gates.dart';
import 'goal.dart';
import 'pathway.dart';

/// What can be done with the active step after a lapse or a gap.
enum EaseAction {
  /// Keep the step as it is: the usual, and always first.
  keep,

  /// One size smaller: one day fewer for a floor, one more under a
  /// ceiling (never above the baseline).
  smaller,

  /// Put the step aside for now; it can be resumed.
  pause,
}

/// Days of silence from which welcome-back also offers a pause (0012 §5:
/// "day 14, a choice to simplify or pause").
const welcomeBackPauseDays = 14;

/// The lapse sheet's content.
class LapseResponse {
  const LapseResponse({required this.script, required this.actions});

  /// Which words to use (0015 D7, tightened by the gates).
  final LapseScript script;

  /// What to offer for the step, [EaseAction.keep] first; empty when no
  /// step is active.
  final List<EaseAction> actions;

  /// Never "make up for it" with food (0015 D7): always true.
  bool get noCompensation => true;
}

/// What [script] allows for the step, keep first. One table for the lapse
/// sheet, welcome-back and "make it easier", so the merged script (0015 D7)
/// holds everywhere.
List<EaseAction> _allowedBy(LapseScript script) => switch (script) {
  // One kind line, then done: no choices to make on a low day (0015 D7
  // depression); the step stays.
  LapseScript.oneKindLine => const [EaseAction.keep],
  // The next step is the next regular meal (gaps S1): keep the step or
  // put it aside, never a smaller target of anything food-related.
  LapseScript.nextRegularMeal => const [EaseAction.keep, EaseAction.pause],
  LapseScript.planDidNotFit || LapseScript.lapseNotRelapse => const [EaseAction.keep, EaseAction.smaller],
  LapseScript.standard => const [EaseAction.keep, EaseAction.smaller, EaseAction.pause],
};

/// The response to a lapse on the active step.
LapseResponse lapseResponse(Pathway pathway, PathGates gates) {
  final script = gates.lapseScript;
  return LapseResponse(script: script, actions: _available(pathway, _allowedBy(script)));
}

/// What welcome-back offers for the step after [silentDays] quiet days:
/// nothing before [silenceDays] (no welcome-back then), keep or smaller
/// from day 3, and pause too from day 14 (0012 §5), always within what the
/// merged lapse script allows.
List<EaseAction> welcomeBackActions(Pathway pathway, PathGates gates, int silentDays) {
  if (silentDays < silenceDays) return const [];
  final wanted = [EaseAction.keep, EaseAction.smaller, if (silentDays >= welcomeBackPauseDays) EaseAction.pause];
  final allowed = _allowedBy(gates.lapseScript);
  return _available(pathway, [
    for (final a in wanted)
      if (allowed.contains(a)) a,
  ]);
}

/// "Make it easier" after repeated "Not today" (0012 §3): keep, smaller or
/// pause, within what the merged lapse script allows.
List<EaseAction> makeEasierActions(Pathway pathway, PathGates gates) =>
    _available(pathway, _allowedBy(gates.lapseScript));

/// Nothing when no step is active; drops "smaller" when the step cannot
/// get smaller.
List<EaseAction> _available(Pathway pathway, List<EaseAction> actions) {
  final active = pathway.active;
  if (active == null) return const [];
  return [
    for (final a in actions)
      if (a != EaseAction.smaller || _smaller(active) != null) a,
  ];
}

/// [pathway] after [action] on [today]. Easing is never held back by a
/// hold. With [gates], an action the merged lapse script does not allow
/// (for example a smaller target under the eating gate) changes nothing.
Pathway applyEase(Pathway pathway, EaseAction action, DateTime today, {PathGates? gates}) {
  final active = pathway.active;
  if (active == null) return pathway;
  if (gates != null && !_allowedBy(gates.lapseScript).contains(action)) return pathway;
  return switch (action) {
    EaseAction.keep => pathway,
    EaseAction.pause => pathway.pause(today),
    EaseAction.smaller => switch (_smaller(active)) {
      final goal? => pathway.withGoal(goal),
      null => pathway,
    },
  };
}

/// One size smaller, or null when there is none ([applyNextWeek]'s
/// "lighter" uses the same rule).
ProcessGoal? smallerGoal(ActiveStep active) => _smaller(active);

ProcessGoal? _smaller(ActiveStep active) {
  final goal = active.goal;
  final days = goal.days;
  if (goal.open || days == null) return null;
  if (goal.atMost) {
    final base = active.step.baselineDays ?? 7;
    final next = math.min(days + 1, math.max(base, days));
    return next == days ? null : ProcessGoal.atMost(next);
  }
  final next = math.max(days - 1, 1);
  return next == days ? null : ProcessGoal.days(next);
}

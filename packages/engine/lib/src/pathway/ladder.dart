// The step ladder (spine gaps SG-12, SG-16): every change the person could
// make next, from every source (the generic habit steps, phase 8's cut-down
// goals, 0015 condition goal-changes, the plan load), ranked toward their
// goal and filtered by the merged gates. The person picks one; Nouri
// suggests, never forces.
//
// Evidence (grades as the research files give them):
// - Small, graded, sequenced changes, one keystone change at a time; a
//   ladder of 5–8 steps from the baseline, ordered by estimated impact ×
//   ease; the person picks (research/behaviour/03 S3: A, low certainty,
//   for small changes in gain prevention; B for sequential ≈ simultaneous;
//   C for "small changes give better retention"; graded tasks predicted
//   long-term effect between studies, B. S7 autonomy, A for motivation).
// - Goal setting one step above baseline, never above 6 of 7 (03 S9: A for
//   goal setting, C for the exact rule).
// - Importance and confidence rulers; low confidence means a smaller step
//   (03 S8 COM-B, S10 self-efficacy; the "below 7" cut-off is the MI
//   convention, grade C).
// - The impact weights per goal below are a Nouri design ordering (grade C),
//   drawn from 03 S3's worked example and 0013 Q2/Q3 (Mills 2017: home-
//   cooked mains, C); no trial ranks these steps against each other.
// - If-then plans for diet behaviour (03 S1, A). Food-quality steps, never
//   calorie cuts (03 S3 ethical risks); no
//   reduction or swap step under the eating-disorder gate (gaps S2, C).
import 'dart:math' as math;

import '../profile/profile.dart';
import 'baseline.dart';
import 'gates.dart';

/// Where a candidate step comes from.
enum StepSource {
  /// The generic steps below (the if-then habit plan's home).
  habit,

  /// A phase 8 cut-down goal (sweet drinks, sweets, caffeine, fast food).
  cutDown,

  /// A 0015 condition approach goal-change.
  condition,

  /// More of the plan: cooking sessions, lunch, whole days (0013 Q2, Q3).
  planLoad,
}

/// What kind of change a step is.
enum StepDirection {
  /// Do more of something good (a home breakfast, fruit).
  add,

  /// Replace one thing with another (water for a sweet drink).
  swap,

  /// Have less of something (phase 8 tapers).
  reduce,

  /// Plan or cook more.
  plan;

  /// A swap or a reduction: restriction framing, off under the eating-
  /// disorder gate and under 18 (gaps S2; 0003 parts 4 and 5).
  bool get restricts => this == swap || this == reduce;
}

/// One step the person could take next.
class StepCandidate {
  const StepCandidate({
    required this.id,
    required this.source,
    required this.kind,
    required this.direction,
    required this.impact,
    required this.ease,
    this.item,
    this.baselineDays,
    this.targetDays,
    this.stretch = false,
  }) : assert(impact >= 0 && impact <= 1 && ease >= 0 && ease <= 1);

  /// Stable id: `<source>:<kind>`, for example `habit:homeBreakfast`,
  /// `cutDown:sweetDrinks`, `planLoad:cooking`, `condition:<approach>`.
  final String id;
  final StepSource source;

  /// The kind within its source: a [HabitStep] name, a phase 8
  /// `CutDownKind` name, a plan-load name, or a condition change id.
  final String kind;
  final StepDirection direction;

  /// Estimated impact toward the person's goal, 0–1 (grade C ordering).
  final double impact;

  /// Estimated ease, 0–1: closer to what the person already does is easier.
  final double ease;

  /// The baseline item it moves, when there is one.
  final BaselineItem? item;

  /// The person's current days a week for [item], when known.
  final int? baselineDays;

  /// The suggested days a week: for an add, swap or plan step, at least
  /// this many (for a swap, the days to make the swap); for a reduce step,
  /// at most this many.
  final int? targetDays;

  /// Makes an existing load heavier (whole days, a second main meal): only
  /// when the pace allows stretch (0015 D1).
  final bool stretch;

  /// Impact × ease (03 S3).
  double get score => impact * ease;

  StepCandidate copyWith({int? targetDays, double? ease}) => StepCandidate(
    id: id,
    source: source,
    kind: kind,
    direction: direction,
    impact: impact,
    ease: ease ?? this.ease,
    item: item,
    baselineDays: baselineDays,
    targetDays: targetDays ?? this.targetDays,
    stretch: stretch,
  );

  @override
  bool operator ==(Object other) =>
      other is StepCandidate &&
      other.id == id &&
      other.source == source &&
      other.kind == kind &&
      other.direction == direction &&
      other.impact == impact &&
      other.ease == ease &&
      other.item == item &&
      other.baselineDays == baselineDays &&
      other.targetDays == targetDays &&
      other.stretch == stretch;

  @override
  int get hashCode => Object.hash(id, source, kind, direction, impact, ease, item, baselineDays, targetDays, stretch);

  @override
  String toString() => 'StepCandidate($id, target: $targetDays, score: ${score.toStringAsFixed(3)})';
}

/// The generic steps the engine builds from the baseline (03 S3's example
/// ladder, food-quality steps only).
enum HabitStep {
  /// Three regular meals and planned snacks (gaps S1): first under the
  /// eating-disorder gate or when a condition asks.
  regularMeals,
  homeBreakfast,
  fruitDaily,
  vegetablesAtMeals,

  /// Water or sparkling water instead of a sweet drink at one meal (swap).
  waterForSweetDrink,

  /// Fruit first as the after-dinner sweet (swap).
  fruitFirstDessert,

  /// A planned evening snack before the late hours (add).
  plannedEveningSnack,
}

/// The plan-load steps (0013 Q2, Q3).
enum PlanStep {
  /// One more cooking evening (0013 Q3).
  cooking,

  /// Plan lunch as well as dinner (0013 Q2, one tap).
  lunchToo,

  /// Plan whole days: "offered later as a step on the behaviour ladder,
  /// never pushed" (0013 Q2).
  wholeDays,

  /// Three default snacks on the weekend shopping list (03 S6 environment,
  /// B).
  defaultSnacks,
}

/// The regular-meals step's id.
const regularMealsId = 'habit:regularMeals';

/// The person's own if-then plan as a step (03 S1, A for diet behaviour):
/// what the habit screen writes when no ladder step is active. An early
/// if-then plan is allowed while observing (01 line 210).
const ifThenId = 'habit:ifThen';

/// [ifThenId] as a candidate: an add step with an open goal.
const ifThenCandidate = StepCandidate(
  id: ifThenId,
  source: StepSource.habit,
  kind: 'ifThen',
  direction: StepDirection.add,
  impact: .6,
  ease: .8,
);

/// The most rungs a ladder shows (03 S3: 5–8).
const ladderMaxRungs = 8;

/// The rungs offered at a time (05 S1: 2–3 options).
const offersAtOnce = 3;

/// The suggested days a week for an add step from [baselineDays]: one
/// above, at least 1, never above 6 of 7, so missed days are expected
/// (03 S9; C for the rule).
int suggestedDays(int baselineDays) => (baselineDays + 1).clamp(1, 6);

/// The first weekly target of a reduction from [usualPerWeek]: about a
/// quarter less, at least 1 less, never below 1 a week (phase 8: "none"
/// is its own end point, offered only where allowed). Mirrors phase 8's `firstWeeklyTarget`
/// (progress.dart) so a cut-down step reads the same before and after the
/// phase 8 merge; phase 8's own target wins once its goal is set.
int firstReductionTarget(int usualPerWeek) => math.max(1, usualPerWeek - (usualPerWeek / 4).round().clamp(1, 7));

/// Days a week to make a swap from [usualPerWeek] days with the old habit:
/// about a quarter of them, at least 1 (the same quarter step as a
/// reduction, 03 S3 graded tasks; C).
int swapDays(int usualPerWeek) => math.max(1, (usualPerWeek / 4).round());

/// The 0013 Q3 cooking stepper's starting point from the evenings the
/// person cooks now: 2 for 0–1 evenings, else one above, never above 6;
/// [defaultSessions] when not known. The person's own number always wins.
int cookingSessionsFor(int? baselineEvenings, {int defaultSessions = 3}) {
  if (baselineEvenings == null) return defaultSessions;
  if (baselineEvenings <= 1) return 2;
  return math.min(baselineEvenings + 1, 6);
}

/// Impact per goal (grade C ordering; see the file comment). Goals not
/// named use [Goal.everydayHealth].
const _impact = <String, Map<Goal, double>>{
  'regularMeals': {
    Goal.everydayHealth: .6,
    Goal.longevity: .5,
    Goal.endurance: .8,
    Goal.strength: .8,
    Goal.loseWeight: .6,
  },
  'homeBreakfast': {
    Goal.everydayHealth: .5,
    Goal.longevity: .4,
    Goal.endurance: .7,
    Goal.strength: .7,
    Goal.loseWeight: .5,
  },
  'fruitDaily': {
    Goal.everydayHealth: .7,
    Goal.longevity: .8,
    Goal.endurance: .6,
    Goal.strength: .5,
    Goal.loseWeight: .6,
  },
  'vegetablesAtMeals': {
    Goal.everydayHealth: .8,
    Goal.longevity: .9,
    Goal.endurance: .6,
    Goal.strength: .6,
    Goal.loseWeight: .7,
  },
  'waterForSweetDrink': {
    Goal.everydayHealth: .8,
    Goal.longevity: .8,
    Goal.endurance: .6,
    Goal.strength: .6,
    Goal.loseWeight: .9,
  },
  'fruitFirstDessert': {
    Goal.everydayHealth: .5,
    Goal.longevity: .5,
    Goal.endurance: .4,
    Goal.strength: .4,
    Goal.loseWeight: .6,
  },
  'plannedEveningSnack': {
    Goal.everydayHealth: .4,
    Goal.longevity: .3,
    Goal.endurance: .4,
    Goal.strength: .4,
    Goal.loseWeight: .5,
  },
  'cooking': {Goal.everydayHealth: .8, Goal.longevity: .8, Goal.endurance: .7, Goal.strength: .7, Goal.loseWeight: .8},
  'lunchToo': {Goal.everydayHealth: .5, Goal.longevity: .5, Goal.endurance: .6, Goal.strength: .6, Goal.loseWeight: .5},
  'wholeDays': {
    Goal.everydayHealth: .4,
    Goal.longevity: .4,
    Goal.endurance: .5,
    Goal.strength: .5,
    Goal.loseWeight: .5,
  },
  'defaultSnacks': {
    Goal.everydayHealth: .4,
    Goal.longevity: .4,
    Goal.endurance: .3,
    Goal.strength: .3,
    Goal.loseWeight: .5,
  },
};

/// The impact of step [kind] toward [goals]: the highest over the goals the
/// gates allow (a blocked weight-loss goal is not counted), else everyday
/// health.
double impactOf(String kind, Set<Goal> goals) {
  final table = _impact[kind];
  if (table == null) return .5;
  final counted = goals.isEmpty ? {Goal.everydayHealth} : goals;
  return counted.map((g) => table[g] ?? table[Goal.everydayHealth]!).reduce(math.max);
}

/// Ease from the distance between [baseline] and [target] days a week: 1
/// when it is one step, less the bigger the jump (grade C).
double easeOf({required int? baseline, required int? target}) {
  if (baseline == null || target == null) return .6;
  final jump = (target - baseline).abs();
  return (1.1 - .1 * jump).clamp(.3, 1.0);
}

/// The ladder: the candidates the gates allow, best first, at most
/// [ladderMaxRungs]. [extra] are the other sources' candidates (phase 8
/// cut-down goals, condition goal-changes). [done] are step ids already
/// climbed or active, which are left out. Under [PathGates.regularEatingFirst]
/// regular meals is the only rung until it is climbed
/// ([regularMealsClimbed]; gaps S1).
List<StepCandidate> buildLadder({
  required Baseline baseline,
  required Set<Goal> goals,
  required PathGates gates,
  Iterable<StepCandidate> extra = const [],
  Set<String> done = const {},
  int stepsClimbed = 0,
  bool regularMealsClimbed = false,
}) {
  final counted = {
    for (final g in goals)
      if (g != Goal.loseWeight || gates.weightLossAllowed) g,
  };
  final all = [..._generic(baseline, counted, gates, stepsClimbed), ...extra];
  final seen = <String>{};
  final allowed = [
    for (final c in all)
      if (!done.contains(c.id) && gates.allows(c) && seen.add(c.id)) c,
  ]..sort((a, b) => b.score != a.score ? b.score.compareTo(a.score) : a.id.compareTo(b.id));
  // While regular meals is active or paused it is in [done], so the ladder
  // is empty: the person resumes it or keeps going (start() refuses others).
  if (gates.regularEatingFirst && !regularMealsClimbed) {
    return [...allowed.where((c) => c.id == regularMealsId)];
  }
  return allowed.take(ladderMaxRungs).toList();
}

/// The rungs to offer now: the first [offersAtOnce] of [ladder], or none
/// while a hold is on.
List<StepCandidate> offers(List<StepCandidate> ladder, PathGates gates) =>
    gates.mayStart ? ladder.take(offersAtOnce).toList() : const [];

/// [candidate] made one size smaller when the person's confidence is below
/// 7 of 10 (03 S8/S10; MI rulers, C): an add, swap or plan step asks one
/// day fewer (at least 1); a reduction keeps one more (never above the
/// baseline). Confidence 7 or more, or unknown, keeps it as it is.
StepCandidate sizedForConfidence(StepCandidate candidate, int? confidence) {
  if (confidence == null || confidence >= 7) return candidate;
  final target = candidate.targetDays;
  if (target == null) return candidate;
  if (candidate.direction == StepDirection.reduce && candidate.baselineDays == null) return candidate;
  return switch (candidate.direction) {
    StepDirection.add ||
    StepDirection.plan ||
    StepDirection.swap => candidate.copyWith(targetDays: math.max(1, target - 1)),
    StepDirection.reduce => candidate.copyWith(targetDays: math.min(candidate.baselineDays!, target + 1)),
  };
}

List<StepCandidate> _generic(Baseline baseline, Set<Goal> goals, PathGates gates, int stepsClimbed) {
  final out = <StepCandidate>[];
  StepCandidate habit(HabitStep step, StepDirection dir, BaselineItem? item, int? base, int? target) => StepCandidate(
    id: 'habit:${step.name}',
    source: StepSource.habit,
    kind: step.name,
    direction: dir,
    impact: impactOf(step.name, goals),
    ease: easeOf(baseline: base, target: target),
    item: item,
    baselineDays: base,
    targetDays: target,
  );
  StepCandidate plan(PlanStep step, BaselineItem? item, int? base, int? target, {bool stretch = false}) =>
      StepCandidate(
        id: 'planLoad:${step.name}',
        source: StepSource.planLoad,
        kind: step.name,
        direction: StepDirection.plan,
        impact: impactOf(step.name, goals),
        ease: easeOf(baseline: base, target: target),
        item: item,
        baselineDays: base,
        targetDays: target,
        stretch: stretch,
      );

  final breakfast = baseline.typicalDays(BaselineItem.breakfast);
  // Regular meals: offered whenever the gate or a condition asks for it,
  // or breakfast is rare (gaps S1; 03 S3 example step 2). Its own baseline
  // (days with regular meals) is not asked, so it carries none; its goal is
  // one step above the breakfast days when those are known, else open.
  if (gates.regularEatingFirst || (breakfast != null && breakfast < 3)) {
    out.add(
      habit(HabitStep.regularMeals, StepDirection.add, null, null, breakfast == null ? null : suggestedDays(breakfast)),
    );
  }
  // The food-quality adds: from the baseline when known. When nothing is
  // known yet (setup skipped, little logged) they are still offered, with
  // an open goal, so the ladder is never empty (03 S3 example ladder).
  for (final (item, step) in const [
    (BaselineItem.breakfast, HabitStep.homeBreakfast),
    (BaselineItem.fruit, HabitStep.fruitDaily),
    (BaselineItem.vegetables, HabitStep.vegetablesAtMeals),
  ]) {
    final days = baseline.typicalDays(item);
    if (days == null) {
      out.add(habit(step, StepDirection.add, item, null, null));
    } else if (days < 5) {
      out.add(habit(step, StepDirection.add, item, days, suggestedDays(days)));
    }
  }
  final drinks = baseline.typicalDays(BaselineItem.sugaryDrinks);
  if (drinks != null && drinks >= 1) {
    out.add(
      habit(HabitStep.waterForSweetDrink, StepDirection.swap, BaselineItem.sugaryDrinks, drinks, swapDays(drinks)),
    );
  }
  final sweets = baseline.typicalDays(BaselineItem.sweets);
  if (sweets != null && sweets >= 3) {
    out.add(habit(HabitStep.fruitFirstDessert, StepDirection.swap, BaselineItem.sweets, sweets, swapDays(sweets)));
    out.add(plan(PlanStep.defaultSnacks, BaselineItem.sweets, sweets, null));
  }
  final late = baseline.typicalDays(BaselineItem.lateSnacks);
  if (late != null && late >= 3) {
    out.add(habit(HabitStep.plannedEveningSnack, StepDirection.add, BaselineItem.lateSnacks, null, null));
  }
  final cooked = baseline.typicalDays(BaselineItem.homeCookedMains);
  if (cooked == null || cooked < 6) {
    out.add(plan(PlanStep.cooking, BaselineItem.homeCookedMains, cooked, cookingSessionsFor(cooked)));
  }
  if (baseline.mainMeal == MainMealAnswer.both) out.add(plan(PlanStep.lunchToo, null, null, null, stretch: true));
  // Whole days only after a first step is climbed (0013 Q2: offered later).
  if (stepsClimbed >= 1) out.add(plan(PlanStep.wholeDays, null, null, null, stretch: true));
  return out;
}

/// The baseline item each phase 8 cut-down kind moves (by
/// `CutDownKind.name`).
const cutDownItems = <String, BaselineItem>{
  'sweetDrinks': BaselineItem.sugaryDrinks,
  'sweets': BaselineItem.sweets,
  'caffeine': BaselineItem.caffeine,
  'fastFood': BaselineItem.takeaway,
};

/// A phase 8 cut-down goal as a ladder candidate: phase 8 calls this for
/// each kind its eligibility allows, with the person's usual count a week
/// (pre-filled from [Baseline] where known). The reduction target mirrors
/// phase 8's first weekly target ([firstReductionTarget]).
StepCandidate cutDownCandidate(String kind, {required int usualPerWeek, required Set<Goal> goals}) {
  final item = cutDownItems[kind];
  final impactKind = switch (item) {
    BaselineItem.sugaryDrinks => 'waterForSweetDrink',
    BaselineItem.sweets => 'fruitFirstDessert',
    BaselineItem.takeaway => 'cooking',
    _ => 'regularMeals',
  };
  final target = firstReductionTarget(usualPerWeek);
  return StepCandidate(
    id: 'cutDown:$kind',
    source: StepSource.cutDown,
    kind: kind,
    direction: StepDirection.reduce,
    impact: impactOf(impactKind, goals),
    // Phase 8 counts per week, often above 7: ease from the share cut
    // (about a quarter gives about .85; grade C).
    ease: usualPerWeek <= 0 ? .6 : (1.1 - (usualPerWeek - target) / usualPerWeek).clamp(.3, 1.0).toDouble(),
    item: item,
    baselineDays: usualPerWeek,
    targetDays: target,
  );
}

/// A 0015 condition approach goal-change as a ladder candidate. 6b calls
/// this for each goal-change of an approach the person switched on; the
/// approach's own gate has already allowed it. [restricts] is true for a
/// "less of" change (drink less), which the eating-disorder gate removes.
/// [item] names the baseline item it moves (alcohol for "drink less"); it
/// is required, even when null, so an alcohol change cannot slip past the
/// alcohol-absent gate by leaving it out.
StepCandidate conditionCandidate(
  String changeId, {
  required double impact,
  required BaselineItem? item,
  bool restricts = false,
  int? targetDays,
  int? baselineDays,
}) => StepCandidate(
  id: 'condition:$changeId',
  source: StepSource.condition,
  kind: changeId,
  direction: restricts ? StepDirection.reduce : StepDirection.add,
  impact: impact.clamp(0, 1).toDouble(),
  ease: .7,
  item: item,
  baselineDays: baselineDays,
  targetDays: targetDays,
);

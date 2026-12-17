// The goals a person can choose for cutting down, and their end points
// (research/behaviour/habits.md, "H" below; docs/phases/phase-8-habits-
// design.md "kinds.dart"; 0015 "Habit-reduction goals"). Goals, never
// diagnoses: they are named as the person names them (H S7).
//
// Evidence (grades as H gives them):
// - One active reduction goal at a time, others queued (H S1; C, from the
//   gaps S2 restriction-risk metric).
// - "Fewer sweet drinks" and "Fewer sweets" are two goals (H "Two goals,
//   one module"; C): different evidence, units and safety rules.
// - Reduce or stop one specific thing are both legitimate choices (H S2;
//   B, adjacent: smoking RR 1.01, alcohol).
// - The end point is the person's choice; "none" only with a negative
//   eating-disorder gate and for a single named item (H S2, "Sweets" step 6;
//   C). No step sets a weekly goal of 0 by default.
// - Sweets, sweet drinks and fast food do not ship before a binge-eating
//   screen exists in both languages (H "The binge-eating screen does not
//   exist yet"; 0003 part 2.3).

// The binge-eating screen (H "Who gets what", gaps S1): its result enum,
// BingeScreen, lives in profile/binge_screen.dart (shared with phase 6b's
// gate, one screen for both phases) and is re-exported here, so the cut-down
// code reads it from kinds as before. Phase 8 uses it as a gate only: sweets,
// sweet drinks and fast food need [BingeScreen.negative], read from the
// stored answer (EatingScreen.binge; SG-21, 2026-12-17), the value the
// gates read too.
export '../profile/binge_screen.dart';

/// What a count is per: a day for drinks, sweet moments and cups, a week
/// for fast-food occasions (H S1, "Less fast food": occasions per week, the
/// unit of the cohorts and the household RCT [42, 43, 48]; C).
enum CountUnit { perDay, perWeek }

/// The reduction goals (0015; H scope).
enum CutDownKind {
  /// "Fewer sweet drinks" / "Mai puține băuturi dulci".
  sweetDrinks,

  /// "Fewer sweets" / "Mai puține dulciuri": sweet moments, not grams.
  sweets,

  /// "Less coffee or caffeine".
  caffeine,

  /// "Less fast food or takeaway": what counts is named by the person.
  fastFood;

  /// How the counter counts (H S1).
  CountUnit get unit => this == fastFood ? CountUnit.perWeek : CountUnit.perDay;

  /// The sugar goals, which share the sweets rules.
  bool get isSugar => this == sweetDrinks || this == sweets;
}

/// "Do you want to have less, or stop one specific thing?" (H S2: both are
/// valid; B, adjacent). [stopOne] is for a single named item only, never a
/// food group, and only with a negative eating-disorder gate (H S2; C).
enum CutDownMode { reduce, stopOne }

/// "Sugar" was picked: which goal starts (H "Two goals, one module"; C).
/// For "both", drinks start and sweets wait in the queue, because the
/// drink evidence is stronger [27, 28] and a drink is easier to swap
/// without restriction.
({CutDownKind start, CutDownKind? queued}) sugarGoals({required bool drinks, required bool sweets}) => drinks || !sweets
    ? (start: CutDownKind.sweetDrinks, queued: sweets ? CutDownKind.sweets : null)
    : (start: CutDownKind.sweets, queued: null);

/// Whether [kind] may ship in the family build.
///
/// Caffeine: only once its rules are in the engine (they are), the 0003
/// rows are added (they are) and [headacheLevelsChecked]: ICHD-3 8.3.1 and
/// NICE CG150 (standing in for NICE CKS) opened and headache.dart's levels
/// checked against them, with the date in 0003 part 2.4 (design "Release"
/// gate (c), met 2026-12-17; the app passes true).
///
/// Sweets, sweet drinks and fast food: only when the binge-eating screen
/// exists in both languages (H "The binge-eating screen does not exist
/// yet"; 0003 part 2.3) and the 0003 part 4.4 check-in exists (design rule
/// 9: falling intake or weight has no signal yet).
bool cutDownShippable(
  CutDownKind kind, {
  required bool bingeScreenExists,
  bool fourFourCheckInExists = false,
  bool headacheLevelsChecked = false,
}) => kind == CutDownKind.caffeine ? headacheLevelsChecked : bingeScreenExists && fourFourCheckInExists;

/// The end points offered for sweets, sweet drinks and fast food (H
/// "Sweets" step 6, "Less fast food" step 4).
enum EndPoint {
  /// "1 a day": 7 a week (from H).
  oneADay,

  /// "A few a week": 3 a week (C).
  aFewAWeek,

  /// "Only when out": the person's own estimate of times out a week,
  /// asked once, default 2 (C).
  onlyWhenOut,

  /// "None": 0, only with a negative gate and a single named item (H S2).
  none,
}

/// The default "times out a week" for [EndPoint.onlyWhenOut] (C).
const defaultTimesOutPerWeek = 2;

/// "A few a week" as a number (C).
const aFewAWeek = 3;

/// An end point with its weekly number, so "reached" can be computed (H
/// S9).
class EndGoal {
  const EndGoal._(this.point, this.weekly);

  const EndGoal.oneADay() : this._(EndPoint.oneADay, 7);

  const EndGoal.aFewAWeek() : this._(EndPoint.aFewAWeek, aFewAWeek);

  /// [timesOut]: the person's own estimate, at least 1.
  EndGoal.onlyWhenOut([int timesOut = defaultTimesOutPerWeek])
    : this._(EndPoint.onlyWhenOut, timesOut < 1 ? 1 : timesOut);

  /// Gated: see [noneEndPointAllowed].
  const EndGoal.none() : this._(EndPoint.none, 0);

  final EndPoint point;

  /// The weekly goal this end point means.
  final int weekly;

  @override
  bool operator ==(Object other) => other is EndGoal && other.point == point && other.weekly == weekly;

  @override
  int get hashCode => Object.hash(point, weekly);
}

/// "None" (or "stop one item") may be offered only with a negative
/// eating-disorder gate (H "Definitions") and for a single named item, never
/// a food group (H S2; C), and never where the access flags say no.
bool noneEndPointAllowed({required bool gateNegative, required bool singleNamedItem, bool flaggedNoNone = false}) =>
    gateNegative && singleNamedItem && !flaggedNoNone;

/// The caffeine goal chips (H "Coffee and caffeine", "Goal chips").
enum CaffeineGoal {
  /// Cups of coffee a day.
  lessCoffee,

  /// mg a day: the person's own number, at or under 400.
  lessCaffeine,

  /// For sleep: nothing caffeinated after the cut-off (bedtime minus 9 h).
  noneAfterLunch,

  /// 0 coffees. Not offered under the `noNone` flag.
  coffeeFree,
}

/// Weeks in a row at the end target that count as reached for caffeine
/// (H S9 "For caffeine: 4 weeks at the end target"; C).
const caffeineReachedWeeks = 4;

/// The caffeine end target the person chose (H "Goal structure" step 8:
/// what the person chose; Nouri never pushes to zero).
class CaffeineEndGoal {
  const CaffeineEndGoal._(this.goal, {this.mgPerDay, this.cupsPerDay});

  /// [mg] is clamped to the adult limit of 400 (H step 8: "at or under 400
  /// mg/day"; area 01 R18, B).
  CaffeineEndGoal.lessCaffeine(double mg)
    : this._(CaffeineGoal.lessCaffeine, mgPerDay: mg > 400 ? 400 : (mg < 0 ? 0 : mg));

  const CaffeineEndGoal.lessCoffee(int cups) : this._(CaffeineGoal.lessCoffee, cupsPerDay: cups);

  const CaffeineEndGoal.noneAfterLunch() : this._(CaffeineGoal.noneAfterLunch);

  const CaffeineEndGoal.coffeeFree() : this._(CaffeineGoal.coffeeFree, cupsPerDay: 0);

  final CaffeineGoal goal;

  /// For [CaffeineGoal.lessCaffeine].
  final double? mgPerDay;

  /// For [CaffeineGoal.lessCoffee] and [CaffeineGoal.coffeeFree] (0).
  final int? cupsPerDay;

  @override
  bool operator ==(Object other) =>
      other is CaffeineEndGoal && other.goal == goal && other.mgPerDay == mgPerDay && other.cupsPerDay == cupsPerDay;

  @override
  int get hashCode => Object.hash(goal, mgPerDay, cupsPerDay);
}

/// The caffeine chips to offer: "Coffee-free" is left out under `noNone`
/// (design "kinds.dart").
List<CaffeineGoal> caffeineGoalsOffered({required bool noNone}) => [
  for (final goal in CaffeineGoal.values)
    if (goal != CaffeineGoal.coffeeFree || !noNone) goal,
];

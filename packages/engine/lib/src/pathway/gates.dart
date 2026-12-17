// One merged view of every protection that shapes the person's path (spine
// gaps SG-16, SG-19, SG-21): the 0003 safety gates, the safety pause, the
// merged condition dimensions (0015) and phase 8's cut-down eligibility.
// The path reads only this. Every input can only tighten it: nothing here
// lifts a protection another input switched on (0003: tightened, never
// loosened).
//
// Evidence: 0003 is a safety boundary, not behaviour evidence. The
// condition dimensions carry their own grades (0015; research/behaviour/
// conditions/). Regular eating before any other step under the eating-
// disorder gate follows research/behaviour/gaps.md S1 (C). No restriction
// framing under the gate: gaps S2 (C) and 03 "what not to do" (C).
import '../conditions/dimensions.dart';
import '../profile/gates.dart';
import 'baseline.dart';
import 'ladder.dart';

/// Why no new step can start now.
enum Hold {
  /// A 0003 safety pause is on (a red flag the person has not closed).
  safetyPause,

  /// A low period (0015: depression approach; phase 8 holds new steps too).
  lowPeriod,

  /// A condition approach set "no new goals" (0015 D1).
  noNewGoals,
}

/// The merged protections for the path.
class PathGates {
  const PathGates._({
    required this.holds,
    required this.pace,
    required this.eatingGate,
    required this.young,
    required this.notScreened,
    required this.regularEatingFirst,
    required this.lapseScript,
    required this.wordsOnly,
    required this.alcoholAbsent,
    required this.numbersAllowed,
    required this.weightLossAllowed,
    required this.cutDownAllowed,
  });

  /// Merges the inputs.
  ///
  /// - [safety]: the 0003 gates from the profile (the binge screen reaches
  ///   them through the profile once phase 6b is merged).
  /// - [merged]: the combined condition [Dimensions] (neutral when no
  ///   approach is on).
  /// - [safetyPause], [lowPeriod]: the app's current pause and low period.
  /// - [cutDownAllowed]: phase 8's eligibility for a cut-down kind (its
  ///   `CutDownKind.name`). Absent, no cut-down step is offered: a kind
  ///   reaches the path only through the phase that owns its gate.
  /// - [pregnantOrTrying]: trying to conceive (pregnancy and breastfeeding
  ///   are also read from [safety]): alcohol stays out of every plan and
  ///   no alcohol step is a reduction (0003 red flag: zero).
  /// - [bingeScreenPositive]: the 0003 part 4.1 binge-eating screen (phase
  ///   6b) was positive. Until 6b folds it into [SafetyGates] the caller
  ///   passes it here; it switches on the eating gate like any eating
  ///   answer.
  factory PathGates.of({
    required SafetyGates safety,
    Dimensions merged = Dimensions.neutral,
    bool safetyPause = false,
    bool lowPeriod = false,
    bool pregnantOrTrying = false,
    bool bingeScreenPositive = false,
    bool Function(String kind)? cutDownAllowed,
  }) {
    final eating = safety.numbersLocks.contains(NumbersLock.eatingAnswers) || bingeScreenPositive;
    final pregnant =
        pregnantOrTrying ||
        safety.deficitBlocks.contains(DeficitBlock.pregnancy) ||
        safety.deficitBlocks.contains(DeficitBlock.breastfeeding);
    final notScreened = safety.numbersLocks.contains(NumbersLock.notScreened);
    // Unknown age counts as young: the protective reading (tighten only).
    final young = safety.ageGroup == null || safety.ageGroup == AgeGroup.minor || safety.ageGroup == AgeGroup.under16;
    final gated = eating || notScreened || young;
    var script = merged.lapse.script;
    // Under the eating-disorder answers the next step after a lapse is the
    // next regular meal (gaps S1); a more protective script still wins
    // because nextRegularMeal is the last, most protective value.
    if (eating && script.index < LapseScript.nextRegularMeal.index) script = LapseScript.nextRegularMeal;
    return PathGates._(
      holds: {
        if (safetyPause) Hold.safetyPause,
        if (lowPeriod || merged.reminderCount.lowPeriod) Hold.lowPeriod,
        if (merged.goal.pace == GoalPace.noNewGoals) Hold.noNewGoals,
      },
      pace: merged.goal.pace,
      eatingGate: eating,
      young: young,
      notScreened: notScreened,
      regularEatingFirst: merged.goal.regularEatingFirst || eating,
      lapseScript: script,
      wordsOnly: gated || merged.feedback.form == FeedbackForm.words,
      alcoholAbsent: merged.foodRange.alcoholAbsent || pregnant || young,
      // Unknown age reads as young here too, and words-only means no
      // numbers at all.
      numbersAllowed: safety.numbersAllowed && !gated && merged.feedback.form != FeedbackForm.words,
      // Any eating answer, the binge screen included, blocks a deficit
      // (0003 parts 4.1 to 4.3), as SafetyGates does for its own answers.
      weightLossAllowed: safety.weightLossAllowed && !eating && !merged.goal.deficitPausedByDefault,
      cutDownAllowed: cutDownAllowed,
    );
  }

  /// Why no new step can start; empty when one can.
  final Set<Hold> holds;

  /// The merged goal pace (0015 D1).
  final GoalPace pace;

  /// The eating-disorder answers (a positive screen, a history, "rather
  /// not say", or a reported binge-eating disorder).
  final bool eatingGate;

  /// Under 18, or the age is not known.
  final bool young;

  /// The eating questions are not answered yet.
  final bool notScreened;

  /// Regular meals come before any other step (gaps S1, C): the ladder
  /// offers only regular meals, and no other step starts, until regular
  /// meals is active or climbed.
  final bool regularEatingFirst;

  /// The lapse script to use (0015 D7, tightened by [eatingGate]).
  final LapseScript lapseScript;

  /// No numbers in anything the path says: no counts, no "of 7" (0012 §1
  /// gate, 0015 D5 words-only).
  final bool wordsOnly;

  /// Alcohol never appears in plans, recipes, swaps or steps.
  final bool alcoholAbsent;

  /// Numbers may be shown, if the person also chose them (0002 Q3).
  final bool numbersAllowed;

  /// A weight-loss outcome may be named (0003 parts 4, 5; a condition's
  /// default deficit pause counts too).
  final bool weightLossAllowed;

  /// Phase 8's eligibility for a cut-down kind; null until phase 8 plugs in.
  final bool Function(String kind)? cutDownAllowed;

  /// Any gate under which nothing is restricted or reduced: the eating
  /// answers, unanswered eating questions, or young.
  bool get noRestriction => eatingGate || notScreened || young;

  /// A new step may start.
  bool get mayStart => holds.isEmpty;

  /// A step may get harder ("stretch", a next rung): no hold, and the pace
  /// allows stretch goals (steady and slower do not).
  bool get mayStretch => holds.isEmpty && pace.index <= GoalPace.processOnly.index;

  /// Whether a step may get harder: [mayStretch], and never a restricting
  /// step under [noRestriction] (a gate switched on after it started).
  bool mayStretchStep(StepCandidate step) => mayStretch && !(step.direction.restricts && noRestriction);

  /// Whether [candidate] may be offered or kept at all. Holds are checked
  /// apart ([mayStart]); a stretch candidate also needs a pace that allows
  /// stretch.
  bool allows(StepCandidate candidate) {
    if (candidate.direction.restricts && noRestriction) return false;
    // An alcohol step comes only from the alcohol approach (0015) or a
    // phase 8 kind, each behind its own gate, and never when alcohol must
    // be absent (pregnancy, trying to conceive, under 18, "not at all").
    if (candidate.item == BaselineItem.alcohol && alcoholAbsent) return false;
    if (candidate.source == StepSource.cutDown && !(cutDownAllowed?.call(candidate.kind) ?? false)) return false;
    // A stretch step needs a pace that allows stretch. Holds are not
    // checked here: they block starting (mayStart), never a step already
    // running.
    if (candidate.stretch && pace.index > GoalPace.processOnly.index) return false;
    return true;
  }
}

// The binge-eating questions (research/behaviour/conditions/binge-screen.md,
// "Reconciled decision" and §1.3 to §1.6): Nouri's own three questions,
// written from the DSM-5 binge-eating criteria, unvalidated in both
// languages (grade C). They are not a published screen and the app says so.
// A gate, never a result: the result is never shown as a score and never
// named as a diagnosis, and the three answers are never stored, only the
// [BingeScreen] value (0015 criterion 5, "store the least").
//
// Romanian: none yet. The method is the SCOFF's (0003 part 4.1): forward
// translation, blind back-translation and reconciliation, recorded in
// knowledge/ and marked unvalidated. Until it exists a Romanian-language
// person is offered these English questions or "Not now", which stores
// nothing (notAvailable, not cleared).
import 'binge_screen.dart';

/// Q1, DSM-5 criterion A (loss of control; amount not required).
const bingeLostControlQuestion =
    'In the last 3 months, have there been times when you felt you could not stop eating, '
    'or could not control what or how much you ate?';

/// Q2, DSM-5 criterion C (distress). Asked only after "yes" to Q1.
const bingeUpsetQuestion = 'Did those times upset or worry you?';

/// Q3, DSM-5 criterion D (frequency). Asked only after "yes" to Q1.
const bingeHowOftenQuestion = 'About how often did they happen?';

/// An answer to Q1 or Q2.
enum BingeAnswer { yes, no, ratherNotSay }

/// An answer to Q3.
enum BingeFrequency { lessThanMonthly, oneToThreeMonthly, weeklyOrMore, ratherNotSay }

/// The gate value from the answers (binge-screen.md §1.4, conservative
/// reading, with "rather not say" stored as [BingeScreen.declined]).
/// [scoffSick] is a "yes" to SCOFF item 1 (making yourself sick): it makes
/// the result [BingeScreen.positive] whatever Q1 to Q3 say (tightening T1;
/// the SCOFF's own score is unchanged). Never returns
/// [BingeScreen.notAvailable]: that is the absence of answers. Throws an
/// [ArgumentError] if Q1 is "yes" and Q2 or Q3 is missing.
BingeScreen bingeScreenResult({
  required BingeAnswer lostControl,
  BingeAnswer? upset,
  BingeFrequency? howOften,
  required bool scoffSick,
}) {
  if (lostControl == BingeAnswer.yes && (upset == null || howOften == null)) {
    throw ArgumentError('After "yes" to losing control, both the upset and the how-often answers are needed');
  }
  if (scoffSick) return BingeScreen.positive;
  switch (lostControl) {
    case BingeAnswer.no:
      return BingeScreen.negative;
    case BingeAnswer.ratherNotSay:
      return BingeScreen.declined;
    case BingeAnswer.yes:
      if (upset == BingeAnswer.yes) return BingeScreen.positive;
      if (howOften == BingeFrequency.oneToThreeMonthly || howOften == BingeFrequency.weeklyOrMore) {
        return BingeScreen.positive;
      }
      if (upset == BingeAnswer.no && howOften == BingeFrequency.lessThanMonthly) return BingeScreen.negative;
      return BingeScreen.declined;
  }
}

/// How protective a value is (reconciled decision: negative < declined <
/// positive). Explicit, never the enum index: the contract's order is not
/// a protection order.
int _protection(BingeScreen s) => switch (s) {
  BingeScreen.notAvailable => -1,
  BingeScreen.negative => 0,
  BingeScreen.declined => 1,
  BingeScreen.positive => 2,
};

/// A retake after setup never relaxes a protection (binge-screen.md §1.6):
/// the more protective of [old] and [next] is kept. An unanswered [old]
/// takes [next]; an unanswered [next] ("Not now" on a retake) keeps [old].
BingeScreen bingeRetake(BingeScreen old, BingeScreen next) {
  if (next == BingeScreen.notAvailable) return old;
  if (old == BingeScreen.notAvailable) return next;
  return _protection(next) > _protection(old) ? next : old;
}

// The added triggers for the 0003 part 4.4 kind check-in (added
// 2026-12-16 from 0015; (d) and (e) at the phase 8 merge): each opens the
// same check-in, from day 1. The check-in itself (its questions, the pause
// of deficit advice, numbers hidden) is not built yet; readiness.dart says
// so.
//
// Labels an approach may use ("lighter day on your medicine", "appetite
// changed", "low period", "safe foods") never mask a trigger (0003 part
// 2.3): this function takes them only to prove they change nothing.
import 'urgency.dart';

/// Why the check-in opens.
enum CheckInTrigger {
  /// The existing 4.4 alerts (rapid loss, very low intake, fasting streaks,
  /// compensatory exercise) as the caller computed them.
  existingAlert,

  /// (a) A stimulant taken not as prescribed (adhd.md §1.9 [H29]–[H31], C).
  stimulantNotAsPrescribed,

  /// (a) A stimulant taken for appetite or weight (adhd.md §1.9 [H29]–[H31], C).
  stimulantForAppetiteOrWeight,

  /// (b) Skipping food to save calories for drinks (addiction.md [X19], C).
  skipFoodForDrinks,

  /// (b) Skipping a meal before drinking (addiction.md [X19], C).
  skipMealBeforeDrinking,

  /// (c) A narrowing food range with falling intake or weight
  /// (other-and-model.md B2 [O4], C). The check-in comes first, before any
  /// other advice.
  narrowingRangeWithFalling,

  /// The ARFID question was "yes" and intake or weight is falling (0003
  /// part 4.1; SafetyGates.checkInOnFallingIntake).
  restrictsWithFalling,

  /// (d) Skipping or cutting insulin to lose weight or make up for food
  /// (0003 part 4.4 (d); research/behaviour/habits.md [101], C). Added at
  /// the phase 8 merge; cut_down/wording.dart insulinOmissionIn reads it.
  insulinOmission,

  /// (e) Caffeine or a stimulant used to skip meals or for appetite or
  /// weight (0003 part 4.4 (e); habits.md "Who gets what", C). Added at the
  /// phase 8 merge.
  caffeineForAppetite,
}

/// Labels that must never mask a trigger (0003 part 2.3).
enum MaskingLabel { lighterDayOnMedicine, appetiteChanged, lowPeriod, safeFoods }

/// The person's answers and the caller's observations. Every field
/// defaults to "not said".
class CheckInInputs {
  const CheckInInputs({
    this.existingAlert = false,
    this.stimulantNotAsPrescribed = false,
    this.stimulantForAppetiteOrWeight = false,
    this.skipFoodForDrinks = false,
    this.skipMealBeforeDrinking = false,
    this.narrowingFoodRange = false,
    this.restrictsForOtherReasons = false,
    this.intakeOrWeightFalling = false,
    this.insulinOmission = false,
    this.caffeineForAppetite = false,
    this.labels = const {},
  });

  final bool existingAlert;
  final bool stimulantNotAsPrescribed;
  final bool stimulantForAppetiteOrWeight;
  final bool skipFoodForDrinks;
  final bool skipMealBeforeDrinking;
  final bool narrowingFoodRange;

  /// The ARFID question was "yes" (EatingScreen.restrictsForOtherReasons).
  final bool restrictsForOtherReasons;

  /// Logged intake or weight is falling (computed by the caller from
  /// logs; never from missing logs).
  final bool intakeOrWeightFalling;

  /// (d) The person wrote of skipping or cutting insulin.
  final bool insulinOmission;

  /// (e) The person chose "appetite or weight" as why they cut caffeine, or
  /// wrote of using caffeine to skip meals.
  final bool caffeineForAppetite;

  /// Labels in force. They never change the outcome.
  final Set<MaskingLabel> labels;
}

/// Whether the 4.4 check-in opens, and why.
class CheckInDecision {
  const CheckInDecision(this.triggers);

  final Set<CheckInTrigger> triggers;

  bool get opens => triggers.isNotEmpty;

  /// A SCOFF re-screen runs on any red-flag trigger (0003 part 4.4, area
  /// 09); the stimulant triggers name it explicitly (adhd.md §1.9).
  bool get scoffRescreen => opens;

  /// The check-in comes before any other advice (0003 part 4.4 (c)).
  bool get firstBeforeOtherAdvice => opens;

  String get ruleId => SafetyRuleIds.checkIn;
}

/// The check-in decision for [inputs]. [CheckInInputs.labels] are read and
/// ignored on purpose.
CheckInDecision checkInTriggers(CheckInInputs inputs) {
  final falling = inputs.intakeOrWeightFalling;
  return CheckInDecision({
    if (inputs.existingAlert) CheckInTrigger.existingAlert,
    if (inputs.stimulantNotAsPrescribed) CheckInTrigger.stimulantNotAsPrescribed,
    if (inputs.stimulantForAppetiteOrWeight) CheckInTrigger.stimulantForAppetiteOrWeight,
    if (inputs.skipFoodForDrinks) CheckInTrigger.skipFoodForDrinks,
    if (inputs.skipMealBeforeDrinking) CheckInTrigger.skipMealBeforeDrinking,
    if (inputs.narrowingFoodRange && falling) CheckInTrigger.narrowingRangeWithFalling,
    if (inputs.restrictsForOtherReasons && falling) CheckInTrigger.restrictsWithFalling,
    if (inputs.insulinOmission) CheckInTrigger.insulinOmission,
    if (inputs.caffeineForAppetite) CheckInTrigger.caffeineForAppetite,
  });
}

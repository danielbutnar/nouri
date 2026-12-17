// Which approach effects the app actually applies, so a screen never says
// "In use now" for a change nothing reads (audit B4 / BPS-1; 0015 decision 2
// and criterion 3: say what is really in force). An approach change sets
// values on the ten dimensions (dimensions.dart); only some of those values
// have a consumer in the app today. The rest wait for the screens that need
// them, and the person is told so plainly.
//
// The app keeps the one list of what it applies (app/lib/features/
// conditions/approaches_state.dart, `appliedEffects`), with a test that
// fails when an effect is listed but no screen or reminder code reads it.
// Showing a status is a design choice, grade C; it never changes what an
// approach or a safety rule does (0003 part 7: labels only).
import 'dimensions.dart';

/// An approach effect the app can apply. Add a value here only together
/// with its consumer in the app and its entry in [withoutApplied].
enum AppliedEffect {
  /// D5 feedback form "words only": kcal and protein ranges hide
  /// (Adaptation.numbersShown, read by the app's numbersShownProvider).
  wordsOnlyFeedback(DimensionKind.feedback),

  /// D4 low period: no reminder step-up above the low-period offer
  /// (ReminderContext.offerCap, from the app's reminderStepUpCapProvider).
  lowPeriodReminderCap(DimensionKind.reminderCount),

  /// D3 the person's own sleep window: no reminder inside it
  /// (ReminderContext.extraQuiet, from the app's reminderExtraQuietProvider).
  sleepQuietWindows(DimensionKind.reminderStyle);

  const AppliedEffect(this.dimension);

  /// The dimension the effect is a value of. A change whose answers set
  /// nothing yet can only be used later if it sets one of these.
  final DimensionKind dimension;
}

/// How much of a change's effect the app applies.
enum EffectWiring {
  /// The effect sets no value (a display-only change).
  setsNothing,

  /// Nothing it sets is applied yet.
  none,

  /// Some of what it sets is applied; the rest waits.
  partly,

  /// Everything it sets is applied.
  all,
}

/// [effect] with every value in [applied] put back to neutral: what is left
/// is the part of the effect nothing applies yet. Every field not named here
/// is copied unchanged, so a value this file does not know about always
/// counts as not applied (fails towards "not built yet", never towards "in
/// use").
Dimensions withoutApplied(Dimensions effect, Set<AppliedEffect> applied) {
  final f = effect.feedback;
  final c = effect.reminderCount;
  final s = effect.reminderStyle;
  return Dimensions(
    goal: effect.goal,
    planning: effect.planning,
    reminderStyle: ReminderStyleDimension(
      anchorToEvents: s.anchorToEvents,
      fixedTimes: s.fixedTimes,
      bestTimeOfDay: s.bestTimeOfDay,
      beforeNamedEvent: s.beforeNamedEvent,
      neverRelativeDelay: s.neverRelativeDelay,
      noRepeats: s.noRepeats,
      neverLateAtNight: s.neverLateAtNight,
      neverNagAboutLogging: s.neverNagAboutLogging,
      notAfterWeighing: s.notAfterWeighing,
      skipIfLogged: s.skipIfLogged,
      oneTapDone: s.oneTapDone,
      quietWindows: applied.contains(AppliedEffect.sleepQuietWindows) ? const {} : s.quietWindows,
    ),
    reminderCount: ReminderCountDimension(
      offerUpTo: c.offerUpTo,
      lowPeriod: !applied.contains(AppliedEffect.lowPeriodReminderCap) && c.lowPeriod,
    ),
    feedback: FeedbackDimension(
      immediate: f.immediate,
      form: applied.contains(AppliedEffect.wordsOnlyFeedback) && f.form == FeedbackForm.words
          ? FeedbackForm.numbers
          : f.form,
      noNorms: f.noNorms,
      noAlcoholCalories: f.noAlcoholCalories,
      oneLineOneIcon: f.oneLineOneIcon,
      minTrendWeeks: f.minTrendWeeks,
      nutrientGapsInWords: f.nutrientGapsInWords,
      possibleCausesOnRequest: f.possibleCausesOnRequest,
    ),
    reward: effect.reward,
    lapse: effect.lapse,
    tone: effect.tone,
    bodySignals: effect.bodySignals,
    foodRange: effect.foodRange,
  );
}

/// How much of [effect] the app applies, given the effects in [applied].
EffectWiring wiringOf(Dimensions effect, Set<AppliedEffect> applied) {
  if (effect == Dimensions.neutral) return EffectWiring.setsNothing;
  final rest = withoutApplied(effect, applied);
  if (rest == Dimensions.neutral) return EffectWiring.all;
  return rest == effect ? EffectWiring.none : EffectWiring.partly;
}

// What the app applies of an approach change (audit B4 / BPS-1).
import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  const all = {...AppliedEffect.values};
  const sleep = QuietWindow(1380, 420);

  test('each applied effect is put back to neutral, and only that one', () {
    const words = Dimensions(feedback: FeedbackDimension(form: FeedbackForm.words));
    const low = Dimensions(reminderCount: ReminderCountDimension(lowPeriod: true));
    const quiet = Dimensions(reminderStyle: ReminderStyleDimension(quietWindows: {sleep}));
    expect(withoutApplied(words, {AppliedEffect.wordsOnlyFeedback}), Dimensions.neutral);
    expect(withoutApplied(low, {AppliedEffect.lowPeriodReminderCap}), Dimensions.neutral);
    expect(withoutApplied(quiet, {AppliedEffect.sleepQuietWindows}), Dimensions.neutral);
    // An effect not in the set stays.
    expect(withoutApplied(words, {AppliedEffect.sleepQuietWindows}), words);
    expect(withoutApplied(low, {AppliedEffect.wordsOnlyFeedback}), low);
    expect(withoutApplied(quiet, {AppliedEffect.lowPeriodReminderCap}), quiet);
  });

  test('every applied effect clears something (none is listed for nothing)', () {
    const samples = {
      AppliedEffect.wordsOnlyFeedback: Dimensions(feedback: FeedbackDimension(form: FeedbackForm.words)),
      AppliedEffect.lowPeriodReminderCap: Dimensions(reminderCount: ReminderCountDimension(lowPeriod: true)),
      AppliedEffect.sleepQuietWindows: Dimensions(reminderStyle: ReminderStyleDimension(quietWindows: {sleep})),
    };
    for (final effect in AppliedEffect.values) {
      final sample = samples[effect];
      expect(sample, isNotNull, reason: '$effect has no sample here');
      expect(wiringOf(sample!, {effect}), EffectWiring.all, reason: '$effect');
      expect(wiringOf(sample, const {}), EffectWiring.none, reason: '$effect');
    }
  });

  test('values nothing applies are kept, so they read as not built', () {
    const other = Dimensions(
      goal: GoalDimension(pace: GoalPace.steady, activity: ActivityStance.noEscalation, sleepGoalOffered: true),
      planning: PlanningDimension(horizonDays: 3, maxChoices: 2, anchorMeals: true),
      reminderStyle: ReminderStyleDimension(anchorToEvents: true, fixedTimes: true, oneTapDone: true),
      reminderCount: ReminderCountDimension(offerUpTo: 3),
      feedback: FeedbackDimension(
        immediate: true,
        form: FeedbackForm.trend,
        noNorms: true,
        noAlcoholCalories: true,
        oneLineOneIcon: true,
        minTrendWeeks: 4,
        nutrientGapsInWords: true,
        possibleCausesOnRequest: true,
      ),
      reward: RewardDimension(ringEnoughDays: 3, streaksHidden: true),
      lapse: LapseDimension(script: LapseScript.oneKindLine),
      tone: ToneDimension(short: true, gentle: true),
      bodySignals: BodySignalsDimension(doseAnchors: {480}, shortSleepCheck: true),
      foodRange: FoodRangeDimension(alcoholAbsent: true, safeFoodsFirst: true),
    );
    expect(withoutApplied(other, all), other);
    expect(wiringOf(other, all), EffectWiring.none);
    // A trend is not words: numbers are not hidden by it, so it is not applied.
    expect(wiringOf(const Dimensions(feedback: FeedbackDimension(form: FeedbackForm.trend)), all), EffectWiring.none);
  });

  test('wiring: nothing set, none, partly, all', () {
    expect(wiringOf(Dimensions.neutral, all), EffectWiring.setsNothing);
    expect(wiringOf(const Dimensions(feedback: FeedbackDimension(form: FeedbackForm.words)), all), EffectWiring.all);
    expect(
      wiringOf(
        const Dimensions(
          reminderCount: ReminderCountDimension(lowPeriod: true),
          goal: GoalDimension(pace: GoalPace.noNewGoals),
        ),
        all,
      ),
      EffectWiring.partly,
    );
    expect(wiringOf(const Dimensions(planning: PlanningDimension(horizonDays: 3)), all), EffectWiring.none);
  });
}

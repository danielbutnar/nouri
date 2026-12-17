import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Parts of condition names that must never reach the language model.
const diagnosisWords = [
  'adhd',
  'depress',
  'binge',
  'smok',
  'anxi',
  'bipolar',
  'autis',
  'alcoholic',
  'addict',
  'disorder',
];

void main() {
  group('neutral', () {
    test('combining nothing gives the 0012 defaults', () {
      expect(Dimensions.combine(const []), Dimensions.neutral);
      expect(Dimensions.combine(const [Dimensions.neutral, Dimensions.neutral]), Dimensions.neutral);
    });

    test('the defaults have no model tags', () {
      expect(Dimensions.neutral.modelTags, isEmpty);
    });

    test('neutral values', () {
      const d = Dimensions.neutral;
      expect(d.planning.horizonDays, defaultHorizonDays);
      expect(d.planning.maxChoices, isNull);
      expect(d.reminderCount.offerUpTo, defaultReminderOffer);
      expect(d.reward.ringEnoughDays, isNull);
      expect(d.feedback.form, FeedbackForm.numbers);
      expect(d.lapse.script, LapseScript.standard);
      expect(d.lapse.noCompensation, isTrue);
    });
  });

  group('D1 goal', () {
    test('most protective pace wins, in any order', () {
      for (final a in GoalPace.values) {
        for (final b in GoalPace.values) {
          final combined = GoalDimension.combine([GoalDimension(pace: a), GoalDimension(pace: b)]);
          expect(combined.pace.index, a.index > b.index ? a.index : b.index);
        }
      }
      expect(GoalPace.values, [GoalPace.normal, GoalPace.processOnly, GoalPace.steady, GoalPace.noNewGoals]);
    });

    test('flags are kept if any sets them', () {
      final combined = GoalDimension.combine(const [
        GoalDimension(regularEatingFirst: true),
        GoalDimension(deficitPausedByDefault: true),
        GoalDimension.neutral,
      ]);
      expect(combined.regularEatingFirst, isTrue);
      expect(combined.deficitPausedByDefault, isTrue);
    });
  });

  group('D2 planning', () {
    test('shortest horizon and fewest choices; anchors from every approach kept', () {
      final combined = PlanningDimension.combine(const [
        PlanningDimension(horizonDays: 3, anchorMeals: true),
        PlanningDimension(maxChoices: 3, noCookOptions: true),
        PlanningDimension(horizonDays: 5, maxChoices: 4, standingShoppingList: true, predictableWeek: true),
        PlanningDimension(noEnergyMeal: true),
      ]);
      expect(combined.horizonDays, 3);
      expect(combined.maxChoices, 3);
      expect(combined.anchorMeals, isTrue);
      expect(combined.noCookOptions, isTrue);
      expect(combined.standingShoppingList, isTrue);
      expect(combined.predictableWeek, isTrue);
      expect(combined.noEnergyMeal, isTrue);
    });

    test('a null choice count never wins over a number', () {
      expect(PlanningDimension.combine(const [PlanningDimension(), PlanningDimension(maxChoices: 5)]).maxChoices, 5);
    });
  });

  group('D3 reminder style', () {
    test('flags are kept; with events and fixed times, events get a fixed usual time', () {
      final both = ReminderStyleDimension.combine(const [
        ReminderStyleDimension(anchorToEvents: true, noRepeats: true),
        ReminderStyleDimension(fixedTimes: true, neverLateAtNight: true),
      ]);
      expect(both.anchorToEvents && both.fixedTimes && both.noRepeats && both.neverLateAtNight, isTrue);
      expect(both.eventAnchorGetsFixedTime, isTrue);
      expect(const ReminderStyleDimension(anchorToEvents: true).eventAnchorGetsFixedTime, isFalse);
    });
  });

  group('D4 reminder count', () {
    test('the highest offer wins', () {
      final combined = ReminderCountDimension.combine(const [
        ReminderCountDimension(offerUpTo: 3),
        ReminderCountDimension(offerUpTo: 1),
      ]);
      expect(combined.offerUpTo, 3);
    });

    test('no offer above 1 while any approach is in a low period', () {
      final combined = ReminderCountDimension.combine(const [
        ReminderCountDimension(offerUpTo: 3),
        ReminderCountDimension(lowPeriod: true),
      ]);
      expect(combined.offerUpTo, 1);
      expect(combined.lowPeriod, isTrue);
    });

    test('never above the 0012 cap, and never above the gates', () {
      expect(
        ReminderCountDimension.combine(const [ReminderCountDimension(offerUpTo: 9)]).offerUpTo,
        maxRemindersPerDay,
      );
      expect(const ReminderCountDimension(offerUpTo: 3).cappedBy(1), 1);
      expect(const ReminderCountDimension(offerUpTo: 1).cappedBy(3), 1);
    });
  });

  group('D5 feedback', () {
    test('words beat a trend, a trend beats numbers; immediacy kept', () {
      final combined = FeedbackDimension.combine(const [
        FeedbackDimension(immediate: true, form: FeedbackForm.trend),
        FeedbackDimension(form: FeedbackForm.words, noNorms: true),
        FeedbackDimension(noAlcoholCalories: true, oneLineOneIcon: true),
      ]);
      expect(combined.form, FeedbackForm.words);
      expect(combined.immediate && combined.noNorms && combined.noAlcoholCalories && combined.oneLineOneIcon, isTrue);
      expect(
        FeedbackDimension.combine(const [FeedbackDimension(form: FeedbackForm.trend), FeedbackDimension()]).form,
        FeedbackForm.trend,
      );
    });
  });

  group('D6 reward', () {
    test('lowest ring threshold; null is the default and never wins over a number', () {
      final combined = RewardDimension.combine(const [
        RewardDimension(ringEnoughDays: 4),
        RewardDimension(ringEnoughDays: 3, streaksHidden: true),
        RewardDimension(noResettingCounters: true, noBadges: true),
      ]);
      expect(combined.ringEnoughDays, 3);
      expect(combined.streaksHidden && combined.noResettingCounters && combined.noBadges, isTrue);
      expect(RewardDimension.combine(const [RewardDimension()]).ringEnoughDays, isNull);
    });
  });

  group('D7 lapse', () {
    test('the binge-eating script wins over all others', () {
      for (final other in LapseScript.values) {
        expect(
          LapseDimension.combine([
            const LapseDimension(script: LapseScript.nextRegularMeal),
            LapseDimension(script: other),
          ]).script,
          LapseScript.nextRegularMeal,
        );
      }
    });

    test('otherwise the gentlest', () {
      expect(
        LapseDimension.combine(const [
          LapseDimension(script: LapseScript.planDidNotFit),
          LapseDimension(script: LapseScript.oneKindLine),
          LapseDimension(script: LapseScript.lapseNotRelapse),
        ]).script,
        LapseScript.oneKindLine,
      );
    });

    test('never compensation', () {
      for (final s in LapseScript.values) {
        expect(LapseDimension(script: s).noCompensation, isTrue);
      }
    });
  });

  group('D8 tone', () {
    test('union of banned words without duplicates; gentlest register', () {
      final combined = ToneDimension.combine(const [
        ToneDimension(bannedWords: {BannedWord('addict', 'dependent'), BannedWord('clean', 'curat')}, short: true),
        ToneDimension(bannedWords: {BannedWord('addict', 'dependent')}, gentle: true, literal: true),
        ToneDimension(noExclamation: true, noWillpowerLanguage: true, oneIdeaPerMessage: true),
      ]);
      expect(combined.keys, {'addict|dependent', 'clean|curat'});
      expect(combined.bannedWords, hasLength(2));
      expect(combined.words, {'addict', 'dependent', 'clean', 'curat'});
      expect(
        combined.short &&
            combined.gentle &&
            combined.literal &&
            combined.noExclamation &&
            combined.noWillpowerLanguage &&
            combined.oneIdeaPerMessage,
        isTrue,
      );
    });

    test('a banned word missing a language is a clash', () {
      expect(
        () => Dimensions.combine(const [
          Dimensions(tone: ToneDimension(bannedWords: {BannedWord('clean', '')})),
        ]),
        throwsA(isA<UnresolvedClash>()),
      );
    });
  });

  group('D9 body signals', () {
    test('union of checks and anchors; the latest quit window', () {
      final combined = BodySignalsDimension.combine([
        const BodySignalsDimension(hungerCheckWithLastMeal: true, doseAnchors: {480}),
        const BodySignalsDimension(askAppetiteDirection: true, doseAnchors: {480, 960}),
        BodySignalsDimension(quitWindowEnds: DateTime.utc(2027, 3, 1)),
        BodySignalsDimension(quitWindowEnds: DateTime.utc(2027, 2, 1)),
        const BodySignalsDimension(),
      ]);
      expect(combined.hungerCheckWithLastMeal && combined.askAppetiteDirection, isTrue);
      expect(combined.doseAnchors, {480, 960});
      expect(combined.quitWindowEnds, DateTime.utc(2027, 3, 1));
    });

    test('a dose anchor outside the day is a clash', () {
      expect(
        () => Dimensions.combine(const [
          Dimensions(bodySignals: BodySignalsDimension(doseAnchors: {24 * 60})),
        ]),
        throwsA(isA<UnresolvedClash>()),
      );
    });
  });

  group('D10 food range', () {
    test('union of alcohol absent and trigger-food distance', () {
      final combined = FoodRangeDimension.combine(const [
        FoodRangeDimension(alcoholAbsent: true),
        FoodRangeDimension(triggerFoodDistance: true),
      ]);
      expect(combined.alcoholAbsent && combined.triggerFoodDistance, isTrue);
    });

    test('trigger-food distance is removed while the eating-disorder gate applies', () {
      final combined = Dimensions.combine(const [
        Dimensions(foodRange: FoodRangeDimension(triggerFoodDistance: true, alcoholAbsent: true)),
      ], eatingDisorderGate: true);
      expect(combined.foodRange.triggerFoodDistance, isFalse);
      expect(combined.foodRange.alcoholAbsent, isTrue);
    });
  });

  group('clashes the rules cannot settle', () {
    test('out-of-range values throw', () {
      for (final bad in const [
        Dimensions(planning: PlanningDimension(horizonDays: 0)),
        Dimensions(planning: PlanningDimension(maxChoices: 0)),
        Dimensions(reward: RewardDimension(ringEnoughDays: 0)),
        Dimensions(reward: RewardDimension(ringEnoughDays: 8)),
      ]) {
        expect(() => Dimensions.combine([bad]), throwsA(isA<UnresolvedClash>()));
      }
    });
  });

  group('protective order', () {
    test('a more protective value is at least as protective, not the other way round', () {
      const strict = Dimensions(
        goal: GoalDimension(pace: GoalPace.noNewGoals, deficitPausedByDefault: true),
        feedback: FeedbackDimension(form: FeedbackForm.words),
        reward: RewardDimension(ringEnoughDays: 3, streaksHidden: true),
        planning: PlanningDimension(horizonDays: 3),
        foodRange: FoodRangeDimension(alcoholAbsent: true),
      );
      expect(strict.isAtLeastAsProtectiveAs(Dimensions.neutral), isTrue);
      expect(Dimensions.neutral.isAtLeastAsProtectiveAs(strict), isFalse);
      expect(Dimensions.neutral.isAtLeastAsProtectiveAs(Dimensions.neutral), isTrue);
    });
  });

  group('model tags', () {
    test('describe how to speak and plan, never a condition', () {
      final tags = Dimensions.combine(const [
        Dimensions(
          tone: ToneDimension(short: true, gentle: true),
          foodRange: FoodRangeDimension(alcoholAbsent: true),
          feedback: FeedbackDimension(form: FeedbackForm.words),
        ),
      ]).modelTags;
      expect(tags, containsAll(['short', 'gentle', 'no_alcohol', 'words_only']));
      for (final tag in tags) {
        for (final word in diagnosisWords) {
          expect(tag, isNot(contains(word)));
        }
      }
      expect(tags, orderedEquals([...tags]..sort()));
    });
  });
  group('wave 2 values (phase 6b)', () {
    test('D1 activity: most protective stance wins in any order, and the stances are cumulative', () {
      expect(ActivityStance.values, [
        ActivityStance.normal,
        ActivityStance.noMoreIsBetter,
        ActivityStance.noEscalation,
        ActivityStance.noActivityNudges,
      ]);
      for (final a in ActivityStance.values) {
        for (final b in ActivityStance.values) {
          final combined = GoalDimension.combine([GoalDimension(activity: a), GoalDimension(activity: b)]);
          expect(combined.activity.index, a.index > b.index ? a.index : b.index);
        }
      }
      // Bipolar + chronic pain keeps the "more is better" ban (review fix 1).
      final bipolarAndPain = GoalDimension.combine(const [
        GoalDimension(activity: ActivityStance.noMoreIsBetter),
        GoalDimension(activity: ActivityStance.noEscalation),
      ]);
      expect(bipolarAndPain.activity.bansMoreIsBetter && bipolarAndPain.activity.bansEscalation, isTrue);
      expect(bipolarAndPain.activity.bansActivityNudges, isFalse);
      const nudges = ActivityStance.noActivityNudges;
      expect(nudges.bansMoreIsBetter && nudges.bansEscalation && nudges.bansActivityNudges, isTrue);
      expect(ActivityStance.normal.bansMoreIsBetter, isFalse);
      expect(ActivityStance.noMoreIsBetter.bansEscalation, isFalse);
    });

    test('D1 the sleep goal is kept if any sets it', () {
      expect(
        GoalDimension.combine(const [GoalDimension(sleepGoalOffered: true), GoalDimension()]).sleepGoalOffered,
        isTrue,
      );
      expect(GoalDimension.combine(const [GoalDimension()]).sleepGoalOffered, isFalse);
    });

    test('D2 no fasting plans is kept if any sets it', () {
      expect(
        PlanningDimension.combine(const [PlanningDimension(noFastingPlans: true), PlanningDimension()]).noFastingPlans,
        isTrue,
      );
    });

    test('D3 flags are kept; quiet windows are united', () {
      final combined = ReminderStyleDimension.combine(const [
        ReminderStyleDimension(notAfterWeighing: true, quietWindows: {QuietWindow(23 * 60, 7 * 60)}),
        ReminderStyleDimension(skipIfLogged: true, oneTapDone: true, quietWindows: {QuietWindow(13 * 60, 14 * 60)}),
      ]);
      expect(combined.notAfterWeighing && combined.skipIfLogged && combined.oneTapDone, isTrue);
      expect(combined.quietKeys, {const QuietWindow(23 * 60, 7 * 60).key, const QuietWindow(13 * 60, 14 * 60).key});
      // The same window from two approaches is kept once.
      expect(
        ReminderStyleDimension.combine([
          for (final start in [60, 60]) ReminderStyleDimension(quietWindows: {QuietWindow(start, 120)}),
        ]).quietWindows,
        hasLength(1),
      );
      for (final (minute, quiet) in [
        (23 * 60 - 1, false),
        (23 * 60, true),
        (0, true),
        (7 * 60 - 1, true),
        (7 * 60, false),
        (13 * 60 + 30, true),
        (14 * 60, false),
        (12 * 60, false),
      ]) {
        expect(combined.isQuietAt(minute), quiet, reason: '$minute');
      }
    });

    test('D3 a quiet window across midnight, inside the day, and an empty one', () {
      const night = QuietWindow(22 * 60, 6 * 60);
      expect(night.crossesMidnight, isTrue);
      expect([0, 22 * 60, 23 * 60 + 59, 5 * 60 + 59].every(night.covers), isTrue);
      expect([6 * 60, 12 * 60, 21 * 60 + 59].any(night.covers), isFalse);
      const nap = QuietWindow(13 * 60, 15 * 60);
      expect(nap.crossesMidnight, isFalse);
      expect(nap.covers(13 * 60) && nap.covers(14 * 60 + 59), isTrue);
      expect(nap.covers(15 * 60) || nap.covers(12 * 60 + 59), isFalse);
      const same = QuietWindow(600, 600);
      expect(List.generate(minutesPerDay, same.covers).any((q) => q), isFalse);
      expect(const QuietWindow(0, 1439).isValid, isTrue);
      expect(const QuietWindow(-1, 10).isValid || const QuietWindow(10, 1440).isValid, isFalse);
    });

    test('D5 longest trend smoothing wins; null never wins over a number; flags kept', () {
      final combined = FeedbackDimension.combine(const [
        FeedbackDimension(minTrendWeeks: 2),
        FeedbackDimension(minTrendWeeks: 4, nutrientGapsInWords: true),
        FeedbackDimension(possibleCausesOnRequest: true),
      ]);
      expect(combined.minTrendWeeks, 4);
      expect(combined.nutrientGapsInWords && combined.possibleCausesOnRequest, isTrue);
      expect(FeedbackDimension.combine(const [FeedbackDimension()]).minTrendWeeks, isNull);
      expect(
        FeedbackDimension.combine(const [FeedbackDimension(), FeedbackDimension(minTrendWeeks: 3)]).minTrendWeeks,
        3,
      );
    });

    test('D7 safe-food days are never a lapse if any sets it; the script rule is unchanged', () {
      final combined = LapseDimension.combine(const [
        LapseDimension(safeFoodDaysNeverLapse: true),
        LapseDimension(script: LapseScript.oneKindLine),
      ]);
      expect(combined.safeFoodDaysNeverLapse, isTrue);
      expect(combined.script, LapseScript.oneKindLine);
      expect(combined.noCompensation, isTrue);
    });

    test('D8 no cure claims is kept if any sets it', () {
      expect(ToneDimension.combine(const [ToneDimension(noCureClaims: true), ToneDimension()]).noCureClaims, isTrue);
    });

    test('D9 the short-sleep check is kept if any sets it', () {
      expect(
        BodySignalsDimension.combine(const [BodySignalsDimension(shortSleepCheck: true), BodySignalsDimension()])
            .shortSleepCheck,
        isTrue,
      );
    });

    test('D10 safe foods first and sensory needs are united; widening is kept if any sets it', () {
      final combined = FoodRangeDimension.combine(const [
        FoodRangeDimension(safeFoodsFirst: true, sensoryAvoid: {SensoryAvoid.textures}),
        FoodRangeDimension(sensoryAvoid: {SensoryAvoid.mixedFoods, SensoryAvoid.textures}, widening: true),
      ]);
      expect(combined.safeFoodsFirst && combined.widening, isTrue);
      expect(combined.sensoryAvoid, {SensoryAvoid.textures, SensoryAvoid.mixedFoods});
    });

    test('D10 widening is removed while the eating-disorder gate applies; the rest stays', () {
      const effect = Dimensions(
        foodRange: FoodRangeDimension(
          widening: true,
          triggerFoodDistance: true,
          safeFoodsFirst: true,
          sensoryAvoid: {SensoryAvoid.strongSmells},
        ),
      );
      final gated = Dimensions.combine(const [effect], eatingDisorderGate: true);
      expect(gated.foodRange.widening, isFalse);
      expect(gated.foodRange.triggerFoodDistance, isFalse);
      expect(gated.foodRange.safeFoodsFirst, isTrue);
      expect(gated.foodRange.sensoryAvoid, {SensoryAvoid.strongSmells});
      expect(Dimensions.combine(const [effect]).foodRange.widening, isTrue);
    });

    test('every new value is covered by Dimensions.combine', () {
      const all = Dimensions(
        goal: GoalDimension(activity: ActivityStance.noEscalation, sleepGoalOffered: true),
        planning: PlanningDimension(noFastingPlans: true),
        reminderStyle: ReminderStyleDimension(
          notAfterWeighing: true,
          skipIfLogged: true,
          oneTapDone: true,
          quietWindows: {QuietWindow(1380, 420)},
        ),
        feedback: FeedbackDimension(minTrendWeeks: 4, nutrientGapsInWords: true, possibleCausesOnRequest: true),
        lapse: LapseDimension(safeFoodDaysNeverLapse: true),
        tone: ToneDimension(noCureClaims: true),
        bodySignals: BodySignalsDimension(shortSleepCheck: true),
        foodRange: FoodRangeDimension(safeFoodsFirst: true, sensoryAvoid: {SensoryAvoid.foodsTouching}, widening: true),
      );
      final combined = Dimensions.combine(const [all, Dimensions.neutral]);
      expect(combined, all);
      expect(combined.hashCode, all.hashCode);
      expect(combined, isNot(Dimensions.neutral));
    });

    test('equality looks at every new field', () {
      const variants = [
        Dimensions(goal: GoalDimension(activity: ActivityStance.noMoreIsBetter)),
        Dimensions(goal: GoalDimension(sleepGoalOffered: true)),
        Dimensions(planning: PlanningDimension(noFastingPlans: true)),
        Dimensions(reminderStyle: ReminderStyleDimension(notAfterWeighing: true)),
        Dimensions(reminderStyle: ReminderStyleDimension(skipIfLogged: true)),
        Dimensions(reminderStyle: ReminderStyleDimension(oneTapDone: true)),
        Dimensions(reminderStyle: ReminderStyleDimension(quietWindows: {QuietWindow(1, 2)})),
        Dimensions(feedback: FeedbackDimension(minTrendWeeks: 4)),
        Dimensions(feedback: FeedbackDimension(nutrientGapsInWords: true)),
        Dimensions(feedback: FeedbackDimension(possibleCausesOnRequest: true)),
        Dimensions(lapse: LapseDimension(safeFoodDaysNeverLapse: true)),
        Dimensions(tone: ToneDimension(noCureClaims: true)),
        Dimensions(bodySignals: BodySignalsDimension(shortSleepCheck: true)),
        Dimensions(foodRange: FoodRangeDimension(safeFoodsFirst: true)),
        Dimensions(foodRange: FoodRangeDimension(sensoryAvoid: {SensoryAvoid.textures})),
        Dimensions(foodRange: FoodRangeDimension(widening: true)),
      ];
      for (var i = 0; i < variants.length; i++) {
        expect(variants[i], isNot(Dimensions.neutral), reason: '$i');
        for (var j = i + 1; j < variants.length; j++) {
          expect(variants[i], isNot(variants[j]), reason: '$i vs $j');
        }
      }
      expect(
        const ReminderStyleDimension(quietWindows: {QuietWindow(1, 2), QuietWindow(3, 4)}),
        const ReminderStyleDimension(quietWindows: {QuietWindow(3, 4), QuietWindow(1, 2)}),
      );
    });

    test('out-of-range new values are clashes: quiet windows outside 0–1439, a trend under 1 week', () {
      for (final bad in const [
        Dimensions(reminderStyle: ReminderStyleDimension(quietWindows: {QuietWindow(-1, 420)})),
        Dimensions(reminderStyle: ReminderStyleDimension(quietWindows: {QuietWindow(1380, 1440)})),
        Dimensions(reminderStyle: ReminderStyleDimension(quietWindows: {QuietWindow(1440, 0)})),
        Dimensions(feedback: FeedbackDimension(minTrendWeeks: 0)),
        Dimensions(feedback: FeedbackDimension(minTrendWeeks: -2)),
      ]) {
        expect(() => Dimensions.combine([bad]), throwsA(isA<UnresolvedClash>()), reason: '$bad');
      }
      expect(
        () => Dimensions.combine(const [
          Dimensions(
            reminderStyle: ReminderStyleDimension(quietWindows: {QuietWindow(0, 1439)}),
            feedback: FeedbackDimension(minTrendWeeks: 1),
          ),
        ]),
        returnsNormally,
      );
    });
  });

  group('protective order, wave 2 (one mutation test per protective field)', () {
    // Each entry sets one protective field and nothing else. If that field
    // were dropped from isAtLeastAsProtectiveAs, the neutral value would
    // count as at least as protective and its test would fail.
    const protective = <String, Dimensions>{
      'activity noMoreIsBetter': Dimensions(goal: GoalDimension(activity: ActivityStance.noMoreIsBetter)),
      'activity noEscalation': Dimensions(goal: GoalDimension(activity: ActivityStance.noEscalation)),
      'activity noActivityNudges': Dimensions(goal: GoalDimension(activity: ActivityStance.noActivityNudges)),
      'noFastingPlans': Dimensions(planning: PlanningDimension(noFastingPlans: true)),
      'quietWindows': Dimensions(reminderStyle: ReminderStyleDimension(quietWindows: {QuietWindow(1380, 420)})),
      'minTrendWeeks': Dimensions(feedback: FeedbackDimension(minTrendWeeks: 4)),
      'safeFoodDaysNeverLapse': Dimensions(lapse: LapseDimension(safeFoodDaysNeverLapse: true)),
      'noCureClaims': Dimensions(tone: ToneDimension(noCureClaims: true)),
      'safeFoodsFirst': Dimensions(foodRange: FoodRangeDimension(safeFoodsFirst: true)),
      'sensoryAvoid': Dimensions(foodRange: FoodRangeDimension(sensoryAvoid: {SensoryAvoid.textures})),
    };

    for (final MapEntry(key: name, value: set) in protective.entries) {
      test('$name: setting it is more protective, dropping it is not', () {
        expect(set.isAtLeastAsProtectiveAs(Dimensions.neutral), isTrue);
        expect(Dimensions.neutral.isAtLeastAsProtectiveAs(set), isFalse);
        expect(set.isAtLeastAsProtectiveAs(set), isTrue);
      });
    }

    test('activity: a stricter stance is at least as protective, a looser one is not', () {
      for (final a in ActivityStance.values) {
        for (final b in ActivityStance.values) {
          expect(
            Dimensions(goal: GoalDimension(activity: a))
                .isAtLeastAsProtectiveAs(Dimensions(goal: GoalDimension(activity: b))),
            a.index >= b.index,
            reason: '$a vs $b',
          );
        }
      }
    });

    test('quiet windows compare minute by minute: a wider window covers a narrower one', () {
      const wide = Dimensions(reminderStyle: ReminderStyleDimension(quietWindows: {QuietWindow(22 * 60, 8 * 60)}));
      const narrow = Dimensions(reminderStyle: ReminderStyleDimension(quietWindows: {QuietWindow(23 * 60, 7 * 60)}));
      const split = Dimensions(
        reminderStyle: ReminderStyleDimension(quietWindows: {QuietWindow(22 * 60, 0), QuietWindow(0, 8 * 60)}),
      );
      expect(wide.isAtLeastAsProtectiveAs(narrow), isTrue);
      expect(narrow.isAtLeastAsProtectiveAs(wide), isFalse);
      expect(split.isAtLeastAsProtectiveAs(wide) && wide.isAtLeastAsProtectiveAs(split), isTrue);
    });

    test('trend smoothing: longer is at least as protective', () {
      const four = Dimensions(feedback: FeedbackDimension(minTrendWeeks: 4));
      const two = Dimensions(feedback: FeedbackDimension(minTrendWeeks: 2));
      expect(four.isAtLeastAsProtectiveAs(two), isTrue);
      expect(two.isAtLeastAsProtectiveAs(four), isFalse);
    });

    test('sensory needs: a superset is at least as protective, a subset is not', () {
      const more = Dimensions(
        foodRange: FoodRangeDimension(sensoryAvoid: {SensoryAvoid.textures, SensoryAvoid.mixedFoods}),
      );
      const fewer = Dimensions(foodRange: FoodRangeDimension(sensoryAvoid: {SensoryAvoid.textures}));
      expect(more.isAtLeastAsProtectiveAs(fewer), isTrue);
      expect(fewer.isAtLeastAsProtectiveAs(more), isFalse);
    });

    test('combining any protective value with others is never less protective than each part', () {
      final values = protective.values.toList();
      for (var mask = 0; mask < 1 << values.length; mask++) {
        final parts = [
          for (var i = 0; i < values.length; i++)
            if (mask & (1 << i) != 0) values[i],
        ];
        final combined = Dimensions.combine(parts);
        for (final p in parts) {
          expect(combined.isAtLeastAsProtectiveAs(p), isTrue, reason: 'mask $mask');
        }
      }
    });

    test('the non-protective new values are not in the order (no approach makes them less protective)', () {
      for (final d in const [
        Dimensions(goal: GoalDimension(sleepGoalOffered: true)),
        Dimensions(reminderStyle: ReminderStyleDimension(notAfterWeighing: true, skipIfLogged: true, oneTapDone: true)),
        Dimensions(feedback: FeedbackDimension(nutrientGapsInWords: true, possibleCausesOnRequest: true)),
        Dimensions(bodySignals: BodySignalsDimension(shortSleepCheck: true)),
        Dimensions(foodRange: FoodRangeDimension(widening: true)),
      ]) {
        expect(Dimensions.neutral.isAtLeastAsProtectiveAs(d), isTrue, reason: '$d');
      }
    });
  });

  group('model tags, wave 2', () {
    test('each new tag, and never a condition', () {
      final expected = <String, Dimensions>{
        'no_more_is_better': const Dimensions(goal: GoalDimension(activity: ActivityStance.noMoreIsBetter)),
        'no_activity_escalation': const Dimensions(goal: GoalDimension(activity: ActivityStance.noEscalation)),
        'no_activity_nudges': const Dimensions(goal: GoalDimension(activity: ActivityStance.noActivityNudges)),
        'no_fasting_plans': const Dimensions(planning: PlanningDimension(noFastingPlans: true)),
        'no_cure_claims': const Dimensions(tone: ToneDimension(noCureClaims: true)),
        'safe_foods_first': const Dimensions(foodRange: FoodRangeDimension(safeFoodsFirst: true)),
        'nutrient_gaps_words': const Dimensions(feedback: FeedbackDimension(nutrientGapsInWords: true)),
        'hold_possible_causes': const Dimensions(feedback: FeedbackDimension(possibleCausesOnRequest: true)),
        'sleep_goal': const Dimensions(goal: GoalDimension(sleepGoalOffered: true)),
      };
      const cumulative = {
        'no_activity_escalation': ['no_activity_escalation', 'no_more_is_better'],
        'no_activity_nudges': ['no_activity_escalation', 'no_activity_nudges', 'no_more_is_better'],
      };
      for (final MapEntry(key: tag, value: d) in expected.entries) {
        expect(d.modelTags, cumulative[tag] ?? [tag]);
        for (final word in [...diagnosisWords, 'pain', 'fatigue', 'cfs', 'insomnia', 'memory', 'arfid', 'lithium']) {
          expect(tag, isNot(contains(word)));
        }
      }
      // Review fix: the activity tags are cumulative, like the stances. With
      // bipolar's "more is better" ban and chronic pain's no-escalation, the
      // model still sees the bipolar ban.
      final both = Dimensions.combine(const [
        Dimensions(goal: GoalDimension(activity: ActivityStance.noMoreIsBetter)),
        Dimensions(goal: GoalDimension(activity: ActivityStance.noEscalation)),
      ]);
      expect(both.modelTags, containsAll(['no_more_is_better', 'no_activity_escalation']));
      for (final stance in ActivityStance.values) {
        final tags = Dimensions(goal: GoalDimension(activity: stance)).modelTags;
        expect(tags.contains('no_more_is_better'), stance.bansMoreIsBetter, reason: '$stance');
        expect(tags.contains('no_activity_escalation'), stance.bansEscalation, reason: '$stance');
        expect(tags.contains('no_activity_nudges'), stance.bansActivityNudges, reason: '$stance');
      }
      // Sensory needs, quiet windows and widening never reach the model.
      expect(
        const Dimensions(
          foodRange: FoodRangeDimension(sensoryAvoid: {SensoryAvoid.textures}, widening: true),
          reminderStyle: ReminderStyleDimension(quietWindows: {QuietWindow(1380, 420)}),
        ).modelTags,
        isEmpty,
      );
    });
  });
}

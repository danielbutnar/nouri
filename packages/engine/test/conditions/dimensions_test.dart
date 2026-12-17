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
}

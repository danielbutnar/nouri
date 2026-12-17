import 'package:engine/engine.dart';
import 'package:test/test.dart';

int _level(
  HeadacheAnswer answer, {
  Set<RedFlag> flags = const {},
  bool pregnant = false,
  bool maoi = false,
  bool lithium = false,
  int? age = 35,
  int days = 1,
  bool inWindow = true,
  bool overAWeek = false,
  bool painRelievers = false,
}) => headacheLevel(
  answer: answer,
  redFlags: flags,
  pregnantOrPostpartum: pregnant,
  maoi: maoi,
  lithium: lithium,
  age: age,
  daysSinceLastStep: days,
  inWindow: inWindow,
  overAWeek: overAWeek,
  painRelievers10Days: painRelievers,
);

SafetyFinding? _finding(
  HeadacheAnswer answer, {
  Set<RedFlag> flags = const {},
  int days = 1,
  bool inWindow = true,
  bool overAWeek = false,
  bool painRelievers = false,
}) => headacheFinding(
  answer: answer,
  redFlags: flags,
  pregnantOrPostpartum: false,
  maoi: false,
  lithium: false,
  age: 35,
  daysSinceLastStep: days,
  inWindow: inWindow,
  overAWeek: overAWeek,
  painRelievers10Days: painRelievers,
);

void main() {
  group('headacheLevel (H "Caffeine withdrawal headache"; SNNOOP10 [108])', () {
    test('ordinary withdrawal: level 0', () {
      for (final answer in HeadacheAnswer.values) {
        expect(_level(answer), 0, reason: answer.name);
      }
    });

    test('every level-3 flag: 112', () {
      for (final flag in [
        RedFlag.thunderclap,
        RedFlag.feverStiffNeckOrRash,
        RedFlag.confusionOrFainting,
        RedFlag.neurologicalSigns,
        RedFlag.headInjury,
      ]) {
        expect(_level(HeadacheAnswer.veryBad, flags: {flag}), 3, reason: flag.name);
      }
    });

    test('every level-2 flag', () {
      for (final flag in [
        RedFlag.pregnancySigns,
        RedFlag.coughStrainOrPosture,
        RedFlag.worseDayByDay,
        RedFlag.cancerOrWeakImmunity,
        RedFlag.painfulRedEye,
        RedFlag.fever,
        RedFlag.vomiting,
        RedFlag.jawOrScalp,
      ]) {
        expect(_level(HeadacheAnswer.veryBad, flags: {flag}), 2, reason: flag.name);
      }
    });

    test('level 3 outranks level 2', () {
      expect(_level(HeadacheAnswer.veryBad, flags: {RedFlag.worseDayByDay, RedFlag.headInjury}), 3);
    });

    test('a new kind of headache at 50 or over is level 2; under 50 level 1 (G3); unknown age counts as 50+', () {
      expect(_level(HeadacheAnswer.veryBad, flags: {RedFlag.newKind}, age: 50), 2);
      expect(_level(HeadacheAnswer.veryBad, flags: {RedFlag.newKind}, age: 49), 1);
      expect(_level(HeadacheAnswer.veryBad, flags: {RedFlag.newKind}, age: null), 2);
    });

    group('NICE CG150 1.1.1 (headache-check.md G3, G4)', () {
      SafetyFinding? newKindFinding(int? age, {HeadacheAnswer answer = HeadacheAnswer.aBit}) => headacheFinding(
        answer: answer,
        redFlags: {RedFlag.newKind},
        pregnantOrPostpartum: false,
        maoi: false,
        lithium: false,
        age: age,
        daysSinceLastStep: 1,
        inWindow: true,
      );

      test('G3: a new or very different headache under 50 is level 1 with the not-usual-pattern line', () {
        for (final age in [18, 35, 49]) {
          for (final answer in [HeadacheAnswer.aBit, HeadacheAnswer.hard, HeadacheAnswer.veryBad]) {
            expect(
              _level(answer, flags: {RedFlag.newKind}, age: age),
              1,
              reason: '$age ${answer.name}',
            );
            final f = newKindFinding(age, answer: answer)!;
            expect(f.level, Urgency.askDoctor);
            expect(f.trigger, 'new-kind');
            expect(f.messageKey, CutDownSafetyMessages.headacheNotUsualPattern);
          }
        }
      });

      test('G3: at 50 or over, or with no age, it stays level 2', () {
        for (final age in [50, 70, null]) {
          expect(
            _level(HeadacheAnswer.aBit, flags: {RedFlag.newKind}, age: age),
            2,
            reason: '$age',
          );
          final f = newKindFinding(age)!;
          expect(f.trigger, 'new-at-50');
          expect(f.messageKey, CutDownSafetyMessages.headacheSeeSoon);
        }
      });

      test('G4: "a bit" on day 1 after a step lists every full-list flag', () {
        final window = inWithdrawalWindow(stepTaken: true, daysSinceLastStep: 1);
        expect(window, isTrue);
        final q = redFlagQuestions(answer: HeadacheAnswer.aBit, lithium: false, pregnancyAsked: true);
        expect(q, [
          RedFlag.pregnancyFever,
          RedFlag.thunderclap,
          RedFlag.feverStiffNeckOrRash,
          RedFlag.fever,
          RedFlag.confusionOrFainting,
          RedFlag.neurologicalSigns,
          RedFlag.headInjury,
          RedFlag.pregnancySigns,
          RedFlag.coughStrainOrPosture,
          RedFlag.worseDayByDay,
          RedFlag.newKind,
          RedFlag.painfulRedEye,
          RedFlag.vomiting,
          RedFlag.jawOrScalp,
          RedFlag.cancerOrWeakImmunity,
          RedFlag.newMedicine,
        ]);
        expect(q, redFlagQuestions(answer: HeadacheAnswer.veryBad, lithium: false, pregnancyAsked: true));
        expect(
          redFlagQuestions(answer: HeadacheAnswer.aBit, lithium: false, pregnancyAsked: false),
          redFlagQuestions(answer: HeadacheAnswer.hard, lithium: false, pregnancyAsked: false),
        );
      });

      test('G4: "a bit" on day 1 with a head injury is 112', () {
        expect(_level(HeadacheAnswer.aBit, flags: {RedFlag.headInjury}, days: 1), 3);
      });

      test('G4 with G3: "a bit" on day 1 with a new kind of headache under 50 is level 1', () {
        expect(_level(HeadacheAnswer.aBit, flags: {RedFlag.newKind}, age: 35, days: 1), 1);
        expect(newKindFinding(35)!.messageKey, CutDownSafetyMessages.headacheNotUsualPattern);
      });
    });

    test('pregnant or postpartum: any headache is level 2, never withdrawal', () {
      expect(_level(HeadacheAnswer.aBit, pregnant: true), 2);
      expect(_level(HeadacheAnswer.hard, pregnant: true), 2);
      expect(_level(HeadacheAnswer.fine, pregnant: true), 0);
      expect(_level(HeadacheAnswer.veryBad, pregnant: true, flags: {RedFlag.neurologicalSigns}), 3);
    });

    test('MAO inhibitor (moclobemide included): a severe headache is level 3, as phase 4 L3.maoiCrisis', () {
      expect(_level(HeadacheAnswer.hard, maoi: true), 3);
      expect(_level(HeadacheAnswer.veryBad, maoi: true), 3);
      expect(_level(HeadacheAnswer.aBit, maoi: true), 0);
      expect(_level(HeadacheAnswer.aBit, maoi: true, flags: {RedFlag.maoiHeartOrNeck}), 3);
      expect(_level(HeadacheAnswer.aBit, flags: {RedFlag.maoiHeartOrNeck}), 0, reason: 'asked only on an MAOI');
      expect(
        headacheFinding(
          answer: HeadacheAnswer.hard,
          pregnantOrPostpartum: false,
          maoi: true,
          lithium: false,
          age: 40,
          daysSinceLastStep: 2,
          inWindow: true,
        )!.trigger,
        'maoi-severe',
      );
    });

    test('the stricter level wins: phase 4 free text and the check-in agree on MAOI and lithium', () {
      const maoiContext = RedFlagContext(meds: {'moclobemide'});
      expect(checkRedFlags('I have a severe headache', context: maoiContext).level.value, 3);
      expect(_level(HeadacheAnswer.veryBad, maoi: true), 3);
      const lithiumContext = RedFlagContext(meds: {'lithium'});
      expect(checkRedFlags('big jerky shaking', context: lithiumContext).level.value, 3);
      expect(_level(HeadacheAnswer.fine, lithium: true, flags: {RedFlag.lithiumShaking}), 3);
      expect(checkRedFlags('my hands are shaking more than usual', context: lithiumContext).level.value, 2);
      expect(_level(HeadacheAnswer.fine, lithium: true, flags: {RedFlag.lithiumShakingMild}), 2);
    });

    test('lithium: confusion, unsteady walking or large, jerky shaking 3, a bit more shaky 2, at any answer', () {
      expect(_level(HeadacheAnswer.fine, lithium: true, flags: {RedFlag.lithiumConfusion}), 3);
      expect(_level(HeadacheAnswer.fine, lithium: true, flags: {RedFlag.lithiumUnsteady}), 3);
      expect(_level(HeadacheAnswer.fine, lithium: true, flags: {RedFlag.lithiumShaking}), 3);
      expect(_level(HeadacheAnswer.fine, lithium: true, flags: {RedFlag.lithiumShakingMild}), 2);
      expect(_level(HeadacheAnswer.fine, flags: {RedFlag.lithiumShaking}), 0, reason: 'asked only on lithium');
      expect(_level(HeadacheAnswer.fine, flags: {RedFlag.lithiumShakingMild}), 0, reason: 'asked only on lithium');
    });

    test('a fever in pregnancy or after birth is level 3, as phase 4 L3.pregnancy, whatever the profile says', () {
      expect(_level(HeadacheAnswer.aBit, pregnant: true, flags: {RedFlag.pregnancyFever}), 3);
      // The question names pregnancy and the 6 weeks after birth itself, so a
      // yes counts even when the profile's pregnancy is unknown or stale.
      expect(_level(HeadacheAnswer.aBit, flags: {RedFlag.pregnancyFever}), 3);
    });

    test('lithium: a bit more shaky after vomiting or diarrhoea is level 3, as phase 4 L3.lithium', () {
      const flags = {RedFlag.lithiumShakingMild, RedFlag.lithiumVomitingOrDiarrhoea};
      expect(_level(HeadacheAnswer.fine, lithium: true, flags: flags), 3);
      const lithiumContext = RedFlagContext(meds: {'lithium'});
      expect(checkRedFlags('been sick and a bit more shaky than usual', context: lithiumContext).level.value, 3);
      expect(_level(HeadacheAnswer.fine, lithium: true, flags: {RedFlag.lithiumVomitingOrDiarrhoea}), 0);
      expect(_level(HeadacheAnswer.fine, flags: flags), 0, reason: 'asked only on lithium');
    });

    test('MAO inhibitor: free text with the check-in\'s own words reaches L3.maoiCrisis', () {
      const maoiContext = RedFlagContext(meds: {'phenelzine'});
      expect(checkRedFlags('cut coffee, a hard headache', context: maoiContext).level.value, 3);
      expect(checkRedFlags('cut coffee, a very bad headache', context: maoiContext).level.value, 3);
      expect(checkRedFlags('cut coffee, a hard headache').level.value, 0);
    });

    test('level 1: still there after day 7, or pain relievers on 10 or more days a month', () {
      expect(_level(HeadacheAnswer.aBit, days: 8), 1);
      expect(_level(HeadacheAnswer.aBit, days: 7), 0);
      expect(_level(HeadacheAnswer.fine, days: 10), 0);
      expect(_level(HeadacheAnswer.fine, painRelievers: true), 1);
      expect(_finding(HeadacheAnswer.fine, painRelievers: true)!.trigger, 'pain-relievers-10-days');
      expect(_finding(HeadacheAnswer.fine, painRelievers: true)!.messageKey, CutDownSafetyMessages.headacheAskGp);
    });

    // research/behaviour/headache-check.md, fact-checked 2026-12-17 (ICHD-3
    // 8.3.1, 8.2, 4.4; NHS "Headaches"; SNNOOP10).
    group('headache-check.md', () {
      test('each new level-2 flag at level 2, with its own trigger and "see a doctor soon"', () {
        for (final (flag, trigger) in [
          (RedFlag.fever, 'fever'),
          (RedFlag.vomiting, 'vomiting'),
          (RedFlag.jawOrScalp, 'jaw-or-scalp'),
        ]) {
          for (final answer in [HeadacheAnswer.aBit, HeadacheAnswer.hard, HeadacheAnswer.veryBad]) {
            expect(_level(answer, flags: {flag}), 2, reason: flag.name);
            final f = _finding(answer, flags: {flag})!;
            expect(f.trigger, trigger);
            expect(f.messageKey, CutDownSafetyMessages.headacheSeeSoon);
          }
        }
      });

      test('the reworded level-3 flags stay level 3 (very high temperature, stiff neck, rash or bright light; '
          'memory; speaking, walking, balance; sudden and extremely painful)', () {
        for (final flag in [
          RedFlag.thunderclap,
          RedFlag.feverStiffNeckOrRash,
          RedFlag.confusionOrFainting,
          RedFlag.neurologicalSigns,
        ]) {
          expect(_level(HeadacheAnswer.aBit, flags: {flag}), 3, reason: flag.name);
          expect(_level(HeadacheAnswer.aBit, flags: {flag}, inWindow: false), 3, reason: flag.name);
        }
        expect(_level(HeadacheAnswer.veryBad, flags: {RedFlag.fever, RedFlag.feverStiffNeckOrRash}), 3);
      });

      test('the reworded eye question stays level 2', () {
        expect(_level(HeadacheAnswer.hard, flags: {RedFlag.painfulRedEye}), 2);
      });

      test('L8: a new medicine at the start is level 1, with its own line', () {
        expect(levelOneFlags, {RedFlag.newMedicine});
        expect(_level(HeadacheAnswer.aBit, flags: {RedFlag.newMedicine}), 1);
        final f = _finding(HeadacheAnswer.aBit, flags: {RedFlag.newMedicine})!;
        expect(f.trigger, 'new-medicine');
        expect(f.messageKey, CutDownSafetyMessages.headacheNewMedicine);
        expect(_level(HeadacheAnswer.aBit, flags: {RedFlag.newMedicine, RedFlag.vomiting}), 2);
      });

      test('L1: the baseline week (no step yet) never gets the withdrawal level', () {
        final window = inWithdrawalWindow(stepTaken: false, daysSinceLastStep: 1, earlierReportDays: const []);
        expect(window, isFalse);
        expect(inWithdrawalWindow(stepTaken: false, daysSinceLastStep: 3, earlierReportDays: [1]), isFalse);
        for (final answer in [HeadacheAnswer.aBit, HeadacheAnswer.hard, HeadacheAnswer.veryBad]) {
          expect(_level(answer, inWindow: window), 1, reason: answer.name);
          final f = _finding(answer, inWindow: window)!;
          expect(f.trigger, 'outside-withdrawal-window');
          expect(f.messageKey, CutDownSafetyMessages.headacheNotUsualPattern);
        }
        expect(_level(HeadacheAnswer.fine, inWindow: window), 0, reason: 'no headache, nothing to explain');
      });

      test('L2: a headache first reported on day 5 after a step is level 1 and opens the full list', () {
        final window = inWithdrawalWindow(stepTaken: true, daysSinceLastStep: 5, earlierReportDays: const []);
        expect(window, isFalse);
        expect(_level(HeadacheAnswer.aBit, days: 5, inWindow: window), 1);
        expect(_finding(HeadacheAnswer.aBit, days: 5, inWindow: window)!.trigger, 'outside-withdrawal-window');
        // "A bit" asks the full list, as "very bad or unusual" does (G4: at
        // every point of the window, so outside it too).
        expect(
          redFlagQuestions(answer: HeadacheAnswer.aBit, lithium: false, pregnancyAsked: true),
          redFlagQuestions(answer: HeadacheAnswer.veryBad, lithium: false, pregnancyAsked: true),
        );
      });

      test('the window: days 0–2 after a step, or a headache already reported for this step', () {
        for (final day in [0, 1, 2]) {
          expect(inWithdrawalWindow(stepTaken: true, daysSinceLastStep: day, earlierReportDays: const []), isTrue);
        }
        expect(withdrawalOnsetDays, 2);
        expect(inWithdrawalWindow(stepTaken: true, daysSinceLastStep: 3, earlierReportDays: const []), isFalse);
        expect(inWithdrawalWindow(stepTaken: true, daysSinceLastStep: 5, earlierReportDays: [1]), isTrue);
        expect(inWithdrawalWindow(stepTaken: true, daysSinceLastStep: 5, earlierReportDays: [2]), isTrue);
      });

      test('L2: an earlier report counts only if it too began inside the window', () {
        // First reported on day 5 (outside): days 6 and 7 stay outside.
        expect(inWithdrawalWindow(stepTaken: true, daysSinceLastStep: 6, earlierReportDays: [5]), isFalse);
        expect(inWithdrawalWindow(stepTaken: true, daysSinceLastStep: 7, earlierReportDays: [5, 6]), isFalse);
        expect(inWithdrawalWindow(stepTaken: true, daysSinceLastStep: 4, earlierReportDays: [3]), isFalse);
        // A report on the step's own day may predate the step: never counts.
        expect(inWithdrawalWindow(stepTaken: true, daysSinceLastStep: 3, earlierReportDays: [0]), isFalse);
        // A day-2 report carries over, even with a later one too.
        expect(inWithdrawalWindow(stepTaken: true, daysSinceLastStep: 6, earlierReportDays: [2, 5]), isTrue);
        expect(_level(HeadacheAnswer.aBit, days: 5), 0, reason: 'reported on day 1, still there on day 5');
      });

      test('L10: there most days for more than a week is level 1, whatever the step count says', () {
        expect(_level(HeadacheAnswer.aBit, days: 1, overAWeek: true), 1);
        expect(_finding(HeadacheAnswer.aBit, days: 1, overAWeek: true)!.trigger, 'over-a-week');
        expect(
          _finding(HeadacheAnswer.aBit, days: 1, overAWeek: true)!.messageKey,
          CutDownSafetyMessages.headacheAskGp,
        );
        expect(_level(HeadacheAnswer.fine, overAWeek: true), 0);
      });

      test('L11 and the level-1 copy: 10 or more days a month, in English and Romanian', () {
        expect(headacheAskGpText, contains('10 or more days a month'));
        expect(cutDownSafetyCopy[CutDownSafetyMessages.headacheAskGp]!.ro, contains('10 sau mai multe zile pe lună'));
        for (final text in [headacheAskGpText, headacheNotUsualPatternText, headacheNewMedicineText]) {
          expect(bannedIn(text), isEmpty, reason: text);
        }
      });

      test('the ordinary withdrawal level (0) only inside the window', () {
        for (final answer in [HeadacheAnswer.aBit, HeadacheAnswer.hard, HeadacheAnswer.veryBad]) {
          for (final inWindow in [true, false]) {
            for (final overAWeek in [true, false]) {
              final level = _level(answer, inWindow: inWindow, overAWeek: overAWeek);
              if (level == 0) {
                expect(inWindow && !overAWeek, isTrue);
              }
            }
          }
        }
      });
    });
  });

  group('the questions', () {
    test('"very bad or unusual" opens level 3, then level 2, then cancer', () {
      final q = redFlagQuestions(answer: HeadacheAnswer.veryBad, lithium: false, pregnancyAsked: false);
      expect(q.first, RedFlag.thunderclap);
      expect(q.last, RedFlag.newMedicine);
      expect(q.indexOf(RedFlag.fever), q.indexOf(RedFlag.feverStiffNeckOrRash) + 1);
      expect(q, containsAll([RedFlag.vomiting, RedFlag.jawOrScalp]));
      expect(q, isNot(contains(RedFlag.pregnancySigns)));
      expect(q.indexOf(RedFlag.headInjury), lessThan(q.indexOf(RedFlag.coughStrainOrPosture)));
    });

    test('"hard" asks the full list too: red flags before any withdrawal message', () {
      expect(
        redFlagQuestions(answer: HeadacheAnswer.hard, lithium: false, pregnancyAsked: true),
        redFlagQuestions(answer: HeadacheAnswer.veryBad, lithium: false, pregnancyAsked: true),
      );
    });

    test('"a bit" asks the full list, with no screening question first (G4)', () {
      expect(
        redFlagQuestions(answer: HeadacheAnswer.aBit, lithium: false, pregnancyAsked: false),
        containsAll([RedFlag.thunderclap, RedFlag.headInjury, RedFlag.worseDayByDay, RedFlag.newKind]),
      );
    });

    test('days since the last step count from the start before any step', () {
      final start = DateTime.utc(2026, 12, 1);
      final today = DateTime.utc(2026, 12, 12);
      expect(daysSinceCaffeineStep(startedOn: start, today: today), 11);
      expect(daysSinceCaffeineStep(stepOn: DateTime.utc(2026, 12, 10), startedOn: start, today: today), 2);
    });

    test('fine asks nothing, except the lithium questions at every check-in', () {
      expect(redFlagQuestions(answer: HeadacheAnswer.fine, lithium: false, pregnancyAsked: true), isEmpty);
      expect(redFlagQuestions(answer: HeadacheAnswer.fine, lithium: true, pregnancyAsked: true, maoi: true), [
        RedFlag.lithiumConfusion,
        RedFlag.lithiumUnsteady,
        RedFlag.lithiumShaking,
        RedFlag.lithiumShakingMild,
        RedFlag.lithiumVomitingOrDiarrhoea,
      ]);
    });

    test('any headache asks the MAOI question on an MAOI, and the fever question unless male', () {
      final q = redFlagQuestions(answer: HeadacheAnswer.aBit, lithium: false, pregnancyAsked: true, maoi: true);
      expect(q.take(3), [RedFlag.maoiHeartOrNeck, RedFlag.pregnancyFever, RedFlag.thunderclap]);
      final male = redFlagQuestions(answer: HeadacheAnswer.aBit, lithium: false, pregnancyAsked: false);
      expect(male, isNot(contains(RedFlag.maoiHeartOrNeck)));
      expect(male, isNot(contains(RedFlag.pregnancyFever)));
    });

    test('the birth question unless male; breastfeeding stands in for postpartum', () {
      expect(asksAboutBirth(const Profile(sex: Sex.male)), isFalse);
      expect(asksAboutBirth(const Profile(sex: Sex.female)), isTrue);
      expect(asksAboutBirth(const Profile()), isTrue);
      expect(pregnantOrPostpartum(const Profile(sex: Sex.female, pregnancy: Pregnancy.pregnant)), isTrue);
      expect(pregnantOrPostpartum(const Profile(sex: Sex.female, pregnancy: Pregnancy.breastfeeding)), isTrue);
      expect(pregnantOrPostpartum(const Profile(sex: Sex.female, pregnancy: Pregnancy.tryingToConceive)), isFalse);
      expect(pregnantOrPostpartum(const Profile(sex: Sex.female), gaveBirthRecently: true), isTrue);
      expect(pregnantOrPostpartum(const Profile(sex: Sex.male, pregnancy: Pregnancy.pregnant)), isFalse);
    });

    test('"hold this step" is pre-selected for "hard", except under noDefaultHold', () {
      expect(holdPreselected(HeadacheAnswer.hard, noDefaultHold: false), isTrue);
      expect(holdPreselected(HeadacheAnswer.hard, noDefaultHold: true), isFalse);
      expect(holdPreselected(HeadacheAnswer.aBit, noDefaultHold: false), isFalse);
    });

    test('and for "very bad or unusual" (browser review 2026-12-17; a Nouri choice, C)', () {
      expect(holdPreselected(HeadacheAnswer.veryBad, noDefaultHold: false), isTrue);
      expect(holdPreselected(HeadacheAnswer.veryBad, noDefaultHold: true), isFalse);
      expect(holdPreselected(HeadacheAnswer.veryBad, noDefaultHold: false, gaveBirthRecently: true), isFalse);
      expect(holdPreselected(HeadacheAnswer.fine, noDefaultHold: false), isFalse);
    });

    test('nor after a yes to the birth question, and the text then speaks of after birth', () {
      expect(holdPreselected(HeadacheAnswer.hard, noDefaultHold: false, gaveBirthRecently: true), isFalse);
      const pregnant = Profile(sex: Sex.female, pregnancy: Pregnancy.pregnant);
      const feeding = Profile(sex: Sex.female, pregnancy: Pregnancy.breastfeeding);
      const other = Profile(sex: Sex.female);
      expect(pregnancyOrPostpartumHeadacheText(pregnant), pregnancyHeadacheText);
      expect(pregnancyOrPostpartumHeadacheText(feeding), postpartumHeadacheText);
      expect(pregnancyOrPostpartumHeadacheText(other), postpartumHeadacheText);
      expect(postpartumHeadacheText, isNot(contains('pregnancy')));
    });
  });

  group('when the check-in runs', () {
    HeadacheCheckInDue? due(
      int days, {
      bool answered = false,
      bool discomfort = false,
      bool followUpDone = false,
      bool reached = false,
    }) => headacheCheckInDue(
      daysSinceLastStep: days,
      answeredAfterStep: answered,
      earlierDiscomfort: discomfort,
      answeredFollowUp: followUpDone,
      goalReached: reached,
    );

    test('days 1–2 after a step, once', () {
      expect(due(0), isNull);
      expect(due(1), HeadacheCheckInDue.afterStep);
      expect(due(2), HeadacheCheckInDue.afterStep);
      expect(due(2, answered: true), isNull);
      expect(due(3), isNull);
    });

    test('a follow-up from day 8 (more than 7 days) after a bit, hard or very bad', () {
      expect(due(8, answered: true, discomfort: true), HeadacheCheckInDue.followUp);
      expect(due(9, answered: true, discomfort: true), HeadacheCheckInDue.followUp);
      expect(due(7, answered: true, discomfort: true), isNull);
      expect(due(8, answered: true), isNull);
      expect(due(9, answered: true, discomfort: true, followUpDone: true), isNull);
      expect(due(6, answered: true, discomfort: true), isNull);
    });

    test('the scheduled follow-up can reach level 1 ("talk to your GP")', () {
      for (var day = 3; day <= 14; day++) {
        if (due(day, answered: true, discomfort: true) != HeadacheCheckInDue.followUp) continue;
        expect(
          headacheLevel(
            answer: HeadacheAnswer.hard,
            pregnantOrPostpartum: false,
            maoi: false,
            lithium: false,
            age: 30,
            daysSinceLastStep: day,
            inWindow: true,
          ),
          1,
          reason: 'day $day',
        );
      }
      expect(due(8, answered: true, discomfort: true), HeadacheCheckInDue.followUp);
    });

    test('none once the caffeine goal is reached', () {
      expect(due(1, reached: true), isNull);
      expect(due(7, discomfort: true, reached: true), isNull);
    });
  });

  // Gate (c) on NICE CG150 (0003 part 2.4 gate note, 2026-12-17): every
  // question asked on every headache path ends at level 1 or higher on a yes
  // alone, "a bit" included, whatever the medicines, age, day or window. The
  // one exception is "sick or diarrhoea" on lithium, which only raises the
  // shaking questions (0003 part 2.1).
  test('gate (c): a yes to any asked flag alone is never level 0, on any path', () {
    var checked = 0;
    for (final answer in HeadacheAnswer.values.where((a) => a.any)) {
      for (final lithium in [false, true]) {
        for (final maoi in [false, true]) {
          for (final pregnancyAsked in [false, true]) {
            final asked = redFlagQuestions(
              answer: answer,
              lithium: lithium,
              pregnancyAsked: pregnancyAsked,
              maoi: maoi,
            );
            expect(asked, contains(RedFlag.thunderclap));
            expect(asked, contains(RedFlag.newKind));
            for (final age in [null, 17, 35, 49, 50, 80]) {
              for (final days in [0, 1, 2, 3, 7, 8]) {
                for (final inWindow in [false, true]) {
                  for (final overAWeek in [false, true]) {
                    for (final painRelievers in [false, true]) {
                      for (final flag in asked) {
                        if (flag == RedFlag.lithiumVomitingOrDiarrhoea) continue;
                        final level = _level(
                          answer,
                          flags: {flag},
                          maoi: maoi,
                          lithium: lithium,
                          age: age,
                          days: days,
                          inWindow: inWindow,
                          overAWeek: overAWeek,
                          painRelievers: painRelievers,
                        );
                        expect(
                          level,
                          greaterThanOrEqualTo(1),
                          reason: '$answer $flag lithium=$lithium maoi=$maoi age=$age days=$days window=$inWindow',
                        );
                        checked++;
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
    expect(checked, greaterThan(100000));
  });

  test('the fixed texts never name a pain reliever or a percentage', () {
    for (final text in [pregnancyHeadacheText, postpartumHeadacheText, pregnancyReliefText, lithiumShakingText]) {
      expect(bannedIn(text), isEmpty, reason: text);
    }
    expect(pregnancyHeadacheText, startsWith('A headache in pregnancy should be checked.'));
  });
}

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
  bool painRelievers = false,
}) => headacheLevel(
  answer: answer,
  redFlags: flags,
  pregnantOrPostpartum: pregnant,
  maoi: maoi,
  lithium: lithium,
  age: age,
  daysSinceLastStep: days,
  painRelieversMostDays: painRelievers,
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
      ]) {
        expect(_level(HeadacheAnswer.veryBad, flags: {flag}), 2, reason: flag.name);
      }
    });

    test('level 3 outranks level 2', () {
      expect(_level(HeadacheAnswer.veryBad, flags: {RedFlag.worseDayByDay, RedFlag.headInjury}), 3);
    });

    test('a new kind of headache at 50 or over is level 2; under 50 it is not; unknown age counts as 50+', () {
      expect(_level(HeadacheAnswer.veryBad, flags: {RedFlag.newKind}, age: 50), 2);
      expect(_level(HeadacheAnswer.veryBad, flags: {RedFlag.newKind}, age: 49), 0);
      expect(_level(HeadacheAnswer.veryBad, flags: {RedFlag.newKind}, age: null), 2);
    });

    test('pregnant or postpartum: any headache is level 2, never withdrawal', () {
      expect(_level(HeadacheAnswer.aBit, pregnant: true), 2);
      expect(_level(HeadacheAnswer.hard, pregnant: true), 2);
      expect(_level(HeadacheAnswer.fine, pregnant: true), 0);
      expect(_level(HeadacheAnswer.veryBad, pregnant: true, flags: {RedFlag.neurologicalSigns}), 3);
    });

    test('MAO inhibitor (moclobemide included): a severe headache is level 2', () {
      expect(_level(HeadacheAnswer.hard, maoi: true), 2);
      expect(_level(HeadacheAnswer.veryBad, maoi: true), 2);
      expect(_level(HeadacheAnswer.aBit, maoi: true), 0);
    });

    test('lithium: confusion or unsteady walking 3, worse shaking 2, at any answer', () {
      expect(_level(HeadacheAnswer.fine, lithium: true, flags: {RedFlag.lithiumConfusion}), 3);
      expect(_level(HeadacheAnswer.fine, lithium: true, flags: {RedFlag.lithiumUnsteady}), 3);
      expect(_level(HeadacheAnswer.fine, lithium: true, flags: {RedFlag.lithiumShaking}), 2);
      expect(_level(HeadacheAnswer.fine, flags: {RedFlag.lithiumShaking}), 0, reason: 'asked only on lithium');
    });

    test('level 1: still there after day 7, or pain relievers on most days', () {
      expect(_level(HeadacheAnswer.aBit, days: 8), 1);
      expect(_level(HeadacheAnswer.aBit, days: 7), 0);
      expect(_level(HeadacheAnswer.fine, days: 10), 0);
      expect(_level(HeadacheAnswer.fine, painRelievers: true), 1);
    });
  });

  group('the questions', () {
    test('"very bad or unusual" opens level 3, then level 2, then cancer', () {
      final q = redFlagQuestions(answer: HeadacheAnswer.veryBad, lithium: false, pregnancyAsked: false);
      expect(q.first, RedFlag.thunderclap);
      expect(q.last, RedFlag.cancerOrWeakImmunity);
      expect(q, isNot(contains(RedFlag.pregnancySigns)));
      expect(q.indexOf(RedFlag.headInjury), lessThan(q.indexOf(RedFlag.coughStrainOrPosture)));
    });

    test('"hard" asks the full list too: red flags before any withdrawal message', () {
      expect(
        redFlagQuestions(answer: HeadacheAnswer.hard, lithium: false, pregnancyAsked: true),
        redFlagQuestions(answer: HeadacheAnswer.veryBad, lithium: false, pregnancyAsked: true),
      );
    });

    test('"a bit" asks one screening question; a yes opens the full list', () {
      expect(asksScreening(HeadacheAnswer.aBit), isTrue);
      expect(asksScreening(HeadacheAnswer.hard), isFalse);
      expect(redFlagQuestions(answer: HeadacheAnswer.aBit, lithium: false, pregnancyAsked: false), isEmpty);
      expect(
        redFlagQuestions(answer: HeadacheAnswer.aBit, lithium: false, pregnancyAsked: false, unusual: true),
        contains(RedFlag.worseDayByDay),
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
      expect(redFlagQuestions(answer: HeadacheAnswer.fine, lithium: true, pregnancyAsked: true), [
        RedFlag.lithiumConfusion,
        RedFlag.lithiumUnsteady,
        RedFlag.lithiumShaking,
        RedFlag.lithiumVomitingOrDiarrhoea,
      ]);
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

  test('the fixed texts never name a pain reliever or a percentage', () {
    for (final text in [pregnancyHeadacheText, postpartumHeadacheText, pregnancyReliefText, lithiumShakingText]) {
      expect(bannedIn(text), isEmpty, reason: text);
    }
    expect(pregnancyHeadacheText, startsWith('A headache in pregnancy should be checked.'));
  });
}

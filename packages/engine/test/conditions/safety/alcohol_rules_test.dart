import 'package:engine/engine.dart';
import 'package:test/test.dart';

Set<String> triggers(List<SafetyFinding> findings) => {for (final f in findings) f.trigger};

void main() {
  test('silence is not a signal: no answers, no finding', () {
    expect(alcoholFindings(), isEmpty);
    expect(alcoholFindings(auditCPositive: false), isEmpty);
  });

  group('level 3 (call 112)', () {
    for (final (name, answers) in [
      ('confusion', const AlcoholAnswers(stoppedOrCutDownRecently: true, confusion: true)),
      ('a seizure', const AlcoholAnswers(stoppedOrCutDownRecently: true, seizure: true)),
      ('hallucinations', const AlcoholAnswers(stoppedOrCutDownRecently: true, hallucinations: true)),
      ('severe shaking', const AlcoholAnswers(stoppedOrCutDownRecently: true, severeShaking: true)),
    ]) {
      test('$name after stopping or cutting down', () {
        final f = alcoholFindings(answers: answers);
        expect(triggers(f), {'withdrawal-signs'});
        expect(mostUrgent(f)!.level, Urgency.emergency);
        expect(mostUrgent(f)!.messageKey, SafetyMessages.call112);
        expect(mostUrgent(f)!.ruleId, SafetyRuleIds.alcohol);
      });
    }

    test('withdrawal signs need the stop; shaking alone is not level 3', () {
      expect(alcoholFindings(answers: const AlcoholAnswers(severeShaking: true, hallucinations: true)), isEmpty);
    });

    test('Wernicke-type signs: confusion with unsteady walking or eye problems in a heavy drinker', () {
      for (final answers in [
        const AlcoholAnswers(drinksHeavily: true, confusion: true, unsteadyWalking: true),
        const AlcoholAnswers(drinksHeavilyDaily: true, confusion: true, eyeProblems: true),
      ]) {
        final f = alcoholFindings(answers: answers);
        expect(triggers(f), contains('wernicke-signs'));
        expect(mostUrgent(f)!.level, Urgency.emergency);
      }
      // A positive AUDIT-C counts as heavy drinking for this rule.
      expect(
        triggers(
          alcoholFindings(answers: const AlcoholAnswers(confusion: true, eyeProblems: true), auditCPositive: true),
        ),
        contains('wernicke-signs'),
      );
      expect(alcoholFindings(answers: const AlcoholAnswers(confusion: true, unsteadyWalking: true)), isEmpty);
      expect(alcoholFindings(answers: const AlcoholAnswers(drinksHeavily: true, unsteadyWalking: true)), isEmpty);
    });
  });

  group('level 2 (see a doctor soon)', () {
    for (final (trigger, answers) in [
      ('morning-drinking', const AlcoholAnswers(morningDrinking: true)),
      ('drinks-to-stop-shaking', const AlcoholAnswers(drinksToStopShaking: true)),
      ('failed-to-cut-down', const AlcoholAnswers(failedToCutDown: true)),
    ]) {
      test(trigger, () {
        final f = alcoholFindings(answers: answers);
        expect(triggers(f), {trigger});
        expect(f.single.level, Urgency.seeDoctorSoon);
        expect(f.single.messageKey, SafetyMessages.alcoholSeeSoon);
      });
    }

    test('wants to stop after daily heavy drinking: "stopping suddenly can be dangerous"', () {
      final f = alcoholFindings(answers: const AlcoholAnswers(wantsToStop: true, drinksHeavilyDaily: true));
      expect(triggers(f), {'wants-to-stop-after-daily-heavy'});
      expect(f.single.level, Urgency.seeDoctorSoon);
      expect(f.single.messageKey, SafetyMessages.alcoholStoppingSuddenly);
      expect(alcoholFindings(answers: const AlcoholAnswers(wantsToStop: true)), isEmpty);
    });

    test('positive AUDIT-C with a stated wish to stop', () {
      final f = alcoholFindings(answers: const AlcoholAnswers(wantsToStop: true), auditCPositive: true);
      expect(triggers(f), containsAll(['audit-c-positive-wants-to-stop', 'audit-c-positive']));
      expect(mostUrgent(f)!.level, Urgency.seeDoctorSoon);
    });
  });

  group('level 1 (talk to your GP)', () {
    test('positive AUDIT-C otherwise', () {
      final f = alcoholFindings(auditCPositive: true);
      expect(triggers(f), {'audit-c-positive'});
      expect(f.single.level, Urgency.askDoctor);
    });

    test('past gastric bypass plus rising drinks (explicit input; Nouri does not ask yet)', () {
      final f = alcoholFindings(answers: const AlcoholAnswers(pastGastricBypass: true, drinksRising: true));
      expect(triggers(f), {'gastric-bypass-rising-drinks'});
      expect(f.single.level, Urgency.askDoctor);
      expect(f.single.messageKey, SafetyMessages.bypassDrinksAskTeam);
      // Only what [X33], [X34] support: more drinking problems after
      // surgery, nothing about alcohol acting more strongly (verify round 2).
      final copy = safetyCopy[SafetyMessages.bypassDrinksAskTeam]!;
      expect(copy.en, contains('Drinking problems can become more common'));
      expect(copy.en, isNot(contains('affect you more')));
      expect(copy.ro, isNot(contains('mai tare')));
      expect(alcoholFindings(answers: const AlcoholAnswers(pastGastricBypass: true)), isEmpty);
      expect(alcoholFindings(answers: const AlcoholAnswers(drinksRising: true)), isEmpty);
    });
  });

  test('AUDIT-C sources split: [X1] accuracy is A, the [X3] cut-off is C (verify round 1)', () {
    for (final f in [
      ...alcoholFindings(auditCPositive: true),
      ...alcoholFindings(answers: const AlcoholAnswers(wantsToStop: true), auditCPositive: true),
    ]) {
      final x = f.evidence.where((e) => e.ref.contains('[X1]') || e.ref.contains('[X3]')).toList();
      expect(x.where((e) => e.ref.contains('[X3]')).single.grade, 'C', reason: f.trigger);
      expect(x.where((e) => e.ref.contains('[X1]')).single.grade, 'A', reason: f.trigger);
    }
  });

  test('the most urgent wins', () {
    final f = alcoholFindings(
      answers: const AlcoholAnswers(stoppedOrCutDownRecently: true, seizure: true, morningDrinking: true),
      auditCPositive: true,
    );
    expect(mostUrgent(f)!.trigger, 'withdrawal-signs');
  });

  test('AUDIT-C feeds the rule through its sex cut-off', () {
    final score = AuditC(2, 1, 1); // 4: positive for women and unknown sex, not for men.
    expect(alcoholFindings(auditCPositive: score.positiveFor(Sex.male)), isEmpty);
    expect(triggers(alcoholFindings(auditCPositive: score.positiveFor(null))), {'audit-c-positive'});
  });
}

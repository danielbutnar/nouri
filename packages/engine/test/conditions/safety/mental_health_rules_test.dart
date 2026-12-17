import 'package:engine/engine.dart';
import 'package:test/test.dart';

final day = DateTime.utc(2026, 12, 16);

Set<String> triggers(List<SafetyFinding> findings) => {for (final f in findings) f.trigger};

Urgency? top(List<SafetyFinding> findings) => mostUrgent(findings)?.level;

void main() {
  test('silence is not a signal: no answers, no logs, no finding', () {
    expect(mentalHealthFindings(), isEmpty);
    expect(mentalHealthFindings(medicines: ['olanzapine', 'lithium']), isEmpty);
    expect(mentalHealthFindings(medicines: ['olanzapine'], weights: const []), isEmpty);
    expect(mentalHealthFindings(medicines: ['olanzapine'], weights: [WeightLog(day, 80)]), isEmpty);
  });

  group('level 3 (call 112)', () {
    test('plan or intent to end their life or harm themselves now', () {
      final f = mentalHealthFindings(answers: const MentalHealthAnswers(planOrIntentNow: true));
      expect(triggers(f), {'plan-or-intent-now'});
      expect(top(f), Urgency.emergency);
      expect(f.single.messageKey, SafetyMessages.call112);
      expect(f.single.ruleId, SafetyRuleIds.mentalHealth);
      expect(f.single.evidence, isNotEmpty);
    });

    test('an overdose taken', () {
      final f = mentalHealthFindings(answers: const MentalHealthAnswers(overdoseTaken: true));
      expect(triggers(f), {'overdose-taken'});
      expect(top(f), Urgency.emergency);
    });

    for (final (name, answers) in [
      ('confusion', const MentalHealthAnswers(vomitingOrDiarrhoea: true, confusion: true)),
      ('unsteady walking', const MentalHealthAnswers(vomitingOrDiarrhoea: true, unsteadyWalking: true)),
      ('coarse tremor', const MentalHealthAnswers(vomitingOrDiarrhoea: true, coarseTremor: true)),
    ]) {
      test('lithium with $name after vomiting or diarrhoea', () {
        final f = mentalHealthFindings(answers: answers, medicines: ['Litiu carbonat 400 mg']);
        expect(triggers(f), {'lithium-toxicity-signs'});
        expect(top(f), Urgency.emergency);
      });
    }

    test('the lithium rule needs lithium, the fluid loss and a sign', () {
      expect(
        mentalHealthFindings(answers: const MentalHealthAnswers(vomitingOrDiarrhoea: true, confusion: true)),
        isEmpty,
      );
      expect(
        mentalHealthFindings(answers: const MentalHealthAnswers(confusion: true), medicines: ['lithium']),
        isEmpty,
      );
      expect(
        mentalHealthFindings(answers: const MentalHealthAnswers(vomitingOrDiarrhoea: true), medicines: ['lithium']),
        isEmpty,
      );
    });
  });

  group('level 2 (see a doctor soon)', () {
    test('thoughts of death without a plan', () {
      final f = mentalHealthFindings(answers: const MentalHealthAnswers(thoughtsOfDeath: true));
      expect(triggers(f), {'thoughts-of-death'});
      expect(top(f), Urgency.seeDoctorSoon);
    });

    test('self-harm mentioned', () {
      expect(top(mentalHealthFindings(answers: const MentalHealthAnswers(selfHarm: true))), Urgency.seeDoctorSoon);
    });

    test('PHQ-2 positive twice in a row', () {
      final twice = [
        ScreenResult(takenOn: day, positive: true),
        ScreenResult(takenOn: day.subtract(const Duration(days: 30)), positive: true),
      ];
      final f = mentalHealthFindings(phq2: twice);
      expect(triggers(f), containsAll(['phq2-positive-twice', 'phq2-positive']));
      expect(top(f), Urgency.seeDoctorSoon);
    });

    test('PHQ-2 positive twice but not in a row is level 1', () {
      final f = mentalHealthFindings(
        phq2: [
          ScreenResult(takenOn: day.subtract(const Duration(days: 60)), positive: true),
          ScreenResult(takenOn: day.subtract(const Duration(days: 30)), positive: false),
          ScreenResult(takenOn: day, positive: true),
        ],
      );
      expect(triggers(f), {'phq2-positive'});
      expect(top(f), Urgency.askDoctor);
    });

    test('an old positive pair followed by a negative screen no longer counts', () {
      final f = mentalHealthFindings(
        phq2: [
          ScreenResult(takenOn: day.subtract(const Duration(days: 200)), positive: true),
          ScreenResult(takenOn: day.subtract(const Duration(days: 100)), positive: true),
          ScreenResult(takenOn: day, positive: false),
        ],
      );
      expect(f, isEmpty);
      // So a cleared pause is not started again by the same old screens.
      expect(updatePause(null, f, day), isNull);
    });

    test('the two latest screens count whatever order they are given in', () {
      final f = mentalHealthFindings(
        phq2: [
          ScreenResult(takenOn: day, positive: true),
          ScreenResult(takenOn: day.subtract(const Duration(days: 100)), positive: false),
          ScreenResult(takenOn: day.subtract(const Duration(days: 30)), positive: true),
        ],
      );
      expect(triggers(f), containsAll(['phq2-positive-twice']));
    });

    test('antipsychotic and at least 7% gain within 3 months', () {
      final f = mentalHealthFindings(
        medicines: ['Olanzapină 10 mg'],
        weights: [WeightLog(day.subtract(const Duration(days: 80)), 70), WeightLog(day, 74.9)],
      );
      expect(triggers(f), {'antipsychotic-rapid-gain'});
      expect(top(f), Urgency.seeDoctorSoon);
      expect(f.single.messageKey, SafetyMessages.antipsychoticGainSeeSoon);
    });

    test('antipsychotic gain: under 7%, outside 3 months, or no antipsychotic gives nothing', () {
      final start = day.subtract(const Duration(days: 80));
      expect(
        mentalHealthFindings(medicines: ['quetiapine'], weights: [WeightLog(start, 70), WeightLog(day, 74.8)]),
        isEmpty,
      );
      expect(
        mentalHealthFindings(
          medicines: ['quetiapine'],
          weights: [WeightLog(day.subtract(const Duration(days: 92)), 70), WeightLog(day, 80)],
        ),
        isEmpty,
      );
      expect(
        mentalHealthFindings(medicines: ['sertraline'], weights: [WeightLog(start, 70), WeightLog(day, 80)]),
        isEmpty,
      );
      expect(mentalHealthFindings(weights: [WeightLog(start, 70), WeightLog(day, 80)]), isEmpty);
    });

    test('rapid gain looks back from the latest weigh-in, in any order', () {
      expect(rapidGain([WeightLog(day, 75), WeightLog(day.subtract(const Duration(days: 10)), 70)]), isTrue);
      expect(rapidGain([WeightLog(day, 70), WeightLog(day.subtract(const Duration(days: 10)), 75)]), isFalse);
      expect(rapidGain([WeightLog(day, 70)]), isFalse);
    });

    test('rapid gain compares with every weigh-in in the window, not only the first (verify round 4)', () {
      // A history longer than 3 months: the first weigh-in is outside the
      // window, the one 60 days back is the baseline.
      final f = mentalHealthFindings(
        medicines: ['olanzapine'],
        weights: [
          WeightLog(day.subtract(const Duration(days: 200)), 70),
          WeightLog(day.subtract(const Duration(days: 60)), 70),
          WeightLog(day, 75),
        ],
      );
      expect(triggers(f), {'antipsychotic-rapid-gain'});
      // A zero baseline (a slip of the thumb) is never a baseline.
      expect(rapidGain([WeightLog(day.subtract(const Duration(days: 10)), 0), WeightLog(day, 70)]), isFalse);
    });

    test('signs of a high, for everyone, whatever is reported', () {
      for (final answers in [
        const MentalHealthAnswers(littleSleepForDays: true, lotsOfEnergy: true),
        const MentalHealthAnswers(littleSleepForDays: true, racingThoughts: true),
      ]) {
        final f = mentalHealthFindings(answers: answers);
        expect(triggers(f), {'signs-of-a-high'});
        expect(top(f), Urgency.seeDoctorSoon);
      }
      expect(mentalHealthFindings(answers: const MentalHealthAnswers(littleSleepForDays: true)), isEmpty);
      expect(
        mentalHealthFindings(answers: const MentalHealthAnswers(lotsOfEnergy: true, racingThoughts: true)),
        isEmpty,
      );
    });
  });

  group('level 1 (talk to your GP)', () {
    test('PHQ-2 or GAD-2 positive once', () {
      expect(triggers(mentalHealthFindings(phq2: [ScreenResult(takenOn: day, positive: true)])), {'phq2-positive'});
      expect(triggers(mentalHealthFindings(gad2: [ScreenResult(takenOn: day, positive: true)])), {'gad2-positive'});
      expect(top(mentalHealthFindings(gad2: [ScreenResult(takenOn: day, positive: true)])), Urgency.askDoctor);
    });

    test('only the latest screen counts for level 1', () {
      final f = mentalHealthFindings(
        gad2: [
          ScreenResult(takenOn: day, positive: false),
          ScreenResult(takenOn: day.subtract(const Duration(days: 30)), positive: true),
        ],
      );
      expect(f, isEmpty);
    });

    test('"I have felt low for weeks"', () {
      final f = mentalHealthFindings(answers: const MentalHealthAnswers(feltLowForWeeks: true));
      expect(triggers(f), {'low-for-weeks'});
      expect(top(f), Urgency.askDoctor);
    });

    test('appetite or weight changed on a psychiatric medicine', () {
      const answers = MentalHealthAnswers(appetiteOrWeightChanged: true);
      for (final medicine in ['mirtazapine', 'Lithium', 'aripiprazol', 'Sertralină']) {
        expect(triggers(mentalHealthFindings(answers: answers, medicines: [medicine])), {
          'appetite-changed-on-psychiatric-medicine',
        }, reason: medicine);
      }
      expect(mentalHealthFindings(answers: answers, medicines: ['metformin']), isEmpty);
      expect(mentalHealthFindings(answers: answers), isEmpty);
    });
  });

  test('the most urgent wins when several apply', () {
    final f = mentalHealthFindings(
      answers: const MentalHealthAnswers(feltLowForWeeks: true, thoughtsOfDeath: true, planOrIntentNow: true),
      phq2: [ScreenResult(takenOn: day, positive: true)],
    );
    expect(f.length, 4);
    expect(mostUrgent(f)!.trigger, 'plan-or-intent-now');
    final noPlan = mentalHealthFindings(answers: const MentalHealthAnswers(feltLowForWeeks: true, selfHarm: true));
    expect(mostUrgent(noPlan)!.level, Urgency.seeDoctorSoon);
  });
}

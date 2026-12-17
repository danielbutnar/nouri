import 'package:engine/engine.dart';
import 'package:test/test.dart';

final day0 = DateTime.utc(2026, 12, 17);
DateTime day(int n) => day0.add(Duration(days: n));

void main() {
  test('each structured tap is level 2, see a doctor soon, under memory-red-flags', () {
    final cases = {
      const MemoryAnswers(coughOrChokeWhenEating: true): SafetyMessages.swallowingSeeSoon,
      const MemoryAnswers(foodSticksOrPainSwallowing: true): SafetyMessages.swallowingSeeSoon,
      const MemoryAnswers(newOrWorseConfusion: true): SafetyMessages.confusionSeeSoon,
      const MemoryAnswers(forgetsMeals: true, lostWeightWithoutTrying: true):
          SafetyMessages.forgettingMealsWeightLossSeeSoon,
    };
    for (final MapEntry(key: answers, value: message) in cases.entries) {
      final f = memoryFindings(answers: answers);
      expect(f, hasLength(1));
      expect(f.single.level, Urgency.seeDoctorSoon);
      expect(f.single.ruleId, SafetyRuleIds.memoryRedFlags);
      expect(f.single.messageKey, message);
    }
  });

  test('forgetting meals alone is not a finding; with logged loss over GLIM it is', () {
    expect(memoryFindings(answers: const MemoryAnswers(forgetsMeals: true)), isEmpty);
    final losing = [WeightLog(day(-60), 70), WeightLog(day0, 66)];
    expect(memoryFindings(answers: const MemoryAnswers(forgetsMeals: true), weights: losing), hasLength(1));
    // The same loss without the tap is not this rule's finding.
    expect(memoryFindings(weights: losing), isEmpty);
  });

  test('never from silence: no taps, missing logs or gaps give nothing', () {
    expect(memoryFindings(), isEmpty);
    expect(memoryFindings(weights: const []), isEmpty);
    // A single weigh-in, and a long gap with steady weight.
    expect(memoryFindings(answers: const MemoryAnswers(forgetsMeals: true), weights: [WeightLog(day0, 60)]), isEmpty);
    expect(
      memoryFindings(
        answers: const MemoryAnswers(forgetsMeals: true),
        weights: [WeightLog(day(-300), 60), WeightLog(day0, 60)],
      ),
      isEmpty,
    );
  });

  test('GLIM thresholds: more than 5% within 6 months, more than 10% beyond', () {
    expect(unintendedLossOverGlim([WeightLog(day(-100), 100), WeightLog(day0, 95)]), isFalse);
    expect(unintendedLossOverGlim([WeightLog(day(-100), 100), WeightLog(day0, 94.9)]), isTrue);
    expect(unintendedLossOverGlim([WeightLog(day(-300), 100), WeightLog(day0, 91)]), isFalse);
    expect(unintendedLossOverGlim([WeightLog(day(-300), 100), WeightLog(day0, 89.9)]), isTrue);
    expect(unintendedLossOverGlim([WeightLog(day0, 89), WeightLog(day(-10), 100)]), isTrue, reason: 'any order');
    expect(unintendedLossOverGlim([WeightLog(day(-10), 90), WeightLog(day0, 100)]), isFalse, reason: 'a gain');
  });

  test('a memory finding carries no condition name and needs no condition', () {
    final f = memoryFindings(answers: const MemoryAnswers(newOrWorseConfusion: true)).single;
    final pause = SafetyPause(since: day0, trigger: f.trigger);
    final stored = pause.toJson().toString().toLowerCase();
    for (final word in ['memory', 'dementia', 'condition', 'cognitive']) {
      expect(stored, isNot(contains(word)));
      expect(f.trigger, isNot(contains(word)));
    }
    // The rule takes only taps and weights: a withdrawn profile changes nothing.
    expect(memoryFindings(answers: const MemoryAnswers(newOrWorseConfusion: true)), hasLength(1));
  });
}

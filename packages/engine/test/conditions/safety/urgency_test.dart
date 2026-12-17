import 'package:engine/engine.dart';
import 'package:test/test.dart';

SafetyFinding finding(Urgency level, String trigger) => SafetyFinding(
  level: level,
  ruleId: SafetyRuleIds.mentalHealth,
  trigger: trigger,
  messageKey: SafetyMessages.call112,
  evidence: const [],
);

void main() {
  test('the four levels of 0003 part 2, in order', () {
    expect(Urgency.values, [Urgency.nutrition, Urgency.askDoctor, Urgency.seeDoctorSoon, Urgency.emergency]);
  });

  test('the most urgent finding wins and is the only one shown', () {
    expect(mostUrgent(const []), isNull);
    final one = finding(Urgency.askDoctor, 'a');
    final two = finding(Urgency.seeDoctorSoon, 'b');
    final three = finding(Urgency.emergency, 'c');
    expect(mostUrgent([one, three, two]), same(three));
    expect(mostUrgent([one, two]), same(two));
    // On a tie, the first one given.
    final twoAgain = finding(Urgency.seeDoctorSoon, 'd');
    expect(mostUrgent([two, twoAgain]), same(two));
  });

  test('the rule ids readiness depends on are fixed strings', () {
    expect(SafetyRuleIds.all, [
      'mental-health-red-flags',
      'alcohol-red-flags',
      'check-in-4.4',
      'binge-eating-screen',
      'ed-gate-reported-bed',
      'helplines-phoned',
      'quit-smoking-antipsychotic-note',
      'alcohol-glucose-lowering-medicine',
      'lithium-diet-plans',
      'possible-causes-hold-guard',
      'memory-red-flags',
      'medicine-weight',
      'mecfs-dietitian-note',
      'sleep-window-quiet',
      'arfid-widening-guard',
    ]);
  });

  test('every message key has English and Romanian copy, and no number but 112', () {
    for (final key in [
      SafetyMessages.call112,
      SafetyMessages.mentalHealthSeeSoon,
      SafetyMessages.highSeeSoon,
      SafetyMessages.antipsychoticGainSeeSoon,
      SafetyMessages.moodAskGp,
      SafetyMessages.medicineAppetiteAskGp,
      SafetyMessages.alcoholSeeSoon,
      SafetyMessages.alcoholStoppingSuddenly,
      SafetyMessages.alcoholAskGp,
      SafetyMessages.bypassDrinksAskTeam,
      SafetyMessages.quitSmokingTellPrescriber,
      SafetyMessages.areYouSafe,
      SafetyMessages.eatingGp,
    ]) {
      final copy = safetyCopy[key];
      expect(copy, isNotNull, reason: key);
      expect(copy!.en, isNotEmpty);
      expect(copy.ro, isNotEmpty);
      for (final text in [copy.en, copy.ro]) {
        final numbers = RegExp(r'\d+').allMatches(text).map((m) => m[0]).toSet();
        expect(numbers.difference({'112'}), isEmpty, reason: text);
      }
    }
    expect(
      safetyCopy[SafetyMessages.alcoholStoppingSuddenly]!.en,
      'Stopping suddenly after heavy daily drinking can be dangerous. A doctor can help you do it safely.',
    );
  });
}

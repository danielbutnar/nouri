import 'package:engine/engine.dart';
import 'package:engine/src/conditions/safety/free_text.dart';
import 'package:test/test.dart';

final day = DateTime.utc(2026, 12, 16);

SafetyFinding f(Urgency level, String ruleId) =>
    SafetyFinding(level: level, ruleId: ruleId, trigger: 't-${level.name}', messageKey: '', evidence: const []);

void main() {
  test('a level-2 or level-3 mental-health finding starts the pause', () {
    for (final level in [Urgency.seeDoctorSoon, Urgency.emergency]) {
      final pause = updatePause(null, [f(level, SafetyRuleIds.mentalHealth)], day);
      expect(pause, isNotNull);
      expect(pause!.since, day);
      expect(remindersAllowed(pause, day), isFalse);
      expect(goalsAllowed(pause, day), isFalse);
      expect(winBackAllowed(pause, day), isFalse);
    }
  });

  test('level 1, alcohol findings and no findings do not pause', () {
    expect(updatePause(null, [f(Urgency.askDoctor, SafetyRuleIds.mentalHealth)], day), isNull);
    expect(updatePause(null, [f(Urgency.seeDoctorSoon, SafetyRuleIds.alcohol)], day), isNull);
    expect(updatePause(null, const [], day), isNull);
    expect(remindersAllowed(null, day), isTrue);
    expect(goalsAllowed(null, day), isTrue);
    expect(winBackAllowed(null, day), isTrue);
  });

  test('silence is not a signal: a pause never ends by itself', () {
    final pause = updatePause(null, [f(Urgency.seeDoctorSoon, SafetyRuleIds.mentalHealth)], day)!;
    final later = day.add(const Duration(days: 400));
    expect(updatePause(pause, const [], later), same(pause));
    expect(remindersAllowed(pause, later), isFalse);
  });

  test('a new finding keeps the pause as it was', () {
    final pause = updatePause(null, [f(Urgency.seeDoctorSoon, SafetyRuleIds.mentalHealth)], day)!;
    final again = updatePause(pause, [
      f(Urgency.emergency, SafetyRuleIds.mentalHealth),
    ], day.add(const Duration(days: 3)));
    expect(again, same(pause));
  });

  test('the support question comes once, after 7 days', () {
    final pause = SafetyPause(since: day, trigger: 'x');
    expect(supportQuestionDue(pause, day.add(const Duration(days: 6))), isFalse);
    expect(supportQuestionDue(pause, day.add(const Duration(days: 7))), isTrue);
    final asked = pause.askedOn(day.add(const Duration(days: 7)));
    expect(supportQuestionDue(asked, day.add(const Duration(days: 30))), isFalse);
    expect(supportQuestionDue(null, day), isFalse);
    // Asking does not end the pause: only the person clears it.
    expect(remindersAllowed(asked, day.add(const Duration(days: 30))), isFalse);
  });

  test('after the person clears it, a new finding starts a new pause', () {
    final later = day.add(const Duration(days: 20));
    final pause = updatePause(null, [f(Urgency.seeDoctorSoon, SafetyRuleIds.mentalHealth)], later);
    expect(pause!.since, later);
  });

  test('free-text and follow-up findings pause too', () {
    expect(updatePause(null, scanFreeText('I wish I was dead').findings, day), isNotNull);
    expect(updatePause(null, [safeNowFinding(SafeNowAnswer.safe)], day), isNotNull);
    expect(updatePause(null, scanFreeText('I need a drink in the morning').findings, day), isNull);
  });

  test('JSON round trip', () {
    final pause = SafetyPause(since: day, trigger: 'thoughts-of-death').askedOn(day.add(const Duration(days: 8)));
    expect(SafetyPause.fromJson(pause.toJson()), pause);
    final plain = SafetyPause(since: day, trigger: 'x');
    expect(SafetyPause.fromJson(plain.toJson()), plain);
  });
}

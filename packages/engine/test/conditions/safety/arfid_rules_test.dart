import 'package:engine/engine.dart';
import 'package:test/test.dart';

WideningDecision guard({
  bool wants = true,
  bool edGate = false,
  double? bmi = 21,
  bool under18 = false,
  bool falling = false,
  bool checkInOpen = false,
  bool screened = true,
}) => wideningGuard(
  wantsWidening: wants,
  edGate: edGate,
  adultBmi: bmi,
  under18: under18,
  weightOrIntakeFalling: falling,
  checkInOpen: checkInOpen,
  eatingQuestionsAnswered: screened,
);

void main() {
  test('allowed only when nothing points to risk', () {
    final ok = guard();
    expect(ok.allowed, isTrue);
    expect(ok.checkInFirst, isFalse);
    expect(ok.finding, isNull);
  });

  test('each input on its own keeps widening off and points to a clinician', () {
    final cases = <String, WideningDecision>{
      'eating-disorder-gate': guard(edGate: true),
      'not-screened': guard(screened: false),
      'under-18': guard(under18: true),
      'body-size-unknown': guard(bmi: null),
      'low-bmi': guard(bmi: 18.4),
      'falling': guard(falling: true),
      'check-in-open': guard(checkInOpen: true),
    };
    for (final MapEntry(key: trigger, value: d) in cases.entries) {
      expect(d.allowed, isFalse, reason: trigger);
      expect(d.finding, isNotNull, reason: trigger);
      expect(d.finding!.trigger, trigger);
      expect(d.finding!.level, Urgency.askDoctor);
      expect(d.finding!.ruleId, SafetyRuleIds.arfidWideningGuard);
      expect(d.finding!.messageKey, SafetyMessages.wideningClinician);
    }
    expect(guard(bmi: 18.5).allowed, isTrue);
  });

  test('falling weight or intake, or an open check-in: the check-in comes first', () {
    expect(guard(falling: true).checkInFirst, isTrue);
    expect(guard(checkInOpen: true).checkInFirst, isTrue);
    expect(guard(edGate: true).checkInFirst, isFalse);
  });

  test('under 18 keeps widening off whatever the BMI', () {
    for (final bmi in [null, 16.0, 22.0, 30.0]) {
      expect(guard(under18: true, bmi: bmi).allowed, isFalse);
    }
  });

  test('no finding when the person did not ask for widening', () {
    final d = guard(wants: false, edGate: true);
    expect(d.allowed, isFalse);
    expect(d.finding, isNull);
  });

  test('every combination: allowed exactly when all inputs are clear', () {
    for (var bits = 0; bits < 64; bits++) {
      bool b(int i) => bits & (1 << i) != 0;
      final allowed = wideningAllowed(
        edGate: b(0),
        adultBmi: b(1) ? 17.0 : 22.0,
        under18: b(2),
        weightOrIntakeFalling: b(3),
        checkInOpen: b(4),
        eatingQuestionsAnswered: !b(5),
      );
      expect(allowed, bits == 0, reason: '$bits');
    }
  });

  test('agrees with the resolver: what the resolver keeps off, the guard keeps off', () {
    final today = DateTime.utc(2026, 12, 17);
    final child = SafetyGates.of(Profile(birthDate: DateTime.utc(2010, 1, 1), heightCm: 160, weightKg: 50), today);
    expect(wideningKeptOff(child), isTrue);
    expect(guard(under18: true).allowed, isFalse);
  });
}

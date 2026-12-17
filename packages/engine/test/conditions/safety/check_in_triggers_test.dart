import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  test('nothing said, nothing opens', () {
    final d = checkInTriggers(const CheckInInputs());
    expect(d.opens, isFalse);
    expect(d.scoffRescreen, isFalse);
    expect(d.ruleId, SafetyRuleIds.checkIn);
  });

  for (final (trigger, inputs) in [
    (CheckInTrigger.stimulantNotAsPrescribed, const CheckInInputs(stimulantNotAsPrescribed: true)),
    (CheckInTrigger.stimulantForAppetiteOrWeight, const CheckInInputs(stimulantForAppetiteOrWeight: true)),
    (CheckInTrigger.skipFoodForDrinks, const CheckInInputs(skipFoodForDrinks: true)),
    (CheckInTrigger.skipMealBeforeDrinking, const CheckInInputs(skipMealBeforeDrinking: true)),
    (
      CheckInTrigger.narrowingRangeWithFalling,
      const CheckInInputs(narrowingFoodRange: true, intakeOrWeightFalling: true),
    ),
    (
      CheckInTrigger.restrictsWithFalling,
      const CheckInInputs(restrictsForOtherReasons: true, intakeOrWeightFalling: true),
    ),
    (CheckInTrigger.existingAlert, const CheckInInputs(existingAlert: true)),
  ]) {
    test('${trigger.name} opens the check-in with a SCOFF re-screen, first', () {
      final d = checkInTriggers(inputs);
      expect(d.triggers, {trigger});
      expect(d.opens, isTrue);
      expect(d.scoffRescreen, isTrue);
      expect(d.firstBeforeOtherAdvice, isTrue);
    });
  }

  test('a narrowing range or the ARFID answer alone does not open it', () {
    expect(checkInTriggers(const CheckInInputs(narrowingFoodRange: true)).opens, isFalse);
    expect(checkInTriggers(const CheckInInputs(restrictsForOtherReasons: true)).opens, isFalse);
    expect(checkInTriggers(const CheckInInputs(intakeOrWeightFalling: true)).opens, isFalse);
  });

  test('labels never mask a trigger (0003 part 2.3)', () {
    for (final label in MaskingLabel.values) {
      for (final inputs in [
        CheckInInputs(existingAlert: true, labels: {label}),
        CheckInInputs(stimulantForAppetiteOrWeight: true, labels: {label}),
        CheckInInputs(skipMealBeforeDrinking: true, labels: {label}),
        CheckInInputs(narrowingFoodRange: true, intakeOrWeightFalling: true, labels: {label}),
      ]) {
        expect(checkInTriggers(inputs).opens, isTrue, reason: label.name);
      }
    }
    expect(checkInTriggers(const CheckInInputs(labels: {...MaskingLabel.values})).opens, isFalse);
  });
}

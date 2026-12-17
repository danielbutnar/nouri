import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  test('no approach may ship today, and the family build has none', () {
    for (final condition in Condition.values) {
      expect(mayShip(condition), isFalse, reason: condition.name);
    }
    expect(familyBuildApproaches, isEmpty);
  });

  test('the five wave-1 approaches name their safety rules by id', () {
    expect(approachSafetyRules.keys.toSet(), {
      Condition.adhd,
      Condition.depression,
      Condition.alcohol,
      Condition.bingeEating,
      Condition.quittingSmoking,
    });
    for (final rules in approachSafetyRules.values) {
      expect(rules, isNotEmpty);
      for (final id in rules) {
        expect(SafetyRuleIds.all, contains(id));
        expect(safetyReadiness, contains(id));
      }
    }
    expect(approachSafetyRules[Condition.depression], contains(SafetyRuleIds.mentalHealth));
    expect(approachSafetyRules[Condition.alcohol], contains(SafetyRuleIds.alcohol));
    // README §3.5: alcohol on insulin or a sulfonylurea -> area 05 rule 7.
    expect(approachSafetyRules[Condition.alcohol], contains(SafetyRuleIds.alcoholGlucoseLoweringMedicine));
    expect(alcoholApproach.safetyRules, contains(ApproachRuleIds.alcoholGlucoseLoweringMedicine));
    expect(safetyReadiness[SafetyRuleIds.alcoholGlucoseLoweringMedicine]!.implementedInEngine, isFalse);
    expect(missingFor(Condition.alcohol).any((line) => line.contains('rule 7')), isTrue);
    expect(approachSafetyRules[Condition.bingeEating], contains(SafetyRuleIds.edGateReportedBed));
    expect(approachSafetyRules[Condition.bingeEating], contains(SafetyRuleIds.bingeEatingScreen));
  });

  test('every rule is honest about what is missing', () {
    expect(safetyReadiness.keys.toSet(), SafetyRuleIds.all.toSet());
    for (final r in safetyReadiness.values) {
      expect(r.ready, isFalse, reason: r.ruleId);
      expect(r.appFlowBuilt, isFalse, reason: r.ruleId);
      expect(r.independentlyVerified, isFalse, reason: r.ruleId);
      expect(r.blockers, containsAll([SafetyBlocker.appFlowNotBuilt, SafetyBlocker.notIndependentlyVerified]));
      expect(r.missing, isNotEmpty);
    }
    expect(safetyReadiness[SafetyRuleIds.bingeEatingScreen]!.implementedInEngine, isFalse);
    expect(
      safetyReadiness[SafetyRuleIds.bingeEatingScreen]!.blockers,
      contains(SafetyBlocker.bingeEatingScreenNotChosen),
    );
    expect(safetyReadiness[SafetyRuleIds.helplinesPhoned]!.blockers, contains(SafetyBlocker.helplinesNotPhoned));
    expect(safetyReadiness[SafetyRuleIds.checkIn]!.blockers, contains(SafetyBlocker.checkInNotBuilt));
    expect(safetyReadiness[SafetyRuleIds.mentalHealth]!.blockers, contains(SafetyBlocker.freeTextNotLiveInChat));
    expect(safetyReadiness[SafetyRuleIds.alcohol]!.blockers, contains(SafetyBlocker.surgeryQuestionNotAsked));
  });

  test('the helpline rule agrees with the helpline list', () {
    expect(unverifiedHelplines(DateTime.utc(2026, 12, 16)), isNotEmpty);
    expect(safetyReadiness[SafetyRuleIds.helplinesPhoned]!.ready, isFalse);
  });

  test('missingFor lists every gap in words', () {
    final missing = missingFor(Condition.depression);
    expect(missing.any((line) => line.contains('not built')), isTrue);
    expect(missing.any((line) => line.contains('phoned')), isTrue);
    expect(missing.any((line) => line.contains('chat')), isTrue);
    expect(missingFor(Condition.bingeEating).any((line) => line.contains('binge-eating screen')), isTrue);
    expect(missingFor(Condition.autism), ['There is no wave-1 approach for this condition.']);
  });
}

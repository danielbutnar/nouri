import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  test('no approach may ship today, and the family build has none', () {
    for (final condition in Condition.values) {
      expect(mayShip(condition), isFalse, reason: condition.name);
    }
    expect(familyBuildApproaches, isEmpty);
  });

  test('the eleven approaches (waves 1 and 2) name their safety rules by id', () {
    expect(approachSafetyRules.keys.toSet(), {
      Condition.adhd,
      Condition.depression,
      Condition.alcohol,
      Condition.bingeEating,
      Condition.quittingSmoking,
      Condition.anxiety,
      Condition.bipolarDisorder,
      Condition.autism,
      Condition.insomnia,
      Condition.memoryProblems,
      Condition.chronicPainOrMeCfs,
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
      contains(SafetyBlocker.bingeEatingScreenPending),
    );
    // Verified from official sources (2026-12-17): no rule is blocked on a
    // helpline any more; the app and independent checks still are.
    for (final r in safetyReadiness.values) {
      expect(r.blockers, isNot(contains(SafetyBlocker.helplinesNotVerified)), reason: r.ruleId);
    }
    expect(safetyReadiness[SafetyRuleIds.checkIn]!.blockers, contains(SafetyBlocker.checkInNotBuilt));
    expect(safetyReadiness[SafetyRuleIds.mentalHealth]!.blockers, contains(SafetyBlocker.typedChatNotReleased));
    // Audit BPS-14: the free-text rule points at phase 4's typedChatReleased
    // gate, by name, and stays not ready while it is closed.
    for (final id in [SafetyRuleIds.mentalHealth, SafetyRuleIds.alcohol]) {
      final r = safetyReadiness[id]!;
      expect(r.blockers, contains(SafetyBlocker.typedChatNotReleased), reason: id);
      expect(r.missing.where((l) => l.contains('typedChatReleased')), isNotEmpty, reason: id);
      expect(r.ready, isFalse, reason: id);
    }
    expect(safetyReadiness[SafetyRuleIds.alcohol]!.blockers, contains(SafetyBlocker.surgeryQuestionNotAsked));
  });

  test('the helpline rule agrees with the helpline list', () {
    final today = DateTime.utc(2026, 12, 17);
    expect(withdrawnHelplines(today), isEmpty);
    final rule = safetyReadiness[SafetyRuleIds.helplinesPhoned]!;
    expect(rule.blockers, {SafetyBlocker.appFlowNotBuilt, SafetyBlocker.notIndependentlyVerified});
    expect(rule.ready, isFalse);
    expect(rule.missing.first, contains('verified from official online sources'));
    expect(rule.missing.first, contains('2027-12-17'));
    expect(rule.missing.any((l) => l.contains('phoned')), isFalse);
    // Crisis and quit smoking have a line; the others stay 112-only.
    final purposes = {for (final l in shippableHelplines(today)) l.purpose};
    expect(purposes, {HelplinePurpose.emergency, HelplinePurpose.crisis, HelplinePurpose.quitSmoking});
  });

  test('missingFor lists every gap in words', () {
    final missing = missingFor(Condition.depression);
    expect(missing.any((line) => line.contains('not built')), isTrue);
    expect(missing.any((line) => line.contains('verified from official online sources')), isTrue);
    expect(missing.any((line) => line.contains('chat')), isTrue);
    expect(missingFor(Condition.bingeEating).any((line) => line.contains('binge-eating screen')), isTrue);
    expect(missingFor(Condition.diabetes), ['There is no approach for this condition.']);
    expect(mayShip(Condition.diabetes), isFalse);
  });

  group('wave 2', () {
    const wave2Rules = [
      SafetyRuleIds.lithiumDietPlans,
      SafetyRuleIds.possibleCausesHoldGuard,
      SafetyRuleIds.memoryRedFlags,
      SafetyRuleIds.medicineWeight,
      SafetyRuleIds.mecfsDietitianNote,
      SafetyRuleIds.sleepWindowQuiet,
      SafetyRuleIds.arfidWideningGuard,
    ];

    test('each new rule is in the engine and nowhere near ready', () {
      for (final id in wave2Rules) {
        final r = safetyReadiness[id]!;
        expect(r.implementedInEngine, isTrue, reason: id);
        expect(r.appFlowBuilt, isFalse, reason: id);
        expect(r.independentlyVerified, isFalse, reason: id);
        expect(r.ready, isFalse, reason: id);
        expect(r.blockers, containsAll([SafetyBlocker.appFlowNotBuilt, SafetyBlocker.notIndependentlyVerified]));
      }
    });

    test('the named blockers are present', () {
      expect(safetyReadiness[SafetyRuleIds.lithiumDietPlans]!.blockers, contains(SafetyBlocker.sourceNotOpened));
      expect(
        safetyReadiness[SafetyRuleIds.lithiumDietPlans]!.missing,
        containsAll([
          'The lithium label (area 06 A15) has not been opened; the salt and fluid rule rests on search extracts.',
          'Medicine names are an interim list until the 0007 medicine list exists.',
        ]),
      );
      expect(
        safetyReadiness[SafetyRuleIds.possibleCausesHoldGuard]!.blockers,
        contains(SafetyBlocker.suggestionsPathNotBuilt),
      );
      expect(
        safetyReadiness[SafetyRuleIds.possibleCausesHoldGuard]!.missing,
        contains('The 0003 part 1 possible-causes path is not built, so nothing reads the hold.'),
      );
      expect(
        safetyReadiness[SafetyRuleIds.medicineWeight]!.missing,
        containsAll([
          'Medicine names are an interim list until the 0007 medicine list exists.',
          'The breathlessness-with-swelling level is not confirmed in review.',
        ]),
      );
      for (final id in [
        SafetyRuleIds.sleepWindowQuiet,
        SafetyRuleIds.memoryRedFlags,
        SafetyRuleIds.mecfsDietitianNote,
        SafetyRuleIds.arfidWideningGuard,
      ]) {
        expect(safetyReadiness[id]!.blockers, {SafetyBlocker.appFlowNotBuilt, SafetyBlocker.notIndependentlyVerified});
      }
    });

    test('each wave-2 condition maps to exactly the spec\'s rules', () {
      expect(approachSafetyRules[Condition.anxiety], [
        'mental-health-red-flags',
        'helplines-phoned',
        'possible-causes-hold-guard',
      ]);
      expect(approachSafetyRules[Condition.bipolarDisorder], [
        'mental-health-red-flags',
        'helplines-phoned',
        'binge-eating-screen',
        'lithium-diet-plans',
      ]);
      expect(approachSafetyRules[Condition.autism], ['check-in-4.4', 'arfid-widening-guard']);
      expect(approachSafetyRules[Condition.insomnia], ['sleep-window-quiet']);
      expect(approachSafetyRules[Condition.memoryProblems], ['memory-red-flags', 'check-in-4.4']);
      expect(approachSafetyRules[Condition.chronicPainOrMeCfs], [
        'medicine-weight',
        'mecfs-dietitian-note',
        'check-in-4.4',
      ]);
    });

    test('none of the eleven may ship, none is in the family build, and adding one fails this test', () {
      for (final condition in approachSafetyRules.keys) {
        expect(mayShip(condition), isFalse, reason: condition.name);
        expect(missingFor(condition), isNotEmpty);
      }
      expect(familyBuildApproaches, <Condition>{});
      expect(missingFor(Condition.insomnia).any((line) => line.startsWith('sleep-window-quiet: ')), isTrue);
    });
  });
}

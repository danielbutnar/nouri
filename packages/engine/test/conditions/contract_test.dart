// The cross-slice contract of phase 6b (docs/phases/phase-6b-conditions-design.md
// "Slices"): the approaches (slice B) and the safety rules and readiness
// (slice C) name the same rules by the same strings, readiness covers every
// approach, the family build has none, and the exhaustive test runs over
// every approach in the registry.
import 'package:engine/engine.dart';
import 'package:test/test.dart';

import 'exhaustive_test.dart' show eleven;

void main() {
  final approachConditions = [for (final a in allApproaches) a.condition];

  test('the registry has eleven approaches, one per condition, no repeats', () {
    expect(allApproaches, hasLength(11));
    expect(approachConditions.toSet(), hasLength(11));
  });

  test('rule ids: the approaches\' list equals SafetyRuleIds.all, no repeats', () {
    expect(safetyRuleIds.toSet(), hasLength(safetyRuleIds.length));
    expect(SafetyRuleIds.all.toSet(), hasLength(SafetyRuleIds.all.length));
    expect(safetyRuleIds.toSet(), SafetyRuleIds.all.toSet());
    expect(safetyReadiness.keys.toSet(), SafetyRuleIds.all.toSet());
  });

  test('each approach names exactly the readiness rules for its condition, without repeats', () {
    for (final a in allApproaches) {
      final rules = approachSafetyRules[a.condition];
      expect(rules, isNotNull, reason: a.condition.name);
      expect(a.safetyRules, isNotEmpty, reason: a.condition.name);
      expect(a.safetyRules.toSet(), hasLength(a.safetyRules.length), reason: '${a.condition.name}: repeated rule');
      expect(rules!.toSet(), hasLength(rules.length), reason: '${a.condition.name}: repeated readiness rule');
      expect(rules.toSet(), a.safetyRules.toSet(), reason: a.condition.name);
      for (final id in a.safetyRules) {
        expect(SafetyRuleIds.all, contains(id), reason: '${a.condition.name}: $id');
      }
    }
  });

  test('readiness covers all eleven conditions and only those; each says what is missing', () {
    expect(approachSafetyRules.keys.toSet(), approachConditions.toSet());
    for (final c in approachConditions) {
      final missing = missingFor(c);
      expect(missing, isNotEmpty, reason: c.name);
      expect(missing.any((l) => l.contains('Unknown safety rule')), isFalse, reason: c.name);
      expect(missing.any((l) => l.contains('no approach')), isFalse, reason: c.name);
      expect(mayShip(c), isFalse, reason: c.name);
    }
    for (final c in Condition.values.where((c) => !approachConditions.contains(c))) {
      expect(approachFor(c), isNull, reason: c.name);
      expect(approachSafetyRules.containsKey(c), isFalse, reason: c.name);
      expect(mayShip(c), isFalse, reason: c.name);
    }
  });

  test('every approach is off in the family build', () {
    expect(familyBuildApproaches, isEmpty);
  });

  test('the exhaustive test runs over every approach in the registry', () {
    expect(eleven.toSet(), approachConditions.toSet());
    expect(eleven, hasLength(allApproaches.length));
  });
}

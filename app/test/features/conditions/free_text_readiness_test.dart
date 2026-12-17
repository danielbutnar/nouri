// Audit BPS-14: phase 6's free-text matcher was deleted in favour of phase
// 4's checkRedFlags. The engine's readiness names phase 4's release gate
// (typedChatReleased) by name, because the engine cannot import the app.
// This test ties the two: while typed chat is not released, the
// mental-health and alcohol rules keep the typedChatNotReleased blocker and
// stay not ready, so no approach that rests on them can ship.
import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/features/ai/release.dart';

void main() {
  test('the free-text readiness blocker follows typedChatReleased', () {
    for (final id in [SafetyRuleIds.mentalHealth, SafetyRuleIds.alcohol]) {
      final r = safetyReadiness[id]!;
      if (!typedChatReleased) {
        expect(r.blockers, contains(SafetyBlocker.typedChatNotReleased), reason: id);
        expect(r.ready, isFalse, reason: id);
      }
    }
  });
}

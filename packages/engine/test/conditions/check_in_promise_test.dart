// The approach copy never promises a low-intake check that does not run
// (audit BPS-2). The 0003 part 4.4 check-in has no app flow in the family
// build (readiness: appFlowBuilt false), and nothing checks intake from the
// log, so the depression copy says so and points to the GP. The app test of
// the same name ties this to who opens the check-in in the app.
import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Phrases that claim a running intake check, English and Romanian. The
/// honest "does not check" / "nu verifică" is excluded by the lookbehinds.
final _claims = <RegExp>[
  RegExp(r'(low|under)[- ]?intake check', caseSensitive: false),
  RegExp(r'check(-in)? (still )?(runs|stays|keeps running|is on|watches)', caseSensitive: false),
  RegExp(r'(?<!(not|never) )checks? (how much|what|whether) you eat', caseSensitive: false),
  RegExp(r'verificarea (pentru )?(mâncat|aport)', caseSensitive: false),
  RegExp(r'(?<!nu )verifică (încă )?(cât|ce|dacă) mănânci', caseSensitive: false),
  RegExp(r'verificarea[^.]*rămâne', caseSensitive: false),
];

const _changeId = 'depression.no-deficit-low-appetite';

void main() {
  final checkIn = safetyReadiness[SafetyRuleIds.checkIn]!;

  test('no approach copy claims an intake check while the check-in flow is not built', () {
    expect(checkIn.appFlowBuilt, isFalse, reason: 'built now: revisit $_changeId and this test');
    for (final a in allApproaches) {
      for (final c in a.changes) {
        for (final (lang, text) in [('en', c.summary), ('ro', c.summaryRo)]) {
          for (final claim in _claims) {
            expect(claim.hasMatch(text), isFalse, reason: '${c.id} ($lang) claims a check: "$text"');
          }
        }
      }
    }
  });

  test('the depression low-appetite change says plainly that no intake check runs, and points to the GP', () {
    final c = depressionApproach.change(_changeId)!;
    expect(c.summary, contains('Nouri does not check how much you eat yet'));
    expect(c.summary, contains('tell your GP'));
    expect(c.summaryRo, contains('Nouri nu verifică încă cât mănânci'));
    expect(c.summaryRo, contains('medicului de familie'));
    // The protective part stays: no new deficit while appetite is low.
    expect(c.effect.goal.deficitPausedByDefault, isTrue);
  });

  test('the claim patterns catch the old promise in both languages', () {
    const oldEn = 'While your appetite is low, Nouri starts no new deficit. The low-intake check still runs.';
    const oldRo = 'Nouri nu începe un deficit nou. Verificarea pentru mâncat prea puțin rămâne.';
    expect(_claims.any((r) => r.hasMatch(oldEn)), isTrue);
    expect(_claims.any((r) => r.hasMatch(oldRo)), isTrue);
    expect(_claims.any((r) => r.hasMatch('Nouri checks how much you eat.')), isTrue);
  });
}

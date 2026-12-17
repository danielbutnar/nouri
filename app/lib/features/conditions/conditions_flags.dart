// Which condition approaches this build switches on (decision 0015
// decision 6; docs/phases/phase-6-conditions-design.md, slice C).
//
// No approach ships before the safety rules it depends on (0003 part 2.3;
// engine conditions/safety/readiness.dart). So every approach is behind a
// compile-time flag, and the family build (the GitHub Pages build,
// .github/workflows/pages.yml) defines none: nothing condition-related
// shows there. A test build turns approaches on with
//
//   --dart-define=NOURI_CONDITIONS=adhd,depression,alcohol,bingeEating,quittingSmoking
//
// The flag only makes an approach available. It is used only when the
// person reported the condition, under the "conditions and medicines"
// consent, and chose it (0015 decision 2: self-report only, never
// inferred).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../onboarding/profile_state.dart';

/// The raw flag: a comma list of [Condition] names. Empty in the family
/// build.
const conditionsDefine = String.fromEnvironment('NOURI_CONDITIONS');

/// The wave-1 approaches named in [raw], in the engine's order. Unknown
/// names, and conditions without a wave-1 approach, are ignored.
Set<Condition> parseConditionsFlag(String raw) {
  final names = {
    for (final part in raw.split(','))
      if (part.trim().isNotEmpty) part.trim(),
  };
  return {
    for (final approach in wave1Approaches)
      if (names.contains(approach.condition.name)) approach.condition,
  };
}

/// The approaches this build switches on. Tests override it; the app reads
/// [conditionsDefine].
final enabledConditionsProvider = Provider<Set<Condition>>((ref) => parseConditionsFlag(conditionsDefine));

/// The approaches the person may see and choose: switched on in this build
/// and reported by the person, with the "conditions and medicines" consent
/// on. In the engine's order. Empty in the family build.
final availableConditionsProvider = Provider<List<Condition>>((ref) {
  final enabled = ref.watch(enabledConditionsProvider);
  if (enabled.isEmpty) return const [];
  final profile = ref.watch(profileProvider);
  if (!profile.consent.conditionsAndMedicines) return const [];
  return [
    for (final approach in wave1Approaches)
      if (enabled.contains(approach.condition) && profile.conditions.contains(approach.condition)) approach.condition,
  ];
});

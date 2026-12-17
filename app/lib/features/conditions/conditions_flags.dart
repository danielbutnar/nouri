// Which condition approaches this build switches on (decision 0015
// decision 6; docs/phases/phase-6-conditions-design.md, slice C, and
// docs/phases/phase-6b-conditions-design.md, slice D, for wave 2).
//
// No approach ships before the safety rules it depends on (0003 part 2.3;
// engine conditions/safety/readiness.dart). So every approach is behind a
// compile-time flag, and the family build (the GitHub Pages build at
// /nouri/, .github/workflows/pages.yml) defines none: nothing
// condition-related shows there. The preview build at /nouri/preview/
// (Daniel's typed decision 2026-12-17; note under 0003 part 2.3; a marked,
// unlisted, noindex test build) carries only the approaches the engine's
// inPreview allows: every safety rule they depend on is at least written
// in the engine. A test build turns approaches on with
//
//   --dart-define=NOURI_CONDITIONS=adhd,depression,alcohol,bingeEating,quittingSmoking,anxiety,bipolarDisorder,autism,insomnia,memoryProblems,chronicPainOrMeCfs
//
// All 11 names, as the Condition enum spells them: wave 1 adhd,
// depression, alcohol, bingeEating, quittingSmoking; wave 2 anxiety,
// bipolarDisorder, autism, insomnia, memoryProblems, chronicPainOrMeCfs.
//
// The flag only makes an approach available. It is used only when the
// person reported the condition, under the "conditions and medicines"
// consent, and chose it (0015 decision 2: self-report only, never
// inferred).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/preview_build.dart';
import '../onboarding/profile_state.dart';

/// The raw flag: a comma list of [Condition] names. Empty in the family
/// build.
const conditionsDefine = String.fromEnvironment('NOURI_CONDITIONS');

/// The approaches named in [raw] (any of the 11 in [allApproaches]), in the
/// engine's order. Unknown names, and conditions without an approach (the
/// six medical conditions), are ignored.
Set<Condition> parseConditionsFlag(String raw) {
  final names = {
    for (final part in raw.split(','))
      if (part.trim().isNotEmpty) part.trim(),
  };
  return {
    for (final approach in allApproaches)
      if (names.contains(approach.condition.name)) approach.condition,
  };
}

/// The approaches [raw] switches on in a build: in the preview build only
/// those the engine's [inPreview] allows, whatever the flag names (Daniel's
/// conditions for the preview, 2026-12-17), so no workflow edit can put an
/// approach whose safety rule is not written into it.
Set<Condition> conditionsForBuild(String raw, {required bool preview}) => {
  for (final c in parseConditionsFlag(raw))
    if (!preview || inPreview(c)) c,
};

/// The approaches this build switches on. Tests override it; the app reads
/// [conditionsDefine].
final enabledConditionsProvider = Provider<Set<Condition>>(
  (ref) => conditionsForBuild(conditionsDefine, preview: previewBuild),
);

/// The approaches the person may see and choose: switched on in this build
/// and reported by the person, with the "conditions and medicines" consent
/// on. In the engine's order. Empty in the family build.
final availableConditionsProvider = Provider<List<Condition>>((ref) {
  final enabled = ref.watch(enabledConditionsProvider);
  if (enabled.isEmpty) return const [];
  final profile = ref.watch(profileProvider);
  if (!profile.consent.conditionsAndMedicines) return const [];
  return [
    for (final approach in allApproaches)
      if (enabled.contains(approach.condition) && profile.conditions.contains(approach.condition)) approach.condition,
  ];
});

// Which cutting-down goals a build shows (docs/phases/phase-8-habits-
// design.md "Release"; research/behaviour/habits.md, "H" below).
//
// - Sweets, sweet drinks and fast food do not ship before a binge-eating
//   screen exists in both languages and the 0003 part 4.4 check-in exists
//   (H "The binge-eating screen does not exist yet"; 0003 part 2.3; design
//   rule 9). They are built and tested behind the compile-time flag
//   `--dart-define=NOURI_CUT_DOWN=sweets,sweetDrinks,fastFood`, which the
//   Pages and CI builds never pass, the preview build at /nouri/preview/
//   included (engine cutDownInPreview: the binge-eating screen is not in
//   the engine yet).
// - Caffeine ships in the family build: design release gate (c) is met
//   (2026-12-17). ICHD-3 8.3.1 and NICE CG150 (standing in for NICE CKS,
//   which refuses automated fetches) were opened, headache.dart's levels
//   checked against them and independently verified, dated in 0003 part
//   2.4 (gate note and decision note). Today shows the caffeine card once
//   a goal is set, and Me shows the "Cutting down" row.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/preview_build.dart';

/// The kinds named in a build made with `--dart-define=NOURI_CUT_DOWN=...`.
const cutDownFlag = String.fromEnvironment('NOURI_CUT_DOWN');

/// The kinds in [flag], comma-separated by their engine names in any
/// letter case (`fastfood` is `fastFood`); unknown names are ignored.
Set<CutDownKind> parseCutDownFlag(String flag) => {
  for (final name in flag.split(','))
    ?{for (final kind in CutDownKind.values) kind.name.toLowerCase(): kind}[name.trim().toLowerCase()],
};

/// The flagged kinds. Tests choose them through their overrides (as
/// `demoContentProvider`); the app reads [cutDownFlag].
final cutDownFlagProvider = Provider<Set<CutDownKind>>((ref) => cutDownForBuild(cutDownFlag, preview: previewBuild));

/// The kinds [flag] switches on in a build: in the preview build only those
/// the engine's [cutDownInPreview] allows (none today), whatever the flag
/// names (Daniel's conditions for the preview, 2026-12-17).
Set<CutDownKind> cutDownForBuild(String flag, {required bool preview}) => {
  for (final kind in parseCutDownFlag(flag))
    if (!preview || cutDownInPreview(kind)) kind,
};

/// The binge-eating screen does not exist yet (H "The binge-eating screen
/// does not exist yet"), so the engine is passed `BingeScreen.notAvailable`.
const bingeScreenExists = false;

/// Design release gate (c), met 2026-12-17: ICHD-3 8.3.1 and NICE CG150
/// (standing in for NICE CKS) opened and headache.dart's levels checked,
/// with the date in 0003 part 2.4. Caffeine ships; the other kinds still
/// wait for [bingeScreenExists] and the 0003 part 4.4 check-in.
const headacheLevelsChecked = true;

/// The kinds this build shows, in the engine's order: the shippable ones
/// and the flagged ones.
final visibleCutDownKindsProvider = Provider<List<CutDownKind>>((ref) {
  final flagged = ref.watch(cutDownFlagProvider);
  return [
    for (final kind in CutDownKind.values)
      if (flagged.contains(kind) ||
          cutDownShippable(kind, bingeScreenExists: bingeScreenExists, headacheLevelsChecked: headacheLevelsChecked))
        kind,
  ];
});

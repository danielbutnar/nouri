// Which cutting-down goals a build shows (docs/phases/phase-8-habits-
// design.md "Release"; research/behaviour/habits.md, "H" below).
//
// - Sweets, sweet drinks and fast food do not ship before a binge-eating
//   screen exists in both languages and the 0003 part 4.4 check-in exists
//   (H "The binge-eating screen does not exist yet"; 0003 part 2.3; design
//   rule 9). They are built and tested behind the compile-time flag
//   `--dart-define=NOURI_CUT_DOWN=sweets,sweetDrinks,fastFood`, which the
//   Pages and CI builds never pass.
// - Caffeine ships only once design release gate (c) is met: NICE CKS
//   headache red flags and ICHD-3 8.3.1 opened and headache.dart's levels
//   checked against them, dated in 0003 part 2.4. That research step is
//   still open (hosts blocked 2026-12-16), so caffeine also stays behind
//   the flag (`NOURI_CUT_DOWN=caffeine`) and the family build shows no
//   cutting-down goal: Today and Me are unchanged.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
final cutDownFlagProvider = Provider<Set<CutDownKind>>((ref) => parseCutDownFlag(cutDownFlag));

/// The binge-eating screen does not exist yet (H "The binge-eating screen
/// does not exist yet"), so the engine is passed `BingeScreen.notAvailable`.
const bingeScreenExists = false;

/// Design release gate (c): NICE CKS and ICHD-3 8.3.1 opened and
/// headache.dart's levels checked, with the date in 0003 part 2.4. Turn on
/// only in the commit that records that date.
const headacheLevelsChecked = false;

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

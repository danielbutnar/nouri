// Which cutting-down goals a build shows (docs/phases/phase-8-habits-
// design.md "Release"; research/behaviour/habits.md, "H" below).
//
// - Sweets, sweet drinks and fast food do not ship before the binge-eating
//   screen exists in both languages ([bingeScreenExists]: English since
//   the phase 6b merge, Romanian not yet) and the 0003 part 4.4 check-in
//   opens on falling intake or weight ([fourFourCheckInExists]; 0003 part
//   2.3; design rule 9). They are built and tested behind the compile-time flag
//   `--dart-define=NOURI_CUT_DOWN=sweets,sweetDrinks,fastFood`, which the
//   Pages and CI builds never pass.
// - Caffeine ships in the family build: design release gate (c) is met
//   (2026-12-17). ICHD-3 8.3.1 and NICE CG150 (standing in for NICE CKS,
//   which refuses automated fetches) were opened, headache.dart's levels
//   checked against them and independently verified, dated in 0003 part
//   2.4 (gate note and decision note). Today shows the caffeine card once
//   a goal is set, and Me shows the "Cutting down" row.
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

/// The binge-eating questions exist in English: phase 6b built them
/// (engine binge_questions.dart and the eating questions step; merged into
/// this branch 2026-12-17; research/behaviour/conditions/binge-screen.md
/// "Reconciled decision"). Each person's stored answer
/// (EatingScreen.binge) is what the gates and cut-down eligibility read.
const bingeQuestionsInEnglish = true;

/// Their Romanian version does not exist yet: phase 6b is translating them
/// by the 0003 part 4.1 method (forward translation, blind
/// back-translation, reconciliation, as for the SCOFF; binge-screen.md
/// "Romanian"). Until then a Romanian-language person is offered the
/// English questions or "Not now".
const bingeQuestionsInRomanian = false;

/// Design "Release" (docs/phases/phase-8-habits-design.md): sweets, sweet
/// drinks and fast food ship only once the binge-eating screen exists in
/// both languages, so false until [bingeQuestionsInRomanian] is true.
const bingeScreenExists = bingeQuestionsInEnglish && bingeQuestionsInRomanian;

/// The 0003 part 4.4 check-in as design rule 9 needs it: one that opens on
/// falling intake or weight. What this tree has (chat_me/
/// eating_check_in_state.dart, phase 4 round 3 finding F) opens only on
/// typed signals (purging, compensatory exercise, skipping food for drinks,
/// a stimulant for appetite, L2.eatingDisorder) and the cutting-down
/// setup's insulin and skip-meal words. Missing, checked 2026-12-17: no
/// code computes falling intake or weight (`CheckInInputs
/// .intakeOrWeightFalling` and `CutDownAccess.of(fourFourAlert:)` have no
/// caller that sets them), and the engine-owned check-in questions (eating
/// enough, skipping meals, dizzy, exercise to make up for food) and the
/// pause of deficit advice are not built. So false.
const fourFourCheckInExists = false;

/// Design release gate (c), met 2026-12-17: ICHD-3 8.3.1 and NICE CG150
/// (standing in for NICE CKS) opened and headache.dart's levels checked,
/// with the date in 0003 part 2.4. Caffeine ships; the other kinds still
/// wait for [bingeScreenExists] and [fourFourCheckInExists].
const headacheLevelsChecked = true;

/// The kinds this build shows, in the engine's order: the shippable ones
/// and the flagged ones.
final visibleCutDownKindsProvider = Provider<List<CutDownKind>>((ref) {
  final flagged = ref.watch(cutDownFlagProvider);
  return [
    for (final kind in CutDownKind.values)
      if (flagged.contains(kind) ||
          cutDownShippable(
            kind,
            bingeScreenExists: bingeScreenExists,
            fourFourCheckInExists: fourFourCheckInExists,
            headacheLevelsChecked: headacheLevelsChecked,
          ))
        kind,
  ];
});

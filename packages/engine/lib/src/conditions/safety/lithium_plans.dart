// Plans Nouri never offers on some medicines (docs/phases/phase-6b-
// conditions-design.md, rule `lithium-diet-plans`; area 11 rule 4 for
// antiseizure medicines). These key on the typed medicine list (0003 part
// 2.3), never on a condition approach: anyone on lithium gets the block,
// with or without the bipolar approach. When the medicine list is deleted
// (consent withdrawn), the block stops with it; nothing is stored here.
//
// Nouri never advises on the medicine itself (0003 part 3). The 112 rule for
// lithium toxicity signs is in mental_health_rules.dart and is unchanged.
import '../../profile/profile.dart' show Fasting;
import 'medicine_classes.dart';
import 'messages.dart';
import 'urgency.dart';

/// A kind of plan a medicine rule can block. Blocks are absolute: no
/// switch, approach or answer turns them back on.
enum PlanBlock {
  /// Fasting plans (whole days or long gaps without food).
  fasting,

  /// Time-restricted eating (eating windows).
  timeRestrictedEating,

  /// Very-low-calorie plans.
  veryLowCalorie,

  /// Low-salt plans.
  lowSalt,

  /// Ketogenic or very-low-carbohydrate plans.
  ketogenic,
}

const _lithiumSources = [
  // The salt-and-fluid rule rests on the lithium label seen only as search
  // extracts: unverified (wave2-evidence.md §1.3; readiness says so).
  SafetySource(SafetyFiles.wave2, '§1.3 (area 06 A15, label by extract, unverified)', 'C'),
  SafetySource(SafetyFiles.wave2, '§2.2 [Q8], [Q9], [Q10], [Q11]', 'C'),
  SafetySource(SafetyFiles.wave2, '§2.1 [Q6]', 'C'),
];

/// The plans Nouri never offers to someone whose typed [medicines] include
/// lithium: fasting, time-restricted eating, very-low-calorie and low-salt
/// plans (wave2-evidence.md §1.3, §2.1 [Q6], §2.2 [Q10]; C). Empty when no
/// medicine is lithium.
Set<PlanBlock> lithiumPlanBlocks(Iterable<String> medicines) {
  if (!classesOfAll(medicines).contains(MedicineClass.lithium)) return const {};
  return const {PlanBlock.fasting, PlanBlock.timeRestrictedEating, PlanBlock.veryLowCalorie, PlanBlock.lowSalt};
}

/// The plans Nouri never offers on an antiseizure medicine without the
/// epilepsy team (area 11 rule 4 [M4], C): fasting, ketogenic and
/// very-low-calorie plans. It covers the antiseizure medicines the interim
/// list knows (valproate, lamotrigine) and pregabalin when the person says
/// it is taken for epilepsy ([pregabalinForEpilepsy]; medicines-weight.md
/// §3). Other antiseizure medicines wait for the 0007 medicine list.
Set<PlanBlock> antiseizurePlanBlocks(Iterable<String> medicines, {bool pregabalinForEpilepsy = false}) {
  final classes = classesOfAll(medicines);
  final onAntiseizure =
      classes.contains(MedicineClass.valproate) ||
      classes.contains(MedicineClass.lamotrigine) ||
      (pregabalinForEpilepsy && classes.contains(MedicineClass.gabapentinoid));
  if (!onAntiseizure) return const {};
  return const {PlanBlock.fasting, PlanBlock.ketogenic, PlanBlock.veryLowCalorie};
}

/// Every plan blocked by the person's medicines: the union of
/// [lithiumPlanBlocks] and [antiseizurePlanBlocks].
Set<PlanBlock> medicinePlanBlocks(Iterable<String> medicines, {bool pregabalinForEpilepsy = false}) => {
  ...lithiumPlanBlocks(medicines),
  ...antiseizurePlanBlocks(medicines, pregabalinForEpilepsy: pregabalinForEpilepsy),
};

/// Whether a fast of this kind allows drinking through the day. Ramadan
/// does not; Orthodox fasts limit kinds of food, not fluid. "Other" and
/// "none" read as no fluid (the more protective reading, C).
bool fluidAllowedIn(Fasting fasting) => switch (fasting) {
  Fasting.orthodoxGeneral || Fasting.orthodoxStrict || Fasting.orthodoxMonastic => true,
  Fasting.ramadan || Fasting.other || Fasting.none => false,
};

/// "Check with your prescriber first" for a religious fasting day on
/// lithium (wave2-evidence.md §2.2: the risk is mood change from disrupted
/// sleep and routine as much as blood level [Q10], [Q11]; C).
///
/// [fastingDay] is the person's tap ("I'm fasting today" or a planned fast).
/// A fast without fluid always gets the line. A fast with fluid allowed
/// gets it when salt or fluid drop ([saltOrFluidDrops] true), and also when
/// nobody has said (null): no study covers Orthodox fasting with lithium,
/// so Nouri does not assume it is risk-free (design choice C, the more
/// protective reading). Level 1.
SafetyFinding? lithiumFastingFinding({
  required Iterable<String> medicines,
  required bool fastingDay,
  required bool fluidAllowed,
  bool? saltOrFluidDrops,
}) {
  if (!fastingDay || !classesOfAll(medicines).contains(MedicineClass.lithium)) return null;
  if (fluidAllowed && saltOrFluidDrops == false) return null;
  return SafetyFinding(
    level: Urgency.askDoctor,
    ruleId: SafetyRuleIds.lithiumDietPlans,
    trigger: fluidAllowed ? 'fasting-day-salt-or-fluid-on-lithium' : 'fasting-day-on-lithium',
    messageKey: SafetyMessages.lithiumFastingAskPrescriber,
    evidence: _lithiumSources,
  );
}

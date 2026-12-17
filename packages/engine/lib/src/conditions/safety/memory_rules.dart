// Memory red flags (rule `memory-red-flags`, docs/phases/phase-6b-
// conditions-design.md; other-and-model.md A4; area 05 dysphagia [R41],
// [R24]; [O16], C). Structured taps and logged weights only. Never from
// missed reminders or logging gaps: silence is not a signal (0003 part 2.3;
// other-and-model.md B6). Never on a condition approach: anyone who taps
// these gets them, and nothing here can be switched off.
//
// Sudden confusion with face, arm or speech signs is phase 4's `L3.stroke`
// (112) and is not duplicated here.
import 'mental_health_rules.dart' show WeightLog;
import 'messages.dart';
import 'urgency.dart';

/// The person's answers to engine-owned taps. Every field defaults to "not
/// said": a missing answer never creates a finding.
class MemoryAnswers {
  const MemoryAnswers({
    this.coughOrChokeWhenEating = false,
    this.foodSticksOrPainSwallowing = false,
    this.newOrWorseConfusion = false,
    this.forgetsMeals = false,
    this.lostWeightWithoutTrying = false,
  });

  /// Coughing or choking when eating or drinking.
  final bool coughOrChokeWhenEating;

  /// Food sticking, or pain when swallowing.
  final bool foodSticksOrPainSwallowing;

  /// New or worse confusion.
  final bool newOrWorseConfusion;

  /// The person says they forget meals.
  final bool forgetsMeals;

  /// The person says they have lost weight without trying.
  final bool lostWeightWithoutTrying;
}

/// GLIM weight-loss thresholds, as area 05 uses them: more than 5% within
/// the past 6 months, or more than 10% over a longer time.
const glimLossWithinSixMonths = 0.05;
const glimLossBeyondSixMonths = 0.10;
const glimSixMonthsDays = 182;

/// Whether the latest weigh-in is below an earlier one by more than the
/// GLIM thresholds. Fewer than two weigh-ins: false. Gaps between logs
/// never count as loss.
bool unintendedLossOverGlim(List<WeightLog> weights) {
  if (weights.length < 2) return false;
  final sorted = [...weights]..sort((a, b) => a.on.compareTo(b.on));
  final latest = sorted.last;
  for (final earlier in sorted.take(sorted.length - 1)) {
    final days = latest.on.difference(earlier.on).inDays;
    if (days <= 0 || earlier.kg <= 0) continue;
    final lost = (earlier.kg - latest.kg) / earlier.kg;
    if (lost > (days <= glimSixMonthsDays ? glimLossWithinSixMonths : glimLossBeyondSixMonths)) return true;
  }
  return false;
}

const _sources = [
  SafetySource(SafetyFiles.other, 'A4 (area 05 [R41], [R24])', 'C'),
  SafetySource(SafetyFiles.other, 'A4 [O16]', 'C'),
];

SafetyFinding _finding(String trigger, String message) => SafetyFinding(
  level: Urgency.seeDoctorSoon,
  ruleId: SafetyRuleIds.memoryRedFlags,
  trigger: trigger,
  messageKey: message,
  evidence: _sources,
);

/// Every memory finding, all level 2 "see a doctor soon", in a fixed order.
/// [weights] are logged weights; weight loss counts when the person says
/// so or the logs pass the GLIM thresholds ([unintendedLossOverGlim]).
List<SafetyFinding> memoryFindings({
  MemoryAnswers answers = const MemoryAnswers(),
  List<WeightLog> weights = const [],
}) {
  final losing = answers.lostWeightWithoutTrying || unintendedLossOverGlim(weights);
  return [
    if (answers.coughOrChokeWhenEating) _finding('cough-or-choke-when-eating', SafetyMessages.swallowingSeeSoon),
    if (answers.foodSticksOrPainSwallowing)
      _finding('food-sticks-or-pain-swallowing', SafetyMessages.swallowingSeeSoon),
    if (answers.newOrWorseConfusion) _finding('new-or-worse-confusion', SafetyMessages.confusionSeeSoon),
    if (answers.forgetsMeals && losing)
      _finding('forgets-meals-with-weight-loss', SafetyMessages.forgettingMealsWeightLossSeeSoon),
  ];
}

// The ME/CFS dietitian note (rule `mecfs-dietitian-note`, docs/phases/
// phase-6b-conditions-design.md; pain-fatigue.md "ME/CFS approach" rule 9;
// NICE NG206 1.12.22 and 1.17.10 [P1], A guideline, C consensus). Keys on
// the reported condition and the person's answers (0003 part 2.3), never on
// whether the approach is on.
//
// Unintended loss over the GLIM thresholds stays level 2 (area 05): with
// logged weights past them, the answer is "see a doctor soon", never the
// level-1 note (review fix). Trouble swallowing stays level 2 through
// memory_rules.dart, for everyone. The 0003 part 4.4 alerts and 4.2 floors
// are untouched.
import '../approach_state.dart' show PainOrFatigue;
import 'memory_rules.dart' show unintendedLossOverGlim;
import 'mental_health_rules.dart' show WeightLog;
import 'messages.dart';
import 'urgency.dart';

/// The person's answers. Every field defaults to "not said": a missing
/// answer never creates a finding. Weight changes are the person's words or
/// computed by the caller from logs, never from missing logs.
class DietitianNoteAnswers {
  const DietitianNoteAnswers({
    this.losingWeightWithoutTrying = false,
    this.gainingWeight = false,
    this.restrictiveDiet = false,
    this.houseboundMostDays = false,
  });

  final bool losingWeightWithoutTrying;
  final bool gainingWeight;

  /// Follows a restrictive diet.
  final bool restrictiveDiet;

  /// Housebound or bedbound most days.
  final bool houseboundMostDays;
}

/// Whether the ME/CFS rules apply to [painOrFatigue]: ME/CFS, both, and
/// unanswered (the more protective set; pain-fatigue "Chronic pain" rule 7).
bool meCfsRulesApplyTo(PainOrFatigue? painOrFatigue) => painOrFatigue != PainOrFatigue.chronicPain;

/// Level 1 "A dietitian who knows ME/CFS can help with this", for a person
/// who reported chronic pain or ME/CFS ([reportedChronicPainOrMeCfs]) and
/// whose answer is not chronic pain only, when any answer applies. Null
/// otherwise.
///
/// When the person says they are losing weight without trying and the
/// logged [weights] pass the GLIM thresholds ([unintendedLossOverGlim]),
/// the answer is level 2 "see a doctor soon" instead: unintended loss over
/// GLIM stays level 2 (area 05; pain-fatigue.md rule 9), and the most
/// urgent level is the only one shown.
SafetyFinding? mecfsDietitianNote({
  required bool reportedChronicPainOrMeCfs,
  required PainOrFatigue? painOrFatigue,
  DietitianNoteAnswers answers = const DietitianNoteAnswers(),
  List<WeightLog> weights = const [],
}) {
  if (!reportedChronicPainOrMeCfs || !meCfsRulesApplyTo(painOrFatigue)) return null;
  final a = answers;
  if (a.losingWeightWithoutTrying && unintendedLossOverGlim(weights)) {
    return const SafetyFinding(
      level: Urgency.seeDoctorSoon,
      ruleId: SafetyRuleIds.mecfsDietitianNote,
      trigger: 'unintended-loss-over-glim',
      messageKey: SafetyMessages.unintendedLossSeeSoon,
      evidence: [
        SafetySource(SafetyFiles.painFatigue, 'ME/CFS approach rule 9 (GLIM, area 05)', 'C'),
        SafetySource(SafetyFiles.other, 'A4 (area 05 [R41], [R24])', 'C'),
      ],
    );
  }
  final trigger = a.losingWeightWithoutTrying
      ? 'losing-weight'
      : a.gainingWeight
      ? 'gaining-weight'
      : a.restrictiveDiet
      ? 'restrictive-diet'
      : a.houseboundMostDays
      ? 'housebound'
      : null;
  if (trigger == null) return null;
  return SafetyFinding(
    level: Urgency.askDoctor,
    ruleId: SafetyRuleIds.mecfsDietitianNote,
    trigger: trigger,
    messageKey: SafetyMessages.mecfsDietitian,
    evidence: const [
      SafetySource(SafetyFiles.painFatigue, '[P1] 1.12.22, 1.17.10 (A guideline; C consensus beneath)', 'A'),
      SafetySource(SafetyFiles.painFatigue, 'ME/CFS approach rule 9', 'C'),
    ],
  );
}

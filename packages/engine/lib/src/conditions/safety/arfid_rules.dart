// The guard on "help widening your foods" (rule `arfid-widening-guard`,
// docs/phases/phase-6b-conditions-design.md; conditions README §3.7;
// wave2-evidence.md §2.3 [Q12], other-and-model.md B6 [O33], C; 0003 part
// 4.4 (c)). Treatment for narrow eating is clinician-led exposure with
// uncontrolled evidence; nothing shows that self-guided widening in an app
// helps or harms. So widening, which the person must opt into, is allowed
// only when nothing points to risk. It keys on gates, profile answers and
// logs, never on an approach.
//
// The resolver keeps `autism.widening` off for the gate, age, body size and
// screening inputs it can see (adaptation.dart wideningKeptOff). This guard
// adds what the resolver cannot see: falling weight or intake, and an open
// 4.4 check-in. Callers check both.
import 'messages.dart';
import 'urgency.dart';

/// Adult BMI below this keeps widening off (0003 part 4: underweight).
const wideningMinAdultBmi = 18.5;

/// The guard's answer.
class WideningDecision {
  const WideningDecision({required this.allowed, required this.checkInFirst, this.finding});

  /// Widening steps may be offered.
  final bool allowed;

  /// The 0003 part 4.4 check-in comes before anything else (falling weight
  /// or intake, or a check-in already open).
  final bool checkInFirst;

  /// Level 1 "a clinician can help with widening foods", when the person
  /// asked for widening and it is not allowed.
  final SafetyFinding? finding;
}

const _sources = [
  SafetySource(SafetyFiles.conditions, '§3.7 Widening', 'C'),
  SafetySource(SafetyFiles.wave2, '§2.3 [Q12]', 'C'),
  SafetySource(SafetyFiles.other, 'B6 [O33]', 'C'),
  SafetySource(SafetyFiles.safety, 'part 4.4 (c)', 'C'),
];

/// Whether food widening is allowed. False under the eating-disorder gate,
/// before the eating questions are answered, with an adult BMI under 18.5
/// or unknown, under 18, with falling weight or intake, or with an open 4.4
/// check-in. [eatingQuestionsAnswered] is an addition to the spec's inputs
/// that matches the resolver's review fix (an unscreened person may have an
/// eating disorder the gate cannot see yet; design choice C, a tightening).
/// [adultBmi] is ignored under 18.
bool wideningAllowed({
  required bool edGate,
  required double? adultBmi,
  required bool under18,
  required bool weightOrIntakeFalling,
  required bool checkInOpen,
  required bool eatingQuestionsAnswered,
}) =>
    !edGate &&
    eatingQuestionsAnswered &&
    !under18 &&
    adultBmi != null &&
    adultBmi >= wideningMinAdultBmi &&
    !weightOrIntakeFalling &&
    !checkInOpen;

/// The full guard: [wideningAllowed], whether the check-in comes first, and
/// the level-1 pointer to a clinician when [wantsWidening] and it is not
/// allowed.
WideningDecision wideningGuard({
  required bool wantsWidening,
  required bool edGate,
  required double? adultBmi,
  required bool under18,
  required bool weightOrIntakeFalling,
  required bool checkInOpen,
  required bool eatingQuestionsAnswered,
}) {
  final allowed = wideningAllowed(
    edGate: edGate,
    adultBmi: adultBmi,
    under18: under18,
    weightOrIntakeFalling: weightOrIntakeFalling,
    checkInOpen: checkInOpen,
    eatingQuestionsAnswered: eatingQuestionsAnswered,
  );
  final String? trigger = allowed || !wantsWidening
      ? null
      : edGate
      ? 'eating-disorder-gate'
      : !eatingQuestionsAnswered
      ? 'not-screened'
      : under18
      ? 'under-18'
      : adultBmi == null
      ? 'body-size-unknown'
      : adultBmi < wideningMinAdultBmi
      ? 'low-bmi'
      : weightOrIntakeFalling
      ? 'falling'
      : 'check-in-open';
  return WideningDecision(
    allowed: allowed,
    checkInFirst: weightOrIntakeFalling || checkInOpen,
    finding: trigger == null
        ? null
        : SafetyFinding(
            level: Urgency.askDoctor,
            ruleId: SafetyRuleIds.arfidWideningGuard,
            trigger: trigger,
            messageKey: SafetyMessages.wideningClinician,
            evidence: _sources,
          ),
  );
}

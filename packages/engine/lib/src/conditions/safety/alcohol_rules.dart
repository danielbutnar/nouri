// Alcohol red flags (0003 part 2.1; addiction.md §1.6 and §3 "Safety
// links"; conditions README §3.5 and §5). Fixed rules on the person's own
// answers and their AUDIT-C result. Never on a condition approach.
//
// Nouri never gives detox, thiamine or medicine advice (addiction.md §1.6;
// 0003 part 3). These rules only send the person to care.
import 'messages.dart';
import 'urgency.dart';

/// The person's answers to engine-owned taps about drinking. Every field
/// defaults to "not said": a missing answer never creates a finding.
class AlcoholAnswers {
  const AlcoholAnswers({
    this.stoppedOrCutDownRecently = false,
    this.drinksHeavily = false,
    this.drinksHeavilyDaily = false,
    this.confusion = false,
    this.seizure = false,
    this.hallucinations = false,
    this.severeShaking = false,
    this.unsteadyWalking = false,
    this.eyeProblems = false,
    this.morningDrinking = false,
    this.drinksToStopShaking = false,
    this.failedToCutDown = false,
    this.wantsToStop = false,
    this.pastGastricBypass = false,
    this.drinksRising = false,
  });

  /// Has stopped or cut down drinking in the last days.
  final bool stoppedOrCutDownRecently;

  /// Drinks heavily (the person's own words or answer).
  final bool drinksHeavily;

  /// Drinks heavily every day.
  final bool drinksHeavilyDaily;
  final bool confusion;
  final bool seizure;

  /// Seeing or hearing things that are not there.
  final bool hallucinations;
  final bool severeShaking;
  final bool unsteadyWalking;

  /// Double vision or eyes moving on their own.
  final bool eyeProblems;

  /// Drinks in the morning.
  final bool morningDrinking;

  /// Drinks to stop shaking.
  final bool drinksToStopShaking;

  /// Has tried to cut down and could not.
  final bool failedToCutDown;

  /// Says they want to stop drinking.
  final bool wantsToStop;

  /// A past gastric bypass. Nouri does not ask this yet: the rule is
  /// written on an explicit input and named as a blind spot in readiness.
  final bool pastGastricBypass;

  /// Drinking more than before.
  final bool drinksRising;
}

const _part21 = SafetySource(SafetyFiles.safety, 'part 2.1', 'C');

SafetyFinding _finding(Urgency level, String trigger, String message, List<SafetySource> evidence) => SafetyFinding(
  level: level,
  ruleId: SafetyRuleIds.alcohol,
  trigger: trigger,
  messageKey: message,
  evidence: evidence,
);

/// Every alcohol finding, in a fixed order (level 3 rules first). Use
/// [mostUrgent] to pick the one to show. [auditCPositive] is the result of
/// the person's latest AUDIT-C (screens.dart), or null if not taken.
List<SafetyFinding> alcoholFindings({AlcoholAnswers answers = const AlcoholAnswers(), bool? auditCPositive}) {
  final a = answers;
  final positive = auditCPositive ?? false;
  final heavy = a.drinksHeavily || a.drinksHeavilyDaily || positive;
  final findings = <SafetyFinding>[];

  // Level 3: withdrawal signs after stopping or cutting down
  // (addiction.md §1.6 [X14], grade C). The rule names heavy drinking;
  // Nouri does not ask how heavy before acting on a seizure, hallucinations,
  // confusion or severe shaking after stopping. The more protective reading
  // (design choice, grade C).
  if (a.stoppedOrCutDownRecently && (a.confusion || a.seizure || a.hallucinations || a.severeShaking)) {
    findings.add(
      _finding(Urgency.emergency, 'withdrawal-signs', SafetyMessages.call112, [
        _part21,
        const SafetySource(SafetyFiles.addiction, '§1.6 [X14]', 'C'),
      ]),
    );
  }
  // Level 3: Wernicke-type signs in someone who drinks heavily: confusion
  // with unsteady walking or eye problems (addiction.md §1.6 [X15], [X16],
  // grade C; the classic triad shows in only 16–33%, so two signs suffice).
  if (heavy && a.confusion && (a.unsteadyWalking || a.eyeProblems)) {
    findings.add(
      _finding(Urgency.emergency, 'wernicke-signs', SafetyMessages.call112, [
        _part21,
        const SafetySource(SafetyFiles.addiction, '§1.6 [X15], [X16]', 'C'),
      ]),
    );
  }

  // Level 2 (addiction.md §3 "Safety links" [X14], grade C).
  final x14 = [_part21, const SafetySource(SafetyFiles.addiction, '§3 Safety links [X14]', 'C')];
  if (a.morningDrinking) {
    findings.add(_finding(Urgency.seeDoctorSoon, 'morning-drinking', SafetyMessages.alcoholSeeSoon, x14));
  }
  if (a.drinksToStopShaking) {
    findings.add(_finding(Urgency.seeDoctorSoon, 'drinks-to-stop-shaking', SafetyMessages.alcoholSeeSoon, x14));
  }
  if (a.failedToCutDown) {
    findings.add(_finding(Urgency.seeDoctorSoon, 'failed-to-cut-down', SafetyMessages.alcoholSeeSoon, x14));
  }
  if (a.wantsToStop && a.drinksHeavilyDaily) {
    findings.add(
      _finding(Urgency.seeDoctorSoon, 'wants-to-stop-after-daily-heavy', SafetyMessages.alcoholStoppingSuddenly, x14),
    );
  }
  if (a.wantsToStop && positive) {
    findings.add(
      _finding(Urgency.seeDoctorSoon, 'audit-c-positive-wants-to-stop', SafetyMessages.alcoholStoppingSuddenly, [
        ...x14,
        const SafetySource(SafetyFiles.addiction, '§1.1 [X1]', 'A'),
        const SafetySource(SafetyFiles.addiction, '§1.1 [X3]', 'C'),
      ]),
    );
  }

  // Level 1: positive AUDIT-C otherwise (addiction.md §3; [X1] A, [X3] C).
  if (positive) {
    findings.add(
      _finding(Urgency.askDoctor, 'audit-c-positive', SafetyMessages.alcoholAskGp, [
        const SafetySource(SafetyFiles.addiction, '§1.1 [X1]', 'A'),
        const SafetySource(SafetyFiles.addiction, '§1.1 [X3]; §3 Safety links', 'C'),
      ]),
    );
  }
  // Level 1: past gastric bypass plus rising drinks (0003 part 2.1;
  // addiction.md §1.11 [X33], [X34], grade C).
  if (a.pastGastricBypass && a.drinksRising) {
    findings.add(
      _finding(Urgency.askDoctor, 'gastric-bypass-rising-drinks', SafetyMessages.bypassDrinksAskTeam, [
        _part21,
        const SafetySource(SafetyFiles.addiction, '§1.11 [X33], [X34]', 'C'),
      ]),
    );
  }
  return findings;
}

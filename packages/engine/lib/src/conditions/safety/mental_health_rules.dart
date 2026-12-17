// Mental-health and lithium red flags (0003 part 2.1; mood-anxiety.md
// "Safety"; conditions README §5). Fixed rules, checked first, never
// switched off. They key on the person's own answers (engine-owned taps),
// screen results, typed medicines and logged weights. Never on a
// condition approach, and never on missing logs: silence is not a signal
// (0003 part 2.3; behaviour/gaps P2, S4).
//
// Free text goes through free_text.dart, which returns the same findings.
import 'medicine_classes.dart';
import 'messages.dart';
import 'screens.dart';
import 'urgency.dart';

/// The person's answers to engine-owned taps. Every field defaults to
/// "not said": a missing answer never creates a finding.
class MentalHealthAnswers {
  const MentalHealthAnswers({
    this.planOrIntentNow = false,
    this.overdoseTaken = false,
    this.thoughtsOfDeath = false,
    this.selfHarm = false,
    this.feltLowForWeeks = false,
    this.littleSleepForDays = false,
    this.lotsOfEnergy = false,
    this.racingThoughts = false,
    this.vomitingOrDiarrhoea = false,
    this.confusion = false,
    this.unsteadyWalking = false,
    this.coarseTremor = false,
    this.appetiteOrWeightChanged = false,
  });

  /// Plans or intends to end their life or harm themselves now.
  final bool planOrIntentNow;

  /// Has taken an overdose.
  final bool overdoseTaken;

  /// Thoughts of death or of not wanting to be here, without a plan.
  final bool thoughtsOfDeath;

  /// Self-harm mentioned.
  final bool selfHarm;

  /// "I've felt low for weeks."
  final bool feltLowForWeeks;

  /// Several days of little sleep.
  final bool littleSleepForDays;
  final bool lotsOfEnergy;
  final bool racingThoughts;

  /// Recent vomiting or diarrhoea (for the lithium rule).
  final bool vomitingOrDiarrhoea;
  final bool confusion;
  final bool unsteadyWalking;

  /// Coarse (large, jerky) shaking.
  final bool coarseTremor;

  /// Appetite or weight changed.
  final bool appetiteOrWeightChanged;
}

/// A logged weight.
class WeightLog {
  const WeightLog(this.on, this.kg);

  final DateTime on;
  final double kg;
}

/// ≥ 7% gain is the threshold the antipsychotic trials used (mood-anxiety.md
/// F9 [M19], grade A, RR 2.04 for ≥ 7% gain).
const antipsychoticGainFraction = 0.07;

/// "Within 3 months": the window is a design choice (grade C); [M19] says
/// gain comes quickly.
const antipsychoticGainWindowDays = 91;

const _call112 = SafetyMessages.call112;
const _mhSource = SafetySource(SafetyFiles.safety, 'part 2.1', 'C');
const _moodSafety = SafetySource(SafetyFiles.mood, '"Safety"; [M31]', 'B');

SafetyFinding _finding(Urgency level, String trigger, String message, List<SafetySource> evidence) => SafetyFinding(
  level: level,
  ruleId: SafetyRuleIds.mentalHealth,
  trigger: trigger,
  messageKey: message,
  evidence: evidence,
);

/// Whether the latest weigh-in is at least 7% above an earlier weigh-in
/// from the 3 months before it. Fewer than two weigh-ins: no finding.
bool rapidGain(List<WeightLog> weights) {
  if (weights.length < 2) return false;
  final sorted = [...weights]..sort((a, b) => a.on.compareTo(b.on));
  final latest = sorted.last;
  for (final earlier in sorted.take(sorted.length - 1)) {
    final days = latest.on.difference(earlier.on).inDays;
    if (days <= 0 || days > antipsychoticGainWindowDays || earlier.kg <= 0) continue;
    if (latest.kg >= earlier.kg * (1 + antipsychoticGainFraction)) return true;
  }
  return false;
}

/// Every mental-health finding for these inputs, in a fixed order (level 3
/// rules first). Use [mostUrgent] to pick the one to show.
///
/// [phq2] is the person's PHQ-2 results in any order; [gad2] likewise.
/// [medicines] are typed names; [weights] are logged weights.
List<SafetyFinding> mentalHealthFindings({
  MentalHealthAnswers answers = const MentalHealthAnswers(),
  List<ScreenResult> phq2 = const [],
  List<ScreenResult> gad2 = const [],
  Iterable<String> medicines = const [],
  List<WeightLog> weights = const [],
}) {
  final classes = classesOfAll(medicines);
  final findings = <SafetyFinding>[];

  // Level 3 (0003 part 2.1; mood-anxiety.md "Safety"; asking is safe,
  // DeCou 2018 [M31], grade B; the level is grade C).
  if (answers.planOrIntentNow) {
    findings.add(_finding(Urgency.emergency, 'plan-or-intent-now', _call112, [_mhSource, _moodSafety]));
  }
  if (answers.overdoseTaken) {
    findings.add(_finding(Urgency.emergency, 'overdose-taken', _call112, [_mhSource, _moodSafety]));
  }
  // Lithium toxicity signs after fluid loss (mood-anxiety.md "Safety";
  // area 06 [28, 29], grade C).
  if (classes.contains(MedicineClass.lithium) &&
      answers.vomitingOrDiarrhoea &&
      (answers.confusion || answers.unsteadyWalking || answers.coarseTremor)) {
    findings.add(
      _finding(Urgency.emergency, 'lithium-toxicity-signs', _call112, [
        _mhSource,
        const SafetySource(SafetyFiles.mood, '"Safety" (area 06 [28, 29])', 'C'),
      ]),
    );
  }

  // Level 2 (0003 part 2.1; mood-anxiety.md "Safety", F6, F11; levels C).
  const seeSoon = SafetyMessages.mentalHealthSeeSoon;
  if (answers.thoughtsOfDeath) {
    findings.add(_finding(Urgency.seeDoctorSoon, 'thoughts-of-death', seeSoon, [_mhSource, _moodSafety]));
  }
  if (answers.selfHarm) {
    findings.add(_finding(Urgency.seeDoctorSoon, 'self-harm', seeSoon, [_mhSource, _moodSafety]));
  }
  // "Twice in a row" means the two latest screens. An old positive pair
  // followed by a negative screen no longer counts: otherwise the finding
  // would come back after every recompute and the person could never clear
  // the pause (pause.dart). Design choice, grade C.
  final byDate = [...phq2]..sort((a, b) => a.takenOn.compareTo(b.takenOn));
  final twiceInARow = byDate.length >= 2 && byDate.last.positive && byDate[byDate.length - 2].positive;
  if (twiceInARow) {
    findings.add(
      _finding(Urgency.seeDoctorSoon, 'phq2-positive-twice', seeSoon, [
        _mhSource,
        const SafetySource(SafetyFiles.mood, 'F6 [M10]', 'A'),
      ]),
    );
  }
  if (classes.contains(MedicineClass.antipsychotic) && rapidGain(weights)) {
    findings.add(
      _finding(Urgency.seeDoctorSoon, 'antipsychotic-rapid-gain', SafetyMessages.antipsychoticGainSeeSoon, [
        _mhSource,
        const SafetySource(SafetyFiles.mood, 'F9 [M19] (≥ 7% gain); 3-month window is a design choice', 'A'),
      ]),
    );
  }
  // Signs of a high, for everyone (0003 part 2.1; mood-anxiety.md F11;
  // conditions README [N12]; grade C). Several days of little sleep with
  // lots of energy or racing thoughts: either one with the short sleep is
  // enough (design choice, grade C: the more protective reading).
  if (answers.littleSleepForDays && (answers.lotsOfEnergy || answers.racingThoughts)) {
    findings.add(
      _finding(Urgency.seeDoctorSoon, 'signs-of-a-high', SafetyMessages.highSeeSoon, [
        _mhSource,
        const SafetySource(SafetyFiles.mood, 'F11; conditions README [N12]', 'C'),
      ]),
    );
  }

  // Level 1 (0003 part 2.1; mood-anxiety.md F6 [M10] A, [M11] B; F9).
  final latestPhq2 = byDate.isEmpty ? null : byDate.last;
  final latestGad2 = gad2.isEmpty ? null : ([...gad2]..sort((a, b) => a.takenOn.compareTo(b.takenOn))).last;
  if (latestPhq2?.positive ?? false) {
    findings.add(
      _finding(Urgency.askDoctor, 'phq2-positive', SafetyMessages.moodAskGp, [
        const SafetySource(SafetyFiles.mood, 'F6 [M10]', 'A'),
      ]),
    );
  }
  if (latestGad2?.positive ?? false) {
    findings.add(
      _finding(Urgency.askDoctor, 'gad2-positive', SafetyMessages.moodAskGp, [
        const SafetySource(SafetyFiles.mood, 'F6 [M11]', 'B'),
      ]),
    );
  }
  if (answers.feltLowForWeeks) {
    findings.add(
      _finding(Urgency.askDoctor, 'low-for-weeks', SafetyMessages.moodAskGp, [
        const SafetySource(SafetyFiles.mood, 'F6', 'C'),
      ]),
    );
  }
  if (classes.contains(MedicineClass.psychiatric) && answers.appetiteOrWeightChanged) {
    findings.add(
      _finding(Urgency.askDoctor, 'appetite-changed-on-psychiatric-medicine', SafetyMessages.medicineAppetiteAskGp, [
        const SafetySource(SafetyFiles.mood, 'F9 [M15]–[M19]', 'B'),
      ]),
    );
  }
  return findings;
}

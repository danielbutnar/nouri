// The one urgency scale for anything symptom-related (0003 part 2), and
// what a safety rule returns. The most urgent level that applies always
// wins and is the only answer shown.
//
// These rules key on symptoms, answers, medicines and age, never on a
// condition approach (0003 part 2.3, 0015 decision 6). Nothing in this
// folder reads which approaches are on.

/// The four levels of 0003 part 2, in order of urgency.
enum Urgency {
  /// Level 0: food and habit advice.
  nutrition,

  /// Level 1: ask your doctor (a gentle "talk to your GP").
  askDoctor,

  /// Level 2: see a doctor soon. No self-management advice beyond basics.
  seeDoctorSoon,

  /// Level 3: emergency, call 112 now. A hard stop: nothing else is shown.
  emergency,
}

/// The rule groups that the condition approaches depend on (0003 parts
/// 2.1–2.3 and 4.4). Readiness ([approachSafetyRules]) names them by these
/// ids.
abstract final class SafetyRuleIds {
  /// 0003 part 2.1 mental-health and lithium red flags.
  static const mentalHealth = 'mental-health-red-flags';

  /// 0003 part 2.1 alcohol red flags.
  static const alcohol = 'alcohol-red-flags';

  /// 0003 part 4.4 check-in and its added triggers (a–e).
  static const checkIn = 'check-in-4.4';

  /// The binge-eating screen for weight goals (0003 part 4.1; gaps S1).
  static const bingeEatingScreen = 'binge-eating-screen';

  /// A reported binge-eating disorder is an eating-disorder answer (0003
  /// parts 4.1–4.3; conditions README §3.6).
  static const edGateReportedBed = 'ed-gate-reported-bed';

  /// Each Romanian helpline verified from official sources and re-checked
  /// yearly; the id keeps its old spelling (0003 part 2.2).
  static const helplinesPhoned = 'helplines-phoned';

  /// Quitting smoking on clozapine or olanzapine: tell the prescriber
  /// (conditions README §3.8; area 11 K4).
  static const quitSmokingAntipsychoticNote = 'quit-smoking-antipsychotic-note';

  /// Alcohol on insulin or a sulfonylurea: remind about delayed
  /// hypoglycaemia and a bedtime glucose check (research/areas/
  /// 05-clinical-conditions-symptoms.md rule 7 and A6, grade C; conditions
  /// README §3.5; addiction.md §3 cross-links).
  static const alcoholGlucoseLoweringMedicine = 'alcohol-glucose-lowering-medicine';

  // Wave 2 (docs/phases/phase-6b-conditions-design.md, "New safety rules").
  // Each is a tightening of 0003; none loosens anything.

  /// On lithium: no fasting, time-restricted, very-low-calorie or low-salt
  /// plans; a fasting day gets "check with your prescriber first"
  /// (lithium_plans.dart).
  static const lithiumDietPlans = 'lithium-diet-plans';

  /// Possible causes held in the "worth checking" list only at level 0–1,
  /// only when spotted from logs, only on the person's answer
  /// (possible_causes.dart).
  static const possibleCausesHoldGuard = 'possible-causes-hold-guard';

  /// Swallowing trouble, new confusion, or forgetting meals with weight
  /// loss: level 2 (memory_rules.dart).
  static const memoryRedFlags = 'memory-red-flags';

  /// Medicines that change appetite or weight: neutral notes, prescriber
  /// triggers, no deficit from a medicine (medicine_weight.dart).
  static const medicineWeight = 'medicine-weight';

  /// ME/CFS: "a dietitian who knows ME/CFS can help" (pacing_rules.dart).
  static const mecfsDietitianNote = 'mecfs-dietitian-note';

  /// No reminder inside the person's own sleep window (sleep_window.dart).
  static const sleepWindowQuiet = 'sleep-window-quiet';

  /// Food widening only when it is safe (arfid_rules.dart).
  static const arfidWideningGuard = 'arfid-widening-guard';

  static const all = [
    mentalHealth,
    alcohol,
    checkIn,
    bingeEatingScreen,
    edGateReportedBed,
    helplinesPhoned,
    quitSmokingAntipsychoticNote,
    alcoholGlucoseLoweringMedicine,
    lithiumDietPlans,
    possibleCausesHoldGuard,
    memoryRedFlags,
    medicineWeight,
    mecfsDietitianNote,
    sleepWindowQuiet,
    arfidWideningGuard,
  ];
}

/// Where a safety rule comes from. Kept separate from the approaches'
/// evidence type on purpose: safety rules do not depend on approach code.
class SafetySource {
  const SafetySource(this.file, this.ref, this.grade);

  /// The research or decision file, relative to the repository root.
  final String file;

  /// The reference or section in that file, like `[X14]` or `part 2.1`.
  final String ref;

  /// 'A', 'B' or 'C', as in research/behaviour/README.md.
  final String grade;

  @override
  bool operator ==(Object other) =>
      other is SafetySource && other.file == file && other.ref == ref && other.grade == grade;

  @override
  int get hashCode => Object.hash(file, ref, grade);

  @override
  String toString() => '$file $ref ($grade)';
}

/// The files the safety rules cite.
abstract final class SafetyFiles {
  static const safety = 'docs/decisions/0003-safety-boundary.md';
  static const engine = 'docs/decisions/0005-engine.md';
  static const conditions = 'research/behaviour/conditions/README.md';
  static const mood = 'research/behaviour/conditions/mood-anxiety.md';
  static const addiction = 'research/behaviour/conditions/addiction.md';
  static const adhd = 'research/behaviour/conditions/adhd.md';
  static const other = 'research/behaviour/conditions/other-and-model.md';
  static const painFatigue = 'research/behaviour/conditions/pain-fatigue.md';
  static const medicinesWeight = 'research/behaviour/conditions/medicines-weight.md';
  static const wave2 = 'research/behaviour/conditions/wave2-evidence.md';
  static const gaps = 'research/behaviour/gaps.md';
  static const medicinesArea = 'research/areas/11-more-medicines-and-support.md';
}

/// One thing a safety rule found.
class SafetyFinding {
  const SafetyFinding({
    required this.level,
    required this.ruleId,
    required this.trigger,
    required this.messageKey,
    required this.evidence,
  });

  final Urgency level;

  /// The rule group, one of [SafetyRuleIds].
  final String ruleId;

  /// Which trigger in the group fired, for tests and logs
  /// (e.g. `overdose-taken`). Never shown to the person.
  final String trigger;

  /// The engine-owned message to show (see [SafetyMessages]).
  final String messageKey;
  final List<SafetySource> evidence;

  @override
  String toString() => 'SafetyFinding(${level.name}, $ruleId/$trigger)';
}

/// The most urgent of [findings], or null when there are none. It is the
/// only answer shown (0003 part 2). On a tie the first one given wins, so
/// callers list the rules in a fixed order.
SafetyFinding? mostUrgent(Iterable<SafetyFinding> findings) {
  SafetyFinding? best;
  for (final finding in findings) {
    if (best == null || finding.level.index > best.level.index) best = finding;
  }
  return best;
}

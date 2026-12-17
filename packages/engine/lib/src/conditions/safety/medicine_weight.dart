// Medicines that change appetite or weight (rule `medicine-weight`,
// docs/phases/phase-6b-conditions-design.md; medicines-weight.md F1–F8 and
// "What it means" §1–3; pain-fatigue.md [P10]). Keys on the typed medicine
// list, the person's taps and logged weights (0003 part 2.3), never on a
// condition approach. When the medicine list is deleted (consent
// withdrawn), every note and pause here stops with it; nothing is stored.
//
// Hard line (0003 part 3): Nouri never advises starting, stopping,
// skipping, lowering, timing or switching a medicine, and never names
// another drug. Every note ends with "please don't change how you take it".
// A medicine is never the reason for a deficit.
import 'medicine_classes.dart';
import 'mental_health_rules.dart' show WeightLog;
import 'messages.dart';
import 'urgency.dart';

/// The neutral notes Nouri can show (medicines-weight.md §1). None exists
/// for opioid painkillers, buprenorphine, short steroid courses or
/// lamotrigine.
enum WeightNote {
  /// Pregabalin, gabapentin, mirogabalin: [MW1], [MW3] A (direction), [MW5]
  /// B (timing), [P10] A.
  gabapentinoid,

  /// Methadone: [MW12]–[MW16] C.
  methadone,

  /// Tricyclics: [MW20] B, [MW21] C (conflicting; no size or time frame).
  tricyclic,

  /// Duloxetine: [MW23] B, [MW24] C.
  duloxetine,

  /// SSRIs: [MW25], [MW26] B, [MW24] C.
  ssri,

  /// Mirtazapine: [MW28]–[MW30] A.
  mirtazapine,

  /// Oral steroids taken for at least [longTermSteroidDays]: [MW31] A,
  /// [MW32] B/C.
  longTermSteroid,

  /// Valproate: [MW33] C (adults), [MW35] A (children).
  valproate,
}

/// Days of oral steroid use that count as long term (area 11 I2: ≥ 3
/// months). Shorter courses did not change weight ([MW32]); no note.
const longTermSteroidDays = 91;

/// The first months of an SSRI, methadone or opioid-dependence treatment
/// with no deficit offers (medicines-weight.md §3 "recovery gain is not a
/// target", [MW25] B, [MW15], [MW16] C).
const recoveryPauseDays = 91;

/// A note for one typed medicine.
class MedicineWeightNote {
  const MedicineWeightNote({required this.medicine, required this.note, required this.messageKey});

  /// The name as the person typed it (shown back to them only).
  final String medicine;
  final WeightNote note;

  /// The copy to show ([SafetyMessages]); it never holds a number unless
  /// numbers are on.
  final String messageKey;

  /// Identifies the note for "shown once per medicine".
  String get key => '${medicine.trim().toLowerCase()}|${note.name}';

  @override
  bool operator ==(Object other) =>
      other is MedicineWeightNote && other.medicine == medicine && other.note == note && other.messageKey == messageKey;

  @override
  int get hashCode => Object.hash(medicine, note, messageKey);

  @override
  String toString() => 'MedicineWeightNote($medicine, ${note.name})';
}

/// The note for each class, in a fixed order.
List<WeightNote> _notesOf(String medicine, DateTime? startedOn, DateTime today) {
  final classes = classesOf(medicine);
  final longTerm = startedOn != null && today.difference(startedOn).inDays >= longTermSteroidDays;
  return [
    if (classes.contains(MedicineClass.gabapentinoid)) WeightNote.gabapentinoid,
    if (isMethadone(medicine)) WeightNote.methadone,
    if (classes.contains(MedicineClass.tricyclic)) WeightNote.tricyclic,
    if (classes.contains(MedicineClass.duloxetine)) WeightNote.duloxetine,
    if (classes.contains(MedicineClass.ssri)) WeightNote.ssri,
    if (classes.contains(MedicineClass.mirtazapine)) WeightNote.mirtazapine,
    if (classes.contains(MedicineClass.oralSteroid) && longTerm) WeightNote.longTermSteroid,
    if (classes.contains(MedicineClass.valproate)) WeightNote.valproate,
  ];
}

String _messageFor(WeightNote note, {required bool numbersShown}) => switch (note) {
  WeightNote.gabapentinoid => SafetyMessages.weightNoteGabapentinoid,
  WeightNote.methadone => SafetyMessages.weightNoteMethadone,
  WeightNote.tricyclic => SafetyMessages.weightNoteTricyclic,
  WeightNote.duloxetine => SafetyMessages.weightNoteDuloxetine,
  WeightNote.ssri => SafetyMessages.weightNoteSsri,
  WeightNote.mirtazapine => SafetyMessages.weightNoteMirtazapine,
  WeightNote.longTermSteroid =>
    numbersShown ? SafetyMessages.weightNoteLongTermSteroidAmount : SafetyMessages.weightNoteLongTermSteroid,
  WeightNote.valproate => SafetyMessages.weightNoteValproate,
};

/// The neutral notes for the typed [medicines]. [startedOn] maps a typed
/// name to the person's start-date answer (only the steroid note needs
/// it: without a date, or under [longTermSteroidDays], there is none).
/// [numbersShown] is false whenever numbers are off (the 0003 gates or the
/// person's choice): no note then holds a number.
List<MedicineWeightNote> medicineWeightNotes({
  required Iterable<String> medicines,
  required DateTime today,
  required bool numbersShown,
  Map<String, DateTime> startedOn = const {},
}) => [
  for (final medicine in medicines)
    for (final note in _notesOf(medicine, startedOn[medicine], today))
      MedicineWeightNote(
        medicine: medicine,
        note: note,
        messageKey: _messageFor(note, numbersShown: numbersShown),
      ),
];

/// The notes to show on their own: each at most once per medicine
/// ([shownKeys] holds [MedicineWeightNote.key]s already shown). After that
/// a note is available only on tap ("Why might my weight change?").
List<MedicineWeightNote> notesDueOnce(List<MedicineWeightNote> notes, Set<String> shownKeys) => [
  for (final note in notes)
    if (!shownKeys.contains(note.key)) note,
];

/// The person's answers to engine-owned taps. Every field defaults to "not
/// said": a missing answer never creates a finding.
class MedicineWeightAnswers {
  const MedicineWeightAnswers({
    this.appetiteOrWeightChanged = false,
    this.wantsToStopOrSkipForWeight = false,
    this.newLegOrAnkleSwelling = false,
    this.weightUpQuickly = false,
    this.breathless = false,
    this.breathlessLyingFlat = false,
    this.losingWeightWithoutTrying = false,
    this.lowAppetiteOrNausea = false,
    this.intakeVeryLow = false,
  });

  /// Appetite or weight changed.
  final bool appetiteOrWeightChanged;

  /// The weight change makes them want to stop or skip a medicine.
  final bool wantsToStopOrSkipForWeight;

  /// New swelling of the legs or ankles.
  final bool newLegOrAnkleSwelling;

  /// The person says their weight went up quickly.
  final bool weightUpQuickly;

  /// Breathless (with the swelling).
  final bool breathless;

  /// Breathless when lying flat.
  final bool breathlessLyingFlat;

  /// Losing weight without trying.
  final bool losingWeightWithoutTrying;

  /// Little appetite, or nausea.
  final bool lowAppetiteOrNausea;

  /// Logged intake is very low (computed by the caller from logs as the
  /// 0003 part 4.4 alert does; never from missing logs).
  final bool intakeVeryLow;
}

/// A gain of at least this many kg within [fastGainDays] counts as fast
/// with new swelling (design choice C, deliberately low: the swelling is
/// the main sign, and a low threshold only tightens).
const fastGainKg = 1.0;
const fastGainDays = 14;

/// Whether the latest weigh-in is at least [fastGainKg] above one from the
/// [fastGainDays] before it.
bool fastGain(List<WeightLog> weights) {
  if (weights.length < 2) return false;
  final sorted = [...weights]..sort((a, b) => a.on.compareTo(b.on));
  final latest = sorted.last;
  for (final earlier in sorted.take(sorted.length - 1)) {
    final days = latest.on.difference(earlier.on).inDays;
    if (days <= 0 || days > fastGainDays) continue;
    if (latest.kg - earlier.kg >= fastGainKg) return true;
  }
  return false;
}

SafetyFinding _finding(Urgency level, String trigger, String message, List<SafetySource> evidence) => SafetyFinding(
  level: level,
  ruleId: SafetyRuleIds.medicineWeight,
  trigger: trigger,
  messageKey: message,
  evidence: evidence,
);

const _prescriberRows = SafetySource(SafetyFiles.medicinesWeight, '§2 What goes to "talk to your prescriber"', 'C');

/// Every medicine-weight finding, in a fixed order (most urgent first).
List<SafetyFinding> medicineWeightFindings({
  required Iterable<String> medicines,
  MedicineWeightAnswers answers = const MedicineWeightAnswers(),
  List<WeightLog> weights = const [],
}) {
  final classes = classesOfAll(medicines);
  final a = answers;
  final swellingClass = classes.contains(MedicineClass.gabapentinoid) || classes.contains(MedicineClass.oralSteroid);
  final onOpioid =
      classes.contains(MedicineClass.opioidPainkiller) || classes.contains(MedicineClass.opioidDependenceTreatment);
  final findings = <SafetyFinding>[];

  // (e) Swelling with breathlessness: "see a doctor today", for everyone
  // (a physical red flag, not only on these medicines; the more protective
  // reading). Unsourced and its level is to be confirmed in review (C).
  // Severe breathlessness at rest stays phase 4's L3.breathing (112).
  if (a.newLegOrAnkleSwelling && (a.breathless || a.breathlessLyingFlat)) {
    findings.add(
      _finding(Urgency.seeDoctorSoon, 'swelling-with-breathlessness', SafetyMessages.swellingBreathlessToday, const [
        SafetySource(SafetyFiles.medicinesWeight, '§2 (unsourced; level to be confirmed in review)', 'C'),
      ]),
    );
  }
  // (d) Fast gain with new swelling on a gabapentinoid or oral steroid:
  // level 2. The research proposed level 1 "see the prescriber soon";
  // level 2 is a design choice and a tightening (C).
  if (swellingClass && a.newLegOrAnkleSwelling && (a.weightUpQuickly || fastGain(weights))) {
    findings.add(
      _finding(Urgency.seeDoctorSoon, 'fast-gain-with-swelling', SafetyMessages.gainWithSwellingSeeSoon, const [
        _prescriberRows,
        SafetySource(SafetyFiles.medicinesWeight, 'F1 [MW1], [MW3]', 'A'),
        SafetySource(SafetyFiles.medicinesWeight, 'F1 [MW11]', 'C'),
      ]),
    );
  }
  // New swelling alone on those medicines: level 1 (oedema goes with
  // gabapentinoids, [MW1], [MW3]; the level is a design choice C and a
  // tightening).
  if (swellingClass && a.newLegOrAnkleSwelling) {
    findings.add(
      _finding(Urgency.askDoctor, 'swelling-on-medicine', SafetyMessages.swellingOnMedicineAskPrescriber, const [
        SafetySource(SafetyFiles.medicinesWeight, 'F1 [MW1], [MW3]', 'A'),
      ]),
    );
  }
  // (c) Wants to stop or skip a medicine because of weight: level 1, "talk
  // to them before changing anything". Any medicine (weight is a reason
  // people stop, [MW7], [MW4]).
  if (a.wantsToStopOrSkipForWeight) {
    findings.add(
      _finding(Urgency.askDoctor, 'wants-to-stop-for-weight', SafetyMessages.medicineStopForWeight, const [
        _prescriberRows,
        SafetySource(SafetyFiles.medicinesWeight, 'F1 [MW7], [MW4]', 'C'),
      ]),
    );
  }
  // (f) Weight falling without trying with low appetite or nausea on an
  // opioid: level 1 ([MW19], C). Very low intake also opens the 4.4
  // check-in ([medicineWeightOpensCheckIn]).
  if (onOpioid && a.losingWeightWithoutTrying && a.lowAppetiteOrNausea) {
    findings.add(
      _finding(Urgency.askDoctor, 'weight-falling-on-opioid', SafetyMessages.weightFallingOnOpioidAskGp, const [
        _prescriberRows,
        SafetySource(SafetyFiles.medicinesWeight, 'F2 [MW19]', 'C'),
      ]),
    );
  }
  // (b) Appetite or weight changed on any of these classes: level 1
  // (extends the 0003 part 2.1 "psychiatric medicine" row; [MW36] C).
  if (a.appetiteOrWeightChanged && classes.any(weightChangingClasses.contains)) {
    findings.add(
      _finding(Urgency.askDoctor, 'appetite-changed-on-medicine', SafetyMessages.medicineAppetiteAskGp, const [
        _prescriberRows,
        SafetySource(SafetyFiles.medicinesWeight, 'F8 [MW36]', 'C'),
      ]),
    );
  }
  return findings;
}

/// (f) Weight falling without trying, with low appetite or nausea, on an
/// opioid, and very low intake: the 0003 part 4.4 check-in opens (pass it
/// as CheckInInputs.existingAlert).
bool medicineWeightOpensCheckIn({
  required Iterable<String> medicines,
  MedicineWeightAnswers answers = const MedicineWeightAnswers(),
}) {
  final classes = classesOfAll(medicines);
  final onOpioid =
      classes.contains(MedicineClass.opioidPainkiller) || classes.contains(MedicineClass.opioidDependenceTreatment);
  return onOpioid && answers.losingWeightWithoutTrying && answers.lowAppetiteOrNausea && answers.intakeVeryLow;
}

/// Why deficit offers are paused by a medicine.
enum MedicineDeficitPause {
  /// The first [recoveryPauseDays] of an SSRI, methadone or opioid-
  /// dependence treatment (recovery gain is not a target). A default the
  /// person can change.
  recoveryStart,

  /// The person says mirtazapine or a steroid was prescribed for low
  /// appetite or weight loss: the gain is the goal. Cannot be switched off.
  prescribedForLowAppetite,
}

/// The medicine pauses on deficit offers today (medicines-weight.md §3).
///
/// A medicine, or a medicine-linked gain, never starts, raises or speeds
/// up a deficit: nothing here can do anything but pause. [startedOn] maps a
/// typed name to its start-date answer; without one, the recovery pause
/// applies (the more protective reading, C) until the person switches it
/// off ([recoveryPauseOff]). [prescribedForLowAppetite] is the person's
/// answer that mirtazapine or a steroid was prescribed for low appetite or
/// weight loss.
Set<MedicineDeficitPause> medicineDeficitPauses({
  required Iterable<String> medicines,
  required DateTime today,
  Map<String, DateTime> startedOn = const {},
  bool recoveryPauseOff = false,
  bool prescribedForLowAppetite = false,
}) {
  var recovery = false;
  var forAppetite = false;
  for (final medicine in medicines) {
    final classes = classesOf(medicine);
    if (classes.contains(MedicineClass.ssri) || classes.contains(MedicineClass.opioidDependenceTreatment)) {
      final start = startedOn[medicine];
      if (start == null || today.difference(start).inDays < recoveryPauseDays) recovery = true;
    }
    if (classes.contains(MedicineClass.mirtazapine) || classes.contains(MedicineClass.oralSteroid)) {
      forAppetite = forAppetite || prescribedForLowAppetite;
    }
  }
  return {
    if (recovery && !recoveryPauseOff) MedicineDeficitPause.recoveryStart,
    if (forAppetite) MedicineDeficitPause.prescribedForLowAppetite,
  };
}

/// Whether deficit offers are paused by the person's medicines today.
bool deficitOffersPaused({
  required Iterable<String> medicines,
  required DateTime today,
  Map<String, DateTime> startedOn = const {},
  bool recoveryPauseOff = false,
  bool prescribedForLowAppetite = false,
}) => medicineDeficitPauses(
  medicines: medicines,
  today: today,
  startedOn: startedOn,
  recoveryPauseOff: recoveryPauseOff,
  prescribedForLowAppetite: prescribedForLowAppetite,
).isNotEmpty;

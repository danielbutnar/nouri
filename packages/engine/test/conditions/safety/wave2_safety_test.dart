// Cross-checks for the wave-2 safety rules (docs/phases/phase-6b-conditions-
// design.md, slice C): every cited reference exists in its file, the copy
// keeps the 0003 lines, and the rules read no condition approach.
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// The repository root, from packages/engine (where `dart test` runs).
const _root = '../..';

final today = DateTime.utc(2026, 12, 17);

/// One finding from every wave-2 rule that returns findings, so their
/// evidence can be checked.
List<SafetyFinding> _everyFinding() => [
  lithiumFastingFinding(medicines: ['lithium'], fastingDay: true, fluidAllowed: false)!,
  ...memoryFindings(
    answers: const MemoryAnswers(
      coughOrChokeWhenEating: true,
      foodSticksOrPainSwallowing: true,
      newOrWorseConfusion: true,
      forgetsMeals: true,
      lostWeightWithoutTrying: true,
    ),
  ),
  ...medicineWeightFindings(
    medicines: ['pregabalin', 'tramadol'],
    answers: const MedicineWeightAnswers(
      appetiteOrWeightChanged: true,
      wantsToStopOrSkipForWeight: true,
      newLegOrAnkleSwelling: true,
      weightUpQuickly: true,
      breathless: true,
      losingWeightWithoutTrying: true,
      lowAppetiteOrNausea: true,
    ),
  ),
  mecfsDietitianNote(
    reportedChronicPainOrMeCfs: true,
    painOrFatigue: null,
    answers: const DietitianNoteAnswers(restrictiveDiet: true),
  )!,
  mecfsDietitianNote(
    reportedChronicPainOrMeCfs: true,
    painOrFatigue: null,
    answers: const DietitianNoteAnswers(losingWeightWithoutTrying: true),
    weights: [WeightLog(today.subtract(const Duration(days: 30)), 70), WeightLog(today, 64)],
  )!,
  wideningGuard(
    wantsWidening: true,
    edGate: true,
    adultBmi: null,
    under18: false,
    weightOrIntakeFalling: false,
    checkInOpen: false,
    eatingQuestionsAnswered: true,
  ).finding!,
];

const _wave2Keys = [
  SafetyMessages.lithiumFastingAskPrescriber,
  SafetyMessages.lithiumPlanBlocked,
  SafetyMessages.antiseizurePlanBlocked,
  SafetyMessages.swallowingSeeSoon,
  SafetyMessages.confusionSeeSoon,
  SafetyMessages.forgettingMealsWeightLossSeeSoon,
  SafetyMessages.weightNoteGabapentinoid,
  SafetyMessages.weightNoteMethadone,
  SafetyMessages.weightNoteTricyclic,
  SafetyMessages.weightNoteDuloxetine,
  SafetyMessages.weightNoteSsri,
  SafetyMessages.weightNoteMirtazapine,
  SafetyMessages.weightNoteLongTermSteroid,
  SafetyMessages.weightNoteLongTermSteroidAmount,
  SafetyMessages.weightNoteValproate,
  SafetyMessages.medicineStopForWeight,
  SafetyMessages.swellingOnMedicineAskPrescriber,
  SafetyMessages.gainWithSwellingSeeSoon,
  SafetyMessages.swellingBreathlessToday,
  SafetyMessages.weightFallingOnOpioidAskGp,
  SafetyMessages.unintendedLossSeeSoon,
  SafetyMessages.mecfsDietitian,
  SafetyMessages.wideningClinician,
  SafetyMessages.dontChangeMedicineLine,
];

void main() {
  test('every wave-2 finding cites sources whose bracketed refs are in the cited file', () {
    final findings = _everyFinding();
    expect(
      {for (final f in findings) f.ruleId},
      {
        SafetyRuleIds.lithiumDietPlans,
        SafetyRuleIds.memoryRedFlags,
        SafetyRuleIds.medicineWeight,
        SafetyRuleIds.mecfsDietitianNote,
        SafetyRuleIds.arfidWideningGuard,
      },
    );
    final sources = {for (final f in findings) ...f.evidence, ...possibleCausesSources};
    for (final s in sources) {
      expect(s.grade, isIn(['A', 'B', 'C']), reason: '$s');
      final file = File('$_root/${s.file}');
      expect(file.existsSync(), isTrue, reason: '$s');
      final text = file.readAsStringSync();
      for (final m in RegExp(r'\[[A-Z]+\d+[a-z]?\]').allMatches(s.ref)) {
        expect(text, contains(m.group(0)), reason: '$s');
      }
    }
    for (final f in findings) {
      expect(f.evidence, isNotEmpty, reason: f.trigger);
      expect(safetyCopy, contains(f.messageKey), reason: f.trigger);
    }
  });

  test('wave-2 copy: English and Romanian, no number but 112 (and the steroid amount, numbers on only)', () {
    for (final key in _wave2Keys) {
      final copy = safetyCopy[key];
      expect(copy, isNotNull, reason: key);
      expect(copy!.en, isNotEmpty);
      expect(copy.ro, isNotEmpty);
      if (key == SafetyMessages.weightNoteLongTermSteroidAmount) continue;
      for (final text in [copy.en, copy.ro]) {
        final numbers = RegExp(r'\d+').allMatches(text).map((m) => m[0]).toSet();
        expect(numbers.difference({'112'}), isEmpty, reason: text);
      }
    }
  });

  test('wave-2 copy never promises a cure, pushes, diagnoses or advises a medicine change', () {
    const never = [
      'cure',
      'fix your',
      'push through',
      'no pain, no gain',
      'eat earlier to sleep',
      'sleep restriction',
      'time in bed',
      'relapse',
      'reduce the dose',
      'lower the dose',
      'stop taking',
      'switch to',
      'you have',
      'dementia',
      'autism',
      'bipolar',
      'anxiety',
      'insomnia',
    ];
    for (final key in _wave2Keys) {
      final en = safetyCopy[key]!.en.toLowerCase();
      for (final phrase in never) {
        expect(en, isNot(contains(phrase)), reason: '$key: $phrase');
      }
    }
  });

  test('the rule files read no approach, no adaptation and no approach state but the one pain-or-fatigue answer', () {
    const files = [
      'lithium_plans.dart',
      'possible_causes.dart',
      'memory_rules.dart',
      'medicine_weight.dart',
      'pacing_rules.dart',
      'sleep_window.dart',
      'arfid_rules.dart',
    ];
    for (final name in files) {
      final source = File('lib/src/conditions/safety/$name').readAsStringSync();
      final imports = RegExp(r"^import '([^']+)'", multiLine: true).allMatches(source).map((m) => m[1]!).toList();
      for (final path in imports) {
        expect(path, isNot(contains('approaches')), reason: name);
        expect(path, isNot(contains('adaptation')), reason: name);
      }
      if (name != 'pacing_rules.dart') expect(imports, isNot(contains('../approach_state.dart')), reason: name);
      expect(source, isNot(contains('ApproachChoice')), reason: name);
      expect(source, isNot(contains('ApproachRecord')), reason: name);
    }
    expect(
      File('lib/src/conditions/safety/pacing_rules.dart').readAsStringSync(),
      contains("import '../approach_state.dart' show PainOrFatigue;"),
    );
  });

  test('reminders.dart learns no condition: extra quiet windows are plain minute pairs', () {
    final source = File('lib/src/reminders.dart').readAsStringSync();
    expect(source, isNot(contains('conditions/')));
    expect(source, contains('final List<(int, int)> extraQuiet;'));
  });

  group('consent and safety', () {
    test('withdrawal deletes the medicine list: no plan block, note, trigger or deficit pause remains', () {
      const meds = ['lithium', 'pregabalin', 'sertraline', 'methadone', 'valproate'];
      const profile = Profile(medicines: meds, consent: Consent(conditionsAndMedicines: true));
      expect(medicinePlanBlocks(profile.medicines), isNotEmpty);
      expect(deficitOffersPaused(medicines: profile.medicines, today: today), isTrue);
      final withdrawn = profile.withoutConditionsAndMedicines();
      expect(medicinePlanBlocks(withdrawn.medicines, pregabalinForEpilepsy: true), isEmpty);
      expect(medicineWeightNotes(medicines: withdrawn.medicines, today: today, numbersShown: true), isEmpty);
      expect(lithiumFastingFinding(medicines: withdrawn.medicines, fastingDay: true, fluidAllowed: false), isNull);
      expect(deficitOffersPaused(medicines: withdrawn.medicines, today: today), isFalse);
      // Nothing medicine-derived is stored by these rules: they are pure.
      expect(withdrawn.toJson().toString().toLowerCase(), isNot(contains('lithium')));
    });

    test('held worth-checking items are shown when the hold preference goes, never dropped', () {
      const held = WorthCheckingList([
        PossibleCause(id: 'a', level: Urgency.askDoctor, source: PossibleCauseSource.spottedFromLogs),
        PossibleCause(id: 'b', level: Urgency.nutrition, source: PossibleCauseSource.spottedFromLogs),
      ]);
      final released = held.settle(holdOnRequest: false);
      expect(released.showNow, held.held);
      expect(released.list.heldCount, 0);
    });

    test('the dietitian note keys on the reported condition, so it stops when that is deleted', () {
      const profile = Profile(
        conditions: {Condition.chronicPainOrMeCfs},
        consent: Consent(conditionsAndMedicines: true),
      );
      SafetyFinding? note(Profile p) => mecfsDietitianNote(
        reportedChronicPainOrMeCfs: p.conditions.contains(Condition.chronicPainOrMeCfs),
        painOrFatigue: null,
        answers: const DietitianNoteAnswers(houseboundMostDays: true),
      );
      expect(note(profile), isNotNull);
      expect(note(profile.withoutConditionsAndMedicines()), isNull);
    });

    test('symptom rules need no consent: memory red flags still fire after withdrawal', () {
      // They take only the person's taps and weights (0003 part 2.3).
      expect(memoryFindings(answers: const MemoryAnswers(coughOrChokeWhenEating: true)), hasLength(1));
      expect(
        medicineWeightFindings(
          medicines: const [],
          answers: const MedicineWeightAnswers(newLegOrAnkleSwelling: true, breathless: true),
        ),
        hasLength(1),
      );
    });
  });
}

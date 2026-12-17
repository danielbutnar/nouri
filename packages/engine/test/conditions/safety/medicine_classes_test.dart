import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  test('recognises INN, Romanian spellings and brands, folding case and diacritics', () {
    expect(classesOf('Lithium carbonate'), {MedicineClass.lithium, MedicineClass.psychiatric});
    expect(classesOf('LITIU'), contains(MedicineClass.lithium));
    expect(classesOf('Priadel 400mg'), contains(MedicineClass.lithium));
    expect(classesOf('Olanzapină 10 mg'), {MedicineClass.antipsychotic, MedicineClass.psychiatric});
    expect(classesOf('Zyprexa'), contains(MedicineClass.antipsychotic));
    expect(classesOf('clozapine'), contains(MedicineClass.antipsychotic));
    expect(classesOf('Leponex'), contains(MedicineClass.antipsychotic));
    expect(classesOf('quetiapină XR'), contains(MedicineClass.antipsychotic));
    expect(classesOf('Metilfenidat'), {MedicineClass.stimulant});
    expect(classesOf('Concerta 36 mg'), {MedicineClass.stimulant});
    expect(classesOf('Elvanse'), {MedicineClass.stimulant});
    expect(classesOf('dexamfetamine'), {MedicineClass.stimulant});
    expect(classesOf('Mirtazapină'), {
      MedicineClass.mirtazapine,
      MedicineClass.antidepressant,
      MedicineClass.psychiatric,
    });
    expect(classesOf('Sertralina'), contains(MedicineClass.psychiatric));
    expect(classesOf('escitalopram'), contains(MedicineClass.antidepressant));
  });

  test('stimulants are not "psychiatric" for the appetite rule; other medicines have no class', () {
    expect(classesOf('Ritalin'), isNot(contains(MedicineClass.psychiatric)));
    expect(classesOf('metformin'), isEmpty);
    expect(classesOf('levothyroxine'), isEmpty);
    expect(classesOf('concert tickets'), isEmpty);
    expect(classesOf(''), isEmpty);
  });

  test('classes of a list', () {
    expect(classesOfAll(['metformin', 'lithium', 'Ritalin']), {
      MedicineClass.lithium,
      MedicineClass.psychiatric,
      MedicineClass.stimulant,
    });
  });

  test('clozapine and olanzapine are marked', () {
    expect(isClozapineOrOlanzapine('Clozapină'), isTrue);
    expect(isClozapineOrOlanzapine('olanzapine'), isTrue);
    expect(isClozapineOrOlanzapine('quetiapine'), isFalse);
  });

  test('quitting smoking on clozapine or olanzapine: tell the prescriber', () {
    final note = quitSmokingPrescriberNote(quitting: true, medicines: ['Leponex 100 mg']);
    expect(note, isNotNull);
    expect(note!.level, Urgency.askDoctor);
    expect(note.ruleId, SafetyRuleIds.quitSmokingAntipsychoticNote);
    expect(note.messageKey, SafetyMessages.quitSmokingTellPrescriber);
    expect(quitSmokingPrescriberNote(quitting: false, medicines: ['olanzapine']), isNull);
    expect(quitSmokingPrescriberNote(quitting: true, medicines: ['quetiapine']), isNull);
    expect(quitSmokingPrescriberNote(quitting: true, medicines: const []), isNull);
  });

  test(
    'wave-2 classes: gabapentinoids, opioids, tricyclics, SSRIs, mirtazapine, duloxetine, steroids, antiseizure',
    () {
      expect(classesOf('Pregabalină 75 mg'), {MedicineClass.gabapentinoid});
      expect(classesOf('Lyrica'), {MedicineClass.gabapentinoid});
      expect(classesOf('Neurontin'), {MedicineClass.gabapentinoid});
      expect(classesOf('Tramadol'), {MedicineClass.opioidPainkiller});
      expect(classesOf('Oxycontin'), {MedicineClass.opioidPainkiller});
      expect(classesOf('morfină'), {MedicineClass.opioidPainkiller});
      expect(classesOf('Metadonă'), {MedicineClass.opioidDependenceTreatment});
      expect(classesOf('Suboxone'), {MedicineClass.opioidDependenceTreatment});
      expect(isMethadone('methadone'), isTrue);
      expect(isMethadone('buprenorphine'), isFalse);
      expect(classesOf('Amitriptilină'), containsAll([MedicineClass.tricyclic, MedicineClass.antidepressant]));
      expect(classesOf('dosulepin'), {
        MedicineClass.tricyclic,
        MedicineClass.antidepressant,
        MedicineClass.psychiatric,
      });
      expect(classesOf('Sertralina'), containsAll([MedicineClass.ssri, MedicineClass.antidepressant]));
      expect(classesOf('Remeron'), containsAll([MedicineClass.mirtazapine, MedicineClass.psychiatric]));
      expect(classesOf('Cymbalta'), containsAll([MedicineClass.duloxetine, MedicineClass.antidepressant]));
      expect(classesOf('Prednison'), {MedicineClass.oralSteroid});
      expect(classesOf('Medrol 16 mg'), {MedicineClass.oralSteroid});
      expect(classesOf('Depakine Chrono'), {MedicineClass.valproate});
      expect(classesOf('acid valproic'), {MedicineClass.valproate});
      expect(classesOf('Lamictal'), {MedicineClass.lamotrigine});
    },
  );

  test('wave-2 classes leave the psychiatric row as it was', () {
    for (final name in ['pregabalin', 'tramadol', 'methadone', 'prednisone', 'valproate', 'lamotrigine']) {
      expect(classesOf(name), isNot(contains(MedicineClass.psychiatric)), reason: name);
    }
    // Inhaled and skin steroids are not oral steroids.
    expect(classesOf('budesonide inhaler'), isEmpty);
    expect(classesOf('hydrocortisone cream'), isEmpty);
    expect(weightChangingClasses, isNot(contains(MedicineClass.psychiatric)));
    expect(weightChangingClasses, hasLength(10));
  });
}

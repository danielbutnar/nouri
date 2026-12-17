import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('medicineClasses: INN and brands, folded, whole words', () {
    final cases = {
      'Clozapină 100 mg': MedicineClass.clozapine,
      'LEPONEX': MedicineClass.clozapine,
      'Zyprexa': MedicineClass.olanzapine,
      'olanzapină': MedicineClass.olanzapine,
      'Carbonat de litiu': MedicineClass.lithium,
      'Priadel 400': MedicineClass.lithium,
      'Teofilină': MedicineClass.theophylline,
      'Miofilin': MedicineClass.theophylline,
      'Fevarin': MedicineClass.fluvoxamine,
      'fluvoxamină': MedicineClass.fluvoxamine,
      'Ciprinol': MedicineClass.ciprofloxacin,
      'ciprofloxacină 500': MedicineClass.ciprofloxacin,
      'Euthyrox 75': MedicineClass.levothyroxine,
      'L-Thyroxin': MedicineClass.levothyroxine,
      'Levotiroxină sodică': MedicineClass.levothyroxine,
      'Acid alendronic': MedicineClass.bisphosphonate,
      'Fosamax': MedicineClass.bisphosphonate,
      'Nardil': MedicineClass.maoiIrreversible,
      'tranilcipromină': MedicineClass.maoiIrreversible,
      'Azilect': MedicineClass.maoiIrreversible,
      'Moclobemidă': MedicineClass.maoiReversible,
      'Aurorix 150': MedicineClass.maoiReversible,
      'Ritalin': MedicineClass.stimulant,
      'Elvanse': MedicineClass.stimulant,
      'metilfenidat': MedicineClass.stimulant,
      'Insulină glargină': MedicineClass.insulin,
      'NovoRapid': MedicineClass.insulin,
      'Lantus SoloStar': MedicineClass.insulin,
      'Diaprel MR': MedicineClass.sulfonylurea,
      'glimepiridă': MedicineClass.sulfonylurea,
      'Amaryl': MedicineClass.sulfonylurea,
    };

    for (final MapEntry(key: name, value: cls) in cases.entries) {
      test(name, () => expect(medicineClasses([name]), {cls}));
    }

    test('unknown names and substrings give nothing', () {
      expect(medicineClasses(['metformin', 'Concor 5', 'vitamin D']), isEmpty);
      expect(medicineClasses(['ciprofloxacinx']), isEmpty);
      // Phase 6's prefix stem "lithium" now matches "lithiums": the union of
      // both matchers is a tightening (phase 8 merge).
      expect(medicineClasses(['lithiums']), {MedicineClass.lithium});
      // Whole words only for the phase 8 classes: no cyproheptadine, no
      // magnesium aspartate.
      expect(medicineClasses(['ciproheptadina', 'aspartat de magneziu']), isEmpty);
      expect(medicineClasses(const []), isEmpty);
    });

    test('several medicines give several classes', () {
      expect(medicineClasses(['Leponex', 'Fevarin', 'Lantus']), {
        MedicineClass.clozapine,
        MedicineClass.fluvoxamine,
        MedicineClass.insulin,
      });
    });
  });

  group('known or not', () {
    test('known only with consent and a list or "No medicines"', () {
      const consent = Consent(conditionsAndMedicines: true);
      expect(medicinesKnown(const Profile(consent: consent, noMedicines: true)), isTrue);
      expect(medicinesKnown(const Profile(consent: consent, medicines: ['x'])), isTrue);
      expect(medicinesKnown(const Profile(consent: consent)), isFalse);
      expect(medicinesKnown(const Profile(noMedicines: true)), isFalse);
      final withdrawn = const Profile(consent: consent, medicines: ['Leponex']).withoutConditionsAndMedicines();
      expect(medicinesKnown(withdrawn), isFalse, reason: 'an emptied list is not "none"');
    });

    test('a "yes" answer stands for each of the four; moclobemide gets every MAO-inhibitor rule', () {
      expect(effectiveMedicineClasses(Profile.empty, answer: CaffeineMedicineAnswer.yes), answeredYesClasses);
      expect(effectiveMedicineClasses(Profile.empty, answer: CaffeineMedicineAnswer.noneOfThese), isEmpty);
      expect(maoiClasses, containsAll({MedicineClass.maoiIrreversible, MedicineClass.maoiReversible}));
      expect(doctorFirstClasses, {MedicineClass.clozapine, MedicineClass.lithium, MedicineClass.theophylline});
    });

    test('typed medicines are ignored without consent', () {
      const p = Profile(medicines: ['Leponex']);
      expect(effectiveMedicineClasses(p), isEmpty);
    });
  });

  group('recognised for caffeine (phase 6 classes do not count)', () {
    const consent = Consent(conditionsAndMedicines: true);
    test('a name only phase 6 knows is not recognised, so the one-tap question is still asked', () {
      // "lityum" is no spelling either table knows; sertraline is phase 6's.
      const p = Profile(consent: consent, medicines: ['lityum și sertralină']);
      expect(medicineClassesOf('lityum și sertralină'), contains(MedicineClass.antidepressant));
      expect(allMedicinesRecognised(p), isFalse);
      expect(allMedicinesRecognised(const Profile(consent: consent, medicines: ['Sertralină 50'])), isFalse);
      expect(allMedicinesRecognised(const Profile(consent: consent, medicines: ['quetiapine'])), isFalse);
      final access = CutDownAccess.of(
        profile: const Profile(consent: consent, medicines: ['lityum și sertralină']),
        gates: SafetyGates.of(const Profile(consent: consent), DateTime(2026, 12, 17)),
        kind: CutDownKind.caffeine,
        bingeScreen: BingeScreen.notAvailable,
        lostControlDates: const [],
        doctorKnows: false,
        today: DateTime(2026, 12, 17),
      );
      expect(access.asksMedicineQuestion, isTrue);
      expect(access.form, CutDownForm.waitsForDoctor);
    });

    test("a misspelling phase 6's stems know is recognised, and acted on", () {
      const p = Profile(consent: consent, medicines: ['Litium 300']);
      expect(allMedicinesRecognised(p), isTrue);
      expect(effectiveMedicineClasses(p), contains(MedicineClass.lithium));
    });
  });
}

import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('medicineClasses: INN and brands, folded, whole words', () {
    final cases = {
      'Clozapină 100 mg': CutDownMedicine.clozapine,
      'LEPONEX': CutDownMedicine.clozapine,
      'Zyprexa': CutDownMedicine.olanzapine,
      'olanzapină': CutDownMedicine.olanzapine,
      'Carbonat de litiu': CutDownMedicine.lithium,
      'Priadel 400': CutDownMedicine.lithium,
      'Teofilină': CutDownMedicine.theophylline,
      'Miofilin': CutDownMedicine.theophylline,
      'Fevarin': CutDownMedicine.fluvoxamine,
      'fluvoxamină': CutDownMedicine.fluvoxamine,
      'Ciprinol': CutDownMedicine.ciprofloxacin,
      'ciprofloxacină 500': CutDownMedicine.ciprofloxacin,
      'Euthyrox 75': CutDownMedicine.levothyroxine,
      'L-Thyroxin': CutDownMedicine.levothyroxine,
      'Levotiroxină sodică': CutDownMedicine.levothyroxine,
      'Acid alendronic': CutDownMedicine.bisphosphonate,
      'Fosamax': CutDownMedicine.bisphosphonate,
      'Nardil': CutDownMedicine.maoiIrreversible,
      'tranilcipromină': CutDownMedicine.maoiIrreversible,
      'Azilect': CutDownMedicine.maoiIrreversible,
      'Moclobemidă': CutDownMedicine.maoiReversible,
      'Aurorix 150': CutDownMedicine.maoiReversible,
      'Ritalin': CutDownMedicine.stimulant,
      'Elvanse': CutDownMedicine.stimulant,
      'metilfenidat': CutDownMedicine.stimulant,
      'Insulină glargină': CutDownMedicine.insulin,
      'NovoRapid': CutDownMedicine.insulin,
      'Lantus SoloStar': CutDownMedicine.insulin,
      'Diaprel MR': CutDownMedicine.sulfonylurea,
      'glimepiridă': CutDownMedicine.sulfonylurea,
      'Amaryl': CutDownMedicine.sulfonylurea,
    };

    for (final MapEntry(key: name, value: cls) in cases.entries) {
      test(name, () => expect(medicineClasses([name]), {cls}));
    }

    test('unknown names and substrings give nothing', () {
      expect(medicineClasses(['metformin', 'Concor 5', 'vitamin D']), isEmpty);
      expect(medicineClasses(['ciprofloxacinx', 'lithiums']), isEmpty);
      expect(medicineClasses(const []), isEmpty);
    });

    test('several medicines give several classes', () {
      expect(medicineClasses(['Leponex', 'Fevarin', 'Lantus']), {
        CutDownMedicine.clozapine,
        CutDownMedicine.fluvoxamine,
        CutDownMedicine.insulin,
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
      expect(maoiClasses, containsAll({CutDownMedicine.maoiIrreversible, CutDownMedicine.maoiReversible}));
      expect(doctorFirstClasses, {CutDownMedicine.clozapine, CutDownMedicine.lithium, CutDownMedicine.theophylline});
    });

    test('typed medicines are ignored without consent', () {
      const p = Profile(medicines: ['Leponex']);
      expect(effectiveMedicineClasses(p), isEmpty);
    });
  });
}

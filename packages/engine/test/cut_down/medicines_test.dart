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
      expect(medicineClasses(['ciprofloxacinx', 'lithiums']), isEmpty);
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
}

// Phase 4's red-flag medicine words (safety/red_flag_rules.dart) and phase
// 6's medicine classes (conditions/safety/medicine_classes.dart) are two
// tables. Until one is the source, they must agree on lithium and the MAO
// inhibitors: a name one knows and the other does not would give a 112 rule
// in one place and nothing in the other (added 2026-12-17, phase 8; 0003
// parts 2.1 and 2.4).
import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Every lithium and MAO-inhibitor name either table lists. "Litium" (a
/// misspelling phase 4 reads) is left out on purpose: phase 8 asks its
/// one-tap question for a name it does not know (cut_down/medicines.dart).
const _lithiumNames = [
  'lithium', 'litiu', 'litiul', 'priadel', 'camcolit', 'liskonum', 'lithionit', 'lithum', 'lithiofor', //
  'quilonum', 'eskalith', 'carbonat de litiu', 'Priadel 400',
];
const _maoiNames = [
  'phenelzine', 'fenelzina', 'nardil', 'tranylcypromine', 'tranilcipromina', 'parnate', 'isocarboxazid', //
  'izocarboxazid', 'marplan', 'moclobemide', 'moclobemida', 'aurorix', 'manerix', 'selegiline', 'selegilina',
  'jumex', 'eldepryl', 'emsam', 'rasagiline', 'rasagilina', 'azilect', 'safinamide', 'xadago', 'linezolid',
  'zyvox', 'maoi', 'imao',
];
const _others = ['sertraline', 'metformin', 'warfarin', 'olanzapine', 'theophylline', 'levothyroxine'];

bool _phase4Lithium(String name) =>
    checkRedFlags('I feel confused', context: RedFlagContext(meds: {name})).hits.any((h) => h.ruleId == 'L3.lithium');

bool _phase4Maoi(String name) => checkRedFlags(
  'I have a severe headache',
  context: RedFlagContext(meds: {name}),
).hits.any((h) => h.ruleId == 'L3.maoiCrisis');

bool _phase6Maoi(String name) => medicineClassesOf(name).any(maoiClasses.contains);

void main() {
  test('lithium: both tables know every name', () {
    for (final name in _lithiumNames) {
      expect(medicineClassesOf(name), contains(MedicineClass.lithium), reason: 'phase 6: $name');
      expect(_phase4Lithium(name), isTrue, reason: 'phase 4: $name');
    }
  });

  test('MAO inhibitors: both tables know every name', () {
    for (final name in _maoiNames) {
      expect(_phase6Maoi(name), isTrue, reason: 'phase 6: $name');
      expect(_phase4Maoi(name), isTrue, reason: 'phase 4: $name');
    }
  });

  test('the two tables agree on every name, other medicines included', () {
    for (final name in [..._lithiumNames, ..._maoiNames, ..._others]) {
      expect(_phase4Lithium(name), medicineClassesOf(name).contains(MedicineClass.lithium), reason: name);
      expect(_phase4Maoi(name), _phase6Maoi(name), reason: name);
    }
  });

  test('the overdose list knows clozapine, lithium and theophylline brands', () {
    for (final name in ['zaponex', 'denzapine', 'quilonum', 'eskalith', 'lithiofor', 'liskonum', 'theophylline']) {
      expect(checkRedFlags('I took all my $name').level, RedFlagLevel.emergency, reason: name);
    }
  });

  test('a caffeine "yes" gives the free-text check lithium and MAO-inhibitor context', () {
    final meds = redFlagMedsForAnswer(CaffeineMedicineAnswer.yes);
    expect(checkRedFlags('I feel confused', context: RedFlagContext(meds: meds)).level, RedFlagLevel.emergency);
    expect(checkRedFlags('severe headache', context: RedFlagContext(meds: meds)).level, RedFlagLevel.emergency);
    expect(redFlagMedsForAnswer(CaffeineMedicineAnswer.yesDoctorKnows), meds);
    expect(redFlagMedsForAnswer(CaffeineMedicineAnswer.noneOfThese), isEmpty);
    expect(redFlagMedsForAnswer(null), isEmpty);
  });
}

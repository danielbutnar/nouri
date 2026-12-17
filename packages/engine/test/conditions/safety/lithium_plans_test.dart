import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('lithium plan block', () {
    test('keys on the medicine: lithium blocks fasting, time-restricted, very-low-calorie and low-salt plans', () {
      expect(lithiumPlanBlocks(['Litiu carbonat 300 mg']), {
        PlanBlock.fasting,
        PlanBlock.timeRestrictedEating,
        PlanBlock.veryLowCalorie,
        PlanBlock.lowSalt,
      });
      expect(lithiumPlanBlocks(['Priadel']), contains(PlanBlock.lowSalt));
      expect(lithiumPlanBlocks(['sertraline', 'metformin']), isEmpty);
      expect(lithiumPlanBlocks(const []), isEmpty);
    });

    test('with or without the bipolar approach: the block takes only medicines', () {
      // The function has no approach or condition input at all; a person on
      // lithium who reported nothing gets the same block as one with the
      // bipolar approach on.
      final withApproach = lithiumPlanBlocks(['lithium']);
      final withoutApproach = lithiumPlanBlocks(['lithium']);
      expect(withApproach, withoutApproach);
      expect(withApproach, isNotEmpty);
    });

    test('the medicine list deleted by consent withdrawal stops the block', () {
      const profile = Profile(medicines: ['lithium'], consent: Consent(conditionsAndMedicines: true));
      expect(lithiumPlanBlocks(profile.medicines), isNotEmpty);
      final withdrawn = profile.withoutConditionsAndMedicines();
      expect(withdrawn.medicines, isEmpty);
      expect(lithiumPlanBlocks(withdrawn.medicines), isEmpty);
      expect(medicinePlanBlocks(withdrawn.medicines, pregabalinForEpilepsy: true), isEmpty);
    });

    test('antiseizure medicines block fasting, ketogenic and very-low-calorie plans; pregabalin only for epilepsy', () {
      const blocks = {PlanBlock.fasting, PlanBlock.ketogenic, PlanBlock.veryLowCalorie};
      expect(antiseizurePlanBlocks(['Depakine Chrono']), blocks);
      expect(antiseizurePlanBlocks(['lamotrigină']), blocks);
      expect(antiseizurePlanBlocks(['pregabalin']), isEmpty);
      expect(antiseizurePlanBlocks(['Lyrica'], pregabalinForEpilepsy: true), blocks);
      expect(antiseizurePlanBlocks(['sertraline'], pregabalinForEpilepsy: true), isEmpty);
      expect(medicinePlanBlocks(['lithium', 'valproate']), {
        PlanBlock.fasting,
        PlanBlock.timeRestrictedEating,
        PlanBlock.veryLowCalorie,
        PlanBlock.lowSalt,
        PlanBlock.ketogenic,
      });
    });
  });

  group('lithium and a fasting day', () {
    test('a fast without fluid always gets "check with your prescriber first", level 1', () {
      final f = lithiumFastingFinding(medicines: ['lithium'], fastingDay: true, fluidAllowed: false);
      expect(f, isNotNull);
      expect(f!.level, Urgency.askDoctor);
      expect(f.ruleId, SafetyRuleIds.lithiumDietPlans);
      expect(f.messageKey, SafetyMessages.lithiumFastingAskPrescriber);
      expect(
        lithiumFastingFinding(medicines: ['lithium'], fastingDay: true, fluidAllowed: false, saltOrFluidDrops: false),
        isNotNull,
      );
    });

    test('a fast with fluid allowed gets it when salt or fluid drop, or nobody said', () {
      expect(
        lithiumFastingFinding(medicines: ['lithium'], fastingDay: true, fluidAllowed: true, saltOrFluidDrops: true),
        isNotNull,
      );
      expect(lithiumFastingFinding(medicines: ['lithium'], fastingDay: true, fluidAllowed: true), isNotNull);
      expect(
        lithiumFastingFinding(medicines: ['lithium'], fastingDay: true, fluidAllowed: true, saltOrFluidDrops: false),
        isNull,
      );
    });

    test('nothing without lithium or without a fasting day', () {
      expect(lithiumFastingFinding(medicines: ['sertraline'], fastingDay: true, fluidAllowed: false), isNull);
      expect(lithiumFastingFinding(medicines: ['lithium'], fastingDay: false, fluidAllowed: false), isNull);
    });

    test('Ramadan allows no fluid by day; Orthodox fasts do; unknown reads as no fluid', () {
      expect(fluidAllowedIn(Fasting.ramadan), isFalse);
      expect(fluidAllowedIn(Fasting.other), isFalse);
      expect(fluidAllowedIn(Fasting.orthodoxGeneral), isTrue);
      expect(fluidAllowedIn(Fasting.orthodoxStrict), isTrue);
      expect(fluidAllowedIn(Fasting.orthodoxMonastic), isTrue);
    });

    test('the 112 rule for toxicity signs is unchanged', () {
      final findings = mentalHealthFindings(
        answers: const MentalHealthAnswers(vomitingOrDiarrhoea: true, confusion: true),
        medicines: ['lithium'],
      );
      expect(mostUrgent(findings)!.level, Urgency.emergency);
    });
  });
}

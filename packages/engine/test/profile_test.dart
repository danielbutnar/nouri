import 'package:engine/engine.dart';
import 'package:test/test.dart';

final today = DateTime.utc(2026, 12, 16);

EatingScreen screen({
  bool positive = false,
  EatingDisorderHistory history = EatingDisorderHistory.no,
  bool arfid = false,
}) => EatingScreen(takenOn: today, positive: positive, history: history, restrictsForOtherReasons: arfid);

/// An adult man, 180 cm and 80 kg, screened negative.
Profile adult({
  DateTime? birthDate,
  Sex sex = Sex.male,
  double? height = 180,
  double? weight = 80,
  EatingScreen? eating,
}) => Profile(
  birthDate: birthDate ?? DateTime.utc(1990, 5, 1),
  sex: sex,
  heightCm: height,
  weightKg: weight,
  eatingScreen: eating ?? screen(),
);

void main() {
  group('age', () {
    test('counts whole years, turning on the birthday', () {
      expect(ageOn(DateTime.utc(2010, 12, 16), today), 16);
      expect(ageOn(DateTime.utc(2010, 12, 17), today), 15);
      expect(ageOn(DateTime.utc(2008, 2, 29), DateTime.utc(2026, 2, 28)), 17);
      expect(ageOn(DateTime.utc(2008, 2, 29), DateTime.utc(2026, 3, 1)), 18);
    });

    test('under 16 may not use Nouri; the day they turn 16 they may', () {
      expect(SafetyGates.of(adult(birthDate: DateTime.utc(2010, 12, 17)), today).mayUse, isFalse);
      final sixteen = SafetyGates.of(adult(birthDate: DateTime.utc(2010, 12, 16)), today);
      expect(sixteen.mayUse, isTrue);
      expect(sixteen.ageGroup, AgeGroup.minor);
    });

    test('16 and 17: numbers locked off, no weight loss, at most 1 reminder', () {
      final gates = SafetyGates.of(adult(birthDate: DateTime.utc(2009, 1, 1)), today);
      expect(gates.numbersLocks, {NumbersLock.age});
      expect(gates.numbersShown(true), isFalse);
      expect(gates.deficitBlocks, contains(DeficitBlock.age));
      expect(gates.allowedGoals({Goal.loseWeight, Goal.strength}), {Goal.strength});
      expect(gates.maxReminders, 1);
    });

    test('65 and over are older adults', () {
      expect(SafetyGates.of(adult(birthDate: DateTime.utc(1961, 12, 16)), today).ageGroup, AgeGroup.older);
      expect(SafetyGates.of(adult(birthDate: DateTime.utc(1961, 12, 17)), today).ageGroup, AgeGroup.adult);
    });
  });

  group('a screened adult', () {
    final gates = SafetyGates.of(adult(), today);

    test('may choose numbers and a weight-loss goal, and up to 3 reminders', () {
      expect(gates.numbersAllowed, isTrue);
      expect(gates.numbersShown(true), isTrue);
      expect(gates.numbersShown(false), isFalse);
      expect(gates.weightLossAllowed, isTrue);
      expect(gates.maxReminders, 3);
      expect(gates.suggestGp, isFalse);
    });
  });

  group('eating questions (0003 part 4.1)', () {
    test('SCOFF is positive at 2 or more yes, exactly as published', () {
      expect(scoffPositive([false, false, false, false, false]), isFalse);
      expect(scoffPositive([true, false, false, false, false]), isFalse);
      expect(scoffPositive([true, false, false, false, true]), isTrue);
      expect(() => scoffPositive([true]), throwsArgumentError);
      expect(scoffQuestions[2], contains('about 6.35 kg (one stone)'));
    });

    for (final (label, eating) in [
      ('a positive screen', screen(positive: true)),
      ('an eating-disorder history', screen(history: EatingDisorderHistory.yes)),
      ('"rather not say"', screen(history: EatingDisorderHistory.ratherNotSay)),
    ]) {
      test('$label locks numbers off, blocks weight loss and caps reminders', () {
        final gates = SafetyGates.of(adult(eating: eating), today);
        expect(gates.numbersLocks, {NumbersLock.eatingAnswers});
        expect(gates.numbersShown(true), isFalse);
        expect(gates.deficitBlocks, {DeficitBlock.eatingAnswers});
        // A GP note for a positive screen or a history, not for declining to say (0003 4.1).
        expect(gates.suggestGp, eating.history != EatingDisorderHistory.ratherNotSay);
        expect(gates.maxReminders, 1);
      });
    }

    test('not yet screened: numbers and weight loss stay off', () {
      final gates = SafetyGates.of(Profile(birthDate: DateTime.utc(1990), heightCm: 180, weightKg: 80), today);
      expect(gates.numbersLocks, {NumbersLock.notScreened});
      expect(gates.deficitBlocks, {DeficitBlock.notScreened});
      expect(gates.suggestGp, isFalse);
      // Declining asks for no reason and is not the eating-disorder gate (0003 4.1, 0012).
      expect(gates.maxReminders, 3);
    });

    test('the restriction (ARFID) question is a gate for the check-in, nothing else', () {
      final gates = SafetyGates.of(adult(eating: screen(arfid: true)), today);
      expect(gates.checkInOnFallingIntake, isTrue);
      expect(gates.numbersAllowed, isTrue);
    });

    test('a retake never relaxes the protections', () {
      final first = screen(positive: true, history: EatingDisorderHistory.ratherNotSay, arfid: true);
      final again = first.retake(
        on: DateTime.utc(2027, 3, 16),
        positive: false,
        history: EatingDisorderHistory.no,
        restrictsForOtherReasons: false,
      );
      expect(again.positive, isTrue);
      expect(again.history, EatingDisorderHistory.ratherNotSay);
      expect(again.restrictsForOtherReasons, isTrue);
      expect(again.takenOn, DateTime.utc(2027, 3, 16));
      expect(
        screen().retake(on: today, positive: true, history: EatingDisorderHistory.yes, restrictsForOtherReasons: false),
        screen(positive: true, history: EatingDisorderHistory.yes),
      );
    });
  });

  group('a reported binge-eating disorder (0003 4.1–4.3; conditions README §3.6)', () {
    Profile bed({EatingScreen? eating, bool consent = true}) => adult(eating: eating).copyWith(
      conditions: {Condition.bingeEating},
      consent: Consent(conditionsAndMedicines: consent),
    );

    test('forces numbers off, blocks a deficit and suggests a GP, even with a negative screen', () {
      final gates = SafetyGates.of(bed(), today);
      expect(gates.numbersLocks, {NumbersLock.eatingAnswers});
      expect(gates.numbersAllowed, isFalse);
      expect(gates.numbersShown(true), isFalse);
      expect(gates.deficitBlocks, {DeficitBlock.eatingAnswers});
      expect(gates.weightLossAllowed, isFalse);
      expect(gates.allowedGoals({Goal.loseWeight, Goal.everydayHealth}), {Goal.everydayHealth});
      expect(gates.suggestGp, isTrue);
      expect(gates.maxReminders, 1);
    });

    test('holds before the screen too, alongside "not screened"', () {
      final gates = SafetyGates.of(
        Profile(birthDate: DateTime.utc(1990), heightCm: 180, weightKg: 80, conditions: {Condition.bingeEating}),
        today,
      );
      expect(gates.numbersLocks, {NumbersLock.eatingAnswers, NumbersLock.notScreened});
      expect(gates.deficitBlocks, {DeficitBlock.eatingAnswers, DeficitBlock.notScreened});
      expect(gates.suggestGp, isTrue);
    });

    test('cannot be undone while it is reported: no choice, retake or other answer lifts it', () {
      final retaken = screen().retake(
        on: DateTime.utc(2027, 3, 16),
        positive: false,
        history: EatingDisorderHistory.no,
        restrictsForOtherReasons: false,
      );
      for (final profile in [
        bed(),
        bed(eating: retaken),
        // The app's withdrawal path (ProfileController.save).
        bed().copyWith(consent: const Consent()).withoutConditionsAndMedicines(),
        bed().copyWith(goals: {Goal.loseWeight}),
        bed().copyWith(conditions: {Condition.bingeEating, Condition.adhd, Condition.depression}),
      ]) {
        final gates = SafetyGates.of(profile, today);
        expect(gates.numbersShown(true), isFalse);
        expect(gates.weightLossAllowed, isFalse);
        expect(gates.suggestGp, isTrue);
      }
    });

    test('withdrawing the conditions consent deletes the report but keeps its protections', () {
      final withdrawn = bed(eating: screen()).copyWith(consent: const Consent()).withoutConditionsAndMedicines();
      expect(withdrawn.conditions, isEmpty);
      expect(withdrawn.eatingProtectionsKept, isTrue);
      final gates = SafetyGates.of(withdrawn, today);
      expect(gates.numbersLocks, {NumbersLock.eatingAnswers});
      expect(gates.deficitBlocks, {DeficitBlock.eatingAnswers});
      expect(gates.suggestGp, isTrue);
      expect(gates.maxReminders, 1);
      // Stored and read back, and kept through consent given again.
      final again = Profile.fromJson(withdrawn.toJson()).copyWith(consent: const Consent(conditionsAndMedicines: true));
      expect(again.eatingProtectionsKept, isTrue);
      expect(SafetyGates.of(again, today).weightLossAllowed, isFalse);
      // Nothing is kept without a reported binge-eating disorder.
      final other = adult().copyWith(conditions: {Condition.adhd}).withoutConditionsAndMedicines();
      expect(other.eatingProtectionsKept, isFalse);
      expect(other.toJson().containsKey('eatingProtectionsKept'), isFalse);
    });

    test('a second save with consent off keeps the protections (verify round 4)', () {
      final withdrawn = bed().copyWith(consent: const Consent()).withoutConditionsAndMedicines();
      // ProfileController.save runs this on every save while consent is off;
      // by then the conditions are already empty.
      final resaved = withdrawn.copyWith(goals: {Goal.loseWeight}).withoutConditionsAndMedicines();
      expect(resaved.eatingProtectionsKept, isTrue);
      final gates = SafetyGates.of(resaved, today);
      expect(gates.numbersAllowed, isFalse);
      expect(gates.weightLossAllowed, isFalse);
      expect(gates.suggestGp, isTrue);
    });

    test('unticking it after setup keeps the protections, also through a later withdrawal (verify round 4)', () {
      final done = bed().copyWith(completedOn: today);
      final unticked = done.copyWith(conditions: const {}).keepingEatingProtectionsOver(done);
      expect(unticked.conditions, isEmpty);
      expect(unticked.eatingProtectionsKept, isTrue);
      var gates = SafetyGates.of(unticked, today);
      expect(gates.numbersAllowed, isFalse);
      expect(gates.weightLossAllowed, isFalse);
      expect(gates.maxReminders, 1);
      expect(gates.suggestGp, isTrue);
      // Untick first, then withdraw consent: still kept.
      final withdrawn = unticked.copyWith(consent: const Consent()).withoutConditionsAndMedicines();
      expect(withdrawn.eatingProtectionsKept, isTrue);
      gates = SafetyGates.of(withdrawn, today);
      expect(gates.numbersAllowed, isFalse);
      expect(gates.weightLossAllowed, isFalse);
      // During setup a mis-tap is corrected, as for a retake.
      final inSetup = bed().copyWith(conditions: const {}).keepingEatingProtectionsOver(bed());
      expect(inSetup.eatingProtectionsKept, isFalse);
      expect(SafetyGates.of(inSetup, today).numbersAllowed, isTrue);
      // Nothing changes when binge eating was never reported.
      final adhd = adult().copyWith(conditions: {Condition.adhd}, completedOn: today);
      expect(adhd.copyWith(conditions: const {}).keepingEatingProtectionsOver(adhd).eatingProtectionsKept, isFalse);
    });

    test('only stops once it is no longer reported (the raw answers, as during setup)', () {
      final gates = SafetyGates.of(bed().copyWith(conditions: {Condition.adhd}), today);
      expect(gates.numbersAllowed, isTrue);
      expect(gates.weightLossAllowed, isTrue);
      expect(gates.suggestGp, isFalse);
    });

    test('other reported conditions do not lock anything', () {
      for (final condition in Condition.values.where((c) => c != Condition.bingeEating)) {
        final gates = SafetyGates.of(adult().copyWith(conditions: {condition}), today);
        expect(gates.numbersAllowed, isTrue, reason: condition.name);
        expect(gates.weightLossAllowed, isTrue, reason: condition.name);
      }
    });
  });

  group('body and life stage (0003 parts 4.2 and 5)', () {
    test('BMI under 18.5 blocks weight loss, without locking numbers', () {
      final gates = SafetyGates.of(adult(height: 180, weight: 59), today);
      expect(bodyMassIndex(180, 59), lessThan(lowBmi));
      expect(gates.deficitBlocks, {DeficitBlock.lowBodyWeight});
      expect(gates.numbersAllowed, isTrue);
      expect(SafetyGates.of(adult(height: 180, weight: 60), today).weightLossAllowed, isTrue);
    });

    test('no height or weight: weight loss cannot be checked, so it is off', () {
      expect(SafetyGates.of(adult(weight: null), today).deficitBlocks, {DeficitBlock.noBodySize});
    });

    test('pregnancy and breastfeeding block weight loss; trying to conceive does not', () {
      Set<DeficitBlock> blocks(Pregnancy p) =>
          SafetyGates.of(adult(sex: Sex.female).copyWith(pregnancy: p), today).deficitBlocks;
      expect(blocks(Pregnancy.pregnant), {DeficitBlock.pregnancy});
      expect(blocks(Pregnancy.breastfeeding), {DeficitBlock.breastfeeding});
      expect(blocks(Pregnancy.tryingToConceive), isEmpty);
      expect(blocks(Pregnancy.none), isEmpty);
    });

    test('pregnancy is asked of everyone not male at birth', () {
      expect(const Profile(sex: Sex.female).asksPregnancy, isTrue);
      expect(const Profile(sex: Sex.other).asksPregnancy, isTrue);
      expect(const Profile(sex: Sex.male).asksPregnancy, isFalse);
      expect(Profile.empty.asksPregnancy, isTrue);
      expect(const Profile(sex: Sex.other, referenceSex: Sex.female).referenceValuesSex, Sex.female);
    });
  });

  group('storage', () {
    final full = Profile(
      name: 'Daniel',
      birthDate: DateTime.utc(1990, 5, 1),
      consent: const Consent(body: true, conditionsAndMedicines: true),
      sex: Sex.other,
      referenceSex: Sex.male,
      heightCm: 181.5,
      weightKg: 79,
      country: 'RO',
      city: 'Cluj-Napoca',
      pregnancy: Pregnancy.none,
      eatingPattern: EatingPattern.pescatarian,
      fasting: Fasting.orthodoxStrict,
      conditions: const {Condition.adhd, Condition.highBloodPressure},
      otherCondition: 'migraine',
      medicines: const ['Euthyrox 50'],
      limits: const [ClinicianLimit(LimitKind.salt, 'under 5 g a day')],
      eatingScreen: screen(arfid: true),
      goals: const {Goal.strength, Goal.everydayHealth},
      whys: const {Why.energy},
      activity: Activity.active,
      trains: true,
      completedOn: today,
    );

    test('round-trips every answer', () {
      final back = Profile.fromJson(full.toJson());
      expect(back.toJson(), full.toJson());
      expect(back.isComplete, isTrue);
      expect(back.eatingScreen, full.eatingScreen);
    });

    test('never stores the SCOFF answers, only the gate', () {
      final screenJson = full.toJson()['eatingScreen']! as Map<String, Object?>;
      expect(screenJson.keys, unorderedEquals(['takenOn', 'positive', 'history', 'restrictsForOtherReasons']));
    });

    test('drops names it does not know and reads an empty record', () {
      final json = full.toJson()..['conditions'] = ['adhd', 'somethingNew'];
      expect(Profile.fromJson(json).conditions, {Condition.adhd});
      expect(Profile.fromJson(const {}).isComplete, isFalse);
    });

    test('withdrawn consent clears what it covered', () {
      final lean = full.withoutBody().withoutConditionsAndMedicines();
      expect(lean.heightCm, isNull);
      expect(lean.weightKg, isNull);
      expect(lean.conditions, isEmpty);
      expect(lean.medicines, isEmpty);
      expect(lean.limits, isEmpty);
      expect(lean.name, 'Daniel');
      expect(full.withoutPregnancy().pregnancy, isNull);
    });
  });
}

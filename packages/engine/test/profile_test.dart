import 'package:engine/engine.dart';
import 'package:test/test.dart';

final today = DateTime.utc(2026, 12, 16);

EatingScreen screen({
  bool positive = false,
  EatingDisorderHistory history = EatingDisorderHistory.no,
  bool arfid = false,
  BingeScreen binge = BingeScreen.notAvailable,
}) => EatingScreen(takenOn: today, positive: positive, history: history, restrictsForOtherReasons: arfid, binge: binge);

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
      expect(
        SafetyGates.of(adult(birthDate: DateTime.utc(2010, 12, 17)), today, bingeScreen: BingeScreen.negative).mayUse,
        isFalse,
      );
      final sixteen = SafetyGates.of(
        adult(birthDate: DateTime.utc(2010, 12, 16)),
        today,
        bingeScreen: BingeScreen.negative,
      );
      expect(sixteen.mayUse, isTrue);
      expect(sixteen.ageGroup, AgeGroup.minor);
    });

    test('16 and 17: numbers locked off, no weight loss, at most 1 reminder', () {
      final gates = SafetyGates.of(
        adult(birthDate: DateTime.utc(2009, 1, 1)),
        today,
        bingeScreen: BingeScreen.negative,
      );
      expect(gates.numbersLocks, {NumbersLock.age});
      expect(gates.numbersShown(true), isFalse);
      expect(gates.deficitBlocks, contains(DeficitBlock.age));
      expect(gates.allowedGoals({Goal.loseWeight, Goal.strength}), {Goal.strength});
      expect(gates.maxReminders, 1);
    });

    test('65 and over are older adults', () {
      expect(
        SafetyGates.of(adult(birthDate: DateTime.utc(1961, 12, 16)), today, bingeScreen: BingeScreen.negative).ageGroup,
        AgeGroup.older,
      );
      expect(
        SafetyGates.of(adult(birthDate: DateTime.utc(1961, 12, 17)), today, bingeScreen: BingeScreen.negative).ageGroup,
        AgeGroup.adult,
      );
    });
  });

  group('a screened adult', () {
    final gates = SafetyGates.of(adult(), today, bingeScreen: BingeScreen.negative);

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
        final gates = SafetyGates.of(adult(eating: eating), today, bingeScreen: BingeScreen.negative);
        expect(gates.numbersLocks, {NumbersLock.eatingAnswers});
        expect(gates.numbersShown(true), isFalse);
        expect(gates.deficitBlocks, {DeficitBlock.eatingAnswers});
        // A GP note for a positive screen or a history, not for declining to say (0003 4.1).
        expect(gates.suggestGp, eating.history != EatingDisorderHistory.ratherNotSay);
        expect(gates.maxReminders, 1);
      });
    }

    test('not yet screened: numbers and weight loss stay off', () {
      final gates = SafetyGates.of(
        Profile(birthDate: DateTime.utc(1990), heightCm: 180, weightKg: 80),
        today,
        bingeScreen: BingeScreen.negative,
      );
      expect(gates.numbersLocks, {NumbersLock.notScreened});
      expect(gates.deficitBlocks, {DeficitBlock.notScreened});
      expect(gates.suggestGp, isFalse);
      // Declining asks for no reason and is not the eating-disorder gate (0003 4.1, 0012).
      expect(gates.maxReminders, 3);
    });

    test('the restriction (ARFID) question is a gate for the check-in, nothing else', () {
      final gates = SafetyGates.of(adult(eating: screen(arfid: true)), today, bingeScreen: BingeScreen.negative);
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
      final gates = SafetyGates.of(bed(), today, bingeScreen: BingeScreen.negative);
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
        bingeScreen: BingeScreen.negative,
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
        // The app's withdrawal path (ProfileController.save), kept as an eating answer.
        bed()
            .copyWith(consent: const Consent())
            .resolvingBingeEatingRemoval(BingeEatingRemoval.keepAsEatingAnswer, today)
            .withoutConditionsAndMedicines(),
        bed().copyWith(goals: {Goal.loseWeight}),
        bed().copyWith(conditions: {Condition.bingeEating, Condition.adhd, Condition.depression}),
      ]) {
        final gates = SafetyGates.of(profile, today, bingeScreen: BingeScreen.negative);
        expect(gates.numbersShown(true), isFalse);
        expect(gates.weightLossAllowed, isFalse);
        expect(gates.suggestGp, isTrue);
      }
    });

    // 0003 part 6 (2026-12-17): the condition goes with its consent or its
    // untick; the protections stay only as an eating answer the person
    // confirms, else 0003 part 4.1's declined-screen route applies.
    Profile withdraw(Profile p, BingeEatingRemoval choice) =>
        p.copyWith(consent: const Consent()).resolvingBingeEatingRemoval(choice, today).withoutConditionsAndMedicines();

    test('withdrawing consent asks first, whatever the setup stage; unticking asks only after setup', () {
      final done = bed().copyWith(completedOn: today);
      expect(done.copyWith(consent: const Consent()).asksAboutEatingProtections(done), isTrue);
      expect(bed().copyWith(consent: const Consent()).asksAboutEatingProtections(bed()), isTrue);
      expect(done.copyWith(conditions: const {}).asksAboutEatingProtections(done), isTrue);
      // During setup an untick is a mis-tap corrected, as for a retake.
      expect(bed().copyWith(conditions: const {}).asksAboutEatingProtections(bed()), isFalse);
      // Nothing to ask when binge eating stays, or was never reported.
      expect(done.copyWith(goals: {Goal.strength}).asksAboutEatingProtections(done), isFalse);
      final adhd = adult().copyWith(conditions: {Condition.adhd}, completedOn: today);
      expect(adhd.copyWith(consent: const Consent()).asksAboutEatingProtections(adhd), isFalse);
      // Nor when the eating answers alone keep every protection.
      for (final eating in [screen(positive: true), screen(history: EatingDisorderHistory.yes)]) {
        final kept = bed(eating: eating).copyWith(completedOn: today);
        expect(kept.copyWith(consent: const Consent()).asksAboutEatingProtections(kept), isFalse);
        final gates = SafetyGates.of(
          kept.copyWith(consent: const Consent()).withoutConditionsAndMedicines(),
          today,
          bingeScreen: BingeScreen.negative,
        );
        expect(gates.numbersAllowed, isFalse);
        expect(gates.weightLossAllowed, isFalse);
        expect(gates.suggestGp, isTrue);
        expect(gates.maxReminders, 1);
      }
      // "Rather not say" keeps all but the GP note, so it asks.
      final rns = bed(eating: screen(history: EatingDisorderHistory.ratherNotSay)).copyWith(completedOn: today);
      expect(rns.copyWith(consent: const Consent()).asksAboutEatingProtections(rns), isTrue);
    });

    test('kept as an eating answer: the condition is deleted, every protection stays, nothing names it', () {
      final kept = withdraw(bed(eating: screen()), BingeEatingRemoval.keepAsEatingAnswer);
      expect(kept.conditions, isEmpty);
      expect(kept.eatingScreen!.history, EatingDisorderHistory.yes);
      expect(kept.eatingScreen!.takenOn, today);
      final gates = SafetyGates.of(kept, today, bingeScreen: BingeScreen.negative);
      expect(gates.numbersLocks, {NumbersLock.eatingAnswers});
      expect(gates.deficitBlocks, {DeficitBlock.eatingAnswers});
      expect(gates.suggestGp, isTrue);
      expect(gates.maxReminders, 1);
      // Stored and read back with no trace of the condition.
      final json = kept.toJson();
      expect(json.toString().contains('bingeEating'), isFalse);
      expect(json.containsKey('eatingProtectionsKept'), isFalse);
      final again = Profile.fromJson(json).copyWith(consent: const Consent(conditionsAndMedicines: true));
      expect(SafetyGates.of(again, today, bingeScreen: BingeScreen.negative).weightLossAllowed, isFalse);
      // A retake never lifts it (0003 part 4.1: "ever had" does not expire).
      final retaken = again.copyWith(
        eatingScreen: again.eatingScreen!.retake(
          on: DateTime.utc(2027, 3, 16),
          positive: false,
          history: EatingDisorderHistory.no,
          restrictsForOtherReasons: false,
        ),
      );
      expect(SafetyGates.of(retaken, today, bingeScreen: BingeScreen.negative).numbersAllowed, isFalse);
      expect(SafetyGates.of(retaken, today, bingeScreen: BingeScreen.negative).suggestGp, isTrue);
      // With no screen yet, the answer is created; the other answers keep theirs.
      final noScreen = Profile(
        birthDate: DateTime.utc(1990),
        heightCm: 180,
        weightKg: 80,
        conditions: {Condition.bingeEating},
        consent: const Consent(conditionsAndMedicines: true),
      );
      final created = withdraw(noScreen, BingeEatingRemoval.keepAsEatingAnswer);
      expect(created.eatingScreen!.history, EatingDisorderHistory.yes);
      expect(SafetyGates.of(created, today, bingeScreen: BingeScreen.negative).numbersAllowed, isFalse);
      expect(SafetyGates.of(created, today, bingeScreen: BingeScreen.negative).weightLossAllowed, isFalse);
      final arfid = withdraw(bed(eating: screen(arfid: true)), BingeEatingRemoval.keepAsEatingAnswer);
      expect(arfid.eatingScreen!.restrictsForOtherReasons, isTrue);
    });

    test('let go: nothing derived is kept, and numbers and deficits stay off until the questions are answered', () {
      final letGo = withdraw(bed(eating: screen()).copyWith(completedOn: today), BingeEatingRemoval.letGo);
      expect(letGo.conditions, isEmpty);
      // The earlier "no" answers no longer fit: cleared (0003 part 4.1, declined screen).
      expect(letGo.eatingScreen, isNull);
      var gates = SafetyGates.of(letGo, today, bingeScreen: BingeScreen.negative);
      expect(gates.numbersLocks, {NumbersLock.notScreened});
      expect(gates.deficitBlocks, {DeficitBlock.notScreened});
      expect(gates.suggestGp, isFalse);
      // Further saves while consent is off change nothing.
      final resaved = letGo.copyWith(goals: {Goal.loseWeight}).withoutConditionsAndMedicines();
      gates = SafetyGates.of(resaved, today, bingeScreen: BingeScreen.negative);
      expect(gates.numbersAllowed, isFalse);
      expect(gates.weightLossAllowed, isFalse);
      // The way out 0003 part 4.1 allows: answer the eating questions again.
      final answered = resaved.copyWith(eatingScreen: screen());
      expect(SafetyGates.of(answered, today, bingeScreen: BingeScreen.negative).numbersAllowed, isTrue);
      // "Rather not say" still protects, so it is kept.
      final rns = withdraw(bed(eating: screen(history: EatingDisorderHistory.ratherNotSay)), BingeEatingRemoval.letGo);
      expect(rns.eatingScreen!.history, EatingDisorderHistory.ratherNotSay);
      gates = SafetyGates.of(rns, today, bingeScreen: BingeScreen.negative);
      expect(gates.numbersAllowed, isFalse);
      expect(gates.weightLossAllowed, isFalse);
      expect(gates.suggestGp, isFalse);
      // So is a positive screen (never asked, but never relaxed either).
      final positive = withdraw(bed(eating: screen(positive: true)), BingeEatingRemoval.letGo);
      expect(positive.eatingScreen!.positive, isTrue);
    });

    // Phase 6b verify round 2 (R2-1, R2-2): gates.dart does not yet turn a
    // positive or declined binge-eating screen into the numbers lock, the GP
    // note or the reminder cap (it reads it for deficits only). Until it
    // does, the binge value neither skips the question nor survives a let go
    // on its own, so the protections the sheet promises hold under the gates
    // as the app calls them.
    SafetyGates gatesAsTheAppCalls(Profile p) =>
        SafetyGates.of(p, today, bingeScreen: p.eatingScreen?.binge ?? BingeScreen.notAvailable);

    test('a positive or declined binge-eating screen alone still asks first', () {
      for (final binge in BingeScreen.values) {
        expect(screen(binge: binge).keepsAllEatingProtections, isFalse);
      }
      for (final binge in [BingeScreen.positive, BingeScreen.declined]) {
        final p = bed(eating: screen(binge: binge)).copyWith(completedOn: today);
        expect(p.copyWith(consent: const Consent()).asksAboutEatingProtections(p), isTrue);
        expect(p.copyWith(conditions: const {}).asksAboutEatingProtections(p), isTrue);
        // Kept as an eating answer: every protection holds under the gates.
        final kept = gatesAsTheAppCalls(withdraw(p, BingeEatingRemoval.keepAsEatingAnswer));
        expect(kept.numbersLocks, contains(NumbersLock.eatingAnswers));
        expect(kept.deficitBlocks, contains(DeficitBlock.eatingAnswers));
        expect(kept.suggestGp, isTrue);
        expect(kept.maxReminders, 1);
      }
    });

    test('let go with only a binge-eating value left: cleared, so numbers and deficits stay off', () {
      for (final binge in BingeScreen.values) {
        final p = bed(eating: screen(binge: binge)).copyWith(completedOn: today);
        final withdrawn = withdraw(p, BingeEatingRemoval.letGo);
        final unticked = p.copyWith(conditions: const {}).resolvingBingeEatingRemoval(BingeEatingRemoval.letGo, today);
        for (final after in [withdrawn, unticked]) {
          expect(after.conditions, isEmpty);
          expect(after.eatingScreen, isNull);
          final gates = gatesAsTheAppCalls(after);
          expect(gates.numbersAllowed, isFalse);
          expect(gates.numbersLocks, contains(NumbersLock.notScreened));
          expect(gates.weightLossAllowed, isFalse);
        }
      }
    });

    test('unticking after setup, then withdrawing consent: one choice, kept through both', () {
      final done = bed().copyWith(completedOn: today);
      final unticked = done
          .copyWith(conditions: const {})
          .resolvingBingeEatingRemoval(BingeEatingRemoval.keepAsEatingAnswer, today);
      expect(unticked.conditions, isEmpty);
      final withdrawn = unticked.copyWith(consent: const Consent()).withoutConditionsAndMedicines();
      expect(withdrawn.copyWith(consent: const Consent()).asksAboutEatingProtections(unticked), isFalse);
      final gates = SafetyGates.of(withdrawn, today, bingeScreen: BingeScreen.negative);
      expect(gates.numbersAllowed, isFalse);
      expect(gates.weightLossAllowed, isFalse);
      expect(gates.suggestGp, isTrue);
      // During setup an untick leaves the raw answers, as for a retake.
      final inSetup = bed().copyWith(conditions: const {});
      expect(SafetyGates.of(inSetup, today, bingeScreen: BingeScreen.negative).numbersAllowed, isTrue);
    });

    test('only stops once it is no longer reported (the raw answers, as during setup)', () {
      final gates = SafetyGates.of(
        bed().copyWith(conditions: {Condition.adhd}),
        today,
        bingeScreen: BingeScreen.negative,
      );
      expect(gates.numbersAllowed, isTrue);
      expect(gates.weightLossAllowed, isTrue);
      expect(gates.suggestGp, isFalse);
    });

    test('other reported conditions do not lock anything', () {
      for (final condition in Condition.values.where((c) => c != Condition.bingeEating)) {
        final gates = SafetyGates.of(
          adult().copyWith(conditions: {condition}),
          today,
          bingeScreen: BingeScreen.negative,
        );
        expect(gates.numbersAllowed, isTrue, reason: condition.name);
        expect(gates.weightLossAllowed, isTrue, reason: condition.name);
      }
    });
  });

  // 0003 part 4.1: "the binge-eating screen for weight goals [is] always
  // asked". It is not built yet, so no build offers a weight-loss goal
  // (audit prepass BC-1, 2026-12-17, tightening only).
  group('the binge-eating screen for weight goals (0003 part 4.1; prepass BC-1)', () {
    test('a negative SCOFF and "no" history still give no weight loss while the screen is missing', () {
      for (final binge in [BingeScreen.notAvailable, BingeScreen.declined]) {
        final gates = SafetyGates.of(adult(), today, bingeScreen: binge);
        expect(gates.weightLossAllowed, isFalse, reason: '$binge');
        expect(gates.deficitBlocks, {DeficitBlock.bingeScreenMissing}, reason: '$binge');
        expect(gates.allowedGoals({Goal.loseWeight, Goal.strength}), {Goal.strength}, reason: '$binge');
        // It gates deficits only: numbers, reminders and the GP note are unchanged.
        expect(gates.numbersAllowed, isTrue, reason: '$binge');
        expect(gates.maxReminders, 3, reason: '$binge');
        expect(gates.suggestGp, isFalse, reason: '$binge');
      }
    });

    test('every build today: the default is "not available", so a stored weight-loss goal is withheld', () {
      final stored = adult().copyWith(goals: {Goal.loseWeight, Goal.everydayHealth});
      final gates = SafetyGates.of(stored, today);
      expect(gates.deficitBlocks, {DeficitBlock.bingeScreenMissing});
      expect(gates.weightLossAllowed, isFalse);
      expect(gates.allowedGoals(stored.goals), {Goal.everydayHealth});
    });

    test('a positive screen blocks weight loss as an eating answer', () {
      final gates = SafetyGates.of(adult(), today, bingeScreen: BingeScreen.positive);
      expect(gates.weightLossAllowed, isFalse);
      expect(gates.deficitBlocks, {DeficitBlock.eatingAnswers});
    });

    test('only a negative screen lifts its block; the other blocks still hold', () {
      expect(SafetyGates.of(adult(), today, bingeScreen: BingeScreen.negative).weightLossAllowed, isTrue);
      final positiveScoff = SafetyGates.of(
        adult(eating: screen(positive: true)),
        today,
        bingeScreen: BingeScreen.negative,
      );
      expect(positiveScoff.deficitBlocks, {DeficitBlock.eatingAnswers});
      final notScreened = SafetyGates.of(
        Profile(birthDate: DateTime.utc(1990), heightCm: 180, weightKg: 80),
        today,
        bingeScreen: BingeScreen.negative,
      );
      expect(notScreened.deficitBlocks, {DeficitBlock.notScreened});
      final both = SafetyGates.of(adult(birthDate: DateTime.utc(2009, 1, 1)), today);
      expect(both.deficitBlocks, {DeficitBlock.age, DeficitBlock.bingeScreenMissing});
    });
  });

  group('body and life stage (0003 parts 4.2 and 5)', () {
    test('BMI under 18.5 blocks weight loss, without locking numbers', () {
      final gates = SafetyGates.of(adult(height: 180, weight: 59), today, bingeScreen: BingeScreen.negative);
      expect(bodyMassIndex(180, 59), lessThan(lowBmi));
      expect(gates.deficitBlocks, {DeficitBlock.lowBodyWeight});
      expect(gates.numbersAllowed, isTrue);
      expect(
        SafetyGates.of(adult(height: 180, weight: 60), today, bingeScreen: BingeScreen.negative).weightLossAllowed,
        isTrue,
      );
    });

    test('no height or weight: weight loss cannot be checked, so it is off', () {
      expect(SafetyGates.of(adult(weight: null), today, bingeScreen: BingeScreen.negative).deficitBlocks, {
        DeficitBlock.noBodySize,
      });
    });

    test('pregnancy and breastfeeding block weight loss; trying to conceive does not', () {
      Set<DeficitBlock> blocks(Pregnancy p) => SafetyGates.of(
        adult(sex: Sex.female).copyWith(pregnancy: p),
        today,
        bingeScreen: BingeScreen.negative,
      ).deficitBlocks;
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

    test('never stores the SCOFF or binge-eating answers, only the gates', () {
      final screenJson = full.toJson()['eatingScreen']! as Map<String, Object?>;
      expect(screenJson.keys, unorderedEquals(['takenOn', 'positive', 'history', 'restrictsForOtherReasons', 'binge']));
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

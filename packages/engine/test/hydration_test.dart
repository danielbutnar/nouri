import 'package:engine/engine.dart';
import 'package:test/test.dart';

final _now = DateTime(2026, 12, 16, 9);

final _screened = EatingScreen(
  takenOn: DateTime.utc(2026, 12, 16),
  positive: false,
  history: EatingDisorderHistory.no,
  restrictsForOtherReasons: false,
);

Profile _adult({Sex? sex = Sex.male, int born = 1990}) =>
    Profile(birthDate: DateTime.utc(born, 5, 1), sex: sex, eatingScreen: _screened);

void main() {
  group('fluidTarget: the EFSA drinks range (R1, rule 3)', () {
    test('men: 70-80% of 2.5 L total water, 1.75-2.0 L of drinks', () {
      final t = fluidTarget(_adult(), _now);
      expect((t.lowMl, t.highMl), (1750, 2000));
      expect(t.basis, [FluidBasis.efsaMen]);
      expect(t.hasRange, isTrue);
      expect(t.mayEncourage, isTrue);
      expect(t.isAtLeast, isFalse);
    });

    test('women: 70-80% of 2.0 L, 1.4-1.6 L of drinks', () {
      final t = fluidTarget(_adult(sex: Sex.female), _now);
      expect((t.lowMl, t.highMl), (1400, 1600));
      expect(t.basis, [FluidBasis.efsaWomen]);
    });

    test('sex not given: the range spans both', () {
      final t = fluidTarget(_adult(sex: null), _now);
      expect((t.lowMl, t.highMl), (1400, 2000));
      expect(t.basis, [FluidBasis.efsaEither]);
    });

    test('"other" uses the reference sex the person chose', () {
      final t = fluidTarget(_adult(sex: Sex.other).copyWith(referenceSex: Sex.female), _now);
      expect((t.lowMl, t.highMl), (1400, 1600));
    });

    test('US users get the National Academies values', () {
      final t = fluidTarget(_adult().copyWith(country: 'US'), _now);
      expect((t.lowMl, t.highMl), (3000, 3000));
      expect(t.basis, [FluidBasis.namMen]);
      expect(fluidTarget(_adult().copyWith(country: 'RO'), _now).basis, [FluidBasis.efsaMen]);
    });
  });

  group('fluidTarget: life stage (R4, R5, rules 4 and 5)', () {
    test('pregnancy adds 0.3 L', () {
      final t = fluidTarget(_adult(sex: Sex.female).copyWith(pregnancy: Pregnancy.pregnant), _now);
      expect((t.lowMl, t.highMl), (1700, 1900));
      expect(t.basis, [FluidBasis.efsaWomen, FluidBasis.pregnancy]);
    });

    test('breastfeeding adds 0.6-0.7 L', () {
      final t = fluidTarget(_adult(sex: Sex.female).copyWith(pregnancy: Pregnancy.breastfeeding), _now);
      expect((t.lowMl, t.highMl), (2000, 2300));
      expect(t.basis.last, FluidBasis.breastfeeding);
    });

    test('trying to conceive changes nothing', () {
      final t = fluidTarget(_adult(sex: Sex.female).copyWith(pregnancy: Pregnancy.tryingToConceive), _now);
      expect((t.lowMl, t.highMl), (1400, 1600));
    });

    test('65 and over: at least 2.0 L (men) or 1.6 L (women) of drinks', () {
      final man = fluidTarget(_adult(born: 1950), _now);
      expect((man.lowMl, man.highMl), (2000, null));
      expect(man.isAtLeast, isTrue);
      expect(man.basis, [FluidBasis.efsaMen, FluidBasis.olderAdult]);
      final woman = fluidTarget(_adult(sex: Sex.female, born: 1950), _now);
      expect((woman.lowMl, woman.highMl), (1600, null));
    });
  });

  group('fluidTarget: no number where a clinician decides (rules 1, 2)', () {
    test('a clinician fluid limit is the only target, in their words', () {
      final p = _adult().copyWith(
        limits: const [ClinicianLimit(LimitKind.fluid, ' 1.5 litres a day '), ClinicianLimit(LimitKind.salt)],
      );
      final t = fluidTarget(p, _now);
      expect(t.basis, [FluidBasis.clinicianLimit]);
      expect(t.clinicianNote, '1.5 litres a day');
      expect(t.hasRange, isFalse);
      expect(t.mayEncourage, isFalse);
      expect(drinksRange(t, DrinkSize.glass), isNull);
    });

    test('the limit wins even when a condition is also reported', () {
      final p = _adult().copyWith(
        conditions: const {Condition.heartFailure},
        limits: const [ClinicianLimit(LimitKind.fluid, '1.5 L')],
      );
      expect(fluidTarget(p, _now).basis, [FluidBasis.clinicianLimit]);
    });

    for (final condition in [Condition.heartFailure, Condition.kidneyDisease, Condition.liverDisease]) {
      test('${condition.name} without a limit: no target, ask the doctor', () {
        final t = fluidTarget(_adult().copyWith(conditions: {condition}), _now);
        expect(t.basis, [FluidBasis.askClinician]);
        expect(t.hasRange, isFalse);
        expect(t.mayEncourage, isFalse);
      });
    }

    test('other conditions keep the range', () {
      final t = fluidTarget(_adult().copyWith(conditions: const {Condition.diabetes}), _now);
      expect(t.hasRange, isTrue);
    });
  });

  group('fluidTarget: neutral logging (rule 22)', () {
    for (final (name, screen) in [
      (
        'a positive screen',
        _screened.retake(
          on: DateTime.utc(2026, 12, 16),
          positive: true,
          history: EatingDisorderHistory.no,
          restrictsForOtherReasons: false,
        ),
      ),
      (
        'an eating-disorder history',
        _screened.retake(
          on: DateTime.utc(2026, 12, 16),
          positive: false,
          history: EatingDisorderHistory.yes,
          restrictsForOtherReasons: false,
        ),
      ),
      (
        '"rather not say"',
        _screened.retake(
          on: DateTime.utc(2026, 12, 16),
          positive: false,
          history: EatingDisorderHistory.ratherNotSay,
          restrictsForOtherReasons: false,
        ),
      ),
    ]) {
      test('$name: no target and no encouragement', () {
        final t = fluidTarget(_adult().copyWith(eatingScreen: screen), _now);
        expect(t.basis, [FluidBasis.neutralLogging]);
        expect(t.hasRange, isFalse);
        expect(t.mayEncourage, isFalse);
      });
    }
  });

  group('drinks and the day log', () {
    test('sizes from the research: cup 150, glass 250, bottle 500 ml', () {
      expect([for (final s in DrinkSize.values) s.ml], [150, 250, 500]);
    });

    test('the range in whole drinks, rounded to the nearest', () {
      final man = fluidTarget(_adult(), _now);
      expect(drinksRange(man, DrinkSize.glass), (7, 8));
      expect(drinksRange(man, DrinkSize.bottle), (4, 4));
      expect(drinksRange(man, DrinkSize.cup), (12, 13));
      final woman = fluidTarget(_adult(sex: Sex.female), _now);
      expect(drinksRange(woman, DrinkSize.glass), (6, 6));
      expect(drinksRange(fluidTarget(_adult(born: 1950), _now), DrinkSize.glass), (8, null));
    });

    test('drinksOf rounds to a tenth', () {
      expect(drinksOf(1250, DrinkSize.glass), 5);
      expect(drinksOf(1150, DrinkSize.glass), 4.6);
      expect(drinksOf(0, DrinkSize.cup), 0);
    });

    test('addDrink stays between 0 and the daily ceiling', () {
      expect(addDrink(250, -500), 0);
      expect(addDrink(1000, 250), 1250);
      expect(addDrink(maxLoggedDayMl - 100, 500), maxLoggedDayMl);
    });

    test('the overdrinking note shows only above 5 L (rule 14)', () {
      expect(showsOverdrinkingNote(5000), isFalse);
      expect(showsOverdrinkingNote(5001), isTrue);
    });

    test('the week is the seven days ending today, oldest first, gaps as 0', () {
      final today = DateTime.utc(2026, 12, 16);
      final week = fluidWeek({
        DateTime.utc(2026, 12, 16): 1250,
        DateTime.utc(2026, 12, 10): 500,
        DateTime.utc(2026, 12, 1): 9,
      }, today);
      expect(week.map((d) => d.date.day), [10, 11, 12, 13, 14, 15, 16]);
      expect(week.map((d) => d.ml), [500, 0, 0, 0, 0, 0, 1250]);
    });
  });
}

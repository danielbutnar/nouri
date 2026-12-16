// OWNER: today_log feature agent.
import 'package:engine/engine.dart';
import 'package:test/test.dart';

const ciorba = Dish(
  id: 'ciorba',
  name: 'Ciorbă de burtă',
  subtitle: 'Tripe soup with smântână and garlic',
  picture: 'ciorba-burta',
  minutes: 150,
  level: Level.slowCook,
  perPortion: NutrientRanges(kcal: NumberRange(430, 520), proteinGrams: NumberRange(26, 32)),
);

const small = Portion(id: 'small', volumeMl: 250, factor: 0.7);
const usual = Portion(id: 'usual', volumeMl: 400, factor: 1);
const large = Portion(id: 'large', volumeMl: 550, factor: 1.3);
const bowls = [small, usual, large];

Dish dishWith(NumberRange kcal, NumberRange protein) => Dish(
  id: 'x',
  name: 'x',
  subtitle: 'x',
  picture: 'x',
  minutes: 1,
  level: Level.easy,
  perPortion: NutrientRanges(kcal: kcal, proteinGrams: protein),
);

void main() {
  group('sourcedRangesForPortion', () {
    test('hides the numbers of an example dish (no source)', () {
      expect(ciorba.isExample, isTrue);
      expect(sourcedRangesForPortion(ciorba, usual), isNull);
    });

    test('gives the card ranges of a dish whose numbers have a source', () {
      const sourced = Dish(
        id: 'ciorba',
        name: 'Ciorbă de burtă',
        subtitle: '',
        picture: 'ciorba-burta',
        minutes: 150,
        level: Level.slowCook,
        perPortion: NutrientRanges(kcal: NumberRange(430, 520), proteinGrams: NumberRange(26, 32)),
        nutrientSource: 'CIQUAL 2020 recipe calculation',
      );
      expect(sourced.isExample, isFalse);
      expect(sourcedRangesForPortion(sourced, usual), rangesForPortion(sourced, usual));
    });
  });

  group('rangesForPortion', () {
    test('a usual bowl gives the dish card ranges', () {
      expect(
        rangesForPortion(ciorba, usual),
        const NutrientRanges(kcal: NumberRange(430, 520), proteinGrams: NumberRange(26, 32)),
      );
    });

    test('a small bowl scales both ends down and rounds them for cards', () {
      // 301–364 kcal, 18,2–22,4 g.
      expect(
        rangesForPortion(ciorba, small),
        const NutrientRanges(kcal: NumberRange(300, 360), proteinGrams: NumberRange(18, 22)),
      );
    });

    test('a large bowl scales both ends up and rounds them for cards', () {
      // 559–676 kcal, 33,8–41,6 g.
      expect(
        rangesForPortion(ciorba, large),
        const NutrientRanges(kcal: NumberRange(560, 680), proteinGrams: NumberRange(34, 42)),
      );
    });

    test('kcal round to 10 and protein to whole grams, halves up', () {
      final ranges = rangesForPortion(
        dishWith(const NumberRange(100, 200), const NumberRange(10, 20)),
        const Portion(id: 'p', volumeMl: 1, factor: 0.25),
      );
      // 25–50 kcal, 2,5–5 g.
      expect(ranges.kcal, const NumberRange(30, 50));
      expect(ranges.proteinGrams, const NumberRange(3, 5));
    });

    test('a tiny portion can round to zero but never below', () {
      final ranges = rangesForPortion(
        dishWith(const NumberRange(5, 8), const NumberRange(0, 1)),
        const Portion(id: 'p', volumeMl: 1, factor: 0.5),
      );
      expect(ranges.kcal, const NumberRange(0, 0));
      expect(ranges.proteinGrams, const NumberRange(0, 1));
    });

    test('a range that collapses to one step stays a single value', () {
      final ranges = rangesForPortion(dishWith(const NumberRange(101, 104), const NumberRange(7.1, 7.3)), usual);
      expect(ranges.kcal, const NumberRange(100, 100));
      expect(ranges.proteinGrams, const NumberRange(7, 7));
    });

    test('a portion of zero, below zero or not a number is refused', () {
      for (final factor in [0.0, -1.0, double.nan, double.infinity]) {
        expect(
          () => rangesForPortion(ciorba, Portion(id: 'bad', volumeMl: 0, factor: factor)),
          throwsArgumentError,
          reason: 'factor $factor',
        );
      }
    });

    test('larger bowls never give smaller ranges', () {
      final ranges = [for (final b in bowls) rangesForPortion(ciorba, b)];
      for (var i = 1; i < ranges.length; i++) {
        expect(ranges[i].kcal.min, greaterThanOrEqualTo(ranges[i - 1].kcal.min));
        expect(ranges[i].kcal.max, greaterThanOrEqualTo(ranges[i - 1].kcal.max));
        expect(ranges[i].proteinGrams.min, greaterThanOrEqualTo(ranges[i - 1].proteinGrams.min));
      }
    });
  });

  group('roundRange', () {
    test('rounds both ends to the step', () {
      expect(roundRange(const NumberRange(14, 26), 10), const NumberRange(10, 30));
      expect(roundRange(const NumberRange(15, 25), 10), const NumberRange(20, 30));
    });

    test('refuses a step of zero or below', () {
      expect(() => roundRange(const NumberRange(1, 2), 0), throwsArgumentError);
      expect(() => roundRange(const NumberRange(1, 2), -5), throwsArgumentError);
    });
  });

  group('closestPortion', () {
    test('picks the bowl nearest to the volume', () {
      expect(closestPortion(bowls, 540), large);
      expect(closestPortion(bowls, 380), usual);
      expect(closestPortion(bowls, 100), small);
      expect(closestPortion(bowls, 2000), large);
    });

    test('on a tie the smaller bowl wins', () {
      expect(closestPortion(bowls, 325), small);
      expect(closestPortion(bowls.reversed, 475), usual);
    });

    test('refuses an empty list', () {
      expect(() => closestPortion(const <Portion>[], 400), throwsArgumentError);
    });
  });
}

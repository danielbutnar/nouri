// Nutrient amounts as the app shows them (food view, per-serving tags): the
// engine rounds, the app only writes the number out (as listAmount does for
// the shopping list).
import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  test('whole numbers from 100, one decimal from 10, two below', () {
    expect(nutrientDisplayAmount(250.4), const NutrientDisplayAmount(250));
    expect(nutrientDisplayAmount(100), const NutrientDisplayAmount(100));
    expect(nutrientDisplayAmount(99.96), const NutrientDisplayAmount(100));
    expect(nutrientDisplayAmount(12.345), const NutrientDisplayAmount(12.3));
    expect(nutrientDisplayAmount(10), const NutrientDisplayAmount(10));
    expect(nutrientDisplayAmount(9.996), const NutrientDisplayAmount(10));
    expect(nutrientDisplayAmount(0.456), const NutrientDisplayAmount(0.46));
    expect(nutrientDisplayAmount(3), const NutrientDisplayAmount(3));
  });

  test('0 is 0; above 0 but under 0.005 is below the smallest shown, never 0', () {
    expect(nutrientDisplayAmount(0), const NutrientDisplayAmount(0));
    expect(nutrientDisplayAmount(0.00019), const NutrientDisplayAmount(nutrientSmallestShown, belowSmallest: true));
    expect(nutrientDisplayAmount(0.0049).belowSmallest, isTrue);
    expect(nutrientDisplayAmount(0.005), const NutrientDisplayAmount(0.01));
  });

  test('a negative or non-finite amount is refused', () {
    expect(() => nutrientDisplayAmount(-1), throwsArgumentError);
    expect(() => nutrientDisplayAmount(double.nan), throwsArgumentError);
    expect(() => nutrientDisplayAmount(double.infinity), throwsArgumentError);
  });
}

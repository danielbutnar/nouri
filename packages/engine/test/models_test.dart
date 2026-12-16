import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('Amount', () {
    test('scales by a factor and keeps its unit', () {
      expect(const Amount.grams(600) * 0.5, const Amount.grams(300));
      expect((const Amount(2, Unit.tbsp) * 2).unit, Unit.tbsp);
    });
  });

  group('NumberRange', () {
    test('scales both ends', () {
      expect(const NumberRange(430, 520) * 2, const NumberRange(860, 1040));
    });
  });

  group('PlanDay', () {
    test('finds a meal by slot', () {
      final day = PlanDay(
        date: DateTime.utc(2026, 12, 16),
        fixed: true,
        meals: const [Meal(slot: MealSlot.dinner, dishId: 'fasole', time: '19:00')],
      );
      expect(day.meal(MealSlot.dinner)?.dishId, 'fasole');
      expect(day.meal(MealSlot.lunch), isNull);
    });
  });
}

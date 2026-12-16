import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  final wed16 = DateTime.utc(2026, 12, 16);
  final swaps = {
    0: {MealSlot.dinner: 'pui'},
    2: {MealSlot.lunch: 'supa'},
    5: {MealSlot.breakfast: 'omleta', MealSlot.dinner: 'sarmale'},
  };

  group('rollPlan', () {
    test('keeps a plan that starts today unchanged', () {
      final rolled = rollPlan(start: wed16, swaps: swaps, today: wed16);
      expect(rolled.start, wed16);
      expect(rolled.swaps, swaps);
    });

    test('keeps a plan that starts later unchanged', () {
      final sat19 = DateTime.utc(2026, 12, 19);
      final rolled = rollPlan(start: sat19, swaps: swaps, today: wed16);
      expect(rolled.start, sat19);
      expect(rolled.swaps, swaps);
    });

    test('moves an earlier plan to today; past swaps drop, later ones keep their dates', () {
      final fri18 = DateTime.utc(2026, 12, 18);
      final rolled = rollPlan(start: wed16, swaps: swaps, today: fri18);
      expect(rolled.start, fri18);
      expect(rolled.swaps, {
        0: {MealSlot.lunch: 'supa'},
        3: {MealSlot.breakfast: 'omleta', MealSlot.dinner: 'sarmale'},
      });
      // Each swap is still on the same date.
      expect(addDays(rolled.start, 0), addDays(wed16, 2));
      expect(addDays(rolled.start, 3), addDays(wed16, 5));
    });

    test('a plan long gone keeps no swaps', () {
      final rolled = rollPlan(start: wed16, swaps: swaps, today: DateTime.utc(2027, 1, 20));
      expect(rolled.start, DateTime.utc(2027, 1, 20));
      expect(rolled.swaps, isEmpty);
    });

    test('works across the turn of the year', () {
      final rolled = rollPlan(
        start: DateTime.utc(2026, 12, 30),
        swaps: {
          3: {MealSlot.dinner: 'pui'},
        },
        today: DateTime.utc(2027, 1, 1),
      );
      expect(rolled.swaps, {
        1: {MealSlot.dinner: 'pui'},
      });
    });

    test('with buildPlan, each date keeps its dishes after rolling', () {
      final rotation = [
        {MealSlot.dinner: 'a'},
        {MealSlot.dinner: 'b'},
        {MealSlot.dinner: 'c'},
      ];
      final before = buildPlan(start: wed16, length: 7, rotation: rotation, swaps: swaps, rotationStart: wed16);
      final fri18 = DateTime.utc(2026, 12, 18);
      final rolled = rollPlan(start: wed16, swaps: swaps, today: fri18);
      final after = buildPlan(
        start: rolled.start,
        length: 7,
        rotation: rotation,
        swaps: rolled.swaps,
        rotationStart: wed16,
      );
      for (var k = 0; k < 5; k++) {
        expect(after[k].date, before[k + 2].date);
        expect(
          after[k].meals.map((m) => '${m.slot.name}:${m.dishId}'),
          before[k + 2].meals.map((m) => '${m.slot.name}:${m.dishId}'),
        );
      }
    });
  });
}

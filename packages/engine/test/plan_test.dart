import 'package:engine/engine.dart';
import 'package:test/test.dart';

final _wed16 = DateTime.utc(2026, 12, 16);

const _rotation = [
  {MealSlot.breakfast: 'ovaz', MealSlot.lunch: 'supa', MealSlot.dinner: 'fasole'},
  {MealSlot.breakfast: 'omleta', MealSlot.lunch: 'fasole', MealSlot.dinner: 'pastrav'},
  {MealSlot.breakfast: 'zacusca', MealSlot.lunch: 'vinete', MealSlot.dinner: 'pui'},
  {MealSlot.breakfast: 'ovaz', MealSlot.lunch: 'pui', MealSlot.dinner: 'ciorba'},
  {MealSlot.breakfast: 'papanasi', MealSlot.lunch: 'ciorba', MealSlot.dinner: 'sarmale'},
  {MealSlot.breakfast: 'ovaz', MealSlot.lunch: 'sarmale', MealSlot.dinner: 'supa'},
  {MealSlot.breakfast: 'omleta', MealSlot.lunch: 'supa', MealSlot.dinner: 'pastrav'},
];

List<PlanDay> _plan({int length = 7, DateTime? start, Map<int, Map<MealSlot, String>> swaps = const {}}) =>
    buildPlan(start: start ?? _wed16, length: length, rotation: _rotation, swaps: swaps, rotationStart: _wed16);

String _dish(PlanDay day, MealSlot slot) => day.meal(slot)!.dishId;

void main() {
  group('buildPlan', () {
    test('7 days from Wed 16 Dec end on Tue 22 Dec', () {
      final plan = _plan();
      expect(plan, hasLength(7));
      expect(plan.first.date, _wed16);
      expect(plan.last.date, DateTime.utc(2026, 12, 22));
      expect(planEnd(_wed16, 7), DateTime.utc(2026, 12, 22));
    });

    test('every plan length gives that many consecutive days', () {
      for (final length in planLengths) {
        final plan = _plan(length: length);
        expect(plan, hasLength(length));
        for (var k = 0; k < length; k++) {
          expect(plan[k].date, DateTime.utc(2026, 12, 16 + k));
        }
      }
    });

    test('the first 3 days are fixed, the rest are drafts', () {
      expect(_plan().map((d) => d.fixed), [true, true, true, false, false, false, false]);
    });

    test('a 3-day plan is all fixed', () {
      expect(_plan(length: 3).every((d) => d.fixed), isTrue);
    });

    test('a 14-day plan repeats the weekly rotation', () {
      final plan = _plan(length: 14);
      for (var k = 0; k < 7; k++) {
        for (final slot in plannedSlots) {
          expect(_dish(plan[k + 7], slot), _dish(plan[k], slot));
        }
      }
    });

    test('meals come from the rotation with the default times', () {
      final day = _plan().first;
      expect(_dish(day, MealSlot.dinner), 'fasole');
      expect(day.meal(MealSlot.dinner)!.time, '19:00');
      expect(day.meal(MealSlot.breakfast)!.time, '08:00');
      expect(day.meal(MealSlot.lunch)!.time, '13:00');
      expect(day.meal(MealSlot.snack), isNull);
    });

    test('a later start keeps each date on its rotation day', () {
      final fromSat = _plan(start: DateTime.utc(2026, 12, 19), length: 5);
      expect(fromSat.first.date, DateTime.utc(2026, 12, 19));
      expect(_dish(fromSat.first, MealSlot.dinner), 'ciorba');
      expect(fromSat.first.fixed, isTrue);
      expect(_dish(fromSat[4], MealSlot.dinner), 'fasole'); // Wed 23 is a week after Wed 16.
    });

    test('a start before the rotation start wraps around', () {
      final plan = _plan(start: DateTime.utc(2026, 12, 15), length: 2);
      expect(_dish(plan.first, MealSlot.dinner), 'pastrav'); // Tue 15 is rotation day 7.
      expect(_dish(plan[1], MealSlot.dinner), 'fasole');
    });

    test('without a rotation start the rotation begins on the first day', () {
      final plan = buildPlan(start: DateTime.utc(2026, 12, 19), length: 1, rotation: _rotation);
      expect(_dish(plan.single, MealSlot.dinner), 'fasole');
    });

    test('a swap replaces only its day and slot', () {
      final swapped = _plan(
        swaps: {
          1: {MealSlot.dinner: 'pui'},
        },
      );
      final original = _plan();
      expect(_dish(swapped[1], MealSlot.dinner), 'pui');
      for (var k = 0; k < 7; k++) {
        for (final slot in plannedSlots) {
          if (k == 1 && slot == MealSlot.dinner) continue;
          expect(_dish(swapped[k], slot), _dish(original[k], slot), reason: 'day $k $slot');
        }
      }
    });

    test('a swap beyond the plan length is ignored', () {
      final plan = _plan(
        length: 3,
        swaps: {
          5: {MealSlot.dinner: 'pui'},
        },
      );
      expect(plan, hasLength(3));
    });

    test('custom meal times are used', () {
      final plan = buildPlan(start: _wed16, length: 1, rotation: _rotation, times: const {MealSlot.dinner: '20:30'});
      expect(plan.single.meal(MealSlot.dinner)!.time, '20:30');
      expect(plan.single.meal(MealSlot.lunch)!.time, '');
    });

    test('a length below 1 or an empty rotation is refused', () {
      expect(() => _plan(length: 0), throwsArgumentError);
      expect(() => buildPlan(start: _wed16, length: 7, rotation: const []), throwsArgumentError);
    });
  });

  group('dates', () {
    test('addDays crosses months and years', () {
      expect(addDays(DateTime.utc(2026, 12, 30), 3), DateTime.utc(2027, 1, 2));
    });

    test('daysBetween counts calendar days and ignores the time of day', () {
      expect(daysBetween(_wed16, DateTime.utc(2026, 12, 21)), 5);
      expect(daysBetween(DateTime.utc(2026, 12, 21, 23), DateTime.utc(2026, 12, 16, 1)), -5);
    });
  });

  group('isLeftover', () {
    final plan = _plan();

    test('Thursday lunch is Wednesday dinner again', () {
      expect(isLeftover(plan, 1, MealSlot.lunch), isTrue);
    });

    test('a lunch that differs from last night is not a leftover', () {
      expect(isLeftover(plan, 2, MealSlot.lunch), isFalse);
    });

    test('only lunches count, and the first day has no last night', () {
      expect(isLeftover(plan, 1, MealSlot.dinner), isFalse);
      expect(isLeftover(plan, 0, MealSlot.lunch), isFalse);
      expect(isLeftover(plan, 7, MealSlot.lunch), isFalse);
    });

    test('a swapped dinner changes the next lunch', () {
      final swapped = _plan(
        swaps: {
          0: {MealSlot.dinner: 'pui'},
        },
      );
      expect(isLeftover(swapped, 1, MealSlot.lunch), isFalse);
    });
  });

  group('swapOptions', () {
    const mains = ['pastrav', 'pui', 'supa', 'vinete', 'fasole'];

    test('three ideas from the pool, never the current dish', () {
      expect(swapOptions(pool: mains, current: 'pastrav'), ['pui', 'supa', 'vinete']);
      expect(swapOptions(pool: mains, current: 'supa'), ['pastrav', 'pui', 'vinete']);
    });

    test('a small pool gives fewer ideas', () {
      expect(swapOptions(pool: const ['ovaz', 'omleta'], current: 'ovaz'), ['omleta']);
      expect(swapOptions(pool: const ['ovaz'], current: 'ovaz'), isEmpty);
    });

    test('duplicates in the pool are offered once', () {
      expect(swapOptions(pool: const ['pui', 'pui', 'supa'], current: 'x'), ['pui', 'supa']);
    });

    test('a negative count is refused', () {
      expect(() => swapOptions(pool: mains, current: 'pui', count: -1), throwsArgumentError);
    });
  });

  group('withSwap', () {
    test('adds a swap and keeps the others', () {
      final swaps = withSwap(
        {
          1: {MealSlot.dinner: 'pui'},
        },
        day: 1,
        slot: MealSlot.lunch,
        dishId: 'supa',
      );
      expect(swaps, {
        1: {MealSlot.dinner: 'pui', MealSlot.lunch: 'supa'},
      });
    });

    test('replaces an earlier swap of the same slot without changing the input', () {
      final before = {
        2: {MealSlot.dinner: 'pui'},
      };
      final after = withSwap(before, day: 2, slot: MealSlot.dinner, dishId: 'supa');
      expect(after[2], {MealSlot.dinner: 'supa'});
      expect(before[2], {MealSlot.dinner: 'pui'});
    });
  });
}

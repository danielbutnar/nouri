// Independent review of the "App on real data" slice (phase 3, criterion 6):
// edge cases of RecipeLibrary and planFromLibrary that the app relies on.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _data = '../../app/assets/data';

Map<String, dynamic> _json(String name) => jsonDecode(File('$_data/$name').readAsStringSync()) as Map<String, dynamic>;

List<String?> _dinners(LibraryPlan plan) => [for (final d in plan.days) d.meal(MealSlot.dinner)?.dishId];

void main() {
  final foods = FoodTable.fromJson(_json('foods.json'));
  final shop = ShopCatalog.fromJson(_json('shop.json'));
  final library = RecipeLibrary(foods: foods, shop: shop, public: RecipePack.fromJson(_json('recipes.json')));
  final start = DateTime.utc(2026, 12, 16);

  test('every unit a recipe measure may use becomes an app amount', () {
    for (final unit in knownMeasureUnits) {
      expect(() => measureAmount(Measure(1, unit)), returnsNormally, reason: unit);
    }
  });

  test('the next morning the plan rolls forward: the days already planned keep their dinners', () {
    for (var offset = 0; offset < 10; offset++) {
      final day0 = start.add(Duration(days: offset));
      final first = planFromLibrary(library, start: day0, length: 7);
      final rolled = rollPlan(start: day0, swaps: first.planned, today: addDays(day0, 1)).swaps;
      final next = planFromLibrary(library, start: addDays(day0, 1), length: 7, planned: rolled);
      expect(_dinners(next).take(6), _dinners(first).skip(1), reason: 'start $day0');
      // The new last day is planned too (a cooking or a free evening, never a gap).
      final last = next.days.last;
      expect(last.meal(MealSlot.dinner) != null || last.free.contains(MealSlot.dinner), isTrue);
    }
  });

  test('a dinner picked on a free evening stays, and the other days do not move', () {
    final first = planFromLibrary(library, start: start, length: 7);
    final free = first.days.indexWhere((d) => d.free.contains(MealSlot.dinner));
    expect(free, isNonNegative);
    final pick = library.recipes.keys.firstWhere((id) => library.recipes[id]!.meals.contains(MealType.dinner));
    final swaps = {
      free: {MealSlot.dinner: pick},
    };
    final picked = planFromLibrary(library, start: start, length: 7, planned: first.planned, swaps: swaps);
    expect(picked.days[free].meal(MealSlot.dinner)?.dishId, pick);
    expect(picked.days[free].free, isEmpty);
    for (var d = 0; d < 7; d++) {
      if (d != free) expect(_dinners(picked)[d], _dinners(first)[d], reason: 'day $d');
    }
    // Opened again: the same plan.
    final again = planFromLibrary(library, start: start, length: 7, planned: picked.planned, swaps: swaps);
    expect(_dinners(again), _dinners(picked));
  });

  test('a dish that becomes disallowed is replaced on its evening; the rest stays', () {
    final first = planFromLibrary(library, start: start, length: 7);
    final cook = first.days.indexWhere((d) => d.meal(MealSlot.dinner) != null);
    final banned = first.days[cook].meal(MealSlot.dinner)!.dishId;
    final next = planFromLibrary(
      library,
      start: start,
      length: 7,
      planned: first.planned,
      allows: (id) => id != banned,
    );
    expect(_dinners(next), isNot(contains(banned)));
    expect(next.days[cook].meal(MealSlot.dinner), isNotNull, reason: 'still a cooking evening');
    for (var d = 0; d < 7; d++) {
      if (d != cook) expect(_dinners(next)[d], _dinners(first)[d], reason: 'day $d');
    }
  });

  test('a 14-day plan keeps three cooking evenings in each week', () {
    final plan = planFromLibrary(library, start: start, length: 14);
    for (final week in [plan.days.take(7), plan.days.skip(7)]) {
      expect(week.where((d) => d.meal(MealSlot.dinner) != null).length, 3);
    }
  });

  test('a plan only ever holds dinners from the catalogue that take a dinner slot', () {
    for (var offset = 0; offset < 14; offset++) {
      final plan = planFromLibrary(library, start: start.add(Duration(days: offset)), length: 14);
      for (final d in plan.days) {
        for (final m in d.meals) {
          expect(m.slot, MealSlot.dinner);
          expect(library.recipes[m.dishId]!.meals, contains(MealType.dinner));
        }
      }
    }
  });

  test('opened every day for four weeks: each 7-day plan keeps three cooking evenings', () {
    // Found in review: each new last day was always a free evening, so after
    // a week of daily openings the plan had no dinners at all.
    for (final length in [7, 14]) {
      var day = start;
      var plan = planFromLibrary(library, start: day, length: length);
      for (var i = 0; i < 28; i++) {
        final week = plan.days.take(7).where((d) => d.meal(MealSlot.dinner) != null).length;
        expect(week, 3, reason: 'length $length, ${isoDate(day)}');
        final rolled = rollPlan(start: day, swaps: plan.planned, today: addDays(day, 1)).swaps;
        day = addDays(day, 1);
        final next = planFromLibrary(library, start: day, length: length, planned: rolled);
        expect(_dinners(next).take(length - 1), _dinners(plan).skip(1), reason: 'kept days move, ${isoDate(day)}');
        plan = next;
      }
    }
  });

  test('opened every few days: the rhythm holds whatever the gap', () {
    for (final gap in [2, 3, 4, 5, 6]) {
      var day = start;
      var plan = planFromLibrary(library, start: day, length: 7);
      for (var i = 0; i < 10; i++) {
        final rolled = rollPlan(start: day, swaps: plan.planned, today: addDays(day, gap)).swaps;
        day = addDays(day, gap);
        plan = planFromLibrary(library, start: day, length: 7, planned: rolled);
        final cooking = plan.days.where((d) => d.meal(MealSlot.dinner) != null).length;
        expect(cooking, 3, reason: 'gap $gap, ${isoDate(day)}');
      }
    }
  });

  test('keepsCookingRhythm repeats a week exactly and fills unknown days by their share', () {
    // Days 0..5 of a rolled plan: cooking on 1, 3, 5 → day 6 is free, as day -1 was.
    expect(keepsCookingRhythm(6, {1, 3, 5}, 3), isFalse);
    // Cooking on 2 and 4 only (day -1 cooked and rolled off) → day 6 cooks.
    expect(keepsCookingRhythm(6, {2, 4}, 3), isTrue);
    // Three already in days 0..5 → free.
    expect(keepsCookingRhythm(6, {0, 2, 4}, 3), isFalse);
    // Day 0 with nothing known: 6 unknown days count as 3 (18/7 → 2.57 → 3).
    expect(keepsCookingRhythm(0, {}, 3), isFalse);
    expect(keepsCookingRhythm(1, {}, 3), isTrue);
  });
}

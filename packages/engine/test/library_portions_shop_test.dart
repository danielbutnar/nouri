// What the app's plan carries (phase 3 completeness critic, 2026-12-17;
// portions updated by the whole-day portions slice, 2026-12-17):
// - portions: Meal carries the planner's step per eater, and the recipe,
//   Today and Shop show and buy it; outside a whole day only the main meal
//   moves, and only up (4/4 .. 6/4) toward the main-meal energy band, never
//   past the per-serving main-meal salt limit (library_plan_portions_test);
// - the shopping list: every planned meal of days 1-3, breakfasts included
//   when the person added them, never a free slot.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _data = '../../app/assets/data';

Map<String, dynamic> _json(String name) => jsonDecode(File('$_data/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final library = RecipeLibrary(
    foods: FoodTable.fromJson(_json('foods.json')),
    shop: ShopCatalog.fromJson(_json('shop.json')),
    public: RecipePack.fromJson(_json('recipes.json')),
  );

  const appMeals = [
    [MealSlot.dinner],
    [MealSlot.dinner, MealSlot.breakfast],
    [MealSlot.lunch],
    [MealSlot.lunch, MealSlot.breakfast],
  ];

  test('the app\'s plans never shrink a portion, keep breakfasts at 4/4, and Meal carries each step', () {
    for (final meals in appMeals) {
      for (var s = 0; s < 8; s++) {
        final plan = planFromLibrary(
          library,
          start: DateTime.utc(2026, 12, 1 + 3 * s),
          length: 7,
          meals: meals,
          dailyEnergyFloor: 1500,
        );
        final slots = plan.result!.slots.where((x) => x.kind == SlotKind.cook).toList();
        expect(slots, isNotEmpty);
        for (final slot in slots) {
          final q = slot.portions['eater']!;
          expect(q, inInclusiveRange(4, 6), reason: '$meals day ${slot.day} ${slot.meal}');
          if (slot.meal != meals.first) expect(q, 4, reason: 'only the main meal is stepped outside a whole day');
          final meal = plan.days[slot.day].meal(slot.meal)!;
          expect(meal.step('eater'), q, reason: 'the step reaches PlanDay');
        }
      }
    }
  });

  test('a whole day may still raise portions toward the 0003 floor', () {
    var raised = 0;
    for (var s = 0; s < 6; s++) {
      final plan = planFromLibrary(
        library,
        start: DateTime.utc(2026, 12, 1 + 3 * s),
        length: 7,
        meals: const [MealSlot.dinner, MealSlot.breakfast, MealSlot.lunch],
        dailyEnergyFloor: 2400,
      );
      for (final slot in plan.result!.slots) {
        if ((slot.portions['eater'] ?? 4) > 4) raised++;
      }
    }
    expect(raised, greaterThan(0));
  });

  test('the shopping list buys every planned meal of days 1-3, breakfasts included, nothing free', () {
    final start = DateTime.utc(2026, 12, 14);
    final plan = planFromLibrary(library, start: start, length: 7, meals: const [MealSlot.dinner, MealSlot.breakfast]);
    final expected = [
      for (final day in plan.days.take(fixedDays))
        for (final meal in day.meals) meal.dishId,
    ];
    final breakfasts = [
      for (final day in plan.days.take(fixedDays))
        for (final meal in day.meals)
          if (meal.slot == MealSlot.breakfast) meal.dishId,
    ];
    expect(breakfasts, isNotEmpty, reason: 'breakfasts are planned every day once added');
    final cookings = fixedDayCookings(plan.days, library, const [4]);
    expect([for (final c in cookings) c.recipe.id], expected);
    for (final day in plan.days.take(fixedDays)) {
      for (final slot in day.free) {
        expect(day.meals.where((m) => m.slot == slot), isEmpty, reason: 'a free slot buys nothing');
      }
    }
    final dinnerOnly = planFromLibrary(library, start: start, length: 7);
    expect(
      fixedDayCookings(dinnerOnly.days, library, const [4]).length,
      lessThan(cookings.length),
      reason: 'adding breakfasts adds them to the list',
    );
  });
}

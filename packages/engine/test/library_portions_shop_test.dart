// What the app's plan carries (phase 3 completeness critic, 2026-12-17):
// - portions: PlanDay and Meal have no portion, and the recipe, Today and
//   Shop use the standard serving, so outside a whole day the planner keeps
//   every portion at 4/4 (it never picks a dish for a portion nobody sees);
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

  test('the app\'s plans keep every portion at 4/4, even with an energy floor given', () {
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
          expect(slot.portions, {'eater': 4}, reason: '$meals day ${slot.day} ${slot.meal}');
        }
      }
    }
  });

  test('a whole day may still raise portions toward the 0003 floor (not offered in the app)', () {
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

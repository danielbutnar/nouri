import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/features/plan_recipe/recipe_format.dart';

void main() {
  test('dishTime writes minutes and hours as the mockup does', () {
    expect(dishTime(5), '5 min');
    expect(dishTime(45), '45 min');
    expect(dishTime(60), '1 h');
    expect(dishTime(150), '2 h 30');
    expect(dishTime(180), '3 h');
  });

  test('levels, slots and servings', () {
    expect(Level.values.map(levelLabel), ['Easy', 'Medium', 'Slow cook', 'Weekend']);
    expect(slotLabel(MealSlot.dinner), 'Dinner');
    expect(servingsLabel(1), '1 serving');
    expect(servingsLabel(3), '3 servings');
  });

  test('kcalRange rounds the ends', () {
    expect(kcalRange(const NumberRange(519.6, 640.2)), '520–640 kcal');
  });

  test('dates for the day strip and start chips', () {
    final thu = DateTime.utc(2026, 12, 17);
    expect(weekdayTag(thu), 'THU');
    expect(dayAndDate(thu), 'Thu 17');
  });

  test('kitchenQuantity writes rounded amounts', () {
    expect(kitchenQuantity(const Amount.grams(600)), '600 g');
    expect(kitchenQuantity(const Amount.grams(1200)), '1,2 kg');
    expect(kitchenQuantity(const Amount.grams(1250)), '1,25 kg');
    expect(kitchenQuantity(const Amount.grams(1000)), '1 kg');
    expect(kitchenQuantity(const Amount.millilitres(30)), '30 ml');
    expect(kitchenQuantity(const Amount.millilitres(1500)), '1,5 l');
    expect(kitchenQuantity(const Amount.pieces(2)), '2 pieces');
    expect(kitchenQuantity(const Amount.pieces(0.5)), '0,5 piece');
    expect(kitchenQuantity(const Amount.pieces(1.5)), '1,5 pieces');
    expect(kitchenQuantity(const Amount.pieces(1)), '1 piece');
    expect(kitchenQuantity(const Amount(2, Unit.tbsp)), '2 tbsp');
    expect(kitchenQuantity(const Amount(1, Unit.clove)), '1 clove');
    expect(kitchenQuantity(const Amount(1.5, Unit.clove)), '1,5 cloves');
    expect(kitchenQuantity(const Amount(3, Unit.sprig)), '3 sprigs');
    expect(kitchenQuantity(const Amount(6, Unit.slice)), '6 slices');
    expect(kitchenQuantity(const Amount(1, Unit.jar)), '1 jar');
  });
}

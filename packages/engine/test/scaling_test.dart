// OWNER: plan_recipe feature agent. Remove the skips as the logic lands.
import 'package:test/test.dart';

void main() {
  group('scaleRecipe', () {
    test('3 to 6 servings doubles every amount and gram weight', () {},
        skip: 'TODO(plan_recipe)');
    test('steps are unchanged', () {}, skip: 'TODO(plan_recipe)');
  });
  group('potPortions', () {
    test('you 1,5 + Ana 1 + Mihai 0,5 is a pot for 3', () {},
        skip: 'TODO(plan_recipe)');
  });
}

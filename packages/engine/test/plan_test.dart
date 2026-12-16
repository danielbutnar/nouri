// OWNER: plan_recipe feature agent. Remove the skips as the logic lands.
import 'package:test/test.dart';

void main() {
  group('buildPlan', () {
    test('7 days from Wed 16 Dec end on Tue 22 Dec', () {},
        skip: 'TODO(plan_recipe)');
    test('the first 3 days are fixed, the rest are drafts', () {},
        skip: 'TODO(plan_recipe)');
    test('a swap replaces only its day and slot', () {},
        skip: 'TODO(plan_recipe)');
  });
}

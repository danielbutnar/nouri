// Independent review of the whole-day portions slice (2026-12-17): with a
// household, every portion the screens show and the Shop list buys is
// exactly the step the planner checked against the 0003 limits (a 1,5 share
// is never at 5/4, which would be shown rounded up to 2 portions), and the
// recipe's pot button names each eater's planned portion when the plan moved
// any of them, so the servings and the list add up to what it says.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/demo_mode.dart';
import 'package:nouri/data/repository.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/household_state.dart';
import 'package:nouri/features/plan_recipe/plan_portions.dart';
import 'package:nouri/features/plan_recipe/plan_state.dart';
import 'package:nouri/features/plan_recipe/recipe_state.dart';
import 'package:nouri/features/shop/shop_state.dart';

import '../support/seed.dart';

class _Household extends HouseholdController {
  _Household(this.initial);
  final List<Member> initial;
  @override
  List<Member> build() => initial;
}

const _owner = Member(id: ownerId, name: 'You', initials: 'Tu', role: MemberRole.owner, portions: 1.5);
const _ana = Member(id: 'ana', name: 'Ana', initials: 'A', role: MemberRole.adult, portions: 1);
const _mihai = Member(id: 'mihai', name: 'Mihai', initials: 'M', role: MemberRole.eaterCard, portions: 0.5);

/// About 405 kcal a serving: under the main-meal band, so a one-portion
/// share grows to 5/4.
const _low = 'cabbage-with-rice';

ProviderContainer _open(UserDataRepository store, List<Member> members) {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => demoNow),
      userDataProvider.overrideWithValue(store),
      demoContentProvider.overrideWithValue(false),
      householdProvider.overrideWith(() => _Household(members)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('a household: shown portions are whole quarters, the pot names them, servings and the list add up', () {
    final app = _open(setUpStore(), const [_owner, _ana, _mihai]);
    app.read(planSettingsProvider.notifier).swap(day: 0, slot: MealSlot.dinner, dishId: _low);
    final meal = app.read(planProvider).first.meal(MealSlot.dinner)!;
    expect(meal.dishId, _low);
    final eaters = app.read(planEatersProvider);
    expect([for (final e in eaters) e.shareQuarters], [6, 4, 2]);
    expect(meal.step('ana'), 5);
    for (final e in eaters) {
      expect(e.shareQuarters * meal.step(e.id) % 4, 0, reason: '${e.id} at ${meal.step(e.id)}/4');
    }

    final pot = mealPotQuarters(meal, eaters);
    expect(pot[1], 5);
    final text = plannedPotText(meal, eaters, const [_owner, _ana, _mihai])!;
    expect(text, 'you ${formatQuarters(pot[0])} · Ana 1¼ · Mihai ${formatQuarters(pot[2])}');
    expect(app.read(servingsProvider(_low)), servingsForQuarters(pot));

    final library = app.read(repositoryProvider).library!;
    final grams = gramsByShopClass(fixedDayCookingsFor(app.read(planProvider), library, eaters), library.shop);
    final lines = {for (final l in app.read(shoppingLinesProvider)) l.id: l.need.value};
    for (final MapEntry(:key, :value) in grams.entries) {
      expect(lines[key], closeTo(value, 1e-6), reason: key);
    }
  });

  test('a pot the plan kept at everyone\'s share says nothing new', () {
    const eaters = [LibraryEater(id: 'eater', shareQuarters: 6), LibraryEater(id: 'ana')];
    const usual = Meal(slot: MealSlot.dinner, dishId: 'x', time: '19:00');
    expect(plannedPotText(usual, eaters, const [_owner, _ana]), isNull);
    const raised = Meal(slot: MealSlot.dinner, dishId: 'x', time: '19:00', portions: {'ana': 5});
    expect(plannedPotText(raised, eaters, const [_owner, _ana]), 'you 1½ · Ana 1¼');
    // The owner listed after a member still comes first, as in householdEaters.
    expect(plannedPotText(raised, eaters, const [_ana, _owner]), 'you 1½ · Ana 1¼');
  });
}

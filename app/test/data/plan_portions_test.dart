// Whole-day portions slice (2026-12-17): the planner's portion step for the
// person reaches the plan's days, and the recipe screen (servings and the
// "1¼ portions for you" line), the Plan and Today cards and the shopping
// list use it. A main meal whose serving is under the main-meal energy band
// is raised a quarter at a time; one in the band keeps the usual portion.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/demo_mode.dart';
import 'package:nouri/data/repository.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/plan_recipe/plan_portions.dart';
import 'package:nouri/features/plan_recipe/plan_state.dart';
import 'package:nouri/features/plan_recipe/recipe_state.dart';
import 'package:nouri/features/shop/shop_state.dart';

import '../support/seed.dart';

ProviderContainer _open(UserDataRepository store) {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => demoNow),
      userDataProvider.overrideWithValue(store),
      demoContentProvider.overrideWithValue(false),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Cabbage with rice: about 405 kcal and 1,6 g salt a serving, so the
/// planner raises it to 5/4 (about 506 kcal, 2 g salt).
const _low = 'cabbage-with-rice';

void main() {
  test('formatQuarters says portions as a cook does', () {
    expect(formatQuarters(4), '1');
    expect(formatQuarters(5), '1¼');
    expect(formatQuarters(6), '1½');
    expect(formatQuarters(7), '1¾');
    expect(formatQuarters(3), '¾');
    expect(formatQuarters(8), '2');
  });

  test('ownPortionText is said only when the plan moved the portion', () {
    const eaters = [LibraryEater(id: 'eater')];
    const usual = Meal(slot: MealSlot.dinner, dishId: 'x', time: '19:00');
    const raised = Meal(slot: MealSlot.dinner, dishId: 'x', time: '19:00', portions: {'eater': 5});
    expect(ownPortionText(usual, eaters, romanian: false), isNull);
    expect(ownPortionText(raised, eaters, romanian: false), '1¼ portions for you');
    expect(ownPortionText(raised, eaters, romanian: true), '1¼ porții pentru tine');
    const share = [LibraryEater(id: 'eater', shareQuarters: 6)];
    expect(ownPortionText(raised, share, romanian: false), '2 portions for you', reason: '1,5 × 5/4 rounded up');
  });

  test('a low-energy main meal swapped in: raised on the plan, the recipe, and the shopping list', () {
    final app = _open(setUpStore());
    app.read(planSettingsProvider.notifier).swap(day: 0, slot: MealSlot.dinner, dishId: _low);
    final meal = app.read(planProvider).first.meal(MealSlot.dinner)!;
    expect(meal.dishId, _low);
    expect(meal.step('eater'), 5);

    expect(app.read(plannedMealProvider(_low))?.step('eater'), 5);
    expect(app.read(ownPortionTextProvider(_low)), '1¼ portions for you');
    expect(app.read(servingsProvider(_low)), 2, reason: '1¼ servings cooked as whole servings');

    // The list buys the chosen portions: what the engine sums at each
    // eater's step, a quarter more of every line of the raised dish.
    final library = app.read(repositoryProvider).library!;
    final eaters = app.read(planEatersProvider);
    final chosen = gramsByShopClass(fixedDayCookingsFor(app.read(planProvider), library, eaters), library.shop);
    final standard = gramsByShopClass(fixedDayCookings(app.read(planProvider), library, const [4]), library.shop);
    final lines = {for (final l in app.read(shoppingLinesProvider)) l.id: l.need.value};
    for (final MapEntry(:key, :value) in chosen.entries) {
      expect(lines[key], closeTo(value, 1e-6), reason: key);
    }
    final dish = library.recipes[_low]!;
    final classes = {
      for (final i in dish.ingredients)
        if (i.shop != null && !i.optional) i.shop!,
    };
    expect(classes, isNotEmpty);
    for (final c in classes) {
      expect(chosen[c]!, greaterThan(standard[c]!), reason: '$c: the raised portion buys more');
    }
  });

  test('a dish on the plan at its usual portion says nothing new', () {
    final app = _open(setUpStore());
    final days = app.read(planProvider);
    final usual = [
      for (final d in days)
        for (final m in d.meals)
          if (m.portions.isEmpty) m,
    ];
    expect(usual, isNotEmpty);
    expect(app.read(ownPortionTextProvider(usual.first.dishId)), isNull);
    expect(app.read(servingsProvider(usual.first.dishId)), 1);
  });

  test('Romanian: the portion line switches with the language', () {
    final app = _open(setUpStore());
    app.read(settingsProvider.notifier).setLanguage(Language.romanian);
    app.read(planSettingsProvider.notifier).swap(day: 0, slot: MealSlot.dinner, dishId: _low);
    expect(app.read(ownPortionTextProvider(_low)), '1¼ porții pentru tine');
  });
}

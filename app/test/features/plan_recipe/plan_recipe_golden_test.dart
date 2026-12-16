// Goldens of the plan and recipe screens in the states mockup A's boards
// show, plus states the boards do not (14 days, a draft day, the last
// cooking step). Compare with docs/design/v2/A/reference/boards-2.png and 3.
// Regenerate: flutter test --update-goldens test/features/plan_recipe
@Tags(['golden'])
library;

import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

Future<void> _golden(WidgetTester tester, String name) =>
    expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/$name.png'));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
  await precacheImages(tester);
}

void main() {
  testWidgets('plan board', (tester) async {
    await pumpRoute(tester, Routes.plan);
    await _golden(tester, 'plan');
  });

  testWidgets('plan, scrolled to the end of the day', (tester) async {
    await pumpRoute(tester, Routes.plan);
    await tester.drag(find.text('Your plan'), const Offset(0, -600));
    await tester.pumpAndSettle();
    await precacheImages(tester);
    await _golden(tester, 'plan_scrolled');
  });

  testWidgets('plan, a draft day', (tester) async {
    await pumpRoute(tester, Routes.plan);
    await _tap(tester, find.bySemanticsLabel('Sat 19 Dec, draft'));
    await _golden(tester, 'plan_draft_day');
  });

  testWidgets('plan length board', (tester) async {
    await pumpRoute(tester, Routes.planLength);
    await _golden(tester, 'plan_length');
  });

  testWidgets('plan of 14 days from Mon 21', (tester) async {
    await pumpRoute(tester, Routes.planLength);
    await _tap(tester, find.bySemanticsLabel('14 days'));
    await _tap(tester, find.text('Mon 21'));
    await _tap(tester, find.text('Apply to plan'));
    await tester.pump(const Duration(seconds: 3));
    await _golden(tester, 'plan_14_days');
  });

  testWidgets('swap board', (tester) async {
    await pumpRoute(tester, Routes.swap(1, MealSlot.dinner));
    await _golden(tester, 'swap');
  });

  testWidgets('recipe board', (tester) async {
    await pumpRoute(tester, Routes.recipe('fasole'));
    await _golden(tester, 'recipe');
  });

  testWidgets('recipe, range shown, 1 serving, scrolled to the method', (tester) async {
    // As if the dish's numbers had a source (the demo dishes are examples).
    await pumpRoute(tester, Routes.recipe('fasole'), repository: SourcedDemoRepository());
    await _tap(tester, find.text('Show range'));
    await _tap(tester, find.bySemanticsLabel('Fewer servings'));
    await _tap(tester, find.bySemanticsLabel('Fewer servings'));
    await tester.drag(find.text('Ingredients'), const Offset(0, -420));
    await tester.pumpAndSettle();
    await _golden(tester, 'recipe_method');
  });

  testWidgets('cook board: step 2 of 5', (tester) async {
    await pumpRoute(tester, Routes.cook('fasole'));
    await _tap(tester, find.text('Next step'));
    await _golden(tester, 'cook');
  });

  testWidgets('cook, last step with the timer', (tester) async {
    await pumpRoute(tester, Routes.cook('fasole'));
    for (var i = 0; i < 3; i++) {
      await _tap(tester, find.text('Next step'));
    }
    await tester.tap(find.text('Start timer · 15 min'));
    await tester.pump(const Duration(seconds: 1));
    await _golden(tester, 'cook_timer');
    await _tap(tester, find.text('Next step'));
    await _golden(tester, 'cook_last');
  });
}

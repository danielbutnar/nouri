// Taps every control on the plan, plan length, swap, recipe and cooking
// screens and checks what each one changes.
import 'package:engine/engine.dart';

import 'dart:ui' show Tristate;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The location on top: the last pushed page, sheet or tab.
String _location(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Navigator).first)).routerDelegate.currentConfiguration.last.matchedLocation;

Finder _toast(String text) => find.descendant(of: find.byType(NouriToast), matching: find.text(text));

/// The title of the day section below the strip.
Finder _section(String date) => find.text(date);

void main() {
  group('Plan', () {
    testWidgets('shows a 7-day plan from today with the first 3 days fixed', (tester) async {
      await pumpRoute(tester, Routes.plan);
      expect(find.text('WED 16 DEC – TUE 22 DEC'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('· Change'), findsOneWidget);
      for (final day in ['Wed 16 Dec', 'Thu 17 Dec', 'Fri 18 Dec']) {
        expect(find.bySemanticsLabel('$day, fixed'), findsOneWidget);
      }
      for (final day in ['Sat 19 Dec', 'Sun 20 Dec', 'Mon 21 Dec', 'Tue 22 Dec']) {
        expect(find.bySemanticsLabel('$day, draft'), findsOneWidget);
      }
      expect(find.text('Fixed: shopping is set'), findsOneWidget);
      expect(find.text('Draft: still adjusts'), findsOneWidget);
      expect(_section('Wed 16 Dec'), findsOneWidget);
      expect(find.text('Fixed'), findsOneWidget);
      expect(find.text('DINNER · 19:00'), findsOneWidget);
      expect(find.text('Tocăniță de fasole'), findsOneWidget);
      expect(find.text('45 min · Easy'), findsOneWidget);
    });

    testWidgets('a day chip selects its day', (tester) async {
      await pumpRoute(tester, Routes.plan);
      await _tap(tester, find.bySemanticsLabel('Thu 17 Dec, fixed'));
      expect(_section('Thu 17 Dec'), findsOneWidget);
      expect(find.text('Păstrăv la grătar'), findsOneWidget);
      expect(find.text('Leftovers from last night'), findsOneWidget);

      await _tap(tester, find.bySemanticsLabel('Sat 19 Dec, draft'));
      expect(_section('Sat 19 Dec'), findsOneWidget);
      expect(find.text('Draft'), findsOneWidget);
      expect(find.text('Ciorbă de burtă'), findsOneWidget);
    });

    testWidgets('Swap on the main meal opens three ideas; picking one replaces the meal', (tester) async {
      await pumpRoute(tester, Routes.plan);
      await _tap(tester, find.bySemanticsLabel('Sat 19 Dec, draft'));
      await _tap(tester, find.text('Swap'));
      expect(find.text('Swap dinner, Sat 19 Dec'), findsOneWidget);
      expect(find.text('Three ideas that fit your week'), findsOneWidget);
      expect(find.text('Fish counter, 30 min'), findsOneWidget);
      expect(find.text('Rice at home'), findsOneWidget);
      expect(find.text('Cheapest this week'), findsOneWidget);

      await tester.tap(find.text('Păstrăv la grătar'));
      await tester.pumpAndSettle();
      expect(find.text('Swap dinner, Sat 19 Dec'), findsNothing);
      expect(_toast('Păstrăv la grătar is in. Still a draft, change it any time.'), findsOneWidget);
      expect(find.text('Păstrăv la grătar'), findsOneWidget);
      expect(find.text('Ciorbă de burtă'), findsNothing);
      expect(_location(tester), Routes.plan);
    });

    testWidgets('swapping on a fixed day adds it to this week\'s list', (tester) async {
      await pumpRoute(tester, Routes.plan);
      await _tap(tester, find.bySemanticsLabel('Swap breakfast'));
      expect(find.text('Swap breakfast, Wed 16 Dec'), findsOneWidget);
      expect(find.text('Omletă cu legume'), findsOneWidget);
      expect(find.text('Ovăz cu iaurt și fructe'), findsNWidgets(1)); // Only on the plan behind.

      await tester.tap(find.text('Zacuscă pe pâine'));
      await tester.pumpAndSettle();
      expect(_toast("Zacuscă pe pâine is in. Added to this week's list."), findsOneWidget);
      expect(find.text('Zacuscă pe pâine'), findsOneWidget);
    });

    testWidgets('the lunch swap button and the sheet close button', (tester) async {
      await pumpRoute(tester, Routes.plan);
      await _tap(tester, find.bySemanticsLabel('Swap lunch'));
      expect(find.text('Swap lunch, Wed 16 Dec'), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('Close'));
      expect(find.text('Swap lunch, Wed 16 Dec'), findsNothing);
      expect(find.text('Supă cremă de legume'), findsOneWidget);
    });

    testWidgets('a meal card opens its recipe, and Back returns to the plan', (tester) async {
      await pumpRoute(tester, Routes.plan);
      await _tap(tester, find.text('Tocăniță de fasole'));
      expect(_location(tester), Routes.recipe('fasole'));
      expect(find.text('EXAMPLE RECIPE · FROM YOUR PLAN'), findsOneWidget);

      await _tap(tester, find.bySemanticsLabel('Back'));
      expect(_location(tester), Routes.plan);

      await _tap(tester, find.text('Ovăz cu iaurt și fructe'));
      expect(_location(tester), Routes.recipe('ovaz'));
      await _tap(tester, find.bySemanticsLabel('Back'));

      await _tap(tester, find.text('Supă cremă de legume'));
      expect(_location(tester), Routes.recipe('supa'));
    });

    testWidgets('a deep-linked swap selects the day behind the sheet', (tester) async {
      await pumpRoute(tester, Routes.swap(1, MealSlot.dinner));
      expect(find.text('Swap dinner, Thu 17 Dec'), findsOneWidget);
      expect(_section('Thu 17 Dec'), findsOneWidget);
    });

    testWidgets('the shopping card prices days 1 to 3 and opens the Shop tab', (tester) async {
      await pumpRoute(tester, Routes.plan);
      expect(find.text('SHOPPING FOR DAYS 1 TO 3'), findsOneWidget);
      expect(find.text('12 items · 152,67 lei'), findsOneWidget);

      await _tap(tester, find.text('12 items · 152,67 lei'));
      expect(_location(tester), Routes.shop);
    });
  });

  group('Plan length', () {
    testWidgets('opens on the current plan and Close keeps it', (tester) async {
      await pumpRoute(tester, Routes.plan);
      await _tap(tester, find.text('· Change'));
      expect(find.text('Plan settings'), findsOneWidget);
      expect(
        find.text('7 days, Wed 16 Dec to Tue 22 Dec. Days 1 to 3 are fixed; days 4 to 7 stay drafts you can change.'),
        findsOneWidget,
      );
      expect(tester.getSemantics(find.bySemanticsLabel('7 days')).flagsCollection.isSelected, Tristate.isTrue);

      await _tap(tester, find.bySemanticsLabel('3 days'));
      await _tap(tester, find.bySemanticsLabel('Close'));
      expect(find.text('Plan settings'), findsNothing);
      expect(find.text('WED 16 DEC – TUE 22 DEC'), findsOneWidget);
    });

    testWidgets('every length and start updates the summary', (tester) async {
      await pumpRoute(tester, Routes.planLength);
      await _tap(tester, find.bySemanticsLabel('3 days'));
      expect(find.text('3 days, Wed 16 Dec to Fri 18 Dec. All 3 days are fixed.'), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('5 days'));
      await _tap(tester, find.text('Thu 17'));
      expect(
        find.text('5 days, Thu 17 Dec to Mon 21 Dec. Days 1 to 3 are fixed; days 4 to 5 stay drafts you can change.'),
        findsOneWidget,
      );
      await _tap(tester, find.text('Sat 19'));
      expect(find.textContaining('5 days, Sat 19 Dec to Wed 23 Dec.'), findsOneWidget);
      await _tap(tester, find.descendant(of: find.byType(NouriSheet), matching: find.text('Today')));
      expect(find.textContaining('5 days, Wed 16 Dec to Sun 20 Dec.'), findsOneWidget);
    });

    testWidgets('Apply rebuilds the plan: 14 days from Mon 21, swaps dropped', (tester) async {
      await pumpRoute(tester, Routes.plan);
      await _tap(tester, find.bySemanticsLabel('Swap breakfast'));
      await _tap(tester, find.text('Omletă cu legume'));
      expect(find.text('Omletă cu legume'), findsOneWidget);

      await tester.drag(find.text('Omletă cu legume'), const Offset(0, 600));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('· Change'));
      await _tap(tester, find.bySemanticsLabel('14 days'));
      await _tap(tester, find.text('Mon 21'));
      expect(
        find.text('14 days, Mon 21 Dec to Sun 3 Jan. Days 1 to 3 are fixed; days 4 to 14 stay drafts you can change.'),
        findsOneWidget,
      );
      await _tap(tester, find.text('Apply to plan'));

      expect(find.text('Plan settings'), findsNothing);
      expect(_toast('Plan set to 14 days from Mon 21 Dec'), findsOneWidget);
      expect(find.text('MON 21 DEC – SUN 3 JAN'), findsOneWidget);
      expect(find.text('14'), findsOneWidget);
      expect(_section('Mon 21 Dec'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r', (fixed|draft)$')), findsNWidgets(14));
      expect(find.bySemanticsLabel('Wed 23 Dec, fixed'), findsOneWidget);
      expect(find.bySemanticsLabel('Thu 24 Dec, draft'), findsOneWidget);
      expect(find.text('Omletă cu legume'), findsNothing); // Mon 21 breakfast from the rotation again.

      // The strip scrolls sideways to the last day.
      await tester.drag(find.bySemanticsLabel('Mon 21 Dec, fixed'), const Offset(-600, 0));
      await tester.pumpAndSettle();
      await _tap(tester, find.bySemanticsLabel('Sun 3 Jan, draft'));
      expect(_section('Sun 3 Jan'), findsOneWidget);
    });

    testWidgets('a 3-day plan has only fixed days', (tester) async {
      await pumpRoute(tester, Routes.planLength);
      await _tap(tester, find.bySemanticsLabel('3 days'));
      await _tap(tester, find.text('Apply to plan'));
      expect(find.text('WED 16 DEC – FRI 18 DEC'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r', draft$')), findsNothing);
    });
  });

  group('Recipe', () {
    testWidgets('shows the dish, facts, pot, ingredients and method', (tester) async {
      await pumpRoute(tester, Routes.recipe('fasole'));
      expect(find.text('Tocăniță de fasole'), findsOneWidget);
      expect(find.text('White beans, tomato and smoked sausage'), findsOneWidget);
      expect(find.text('45 min'), findsOneWidget);
      expect(find.text('Easy'), findsOneWidget);
      expect(find.text('Household pot: you 1,5 · Ana 1 · Mihai 0,5'), findsOneWidget);
      expect(find.text('4 of 6 already at home'), findsOneWidget);
      expect(find.text('At home'), findsNWidgets(4));
      expect(find.text('3 servings'), findsOneWidget);
      for (final amount in ['600 g', '250 g', '2 pieces', '400 g', '2 tbsp', '30 ml']) {
        expect(find.text(amount), findsOneWidget, reason: amount);
      }
      await tester.scrollUntilVisible(find.text('Finish with parsley. Serve with bread and pickles.'), 200);
      expect(find.text('Timer: 8 min'), findsOneWidget);
    });

    testWidgets('an example recipe says so and shows no numbers', (tester) async {
      await pumpRoute(tester, Routes.recipe('fasole'));
      expect(find.text('EXAMPLE RECIPE · FROM YOUR PLAN'), findsOneWidget);
      expect(find.text('Not sourced yet'), findsOneWidget);
      expect(find.text('Show range'), findsNothing);
    });

    testWidgets('Show range toggles the per-portion energy range', (tester) async {
      await pumpRoute(tester, Routes.recipe('fasole'), repository: SourcedDemoRepository());
      await _tap(tester, find.text('Show range'));
      expect(find.text('520–640 kcal'), findsOneWidget);
      await _tap(tester, find.text('520–640 kcal'));
      expect(find.text('Show range'), findsOneWidget);
    });

    testWidgets('the servings stepper rescales every amount, from 1 to 8 servings', (tester) async {
      await pumpRoute(tester, Routes.recipe('fasole'));
      await _tap(tester, find.bySemanticsLabel('More servings'));
      expect(find.text('4 servings'), findsOneWidget);
      expect(find.text('800 g'), findsOneWidget);
      expect(find.text('330 g'), findsOneWidget); // 250 g sausage x 4/3.

      for (var i = 0; i < 3; i++) {
        await _tap(tester, find.bySemanticsLabel('Fewer servings'));
      }
      expect(find.text('1 serving'), findsOneWidget);
      expect(find.text('200 g'), findsOneWidget);
      expect(find.text('0,5 piece'), findsOneWidget); // 2 onions / 3, to the nearest half.
      expect(find.text('10 ml'), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('Fewer servings'));
      expect(find.text('1 serving'), findsOneWidget);

      for (var i = 0; i < 9; i++) {
        await _tap(tester, find.bySemanticsLabel('More servings'));
      }
      expect(find.text('8 servings'), findsOneWidget);
      expect(find.text('1,6 kg'), findsOneWidget);
      expect(find.text('4 of 6 already at home'), findsOneWidget);
    });

    testWidgets('the household pot opens the household', (tester) async {
      await pumpRoute(tester, Routes.recipe('fasole'));
      await _tap(tester, find.text('Household pot: you 1,5 · Ana 1 · Mihai 0,5'));
      expect(_location(tester), Routes.household);
    });

    testWidgets('Back without history goes to the plan', (tester) async {
      await pumpRoute(tester, Routes.recipe('fasole'));
      await _tap(tester, find.bySemanticsLabel('Back'));
      expect(_location(tester), Routes.plan);
    });

    testWidgets('Start cooking opens cooking mode with the chosen servings', (tester) async {
      await pumpRoute(tester, Routes.recipe('fasole'));
      await _tap(tester, find.bySemanticsLabel('More servings'));
      await _tap(tester, find.text('Start cooking'));
      expect(_location(tester), Routes.cook('fasole'));
      expect(find.text('STEP 1 OF 5'), findsOneWidget);
      expect(find.text('TOCĂNIȚĂ DE FASOLE · 4 SERVINGS'), findsOneWidget);
    });
  });

  group('Cooking mode', () {
    testWidgets('Next and Back move through the steps', (tester) async {
      await pumpRoute(tester, Routes.cook('fasole'));
      expect(find.text('Soften the chopped onions in the oil, about 8 minutes.'), findsOneWidget);
      expect(find.text('UP NEXT · STEP 2'), findsOneWidget);
      expect(find.text('Back'), findsNothing);

      await _tap(tester, find.text('Next step'));
      expect(find.text('STEP 2 OF 5'), findsOneWidget);
      expect(find.text('Add the sliced sausage and brown it lightly.'), findsOneWidget);
      expect(find.text('Stir in the tomatoes and the paste. Simmer until it thickens.'), findsOneWidget);

      await _tap(tester, find.text('Back'));
      expect(find.text('STEP 1 OF 5'), findsOneWidget);
      expect(find.text('Back'), findsNothing);
    });

    testWidgets('the step timer counts down, stops on tap and says when it is done', (tester) async {
      await pumpRoute(tester, Routes.cook('fasole'));
      await tester.tap(find.text('Start timer · 8 min'));
      await tester.pump();
      expect(find.text('Timer running · 8:00'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Timer running · 7:59'), findsOneWidget);

      await tester.tap(find.text('Timer running · 7:59'));
      await tester.pump();
      expect(find.text('Start timer · 8 min'), findsOneWidget);

      await tester.tap(find.text('Start timer · 8 min'));
      await tester.pump(const Duration(minutes: 8));
      await tester.pump();
      expect(find.text('Start timer · 8 min'), findsOneWidget);
      expect(_toast('Step 1 timer is done.'), findsOneWidget);
      await tester.pump(NouriDurations.toast);
    });

    testWidgets('moving to another step stops the timer', (tester) async {
      await pumpRoute(tester, Routes.cook('fasole'));
      await tester.tap(find.text('Start timer · 8 min'));
      await tester.pump();
      await _tap(tester, find.text('Next step'));
      expect(find.text('Start timer · 5 min'), findsOneWidget);
    });

    testWidgets('the last step has no timer and Done cooking returns to the recipe', (tester) async {
      await pumpRoute(tester, Routes.recipe('fasole'));
      await _tap(tester, find.text('Start cooking'));
      for (var i = 0; i < 4; i++) {
        await _tap(tester, find.text('Next step'));
      }
      expect(find.text('STEP 5 OF 5'), findsOneWidget);
      expect(find.text('LAST STEP'), findsOneWidget);
      expect(find.text("Serve it. Nouri puts dinner on today's card when you tap Done."), findsOneWidget);
      expect(find.textContaining('Start timer'), findsNothing);
      expect(find.text('Next step'), findsNothing);

      await _tap(tester, find.text('Done cooking'));
      expect(_location(tester), Routes.recipe('fasole'));
      expect(
        find.descendant(
          of: find.byType(NouriToast),
          matching: find.textContaining("Enjoy. Dinner is on today's card at your usual bowl"),
        ),
        findsOneWidget,
      );
    });

    testWidgets('Close returns to the recipe, and starts over next time', (tester) async {
      await pumpRoute(tester, Routes.recipe('fasole'));
      await _tap(tester, find.text('Start cooking'));
      await _tap(tester, find.text('Next step'));
      await _tap(tester, find.bySemanticsLabel('Close cooking mode'));
      expect(_location(tester), Routes.recipe('fasole'));

      await _tap(tester, find.text('Start cooking'));
      expect(find.text('STEP 1 OF 5'), findsOneWidget);
    });

    testWidgets('Close without history goes to the recipe', (tester) async {
      await pumpRoute(tester, Routes.cook('ciorba'));
      expect(find.text('Start timer · 120 min'), findsOneWidget);
      await _tap(tester, find.bySemanticsLabel('Close cooking mode'));
      expect(_location(tester), Routes.recipe('ciorba'));
    });
  });

  group('Accessibility', () {
    for (final (name, location) in [
      ('plan', Routes.plan),
      ('plan length', Routes.planLength),
      ('swap', '/plan/swap/1/dinner'),
      ('recipe', Routes.recipe('fasole')),
      ('cook', Routes.cook('fasole')),
    ]) {
      testWidgets('$name meets the 44 px tap target and label guidelines', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpRoute(tester, location);
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }
  });
}

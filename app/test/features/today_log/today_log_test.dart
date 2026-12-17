// Taps every control of Today and the logging flow and checks what it does.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/chat_screen.dart';
import 'package:nouri/features/plan_recipe/recipe_screen.dart';
import 'package:nouri/features/today_log/add_sheet.dart';
import 'package:nouri/features/today_log/camera_screen.dart';
import 'package:nouri/features/today_log/guess_screen.dart';
import 'package:nouri/features/today_log/learned_screen.dart';
import 'package:nouri/features/today_log/portion_screen.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/features/today_log/today_screen.dart';
import 'package:nouri/features/today_log/water_screen.dart';
import 'package:nouri/features/today_log/widgets/week_cards.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

/// Scrolls [finder] into view only when it is off screen, then taps it.
/// Targets under the floating Tell Nouri bar or a toast (the bottom 260 px) are
/// scrolled up first too.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).first);
  }
  final target = finder.first;
  final center = tester.getCenter(target);
  if (!(Offset.zero & Size(phone.width, phone.height - 260)).contains(center)) {
    // Brought near the top, clear of the bar and of a toast above it.
    final element = target.evaluate().single;
    if (Scrollable.maybeOf(element) != null) {
      await tester.runAsync(() => Scrollable.ensureVisible(element, alignment: 0.2));
    } else {
      await tester.ensureVisible(target);
    }
    await tester.pumpAndSettle();
  }
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) => tapOn(tester, find.text(text));

Future<void> tapLabel(WidgetTester tester, String label) => tapOn(tester, find.bySemanticsLabel(label));

/// The app's provider container.
ProviderContainer container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(Navigator).first));

/// The number on the water card.
String water(WidgetTester tester) => tester.widget<WaterCard>(find.byType(WaterCard)).count;

/// Scrolls Today until the water card is built and on screen.
Future<void> showWater(WidgetTester tester) async {
  await tester.scrollUntilVisible(find.byType(WaterCard), 200, scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
}

/// When the mockup's lunch photo is taken (a log is stamped with the clock's
/// time, audit pre-pass FSD-4, and goes on the clock's slot, BC-3).
final lunchNow = DateTime(2026, 12, 16, 13, 20);

/// When the mockup's snacks are added.
final snackNow = DateTime(2026, 12, 16, 13, 40);

void main() {
  group('Today', () {
    testWidgets('Not today pauses prompts with a toast, and Undo brings the button back', (tester) async {
      await pumpRoute(tester, '/today');
      await tapText(tester, 'Not today');
      expect(find.text('Logged as a rest day. No prompts until tomorrow.'), findsOneWidget);
      expect(find.text('A rest day. It counts as a complete day; no prompts until tomorrow.'), findsOneWidget);
      expect(find.text('Not today'), findsNothing);

      await tapText(tester, 'Undo');
      expect(find.text('Not today'), findsOneWidget);
      expect(find.textContaining('A rest day'), findsNothing);
    });

    testWidgets("the hero shows tonight's dinner from the plan and opens its recipe", (tester) async {
      await pumpRoute(tester, '/today');
      expect(find.text('Tocăniță de fasole'), findsOneWidget);
      expect(find.text('45 min · Easy · pot for 3'), findsOneWidget);
      await tapOn(
        tester,
        find.bySemanticsLabel(
          'Tonight, an example dish: Tocăniță de fasole, 45 min · Easy · pot for 3. Open the recipe',
        ),
      );
      expect(find.byType(RecipeScreen), findsOneWidget);
    });

    testWidgets('an example dish says it has no sourced numbers instead of showing any', (tester) async {
      await pumpRoute(tester, '/today');
      expect(find.text('TONIGHT · EXAMPLE DINNER AT 19:00'), findsOneWidget);
      await tapText(tester, 'Ovăz cu iaurt și fructe');
      expect(find.textContaining('kcal'), findsNothing);
      expect(
        find.text("Example dish: its numbers have no checked source yet, so Nouri doesn't show them."),
        findsOneWidget,
      );
    });

    testWidgets('a meal opens its ranges one tap down and closes again', (tester) async {
      await pumpRoute(tester, '/today', repository: SourcedDemoRepository());
      expect(find.text('380–450 kcal'), findsNothing);
      await tapText(tester, 'Ovăz cu iaurt și fructe');
      expect(find.text('380–450 kcal'), findsOneWidget);
      expect(find.text('16–20 g protein'), findsOneWidget);
      await tapText(tester, 'Ovăz cu iaurt și fructe');
      expect(find.text('380–450 kcal'), findsNothing);
    });

    testWidgets('water goes up and down by a glass against the range, never below 0', (tester) async {
      await pumpRoute(tester, '/today');
      await showWater(tester);
      expect(water(tester), '5');
      // The demo profile is a man of 36 in the EU: 1,75 to 2 l of drinks.
      expect(find.text('of 7–8 glasses'), findsOneWidget);
      await tapLabel(tester, 'One more glass');
      expect(water(tester), '6');
      for (var i = 0; i < 4; i++) {
        await tapLabel(tester, 'One more glass');
      }
      // Past the range is fine: no cap at the goal, no fanfare.
      expect(water(tester), '10');
      await tapLabel(tester, 'One glass less');
      expect(water(tester), '9');
      for (var i = 0; i < 12; i++) {
        await tapLabel(tester, 'One glass less');
      }
      expect(water(tester), '0');
    });

    testWidgets('the water card opens the water page, and back returns to Today', (tester) async {
      await pumpRoute(tester, '/today');
      await showWater(tester);
      await tapOn(tester, find.text('WATER'));
      expect(find.byType(WaterScreen), findsOneWidget);
      await tapLabel(tester, 'Back');
      expect(find.byType(WaterScreen), findsNothing);
      expect(find.byType(TodayScreen), findsOneWidget);
    });

    testWidgets('Add on the empty lunch opens the Add sheet', (tester) async {
      // At 13:20: the empty lunch card shows once lunch has come (FSD-8).
      await pumpRoute(tester, '/today', now: lunchNow);
      await tapText(tester, 'Add');
      expect(find.byType(AddSheet), findsOneWidget);
    });

    testWidgets('the Tell Nouri bar opens the chat', (tester) async {
      await pumpRoute(tester, '/today');
      await tapText(tester, 'Tell Nouri what you ate…');
      expect(find.byType(ChatScreen), findsOneWidget);
    });
  });

  group('Add sheet', () {
    testWidgets('a usual adds a snack to Today with one tap', (tester) async {
      await pumpRoute(tester, '/today/add', now: snackNow);
      await tapText(tester, 'Un măr');
      expect(find.byType(AddSheet), findsNothing);
      // The one personal line back (audit T4): breakfast and this make today count.
      expect(find.text('Added: Un măr. Second meal today, so today counts.'), findsOneWidget);
      expect(find.text('Snack · 13:40'), findsOneWidget);
    });

    testWidgets('Say it shows what Nouri heard and adds both items', (tester) async {
      await pumpRoute(tester, '/today/add', now: snackNow);
      await tapText(tester, 'Say it');
      expect(find.text('EXAMPLE · HEARD YOU SAY'), findsOneWidget);
      // In the field the keyboard's microphone types into, and on the match.
      expect(find.text('Un iaurt și un măr'), findsNWidgets(2));
      expect(find.text('SAY WHAT YOU ATE'), findsOneWidget);
      expect(find.text('QUICK ADD · EXAMPLE MEALS'), findsNothing);
      await tapText(tester, 'Add to today');
      expect(find.text('Iaurt'), findsOneWidget);
      expect(find.text('Un măr'), findsOneWidget);
      expect(find.text('Snack · 13:40'), findsNWidgets(2));
      expect(find.text('Added: Un măr. Second meal today, so today counts.'), findsOneWidget);
    });

    testWidgets('Barcode shows the label match and adds it', (tester) async {
      await pumpRoute(tester, '/today/add');
      await tapText(tester, 'Barcode');
      expect(find.text('From the label, so this one is exact.'), findsOneWidget);
      await tapText(tester, 'Add to today');
      expect(find.text('Iaurt grecesc, 150 g'), findsOneWidget);
    });

    testWidgets('Type it shows a text field and the best match; tapping the mode again closes it', (tester) async {
      await pumpRoute(tester, '/today/add');
      await tapText(tester, 'Type it');
      expect(find.text('WHAT DID YOU EAT?'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'omletă');
      expect(find.text('omletă'), findsOneWidget);
      expect(find.text('Omletă cu legume, 2 eggs'), findsOneWidget);

      await tapText(tester, 'Type it');
      expect(find.text('WHAT DID YOU EAT?'), findsNothing);
      expect(find.text('QUICK ADD · EXAMPLE MEALS'), findsOneWidget);

      await tapText(tester, 'Type it');
      await tapText(tester, 'Add to today');
      expect(find.text('Omletă, 2 eggs'), findsOneWidget);
    });

    testWidgets('demo: only a start of the demo words of 3 letters or more is matched', (tester) async {
      // Audit pre-pass FSD-3: typing "o" matched and logged a 2-egg omelette.
      await pumpRoute(tester, '/today/add');
      await tapText(tester, 'Type it');
      await tester.enterText(find.byType(EditableText), 'o');
      await tester.pump();
      expect(find.text('Add to today'), findsNothing);
      await tester.enterText(find.byType(EditableText), 'din 2 ouă');
      await tester.pump();
      expect(find.text('Add to today'), findsNothing);
      await tester.enterText(find.byType(EditableText), 'oml');
      await tester.pump();
      expect(find.text('Add to today'), findsOneWidget);
    });

    testWidgets('family build: Say it, Barcode and Type it start empty, match nothing and add nothing', (tester) async {
      // Audit pre-pass FSD-3: the family build offered mockup A's examples as
      // if Nouri had heard, scanned or matched them.
      await pumpRoute(tester, '/today/add', demo: false);
      final container = ProviderScope.containerOf(tester.element(find.byType(AddSheet)));
      final extrasBefore = container.read(todayProvider).extras.length;
      await tapText(tester, 'Say it');
      expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, isEmpty);
      expect(find.text('Add to today'), findsNothing);
      expect(find.text("Nouri can't read your own words yet, so nothing is matched or added."), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Un iaurt și un măr');
      await tester.pump();
      expect(find.text('Add to today'), findsNothing);

      await tapText(tester, 'Barcode');
      expect(find.text('Add to today'), findsNothing);
      expect(find.text("Nouri can't scan barcodes yet, so nothing is added."), findsOneWidget);

      await tapText(tester, 'Type it');
      expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, isEmpty);
      await tester.enterText(find.byType(EditableText), 'omletă din 2 ouă');
      await tester.pump();
      expect(find.text('Add to today'), findsNothing);
      expect(container.read(todayProvider).extras.length, extrasBefore);
    });

    testWidgets('from another tab, adding lands on Today', (tester) async {
      await pumpRoute(tester, '/plan/add');
      await tapText(tester, 'Zacuscă pe pâine');
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.text('Added: Zacuscă pe pâine. Second meal today, so today counts.'), findsOneWidget);
    });

    testWidgets('Close dismisses the sheet', (tester) async {
      await pumpRoute(tester, '/today/add');
      await tapLabel(tester, 'Close');
      expect(find.byType(AddSheet), findsNothing);
    });
  });

  group('Photo flow', () {
    testWidgets('photo, guess, portion and learned put lunch on Today', (tester) async {
      await pumpRoute(tester, '/today/add', repository: SourcedDemoRepository(), now: lunchNow);
      await tapText(tester, 'Take a photo');
      expect(find.byType(CameraScreen), findsOneWidget);
      expect(find.byType(AddSheet), findsNothing);
      // The camera and the guess are examples until recognition is built.
      expect(find.text('Example photo: the camera comes later'), findsOneWidget);

      await tapLabel(tester, 'Take photo');
      expect(find.byType(GuessScreen), findsOneWidget);
      expect(
        find.text('An example: photo recognition comes later, so Nouri shows how a photo is logged.'),
        findsOneWidget,
      );
      expect(find.text('Fairly sure'), findsOneWidget);
      expect(find.text('1 large bowl, with bread and hot pepper'), findsOneWidget);

      // An alternative becomes the dish, and Nouri says it is the user's pick.
      await tapText(tester, 'Ciorbă rădăuțeană');
      expect(find.text('Your pick'), findsOneWidget);
      expect(find.text('Ciorbă rădăuțeană'), findsNWidgets(2));

      // Sides tick on and off.
      await tapText(tester, 'Hot pepper');
      expect(find.text('1 large bowl, with bread'), findsOneWidget);
      await tapText(tester, 'Extra smântână');
      expect(find.text('1 large bowl, with bread and extra smântână'), findsOneWidget);

      await tapText(tester, "That's right");
      expect(find.byType(PortionScreen), findsOneWidget);
      expect(find.text('Confirm: large bowl'), findsOneWidget);
      await tapText(tester, 'Small bowl');
      expect(find.text('Confirm: small bowl'), findsOneWidget);
      await tapText(tester, 'Confirm: small bowl');

      expect(find.byType(LearnedScreen), findsOneWidget);
      expect(find.textContaining('a small bowl is about 250 ml'), findsOneWidget);
      // The first bowl is saved as the person's own, and the card says so plainly.
      expect(find.text('Saved: your bowl holds about 250 ml (small bowl). You can change it in Me.'), findsOneWidget);
      expect(find.text('Small bowl · bread, extra smântână'), findsOneWidget);

      // Not right? goes back to the sizes, keeping the choice.
      await tapText(tester, 'Not right? Change the size');
      expect(find.byType(PortionScreen), findsOneWidget);
      await tapText(tester, 'Usual bowl');
      await tapText(tester, 'Confirm: usual bowl');
      await tapText(tester, 'Back to Today');

      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.text('Lunch added: Ciorbă rădăuțeană. Second meal today, so today counts.'), findsOneWidget);
      expect(find.text('Just added'), findsOneWidget);
      // The tray's sides are kept with the meal and shown (audit pre-pass
      // BC-8); before, the ticks changed only the preview.
      expect(find.text('Usual bowl · from your photo · 13:20 · with bread, extra smântână'), findsOneWidget);
      expect(container(tester).read(todayProvider).lunch?.sides, ['bread', 'smantana']);
      expect(find.text('Add it if you like. A photo is enough.'), findsNothing);

      // The new lunch opens its ranges, scaled to the bowl by the engine.
      await tapText(tester, 'Ciorbă rădăuțeană');
      expect(find.text('430–520 kcal'), findsOneWidget);
      expect(find.text('26–32 g protein'), findsOneWidget);
    });

    testWidgets('the lunch is saved when the Learned screen says "Saved", before Back to Today', (tester) async {
      // Audit pre-pass FSD-2: closing the app on the Learned screen lost the meal.
      await pumpRoute(tester, '/log/portion', now: lunchNow);
      final container = ProviderScope.containerOf(tester.element(find.byType(PortionScreen)));
      expect(container.read(todayProvider).lunch, isNull);
      await tapText(tester, 'Confirm: large bowl');
      expect(find.byType(LearnedScreen), findsOneWidget);
      expect(container.read(todayProvider).lunch?.name, 'Ciorbă de burtă');
    });

    testWidgets('a large bowl shows the engine ranges for a large bowl', (tester) async {
      await pumpRoute(tester, '/log/portion', repository: SourcedDemoRepository(), now: lunchNow);
      await tapText(tester, 'Confirm: large bowl');
      await tapText(tester, 'Back to Today');
      await tapText(tester, 'Ciorbă de burtă');
      expect(find.text('560–680 kcal'), findsOneWidget);
      expect(find.text('34–42 g protein'), findsOneWidget);
    });

    testWidgets('Close on the camera goes back to Today', (tester) async {
      await pumpRoute(tester, '/today/add');
      await tapText(tester, 'Take a photo');
      await tapLabel(tester, 'Close camera');
      expect(find.byType(CameraScreen), findsNothing);
      expect(find.byType(TodayScreen), findsOneWidget);
    });

    testWidgets('Retake and the back button on the guess return to the camera', (tester) async {
      await pumpRoute(tester, '/log/camera');
      await tapLabel(tester, 'Take photo');
      await tapText(tester, 'Retake');
      expect(find.byType(CameraScreen), findsOneWidget);
      await tapLabel(tester, 'Take photo');
      await tapLabel(tester, 'Retake photo');
      expect(find.byType(CameraScreen), findsOneWidget);
    });

    testWidgets('a new photo starts from Nouri’s own guess again', (tester) async {
      await pumpRoute(tester, '/log/camera');
      await tapLabel(tester, 'Take photo');
      await tapText(tester, 'Ciorbă de perișoare');
      await tapText(tester, 'Retake');
      await tapLabel(tester, 'Take photo');
      expect(find.text('Fairly sure'), findsOneWidget);
    });

    testWidgets('on a 320 x 568 phone the guess actions sit on an opaque paper bar', (tester) async {
      // Audit pre-pass A11Y-10: the chips drew under the see-through Retake.
      await pumpRoute(tester, '/log/guess', size: const Size(320, 568));
      final backing = find.ancestor(
        of: find.text('Retake'),
        matching: find.byWidgetPredicate((w) => w is ColoredBox && w.color == NouriColors.paper),
      );
      expect(backing, findsOneWidget);
      expect(tester.getRect(backing).bottom, 568);
      expect(tester.getRect(backing).contains(tester.getCenter(find.text('Retake'))), isTrue);
    });

    testWidgets('Back on the portion step returns to the guess', (tester) async {
      await pumpRoute(tester, '/log/guess');
      await tapText(tester, "That's right");
      await tapLabel(tester, 'Back');
      expect(find.byType(GuessScreen), findsOneWidget);
    });

    testWidgets('pages opened by link fall back to the step before', (tester) async {
      await pumpRoute(tester, '/log/learned');
      await tapText(tester, 'Not right? Change the size');
      expect(find.byType(PortionScreen), findsOneWidget);
      await tapLabel(tester, 'Back');
      expect(find.byType(GuessScreen), findsOneWidget);
      await tapText(tester, 'Retake');
      expect(find.byType(CameraScreen), findsOneWidget);
      await tapLabel(tester, 'Close camera');
      expect(find.byType(TodayScreen), findsOneWidget);
    });
  });

  group('Accessibility', () {
    for (final route in ['/today', '/today/add', '/log/camera', '/log/guess', '/log/portion', '/log/learned']) {
      testWidgets('$route meets the 44 px tap target and label guidelines', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpRoute(tester, route);
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }
  });
}

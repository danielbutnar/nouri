// Taps through the behaviour-v2 pieces (docs/audits/behaviour-v2.md): the
// rest day and its rating, the plan, "More than planned?", "Yesterday,
// roughly", the weekly review, the welcome back, the break, an empty lunch
// and the second photo with a known bowl.
import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/habits/habit_screen.dart';
import 'package:nouri/features/habits/habit_state.dart';
import 'package:nouri/features/reminders/reminders_state.dart';
import 'package:nouri/features/today_log/day_notes_state.dart';
import 'package:nouri/features/today_log/recall_screen.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/features/today_log/today_screen.dart';
import 'package:nouri/features/today_log/widgets/day_parts.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';
import 'today_log_test.dart' show tapOn, tapText;

/// Opens the app on [location] at phone size; returns the container.
Future<ProviderContainer> _open(
  WidgetTester tester, {
  String location = Routes.today,
  UserDataRepository? store,
  DateTime? now,
  void Function(ProviderContainer container)? before,
}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: testOverrides(store: store, now: now),
  );
  addTearDown(container.dispose);
  before?.call(container);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

String _location(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Navigator).first)).routerDelegate.currentConfiguration.last.matchedLocation;

Finder _toast(String text) => find.descendant(of: find.byType(NouriToast), matching: find.textContaining(text));

Future<void> _dismissToast(WidgetTester tester) async {
  await tester.pump(NouriDurations.toast);
  await tester.pumpAndSettle();
}

void main() {
  group('rest day', () {
    testWidgets('"Not today" makes a rest day; a rating is optional and a hard day asks nothing more', (tester) async {
      final container = await _open(tester);
      await tapText(tester, 'Not today');
      await _dismissToast(tester);
      expect(find.text('A rest day. It counts as a complete day; no prompts until tomorrow.'), findsOneWidget);
      expect(find.text('How did today go? Only if you like.'), findsOneWidget);
      expect(find.text('Anything behind it?'), findsNothing);

      await tapText(tester, 'Hard');
      expect(find.text('Thanks for telling Nouri. Hard days happen; there is nothing to do today.'), findsOneWidget);
      await tapText(tester, 'tired');
      final note = container.read(dayNotesProvider).on(calendarDate(demoNow));
      expect(note.rating, DayRating.hard);
      expect(note.reasons, {'tired'});

      // The rest day shows on the week as rest, not as a missed day.
      expect(container.read(weekMarksProvider).last, DayMark.rest);

      await tapText(tester, 'Undo');
      expect(find.text('A rest day. It counts as a complete day; no prompts until tomorrow.'), findsNothing);
      expect(find.text('Not today'), findsOneWidget);
    });
  });

  group('plan (if-then)', () {
    testWidgets('"Make a plan" builds a when-then sentence from ideas; it shows on Today to tick', (tester) async {
      final container = await _open(tester);
      await tapText(tester, 'Make a plan');
      expect(find.byType(HabitScreen), findsOneWidget);
      expect(find.text('Save the plan'), findsOneWidget);
      // Nothing to save until both halves are there: the button is off.
      expect(tester.widget<NouriButton>(find.widgetWithText(NouriButton, 'Save the plan')).onPressed, isNull);

      await tapText(tester, 'get home from work');
      await tapText(tester, 'drink a glass of water');
      expect(find.text('When I get home from work, I will drink a glass of water.'), findsOneWidget);
      await tapText(tester, 'Save the plan');
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(_toast('Saved. It shows on Today; tick it when it happens.'), findsOneWidget);
      expect(container.read(habitProvider)!.sentence, 'When I get home from work, I will drink a glass of water.');
      await _dismissToast(tester);

      await tapText(tester, 'Partly');
      expect(container.read(dayNotesProvider).on(calendarDate(demoNow)).habit, HabitTick.partly);

      // Change, then stop: back to the empty card.
      await tapText(tester, 'Change');
      expect(find.text('Your plan'), findsOneWidget);
      await tapText(tester, 'Stop this plan');
      expect(container.read(habitProvider), isNull);
      expect(find.text('Make a plan'), findsOneWidget);
    });

    testWidgets('a plan that only says what to avoid gets an advisory note, and can still be saved', (tester) async {
      await _open(tester, location: Routes.habit());
      await tester.enterText(find.byType(EditableText).at(0), 'get home from work');
      await tester.enterText(find.byType(EditableText).at(1), 'not eat crisps');
      await tester.pumpAndSettle();
      expect(
        find.text('Plans that say what you will do work better. What could you have or do instead?'),
        findsOneWidget,
      );
      expect(tester.widget<NouriButton>(find.widgetWithText(NouriButton, 'Save the plan')).onPressed, isNotNull);
    });

    testWidgets('Back leaves the plan unchanged', (tester) async {
      final container = await _open(tester, location: Routes.habit());
      await tapOn(tester, find.bySemanticsLabel('Back'));
      expect(_location(tester), Routes.today);
      expect(container.read(habitProvider), isNull);
    });
  });

  group('"More than planned?"', () {
    testWidgets('opens from a meal, names a situation and turns it into a plan cue', (tester) async {
      await _open(tester);
      await tapText(tester, 'Ovăz cu iaurt și fructe');
      await tapText(tester, 'More than planned?');
      expect(
        find.text('Thanks for logging it. Slips are part of every change; what matters is the next meal.'),
        findsOneWidget,
      );
      await tapText(tester, 'tired');
      await tapText(tester, 'Add this moment to my plan');
      expect(find.byType(HabitScreen), findsOneWidget);
      expect(find.text('feel tired'), findsOneWidget);
    });

    testWidgets('"Log my next meal as usual" closes with one line, nothing stored', (tester) async {
      final container = await _open(tester);
      final before = container.read(dayNotesProvider).days;
      await tapText(tester, 'Ovăz cu iaurt și fructe');
      await tapText(tester, 'More than planned?');
      await tapText(tester, 'Log my next meal as usual');
      expect(_toast('Fine. The next meal is a fresh start.'), findsOneWidget);
      expect(container.read(dayNotesProvider).days, before);
    });
  });

  group('Yesterday, roughly', () {
    testWidgets('the recall counts the meals remembered for yesterday', (tester) async {
      final container = await _open(tester);
      await tapText(tester, 'Add yesterday, roughly');
      expect(find.byType(RecallScreen), findsOneWidget);
      expect(tester.widget<NouriButton>(find.widgetWithText(NouriButton, 'Save yesterday')).onPressed, isNull);
      await tapOn(tester, find.text('The usual').at(0));
      await tapOn(tester, find.text('Something else').at(1));
      await tapOn(tester, find.text("Don't remember").at(2));
      await tapText(tester, 'Save yesterday');
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(_toast('Yesterday saved. Thanks.'), findsOneWidget);
      final yesterday = calendarDate(demoNow.subtract(const Duration(days: 1)));
      expect(container.read(reminderRecordProvider).state.occasions[yesterday], 2);
      expect(container.read(weekMarksProvider)[5], DayMark.counted);
    });

    testWidgets('Back keeps yesterday as it was', (tester) async {
      final container = await _open(tester, location: Routes.recall);
      await tapOn(tester, find.bySemanticsLabel('Back'));
      expect(_location(tester), Routes.today);
      expect(container.read(dayNotesProvider).days, isEmpty);
    });
  });

  group('weekly review', () {
    // Sunday 27 December, 18:00: eleven days after setup.
    final sunday = DateTime(2026, 12, 27, 18);

    testWidgets('shows on Sunday evening only; "Lighter" takes one reminder off', (tester) async {
      final container = await _open(
        tester,
        now: sunday,
        before: (c) {
          c.read(reminderRecordProvider.notifier).recalled(calendarDate(DateTime(2026, 12, 24)), 3);
          c.read(reminderRecordProvider.notifier).setPerDay(2);
        },
      );
      expect(find.text('Your week · about a minute'.toUpperCase()), findsOneWidget);
      expect(find.text('1 of 7 days counted'), findsWidgets);
      expect(find.text('What made Thursday easier?'), findsOneWidget);
      final reminders = container.read(settingsProvider).reminders;
      await tapText(tester, 'Lighter');
      expect(find.text('Lighter: one reminder fewer from now on, never below one a day.'), findsOneWidget);
      await tapText(tester, 'Done');
      expect(container.read(settingsProvider).reminders, reminders - 1);
      expect(_toast('Lighter: one reminder fewer from now on. Change it in Me.'), findsOneWidget);
      expect(find.text('Your week · about a minute'.toUpperCase()), findsNothing);
      expect(container.read(dayNotesProvider).nextWeek, NextWeek.lighter);
    });

    testWidgets('"Lighter" at one reminder a day keeps that one (contact gets lighter, never stops)', (tester) async {
      // Audit pre-pass BC-5: at one a day, "Lighter" switched reminders off.
      final container = await _open(
        tester,
        now: sunday,
        before: (c) {
          c.read(reminderRecordProvider.notifier).recalled(calendarDate(DateTime(2026, 12, 24)), 3);
          c.read(reminderRecordProvider.notifier).setPerDay(1);
        },
      );
      await tapText(tester, 'Lighter');
      await tapText(tester, 'Done');
      expect(container.read(settingsProvider).reminders, 1);
      expect(_toast('Already the lightest: one reminder a day. Change it in Me.'), findsOneWidget);
    });

    testWidgets('"Not now" closes it for today; it is not there on a weekday', (tester) async {
      await _open(tester, now: sunday);
      await tapText(tester, 'Not now');
      expect(find.text('Your week · about a minute'.toUpperCase()), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await _open(tester, now: DateTime(2026, 12, 23, 18));
      expect(find.byType(WeeklyReviewCard), findsNothing);
    });

    testWidgets('"Stretch" opens the plan', (tester) async {
      await _open(tester, now: sunday);
      await tapText(tester, 'Stretch');
      await tapText(tester, 'Done');
      expect(find.byType(HabitScreen), findsOneWidget);
    });
  });

  group('welcome back', () {
    // Tuesday 22 December: six days after setup.
    final weekLater = DateTime(2026, 12, 22, 9);

    testWidgets('after three quiet days: a welcome, "Just dinners" leaves one reminder', (tester) async {
      final container = await _open(
        tester,
        store: setUpStore(),
        now: weekLater,
        before: (c) => c.read(reminderRecordProvider.notifier).recalled(calendarDate(DateTime(2026, 12, 19)), 2),
      );
      expect(find.text('Welcome back.'), findsOneWidget);
      // Never a list of the days missed.
      expect(find.textContaining('missed'), findsNothing);
      await tapText(tester, 'Just dinners');
      expect(container.read(settingsProvider).reminders, 1);
      expect(find.byType(WelcomeBackCard), findsNothing);
    });

    testWidgets('"As before" changes nothing and closes it', (tester) async {
      final container = await _open(
        tester,
        store: setUpStore(),
        now: weekLater,
        before: (c) => c.read(reminderRecordProvider.notifier).recalled(calendarDate(DateTime(2026, 12, 19)), 2),
      );
      final reminders = container.read(settingsProvider).reminders;
      await tapText(tester, 'As before');
      expect(find.byType(WelcomeBackCard), findsNothing);
      expect(container.read(settingsProvider).reminders, reminders);
    });

    testWidgets('no welcome after a quiet day or two', (tester) async {
      await _open(
        tester,
        store: setUpStore(),
        now: weekLater,
        before: (c) => c.read(reminderRecordProvider.notifier).recalled(calendarDate(DateTime(2026, 12, 21)), 2),
      );
      expect(find.byType(WelcomeBackCard), findsNothing);
    });
  });

  group('Take a break', () {
    testWidgets('pauses everything; "Tracking isn\'t good for me" also stops welcome-backs and shows support', (
      tester,
    ) async {
      final container = await _open(tester, location: Routes.me);
      await tapText(tester, 'Take a break');
      expect(find.text('Nouri stays quiet: no reminders and no check-ins. Nothing is lost.'), findsOneWidget);
      await tapText(tester, '1 month');
      await tapText(tester, "Tracking isn't good for me right now");
      expect(find.textContaining('your GP can help. If you feel unsafe, call 112.'), findsOneWidget);
      await tapText(tester, 'Start the break');
      expect(_toast('Break started. Nouri is quiet until then.'), findsOneWidget);
      final record = container.read(reminderRecordProvider);
      expect(record.state.pausedUntil, calendarDate(DateTime(2027, 1, 15)));
      expect(record.settings.winBack, isFalse);
    });
  });

  group('logging with less effort', () {
    testWidgets('an empty lunch can be skipped; it leaves the card without a word', (tester) async {
      // At 13:20, once lunch has come (audit pre-pass FSD-8).
      final container = await _open(tester, now: DateTime(2026, 12, 16, 13, 20));
      expect(find.text('Add it if you like. A photo is enough.'), findsOneWidget);
      await tapText(tester, 'Skip');
      expect(container.read(todayProvider).lunchSkipped, isTrue);
      expect(find.text('Add it if you like. A photo is enough.'), findsNothing);
    });

    testWidgets('once the bowl is learned, the second photo is one tap: no size and no learned page', (tester) async {
      // At 13:20: the photo goes on lunch (audit pre-pass BC-3).
      final container = await _open(tester, now: DateTime(2026, 12, 16, 13, 20));
      expect(container.read(settingsProvider).bowlLearned, isFalse);
      // First photo: the guess, the size, then what Nouri learned.
      await tapText(tester, 'Photo');
      await tapOn(tester, find.bySemanticsLabel('Take photo'));
      await tapText(tester, "That's right");
      await tapText(tester, 'Confirm: large bowl');
      expect(find.textContaining('Saved: your bowl holds about'), findsOneWidget);
      await tapText(tester, 'Back to Today');
      expect(container.read(settingsProvider).bowlLearned, isTrue);
      expect(container.read(todayProvider).lunch, isNotNull);

      // The next photo: the guess is the whole step.
      await _dismissToast(tester);
      await tapOn(tester, find.bySemanticsLabel('Add a meal'));
      await tapText(tester, 'Take a photo');
      await tapOn(tester, find.bySemanticsLabel('Take photo'));
      expect(find.text("Nouri's guess".toUpperCase()), findsOneWidget);
      expect(find.text('A different size this time?'), findsOneWidget);
      await tapText(tester, "That's right");
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(container.read(todayProvider).lunch, isNotNull);
    });
  });
}

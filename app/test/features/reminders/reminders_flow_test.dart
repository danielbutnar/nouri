// Taps every control of Me › Reminders and the reminder banner on Today,
// and checks what each changes on screen, in the engine's schedule and in
// storage.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/demo_repository.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/onboarding/setup_flow.dart';
import 'package:nouri/features/reminders/reminders_screen.dart';
import 'package:nouri/features/reminders/reminders_state.dart';
import 'package:nouri/features/today_log/add_sheet.dart';
import 'package:nouri/features/today_log/camera_screen.dart';
import 'package:nouri/features/today_log/log_demo.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/features/today_log/widgets/day_parts.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

/// 19:45 on the mockup's day: the dinner reminder (19:30) is due.
final dinnerTime = DateTime(2026, 12, 16, 19, 45);

Future<ProviderContainer> open(WidgetTester tester, String location, {DateTime? now, UserDataRepository? store}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: testOverrides(store: store, now: now),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// A demo store whose reminders record holds [state].
MemoryUserDataRepository storeWithReminders(ReminderState state, {ReminderSettings? settings}) {
  final store = demoStore();
  unawaited(
    UserRecords(store)
        .save(reminderRecord, ReminderRecord(settings: settings ?? const ReminderSettings(), state: state)),
  );
  return store;
}

void main() {
  group('Me', () {
    testWidgets('shows the next reminder honestly and opens Reminders; Back returns', (tester) async {
      await open(tester, Routes.me);
      expect(find.text('Next: today at 19:30'), findsOneWidget);
      await tap(tester, find.text('Reminder times and pauses'));
      expect(find.byType(RemindersScreen), findsOneWidget);
      expect(find.text('Today at 19:30'), findsOneWidget);
      expect(find.textContaining('Reminders show inside Nouri'), findsOneWidget);
      await tap(tester, find.bySemanticsLabel('Back'));
      expect(find.byType(RemindersScreen), findsNothing);
      expect(find.text('Reminder times and pauses'), findsOneWidget);
    });

    testWidgets('with no reminders the row says Off', (tester) async {
      final store = demoStore();
      unawaited(UserRecords(store).save(settingsRecord, demoSettings().copyWith(reminders: 0)));
      await open(tester, Routes.me, store: store);
      expect(find.text('Off'), findsOneWidget);
    });
  });

  // Review finding 5 (0003 part 2.1): a level-2 mental-health flag pauses
  // reminders and win-back until the person says they are OK.
  testWidgets('a safety pause stops reminders, says so, and only "I\'m OK now" ends it', (tester) async {
    final c = await open(tester, Routes.reminders, now: dinnerTime);
    expect(c.read(reminderScheduleProvider).plannedFor(calendarDate(dinnerTime)), isNotEmpty);
    c.read(safetyProvider.notifier).startPause('L2.selfHarm', message: 'x', lang: 'en');
    await tester.pumpAndSettle();
    expect(c.read(reminderScheduleProvider).plannedFor(calendarDate(dinnerTime)), isEmpty);
    expect(find.textContaining('paused after what you told Nouri'), findsOneWidget);
    await tap(tester, find.text("I'm OK now"));
    expect(c.read(safetyPauseProvider), isFalse);
    expect(find.textContaining('paused after what you told Nouri'), findsNothing);
    expect(c.read(reminderScheduleProvider).plannedFor(calendarDate(dinnerTime)), isNotEmpty);
  });

  // 0003 part 2.1 pauses goals too: the habit card on Today asks nothing
  // and offers nothing while the pause is on (review round 2).
  testWidgets('a safety pause pauses the habit card on Today', (tester) async {
    final c = await open(tester, Routes.today, now: dinnerTime);
    c.read(safetyProvider.notifier).startPause('L2.selfHarm', message: 'x', lang: 'en');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(HabitCard.pausedText), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Did it happen today?'), findsNothing);
    expect(find.text('Make a plan'), findsNothing);
    c.read(safetyProvider.notifier).endPause();
    await tester.pumpAndSettle();
    expect(find.text(HabitCard.pausedText), findsNothing);
  });

  group('Reminders page', () {
    // Bell 2023 measured app opens in an alcohol app, not logging, and found
    // no longer use (0012 premises; audit pre-pass BC-6).
    testWidgets('the "why" says what Bell 2023 measured, here and in setup', (tester) async {
      await open(tester, Routes.reminders);
      final why = find.textContaining(
        'makes opening the app in the next hour more likely (Bell 2023, a behaviour-change app, not a food one); '
        'it did not keep people using it longer.',
      );
      await tester.scrollUntilVisible(why, 200);
      expect(why, findsOneWidget);
      expect(find.textContaining('raises logging'), findsNothing);
      await open(tester, Routes.setup(SetupStep.reminders, editing: true));
      expect(
        find.textContaining(
          'makes opening the app in the next hour more likely (Bell 2023, a behaviour-change app, not a food one); it did '
          'not keep people using it longer.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('log a meal soon after'), findsNothing);
    });

    testWidgets('how many a day: 0 to 3, slots follow', (tester) async {
      final c = await open(tester, Routes.reminders);
      await tap(tester, find.text('2'));
      expect(c.read(settingsProvider).reminders, 2);
      expect(find.text('Lunch at 13:00'), findsOneWidget);
      expect(find.text('Dinner at 19:00'), findsOneWidget);
      await tap(tester, find.text('3'));
      expect(find.text('Breakfast at 08:00'), findsOneWidget);
      await tap(tester, find.text('Off'));
      expect(c.read(settingsProvider).reminders, 0);
      expect(find.text('Dinner at 19:00'), findsNothing);
      expect(find.text('Off'), findsNWidgets(2));
    });

    testWidgets('weeks 1–2: 2 or 3 chosen still send 1 a day, and the page says so kindly (0012)', (tester) async {
      final c = await open(tester, Routes.reminders);
      expect(find.textContaining('For your first two weeks'), findsNothing, reason: '1 a day needs no note');
      await tap(tester, find.text('3'));
      expect(c.read(settingsProvider).reminders, 3, reason: 'the choice is kept');
      expect(
        find.text(
          'For your first two weeks Nouri sends just one a day, at dinner, so reminders stay light while you '
          'settle in. Your 3 a day start on Wed 30 Dec.',
        ),
        findsOneWidget,
      );
      expect(find.text('Starts Wed 30 Dec, after your first two weeks'), findsNWidgets(2));
      expect(find.text('Reminder at 19:30, only if needed'), findsOneWidget);
      final today = DateTime.utc(2026, 12, 16);
      expect(c.read(reminderScheduleProvider).plannedFor(today).map((r) => r.slot), [CaptureSlot.dinner]);
    });

    testWidgets('after the first two weeks the number chosen applies, with no note', (tester) async {
      final store = demoStore();
      unawaited(
        UserRecords(store).save(profileRecord, demoProfile().copyWith(completedOn: DateTime.utc(2026, 11, 30))),
      );
      final c = await open(tester, Routes.reminders, store: store);
      await tap(tester, find.text('3'));
      expect(find.textContaining('For your first two weeks'), findsNothing);
      expect(find.textContaining('after your first two weeks'), findsNothing);
      expect(c.read(reminderScheduleProvider).slotsOn(DateTime.utc(2026, 12, 16)), hasLength(3));
    });

    testWidgets('meal times move by 15 minutes and the reminder follows', (tester) async {
      final c = await open(tester, Routes.reminders);
      await tap(tester, find.bySemanticsLabel('Later dinner time'));
      expect(find.text('Dinner at 19:15'), findsOneWidget);
      expect(find.text('Reminder at 19:45, only if needed'), findsOneWidget);
      expect(find.text('Today at 19:45'), findsOneWidget);
      await tap(tester, find.bySemanticsLabel('Earlier dinner time'));
      await tap(tester, find.bySemanticsLabel('Earlier dinner time'));
      expect(find.text('Dinner at 18:45'), findsOneWidget);
      expect(c.read(reminderSettingsProvider).mealMinute(CaptureSlot.dinner), 18 * 60 + 45);
    });

    testWidgets('quiet hours move by 30 minutes; a reminder inside them is not sent', (tester) async {
      final c = await open(tester, Routes.reminders);
      for (var i = 0; i < 6; i++) {
        await tap(tester, find.bySemanticsLabel('Earlier quiet hours start'));
      }
      expect(find.text('Quiet from 19:00'), findsOneWidget);
      expect(find.text('Its reminder falls in quiet hours, so it is not sent'), findsOneWidget);
      expect(c.read(reminderScheduleProvider).plannedFor(DateTime.utc(2026, 12, 16)), isEmpty);
      await tap(tester, find.bySemanticsLabel('Later quiet hours end'));
      expect(find.text('Quiet until 07:30'), findsOneWidget);
    });

    testWidgets('welcome-back messages switch off and on', (tester) async {
      final c = await open(tester, Routes.reminders);
      await tap(tester, find.text('Welcome-back messages'));
      expect(c.read(reminderSettingsProvider).winBack, isFalse);
      await tap(tester, find.text('Welcome-back messages'));
      expect(c.read(reminderSettingsProvider).winBack, isTrue);
    });

    testWidgets('pause all for a week, then resume', (tester) async {
      final c = await open(tester, Routes.reminders);
      await tap(tester, find.text('Pause all reminders for a week'));
      expect(find.text('Paused until Wed 23 Dec'), findsNWidgets(2));
      // Nothing until the pause ends; by then a week is quiet, so the next one
      // is the welcome-back message on the eve of Monday 28 December.
      final next = c.read(reminderScheduleProvider).next(demoNow)!;
      expect((next.date, next.winBack), (DateTime.utc(2026, 12, 27), WinBackStep.landmark));
      await tap(tester, find.text('Tap to resume reminders now'));
      expect(find.text('Today at 19:30'), findsOneWidget);
    });

    testWidgets('a paused slot says so and resumes', (tester) async {
      final store = storeWithReminders(
        ReminderState(slots: {CaptureSlot.dinner: SlotRecord(pauses: 1, pausedUntil: DateTime.utc(2026, 12, 20))}),
      );
      await open(tester, Routes.reminders, store: store);
      expect(find.textContaining('Dinner reminders rest until Sun 20 Dec'), findsOneWidget);
      // Days 1-2 rest; day 3 without a log brings the welcome-back message.
      expect(find.text('Sat 19 Dec at 19:30'), findsOneWidget);
      expect(find.text('A welcome-back message after a few quiet days.'), findsOneWidget);
      await tap(tester, find.text('Resume now'));
      expect(find.text('Today at 19:30'), findsOneWidget);
    });

    testWidgets('after the second pause: keep, switch off, or move the time', (tester) async {
      final state = ReminderState(
        slots: {CaptureSlot.dinner: SlotRecord(pauses: 2, pausedUntil: DateTime.utc(2026, 12, 30), offerChange: true)},
      );
      var c = await open(tester, Routes.reminders, store: storeWithReminders(state));
      await tap(tester, find.text('Move the time'));
      expect(find.text('Dinner reminder'), findsOneWidget);
      await tap(tester, find.bySemanticsLabel('Later dinner time').last);
      await tap(tester, find.text('Done'));
      expect(find.text('Dinner reminder'), findsNothing);
      expect(c.read(reminderSettingsProvider).mealMinute(CaptureSlot.dinner), 19 * 60 + 15);
      expect(c.read(reminderScheduleProvider).state.slot(CaptureSlot.dinner).pausedUntil, isNull);

      await tester.pumpWidget(const SizedBox());
      c = await open(tester, Routes.reminders, store: storeWithReminders(state));
      await tap(tester, find.text('Switch off'));
      expect(c.read(settingsProvider).reminders, 0);

      await tester.pumpWidget(const SizedBox());
      c = await open(tester, Routes.reminders, store: storeWithReminders(state));
      await tap(tester, find.text('Keep them'));
      expect(c.read(reminderScheduleProvider).state.slot(CaptureSlot.dinner).offerChange, isFalse);
      expect(find.textContaining('rest until Wed 30 Dec, after a few'), findsOneWidget);
    });

    testWidgets('three weeks of logging on their own offers fewer reminders; Nouri asks, never decides', (
      tester,
    ) async {
      final today = DateTime.utc(2026, 12, 16);
      final state = ReminderState(
        occasions: {
          for (var w = 0; w < 3; w++)
            for (var k = 1; k <= 5; k++) addDays(today, -7 * w - k): 2,
        },
      );
      final store = storeWithReminders(state);
      unawaited(UserRecords(store).save(profileRecord, demoProfile().copyWith(completedOn: DateTime.utc(2026, 11, 1))));
      final c = await open(tester, Routes.reminders, store: store);
      expect(find.textContaining('logging on your own'), findsOneWidget);
      await tap(tester, find.text('Fewer reminders'));
      expect(c.read(reminderSettingsProvider).fewerDays, isTrue);
      expect(find.text('1 a day, 4 days a week'), findsOneWidget);
      expect(find.textContaining('logging on your own'), findsNothing);
      expect(c.read(reminderScheduleProvider).state.beforeStepDown, const ReminderSettings());
    });

    testWidgets('"Not today" often: ask less, or pause for a week (0012)', (tester) async {
      final today = DateTime.utc(2026, 12, 16);
      final rest = {
        for (final k in [1, 4, 8, 12]) addDays(today, -k),
      };
      final c = await open(
        tester,
        Routes.reminders,
        store: storeWithReminders(
          ReminderState(notToday: rest),
          settings: ReminderSettings(slots: ReminderSettings.slotsFor(2)),
        ),
      );
      expect(find.textContaining('ask less for a while, or pause for a week'), findsOneWidget);
      expect(find.text('Ask less'), findsOneWidget);
      await tap(tester, find.text('Pause a week'));
      final state = c.read(reminderScheduleProvider).state;
      expect(state.pausedUntil, addDays(today, 7));
      expect(state.offerAnsweredOn, today);
      expect(find.textContaining('rest days lately'), findsNothing);
      expect(find.text('Paused until Wed 23 Dec'), findsWidgets);
    });

    testWidgets('"Not today" often at the lowest level offers only the pause', (tester) async {
      final today = DateTime.utc(2026, 12, 16);
      await open(
        tester,
        Routes.reminders,
        store: storeWithReminders(
          ReminderState(
            notToday: {
              for (final k in [1, 4, 8, 12]) addDays(today, -k),
            },
          ),
          settings: const ReminderSettings(fewerDays: true),
        ),
      );
      expect(find.textContaining('pause reminders for a week?'), findsOneWidget);
      expect(find.text('Ask less'), findsNothing);
      expect(find.text('Pause a week'), findsOneWidget);
      expect(find.text('Keep as is'), findsOneWidget);
    });

    testWidgets('under the gate the step-down offer does not mention logged days', (tester) async {
      final today = DateTime.utc(2026, 12, 16);
      final store = storeWithReminders(
        ReminderState(
          occasions: {
            for (var w = 0; w < 3; w++)
              for (var k = 1; k <= 5; k++) addDays(today, -7 * w - k): 2,
          },
        ),
      );
      unawaited(
        UserRecords(store).save(
          profileRecord,
          demoProfile().copyWith(
            completedOn: DateTime.utc(2026, 11, 1),
            eatingScreen: EatingScreen(
              takenOn: today,
              positive: true,
              history: EatingDisorderHistory.no,
              restrictsForOtherReasons: false,
            ),
          ),
        ),
      );
      await open(tester, Routes.reminders, store: store);
      expect(find.text('Fewer reminders? You can change it back any time.'), findsOneWidget);
      expect(find.textContaining('logging on your own'), findsNothing);
    });

    testWidgets('under the eating-disorder gate: none or one a day', (tester) async {
      final store = demoStore();
      final profile = demoProfile();
      unawaited(
        UserRecords(store).save(
          profileRecord,
          profile.copyWith(
            eatingScreen: EatingScreen(
              takenOn: DateTime.utc(2026, 12, 16),
              positive: true,
              history: EatingDisorderHistory.no,
              restrictsForOtherReasons: false,
            ),
          ),
        ),
      );
      final c = await open(tester, Routes.reminders, store: store);
      expect(find.text('2'), findsNothing);
      expect(find.text('3'), findsNothing);
      expect(
        find.text('Nouri keeps it to one a day because of what you told Nouri about eating, or none if you prefer.'),
        findsOneWidget,
      );
      expect(find.textContaining('two meals'), findsNothing);
      expect(c.read(reminderContextProvider).gated, isTrue);
    });

    testWidgets('reported binge eating alone holds reminders to one and says why', (tester) async {
      // Verify round 3: only the chip ticked, every eating answer "No".
      final store = demoStore();
      unawaited(
        UserRecords(store).save(
          profileRecord,
          demoProfile().copyWith(
            consent: const Consent(body: true, conditionsAndMedicines: true),
            conditions: const {Condition.bingeEating},
          ),
        ),
      );
      final c = await open(tester, Routes.reminders, store: store);
      expect(c.read(gatesProvider).maxReminders, 1);
      expect(find.text('2'), findsNothing);
      expect(
        find.text('Nouri keeps it to one a day because of what you told Nouri about eating, or none if you prefer.'),
        findsOneWidget,
      );
    });

    testWidgets('under 18: one a day, and it says so', (tester) async {
      final store = demoStore();
      unawaited(UserRecords(store).save(profileRecord, demoProfile().copyWith(birthDate: DateTime.utc(2009, 6, 1))));
      await open(tester, Routes.reminders, store: store);
      expect(find.text('Nouri keeps it to one a day under 18, or none if you prefer.'), findsOneWidget);
    });
  });

  group('banner on Today', () {
    testWidgets('nothing before the reminder time', (tester) async {
      await open(tester, Routes.today);
      expect(find.text('10-second check-in?'), findsNothing);
    });

    testWidgets('shows at or after the time, is recorded as shown, and Later dismisses it', (tester) async {
      final c = await open(tester, Routes.today, now: dinnerTime);
      expect(find.text('10-second check-in?'), findsOneWidget);
      expect(find.text('REMINDER · 19:30'), findsOneWidget);
      final shown = c.read(reminderScheduleProvider).state.shown.single;
      expect(shown.outcome, PromptOutcome.pending);
      await tap(tester, find.text('Later'));
      expect(find.text('10-second check-in?'), findsNothing);
      expect(c.read(reminderScheduleProvider).state.shown.single.outcome, PromptOutcome.answered);
    });

    testWidgets('Add a meal opens the Add sheet; a log answers it and counts the day', (tester) async {
      final c = await open(tester, Routes.today, now: dinnerTime);
      await tap(tester, find.text('Add a meal'));
      expect(find.byType(AddSheet), findsOneWidget);
      await tap(tester, find.text('Un măr'));
      expect(c.read(reminderScheduleProvider).state.occasions[DateTime.utc(2026, 12, 16)], 2);
      expect(find.text('10-second check-in?'), findsNothing);
    });

    // The decided one-tap "Photo" (0012 §2 and §5; audit pre-pass BC-9).
    // "Same as usual" waits for real usuals (the Add sheet's are examples).
    testWidgets('Photo answers it and opens the photo flow; no "Same as usual" yet', (tester) async {
      final c = await open(tester, Routes.today, now: dinnerTime);
      expect(find.text('10-second check-in?'), findsOneWidget);
      expect(find.text('Same as usual'), findsNothing);
      await tap(tester, find.descendant(of: find.byType(Wrap), matching: find.text('Photo')));
      expect(find.byType(CameraScreen), findsOneWidget);
      expect(c.read(reminderScheduleProvider).state.shown.single.outcome, PromptOutcome.answered);
    });

    testWidgets('a welcome-back banner has no Photo', (tester) async {
      final store = demoStore();
      unawaited(
        UserRecords(store).save(profileRecord, demoProfile().copyWith(completedOn: DateTime.utc(2026, 12, 13))),
      );
      unawaited(UserRecords(store).save(todayRecord(DemoRepository().bowls), demoDay(DateTime(2026, 12, 10))));
      await open(tester, Routes.today, now: dinnerTime, store: store);
      expect(find.text("Here's a 10-second way to log today."), findsOneWidget);
      expect(find.descendant(of: find.byType(Wrap), matching: find.text('Photo')), findsNothing);
    });

    testWidgets('Not today quiets the rest of the day and is stored', (tester) async {
      final c = await open(tester, Routes.today, now: dinnerTime);
      await tap(tester, find.descendant(of: find.byType(Wrap), matching: find.text('Not today')));
      expect(find.text('10-second check-in?'), findsNothing);
      expect(c.read(todayProvider).paused, isTrue);
      expect(c.read(reminderScheduleProvider).state.notToday, {DateTime.utc(2026, 12, 16)});
      tester.state<ScrollableState>(find.byType(Scrollable).first).position.jumpTo(0);
      await tester.pumpAndSettle();
      await tap(tester, find.text('Undo'));
      expect(c.read(reminderScheduleProvider).state.notToday, isEmpty);
    });

    testWidgets('no banner once the day is counted', (tester) async {
      final store = demoStore();
      final day = demoDay(demoNow);
      unawaited(
        UserRecords(store).save(
          todayRecord(DemoRepository().bowls),
          day.copyWith(
            extras: const [LoggedItem(name: 'Un măr', picture: 'mere', time: '13:40')],
          ),
        ),
      );
      await open(tester, Routes.today, now: dinnerTime, store: store);
      expect(find.text('10-second check-in?'), findsNothing);
    });

    testWidgets('a welcome-back message after three quiet days', (tester) async {
      final store = demoStore();
      unawaited(
        UserRecords(store).save(profileRecord, demoProfile().copyWith(completedOn: DateTime.utc(2026, 12, 13))),
      );
      // An empty day: the stored log is from another date.
      unawaited(UserRecords(store).save(todayRecord(DemoRepository().bowls), demoDay(DateTime(2026, 12, 10))));
      await open(tester, Routes.today, now: dinnerTime, store: store);
      expect(find.text("Here's a 10-second way to log today."), findsOneWidget);
      await tap(tester, find.text('Later'));
      expect(find.text("Here's a 10-second way to log today."), findsNothing);
    });

    testWidgets('the Header "Not today" is recorded as a use', (tester) async {
      final c = await open(tester, Routes.today);
      await tap(tester, find.text('Not today'));
      expect(c.read(reminderScheduleProvider).state.notToday, {DateTime.utc(2026, 12, 16)});
    });
  });
}

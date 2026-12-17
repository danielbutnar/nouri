// Native reminder delivery (platform/notifications): what is handed to the
// device, when it is withdrawn, what counts as shown, and the permission.
import 'dart:async';
import 'dart:ui' show IsolateNameServer, VoidCallback;

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart' show Navigator;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/demo_repository.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/reminders/reminder_copy.dart';
import 'package:nouri/features/reminders/reminders_state.dart';
import 'package:nouri/features/today_log/camera_screen.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/features/today_log/water_screen.dart';
import 'package:nouri/platform/notifications/reminder_delivery.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nouri/platform/notifications/reminder_notifications.dart';
import 'package:nouri/router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../support/pump.dart';
import '../support/seed.dart';

/// Records what the app asks of the device.
class FakeNotifications implements ReminderNotifications {
  FakeNotifications({
    this.schedulesAhead = true,
    this.allow = true,
    this.launchedByTap = false,
    this.launchedWith,
    this.failOn,
  }) : allowedNow = allow;

  @override
  final bool schedulesAhead;
  final bool allow;

  /// What the system settings say now (the person can change it there at
  /// any time); starts as the answer to the prompt.
  bool? allowedNow;
  int permissionChecks = 0;
  int settingsOpened = 0;

  /// The app was opened by a tap on a notification.
  final bool launchedByTap;

  /// The app was opened by a notification's button (one that opens it:
  /// "Photo"), reported as the launch details are.
  final NotificationAnswer? launchedWith;

  /// A reminder the device refuses to schedule (its time just passed).
  final Reminder? failOn;

  final scheduled = <Reminder, String>{};
  final cancelled = <Reminder>[];
  int permissionRequests = 0;
  int initializations = 0;
  void Function(NotificationAnswer answer)? onAnswer;
  VoidCallback? onStoredAnswers;

  /// Answers given while "closed" (Android's background handler).
  final background = <NotificationAnswer>[];
  int backgroundReads = 0;

  @override
  Future<List<NotificationAnswer>> takeBackgroundAnswers() async {
    backgroundReads++;
    final taken = [...background];
    background.clear();
    return taken;
  }

  @override
  bool get delivers => true;

  @override
  Future<void> initialize({
    required void Function(NotificationAnswer answer) onAnswer,
    VoidCallback? onStoredAnswers,
  }) async {
    initializations++;
    this.onAnswer = onAnswer;
    this.onStoredAnswers = onStoredAnswers;
    if (launchedByTap) onAnswer(NotificationAnswer(at: DateTime.now()));
    if (launchedWith case final answer?) onAnswer(answer);
  }

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return allow;
  }

  @override
  Future<bool?> isAllowed() async {
    permissionChecks++;
    return allowedNow;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }

  @override
  Future<void> schedule(Reminder reminder, String message) async {
    if (reminder == failOn) throw ArgumentError('Must be a date in the future');
    scheduled[reminder] = message;
  }

  @override
  Future<void> cancel(Reminder reminder) async {
    cancelled.add(reminder);
    scheduled.remove(reminder);
  }

  @override
  Future<void> cancelAllExcept(Iterable<Reminder> keep) async {
    final ids = {for (final r in keep) notificationId(r)};
    scheduled.removeWhere((r, _) => !ids.contains(notificationId(r)));
  }
}

final dinner16 = Reminder.capture(DateTime.utc(2026, 12, 16), 1170, CaptureSlot.dinner);
final dinner17 = Reminder.capture(DateTime.utc(2026, 12, 17), 1170, CaptureSlot.dinner);

void main() {
  late DateTime now;
  late FakeNotifications device;
  late MemoryUserDataRepository store;

  ProviderContainer open({FakeNotifications? notifications, MemoryUserDataRepository? with_}) {
    device = notifications ?? FakeNotifications();
    store = with_ ?? demoStore();
    final container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => now),
        ...testOverrides(store: store).skip(1),
        reminderNotificationsProvider.overrideWithValue(device),
      ],
    );
    addTearDown(container.dispose);
    container.read(reminderDeliveryProvider);
    return container;
  }

  Future<void> settle(ProviderContainer container) async {
    for (var i = 0; i < 4; i++) {
      await container.read(reminderDeliveryProvider.notifier).settled;
      await Future<void>.delayed(Duration.zero);
    }
  }

  setUp(() => now = demoNow);

  test('the demo morning hands today\'s dinner check-in and the welcome-back ladder to the device', () async {
    final container = open();
    await settle(container);
    expect(device.initializations, 1);
    expect(device.permissionRequests, 1);
    final kinds = [for (final r in device.scheduled.keys) '${isoDate(r.date)} ${r.kind}'];
    // Breakfast is logged today, so silence starts tomorrow: two more
    // dinner check-ins, then only the welcome-back ladder (day 3, the eve
    // of the next Monday, day 14, day 30), then nothing (0012 section 3).
    expect(kinds, [
      '2026-12-16 dinner',
      '2026-12-17 dinner',
      '2026-12-18 dinner',
      '2026-12-19 winBack.day3',
      '2026-12-27 winBack.landmark',
      '2026-12-30 winBack.day14',
      '2027-01-15 winBack.day30',
    ]);
    // Lock-screen text is generic: the banner's one steady line.
    expect(device.scheduled[dinner16], '10-second check-in?');
    expect(device.scheduled.values.every((m) => !RegExp(r'\d+ ?(kcal|g|kg)').hasMatch(m)), isTrue);
    expect(storedJson(store, 'notifications')!['data'], containsPair('askedPermission', true));
  });

  test('a counted day withdraws its check-in, and the permission is asked only once', () async {
    final container = open();
    await settle(container);
    final breakfast = container.read(todayProvider).breakfast!;
    container
        .read(todayProvider.notifier)
        .logLunch(
          LoggedMeal(dishId: breakfast.dishId, name: breakfast.name, portion: breakfast.portion, time: '13:00'),
        );
    await settle(container);
    expect(device.cancelled, contains(dinner16));
    expect(device.scheduled.keys, isNot(contains(dinner16)));
    expect(device.scheduled.keys, contains(dinner17));
    expect(device.permissionRequests, 1);
  });

  test('the emergency hold withdraws every reminder (0003 part 2)', () async {
    final container = open();
    await settle(container);
    expect(device.scheduled, isNotEmpty);
    container.read(safetyProvider.notifier).hold(chestPainStop);
    await settle(container);
    expect(device.scheduled, isEmpty);
    expect(container.read(reminderDeliveryProvider).scheduled, isEmpty);
  });

  test('a notification the device showed while the app was closed counts as shown at its time', () async {
    final first = open();
    await settle(first);
    final saved = store;
    first.dispose();

    // The app opens again the next morning: last night's dinner check-in
    // arrived at 19:30 and was never answered.
    now = DateTime(2026, 12, 17, 8);
    final container = open(with_: saved);
    await settle(container);
    final shown = container.read(reminderRecordProvider).state.shown;
    expect(shown.map((p) => p.reminder), contains(dinner16));
    final prompt = shown.firstWhere((p) => p.reminder == dinner16);
    expect(prompt.shownAt, dinner16.at);
    expect(prompt.outcome, PromptOutcome.ignored);
    expect(container.read(reminderDeliveryProvider).scheduled.first, dinner17);
  });

  test('"Delete all my data" withdraws every notification the device holds', () async {
    final container = open();
    await settle(container);
    expect(device.scheduled, isNotEmpty);
    await container.read(userRecordsProvider).deleteAll();
    container.invalidate(userRecordsProvider);
    container.read(reminderDeliveryProvider);
    await settle(container);
    expect(device.scheduled, isEmpty);
    expect(container.read(reminderDeliveryProvider).scheduled, isEmpty);
  });

  test('without scheduling ahead (Linux timers) the emergency hold still withdraws everything', () async {
    final container = open(notifications: FakeNotifications(schedulesAhead: false));
    await settle(container);
    expect(device.scheduled, isNotEmpty);
    container.read(safetyProvider.notifier).hold(chestPainStop);
    await settle(container);
    expect(device.scheduled, isEmpty);
  });

  test('a notification that arrived with notifications refused is not counted as shown', () async {
    final first = open(notifications: FakeNotifications(allow: false));
    await settle(first);
    final saved = store;
    first.dispose();
    now = DateTime(2026, 12, 17, 8);
    final container = open(notifications: FakeNotifications(allow: false), with_: saved);
    await settle(container);
    expect(container.read(reminderRecordProvider).state.shown, isEmpty);
  });

  test('a check-in for a day counted before it fired is not counted as ignored, and is withdrawn', () async {
    final first = open();
    await settle(first);
    final saved = store;
    first.dispose();

    // Lunch is logged (the day is counted) but the app closes before the
    // delivery catches up: the device still holds the dinner check-in.
    final quiet = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => now),
        ...testOverrides(store: saved).skip(1),
      ],
    );
    final breakfast = quiet.read(todayProvider).breakfast!;
    quiet
        .read(todayProvider.notifier)
        .logLunch(
          LoggedMeal(dishId: breakfast.dishId, name: breakfast.name, portion: breakfast.portion, time: '13:00'),
        );
    quiet.read(reminderRecordProvider);
    await Future<void>.delayed(Duration.zero);
    quiet.dispose();

    now = DateTime(2026, 12, 16, 20);
    final container = open(with_: saved);
    await settle(container);
    expect(container.read(reminderRecordProvider).state.shown, isEmpty);
    expect(device.cancelled, contains(dinner16));
  });

  test('a tap on a delivered notification answers it (0012: ignored means no log and no tap)', () async {
    final first = open();
    await settle(first);
    final saved = store;
    first.dispose();
    now = DateTime(2026, 12, 16, 19, 45);
    final container = open(notifications: FakeNotifications(launchedByTap: true), with_: saved);
    await settle(container);
    final prompt = container.read(reminderRecordProvider).state.shown.single;
    expect(prompt.reminder, dinner16);
    expect(prompt.outcome, PromptOutcome.answered);
    expect(container.read(notificationTapsProvider), 1);
  });

  test('a delivered notification still in its 2 hours is withdrawn by the emergency hold', () async {
    final first = open();
    await settle(first);
    final saved = store;
    first.dispose();
    now = DateTime(2026, 12, 16, 19, 45);
    final container = open(with_: saved);
    await settle(container);
    expect(container.read(reminderDeliveryProvider).scheduled.first, dinner16);
    expect(device.cancelled, isNot(contains(dinner16)));
    container.read(safetyProvider.notifier).hold(chestPainStop);
    await settle(container);
    expect(device.cancelled, contains(dinner16));
    expect(container.read(reminderDeliveryProvider).scheduled, isEmpty);
  });

  test('after its 2 hours a delivered notification is taken out of the list', () async {
    final first = open();
    await settle(first);
    final saved = store;
    first.dispose();
    now = DateTime(2026, 12, 16, 21, 31);
    final container = open(with_: saved);
    await settle(container);
    expect(device.cancelled, contains(dinner16));
    expect(container.read(reminderDeliveryProvider).scheduled.first, dinner17);
    expect(container.read(reminderRecordProvider).state.shown.single.outcome, PromptOutcome.ignored);
  });

  test('one reminder the device refuses does not stop the others', () async {
    final container = open(notifications: FakeNotifications(failOn: dinner16));
    await settle(container);
    expect(device.scheduled.keys, contains(dinner17));
    expect(container.read(reminderDeliveryProvider).scheduled, isNot(contains(dinner16)));
  });

  test('a refused permission is remembered; reminders still show in the app', () async {
    final container = open(notifications: FakeNotifications(allow: false));
    await settle(container);
    final record = container.read(reminderDeliveryProvider);
    expect(record.askedPermission, isTrue);
    expect(record.allowed, isFalse);
  });

  group('permission changed later in the system settings', () {
    test('is read again on every sync without asking again, and stored', () async {
      final container = open(notifications: FakeNotifications(allow: false));
      await settle(container);
      expect(container.read(reminderDeliveryProvider).allowed, isFalse);

      // Turned on in the system settings, then the app comes back.
      device.allowedNow = true;
      await container.read(reminderDeliveryProvider.notifier).sync();
      expect(container.read(reminderDeliveryProvider).allowed, isTrue);
      expect(storedJson(store, 'notifications')!['data'], containsPair('allowed', true));

      // Turned off again.
      device.allowedNow = false;
      await container.read(reminderDeliveryProvider.notifier).sync();
      expect(container.read(reminderDeliveryProvider).allowed, isFalse);

      // A platform that cannot tell keeps the stored answer.
      device.allowedNow = null;
      await container.read(reminderDeliveryProvider.notifier).sync();
      expect(container.read(reminderDeliveryProvider).allowed, isFalse);

      expect(device.permissionRequests, 1);
      expect(device.permissionChecks, greaterThanOrEqualTo(3));
      // Reminders stay scheduled either way: turning notifications back on
      // brings them back with no further step.
      expect(device.scheduled, isNotEmpty);
    });

    test('is not read before the permission was ever asked', () async {
      final container = open();
      container.read(reminderRecordProvider.notifier).setPerDay(0);
      await settle(container);
      expect(device.permissionRequests, 0);
      expect(device.permissionChecks, 0);
      expect(container.read(reminderDeliveryProvider).allowed, isNull);
    });

    test('notifications turned on while the app was closed are noticed at the next start', () async {
      final first = open(notifications: FakeNotifications(allow: false));
      await settle(first);
      final saved = store;
      first.dispose();
      final later = FakeNotifications(allow: false)..allowedNow = true;
      final container = open(notifications: later, with_: saved);
      await settle(container);
      expect(container.read(reminderDeliveryProvider).allowed, isTrue);
      expect(later.permissionRequests, 0);
    });

    test('a reminder due while notifications were turned off is not counted as ignored', () async {
      final first = open();
      await settle(first);
      final saved = store;
      first.dispose();
      now = DateTime(2026, 12, 17, 8);
      final off = FakeNotifications()..allowedNow = false;
      final container = open(notifications: off, with_: saved);
      await settle(container);
      expect(container.read(reminderDeliveryProvider).allowed, isFalse);
      expect(container.read(reminderRecordProvider).state.shown, isEmpty);
    });

    test('a reminder due while they were off is not counted once they are turned on', () async {
      final first = open(notifications: FakeNotifications(allow: false));
      await settle(first);
      final saved = store;
      first.dispose();
      // The dinner check-in came due at 19:30 with notifications off; at
      // 19:45 they are turned on and the app comes back.
      now = DateTime(2026, 12, 16, 19, 45);
      final on = FakeNotifications(allow: false)..allowedNow = true;
      final container = open(notifications: on, with_: saved);
      await settle(container);
      expect(container.read(reminderDeliveryProvider).allowed, isTrue);
      expect(container.read(reminderRecordProvider).state.shown, isEmpty);
      // Nor at any later sync, while it would still be in its 2 hours.
      now = DateTime(2026, 12, 16, 20);
      await container.read(reminderDeliveryProvider.notifier).sync();
      expect(container.read(reminderRecordProvider).state.shown, isEmpty);
      expect(container.read(reminderDeliveryProvider).scheduled, isNot(contains(dinner16)));
    });

    test('a failed read keeps the stored answer and the sync goes on', () async {
      final container = open(notifications: _ThrowingCheck());
      await settle(container);
      await container.read(reminderDeliveryProvider.notifier).sync();
      expect(container.read(reminderDeliveryProvider).allowed, isTrue);
      expect(device.scheduled, isNotEmpty);
    });
  });

  testWidgets('Reminders says when notifications are off and offers the settings', (tester) async {
    tester.view
      ..physicalSize = phone
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fake = FakeNotifications(allow: false);
    final container = ProviderContainer(
      overrides: [...testOverrides(), reminderNotificationsProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const NouriApp(initialLocation: Routes.reminders),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Notifications are off for Nouri in your system settings'), findsOneWidget);
    final button = find.text('Open notification settings');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(fake.settingsOpened, 1);

    // Turned on in the settings; coming back is a resume, which syncs.
    fake.allowedNow = true;
    await tester.runAsync(() => container.read(reminderDeliveryProvider.notifier).sync());
    await tester.pumpAndSettle();
    expect(find.textContaining('Notifications are off'), findsNothing);
    expect(find.text('Open notification settings'), findsNothing);
    expect(find.textContaining('notification at their time'), findsOneWidget);
  });

  testWidgets('Photo on a check-in notification opens the photo log flow in the app', (tester) async {
    tester.view
      ..physicalSize = phone
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fake = FakeNotifications();
    final container = ProviderContainer(
      overrides: [...testOverrides(), reminderNotificationsProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const NouriApp()));
    await tester.pumpAndSettle();
    await tester.runAsync(() => container.read(reminderDeliveryProvider.notifier).settled);
    expect(find.byType(CameraScreen), findsNothing);
    fake.onAnswer!(NotificationAnswer(action: notificationActionPhoto, reminder: dinner16, at: DateTime.now()));
    await tester.runAsync(() => container.read(reminderDeliveryProvider.notifier).sync());
    await tester.pumpAndSettle();
    expect(container.read(notificationPhotoProvider), 1);
    expect(find.byType(CameraScreen), findsOneWidget);
  });

  // A cold start from a "Photo" press, both ways the press can reach the
  // app, ends on the camera (the routing, not only the request). The press
  // is stamped with the app's clock (demoNow), inside photoActionWindow.
  for (final (name, make) in <(String, FakeNotifications Function())>[
    (
      'launch details',
      () => FakeNotifications(
        launchedWith: NotificationAnswer(action: notificationActionPhoto, reminder: dinner16, at: demoNow),
      ),
    ),
    (
      'takeBackgroundAnswers',
      () =>
          FakeNotifications()
            ..background.add(NotificationAnswer(action: notificationActionPhoto, reminder: dinner16, at: demoNow)),
    ),
  ]) {
    testWidgets('Photo that started Nouri ($name) opens the photo log flow', (tester) async {
      tester.view
        ..physicalSize = phone
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final fake = make();
      final container = ProviderContainer(
        overrides: [...testOverrides(), reminderNotificationsProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const NouriApp()));
      // pumpAndSettle before runAsync: with a single pump() the test hangs.
      await tester.pumpAndSettle();
      await tester.runAsync(() => container.read(reminderDeliveryProvider.notifier).settled);
      await tester.pumpAndSettle();
      expect(container.read(notificationPhotoProvider), 1);
      expect(find.byType(CameraScreen), findsOneWidget);
    });
  }

  testWidgets('Photo while Nouri shows another page opens the camera over it; closing returns there', (tester) async {
    tester.view
      ..physicalSize = phone
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fake = FakeNotifications();
    final container = ProviderContainer(
      overrides: [...testOverrides(), reminderNotificationsProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const NouriApp()));
    await tester.pumpAndSettle();
    await tester.runAsync(() => container.read(reminderDeliveryProvider.notifier).settled);
    GoRouter router() => GoRouter.of(tester.element(find.byType(Navigator).first));
    unawaited(router().push(Routes.water));
    await tester.pumpAndSettle();
    expect(find.byType(WaterScreen), findsOneWidget);
    fake.onAnswer!(NotificationAnswer(action: notificationActionPhoto, reminder: dinner16, at: DateTime.now()));
    await tester.runAsync(() => container.read(reminderDeliveryProvider.notifier).sync());
    await tester.pumpAndSettle();
    expect(find.byType(CameraScreen), findsOneWidget);
    router().pop();
    await tester.pumpAndSettle();
    expect(find.byType(CameraScreen), findsNothing);
    expect(find.byType(WaterScreen), findsOneWidget);
  });

  test('nothing is asked or scheduled with reminders off', () async {
    final store = demoStore();
    final container = open(with_: store);
    container.read(reminderRecordProvider.notifier).setPerDay(0);
    await settle(container);
    // Setting 0 happened before the first sync finished; the first sync
    // sees no reminders.
    expect(device.scheduled, isEmpty);
  });

  test('a tap on a notification is counted for the app to open Today', () async {
    final container = open();
    await settle(container);
    device.onAnswer!(NotificationAnswer(at: now));
    expect(container.read(notificationTapsProvider), 1);
  });

  test('the web and tests deliver nothing beyond the banner', () async {
    final container = ProviderContainer(overrides: testOverrides());
    addTearDown(container.dispose);
    expect(container.read(reminderDeliveryProvider).scheduled, isEmpty);
    expect(container.read(reminderNotificationsProvider).delivers, isFalse);
  });

  group('notification ids', () {
    test('are stable and distinct per day and kind', () {
      final ids = <int>{};
      for (var d = 0; d < 400; d++) {
        final date = addDays(DateTime.utc(2026, 12, 1), d);
        for (final slot in CaptureSlot.values) {
          ids.add(notificationId(Reminder.capture(date, 600, slot)));
        }
        for (final step in WinBackStep.values) {
          ids.add(notificationId(Reminder.winBack(date, 1170, step)));
        }
      }
      expect(ids.length, 400 * (CaptureSlot.values.length + WinBackStep.values.length));
      expect(
        notificationId(dinner16),
        notificationId(Reminder.capture(DateTime.utc(2026, 12, 16), 1200, CaptureSlot.dinner)),
      );
    });
  });

  group('Linux timers', () {
    test('wait for the reminder\'s time and can be withdrawn', () {
      final timed = TimedNotifications(clock: () => demoNow);
      unawaited(timed.schedule(dinner16, 'x'));
      unawaited(timed.schedule(dinner17, 'x'));
      expect(timed.waiting, 2);
      unawaited(timed.cancel(dinner16));
      expect(timed.waiting, 1);
      unawaited(timed.schedule(Reminder.capture(DateTime.utc(2026, 12, 15), 1170, CaptureSlot.dinner), 'past'));
      expect(timed.waiting, 1);
      unawaited(timed.cancel(dinner17));
    });

    test('a timer that fires late (the computer slept) shows nothing after the 2 hours', () async {
      var clock = dinner16.at.subtract(const Duration(milliseconds: 1));
      final timed = TimedNotifications(clock: () => clock);
      await timed.schedule(dinner16, 'x');
      clock = dinner16.at.add(const Duration(hours: 3));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(timed.waiting, 0);
      expect(timed.shownCount, 0);
    });
  });

  test('the Reminders page says how reminders arrive on this device', () {
    expect(
      deliveryNote(const InAppOnlyNotifications()),
      contains('This website cannot send notifications; the Nouri app for Android can.'),
    );
    expect(deliveryNote(FakeNotifications()), contains('notification at their time'));
    expect(deliveryNote(FakeNotifications(schedulesAhead: false)), contains('while Nouri is open'));
    expect(deliveryNote(FakeNotifications(), allowed: true), contains('notification at their time'));
    // Off in the system settings: said plainly, as an offer, with no blame
    // (0012 section 5).
    final off = deliveryNote(FakeNotifications(), allowed: false);
    expect(off, contains('Notifications are off for Nouri in your system settings'));
    expect(off, contains('show only inside the app'));
    expect(off, contains('you can turn them on there any time'));
    expect(off, isNot(matches(RegExp(r'\b(should|must|need to|failed|missed|miss)\b', caseSensitive: false))));
    expect(deliveryNote(FakeNotifications(schedulesAhead: false), allowed: false), contains('Notifications are off'));
    // The web never had native delivery, so nothing is "off" there.
    expect(
      deliveryNote(const InAppOnlyNotifications(), allowed: false),
      contains('This website cannot send notifications'),
    );
  });

  test('the demo repository has a breakfast to copy', () => expect(DemoRepository().bowls, isNotEmpty));
  group('buttons on a notification (audit BC-9, 0012 section 5)', () {
    test('a check-in has Photo, Later and Not today; a welcome-back message has none', () {
      expect(notificationButtons(dinner16), [
        (notificationActionPhoto, 'Photo'),
        (notificationActionLater, 'Later'),
        (notificationActionNotToday, 'Not today'),
      ]);
      expect(notificationButtons(Reminder.winBack(DateTime.utc(2026, 12, 19), 1170, WinBackStep.day3)), isEmpty);
    });

    test('Photo is on capture check-ins only: never on welcome-back messages or the plan cue', () {
      final date = DateTime.utc(2026, 12, 19);
      for (final slot in CaptureSlot.values) {
        expect(notificationButtons(Reminder.capture(date, 600, slot)).first, (notificationActionPhoto, 'Photo'));
      }
      for (final step in WinBackStep.values) {
        expect(notificationButtons(Reminder.winBack(date, 1170, step)), isEmpty);
      }
      // The plan cue keeps phase 7's two buttons, unchanged.
      expect(notificationButtons(Reminder.cue(date, 600)), [
        (notificationActionLater, 'Later'),
        (notificationActionNotToday, 'Not today'),
      ]);
      // The lock-screen text stays the generic line; the button adds nothing to it.
      expect(notificationMessage(dinner16), '10-second check-in?');
    });

    test('only Photo opens Nouri on Android; each kind gets its own Apple category', () {
      final date = DateTime.utc(2026, 12, 19);
      // "Later" and "Not today" stay background actions (phase 7).
      expect(notificationDetailsFor(dinner16).android!.actions!.map((a) => (a.id, a.showsUserInterface)), [
        (notificationActionPhoto, true),
        (notificationActionLater, false),
        (notificationActionNotToday, false),
      ]);
      expect(darwinCategoryFor(dinner16), 'capture');
      expect(darwinCategoryFor(Reminder.cue(date, 600)), 'cue');
      expect(darwinCategoryFor(Reminder.winBack(date, 1170, WinBackStep.values.first)), isNull);
      expect(notificationDetailsFor(dinner16).iOS!.categoryIdentifier, 'capture');
      expect(notificationDetailsFor(Reminder.cue(date, 600)).macOS!.categoryIdentifier, 'cue');
    });

    test('Photo during a safety pause answers its check-in but never opens the camera (0003 part 2.1)', () async {
      final first = open();
      await settle(first);
      final saved = store;
      first.dispose();
      now = DateTime(2026, 12, 16, 19, 45);
      final container = open(with_: saved);
      await settle(container);
      container.read(safetyProvider.notifier).startPause('L2.selfHarm', message: 'x', lang: 'en');
      device.onAnswer!(NotificationAnswer(action: notificationActionPhoto, reminder: dinner16, at: now));
      await settle(container);
      expect(container.read(notificationPhotoProvider), 0);
      expect(container.read(notificationTapsProvider), 0);
    });

    test('Photo reads the same from every platform', () {
      final at = DateTime(2026, 12, 16, 19, 40);
      final payload = notificationPayload(dinner16);
      final apart = notificationAnswerFrom(actionId: notificationActionPhoto, payload: payload, at: at);
      expect((apart.action, apart.reminder), (notificationActionPhoto, dinner16));
      final windows = notificationAnswerFrom(actionId: 'photo:$payload', payload: 'photo:$payload', at: at);
      expect((windows.action, windows.reminder), (notificationActionPhoto, dinner16));
      final back = NotificationAnswer.fromJson(windows.toJson())!;
      expect((back.action, back.reminder, back.at), (notificationActionPhoto, dinner16, at));
    });

    test('Photo pressed while Nouri runs answers the check-in and opens the photo flow, not Today', () async {
      final first = open();
      await settle(first);
      final saved = store;
      first.dispose();
      now = DateTime(2026, 12, 16, 19, 45);
      final container = open(with_: saved);
      await settle(container);
      device.onAnswer!(NotificationAnswer(action: notificationActionPhoto, reminder: dinner16, at: now));
      await settle(container);
      final prompt = container.read(reminderRecordProvider).state.shown.single;
      expect((prompt.reminder, prompt.outcome), (dinner16, PromptOutcome.answered));
      expect(container.read(notificationPhotoProvider), 1);
      expect(container.read(notificationTapsProvider), 0);
      // Photo is no rest day.
      expect(container.read(reminderRecordProvider).state.notToday, isEmpty);
    });

    test('Photo that started Nouri (cold start, launch details) answers and opens the photo flow', () async {
      final first = open();
      await settle(first);
      final saved = store;
      first.dispose();
      now = DateTime(2026, 12, 16, 19, 45);
      final launched = FakeNotifications(
        launchedWith: NotificationAnswer(action: notificationActionPhoto, reminder: dinner16, at: now),
      );
      final container = open(notifications: launched, with_: saved);
      await settle(container);
      final prompt = container.read(reminderRecordProvider).state.shown.single;
      expect((prompt.reminder, prompt.outcome), (dinner16, PromptOutcome.answered));
      expect(container.read(notificationPhotoProvider), 1);
      expect(container.read(notificationTapsProvider), 0);
    });

    test('Photo written down for takeBackgroundAnswers is applied after a cold start', () async {
      final first = open();
      await settle(first);
      final saved = store;
      first.dispose();
      // Pressed at 19:44, read as Nouri starts a minute later: answered, and the camera opens.
      now = DateTime(2026, 12, 16, 19, 45);
      final closed = FakeNotifications()
        ..background.add(
          NotificationAnswer(action: notificationActionPhoto, reminder: dinner16, at: DateTime(2026, 12, 16, 19, 44)),
        );
      final container = open(notifications: closed, with_: saved);
      await settle(container);
      final prompt = container.read(reminderRecordProvider).state.shown.firstWhere((p) => p.reminder == dinner16);
      expect(prompt.outcome, PromptOutcome.answered);
      expect(closed.backgroundReads, greaterThan(0));
      expect(container.read(notificationPhotoProvider), 1);
    });

    test('a Photo press read hours later answers its check-in but does not open the camera', () async {
      final first = open();
      await settle(first);
      final saved = store;
      first.dispose();
      now = DateTime(2026, 12, 17, 8);
      final closed = FakeNotifications()
        ..background.add(
          NotificationAnswer(action: notificationActionPhoto, reminder: dinner16, at: DateTime(2026, 12, 16, 19, 50)),
        );
      final container = open(notifications: closed, with_: saved);
      await settle(container);
      final prompt = container.read(reminderRecordProvider).state.shown.firstWhere((p) => p.reminder == dinner16);
      expect(prompt.outcome, PromptOutcome.answered);
      expect(container.read(notificationPhotoProvider), 0);
    });

    test("each platform's way of reporting a button reads the same", () {
      final at = DateTime(2026, 12, 16, 19, 40);
      final payload = notificationPayload(dinner16);
      // Android, iOS, macOS and Linux: the action id and the payload apart.
      final android = notificationAnswerFrom(actionId: notificationActionNotToday, payload: payload, at: at);
      expect((android.action, android.reminder), (notificationActionNotToday, dinner16));
      // Windows: the button's launch arguments arrive as both.
      final windows = notificationAnswerFrom(actionId: 'later:$payload', payload: 'later:$payload', at: at);
      expect((windows.action, windows.reminder), (notificationActionLater, dinner16));
      // A tap on the notification itself (Windows sends the payload as the id).
      final tap = notificationAnswerFrom(actionId: payload, payload: payload, at: at);
      expect((tap.action, tap.reminder), (null, dinner16));
      // A notification scheduled by an older version carried only the kind.
      final old = notificationAnswerFrom(actionId: null, payload: 'dinner', at: at);
      expect((old.action, old.reminder), (null, null));
      // An answer survives being written down by the background handler.
      final back = NotificationAnswer.fromJson(android.toJson())!;
      expect((back.action, back.reminder, back.at), (notificationActionNotToday, dinner16, at));
    });

    test('the ids of a day cover every reminder that day can have', () {
      final date = DateTime.utc(2026, 12, 16);
      final ids = notificationIdsOn(date);
      for (final slot in CaptureSlot.values) {
        expect(ids, contains(notificationId(Reminder.capture(date, 600, slot))));
      }
      for (final step in WinBackStep.values) {
        expect(ids, contains(notificationId(Reminder.winBack(date, 1170, step))));
      }
      expect(ids, isNot(contains(notificationId(dinner17))));
    });

    test(
      'Not today pressed while Nouri runs quiets the day and withdraws its notification, without opening Today',
      () async {
        final container = open();
        await settle(container);
        expect(device.scheduled.keys, contains(dinner16));
        device.onAnswer!(NotificationAnswer(action: notificationActionNotToday, reminder: dinner16, at: now));
        await settle(container);
        expect(container.read(reminderRecordProvider).state.notToday, contains(DateTime.utc(2026, 12, 16)));
        expect(container.read(todayProvider).paused, isTrue);
        expect(device.scheduled.keys, isNot(contains(dinner16)));
        expect(device.scheduled.keys, contains(dinner17));
        expect(container.read(notificationTapsProvider), 0);
      },
    );

    test('Later pressed while Nouri runs answers the shown check-in, without opening Today', () async {
      final first = open();
      await settle(first);
      final saved = store;
      first.dispose();
      now = DateTime(2026, 12, 16, 19, 45);
      final container = open(with_: saved);
      await settle(container);
      device.onAnswer!(NotificationAnswer(action: notificationActionLater, reminder: dinner16, at: now));
      await settle(container);
      final prompt = container.read(reminderRecordProvider).state.shown.single;
      expect((prompt.reminder, prompt.outcome), (dinner16, PromptOutcome.answered));
      expect(container.read(notificationTapsProvider), 0);
      // Later is no rest day: tomorrow's check-in is still there and today is not paused.
      expect(container.read(reminderRecordProvider).state.notToday, isEmpty);
    });

    test('buttons pressed while Nouri was closed count at the time they were pressed', () async {
      final first = open();
      await settle(first);
      final saved = store;
      first.dispose();
      // Later at 19:50, read the next morning: an answer, not an ignored prompt.
      now = DateTime(2026, 12, 17, 8);
      final closed = FakeNotifications()
        ..background.add(
          NotificationAnswer(action: notificationActionLater, reminder: dinner16, at: DateTime(2026, 12, 16, 19, 50)),
        );
      final container = open(notifications: closed, with_: saved);
      await settle(container);
      final prompt = container.read(reminderRecordProvider).state.shown.firstWhere((p) => p.reminder == dinner16);
      expect(prompt.outcome, PromptOutcome.answered);
      expect(closed.backgroundReads, greaterThan(0));
      expect(container.read(notificationTapsProvider), 0);
    });

    test('Not today pressed while Nouri was closed records that day as a rest day', () async {
      final first = open();
      await settle(first);
      final saved = store;
      first.dispose();
      now = DateTime(2026, 12, 16, 21);
      final closed = FakeNotifications()
        ..background.add(
          NotificationAnswer(
            action: notificationActionNotToday,
            reminder: dinner16,
            at: DateTime(2026, 12, 16, 19, 40),
          ),
        );
      final container = open(notifications: closed, with_: saved);
      await settle(container);
      final state = container.read(reminderRecordProvider).state;
      expect(state.notToday, contains(DateTime.utc(2026, 12, 16)));
      expect(state.shown.firstWhere((p) => p.reminder == dinner16).outcome, PromptOutcome.answered);
    });

    test("Android's background handler leaves the answer for the app, which takes it once", () async {
      SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
      final payload = notificationPayload(dinner16);
      await nouriNotificationBackgroundAnswer(
        NotificationResponse(
          notificationResponseType: NotificationResponseType.selectedNotificationAction,
          actionId: notificationActionLater,
          payload: payload,
        ),
      );
      // A plain tap in the background is not written down (the app opens for it).
      await nouriNotificationBackgroundAnswer(
        NotificationResponse(notificationResponseType: NotificationResponseType.selectedNotification, payload: payload),
      );
      final device = ScheduledNotifications();
      final taken = await device.takeBackgroundAnswers();
      expect(taken.map((a) => (a.action, a.reminder)), [(notificationActionLater, dinner16)]);
      expect(await device.takeBackgroundAnswers(), isEmpty);
    });

    test('each answer is kept under its own key; the app takes them all, and nothing else', () async {
      final memory = InMemorySharedPreferencesAsync.empty();
      SharedPreferencesAsyncPlatform.instance = memory;
      final store = SharedPreferencesAsync();
      await store.setString('nouri.profile', '{}');
      final payload = notificationPayload(dinner16);
      for (final action in [notificationActionLater, notificationActionNotToday]) {
        await nouriNotificationBackgroundAnswer(
          NotificationResponse(
            notificationResponseType: NotificationResponseType.selectedNotificationAction,
            actionId: action,
            payload: payload,
          ),
        );
      }
      final keys = (await store.getKeys()).where((k) => k.startsWith(backgroundAnswerPrefix));
      expect(keys, hasLength(2));
      final taken = await takeStoredAnswers();
      expect(taken.map((a) => a.action), [notificationActionLater, notificationActionNotToday]);
      expect(await store.getKeys(), {'nouri.profile'});
    });

    test('Android: an answer written down while Nouri runs is applied at once, at the time it was pressed', () async {
      // The background handler's word reaches the running app through the port.
      var heard = 0;
      final port = listenForStoredAnswers(() => heard++);
      addTearDown(port.close);
      IsolateNameServer.lookupPortByName(backgroundAnswerPort)!.send('nouriAnswer.1.later');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(heard, 1);
      // The app then syncs and takes it from the store.
      final first = open();
      await settle(first);
      final saved = store;
      first.dispose();
      now = DateTime(2026, 12, 16, 19, 45);
      final container = open(with_: saved);
      await settle(container);
      device.background.add(
        NotificationAnswer(action: notificationActionLater, reminder: dinner16, at: DateTime(2026, 12, 16, 19, 40)),
      );
      now = DateTime(2026, 12, 16, 19, 46);
      device.onStoredAnswers!();
      await settle(container);
      expect(device.background, isEmpty);
      final prompt = container.read(reminderRecordProvider).state.shown.single;
      expect((prompt.reminder, prompt.outcome), (dinner16, PromptOutcome.answered));
    });

    test('"Delete all my data" drops answers not yet applied, so none reaches the empty store', () async {
      final container = open();
      await settle(container);
      device.background.add(
        NotificationAnswer(action: notificationActionNotToday, reminder: dinner16, at: DateTime(2026, 12, 16, 9)),
      );
      device.onAnswer!(NotificationAnswer(action: notificationActionNotToday, reminder: dinner16, at: now));
      await container.read(reminderDeliveryProvider.notifier).forgetAnswers();
      await container.read(userRecordsProvider).deleteAll();
      container.invalidate(userRecordsProvider);
      await settle(container);
      expect(device.background, isEmpty);
      expect(container.read(reminderRecordProvider).state.notToday, isEmpty);
    });

    test('"Not today" pressed after midnight on a late check-in quiets that evening, not the new day', () async {
      final late = Reminder.capture(DateTime.utc(2026, 12, 16), 23 * 60, CaptureSlot.dinner);
      final answer = NotificationAnswer(
        action: notificationActionNotToday,
        reminder: late,
        at: DateTime(2026, 12, 17, 0, 30),
      );
      expect(answer.quietDay, DateTime.utc(2026, 12, 16));
      expect(
        NotificationAnswer(action: notificationActionNotToday, at: answer.at).quietDay,
        DateTime.utc(2026, 12, 17),
      );
    });

    test('a check-in withdrawn by a "Not today" pressed while closed is not counted as ignored', () async {
      final saved = demoStore();
      unawaited(UserRecords(saved).save(profileRecord, demoProfile().copyWith(completedOn: DateTime.utc(2026, 10, 1))));
      final first = open(with_: saved);
      await settle(first);
      first.read(reminderRecordProvider.notifier).setPerDay(3);
      await settle(first);
      final today = [
        for (final r in device.scheduled.keys)
          if (r.date == DateTime.utc(2026, 12, 16)) r,
      ]..sort((a, b) => a.at.compareTo(b.at));
      expect(today.length, greaterThanOrEqualTo(2), reason: '$today');
      final (earlier, later) = (today.first, today.last);
      first.dispose();
      // "Not today" on the earlier one; the app opens again 3 hours after the later one.
      now = later.at.add(const Duration(hours: 3));
      final closed = FakeNotifications()
        ..background.add(
          NotificationAnswer(
            action: notificationActionNotToday,
            reminder: earlier,
            at: earlier.at.add(const Duration(minutes: 10)),
          ),
        );
      final container = open(notifications: closed, with_: saved);
      await settle(container);
      final state = container.read(reminderRecordProvider).state;
      expect(state.shown.firstWhere((p) => p.reminder == earlier).outcome, PromptOutcome.answered);
      expect(state.shown.where((p) => p.reminder == later), isEmpty);
      expect(state.slots[later.slot]?.ignoredInRow ?? 0, 0);
    });

    test('Later read after the prompt was already settled as ignored still answers it', () async {
      final first = open();
      await settle(first);
      final saved = store;
      first.dispose();
      // Opened at 23:00: the 19:30 check-in arrived and, unanswered, is ignored.
      now = DateTime(2026, 12, 16, 23);
      final container = open(with_: saved);
      await settle(container);
      ShownPrompt prompt() =>
          container.read(reminderRecordProvider).state.shown.firstWhere((p) => p.reminder == dinner16);
      expect(prompt().outcome, PromptOutcome.ignored);
      // Then the answer pressed at 21:20 reaches the app (Android hands it over late).
      device.background.add(
        NotificationAnswer(action: notificationActionLater, reminder: dinner16, at: DateTime(2026, 12, 16, 21, 20)),
      );
      await container.read(reminderDeliveryProvider.notifier).sync();
      expect(prompt().outcome, PromptOutcome.answered);
      expect(container.read(reminderRecordProvider).state.slots[CaptureSlot.dinner]?.ignoredInRow ?? 0, 0);
    });

    test('check-ins scheduled before Photo existed are set again once, with it', () async {
      final saved = demoStore();
      unawaited(
        UserRecords(saved).save(
          deliveryRecord,
          DeliveryRecord(scheduled: [dinner16], askedPermission: true, allowed: true, detailsVersion: 2),
        ),
      );
      final container = open(with_: saved);
      await settle(container);
      expect(device.scheduled.keys, contains(dinner16));
      expect(container.read(reminderDeliveryProvider).detailsVersion, notificationDetailsVersion);
    });

    test('check-ins scheduled before the buttons existed are set again once, with them', () async {
      final saved = demoStore();
      unawaited(
        UserRecords(saved).save(
          deliveryRecord,
          DeliveryRecord(scheduled: [dinner16], askedPermission: true, allowed: true, detailsVersion: 1),
        ),
      );
      final container = open(with_: saved);
      await settle(container);
      expect(device.scheduled.keys, contains(dinner16));
      expect(container.read(reminderDeliveryProvider).detailsVersion, notificationDetailsVersion);
      // The next sync leaves it alone.
      device.scheduled.clear();
      await container.read(reminderDeliveryProvider.notifier).sync();
      expect(device.scheduled, isEmpty);
    });
  });
}

/// A device whose permission read fails.
class _ThrowingCheck extends FakeNotifications {
  @override
  Future<bool?> isAllowed() => Future.error(StateError('no answer'));
}

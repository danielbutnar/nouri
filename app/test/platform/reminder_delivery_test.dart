// Native reminder delivery (platform/notifications): what is handed to the
// device, when it is withdrawn, what counts as shown, and the permission.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/demo_repository.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/features/reminders/reminder_copy.dart';
import 'package:nouri/features/reminders/reminders_state.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/platform/notifications/reminder_delivery.dart';
import 'package:nouri/platform/notifications/reminder_notifications.dart';

import '../support/seed.dart';

/// Records what the app asks of the device.
class FakeNotifications implements ReminderNotifications {
  FakeNotifications({this.schedulesAhead = true, this.allow = true, this.launchedByTap = false, this.failOn});

  @override
  final bool schedulesAhead;
  final bool allow;

  /// The app was opened by a tap on a notification.
  final bool launchedByTap;

  /// A reminder the device refuses to schedule (its time just passed).
  final Reminder? failOn;

  final scheduled = <Reminder, String>{};
  final cancelled = <Reminder>[];
  int permissionRequests = 0;
  int initializations = 0;
  VoidCallback? onTap;

  @override
  bool get delivers => true;

  @override
  Future<void> initialize({required VoidCallback onTap}) async {
    initializations++;
    this.onTap = onTap;
    if (launchedByTap) onTap();
  }

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return allow;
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
    device.onTap!();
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
    expect(deliveryNote(const InAppOnlyNotifications()), contains('need a Nouri server'));
    expect(deliveryNote(FakeNotifications()), contains('notification at their time'));
    expect(deliveryNote(FakeNotifications(schedulesAhead: false)), contains('while Nouri is open'));
  });

  test('the demo repository has a breakfast to copy', () => expect(DemoRepository().bowls, isNotEmpty));
}

// Keeps the device's notifications in step with the engine's reminder
// schedule (0012). Whenever the schedule changes (a log, a setting, a
// pause, the emergency hold, "Delete all my data") and whenever the app
// starts or comes back to the front, Nouri:
//   1. records the reminders the device delivered while the app was closed
//      as shown at their time, so the engine's "ignored in a row" pauses and
//      win-back ladder see them as they do banner prompts;
//   2. works out what is still to come ([upcomingReminders]): with nothing
//      more logged that is today's remaining capture prompts, then (after
//      the silence threshold) only the few welcome-back messages, all of
//      which the engine already gates (budget, quiet hours, start weeks,
//      safety pause, "Not today", chosen pauses);
//   3. cancels what is no longer due and schedules what is new.
// The first time there is something to schedule, it asks for the
// notification permission: that is right after the person chose a number
// of reminders in setup or in Me, so the request comes in context.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/storage/records.dart';
import '../../features/reminders/reminders_state.dart';
import 'reminder_notifications.dart';

/// How far ahead reminders are handed to the device: past the last
/// welcome-back message (day 30 of a silence), so someone who stops opening
/// the app still gets the ladder and then silence.
const deliveryHorizonDays = 31;

/// Most notifications scheduled at once (iOS keeps 64 pending; Nouri needs
/// far fewer: at most 3 capture prompts a day before the silence threshold,
/// then at most 4 welcome-back messages).
const maxScheduled = 48;

/// The reminders still to come after [now], in time order, assuming nothing
/// more is logged, and leaving out any the person was already shown.
List<Reminder> upcomingReminders(ReminderSchedule schedule, DateTime now) {
  final today = calendarDate(now);
  final upcoming = <Reminder>[];
  for (var k = 0; k <= deliveryHorizonDays && upcoming.length < maxScheduled; k++) {
    for (final reminder in schedule.plannedFor(addDays(today, k))) {
      if (!reminder.at.isAfter(now)) continue;
      if (schedule.state.shown.any((p) => p.reminder.sameAs(reminder))) continue;
      upcoming.add(reminder);
      if (upcoming.length == maxScheduled) break;
    }
  }
  return upcoming;
}

/// What is stored about delivery: what is scheduled with the device now,
/// and whether the permission was asked (it is asked once; the person can
/// change it in the system settings).
@immutable
class DeliveryRecord {
  const DeliveryRecord({this.scheduled = const [], this.askedPermission = false, this.allowed});

  /// Reminders handed to the device and not yet known to have arrived.
  final List<Reminder> scheduled;
  final bool askedPermission;

  /// The answer to the permission request; null before it was asked.
  final bool? allowed;

  DeliveryRecord copyWith({List<Reminder>? scheduled, bool? askedPermission, bool? allowed}) => DeliveryRecord(
    scheduled: scheduled ?? this.scheduled,
    askedPermission: askedPermission ?? this.askedPermission,
    allowed: allowed ?? this.allowed,
  );
}

/// Notifications, version 1:
/// `{"scheduled": [<reminder>...], "askedPermission": bool, "allowed": bool?}`.
final deliveryRecord = RecordType<DeliveryRecord>(
  key: 'notifications',
  version: 1,
  encode: (r) => {
    'scheduled': [for (final reminder in r.scheduled) reminder.toJson()],
    'askedPermission': r.askedPermission,
    'allowed': r.allowed,
  },
  decode: (data) => DeliveryRecord(
    scheduled: [for (final item in data['scheduled'] as List<Object?>) Reminder.fromJson(item as Json)],
    askedPermission: data['askedPermission'] as bool,
    allowed: data['allowed'] as bool?,
  ),
);

/// The device's delivery. Tests and the web use [InAppOnlyNotifications];
/// main.dart overrides it with [platformNotifications].
final reminderNotificationsProvider = Provider<ReminderNotifications>((ref) => const InAppOnlyNotifications());

/// Counts taps on notifications; the app opens Today on each (app.dart).
final notificationTapsProvider = NotifierProvider<NotificationTaps, int>(NotificationTaps.new);

class NotificationTaps extends Notifier<int> {
  @override
  int build() => 0;

  void tapped() => state++;
}

final reminderDeliveryProvider = NotifierProvider<ReminderDelivery, DeliveryRecord>(ReminderDelivery.new);

class ReminderDelivery extends Notifier<DeliveryRecord> with PersistedNotifier<DeliveryRecord> {
  @override
  RecordType<DeliveryRecord> get record => deliveryRecord;

  Future<void>? _initialized;
  Future<void> _queue = Future.value();
  bool _pending = false;

  @override
  DeliveryRecord build() {
    final notifications = ref.watch(reminderNotificationsProvider);
    if (!notifications.delivers) return const DeliveryRecord();
    ref.listen(reminderScheduleProvider, (_, _) => _requestSync());
    final lifecycle = AppLifecycleListener(onResume: _requestSync);
    ref.onDispose(lifecycle.dispose);
    _requestSync();
    return loadStored() ?? const DeliveryRecord();
  }

  /// Runs one sync after the current change settles; changes in a burst
  /// (a log updates several records) lead to one sync.
  void _requestSync() {
    if (_pending) return;
    _pending = true;
    _queue = _queue.then((_) async {
      await Future<void>.delayed(Duration.zero);
      _pending = false;
      if (!ref.mounted) return;
      try {
        await sync();
      } on Object catch (error) {
        debugPrint('Nouri: could not update reminder notifications ($error).');
      }
    });
  }

  /// Waits for any sync in progress (tests).
  @visibleForTesting
  Future<void> get settled => _queue;

  /// Brings the device's notifications in line with the schedule now.
  Future<void> sync() async {
    final notifications = ref.read(reminderNotificationsProvider);
    if (!notifications.delivers) return;
    await (_initialized ??= notifications.initialize(
      onTap: () => ref.read(notificationTapsProvider.notifier).tapped(),
    ));
    if (!ref.mounted) return;
    final now = ref.read(clockProvider)();

    // 1. What arrived while the app was away counts as shown at its time.
    final arrived = [
      for (final r in state.scheduled)
        if (!r.at.isAfter(now)) r,
    ];
    if (notifications.schedulesAhead) {
      for (final reminder in arrived) {
        ref.read(reminderRecordProvider.notifier).delivered(reminder);
      }
    }

    // 2. What is still to come.
    final wanted = upcomingReminders(ref.read(reminderScheduleProvider), now);
    if (wanted.isNotEmpty && !state.askedPermission) {
      final allowed = await notifications.requestPermission();
      if (!ref.mounted) return;
      state = state.copyWith(askedPermission: true, allowed: allowed);
    }

    // 3. Cancel what is no longer due; schedule what is new. Timers do not
    // survive a restart, so without scheduling ahead everything is set again.
    final already = notifications.schedulesAhead
        ? {
            for (final r in state.scheduled)
              if (r.at.isAfter(now)) r,
          }
        : <Reminder>{};
    for (final reminder in already) {
      if (!wanted.contains(reminder)) await notifications.cancel(reminder);
    }
    for (final reminder in wanted) {
      if (!already.contains(reminder)) await notifications.schedule(reminder, notificationMessage(reminder));
    }
    if (!ref.mounted) return;
    if (!listEquals(state.scheduled, wanted)) state = state.copyWith(scheduled: wanted);
  }
}

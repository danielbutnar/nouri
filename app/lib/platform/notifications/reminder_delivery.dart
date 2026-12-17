// Keeps the device's notifications in step with the engine's reminder
// schedule (0012). Whenever the schedule changes (a log, a setting, a
// pause, the emergency hold, "Delete all my data") and whenever the app
// starts or comes back to the front, Nouri:
//   1. records the reminders the device delivered while the app was closed
//      as shown at their time, so the engine's "ignored in a row" pauses and
//      win-back ladder see them as they do banner prompts. Only those still
//      due count (one for a day that was counted before it fired, or during
//      the emergency hold, is not a prompt the person ignored), and only
//      when notifications were allowed. A tap on a notification is a tap
//      (0012 section 3: ignored means no log and no tap within 2 hours).
//      Delivered ones are taken out of the notification list once their
//      2 hours pass or they stop being due;
//   2. works out what is still to come ([upcomingReminders]): with nothing
//      more logged that is today's remaining capture prompts, then (after
//      the silence threshold) only the few welcome-back messages, all of
//      which the engine already gates (budget, quiet hours, start weeks,
//      safety pause, "Not today", chosen pauses);
//   3. cancels what is no longer due (anything else of Nouri's the device
//      still holds too, so "Delete all my data" leaves nothing behind) and
//      schedules what is new.
// The first time there is something to schedule, it asks for the
// notification permission: that is right after the person chose a number
// of reminders in setup or in Me, so the request comes in context. It is
// asked once. After that, every sync (so every app start and resume) reads
// whether notifications are allowed now, without asking, because the
// person can turn them on or off in the system settings at any time; the
// Reminders page says so when they are off.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/storage/records.dart';
import '../../features/chat_me/safety_state.dart';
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
  const DeliveryRecord({
    this.scheduled = const [],
    this.askedPermission = false,
    this.allowed,
    this.detailsVersion = notificationDetailsVersion,
  });

  /// Reminders handed to the device: those still to come, and those that
  /// arrived less than [notificationTimeToLive] ago and are still due (so
  /// they can be withdrawn from the notification list later).
  final List<Reminder> scheduled;
  final bool askedPermission;

  /// Whether notifications are allowed: the answer to the permission
  /// request, then what the system reported at the latest sync (start,
  /// resume or a schedule change). Null before it was asked.
  final bool? allowed;

  /// The [notificationDetailsVersion] the [scheduled] ones were set with.
  final int detailsVersion;

  DeliveryRecord copyWith({List<Reminder>? scheduled, bool? askedPermission, bool? allowed, int? detailsVersion}) =>
      DeliveryRecord(
        scheduled: scheduled ?? this.scheduled,
        askedPermission: askedPermission ?? this.askedPermission,
        allowed: allowed ?? this.allowed,
        detailsVersion: detailsVersion ?? this.detailsVersion,
      );
}

/// How notifications are built: 1 before they had buttons and carried the
/// reminder, 2 with "Later" and "Not today" (audit BC-9), 3 with "Photo" on
/// capture check-ins and the plan cue in its own Apple category. Ones set
/// with an older version are set again once, so a reminder scheduled before
/// an update gets its buttons.
const notificationDetailsVersion = 3;

/// Notifications, version 1:
/// `{"scheduled": [<reminder>...], "askedPermission": bool, "allowed": bool?,
/// "detailsVersion": int}` ("detailsVersion" added later; missing means 1).
final deliveryRecord = RecordType<DeliveryRecord>(
  key: 'notifications',
  version: 1,
  encode: (r) => {
    'scheduled': [for (final reminder in r.scheduled) reminder.toJson()],
    'askedPermission': r.askedPermission,
    'allowed': r.allowed,
    'detailsVersion': r.detailsVersion,
  },
  decode: (data) => DeliveryRecord(
    scheduled: [for (final item in data['scheduled'] as List<Object?>) Reminder.fromJson(item as Json)],
    askedPermission: data['askedPermission'] as bool,
    allowed: data['allowed'] as bool?,
    detailsVersion: data['detailsVersion'] as int? ?? 1,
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

/// Counts "Photo" presses on a check-in notification; the app opens the photo
/// log flow on each (app.dart), as the banner's "Photo" does.
final notificationPhotoProvider = NotifierProvider<NotificationPhotos, int>(NotificationPhotos.new);

class NotificationPhotos extends Notifier<int> {
  @override
  int build() => 0;

  void requested() => state++;
}

/// What outlives one [ReminderDelivery]: the notifier is rebuilt (and, in
/// Riverpod 3, recreated) when the stored records are replaced ("Delete all
/// my data"), but syncs must still run one at a time, the plugin is set up
/// once, and a tap must reach whichever notifier is current.
class _DeliverySession {
  _DeliverySession(this._ref);

  final Ref _ref;
  Future<void> queue = Future.value();
  bool pending = false;
  Future<void>? _initialized;

  /// Taps and button presses on notifications not yet applied, in order.
  final answers = <NotificationAnswer>[];

  /// Asks the current notifier for a sync.
  VoidCallback? requestSync;

  Future<void> initialize(ReminderNotifications notifications) async {
    try {
      await (_initialized ??= notifications.initialize(
        onAnswer: (answer) {
          // Heard while Nouri runs: stamped with the app's clock now.
          answers.add(
            NotificationAnswer(action: answer.action, reminder: answer.reminder, at: _ref.read(clockProvider)()),
          );
          // A tap on the notification opens Today (app.dart); "Later" and
          // "Not today" do their work without moving the app; "Photo" opens
          // the photo log flow once the sync has applied it.
          if (answer.action == null) _ref.read(notificationTapsProvider.notifier).tapped();
          requestSync?.call();
        },
        onStoredAnswers: () => requestSync?.call(),
      ));
    } on Object {
      // A failed setup is tried again on the next sync.
      _initialized = null;
      rethrow;
    }
  }
}

final _deliverySessionProvider = Provider<_DeliverySession>((ref) {
  ref.watch(reminderNotificationsProvider);
  return _DeliverySession(ref);
});

final reminderDeliveryProvider = NotifierProvider<ReminderDelivery, DeliveryRecord>(ReminderDelivery.new);

class ReminderDelivery extends Notifier<DeliveryRecord> with PersistedNotifier<DeliveryRecord> {
  @override
  RecordType<DeliveryRecord> get record => deliveryRecord;

  _DeliverySession get _session => ref.read(_deliverySessionProvider);

  @override
  DeliveryRecord build() {
    final notifications = ref.watch(reminderNotificationsProvider);
    if (!notifications.delivers) return const DeliveryRecord();
    ref.listen(reminderScheduleProvider, (_, _) => _requestSync());
    final lifecycle = AppLifecycleListener(onResume: _requestSync);
    final session = _session..requestSync = _requestSync;
    ref.onDispose(() {
      lifecycle.dispose();
      if (session.requestSync == _requestSync) session.requestSync = null;
    });
    _requestSync();
    return loadStored() ?? const DeliveryRecord();
  }

  /// Runs one sync after the current change settles; changes in a burst
  /// (a log updates several records) lead to one sync. Syncs never overlap,
  /// also across a rebuild of this notifier.
  void _requestSync() {
    if (!ref.mounted) return;
    final session = _session;
    if (session.pending) return;
    session.pending = true;
    session.queue = session.queue.then((_) async {
      await Future<void>.delayed(Duration.zero);
      session.pending = false;
      if (!ref.mounted) return;
      try {
        await sync();
      } on Object catch (error) {
        debugPrint('Nouri: could not update reminder notifications ($error).');
      }
    });
  }

  /// "Delete all my data": answers given from notifications and not yet
  /// applied are dropped, those heard while Nouri runs and those written
  /// down in the background, so none is applied to the empty store.
  Future<void> forgetAnswers() async {
    _session.answers.clear();
    final notifications = ref.read(reminderNotificationsProvider);
    if (!notifications.delivers) return;
    try {
      await notifications.takeBackgroundAnswers();
    } on Object catch (error) {
      debugPrint('Nouri: could not remove answers given from notifications ($error).');
    }
  }

  /// Waits for any sync in progress (tests).
  @visibleForTesting
  Future<void> get settled => _session.queue;

  /// Brings the device's notifications in line with the schedule now.
  Future<void> sync() async {
    final notifications = ref.read(reminderNotificationsProvider);
    if (!notifications.delivers) return;
    final session = _session;
    await session.initialize(notifications);
    if (!ref.mounted) return;
    final clock = ref.read(clockProvider);
    var now = clock();
    final reminders = ref.read(reminderRecordProvider.notifier);

    // 0. Whether notifications are allowed now: read, never asked again
    // (the prompt is asked once, in step 2). One that fails or cannot tell
    // keeps the stored answer.
    final allowedBefore = state.allowed;
    if (state.askedPermission) {
      bool? allowedNow;
      try {
        allowedNow = await notifications.isAllowed();
      } on Object catch (error) {
        debugPrint('Nouri: could not read the notification permission ($error).');
      }
      if (!ref.mounted) return;
      if (allowedNow != null && allowedNow != state.allowed) state = state.copyWith(allowed: allowedNow);
    }
    // Arrived only if allowed both before and now: one turned off in
    // between may not have been shown, and is not counted as ignored.
    final arrived = allowedBefore != false && state.allowed != false;

    // Taps and buttons: the ones pressed while Nouri was closed (Android
    // keeps them for the app), then the ones heard while it runs, each
    // applied at the time it was pressed (step 1b). Read first, because a
    // "Not today" withdrew the rest of its day's notifications at once.
    List<NotificationAnswer> background = const [];
    try {
      background = await notifications.takeBackgroundAnswers();
    } on Object catch (error) {
      debugPrint('Nouri: could not read answers given from notifications ($error).');
    }
    if (!ref.mounted) return;
    final answers = [...background, ...session.answers]..sort((a, b) => a.at.compareTo(b.at));
    session.answers.clear();
    // "Not today" quiets the day of the check-in it was pressed on.
    bool quieted(Reminder r) =>
        answers.any((a) => a.action == notificationActionNotToday && a.quietDay == r.date && !a.at.isAfter(r.at));

    // 1. What arrived while the app was away counts as shown at its time,
    // if it was still due then and notifications were allowed. Due is
    // judged on the schedule before any of them is recorded, so a slot
    // paused by settling one of them does not hide the others; one after a
    // "Not today" on its day was withdrawn and never arrived.
    final before = ref.read(reminderScheduleProvider);
    bool due(Reminder r) => before.plannedFor(r.date).any(r.sameAs) && !quieted(r);
    final inList = <Reminder>[];
    final gone = <Reminder>[];
    for (final reminder in state.scheduled) {
      if (reminder.at.isAfter(now)) continue;
      final stillDue = due(reminder);
      if (notifications.schedulesAhead && arrived && stillDue) reminders.delivered(reminder, settle: false);
      // One that did not arrive is dropped here, so a later sync (once they
      // are on again) cannot count it either.
      if (stillDue && arrived && now.difference(reminder.at) < notificationTimeToLive) {
        inList.add(reminder);
      } else {
        gone.add(reminder);
      }
    }
    // 1b. The answers, with no wait in between, so nothing settles a prompt
    // before its answer is in. A tap or "Later" is an answer; "Not today"
    // quiets that day, as the banner's does, and step 3 then withdraws the
    // rest of the day's notifications. One that names its reminder answers
    // that prompt even if it was read late (engine answeredPrompt).
    // "Photo" answers its prompt like "Later" and then opens the photo log
    // flow, once, if it was pressed just now (see [photoActionWindow]) and
    // no safety pause is on.
    var openPhoto = false;
    for (final answer in answers) {
      if (answer.action == notificationActionNotToday) {
        reminders.notTodayAt(answer.quietDay, answer.at, reminder: answer.reminder);
      } else {
        reminders.answerAt(answer.at, reminder: answer.reminder);
      }
      if (answer.action == notificationActionPhoto && now.difference(answer.at).abs() < photoActionWindow) {
        openPhoto = true;
      }
    }
    // Never while a safety pause is on (0003 parts 2 and 2.1: prompts stop),
    // even for a press that reached the app late; the press still answers.
    if (openPhoto && !ref.read(safetyPauseProvider)) ref.read(notificationPhotoProvider.notifier).requested();
    // Only now are prompts whose 2 hours passed settled (ignored), so an
    // answer pressed in time is never counted as ignored.
    reminders.refresh();
    for (final reminder in gone) {
      if (!ref.mounted) return;
      await notifications.cancel(reminder);
    }
    if (!ref.mounted) return;

    // 2. What is still to come.
    var wanted = upcomingReminders(ref.read(reminderScheduleProvider), now);
    if (wanted.isNotEmpty && !state.askedPermission) {
      final allowed = await notifications.requestPermission();
      if (!ref.mounted) return;
      state = state.copyWith(askedPermission: true, allowed: allowed);
      // The person may have taken a while to answer.
      now = clock();
      wanted = upcomingReminders(ref.read(reminderScheduleProvider), now);
    }

    // 3. Cancel what is no longer due; schedule what is new. Timers do not
    // survive a restart, so without scheduling ahead everything is set again.
    final already = notifications.schedulesAhead && state.detailsVersion == notificationDetailsVersion
        ? {
            for (final r in state.scheduled)
              if (r.at.isAfter(now)) r,
          }
        : <Reminder>{};
    for (final reminder in already) {
      if (!ref.mounted) return;
      if (!wanted.contains(reminder)) await notifications.cancel(reminder);
    }
    if (!ref.mounted) return;
    await notifications.cancelAllExcept([...inList, ...wanted]);
    final scheduled = [...inList];
    for (final reminder in wanted) {
      if (!ref.mounted) return;
      if (already.contains(reminder)) {
        scheduled.add(reminder);
        continue;
      }
      try {
        await notifications.schedule(reminder, notificationMessage(reminder));
        scheduled.add(reminder);
      } on Object catch (error) {
        // One that cannot be set (its time passed meanwhile) does not stop
        // the rest.
        debugPrint('Nouri: could not schedule a reminder notification ($error).');
      }
    }
    if (!ref.mounted) return;
    if (!listEquals(state.scheduled, scheduled) || state.detailsVersion != notificationDetailsVersion) {
      state = state.copyWith(scheduled: scheduled, detailsVersion: notificationDetailsVersion);
    }
  }
}

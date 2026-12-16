// How a reminder reaches the person on each platform (0012 "Delivery").
// The engine decides which reminders are due and when
// (packages/engine/lib/src/reminders.dart); this file only hands them to
// the device. Every platform also keeps the in-app banner on Today.
//
// - Web (the iPhone web app): nothing here. A web app cannot schedule its
//   own notifications and web push needs a server sender (0012), so
//   reminders stay in-app only.
// - Android, macOS, Windows (and iOS once there is a native iPhone build):
//   local notifications scheduled ahead with flutter_local_notifications.
//   Android uses inexact alarms (no exact-alarm permission) and the
//   Android 13+ notification permission; each notification removes itself
//   after 2 hours, the push time-to-live of 0012, so a dinner prompt never
//   sits there at breakfast.
// - Linux: the plugin can show a notification but not schedule one, so
//   Nouri shows it at its time while the app is running (the same as the
//   banner, but visible when the window is in the background).
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../features/reminders/reminder_copy.dart';

/// What every notification says in its title. Lock-screen text is generic
/// and data-free (0012 section 5, 0003 part 6): no foods, amounts or
/// numbers, so the title is just the app's name and the body is the
/// reminder's one steady line ([reminderMessage]).
const notificationTitle = 'Nouri';

/// How long a delivered notification stays (0012: push time-to-live 2 hours).
const notificationTimeToLive = Duration(hours: 2);

/// A stable notification id for [reminder]: the same reminder always gets
/// the same id, so it can be cancelled when it is no longer due.
int notificationId(Reminder reminder) {
  final date = reminder.date;
  final slot = switch (reminder.kind) {
    'breakfast' => 1,
    'lunch' => 2,
    'dinner' => 3,
    _ => 4 + (reminder.winBack?.index ?? 0),
  };
  // yyyymmdd * 10 + slot fits a 32-bit signed int until year 21474.
  return ((date.year * 100 + date.month) * 100 + date.day) * 10 + slot;
}

/// Delivery of reminders by the device. One implementation per platform.
abstract interface class ReminderNotifications {
  /// Whether this platform delivers anything beyond the in-app banner.
  bool get delivers;

  /// Whether notifications are scheduled with the system ahead of time, so
  /// they arrive while the app is closed.
  bool get schedulesAhead;

  /// Sets up the platform's notification service. [onTap] runs when the
  /// person taps a notification (the app opens on Today).
  Future<void> initialize({required VoidCallback onTap});

  /// Asks the person for permission to show notifications where the
  /// platform needs it (Android 13+, macOS, iOS). True when allowed.
  Future<bool> requestPermission();

  /// Whether notifications are allowed for Nouri right now, read without
  /// asking (the person can turn them on or off in the system settings at
  /// any time). Null when the platform cannot tell.
  Future<bool?> isAllowed();

  /// Opens the system's notification settings for Nouri. False where the
  /// platform has no such page (or it could not be opened).
  Future<bool> openSettings();

  /// Makes [reminder] arrive at its time, saying [message].
  Future<void> schedule(Reminder reminder, String message);

  /// Withdraws [reminder]: before its time it never arrives; after, it is
  /// taken out of the notification list where the platform allows it.
  Future<void> cancel(Reminder reminder);

  /// Withdraws every pending notification of Nouri's except [keep]: the
  /// device's own list is the truth, so nothing is left behind when the
  /// stored record was lost or emptied ("Delete all my data").
  Future<void> cancelAllExcept(Iterable<Reminder> keep);
}

/// The web and tests: reminders stay in-app (the banner on Today).
class InAppOnlyNotifications implements ReminderNotifications {
  const InAppOnlyNotifications();

  @override
  bool get delivers => false;

  @override
  bool get schedulesAhead => false;

  @override
  Future<void> initialize({required VoidCallback onTap}) async {}

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<bool?> isAllowed() async => null;

  @override
  Future<bool> openSettings() async => false;

  @override
  Future<void> schedule(Reminder reminder, String message) async {}

  @override
  Future<void> cancel(Reminder reminder) async {}

  @override
  Future<void> cancelAllExcept(Iterable<Reminder> keep) async {}
}

const _androidChannelId = 'reminders';
const _androidChannelName = 'Reminders';
const _androidChannelDescription = 'The check-ins you chose in Nouri. Change how many in Me › Reminders.';

/// The status-bar icon: a white bowl on transparent, the Today tab's shape
/// (android/app/src/main/res/drawable/ic_stat_nouri.xml, kept from resource
/// shrinking by res/raw/keep.xml). The colour launcher icon would show as a
/// white blob there.
const _androidIcon = 'ic_stat_nouri';

/// The plugin's settings for every platform this app is built for.
const _initializationSettings = InitializationSettings(
  android: AndroidInitializationSettings(_androidIcon),
  iOS: DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  ),
  macOS: DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  ),
  linux: LinuxInitializationSettings(defaultActionName: 'Open Nouri'),
  windows: WindowsInitializationSettings(
    appName: 'Nouri',
    appUserModelId: 'App.Nouri.Nouri',
    // A fixed GUID for Nouri's toast activator (any GUID works, it only has
    // to stay the same between versions).
    guid: '6f1c2a54-3b0e-4d5a-9a57-2c8e4f7d9b13',
    // Without an MSIX package, Windows removes a shown toast by id only
    // when it has a group (the plugin's README), and Nouri withdraws shown
    // ones after their 2 hours or when they stop being due.
    groupName: 'reminders',
  ),
);

NotificationDetails _details() => NotificationDetails(
  android: AndroidNotificationDetails(
    _androidChannelId,
    _androidChannelName,
    channelDescription: _androidChannelDescription,
    icon: _androidIcon,
    // Default importance: it makes a sound but never pops over what the
    // person is doing (no false urgency, 0012 section 5).
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
    category: AndroidNotificationCategory.reminder,
    timeoutAfter: notificationTimeToLive.inMilliseconds,
    visibility: NotificationVisibility.public,
  ),
  iOS: const DarwinNotificationDetails(),
  macOS: const DarwinNotificationDetails(),
  linux: const LinuxNotificationDetails(),
  windows: const WindowsNotificationDetails(),
);

/// Android, iOS, macOS and Windows: notifications scheduled with the system.
class ScheduledNotifications implements ReminderNotifications {
  ScheduledNotifications([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _launchReported = false;

  @override
  bool get delivers => true;

  @override
  bool get schedulesAhead => true;

  @override
  Future<void> initialize({required VoidCallback onTap}) async {
    await _plugin.initialize(settings: _initializationSettings, onDidReceiveNotificationResponse: (_) => onTap());
    // The launch tap is reported once, even if initialize runs again.
    if (_launchReported) return;
    _launchReported = true;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) onTap();
  }

  @override
  Future<bool> requestPermission() async {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        return await android?.requestNotificationsPermission() ?? false;
      case TargetPlatform.iOS:
        final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
        return await ios?.requestPermissions(alert: true, sound: true) ?? false;
      case TargetPlatform.macOS:
        final macos = _plugin.resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>();
        return await macos?.requestPermissions(alert: true, sound: true) ?? false;
      default:
        return true;
    }
  }

  @override
  Future<bool?> isAllowed() async {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        return android?.areNotificationsEnabled();
      case TargetPlatform.iOS:
        final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
        return (await ios?.checkPermissions())?.isEnabled;
      case TargetPlatform.macOS:
        final macos = _plugin.resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>();
        return (await macos?.checkPermissions())?.isEnabled;
      default:
        // Windows asks nothing; a toast turned off there is not reported.
        return true;
    }
  }

  @override
  Future<bool> openSettings() async {
    final opened = switch (defaultTargetPlatform) {
      TargetPlatform.android =>
        _plugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.openAppNotificationSettings(),
      TargetPlatform.iOS =>
        _plugin
            .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
            ?.openAppNotificationSettings(),
      TargetPlatform.macOS =>
        _plugin
            .resolvePlatformSpecificImplementation<MacOSFlutterLocalNotificationsPlugin>()
            ?.openAppNotificationSettings(),
      _ => null,
    };
    return await opened ?? false;
  }

  @override
  Future<void> schedule(Reminder reminder, String message) => _plugin.zonedSchedule(
    id: notificationId(reminder),
    // The local clock time becomes one instant here, so a time-zone or
    // daylight-saving change after scheduling is caught by the next sync
    // (every app start and resume), not by the system.
    scheduledDate: tz.TZDateTime.from(reminder.at, tz.UTC),
    notificationDetails: _details(),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    title: notificationTitle,
    body: message,
    payload: reminder.kind,
  );

  @override
  Future<void> cancel(Reminder reminder) => _plugin.cancel(id: notificationId(reminder));

  @override
  Future<void> cancelAllExcept(Iterable<Reminder> keep) async {
    final ids = {for (final r in keep) notificationId(r)};
    for (final pending in await _plugin.pendingNotificationRequests()) {
      if (!ids.contains(pending.id)) await _plugin.cancel(id: pending.id);
    }
  }
}

/// Linux: the plugin shows notifications but cannot schedule them, so each
/// one is shown by a timer while the app runs.
class TimedNotifications implements ReminderNotifications {
  TimedNotifications({FlutterLocalNotificationsPlugin? plugin, DateTime Function()? clock})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
      _clock = clock ?? DateTime.now;

  final FlutterLocalNotificationsPlugin _plugin;
  final DateTime Function() _clock;
  final _timers = <int, Timer>{};
  final _shown = <int>{};

  @override
  bool get delivers => true;

  @override
  bool get schedulesAhead => false;

  @override
  Future<void> initialize({required VoidCallback onTap}) async {
    await _plugin.initialize(settings: _initializationSettings, onDidReceiveNotificationResponse: (_) => onTap());
  }

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<bool?> isAllowed() async => true;

  @override
  Future<bool> openSettings() async => false;

  @override
  Future<void> schedule(Reminder reminder, String message) async {
    final id = notificationId(reminder);
    _timers.remove(id)?.cancel();
    final wait = reminder.at.difference(_clock());
    if (wait.isNegative) return;
    // A timer counts running time, so after the computer slept it can fire
    // late; past the time to live it shows nothing (no dinner prompt at
    // breakfast).
    _timers[id] = Timer(wait, () {
      _timers.remove(id);
      if (_clock().difference(reminder.at) >= notificationTimeToLive) return;
      _shown.add(id);
      unawaited(
        _plugin
            .show(id: id, title: notificationTitle, body: message, notificationDetails: _details())
            .catchError((Object error) => debugPrint('Nouri: could not show a notification ($error).')),
      );
    });
  }

  @override
  Future<void> cancel(Reminder reminder) async {
    final id = notificationId(reminder);
    _timers.remove(id)?.cancel();
    if (_shown.remove(id)) await _plugin.cancel(id: id);
  }

  @override
  Future<void> cancelAllExcept(Iterable<Reminder> keep) async {
    final ids = {for (final r in keep) notificationId(r)};
    for (final id in [..._timers.keys]) {
      if (!ids.contains(id)) _timers.remove(id)!.cancel();
    }
  }

  /// Reminders waiting on a timer (tests).
  @visibleForTesting
  int get waiting => _timers.length;

  /// Notifications the timers showed (tests).
  @visibleForTesting
  int get shownCount => _shown.length;
}

/// The delivery for the platform this app runs on.
ReminderNotifications platformNotifications() {
  if (kIsWeb) return const InAppOnlyNotifications();
  return switch (defaultTargetPlatform) {
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.macOS ||
    TargetPlatform.windows => ScheduledNotifications(),
    TargetPlatform.linux => TimedNotifications(),
    TargetPlatform.fuchsia => const InAppOnlyNotifications(),
  };
}

/// The banner's line, used as the notification's body.
String notificationMessage(Reminder reminder) => reminderMessage(reminder);

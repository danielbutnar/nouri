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
import 'dart:convert';
import 'dart:isolate';
import 'dart:ui' show DartPluginRegistrant, IsolateNameServer;

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  /// Sets up the platform's notification service. [onAnswer] runs when the
  /// person taps a notification (the app opens on Today) or one of its
  /// buttons while Nouri is running or is started by it. [onStoredAnswers]
  /// runs when a button's answer was written down for
  /// [takeBackgroundAnswers] while Nouri runs (Android).
  Future<void> initialize({required void Function(NotificationAnswer answer) onAnswer, VoidCallback? onStoredAnswers});

  /// Answers given with a notification's buttons in the background
  /// (Android: always, also while Nouri runs), oldest first; each is
  /// returned once.
  Future<List<NotificationAnswer>> takeBackgroundAnswers();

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
  Future<void> initialize({
    required void Function(NotificationAnswer answer) onAnswer,
    VoidCallback? onStoredAnswers,
  }) async {}

  @override
  Future<List<NotificationAnswer>> takeBackgroundAnswers() async => const [];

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

/// A check-in reminder's buttons (0012 section 5: "Actions work from the
/// notification"). "Later" counts as an answer and nothing else; "Not
/// today" makes the rest of the day quiet and records a rest day, as on the
/// banner. "Photo" (capture prompts only) answers the prompt and opens Nouri
/// in the photo log flow, as the banner's "Photo" does: rung 4 of the
/// capture ladder (0012 section 2 moment 2; research/behaviour/02 S2, C).
///
/// "Same as usual" is not built: the only usuals are mockup A's examples
/// (LogDemo.usuals), so there is nothing real to repeat yet. It waits on
/// real usual meals (docs/phases/phase-8-habits.md). Android shows at most
/// three action buttons, and capture prompts already have three, so adding
/// "Same as usual" needs one of the four dropped or merged on Android (for
/// example "Later"), decided from 0012 then.
const notificationActionLater = 'later';
const notificationActionNotToday = 'not_today';
const notificationActionPhoto = 'photo';

/// Every action a notification button can carry.
const notificationActions = [notificationActionPhoto, notificationActionLater, notificationActionNotToday];

/// How recent a "Photo" press must be to open the camera. The button opens
/// Nouri at once, so a press is normally heard within seconds; one that
/// reaches the app much later (written down and read at a later start) still
/// answers its prompt but does not open the camera out of nowhere.
const photoActionWindow = Duration(minutes: 10);

/// What the person did with a notification.
@immutable
class NotificationAnswer {
  const NotificationAnswer({required this.at, this.action, this.reminder});

  /// [notificationActionPhoto], [notificationActionLater],
  /// [notificationActionNotToday], or null for a tap on the notification
  /// itself.
  final String? action;

  /// The reminder it was, when the notification said so.
  final Reminder? reminder;

  /// When the person answered (local time).
  final DateTime at;

  /// The day a "Not today" quiets: the day of the check-in it was pressed
  /// on (pressed after midnight on a late check-in, that evening's day, not
  /// the new one the person has not seen a prompt for), or the day it was
  /// pressed when the notification did not say.
  DateTime get quietDay => reminder?.date ?? calendarDate(at);

  Map<String, Object?> toJson() => {'action': action, 'reminder': reminder?.toJson(), 'at': at.toIso8601String()};

  static NotificationAnswer? fromJson(Object? json) {
    if (json is! Map) return null;
    final at = DateTime.tryParse('${json['at']}');
    if (at == null) return null;
    return NotificationAnswer(action: json['action'] as String?, reminder: _reminderFrom(json['reminder']), at: at);
  }
}

Reminder? _reminderFrom(Object? json) {
  try {
    final value = json is String ? jsonDecode(json) : json;
    return value is Map ? Reminder.fromJson(value.cast<String, Object?>()) : null;
  } on Object {
    return null;
  }
}

/// The notification payload: the reminder, as JSON.
String notificationPayload(Reminder reminder) => jsonEncode(reminder.toJson());

/// Reads a platform's response. A Windows button carries `<action>:<payload>`
/// in its launch arguments, which arrive as both actionId and payload; the
/// other platforms send the action id and the payload separately. Anything
/// else is a tap on the notification itself.
NotificationAnswer notificationAnswerFrom({String? actionId, String? payload, required DateTime at}) {
  for (final action in notificationActions) {
    if (actionId == action) return NotificationAnswer(action: action, reminder: _reminderFrom(payload), at: at);
    if (actionId != null && actionId.startsWith('$action:')) {
      return NotificationAnswer(action: action, reminder: _reminderFrom(actionId.substring(action.length + 1)), at: at);
    }
  }
  return NotificationAnswer(reminder: _reminderFrom(payload), at: at);
}

/// Where Android's background handler leaves answers for the app, one key
/// per answer (read and removed by
/// [ReminderNotifications.takeBackgroundAnswers]), so two presses in quick
/// succession never overwrite each other. Outside Nouri's `nouri.` records:
/// the record store keeps a cache that would not see a key written by
/// another isolate. They live only until the next sync, and "Delete all my
/// data" removes them too (chat_me/widgets/sheets.dart).
const backgroundAnswerPrefix = 'nouriAnswer.';

/// The port the running app listens on (Android): a button press is handled
/// in a background isolate even while Nouri is open, and is passed on here
/// so the open app updates at once.
const backgroundAnswerPort = 'nouri.notificationAnswers';

/// Android runs this in a background isolate when "Later" or "Not today" is
/// pressed (those buttons do not open the app; "Photo" opens it and arrives
/// as a foreground answer instead, but one that came here would be written
/// down the same way). For "Not today" it first withdraws the
/// rest of that day's reminders, then writes the answer down for the app
/// and tells the app if it is running.
@pragma('vm:entry-point')
Future<void> nouriNotificationBackgroundAnswer(NotificationResponse response) async {
  final answer = notificationAnswerFrom(actionId: response.actionId, payload: response.payload, at: DateTime.now());
  if (answer.action == null) return;
  try {
    // A background engine has no Dart plugin registrations of its own
    // (shared_preferences needs them).
    DartPluginRegistrant.ensureInitialized();
    if (answer.action == notificationActionNotToday) {
      final plugin = FlutterLocalNotificationsPlugin();
      for (final id in notificationIdsOn(answer.quietDay)) {
        await plugin.cancel(id: id);
      }
    }
  } on Object catch (error) {
    debugPrint("Nouri: could not withdraw the day's reminders ($error).");
  }
  final key = '$backgroundAnswerPrefix${answer.at.microsecondsSinceEpoch}.${answer.action}';
  try {
    await SharedPreferencesAsync().setString(key, jsonEncode(answer.toJson()));
  } on Object catch (error) {
    debugPrint('Nouri: could not keep a notification answer ($error).');
  }
  IsolateNameServer.lookupPortByName(backgroundAnswerPort)?.send(key);
}

/// Listens for the background handler's word that an answer was written
/// down ([backgroundAnswerPort]); the port replaces any left by an earlier
/// run of the app (a restart keeps the name server).
ReceivePort listenForStoredAnswers(VoidCallback onStoredAnswers) {
  final port = ReceivePort();
  IsolateNameServer.removePortNameMapping(backgroundAnswerPort);
  IsolateNameServer.registerPortWithName(port.sendPort, backgroundAnswerPort);
  port.listen((_) => onStoredAnswers());
  return port;
}

/// Every notification id a day can have (its capture slots and win-back
/// steps), as [notificationId] makes them.
List<int> notificationIdsOn(DateTime date) {
  final day = (date.year * 100 + date.month) * 100 + date.day;
  return [for (var slot = 1; slot <= 4 + WinBackStep.values.length - 1; slot++) day * 10 + slot];
}

/// The answers the background handler left, oldest first; each is removed
/// once read (only the keys read, so one written meanwhile is kept).
Future<List<NotificationAnswer>> takeStoredAnswers({SharedPreferencesAsync? store}) async {
  final preferences = store ?? SharedPreferencesAsync();
  final keys = {
    for (final key in await preferences.getKeys())
      if (key.startsWith(backgroundAnswerPrefix)) key,
  };
  final answers = <NotificationAnswer>[];
  for (final key in keys) {
    final stored = await preferences.getString(key);
    await preferences.remove(key);
    if (stored == null) continue;
    try {
      if (NotificationAnswer.fromJson(jsonDecode(stored)) case final answer?) answers.add(answer);
    } on Object {
      // A broken entry is dropped.
    }
  }
  return answers..sort((a, b) => a.at.compareTo(b.at));
}

const _androidChannelId = 'reminders';
const _androidChannelName = 'Reminders';
const _androidChannelDescription = 'The check-ins you chose in Nouri. Change how many in Me › Reminders.';

/// The status-bar icon: a white bowl on transparent, the Today tab's shape
/// (android/app/src/main/res/drawable/ic_stat_nouri.xml, kept from resource
/// shrinking by res/raw/keep.xml). The colour launcher icon would show as a
/// white blob there.
const _androidIcon = 'ic_stat_nouri';

/// Apple: the buttons of a check-in, opening Nouri to apply them (no
/// background handler on Apple platforms; the native iPhone app is not
/// built yet). A capture check-in has "Photo" too; the person's own plan
/// cue keeps only "Later" and "Not today", so it has its own category.
const _darwinCaptureCategory = 'capture';
const _darwinCueCategory = 'cue';
final _darwinCategories = [
  for (final (category, reminder) in [
    (_darwinCaptureCategory, Reminder.capture(DateTime.utc(2000), 0, CaptureSlot.dinner)),
    (_darwinCueCategory, Reminder.cue(DateTime.utc(2000), 0)),
  ])
    DarwinNotificationCategory(
      category,
      actions: [
        for (final (id, label) in notificationButtons(reminder))
          DarwinNotificationAction.plain(id, label, options: {DarwinNotificationActionOption.foreground}),
      ],
    ),
];

/// The plugin's settings for every platform this app is built for.
final _initializationSettings = InitializationSettings(
  android: const AndroidInitializationSettings(_androidIcon),
  iOS: DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
    notificationCategories: _darwinCategories,
  ),
  macOS: DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
    notificationCategories: _darwinCategories,
  ),
  linux: const LinuxInitializationSettings(defaultActionName: 'Open Nouri'),
  windows: const WindowsInitializationSettings(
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

/// The buttons a notification for [reminder] has, as (action id, label).
/// Only a check-in has them; a welcome-back message opens Nouri, where its
/// own choices are (0012 section 3). "Photo" is on capture check-ins only
/// (0012 section 2 moment 2 and section 5 list it for capture prompts): never
/// on a welcome-back message or the person's plan cue, whose banner has no
/// photo either. Labels are English only, as the rest of the notification is
/// (the reminder copy has no Romanian yet).
List<(String, String)> notificationButtons(Reminder reminder) {
  if (reminder.winBack != null) return const [];
  return [
    if (reminder.slot != null) (notificationActionPhoto, 'Photo'),
    (notificationActionLater, 'Later'),
    (notificationActionNotToday, 'Not today'),
  ];
}

/// The Apple category for [reminder]'s buttons, null when it has none.
@visibleForTesting
String? darwinCategoryFor(Reminder reminder) => notificationButtons(reminder).isEmpty
    ? null
    : reminder.slot != null
    ? _darwinCaptureCategory
    : _darwinCueCategory;

/// The notification's look and buttons, the same buttons on every platform.
@visibleForTesting
NotificationDetails notificationDetailsFor(Reminder reminder) {
  final buttons = notificationButtons(reminder);
  final payload = notificationPayload(reminder);
  return NotificationDetails(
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
      // "Later" and "Not today" run without opening Nouri (background
      // handler); "Photo" opens it (the camera needs the app), and its
      // answer arrives like a tap, with the action id.
      actions: [
        for (final (id, label) in buttons)
          AndroidNotificationAction(id, label, showsUserInterface: id == notificationActionPhoto),
      ],
    ),
    iOS: DarwinNotificationDetails(categoryIdentifier: darwinCategoryFor(reminder)),
    macOS: DarwinNotificationDetails(categoryIdentifier: darwinCategoryFor(reminder)),
    linux: LinuxNotificationDetails(
      actions: [for (final (id, label) in buttons) LinuxNotificationAction(key: id, label: label)],
    ),
    // Windows buttons keep the plugin's default foreground activation, so
    // "Photo" starts or brings up Nouri; each carries `<action>:<reminder>`.
    windows: WindowsNotificationDetails(
      actions: [for (final (id, label) in buttons) WindowsAction(content: label, arguments: '$id:$payload')],
    ),
  );
}

/// Android, iOS, macOS and Windows: notifications scheduled with the system.
class ScheduledNotifications implements ReminderNotifications {
  ScheduledNotifications([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _launchReported = false;
  ReceivePort? _port;

  @override
  bool get delivers => true;

  @override
  bool get schedulesAhead => true;

  @override
  Future<void> initialize({
    required void Function(NotificationAnswer answer) onAnswer,
    VoidCallback? onStoredAnswers,
  }) async {
    NotificationAnswer read(NotificationResponse? response) =>
        notificationAnswerFrom(actionId: response?.actionId, payload: response?.payload, at: DateTime.now());
    await _plugin.initialize(
      settings: _initializationSettings,
      onDidReceiveNotificationResponse: (response) => onAnswer(read(response)),
      // Android: a button pressed while Nouri is closed.
      onDidReceiveBackgroundNotificationResponse: nouriNotificationBackgroundAnswer,
    );
    // Android: a button pressed while Nouri is open is still handled in the
    // background isolate, which says so here; the sync then takes it from
    // the store with its time (only syncs take answers, one at a time).
    if (_port == null && defaultTargetPlatform == TargetPlatform.android && onStoredAnswers != null) {
      _port = listenForStoredAnswers(onStoredAnswers);
    }
    // The launch tap (or button) is reported once, even if initialize runs again.
    if (_launchReported) return;
    _launchReported = true;
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) onAnswer(read(launch!.notificationResponse));
  }

  @override
  Future<List<NotificationAnswer>> takeBackgroundAnswers() => takeStoredAnswers();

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
    notificationDetails: notificationDetailsFor(reminder),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    title: notificationTitle,
    body: message,
    payload: notificationPayload(reminder),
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
  Future<void> initialize({
    required void Function(NotificationAnswer answer) onAnswer,
    VoidCallback? onStoredAnswers,
  }) async {
    await _plugin.initialize(
      settings: _initializationSettings,
      onDidReceiveNotificationResponse: (response) =>
          onAnswer(notificationAnswerFrom(actionId: response.actionId, payload: response.payload, at: _clock())),
    );
  }

  /// Linux runs a button's handler in the running app; nothing waits.
  @override
  Future<List<NotificationAnswer>> takeBackgroundAnswers() async => const [];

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
            .show(
              id: id,
              title: notificationTitle,
              body: message,
              notificationDetails: notificationDetailsFor(reminder),
              payload: notificationPayload(reminder),
            )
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

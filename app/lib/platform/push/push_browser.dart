// The browser side of web push: the permission, the push service worker
// (web/push-sw.js) and its PushManager subscription. Web builds use
// push_browser_web.dart; every other platform (and the VM tests) gets the
// stub, which says push is not supported here. Android keeps local
// reminders (0012 "Delivery").
import 'push_api.dart';

export 'push_browser_stub.dart' if (dart.library.js_interop) 'push_browser_web.dart';

/// The notification permission as the browser reports it.
enum PushPermission { prompt, granted, denied }

/// What a tap on a reminder notification asked for (web/push-sw.js), handed to the app.
class PushTap {
  const PushTap({required this.action, this.kind, this.slot, this.date});

  /// `open` (the notification itself), `add` (Add a meal) or `not-today`.
  final String action;
  final String? kind;
  final String? slot;

  /// `YYYY-MM-DD`: the day the reminder was for.
  final String? date;
}

abstract interface class PushBrowser {
  /// The browser has service workers, PushManager and notifications.
  bool get supported;

  /// Running as the installed web app (Home Screen; `display-mode: standalone`).
  bool get standalone;

  /// An iPhone or iPad browser: push works only from the Home Screen app (iOS 16.4+).
  bool get needsHomeScreen;

  PushPermission get permission;

  /// The IANA time zone of this device (`Intl.DateTimeFormat().resolvedOptions().timeZone`).
  String get timeZone;

  /// Asks for the notification permission. Call only from a tap (Safari requires a user gesture).
  Future<PushPermission> requestPermission();

  /// The current push subscription of web/push-sw.js, if any (registering the worker when needed).
  Future<PushSubscriptionInfo?> current();

  /// Subscribes with the Worker's VAPID public key (base64url).
  Future<PushSubscriptionInfo> subscribe(String vapidPublicKey);

  /// Removes this browser's push subscription. True when there was one.
  Future<bool> unsubscribe();

  /// Taps on reminder notifications: those that opened or focused the app (posted by web/push-sw.js), and the one
  /// that launched it (from the page address, read once). Taps that come before anyone listens wait for the first
  /// listener.
  Stream<PushTap> get taps;
}

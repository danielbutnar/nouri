// This device's side of the push path, in plain Dart (no Flutter, no
// Riverpod), so every rule is testable with fakes: subscribing on a tap,
// sending the settings when they change and at most once a day otherwise,
// sending each skip signal once, unsubscribing this device, and deleting
// everything on the Worker before an account or data deletion
// (docs/design/push-worker.md section 11).
import 'dart:convert';

import 'push_api.dart';
import 'push_browser.dart';
import 'push_settings.dart';

/// Where this device's push state is kept: the device store's `nouri-account.push` (the same per-device, never
/// synced, never exported store as the sign-in session; data/sync/sync_storage.dart).
abstract interface class PushStore {
  Map<String, Object?>? read();
  Future<void> write(Map<String, Object?>? value);
}

/// What [PushClient.enable] found.
enum PushEnableResult {
  /// This device now gets reminders.
  on,

  /// The person said no to notifications (or the browser had already been told no).
  denied,

  /// On an iPhone or iPad outside the Home Screen app: push needs the installed app (iOS 16.4+).
  needsInstall,

  /// The browser cannot do web push.
  unsupported,

  /// No connection to the Worker.
  offline,
  failed,
}

/// The stored state of this device.
class PushDeviceRecord {
  const PushDeviceRecord({
    required this.uid,
    required this.endpoint,
    this.fingerprint,
    this.sentOn,
    this.skipsOn,
    this.skips = const {},
    this.held = false,
  });

  /// Whose account the subscription was sent under.
  final String uid;
  final String endpoint;

  /// The settings last sent ([settingsFingerprint]) and the day they were sent (`YYYY-MM-DD`).
  final String? fingerprint;
  final String? sentOn;

  /// The day [skips] are for, and the skip slots already sent for it.
  final String? skipsOn;
  final Set<String> skips;

  /// This device took its subscription off the Worker for a hold (`pushHeld`: the emergency hold or a rise in
  /// eating-disorder flags) and puts it back when the hold ends. The person's choice ("reminders on here") stands.
  final bool held;

  PushDeviceRecord copyWith({String? fingerprint, String? sentOn, String? skipsOn, Set<String>? skips, bool? held}) =>
      PushDeviceRecord(
        uid: uid,
        endpoint: endpoint,
        fingerprint: fingerprint ?? this.fingerprint,
        sentOn: sentOn ?? this.sentOn,
        skipsOn: skipsOn ?? this.skipsOn,
        skips: skips ?? this.skips,
        held: held ?? this.held,
      );

  Map<String, Object?> toJson() => {
    'uid': uid,
    'endpoint': endpoint,
    'fingerprint': fingerprint,
    'sentOn': sentOn,
    'skipsOn': skipsOn,
    'skips': skips.toList()..sort(),
    if (held) 'held': true,
  };

  static PushDeviceRecord? fromJson(Map<String, Object?>? json) {
    if (json == null || json['uid'] is! String || json['endpoint'] is! String) return null;
    return PushDeviceRecord(
      uid: json['uid'] as String,
      endpoint: json['endpoint'] as String,
      fingerprint: json['fingerprint'] as String?,
      sentOn: json['sentOn'] as String?,
      skipsOn: json['skipsOn'] as String?,
      skips: {for (final s in (json['skips'] as List<Object?>? ?? const [])) '$s'},
      held: json['held'] == true,
    );
  }
}

/// One device's push client. Calls run one at a time, in order.
class PushClient {
  PushClient({required this.api, required this.browser, required this.store, required this.vapidPublicKey});

  final PushApi api;
  final PushBrowser browser;
  final PushStore store;
  final String vapidPublicKey;

  Future<void> _queue = Future<void>.value();

  Future<T> _serial<T>(Future<T> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  /// This device's record, when it gets reminders for [uid].
  PushDeviceRecord? deviceFor(String uid) {
    final record = PushDeviceRecord.fromJson(store.read());
    return record != null && record.uid == uid ? record : null;
  }

  /// Turns reminders on for this device: the permission (asked only here, on a tap: 0012 "Delivery"; Safari requires
  /// a user gesture), the browser's subscription, then `/push/subscribe` with [settings].
  Future<PushEnableResult> enable({
    required String uid,
    required Map<String, Object?> settings,
    required String today,
  }) => _serial(() async {
    if (browser.needsHomeScreen && !browser.standalone) return PushEnableResult.needsInstall;
    if (!browser.supported) return PushEnableResult.unsupported;
    var permission = browser.permission;
    if (permission == PushPermission.prompt) permission = await browser.requestPermission();
    if (permission != PushPermission.granted) return PushEnableResult.denied;
    final PushSubscriptionInfo subscription;
    try {
      subscription = await browser.current() ?? await browser.subscribe(vapidPublicKey);
    } on Object {
      return PushEnableResult.failed;
    }
    try {
      await api.subscribe(subscription, settings);
    } on PushException catch (e) {
      return e.kind == PushErrorKind.network ? PushEnableResult.offline : PushEnableResult.failed;
    }
    await store.write(
      PushDeviceRecord(
        uid: uid,
        endpoint: subscription.endpoint,
        fingerprint: settingsFingerprint(settings),
        sentOn: today,
      ).toJson(),
    );
    return PushEnableResult.on;
  });

  /// Turns reminders off for this device (`/push/unsubscribe {endpoint}`; the Worker deletes everything when it was the
  /// last device), then removes the browser's subscription. False when the Worker could not be reached: nothing
  /// changed, so the person can try again.
  Future<bool> disable({required String uid}) => _serial(() async {
    final record = deviceFor(uid);
    if (record != null) {
      try {
        await api.unsubscribe(record.endpoint);
      } on PushException catch (e) {
        if (e.kind != PushErrorKind.notSubscribed) return false;
      }
    }
    await _forgetDevice();
    return true;
  });

  /// Keeps the Worker in step (design section 11.3–11.4): the [settings] when they changed since last sent, or when
  /// they were last sent before [today] (so `seenAt` stays fresh: at most one call a day otherwise), and each of
  /// [skips] for [today] once. A failed call is tried again on the next refresh (offline: on reconnect or reopen).
  /// Returns false when the Worker no longer knows this device and the browser has no subscription to resend.
  ///
  /// While [held] (`pushHeld`: the emergency hold, or a rise in eating-disorder flags; 0003), this device takes its
  /// subscription off the Worker (`/push/unsubscribe {endpoint}`, exactly what turning reminders off here sends) and
  /// sends nothing else, so another device's settings cannot bring reminders back to it (review round 1: the
  /// Worker keeps one settings row per person, and the last device to refresh won). The browser's subscription and
  /// the person's choice stay; when the hold ends the subscription goes back with the current settings.
  Future<bool> refresh({
    required String uid,
    required Map<String, Object?> settings,
    required Set<String> skips,
    required String today,
    bool held = false,
  }) => _serial(() async {
    var record = deviceFor(uid);
    if (record == null) return false;
    final fingerprint = settingsFingerprint(settings);
    if (held) {
      if (record.held) return true;
      try {
        await api.unsubscribe(record.endpoint);
      } on PushException catch (e) {
        // Offline or failing: tried again on the next refresh.
        if (e.kind != PushErrorKind.notSubscribed) return true;
      }
      await store.write(record.copyWith(held: true).toJson());
      return true;
    }
    if (record.held) {
      final subscription = await _currentOrNull();
      if (subscription == null) {
        await store.write(null);
        return false;
      }
      try {
        await api.subscribe(subscription, settings);
      } on PushException {
        return true;
      }
      record = PushDeviceRecord(uid: uid, endpoint: subscription.endpoint, fingerprint: fingerprint, sentOn: today);
      await store.write(record.toJson());
    }
    if (record.fingerprint != fingerprint || record.sentOn != today) {
      try {
        await api.settings(settings);
      } on PushException catch (e) {
        if (e.kind != PushErrorKind.notSubscribed) return true;
        // The Worker forgot this person (60 days without a call, or the push service said the device was gone):
        // subscribe again when the browser still has its subscription, else this device is off.
        final subscription = await _currentOrNull();
        if (subscription == null) {
          await store.write(null);
          return false;
        }
        try {
          await api.subscribe(subscription, settings);
        } on PushException {
          return true;
        }
        record = PushDeviceRecord(uid: uid, endpoint: subscription.endpoint);
      }
      record = record.copyWith(fingerprint: fingerprint, sentOn: today);
      await store.write(record.toJson());
    }
    var sent = record.skipsOn == today ? record.skips : const <String>{};
    for (final slot in [...skips]..sort()) {
      if (sent.contains(slot)) continue;
      try {
        await api.skip(today, slot);
      } on PushException {
        break;
      }
      sent = {...sent, slot};
      record = record!.copyWith(skipsOn: today, skips: sent);
      await store.write(record.toJson());
    }
    return true;
  });

  /// Before account deletion and "Delete all my data" (design section 5, "Deletion"; F1's pre-deletion hook): deletes
  /// everything the Worker holds for the person, on every device, while the ID token still works. Throws
  /// [PushException] when the Worker cannot be reached, so the deletion stops and the person can try again. Then this
  /// browser's subscription goes too.
  Future<void> deleteEverything() => _serial(() async {
    await api.unsubscribeEverything();
    await _forgetDevice();
  });

  /// "Delete all my data" on this phone only (not syncing): only this device's own subscription leaves the Worker
  /// (`/push/unsubscribe {endpoint}`), never the person's other devices, and the browser's subscription goes, so no
  /// reminder reaches this phone either way. Best effort: false when the Worker could not be told (it drops the
  /// subscription the next time the push service calls it gone); the local delete goes ahead regardless (review
  /// round 2: it used to send `{everything: true}`, and to stop the local delete when the Worker was unreachable).
  Future<bool> forgetThisDevice({required String uid}) => _serial(() async {
    final record = deviceFor(uid);
    var told = true;
    if (record != null) {
      try {
        await api.unsubscribe(record.endpoint);
      } on PushException catch (e) {
        told = e.kind == PushErrorKind.notSubscribed;
      }
    }
    await _forgetDevice();
    return told;
  });

  /// Signed out on this device: the browser's subscription goes (the Worker can no longer be called without a
  /// sign-in; the push service answers its next send with "gone", and the Worker deletes the device, and the person
  /// when it was their last; design section 5).
  Future<void> signedOut() => _serial(_forgetDevice);

  Future<void> _forgetDevice() async {
    try {
      await browser.unsubscribe();
    } on Object {
      // Nothing more to do: the Worker drops a subscription the push service calls gone.
    }
    await store.write(null);
  }

  Future<PushSubscriptionInfo?> _currentOrNull() async {
    try {
      return await browser.current();
    } on Object {
      return null;
    }
  }
}

/// [PushStore] over a JSON text kept by [read] and [write].
class JsonPushStore implements PushStore {
  JsonPushStore({required this.readText, required this.writeText});

  final String? Function() readText;
  final Future<void> Function(String? value) writeText;

  @override
  Map<String, Object?>? read() {
    final text = readText();
    if (text == null) return null;
    try {
      final value = jsonDecode(text);
      return value is Map<String, Object?> ? value : null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> write(Map<String, Object?>? value) => writeText(value == null ? null : jsonEncode(value));
}

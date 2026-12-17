// Fakes for the web push path (platform/push): a browser with a scripted
// permission answer and subscription, and a fake push Worker behind
// package:http's MockClient that records every call and checks each body
// against the Worker's allow-lists (docs/design/push-worker.md section 7).
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nouri/platform/push/push_api.dart';
import 'package:nouri/platform/push/push_browser.dart';
import 'package:nouri/platform/push/push_client.dart';

/// A browser that can do push. [answer] is what the permission prompt says.
class FakePushBrowser implements PushBrowser {
  FakePushBrowser({
    this.supported = true,
    this.standalone = true,
    this.needsHomeScreen = false,
    this.permission = PushPermission.prompt,
    this.answer = PushPermission.granted,
  });

  @override
  bool supported;
  @override
  bool standalone;
  @override
  bool needsHomeScreen;
  @override
  PushPermission permission;
  PushPermission answer;

  int permissionRequests = 0;
  int subscribes = 0;
  int unsubscribes = 0;
  PushSubscriptionInfo? subscription;

  static const endpoint = 'https://fcm.googleapis.com/fcm/send/fake-device-1';

  @override
  String get timeZone => 'Europe/Bucharest';

  @override
  Future<PushPermission> requestPermission() async {
    permissionRequests++;
    return permission = answer;
  }

  @override
  Future<PushSubscriptionInfo?> current() async => subscription;

  @override
  Future<PushSubscriptionInfo> subscribe(String vapidPublicKey) async {
    subscribes++;
    return subscription = const PushSubscriptionInfo(
      endpoint: endpoint,
      p256dh: 'BOtF4ZAbGfxk1Rc7Al4G7m2qQ2ffD3sqpvSGPMwJFyK7k5VmTMXo0ngq1jAo2ByVK9QqYnlKCqdZlX6O0OvGJxY',
      auth: 'tBHItJI5svbpez7KI4CCXg',
    );
  }

  @override
  Future<bool> unsubscribe() async {
    unsubscribes++;
    final had = subscription != null;
    subscription = null;
    return had;
  }

  final tapController = StreamController<PushTap>.broadcast();

  @override
  Stream<PushTap> get taps => tapController.stream;
}

/// One call the app made to the Worker.
typedef PushCall = ({String path, Map<String, Object?> body, String? auth});

/// A fake Worker: answers 200 unless [status] says otherwise; [offline] throws as a dropped connection does.
class FakePushWorker {
  final List<PushCall> calls = [];
  bool offline = false;
  int Function(String path)? status;

  /// Whether the Worker holds the person (subscribe adds, unsubscribe everything / last endpoint removes).
  bool subscribed = false;

  List<PushCall> on(String path) => [
    for (final c in calls)
      if (c.path == path) c,
  ];

  late final http.Client client = MockClient((request) async {
    if (offline) throw http.ClientException('offline');
    final body = jsonDecode(request.body) as Map<String, Object?>;
    final path = request.url.path;
    calls.add((path: path, body: body, auth: request.headers['Authorization']));
    final forced = status?.call(path);
    if (forced != null) return http.Response('{"error":"forced"}', forced);
    switch (path) {
      case '/push/subscribe':
        _only(body, {'subscription', 'settings'});
        subscribed = true;
      case '/push/settings':
        _only(body, {'settings'});
        if (!subscribed) return http.Response('{"error":"not subscribed"}', 404);
      case '/push/skip':
        _only(body, {'date', 'slot'});
        if (!subscribed) return http.Response('{"error":"not subscribed"}', 404);
      case '/push/unsubscribe':
        subscribed = false;
    }
    return http.Response('{"ok":true}', 200);
  });

  static void _only(Map<String, Object?> body, Set<String> allowed) {
    for (final k in body.keys) {
      if (!allowed.contains(k)) throw StateError('$k is not allowed');
    }
  }

  /// When set, what fetching the ID token does instead of answering `id-token` (e.g. throw offline).
  Future<String> Function()? idToken;

  PushApi api() => PushApi(
    baseUrl: 'https://push.example.invalid',
    idToken: () => idToken?.call() ?? Future.value('id-token'),
    client: client,
  );
}

/// [PushStore] in memory.
class MemoryPushStore implements PushStore {
  Map<String, Object?>? value;

  @override
  Map<String, Object?>? read() => value;

  @override
  Future<void> write(Map<String, Object?>? value) async => this.value = value;
}

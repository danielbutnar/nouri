// The push Worker's four routes (docs/design/push-worker.md section 7), with
// the Firebase ID token as a bearer token. Only what the design's "Data
// held" table lists is ever sent: the browser's push subscription, the
// reminder settings (push_settings.dart), skip signals (a date and a slot),
// and unsubscribe requests. Nothing about food or health; the token is never
// logged.
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:nouri_sync/nouri_sync.dart' show AuthErrorKind, AuthException;

/// Why a call to the Worker failed.
enum PushErrorKind {
  /// No connection, or the Worker could not be reached.
  network,

  /// The Worker refused the sign-in (401).
  unauthenticated,

  /// The Worker has nothing for this person (404 on settings or skip): subscribe again.
  notSubscribed,

  /// Anything else (400, 5xx).
  failed,
}

class PushException implements Exception {
  const PushException(this.kind, [this.status]);

  final PushErrorKind kind;
  final int? status;

  @override
  String toString() => 'PushException($kind${status == null ? '' : ', $status'})';
}

/// The browser's push subscription (`PushSubscription.toJSON()`): only the endpoint and the two keys go to the Worker.
class PushSubscriptionInfo {
  const PushSubscriptionInfo({required this.endpoint, required this.p256dh, required this.auth});

  final String endpoint;
  final String p256dh;
  final String auth;

  Map<String, Object?> toJson() => {
    'endpoint': endpoint,
    'keys': {'p256dh': p256dh, 'auth': auth},
  };
}

/// The Worker's routes. [idToken] gives a fresh Firebase ID token for each call.
class PushApi {
  PushApi({
    required this.baseUrl,
    required this.idToken,
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  }) : _http = client ?? http.Client();

  final String baseUrl;
  final Future<String> Function() idToken;
  final Duration timeout;
  final http.Client _http;

  /// This browser starts receiving reminders; [settings] go with it.
  Future<void> subscribe(PushSubscriptionInfo subscription, Map<String, Object?> settings) =>
      _post('/push/subscribe', {'subscription': subscription.toJson(), 'settings': settings});

  /// The reminder settings changed (or the app opened on a new day).
  Future<void> settings(Map<String, Object?> settings) => _post('/push/settings', {'settings': settings});

  /// [slot] on [date] (`YYYY-MM-DD`): `capture`, `breakfast|lunch|dinner` or `all`.
  Future<void> skip(String date, String slot) => _post('/push/skip', {'date': date, 'slot': slot});

  /// This device stops receiving reminders. The Worker deletes everything when it was the last one.
  Future<void> unsubscribe(String endpoint) => _post('/push/unsubscribe', {'endpoint': endpoint});

  /// Everything the Worker holds for the person, on every device (before account deletion and "Delete all my data").
  Future<void> unsubscribeEverything() => _post('/push/unsubscribe', {'everything': true});

  Future<void> _post(String path, Map<String, Object?> body) async {
    // The ID token is fetched inside the mapping too: offline with an expired token, refreshing it fails with an
    // AuthException that used to escape as is, leaving "Turning on…" stuck and "Delete all my data" failing with no
    // word (review round 2).
    final String token;
    try {
      token = await idToken();
    } on AuthException catch (e) {
      throw PushException(e.kind == AuthErrorKind.network ? PushErrorKind.network : PushErrorKind.unauthenticated);
    } on StateError {
      // Not signed in, or signed out meanwhile.
      throw const PushException(PushErrorKind.unauthenticated);
    } on Object {
      throw const PushException(PushErrorKind.failed);
    }
    final http.Response response;
    try {
      response = await _http
          .post(
            Uri.parse('$baseUrl$path'),
            headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(timeout);
    } on Object {
      throw const PushException(PushErrorKind.network);
    }
    final status = response.statusCode;
    if (status >= 200 && status < 300) return;
    throw PushException(switch (status) {
      401 => PushErrorKind.unauthenticated,
      404 => PushErrorKind.notSubscribed,
      _ => PushErrorKind.failed,
    }, status);
  }

  void close() => _http.close();
}

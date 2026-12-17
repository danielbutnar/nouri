// Talks to the AI helper (server/src/index.ts). It returns the model's
// structured reading of a message, nothing else: since round 3 every reply
// is the engine's own fixed sentences (facts.dart, templateReply), so the
// app never calls the Worker's /v1/reply (finding C; that endpoint is
// unused). Every failure becomes an [AiUnavailable], and the caller
// falls back to the phone's own reader and fixed words: the helper is an
// extra, never a dependency (0005 part 1).
import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'ai_settings.dart';

class AiUnavailable implements Exception {
  const AiUnavailable(this.reason);

  /// `offline`, `family_code`, `auth_backoff` (too many wrong codes from this
  /// network; the phone reads the message itself meanwhile), `monthly_cap`,
  /// `device_daily_cap`, `refused`,
  /// `bad_output`, `upstream`, ...
  final String reason;

  @override
  String toString() => 'AiUnavailable($reason)';
}

abstract interface class AiClient {
  /// The parse JSON: `{intent, language, items, symptoms}`.
  Future<Map<String, Object?>> parse(String text, {required String localTime});
}

class HttpAiClient implements AiClient {
  HttpAiClient(this.settings, {http.Client? client, this.timeout = const Duration(seconds: 20)})
    : _http = client ?? http.Client();

  final AiSettings settings;
  final http.Client _http;
  final Duration timeout;

  @override
  Future<Map<String, Object?>> parse(String text, {required String localTime}) async {
    final body = await _post('/v1/parse', {'text': text, 'localTime': localTime});
    final parsed = body['parsed'];
    if (parsed is! Map<String, Object?>) throw const AiUnavailable('bad_output');
    return parsed;
  }

  Future<Map<String, Object?>> _post(String path, Map<String, Object?> payload) async {
    if (!settings.configured) throw const AiUnavailable('not_set_up');
    final http.Response res;
    try {
      res = await _http
          .post(
            Uri.parse('${settings.endpoint}$path'),
            headers: {
              'Authorization': 'Bearer ${settings.familyCode}',
              'X-Nouri-Device': settings.deviceId,
              'Content-Type': 'application/json',
            },
            body: jsonEncode(payload),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const AiUnavailable('offline');
    } on Exception {
      throw const AiUnavailable('offline');
    }
    Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(res.bodyBytes));
    } on FormatException {
      throw const AiUnavailable('bad_output');
    }
    if (decoded is! Map<String, Object?>) throw const AiUnavailable('bad_output');
    if (res.statusCode != 200) {
      final error = decoded['error'];
      throw AiUnavailable(error is String && error.isNotEmpty ? error : 'http_${res.statusCode}');
    }
    return decoded;
  }
}

/// The helper for the current settings. Tests replace it.
final aiClientProvider = Provider<AiClient>((ref) => HttpAiClient(ref.watch(aiSettingsProvider)));

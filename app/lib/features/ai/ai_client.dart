// Talks to the AI helper (server/src/index.ts). It returns the model's
// structured reading of a message, or a short reply worded from the
// engine's facts. Every failure becomes an [AiUnavailable], and the caller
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

/// One fact for the reply, as the helper takes it.
typedef AiFact = ({String code, String text});

abstract interface class AiClient {
  /// The parse JSON: `{intent, language, items, symptoms}`.
  Future<Map<String, Object?>> parse(String text, {required String localTime});

  /// A reply worded from [facts] in [lang]. Whether numbers are hidden is
  /// never sent (it would tell the provider an eating-screen gate is on,
  /// 0003): when they are, [facts] already have no numbers.
  Future<String> reply(String text, {required String lang, required List<AiFact> facts});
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

  @override
  Future<String> reply(String text, {required String lang, required List<AiFact> facts}) async {
    final body = await _post('/v1/reply', {
      'text': text,
      'lang': lang,
      'facts': [
        for (final f in facts) {'code': f.code, 'text': f.text},
      ],
    });
    final reply = body['reply'];
    if (reply is! String || reply.trim().isEmpty) throw const AiUnavailable('bad_output');
    return reply;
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

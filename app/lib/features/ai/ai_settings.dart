// The AI helper's settings and consent (0003 part 6, 0005 item 3). The
// helper sends the words a person types or dictates to Anthropic's Claude
// models, through Nouri's own small server (server/README.md), which holds
// the key and the spending cap. Nothing goes there until the person turns
// the helper on here, after reading what is sent and where; turning it off
// stops it at once. Without it, Nouri reads messages on the phone (a simpler
// reader) and answers with fixed words.
//
// Adults only: Anthropic's terms ask extra safeguards of products used by
// people under 18 (research/engine-hosting/05-anthropic-terms.md), so the
// helper is not offered under 18 or while the age is unknown. Typed chat
// still works for everyone, on the phone's own reader.
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/storage/records.dart';
import '../onboarding/profile_state.dart';
import 'typed_chat_state.dart';

@immutable
class AiSettings {
  const AiSettings({required this.deviceId, this.endpoint = '', this.familyCode = '', this.consentAt});

  /// A random id for this phone, so the server can cap calls per phone per
  /// day. It says nothing about the person.
  final String deviceId;

  /// The helper's address, e.g. `https://nouri-ai.example.workers.dev`.
  final String endpoint;

  /// The family's code for the helper (a secret kept on this phone).
  final String familyCode;

  /// When the person agreed to send their messages to the AI helper; null
  /// means off.
  final DateTime? consentAt;

  bool get consented => consentAt != null;

  /// Set up: an https address (or a local one for testing) and a code of
  /// at least [minFamilyCodeChars] characters, the shortest the helper's
  /// server accepts (server/src/index.ts, MIN_CODE_CHARS). This is checked on
  /// the phone only: a mistyped code still looks set up here.
  bool get configured => validEndpoint(endpoint) && familyCode.trim().length >= minFamilyCodeChars;

  /// The shortest family code the server accepts.
  static const minFamilyCodeChars = 32;

  AiSettings copyWith({String? endpoint, String? familyCode, DateTime? Function()? consentAt}) => AiSettings(
    deviceId: deviceId,
    endpoint: endpoint ?? this.endpoint,
    familyCode: familyCode ?? this.familyCode,
    consentAt: consentAt == null ? this.consentAt : consentAt(),
  );

  static bool validEndpoint(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || uri.host.isEmpty) return false;
    return uri.scheme == 'https' || (uri.scheme == 'http' && (uri.host == 'localhost' || uri.host == '127.0.0.1'));
  }
}

/// AI helper, version 1: `{"deviceId": "...", "endpoint": "...",
/// "familyCode": "...", "consentAt": "2026-12-16T20:00:00.000"?}`.
final aiSettingsRecord = RecordType<AiSettings>(
  key: 'aiHelper',
  version: 1,
  encode: (s) => {
    'deviceId': s.deviceId,
    'endpoint': s.endpoint,
    'familyCode': s.familyCode,
    if (s.consentAt case final at?) 'consentAt': at.toIso8601String(),
  },
  decode: (data) => AiSettings(
    deviceId: data['deviceId'] as String,
    endpoint: data['endpoint'] as String,
    familyCode: data['familyCode'] as String,
    consentAt: switch (data['consentAt']) {
      final String at => DateTime.parse(at),
      _ => null,
    },
  ),
);

final aiSettingsProvider = NotifierProvider<AiSettingsController, AiSettings>(AiSettingsController.new);

class AiSettingsController extends Notifier<AiSettings> with PersistedNotifier<AiSettings> {
  @override
  RecordType<AiSettings> get record => aiSettingsRecord;

  @override
  AiSettings build() => loadStored() ?? AiSettings(deviceId: newDeviceId());

  void connect({required String endpoint, required String familyCode}) =>
      state = state.copyWith(endpoint: endpoint.trim().replaceFirst(RegExp(r'/+$'), ''), familyCode: familyCode.trim());

  /// The person agreed, on the AI helper page, to send their messages.
  void consent() => state = state.copyWith(consentAt: () => ref.read(clockProvider)());

  /// Off at once: nothing more is sent, and the helper's words and readings
  /// leave today's chat on this phone (review finding 8).
  void withdraw() {
    state = state.copyWith(consentAt: () => null);
    ref.read(typedChatProvider.notifier).forgetHelperTurns();
  }
}

/// 32 random hex characters.
String newDeviceId() {
  final random = Random.secure();
  return [for (var i = 0; i < 16; i++) random.nextInt(256).toRadixString(16).padLeft(2, '0')].join();
}

/// Whether the helper may be offered to this person: adults only, with a
/// known age (see the file comment).
final aiOfferedProvider = Provider<bool>((ref) {
  final age = ref.watch(gatesProvider).age;
  return age != null && age >= 18;
});

/// Whether free text, which can hold health information (symptoms,
/// medicines, feelings: GDPR Art. 9 special-category data), may go to
/// Anthropic at all. Off until 0005 records the answer on Anthropic's data
/// processing terms for health data; Anthropic's terms list no special
/// categories (review finding 11). While it is off, the helper is never
/// used, whatever the person set up, and the phone's own reader answers.
const aiHealthDataCleared = false;

/// [aiHealthDataCleared], as a provider so tests can turn it on.
final aiHealthDataClearedProvider = Provider<bool>((ref) => aiHealthDataCleared);

/// Whether messages may go to the AI helper now: health data cleared,
/// offered, set up and consented. Every send checks this again.
final aiActiveProvider = Provider<bool>((ref) {
  final settings = ref.watch(aiSettingsProvider);
  return ref.watch(aiHealthDataClearedProvider) &&
      ref.watch(aiOfferedProvider) &&
      settings.configured &&
      settings.consented;
});

/// Whether the person's age is known (to say why the helper is not shown).
final aiAgeKnownProvider = Provider<bool>((ref) => ref.watch(gatesProvider).age != null);

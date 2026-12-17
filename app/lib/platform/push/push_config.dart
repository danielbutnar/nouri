// Which push Worker this build talks to (docs/design/push-worker.md section
// 11.2): `--dart-define=NOURI_PUSH_URL=https://…` and
// `--dart-define=NOURI_VAPID_PUBLIC_KEY=…`, both public values. Unset (the
// default) means no push: the Reminders screen offers nothing new and the
// live site is unchanged. Push also needs sign-in (the Worker takes the
// Firebase ID token), so a build without `NOURI_FIREBASE` never offers it.
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PushConfig {
  const PushConfig({required this.url, required this.vapidPublicKey});

  /// No push Worker in this build.
  const PushConfig.off() : url = '', vapidPublicKey = '';

  /// From the build's `--dart-define`s.
  factory PushConfig.fromEnvironment() => PushConfig.parse(
    url: const String.fromEnvironment('NOURI_PUSH_URL'),
    vapidPublicKey: const String.fromEnvironment('NOURI_VAPID_PUBLIC_KEY'),
  );

  /// The testable half of [PushConfig.fromEnvironment]: both values or nothing. A URL that is not http(s), or a key
  /// that is not base64url, turns push off rather than failing later on a phone.
  factory PushConfig.parse({required String url, required String vapidPublicKey}) {
    final u = url.trim();
    final key = vapidPublicKey.trim();
    if (u.isEmpty || key.isEmpty) return const PushConfig.off();
    final parsed = Uri.tryParse(u);
    if (parsed == null || !(parsed.isScheme('https') || parsed.isScheme('http')) || parsed.host.isEmpty) {
      return const PushConfig.off();
    }
    if (!RegExp(r'^[A-Za-z0-9_-]{80,100}$').hasMatch(key)) return const PushConfig.off();
    return PushConfig(url: u.endsWith('/') ? u.substring(0, u.length - 1) : u, vapidPublicKey: key);
  }

  /// The Worker's base URL, without a trailing slash (routes are `/push/…`).
  final String url;

  /// The VAPID public key (base64url, an uncompressed P-256 point: 87 characters).
  final String vapidPublicKey;

  bool get enabled => url.isNotEmpty && vapidPublicKey.isNotEmpty;
}

/// The build's push config. Tests override it.
final pushConfigProvider = Provider<PushConfig>((ref) => PushConfig.fromEnvironment());

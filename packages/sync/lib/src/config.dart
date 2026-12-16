/// Where Nouri's accounts and sync talk to (phase 5 spec, "Config").
///
/// The build chooses with `--dart-define=NOURI_FIREBASE=off|emulator|live`. The default is [FirebaseMode.off]: no
/// account, no network, exactly today's local-only app. All values here are public identifiers, never secrets: a
/// Firebase web API key only names the project; the security rules are what protect the data.
library;

enum FirebaseMode { off, emulator, live }

class FirebaseConfig {
  /// The Local Emulator Suite project. `demo-` projects never reach a real Google server.
  static const String emulatorProject = 'demo-nouri';
  static const String emulatorApiKey = 'demo-key';
  static const String defaultEmulatorHost = '127.0.0.1';
  static const int defaultAuthPort = 9099;
  static const int defaultFirestorePort = 8080;

  final FirebaseMode mode;
  final String projectId;
  final String apiKey;

  /// OAuth client id for Google sign-in in a live build (null in the emulator, which takes a fake id token).
  final String? googleClientId;

  final String emulatorHost;
  final int authPort;
  final int firestorePort;

  const FirebaseConfig._({
    required this.mode,
    required this.projectId,
    required this.apiKey,
    this.googleClientId,
    this.emulatorHost = defaultEmulatorHost,
    this.authPort = defaultAuthPort,
    this.firestorePort = defaultFirestorePort,
  });

  /// Local-only: [enabled] is false and nothing may be sent anywhere.
  const FirebaseConfig.off() : this._(mode: FirebaseMode.off, projectId: '', apiKey: '');

  /// The emulators for project `demo-nouri`. [host] may be a name or an IP (a phone on the same network reaches the
  /// laptop's emulators by its LAN address); the ports default to firebase/firebase.json.
  const FirebaseConfig.emulator({
    String host = defaultEmulatorHost,
    int authPort = defaultAuthPort,
    int firestorePort = defaultFirestorePort,
  }) : this._(
         mode: FirebaseMode.emulator,
         projectId: emulatorProject,
         apiKey: emulatorApiKey,
         emulatorHost: host,
         authPort: authPort,
         firestorePort: firestorePort,
       );

  /// A real Firebase project.
  const FirebaseConfig.live({required String projectId, required String apiKey, String? googleClientId})
    : this._(mode: FirebaseMode.live, projectId: projectId, apiKey: apiKey, googleClientId: googleClientId);

  /// Builds the config from the `--dart-define` values. Unknown modes and a `live` build without a project or key
  /// fall back to [FirebaseConfig.off], so a mistyped define can never send data somewhere unexpected.
  factory FirebaseConfig.fromEnvironment() => FirebaseConfig.parse(
    mode: const String.fromEnvironment('NOURI_FIREBASE'),
    emulatorHost: const String.fromEnvironment('NOURI_EMULATOR_HOST'),
    projectId: const String.fromEnvironment('NOURI_FIREBASE_PROJECT'),
    apiKey: const String.fromEnvironment('NOURI_FIREBASE_API_KEY'),
    googleClientId: const String.fromEnvironment('NOURI_GOOGLE_CLIENT_ID'),
  );

  /// The testable half of [FirebaseConfig.fromEnvironment]. Empty strings mean "not given".
  factory FirebaseConfig.parse({
    String mode = '',
    String emulatorHost = '',
    String projectId = '',
    String apiKey = '',
    String googleClientId = '',
  }) {
    switch (mode.trim().toLowerCase()) {
      case 'emulator':
        final host = emulatorHost.trim();
        return FirebaseConfig.emulator(host: host.isEmpty ? defaultEmulatorHost : host);
      case 'live':
        if (projectId.trim().isEmpty || apiKey.trim().isEmpty) return const FirebaseConfig.off();
        final client = googleClientId.trim();
        return FirebaseConfig.live(
          projectId: projectId.trim(),
          apiKey: apiKey.trim(),
          googleClientId: client.isEmpty ? null : client,
        );
      default:
        return const FirebaseConfig.off();
    }
  }

  bool get enabled => mode != FirebaseMode.off;
  bool get isEmulator => mode == FirebaseMode.emulator;

  void _requireEnabled() {
    if (!enabled) throw StateError('Firebase is off in this build (NOURI_FIREBASE unset); nothing may be sent.');
  }

  String get _authOrigin => isEmulator ? 'http://${_hostForUri(emulatorHost)}:$authPort/' : 'https://';

  /// `accounts:<method>` on the Identity Toolkit API, e.g. `signUp`, `signInWithPassword`, `lookup`.
  Uri identityToolkit(String method) {
    _requireEnabled();
    return Uri.parse('${_authOrigin}identitytoolkit.googleapis.com/v1/accounts:$method?key=$apiKey');
  }

  /// The Secure Token API that swaps a refresh token for a fresh id token.
  Uri get secureToken {
    _requireEnabled();
    return Uri.parse('${_authOrigin}securetoken.googleapis.com/v1/token?key=$apiKey');
  }

  /// `projects/{p}/databases/(default)/documents`: the prefix of every document name.
  String get documentsRoot => 'projects/$projectId/databases/(default)/documents';

  /// The Firestore REST base URL up to and including `/v1/`.
  String get firestoreBase {
    _requireEnabled();
    return isEmulator
        ? 'http://${_hostForUri(emulatorHost)}:$firestorePort/v1/'
        : 'https://firestore.googleapis.com/v1/';
  }

  /// Emulator-only admin endpoints (`/emulator/v1/projects/{p}/...`), used by tests to reset state.
  Uri emulatorAdmin(String service, String path) {
    if (!isEmulator) throw StateError('Emulator admin endpoints exist only in the emulator build.');
    final port = service == 'auth' ? authPort : firestorePort;
    return Uri.parse('http://${_hostForUri(emulatorHost)}:$port/emulator/v1/projects/$projectId/$path');
  }

  static String _hostForUri(String host) => host.contains(':') && !host.startsWith('[') ? '[$host]' : host;

  @override
  String toString() => switch (mode) {
    FirebaseMode.off => 'FirebaseConfig.off',
    FirebaseMode.emulator => 'FirebaseConfig.emulator($emulatorHost, auth $authPort, firestore $firestorePort)',
    FirebaseMode.live => 'FirebaseConfig.live($projectId)',
  };
}

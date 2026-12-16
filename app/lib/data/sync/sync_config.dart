// Which backend this build talks to (phase 5 spec, "Config"):
// `--dart-define=NOURI_FIREBASE=off|emulator|live`. Unset (the default) is
// today's local-only app: no account, no network, nothing sent anywhere.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nouri_sync/nouri_sync.dart';

/// The build's Firebase config. Tests override it.
final firebaseConfigProvider = Provider<FirebaseConfig>((ref) => FirebaseConfig.fromEnvironment());

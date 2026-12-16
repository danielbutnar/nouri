// Getting a Google id token for Firebase Auth (0009: Google sign-in from
// day one). Behind [GoogleSignIn] so each build does it its own way:
// - emulator: a test account chooser, clearly labelled, that hands the Auth
//   emulator an unsigned token (AuthClient.fakeGoogleIdToken). No Google
//   server is involved; a real project rejects such a token.
// - live, web: Google Identity Services (google/gis_web.dart). Not verified:
//   it needs Daniel's OAuth client id and Firebase project.
// - live elsewhere: not available yet.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../data/sync/sync_config.dart';
import '../../design/design.dart';
import '../chat_me/widgets/sheets.dart';
import '../onboarding/widgets/setup_page.dart';
import 'google/gis.dart' as gis;

/// Google sign-in cannot work here; [message] says why, for the person.
class GoogleSignInUnavailable implements Exception {
  const GoogleSignInUnavailable(this.message);

  final String message;

  @override
  String toString() => 'GoogleSignInUnavailable($message)';
}

abstract interface class GoogleSignIn {
  /// A Google id token, or null when the person closed the chooser. Throws [GoogleSignInUnavailable].
  Future<String?> idToken(BuildContext context);
}

/// The emulator build's stand-in for Google's account chooser.
class EmulatorGoogleSignIn implements GoogleSignIn {
  const EmulatorGoogleSignIn();

  @override
  Future<String?> idToken(BuildContext context) async {
    final email = await showNouriSheet<String>(context, const EmulatorAccountSheet());
    if (email == null || email.trim().isEmpty) return null;
    return AuthClient.fakeGoogleIdToken(email: email.trim().toLowerCase());
  }
}

/// Google Identity Services in the browser (live builds).
class GisGoogleSignIn implements GoogleSignIn {
  const GisGoogleSignIn(this.clientId);

  final String clientId;

  @override
  Future<String?> idToken(BuildContext context) => gis.requestGoogleIdToken(clientId);
}

/// The build's Google sign-in; null when the build has none (local-only, or a live build without
/// `NOURI_GOOGLE_CLIENT_ID`).
final googleSignInProvider = Provider<GoogleSignIn?>((ref) {
  final config = ref.watch(firebaseConfigProvider);
  return switch (config.mode) {
    FirebaseMode.off => null,
    FirebaseMode.emulator => const EmulatorGoogleSignIn(),
    FirebaseMode.live => config.googleClientId == null ? null : GisGoogleSignIn(config.googleClientId!),
  };
});

/// The test accounts the chooser offers.
const emulatorTestAccounts = ['ana.test@example.com', 'mihai.test@example.com'];

/// "Choose a test Google account": emulator builds only.
class EmulatorAccountSheet extends StatefulWidget {
  const EmulatorAccountSheet({super.key});

  @override
  State<EmulatorAccountSheet> createState() => _EmulatorAccountSheetState();
}

class _EmulatorAccountSheetState extends State<EmulatorAccountSheet> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return SheetScroll(
      child: NouriSheet(
        title: 'Choose a test Google account',
        subtitle: 'Emulator build only',
        children: [
          const NouriNote(
            text:
                'This is a test build. No real Google account is used: Nouri makes a test account in the Firebase '
                'emulator on this computer. The real app shows Google\'s own sign-in here.',
          ),
          for (final email in emulatorTestAccounts)
            NouriButton(
              label: email,
              variant: NouriButtonVariant.secondary,
              expand: true,
              onPressed: () => navigator.pop(email),
            ),
          SetupField(
            label: 'Another test email',
            controller: _email,
            hint: 'name@example.com',
            keyboardType: TextInputType.emailAddress,
            onSubmitted: (value) => navigator.pop(value),
          ),
          NouriButton(
            label: 'Continue with this email',
            variant: NouriButtonVariant.secondary,
            expand: true,
            onPressed: () => navigator.pop(_email.text),
          ),
        ],
      ),
    );
  }
}

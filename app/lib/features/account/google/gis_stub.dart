import '../google_sign_in.dart';

/// Outside the browser there is no Google sign-in yet (FlutterFire's google_sign_in has no Linux or Windows build;
/// phase 5 spec, "Why REST"). Native builds get a platform flow later.
Future<String?> requestGoogleIdToken(String clientId) async =>
    throw const GoogleSignInUnavailable('Google sign-in works in the web app for now.');

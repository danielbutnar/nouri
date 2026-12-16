// Google Identity Services in the browser
// (https://developers.google.com/identity/gsi/web): loads
// accounts.google.com/gsi/client once, then asks for a Google id token with
// the One Tap / FedCM prompt. The token goes to Firebase Auth
// (signInWithIdp), never anywhere else.
//
// NOT VERIFIED: this needs a real OAuth client id and a real Firebase
// project, which do not exist yet (phase 5 Budget). The emulator build uses
// the test account chooser instead.
import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../google_sign_in.dart';

@JS('google.accounts.id.initialize')
external void _initialize(_IdConfig config);

@JS('google.accounts.id.prompt')
external void _prompt(JSFunction listener);

@JS('google.accounts.id.cancel')
external void _cancel();

extension type _IdConfig._(JSObject _) implements JSObject {
  external factory _IdConfig({
    // ignore: non_constant_identifier_names
    String client_id,
    JSFunction callback,
    // ignore: non_constant_identifier_names
    bool auto_select,
    // ignore: non_constant_identifier_names
    bool cancel_on_tap_outside,
    // ignore: non_constant_identifier_names
    bool use_fedcm_for_prompt,
  });
}

extension type _Credential._(JSObject _) implements JSObject {
  external String? get credential;
}

extension type _Moment._(JSObject _) implements JSObject {
  external bool isNotDisplayed();
  external bool isSkippedMoment();
  external bool isDismissedMoment();
  external String? getDismissedReason();
}

Future<void>? _loading;

Future<void> _load() => _loading ??= () {
  final done = Completer<void>();
  final script = web.HTMLScriptElement()
    ..src = 'https://accounts.google.com/gsi/client'
    ..async = true;
  script.onload = ((web.Event _) => done.complete()).toJS;
  script.onerror = ((web.Event _) {
    _loading = null;
    done.completeError(const GoogleSignInUnavailable("Couldn't reach Google. Check the connection and try again."));
  }).toJS;
  web.document.head!.append(script);
  return done.future;
}();

/// A Google id token for [clientId], or null when the person closed the prompt.
Future<String?> requestGoogleIdToken(String clientId) async {
  await _load();
  final result = Completer<String?>();
  _initialize(
    _IdConfig(
      client_id: clientId,
      callback: ((_Credential response) {
        if (!result.isCompleted) result.complete(response.credential);
      }).toJS,
      auto_select: false,
      cancel_on_tap_outside: true,
      use_fedcm_for_prompt: true,
    ),
  );
  _prompt(
    ((_Moment moment) {
      if (result.isCompleted) return;
      final dismissed = moment.isDismissedMoment() && moment.getDismissedReason() != 'credential_returned';
      if (moment.isNotDisplayed() || moment.isSkippedMoment() || dismissed) {
        result.complete(null);
      }
    }).toJS,
  );
  return result.future.timeout(
    const Duration(minutes: 3),
    onTimeout: () {
      _cancel();
      return null;
    },
  );
}

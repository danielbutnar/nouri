// Google Identity Services: a Google id token in the browser. The web build
// loads Google's script only when the person taps "Sign in with Google" in a
// live build; other platforms have no implementation yet.
export 'gis_stub.dart' if (dart.library.js_interop) 'gis_web.dart';

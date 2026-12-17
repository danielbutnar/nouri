/// Whether this build can open a file chooser.
const canPickFiles = false;

/// No file chooser outside the browser yet: always null. The screen says
/// "not available on this platform yet" instead of offering the button.
Future<({String name, String text})?> pickTextFile({String accept = '.json'}) async => null;

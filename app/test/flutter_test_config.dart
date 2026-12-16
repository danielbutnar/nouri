import 'dart:async';

import 'support/fonts.dart';

/// Runs before every test file: loads the bundled fonts so text in widget
/// and golden tests renders with Newsreader and Instrument Sans.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await loadAppFonts();
  await testMain();
}

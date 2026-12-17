import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/catalog.dart';

import 'support/fonts.dart';

/// Runs before every test file: loads the bundled fonts so text in widget
/// and golden tests renders with Newsreader and Instrument Sans, and reads
/// the real data files once (the family build's recipes, food table and
/// shopping classes), so every app a test opens has them at once, as the
/// real app has them after its loading screen.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await loadAppFonts();
  TestWidgetsFlutterBinding.ensureInitialized();
  await publicDataFor(rootBundle);
  await testMain();
}

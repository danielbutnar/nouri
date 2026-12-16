import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nouri/design/typography.dart';

/// Registers the app's bundled fonts with the test engine.
Future<void> loadAppFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final serif = FontLoader(NouriFonts.serif)
    ..addFont(rootBundle.load('assets/fonts/Newsreader-Variable.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Newsreader-Italic-Variable.ttf'));
  final sans = FontLoader(NouriFonts.sans)..addFont(rootBundle.load('assets/fonts/InstrumentSans-Variable.ttf'));
  await Future.wait([serif.load(), sans.load()]);
}

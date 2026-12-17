// Goldens at 390 x 844 for the Today and logging states the shared golden
// test does not reach: a logged lunch with its ranges open, paused prompts,
// a snack added, and each quick-add mode of the Add sheet.
//   flutter test --update-goldens test/features/today_log/today_log_golden_test.dart
@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';

import '../../support/pump.dart';

/// Taps texts (or semantics labels starting with `@`) in order.
Future<void> tapAll(WidgetTester tester, List<String> taps) async {
  for (final t in taps) {
    await tester.tap(t.startsWith('@') ? find.bySemanticsLabel(t.substring(1)).first : find.text(t).first);
    await tester.pumpAndSettle();
  }
  await precacheImages(tester);
  // Let toasts run out so the picture shows the screen itself.
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

/// The mockup's lunch photo and snack times: a log is stamped with the
/// clock and goes on the clock's slot (audit pre-pass FSD-4, BC-3).
final _clockAt = {
  'today_lunch_logged': DateTime(2026, 12, 16, 13, 20),
  'today_snack_added': DateTime(2026, 12, 16, 13, 40),
};

void main() {
  final states = <String, (String, List<String>)>{
    'today_lunch_logged': ('/log/portion', ['Confirm: large bowl', 'Back to Today', 'Ciorbă de burtă']),
    'today_breakfast_open': ('/today', ['Ovăz cu iaurt și fructe']),
    'today_paused': ('/today', ['Not today']),
    'today_snack_added': ('/today/add', ['Iaurt cu miere']),
    'add_say': ('/today/add', ['Say it']),
    'add_barcode': ('/today/add', ['Barcode']),
    'add_type': ('/today/add', ['Type it']),
    'guess_own_pick': ('/log/guess', ['Ciorbă de perișoare', 'Extra smântână']),
    'portion_small': ('/log/portion', ['Small bowl']),
  };
  for (final MapEntry(key: name, value: (location, taps)) in states.entries) {
    testWidgets(name, (tester) async {
      await pumpRoute(tester, location, now: _clockAt[name]);
      await tapAll(tester, taps);
      await expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/$name.png'));
    });
  }
}

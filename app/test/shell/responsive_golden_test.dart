// Goldens of the main screens at a phone (390 x 844), a tablet (768 x 1024)
// and a desktop window (1440 x 900).
//   flutter test --update-goldens test/shell/responsive_golden_test.dart
@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';

import '../support/pump.dart';

void main() {
  const sizes = {'390x844': Size(390, 844), '768x1024': Size(768, 1024), '1440x900': Size(1440, 900)};
  const screens = {'today': '/today', 'plan': '/plan', 'me': '/me', 'recipe': '/recipe/fasole', 'add': '/today/add'};
  for (final MapEntry(key: label, value: size) in sizes.entries) {
    for (final MapEntry(key: name, value: route) in screens.entries) {
      testWidgets('$name at $label', (tester) async {
        await pumpRoute(tester, route, size: size);
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        await expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/${name}_$label.png'));
      });
    }
  }
}

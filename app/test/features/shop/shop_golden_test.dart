// Goldens of the shopping list: the state mockup A's board shows (Roșii and
// Pâine de casă in the basket, Lidl), plus states the board does not.
// Compare with docs/design/v2/A/reference/boards-3.png (right-hand phone).
// Regenerate: flutter test --update-goldens test/features/shop
@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import 'shop_tester.dart';

Future<void> _golden(WidgetTester tester, String name) =>
    expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/$name.png'));

/// Opens the list with the board's two lines ticked, scrolled back to the top.
Future<void> _board(WidgetTester tester) async {
  await pumpRoute(tester, Routes.shop);
  await tapOn(tester, tickBox('Roșii'));
  await tapOn(tester, tickBox('Pâine de casă'));
  await jumpListTo(tester, 0);
  await precacheImages(tester);
}

Future<void> _jump(WidgetTester tester, double offset) async {
  await jumpListTo(tester, offset);
  await precacheImages(tester);
}

void main() {
  testWidgets('shop board', (tester) async {
    await _board(tester);
    await _golden(tester, 'shop');
  });

  testWidgets('shop, dairy and pantry', (tester) async {
    await _board(tester);
    await _jump(tester, 560);
    await _golden(tester, 'shop_dairy');
  });

  testWidgets('shop, meat and covered at home', (tester) async {
    await _board(tester);
    await _jump(tester, double.infinity);
    await _golden(tester, 'shop_end');
  });

  testWidgets('shop, check at home open', (tester) async {
    await _board(tester);
    await tapOn(tester, find.textContaining('Check at home ('));
    await precacheImages(tester);
    await _golden(tester, 'shop_check_at_home');
  });

  testWidgets('shop at Kaufland, milk ran out', (tester) async {
    await _board(tester);
    await tapOn(tester, find.text('Kaufland'));
    await tapOn(tester, find.textContaining('Check at home ('));
    await tapOn(
      tester,
      find.descendant(
        of: find.ancestor(of: find.text('Lapte 1,5%'), matching: find.byType(Row)).first,
        matching: find.text('Need it'),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    await _jump(tester, 1000);
    await _golden(tester, 'shop_ran_out');
  });
}

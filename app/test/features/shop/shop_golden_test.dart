// Goldens of the shopping list: the state mockup A's board shows (Roșii and
// Pâine de casă in the basket, Lidl), plus states the board does not.
// Compare with docs/design/v2/A/reference/boards-3.png (right-hand phone).
// Regenerate: flutter test --update-goldens test/features/shop
@Tags(['golden'])
library;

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
  await scrollToTop(tester);
  await precacheImages(tester);
}

Future<void> _scrollTo(WidgetTester tester, String text, double dy) async {
  await reveal(tester, find.text(text));
  await tester.drag(find.text(text), Offset(0, dy));
  await tester.pumpAndSettle();
  await precacheImages(tester);
}

void main() {
  testWidgets('shop board', (tester) async {
    await _board(tester);
    await _golden(tester, 'shop');
  });

  testWidgets('shop, dairy and pantry', (tester) async {
    await _board(tester);
    await _scrollTo(tester, 'Dairy and eggs', -150);
    await _golden(tester, 'shop_dairy');
  });

  testWidgets('shop, meat and covered at home', (tester) async {
    await _board(tester);
    await tester.fling(find.text('Shopping'), const Offset(0, -3000), 5000);
    await tester.pumpAndSettle();
    await precacheImages(tester);
    await _golden(tester, 'shop_end');
  });

  testWidgets('shop at Kaufland, milk ran out', (tester) async {
    await _board(tester);
    await tapOn(tester, find.text('Kaufland'));
    await tapOn(tester, find.bySemanticsLabel('Ran out: Lapte 1,5%'));
    await tester.pump(const Duration(seconds: 3));
    await _scrollTo(tester, 'Pantry', -150);
    await _golden(tester, 'shop_ran_out');
  });
}

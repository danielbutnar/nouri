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

Future<void> _golden(WidgetTester tester, String name) =>
    expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/$name.png'));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Opens the list with the board's two lines ticked, scrolled back to the top.
Future<void> _board(WidgetTester tester) async {
  await pumpRoute(tester, Routes.shop);
  await _tap(tester, find.bySemanticsLabel('In the basket: Roșii'));
  await _tap(tester, find.bySemanticsLabel('In the basket: Pâine de casă'));
  await tester.drag(find.text('Shopping'), const Offset(0, 2000));
  await tester.pumpAndSettle();
  await precacheImages(tester);
}

Future<void> _scrollTo(WidgetTester tester, String text, double dy) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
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
    await tester.drag(find.text('Shopping'), const Offset(0, -4000));
    await tester.pumpAndSettle();
    await precacheImages(tester);
    await _golden(tester, 'shop_end');
  });

  testWidgets('shop at Kaufland, milk ran out', (tester) async {
    await _board(tester);
    await _tap(tester, find.text('Kaufland'));
    await _tap(tester, find.bySemanticsLabel('Ran out: Lapte 1,5%'));
    await tester.pump(const Duration(seconds: 3));
    await _scrollTo(tester, 'Pantry', -150);
    await _golden(tester, 'shop_ran_out');
  });
}

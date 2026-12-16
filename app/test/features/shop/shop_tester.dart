// Helpers shared by the shop tests.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The shopping list's scroll view.
final _list = find.byType(Scrollable).first;

/// Scrolls the list until [finder] is built and on screen.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 120, scrollable: _list);
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

/// Scrolls [finder] into view and taps it.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await reveal(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Scrolls the list back to the top.
Future<void> scrollToTop(WidgetTester tester) async {
  await tester.fling(_list, const Offset(0, 3000), 5000);
  await tester.pumpAndSettle();
}

/// The text of the "In the basket" button for a line.
Finder tickBox(String name) => find.bySemanticsLabel('In the basket: $name');

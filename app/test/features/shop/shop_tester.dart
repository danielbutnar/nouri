// Helpers shared by the shop tests.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The shopping list's scroll view.
final _list = find.byType(ListView);

/// Brings [finder] on screen: scrolls the list from the top down until it
/// is built, then, if it is not on screen, to the middle of the list.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) await scrollToTop(tester);
  for (var i = 0; i < 20 && finder.evaluate().isEmpty; i++) {
    await tester.drag(_list, const Offset(0, -200));
    await tester.pumpAndSettle();
  }
  if (finder.hitTestable().evaluate().isEmpty) {
    await tester.runAsync(() => Scrollable.ensureVisible(tester.element(finder.first), alignment: 0.5));
    await tester.pumpAndSettle();
  }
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

/// The "In the basket" button of a line.
Finder tickBox(String name) => find.bySemanticsLabel('In the basket: $name');

/// Jumps the list to [offset] px from the top (clamped to its end), so
/// goldens show the same rows every run. The list builds lazily, so its end
/// is only known once the rows near it are built: jump until it holds.
Future<void> jumpListTo(WidgetTester tester, double offset) async {
  final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
  double target() => offset.clamp(0, position.maxScrollExtent);
  do {
    position.jumpTo(target());
    await tester.pumpAndSettle();
  } while (position.pixels != target());
}

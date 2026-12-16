import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/design/design.dart';

import '../support/pump.dart';

void main() {
  testWidgets('tabs switch screens and mark the current tab', (tester) async {
    await pumpRoute(tester, '/today');
    expect(find.text('Today'), findsWidgets);

    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(find.text('Your plan'), findsOneWidget);

    await tester.tap(find.text('Shop'));
    await tester.pumpAndSettle();
    expect(find.text('Shopping'), findsOneWidget);

    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();
    expect(find.text('Settings and data'.toUpperCase()), findsOneWidget);
  });

  testWidgets('the raised Add button opens the Add sheet over the tab, and Close dismisses it', (tester) async {
    await pumpRoute(tester, '/plan');
    await tester.tap(find.bySemanticsLabel('Add a meal'));
    await tester.pumpAndSettle();
    expect(find.text('Add a meal'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Add a meal'), findsNothing);
    expect(find.text('Your plan'), findsOneWidget);
  });

  testWidgets('the Add button is tappable where it rises above the bar', (tester) async {
    await pumpRoute(tester, '/today');
    final button = tester.getRect(find.bySemanticsLabel('Add a meal'));
    final barTop = tester.getRect(find.byType(NouriTabBar)).top + NouriTabBar.overhang;
    expect(button.top, lessThan(barTop));
    await tester.tapAt(Offset(button.center.dx, button.top + 4));
    await tester.pumpAndSettle();
    expect(find.text('Add a meal'), findsOneWidget);
  });

  // Text contrast is checked on the token pairs (design/contrast_test.dart):
  // Flutter's textContrastGuideline samples thin 12-13 px glyphs and reports
  // their anti-aliased edges, not the text colour.
  testWidgets('the shell meets the 44 px tap target and label guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpRoute(tester, '/today');
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('a toast shows, then disappears after its time', (tester) async {
    await pumpRoute(tester, '/today');
    await tester.tap(find.text('Not today'));
    await tester.pump();
    expect(find.byType(NouriToast), findsOneWidget);
    expect(tester.widget<NouriToast>(find.byType(NouriToast)).failed, isFalse, reason: 'a done thing has its tick');

    await tester.pump(NouriDurations.toast);
    await tester.pump();
    expect(find.byType(NouriToast), findsNothing);
  });

  testWidgets('a later navigation clears the toast', (tester) async {
    await pumpRoute(tester, '/today');
    final container = ProviderScope.containerOf(tester.element(find.byType(NouriTabBar)));
    container.read(toastProvider.notifier).show('Added: Un măr');
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(NouriToast), findsOneWidget);

    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(find.byType(NouriToast), findsNothing);
  });
}

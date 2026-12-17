// The screen title is a heading for screen readers, and the control beside
// it stays a separate button (audit pre-pass A11Y-7: with the control inside
// the header node, the web exposed a plain group and Today, Plan and Cook
// had no heading).
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/design/design.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump.dart';

void main() {
  for (final placement in HeaderTrailing.values) {
    testWidgets('$placement: one heading with the eyebrow and title, the control outside it', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScreenHeader(
              eyebrow: 'Wednesday 16 December',
              title: 'Today',
              trailingPlacement: placement,
              trailing: NouriTap(onTap: () {}, child: const Text('Not today')),
            ),
          ),
        ),
      );
      final headers = find.semantics.byPredicate((node) => node.getSemanticsData().flagsCollection.isHeader);
      expect(headers.evaluate(), hasLength(1));
      // On the web a header node with child nodes is drawn as a <header>
      // group, not a heading: the heading must be a leaf.
      expect(headers.evaluate().single.childrenCount, 0);
      final header = headers.evaluate().single.getSemanticsData();
      expect(header.label, contains('WEDNESDAY 16 DECEMBER'));
      expect(header.label, contains('Today'));
      expect(header.label, isNot(contains('Not today')));
      expect(header.flagsCollection.isButton, isFalse);
      expect(find.semantics.byLabel('Not today').evaluate(), hasLength(1));
      handle.dispose();
    });
  }

  for (final (route, title) in [('/today', 'Today'), ('/plan', 'Your plan'), ('/shop', 'Shopping'), ('/me', 'Me')]) {
    testWidgets('$route has its title as a heading', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRoute(tester, route);
      final headings = find.semantics.byPredicate(
        (node) =>
            node.getSemanticsData().flagsCollection.isHeader &&
            node.childrenCount == 0 &&
            node.getSemanticsData().label.split('\n').contains(title),
      );
      expect(headings.evaluate(), hasLength(1));
      handle.dispose();
    });
  }
}

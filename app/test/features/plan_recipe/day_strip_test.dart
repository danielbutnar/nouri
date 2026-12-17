// Every Plan day chip, draft or fixed, is at least the project's 44 px
// target (audit pre-pass A11Y-11: draft chips were 42–43 px wide because
// the dashed line took a pixel from each side).
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/design/design.dart';

import '../../support/pump.dart';

void main() {
  testWidgets('day chips are at least 44 x 44 on a 390 px phone', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpRoute(tester, '/plan');
    final chips = find.semantics.byPredicate((node) {
      final label = node.getSemanticsData().label;
      return label.endsWith(', draft') || label.endsWith(', fixed');
    });
    expect(chips.evaluate().where((n) => n.getSemanticsData().label.endsWith(', draft')), isNotEmpty);
    for (final node in chips.evaluate()) {
      expect(node.rect.width, greaterThanOrEqualTo(NouriSize.touch), reason: node.getSemanticsData().label);
      expect(node.rect.height, greaterThanOrEqualTo(NouriSize.touch), reason: node.getSemanticsData().label);
    }
    handle.dispose();
  });
}

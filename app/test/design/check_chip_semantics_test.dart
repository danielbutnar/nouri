// A tick (consent, "Also delete my data on this phone") is announced as a checkbox with its state, not as a plain
// button (review round 3; WCAG 4.1.2 name, role, value).
import 'dart:ui' show CheckedState;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nouri/design/design.dart';

void main() {
  testWidgets('NouriCheckChip reports a checked state, and the state follows the tick', (tester) async {
    final handle = tester.ensureSemantics();
    var checked = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => NouriCheckChip(
              label: 'I agree to share this with the household',
              checked: checked,
              onTap: () => setState(() => checked = !checked),
            ),
          ),
        ),
      ),
    );
    final chip = find.bySemanticsLabel('I agree to share this with the household');
    var data = tester.getSemantics(chip).getSemanticsData();
    expect(data.flagsCollection.isChecked, CheckedState.isFalse);
    expect(data.flagsCollection.isButton, isFalse);
    await tester.tap(find.text('I agree to share this with the household'));
    await tester.pump();
    data = tester.getSemantics(chip).getSemanticsData();
    expect(data.flagsCollection.isChecked, CheckedState.isTrue);
    handle.dispose();
  });
}

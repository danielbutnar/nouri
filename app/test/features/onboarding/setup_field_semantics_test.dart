// SetupField (onboarding/widgets/setup_page.dart): the text field carries its
// visible label, so a screen reader announces "Password" and not the hint or
// nothing (review round 1: account, join and eater-card fields).
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/features/onboarding/widgets/setup_page.dart';

void main() {
  testWidgets('each field is announced by its label, a password too', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              SetupField(label: 'Email', hint: 'name@example.com', controller: TextEditingController()),
              SetupField(label: 'Password', obscureText: true, controller: TextEditingController()),
            ],
          ),
        ),
      ),
    );
    for (final label in ['Email', 'Password']) {
      final field = find.byWidgetPredicate((w) => w is TextField && w.obscureText == (label == 'Password'));
      final node = tester.getSemantics(field);
      final data = node.getSemanticsData();
      final labelled = data.label.contains(label) || (node.parent?.getSemanticsData().label.contains(label) ?? false);
      expect(labelled, isTrue, reason: '$label: ${data.label} / ${node.parent?.getSemanticsData().label}');
      expect(node.flagsCollection.isTextField || node.parent!.flagsCollection.isTextField, isTrue);
    }
    // The visible label is not a separate node read twice.
    expect(find.bySemanticsLabel(RegExp('Email')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Password')), findsOneWidget);
    handle.dispose();
  });
}

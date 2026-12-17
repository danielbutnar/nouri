// The chat header grows with large text instead of overflowing into the 112
// bar below it (audit pre-pass A11Y-3, WCAG 1.4.4).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nouri/features/chat_me/widgets/chat_parts.dart';

void main() {
  Future<Size> pumpAt(WidgetTester tester, double scale) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(size: const Size(390, 844), textScaler: TextScaler.linear(scale)),
          child: Scaffold(
            body: Column(children: [ChatHeader(onBack: () {})]),
          ),
        ),
      ),
    );
    return tester.getSize(find.byType(ChatHeader));
  }

  testWidgets('65 px at normal text', (tester) async {
    expect((await pumpAt(tester, 1)).height, 65);
  });

  testWidgets('at 200% text it grows to fit, with no overflow', (tester) async {
    final size = await pumpAt(tester, 2);
    expect(tester.takeException(), isNull);
    expect(size.height, greaterThan(65));
  });
}

// TEMPORARY reviewer debug file; deleted before hand-off.
import 'dart:io';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../support/pump.dart';

void main() {
  final route = Platform.environment['ROUTE'] ?? '/plan';
  final taps = (Platform.environment['TAPS'] ?? '').split('|').where((s) => s.isNotEmpty);
  testWidgets('rects', (tester) async {
    await pumpRoute(tester, route);
    for (final t in taps) {
      if (t.startsWith('scroll:')) {
        tester.state<ScrollableState>(find.byType(Scrollable).first).position.jumpTo(double.parse(t.substring(7)));
        await tester.pumpAndSettle();
        await precacheImages(tester);
        continue;
      }
      if (t.startsWith('@')) {
        await tester.tap(find.bySemanticsLabel(t.substring(1)).first);
      } else {
        await tester.tap(find.text(t).first);
      }
      await tester.pumpAndSettle();
      await precacheImages(tester);
    }
    final out = StringBuffer();
    void visit(RenderObject o) {
      if (o is RenderParagraph && !o.debugNeedsLayout && o.attached) {
        final text = o.text.toPlainText();
        final boxes = o.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: text.length));
        if (boxes.isNotEmpty) {
          final b = boxes.first;
          final g = o.localToGlobal(Offset(b.left, b.top));
          final w = boxes.where((x) => x.top == b.top).fold(0.0, (s, x) => s + x.right - x.left);
          if (g.dy < 844 && g.dy > -50) {
            out.writeln('${g.dx.toStringAsFixed(1)}\t${g.dy.toStringAsFixed(1)}\t${w.toStringAsFixed(1)}\t${(b.bottom - b.top).toStringAsFixed(1)}\t${text.replaceAll('\n', ' ').substring(0, text.length.clamp(0, 40))}');
          }
        }
      }
      o.visitChildren(visit);
    }
    visit(tester.binding.renderViews.first);
    File(Platform.environment['OUT']!).writeAsStringSync(out.toString());
  });
}

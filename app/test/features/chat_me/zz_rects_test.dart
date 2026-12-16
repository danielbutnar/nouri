// TEMPORARY debug: prints text boxes for comparison with the mockup.
import 'dart:io';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import '../../support/pump.dart';

void main() {
  final route = Platform.environment['ROUTE'] ?? '/me';
  final taps = (Platform.environment['TAPS'] ?? '').split('|').where((s) => s.isNotEmpty);
  testWidgets('rects', (tester) async {
    await pumpRoute(tester, route);
    for (final t in taps) {
      if (t.startsWith('scroll:')) { tester.state<ScrollableState>(find.byType(Scrollable).first).position.jumpTo(double.parse(t.substring(7))); await tester.pumpAndSettle(); continue; }
      if (t.startsWith('@')) { await tester.tap(find.bySemanticsLabel(t.substring(1)).first); await tester.pumpAndSettle(); continue; }
      if (t.startsWith('wait')) { await tester.pump(const Duration(seconds: 5)); await tester.pumpAndSettle(); continue; }
      await tester.tap(find.text(t).first); await tester.pumpAndSettle();
    }
    await expectLater(find.byType(Overlay).first, matchesGoldenFile('dbg/${Platform.environment['NAME'] ?? 'x'}.png'));
    final out = StringBuffer();
    for (final type in Platform.environment['TYPES']?.split(',') ?? <String>[]) {
      for (final e in find.byWidgetPredicate((w) => w.runtimeType.toString() == type).evaluate()) {
        final box = e.renderObject! as RenderBox;
        out.writeln('$type ${box.localToGlobal(Offset.zero)} ${box.size}');
      }
    }
    void visit(RenderObject o) {
      if (o is RenderParagraph) {
        final text = o.text.toPlainText();
        final boxes = o.getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: text.length));
        if (boxes.isNotEmpty) {
          final b = boxes.first;
          final g = o.localToGlobal(Offset(b.left, b.top));
          final last = boxes.last;
          final w = boxes.where((x)=>x.top==b.top).fold(0.0,(s,x)=>s+x.right-x.left);
          if (g.dy < 844 && g.dy > -50) out.writeln('${g.dx.toStringAsFixed(1)}\t${g.dy.toStringAsFixed(1)}\t${w.toStringAsFixed(1)}\t${(b.bottom-b.top).toStringAsFixed(1)}\t${text.split('\n').first.substring(0, text.length.clamp(0, 40))}');
        }
      }
      o.visitChildren(visit);
    }
    visit(tester.binding.renderViews.first);
    File('/tmp/claude-0/s/128276158414/scratchpad/cm/flutter_rects.txt').writeAsStringSync(out.toString());
  });
}

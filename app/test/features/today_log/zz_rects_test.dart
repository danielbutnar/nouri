// TEMPORARY: dumps text rects for comparison with the mockup. Deleted before hand-off.
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/pump.dart';

void main() {
  final route = Platform.environment['ROUTE'] ?? '/today';
  testWidgets('rects', (tester) async {
    await pumpRoute(tester, route);
    final taps = (Platform.environment['TAPS'] ?? '').split('|').where((t) => t.isNotEmpty);
    for (final t in taps) {
      if (t.startsWith('@')) {
        await tester.tap(find.bySemanticsLabel(t.substring(1)).first);
      } else if (t.startsWith('scroll:')) {
        await tester.drag(find.byType(Scrollable).first, Offset(0, -double.parse(t.substring(7))));
      } else {
        await tester.tap(find.text(t).first);
      }
      await tester.pumpAndSettle();
    }
    await precacheImages(tester);
    final buf = StringBuffer();
    for (final e in find.byType(RichText).evaluate()) {
      final box = e.renderObject! as RenderParagraph;
      if (!box.attached || !box.hasSize) continue;
      final r = box.localToGlobal(Offset.zero) & box.size;
      if (r.bottom < 0 || r.top > 844) continue;
      final text = box.text.toPlainText().trim();
      if (text.isEmpty) continue;
      buf.writeln('${r.left.toStringAsFixed(1)}\t${r.center.dy.toStringAsFixed(1)}\t${r.width.toStringAsFixed(1)}\t${r.height.toStringAsFixed(1)}\t${text.length > 40 ? text.substring(0, 40) : text}');
    }
    File(Platform.environment['OUT'] ?? '/tmp/claude-0/s/128276158414/scratchpad/rects.txt').writeAsStringSync(buf.toString());
    if (Platform.environment['SHOT'] case final shot?) {
      await expectLater(find.byType(Directionality).first, matchesGoldenFile(shot));
    }
  });
}

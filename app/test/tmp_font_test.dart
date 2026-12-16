import 'dart:ui';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/design/typography.dart';

Widget row(String label, TextStyle s) => Text(label, style: s);
void main() {
  testWidgets('fonts', (tester) async {
    tester.view..physicalSize = const Size(600, 500)..devicePixelRatio = 1;
    const base = TextStyle(fontFamily: 'InstrumentSans', fontSize: 24, color: Color(0xFF000000));
    await tester.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: ColoredBox(color: const Color(0xFFFFFFFF), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      row('400 plain Hamburg', base),
      row('700 weight only Hamburg', base.copyWith(fontWeight: FontWeight.w700)),
      row('700 variation only Hamburg', base.copyWith(fontVariations: [const FontVariation('wght', 700)])),
      row('700 both Hamburg', base.copyWith(fontWeight: FontWeight.w700, fontVariations: [const FontVariation('wght', 700)])),
      row('600 both Hamburg', NouriText.bodyStrong.copyWith(fontSize: 24)),
      Text('Today serif 500 opsz34', style: NouriText.display),
      Text('Today serif 400 plain', style: const TextStyle(fontFamily: 'Newsreader', fontSize: 34, color: Color(0xFF000000))),
      Text('Ce ai mâncat azi? italic', style: NouriText.quote.copyWith(fontSize: 28)),
    ]))));
    await expectLater(find.byType(Column), matchesGoldenFile('/tmp/claude-0/s/128276158414/scratchpad/fonts.png'));
  });
}

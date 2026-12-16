// Every text colour pair on the shopping list reaches WCAG AA (4.5:1),
// including the ones only Shop uses.
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/design/tokens.dart';

import '../../design/contrast_test.dart' show contrast;

void main() {
  const pairs = <String, (Color, Color)>{
    'store name on the switch track': (NouriColors.ink, NouriColors.fillMuted),
    'selected store': (NouriColors.surface, NouriColors.ink),
    'price note and counts on paper': (NouriColors.textMuted, NouriColors.paper),
    'progress line on paper': (NouriColors.textSecondary, NouriColors.paper),
    'pack on a card': (NouriColors.textSecondary, NouriColors.surface),
    'need and ticked name on a card': (NouriColors.textMuted, NouriColors.surface),
    'at-home note': (NouriColors.oliveDeep, NouriColors.oliveWash),
    'Ran out and I have it': (NouriColors.paprikaText, NouriColors.surface),
    'covered note on paper': (NouriColors.oliveText, NouriColors.paper),
    'totals eyebrow': (NouriColors.textMuted, NouriColors.surface),
  };

  for (final MapEntry(key: name, value: (fg, bg)) in pairs.entries) {
    test('$name reaches 4.5:1', () => expect(contrast(fg, bg), greaterThanOrEqualTo(4.5)));
  }
}

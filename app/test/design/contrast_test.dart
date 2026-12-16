// Text colour pairs used by mockup A must reach WCAG AA (4.5:1) (0010).
import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/design/tokens.dart';

double _luminance(Color c) {
  double channel(double v) => v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double contrast(Color a, Color b) {
  final (x, y) = (_luminance(a), _luminance(b));
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  const pairs = <String, (Color, Color)>{
    'ink on paper': (NouriColors.ink, NouriColors.paper),
    'muted on paper': (NouriColors.textMuted, NouriColors.paper),
    'muted on surface': (NouriColors.textMuted, NouriColors.surface),
    'muted on raised paper': (NouriColors.textMuted, NouriColors.paperRaised),
    'secondary on paper': (NouriColors.textSecondary, NouriColors.paper),
    'note on muted fill': (NouriColors.textNote, NouriColors.fillMuted),
    'paprika text on paper': (NouriColors.paprikaText, NouriColors.paper),
    'paprika on surface': (NouriColors.paprika, NouriColors.surface),
    'surface on paprika': (NouriColors.surface, NouriColors.paprika),
    'surface on olive': (NouriColors.surface, NouriColors.olive),
    'olive deep on olive tint': (NouriColors.oliveDeep, NouriColors.oliveTint),
    'olive text on surface': (NouriColors.oliveText, NouriColors.surface),
    'paprika deep on paprika tint': (NouriColors.paprikaDeep, NouriColors.paprikaTint),
    'on-ink on ink': (NouriColors.onInk, NouriColors.ink),
    'surface on ink': (NouriColors.surface, NouriColors.ink),
    'emergency ink on paper': (NouriColors.emergencyInk, NouriColors.emergencyPaper),
    'emergency note on paper': (NouriColors.emergencyNote, NouriColors.emergencyPaper),
    'white on call button': (NouriColors.white, NouriColors.emergencyCall),
    'muted on segment fill': (NouriColors.textMuted, NouriColors.fillSegment),
  };

  for (final MapEntry(key: name, value: (fg, bg)) in pairs.entries) {
    test('$name reaches 4.5:1', () => expect(contrast(fg, bg), greaterThanOrEqualTo(4.5)));
  }
}

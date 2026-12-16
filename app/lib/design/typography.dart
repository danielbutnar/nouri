// The type scale of mockup A. Newsreader (serif) for display and titles,
// Instrument Sans for text (0011). Both are variable fonts bundled in
// assets/fonts, so weight and optical size are set as font variations: the
// browser that rendered the mockup sets `opsz` to the font size
// (font-optical-sizing: auto), and we do the same.
import 'package:flutter/painting.dart';

import 'tokens.dart';

abstract final class NouriFonts {
  static const serif = 'Newsreader';
  static const sans = 'InstrumentSans';
}

TextStyle _sans(double size, FontWeight weight, {double height = 1.45, double letterSpacing = 0}) => TextStyle(
  fontFamily: NouriFonts.sans,
  fontSize: size,
  fontWeight: weight,
  fontVariations: [FontVariation.weight(weight.value.toDouble())],
  height: height,
  letterSpacing: letterSpacing,
  leadingDistribution: TextLeadingDistribution.even,
  color: NouriColors.ink,
);

TextStyle _serif(
  double size,
  FontWeight weight, {
  required double height,
  double letterSpacing = 0,
  bool italic = false,
}) => TextStyle(
  fontFamily: NouriFonts.serif,
  fontSize: size,
  fontWeight: weight,
  fontStyle: italic ? FontStyle.italic : FontStyle.normal,
  fontVariations: [
    FontVariation.weight(weight.value.toDouble()),
    FontVariation.opticalSize(size.clamp(6, 72).toDouble()),
  ],
  height: height,
  letterSpacing: letterSpacing,
  leadingDistribution: TextLeadingDistribution.even,
  color: NouriColors.ink,
);

/// Text styles. Colour defaults to ink; use `copyWith(color: ...)` for the
/// mockup's muted and secondary text.
abstract final class NouriText {
  // Newsreader.
  /// Screen titles and the hero dish name: 34 / 1.1, weight 500, -0.01em.
  static final display = _serif(34, FontWeight.w500, height: 1.1, letterSpacing: -0.34);

  /// Cook mode step text: 34 / 1.15, weight 500, -0.01em.
  static final displayStep = _serif(34, FontWeight.w500, height: 1.15, letterSpacing: -0.34);

  /// Emergency headline: 34 / 1.12, weight 500.
  static final displayAlert = _serif(34, FontWeight.w500, height: 1.12);

  /// Big numerals (plan length "7"): 34 / 1, weight 500.
  static final numeral = _serif(34, FontWeight.w500, height: 1);

  /// Section and sheet titles, card titles, day numbers: 22 / 1.2, weight 500.
  static final title = _serif(22, FontWeight.w500, height: 1.2);

  /// Stepper values ("1,5", "2"): 22 / 1.45, weight 500.
  static final value = _serif(22, FontWeight.w500, height: 1.45);

  /// Step numbers in a recipe method: 22 / 1.1, weight 500.
  static final stepNumber = _serif(22, FontWeight.w500, height: 1.1);

  /// Avatar initials in lists: 17, weight 500.
  static final initials = _serif(17, FontWeight.w500, height: 1.45);

  /// Quoted examples ("Ce ai mâncat azi?"): 15 italic.
  static final quote = _serif(15, FontWeight.w400, height: 1.45, italic: true);

  // Instrument Sans.
  /// Running text: 15 / 1.45.
  static final body = _sans(15, FontWeight.w400);

  /// Item names, row titles, large button labels: 15, weight 600.
  static final bodyStrong = _sans(15, FontWeight.w600);

  /// Button and chip labels: 14, weight 600.
  static final label = _sans(14, FontWeight.w600);

  /// Quiet button labels ("Not today"): 14, weight 500.
  static final labelQuiet = _sans(14, FontWeight.w500);

  /// Plain 14 px text (toasts).
  static final labelPlain = _sans(14, FontWeight.w400);

  /// Captions and meta lines: 13 / 1.45.
  static final caption = _sans(13, FontWeight.w400);

  /// Strong captions (pack size, tags): 13, weight 600.
  static final captionStrong = _sans(13, FontWeight.w600);

  /// Eyebrows above titles: 12, weight 600, 0.08em, upper case (see [Eyebrow]).
  static final eyebrow = _sans(12, FontWeight.w600, letterSpacing: 0.96);

  /// Small tags ("At home", "Just added"): 12, weight 600.
  static final tag = _sans(12, FontWeight.w600);

  /// Tab labels: 12, weight 500 (600 when selected).
  static final tab = _sans(12, FontWeight.w500);
  static final tabSelected = _sans(12, FontWeight.w600);

  /// Weekday in the plan's day strip: 11, weight 600, 0.06em.
  static final weekday = _sans(11, FontWeight.w600, letterSpacing: 0.66);
}

/// Numbers in prices and totals line up (CSS `font-variant-numeric: tabular-nums`).
const tabularFigures = [FontFeature.tabularFigures()];

/// Text inside a `<button>` in the mockup: Chrome's button style resets
/// `line-height` to `normal`, so the line is the font's ascent plus descent,
/// each rounded to whole pixels (Instrument Sans 0.97 + 0.25 em, Newsreader
/// 0.735 + 0.265 em). Use it where several lines stack inside a tappable
/// card (meal rows, tiles); single-line labels centred in a fixed height
/// look the same either way.
extension ButtonLineHeight on TextStyle {
  TextStyle get inButton {
    final size = fontSize!;
    final (ascent, descent) = fontFamily == NouriFonts.serif ? (0.735, 0.265) : (0.97, 0.25);
    return copyWith(height: ((size * ascent).round() + (size * descent).round()) / size);
  }
}

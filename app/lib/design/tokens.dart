// Design tokens for Nouri, copied from mockup A ("Warm editorial",
// docs/design/v2/A/A-Warm-editorial.dc.html). Values are the mockup's exact
// CSS values; names describe the role, comments give the CSS source where it
// helps. Do not add a colour, size or shadow that is not in the mockup.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Colours.
abstract final class NouriColors {
  // Paper and surfaces.
  static const paper = Color(0xFFF5EFE4); // screen background
  static const paperRaised = Color(0xFFFBF6EC); // tab bar, sheets, cook mode, chat composer
  static const surface = Color(0xFFFFFCF6); // cards; text on paprika and ink
  static const imageWell = Color(0xFFE9E1D3); // behind pictures while they load
  static const fillMuted = Color(0xFFEDE4D6); // photo placeholder, notes, store switch track
  static const fillThumb = Color(0xFFF3ECE0); // grocery thumbnails, cook "up next"
  static const fillSegment = Color(0xFFF0E8DB); // segmented control track in Me

  // Ink and text.
  static const ink = Color(0xFF251D17); // primary text, dark buttons, selected states
  static const inkSoft = Color(0xFF3B3029); // cook "up next" text
  static const textNote = Color(0xFF4D4239); // info notes on fillMuted
  static const textSecondary = Color(0xFF5E5248); // subtitles, meta values
  static const textMuted = Color(0xFF6E6156); // eyebrows, captions, inactive tabs

  // Lines.
  static const lineCard = Color(0xFFE9E1D3); // card border
  static const lineDivider = Color(0xFFECE4D7); // divider inside a card
  static const lineRule = Color(0xFFE2D7C6); // tab bar top, recipe rules, progress track
  static const outline = Color(0xFFD9CBB5); // outlined buttons, chips, sheet handle
  static const outlineDashed = Color(0xFFC9B9A3); // dashed "not logged" card
  static const outlineDraft = Color(0xFFB9AB98); // dashed draft day, unchecked box
  static const outlineDraftStrong = Color(0xFF8C7D6E); // "Draft" tag, legend
  static const switchOff = Color(0xFFCFC3B1);

  // Paprika: the action accent. Never the only signal for an error (0011).
  static const paprika = Color(0xFFB23A22);
  static const paprikaText = Color(0xFF9A311C); // paprika text on light, destructive
  static const paprikaPressed = Color(0xFF7A2414);
  static const paprikaDeep = Color(0xFF8A2C18); // "Tu" avatar text, bowl drawing
  static const paprikaTint = Color(0xFFF3DED3); // "Tu" avatar, avoided dislike
  static const paprikaTintLine = Color(0xFFE3B9A8);

  // Olive: done and fixed.
  static const olive = Color(0xFF56622F);
  static const oliveText = Color(0xFF4A5528);
  static const oliveDeep = Color(0xFF3F4822);
  static const oliveTint = Color(0xFFE6E6CF);
  static const oliveTintLine = Color(0xFFC9CDA4);
  static const oliveWash = Color(0xFFEEF0DE); // "you have it at home" note
  static const oliveOnInk = Color(0xFFC7D19A); // toast tick

  // Other accents.
  static const water = Color(0xFF4F6E86);
  static const skyTint = Color(0xFFE4E9EE); // Mihai's avatar
  static const skyDeep = Color(0xFF2F4A5E);

  // Text on ink and on pictures.
  static const onInk = Color(0xFFE9DFD0); // "Tell Nouri" bar, selected day weekday
  static const onPicture = Color(0xFFF2E9DC); // hero eyebrow and meta, camera chrome
  static const onInkMuted = Color(0xFFD6CABA); // eyebrow on dark cards
  static const white = Color(0xFFFFFFFF); // switch knob, emergency card

  // Camera.
  static const camera = Color(0xFF1C1612);
  static const cameraLabel = Color.fromRGBO(28, 22, 18, 0.7);

  // Emergency (0003): red is reserved for safety.
  static const emergencyPaper = Color(0xFFFBF1EC);
  static const emergencyAccent = Color(0xFF8A1F12);
  static const emergencyInk = Color(0xFF3A0E07);
  static const emergencyBody = Color(0xFF4A1A12);
  static const emergencyCall = Color(0xFFA3261A);
  static const emergencyLine = Color(0xFFEBD3CC);
  static const emergencyDivider = Color(0xFFF3E2DC);
  static const emergencyNote = Color(0xFF6B3A30);
  static const emergencyOutline = Color(0xFFC9A79E);

  // Overlays.
  static const scrim = Color.fromRGBO(37, 29, 23, 0.45);
  static const floatingSurface = Color.fromRGBO(255, 252, 246, 0.94); // back button, "Recipe" tag
  static const floatingSurfaceStrong = Color.fromRGBO(255, 252, 246, 0.95); // "Swap" on a picture

  /// Hero picture shade (Today): transparent at 28 %, 0.6 at 58 %, 0.92 at the bottom.
  static const heroShade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.28, 0.58, 1],
    colors: [Color.fromRGBO(37, 29, 23, 0), Color.fromRGBO(37, 29, 23, 0.6), Color.fromRGBO(37, 29, 23, 0.92)],
  );

  /// Card picture shade (Household "Tonight's pot").
  static const cardShade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color.fromRGBO(37, 29, 23, 0.1), Color.fromRGBO(37, 29, 23, 0.88)],
  );

  /// Fade above the floating "Tell Nouri" bar: paper from 60 % down.
  static const paperFade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0, 0.6],
    colors: [Color.fromRGBO(245, 239, 228, 0), paper],
  );
}

/// Spacing scale (px). The mockup uses only these steps.
abstract final class NouriSpace {
  static const double x2 = 2;
  static const double x4 = 4;
  static const double x6 = 6;
  static const double x8 = 8;
  static const double x12 = 12;
  static const double x16 = 16;
  static const double x20 = 20;
  static const double x24 = 24;
  static const double x32 = 32;

  /// Side margin of every screen.
  static const double gutter = 20;
}

/// Fixed sizes.
abstract final class NouriSize {
  /// Minimum touch target: 44 px, the iOS minimum (44 pt). WCAG 2.5.8 (AA)
  /// asks for 24 px (research/design/03 A1.3, A1.4), but the same file
  /// recommends 48 dp for Android and the web (03 O7), and Nouri runs as a
  /// web app. The choice is open: no decision record sets it (audit
  /// pre-pass A11Y-12; it was attributed to 0010, which says nothing about
  /// it).
  static const double touch = 44;

  /// Status bar the mockup reserves at the top (iPhone 14/15).
  static const double statusBar = 47;

  /// Home-indicator area the mockup reserves at the bottom.
  static const double homeIndicator = 34;

  /// Top padding of a tab screen's header: status bar plus 9 (CSS `padding-top: 56px`).
  static const double headerTop = 56;

  /// Tab bar row, without the home-indicator area.
  static const double tabRow = 56;

  /// Tab bar including the home-indicator area (CSS `height: 90px`).
  static const double tabBar = tabRow + homeIndicator;

  static const double buttonLarge = 52;
  static const double buttonMedium = 48;
}

/// Corner radii (px).
abstract final class NouriRadius {
  static const double tag = 8; // "At home", "Just added", checkbox
  static const double image = 10; // usual tiles, snack thumbs
  static const double small = 12; // range pills, segmented track, inputs
  static const double thumb = 14; // meal thumbnails, toast, shop store track
  static const double medium = 16; // tiles, notes, day chips
  static const double card = 20;
  static const double camera = 24;
  static const double sheet = 28;

  /// Segment inside a segmented control (Me: 9, Shop: 10).
  static const double segment = 9;
  static const double segmentLarge = 10;
}

/// Shadows. CSS `box-shadow` blur is converted so the Gaussian matches the
/// browser's (sigma = blur / 2), not Flutter's default radius-to-sigma mapping.
abstract final class NouriShadows {
  static BoxShadow css(double y, double blur, Color color) =>
      BoxShadow(offset: Offset(0, y), blurRadius: math.max(0, (blur / 2 - 0.5) / 0.57735), color: color);

  /// "Tell Nouri" bar: 0 8px 24px rgba(37,29,23,0.22).
  static final tellBar = [css(8, 24, const Color.fromRGBO(37, 29, 23, 0.22))];

  /// Central Add button: 0 6px 16px rgba(178,58,34,0.32).
  static final addButton = [css(6, 16, const Color.fromRGBO(178, 58, 34, 0.32))];

  /// Button floating on a picture ("Swap"): 0 2px 8px rgba(37,29,23,0.12).
  static final floating = [css(2, 8, const Color.fromRGBO(37, 29, 23, 0.12))];

  /// Back button on a picture: 0 2px 8px rgba(37,29,23,0.15).
  static final floatingBack = [css(2, 8, const Color.fromRGBO(37, 29, 23, 0.15))];

  /// Toast: 0 8px 24px rgba(37,29,23,0.25).
  static final toast = [css(8, 24, const Color.fromRGBO(37, 29, 23, 0.25))];

  /// Call 112: 0 8px 24px rgba(163,38,26,0.3).
  static final emergencyCall = [css(8, 24, const Color.fromRGBO(163, 38, 26, 0.3))];

  /// Switch knob: 0 1px 3px rgba(0,0,0,0.25).
  static final knob = [css(1, 3, const Color.fromRGBO(0, 0, 0, 0.25))];
}

/// Durations.
abstract final class NouriDurations {
  /// Small state changes (switch knob, chip selection).
  static const short = Duration(milliseconds: 150);

  /// Sheets and screen transitions.
  static const medium = Duration(milliseconds: 250);

  /// How long a toast stays (mockup: 2600 ms).
  static const toast = Duration(milliseconds: 2600);

  /// Delay before "I'm safe now" appears on the emergency screen (mockup: 4 s).
  static const safeButtonDelay = Duration(seconds: 4);
}

/// Safe-area insets with the mockup's iPhone values as the minimum, so the
/// layout is the same in a desktop browser and on the phone.
abstract final class NouriInsets {
  static double top(BuildContext context) => math.max(MediaQuery.viewPaddingOf(context).top, NouriSize.statusBar);

  static double bottom(BuildContext context) =>
      math.max(MediaQuery.viewPaddingOf(context).bottom, NouriSize.homeIndicator);
}

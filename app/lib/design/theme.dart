// Material 3 theme built from Nouri's tokens. Dynamic colour is off: the
// scheme is fixed, never derived from the wallpaper (0011).
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';
import 'typography.dart';

ThemeData buildNouriTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: NouriColors.paprika,
    onPrimary: NouriColors.surface,
    primaryContainer: NouriColors.paprikaTint,
    onPrimaryContainer: NouriColors.paprikaDeep,
    secondary: NouriColors.olive,
    onSecondary: NouriColors.surface,
    secondaryContainer: NouriColors.oliveTint,
    onSecondaryContainer: NouriColors.oliveDeep,
    tertiary: NouriColors.water,
    onTertiary: NouriColors.surface,
    error: NouriColors.emergencyCall,
    onError: NouriColors.white,
    surface: NouriColors.paper,
    onSurface: NouriColors.ink,
    onSurfaceVariant: NouriColors.textMuted,
    surfaceContainerLowest: NouriColors.surface,
    surfaceContainerLow: NouriColors.paperRaised,
    surfaceContainer: NouriColors.fillThumb,
    surfaceContainerHigh: NouriColors.fillSegment,
    surfaceContainerHighest: NouriColors.fillMuted,
    outline: NouriColors.outline,
    outlineVariant: NouriColors.lineCard,
    inverseSurface: NouriColors.ink,
    onInverseSurface: NouriColors.surface,
    scrim: NouriColors.scrim,
    shadow: NouriColors.ink,
  );

  final textTheme = TextTheme(
    displaySmall: NouriText.display,
    headlineSmall: NouriText.title,
    titleLarge: NouriText.title,
    titleMedium: NouriText.bodyStrong,
    titleSmall: NouriText.label,
    bodyLarge: NouriText.body,
    bodyMedium: NouriText.body,
    bodySmall: NouriText.caption,
    labelLarge: NouriText.label,
    labelMedium: NouriText.captionStrong,
    labelSmall: NouriText.eyebrow,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: NouriColors.paper,
    canvasColor: NouriColors.paper,
    fontFamily: NouriFonts.sans,
    textTheme: textTheme,
    primaryTextTheme: textTheme,
    splashFactory: InkRipple.splashFactory,
    splashColor: NouriColors.ink.withValues(alpha: 0.08),
    highlightColor: Colors.transparent,
    hoverColor: NouriColors.ink.withValues(alpha: 0.04),
    focusColor: NouriColors.ink.withValues(alpha: 0.12),
    dividerTheme: const DividerThemeData(color: NouriColors.lineDivider, thickness: 1, space: 1),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: NouriColors.paperRaised,
      modalBackgroundColor: NouriColors.paperRaised,
      modalBarrierColor: NouriColors.scrim,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: false,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(NouriRadius.sheet)),
      ),
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: NouriColors.paprika,
      selectionColor: NouriColors.paprikaTint,
      selectionHandleColor: NouriColors.paprika,
    ),
  );
}

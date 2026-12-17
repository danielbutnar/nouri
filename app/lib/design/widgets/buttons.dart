import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'tap.dart';

enum NouriButtonVariant {
  /// Paprika fill: the one main action of a screen.
  primary,

  /// Outlined on transparent ("Back", "Retake", "Keep my data").
  secondary,

  /// Ink fill ("Tell Ana", water +).
  dark,

  /// Olive fill: finishing something ("Done cooking").
  olive,

  /// Deep paprika fill for destructive actions ("Delete").
  destructive,
}

enum NouriButtonSize {
  /// 52 px, 15/600: bottom actions.
  large(NouriSize.buttonLarge, 15),

  /// 48 px, 15/600: "Start cooking", "Add to today".
  medium(NouriSize.buttonMedium, 15),

  /// 44 px, 14/600: inline actions ("Add", "Tell Ana").
  small(NouriSize.touch, 14);

  const NouriButtonSize(this.height, this.fontSize);

  final double height;
  final double fontSize;
}

/// A fully rounded text button.
class NouriButton extends StatelessWidget {
  const NouriButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = NouriButtonVariant.primary,
    this.size = NouriButtonSize.large,
    this.trailingIcon,
    this.expand = false,
    this.horizontalPadding = 16,
    this.semanticLabel,
  });

  final String label;

  /// What a screen reader says instead of [label], when the label alone does not say whom or what the button acts
  /// on ("Remove Mara from the household" for a row's "Remove").
  final String? semanticLabel;
  final VoidCallback? onPressed;
  final NouriButtonVariant variant;
  final NouriButtonSize size;

  /// An 18 px icon after the label ("Start cooking" arrow).
  final NouriIconData? trailingIcon;

  /// Fill the available width.
  final bool expand;
  final double horizontalPadding;

  (Color, Color, BorderSide) get _colors => switch (variant) {
    NouriButtonVariant.primary => (NouriColors.paprika, NouriColors.surface, BorderSide.none),
    NouriButtonVariant.secondary => (Colors.transparent, NouriColors.ink, const BorderSide(color: NouriColors.outline)),
    NouriButtonVariant.dark => (NouriColors.ink, NouriColors.surface, BorderSide.none),
    NouriButtonVariant.olive => (NouriColors.olive, NouriColors.surface, BorderSide.none),
    NouriButtonVariant.destructive => (NouriColors.paprikaText, NouriColors.surface, BorderSide.none),
  };

  @override
  Widget build(BuildContext context) {
    final (background, foreground, border) = _colors;
    final style = NouriText.bodyStrong.copyWith(fontSize: size.fontSize, color: foreground);
    return Opacity(
      opacity: onPressed == null ? 0.35 : 1,
      child: SizedBox(
        height: size.height,
        width: expand ? double.infinity : null,
        child: NouriTap(
          onTap: onPressed,
          color: background,
          border: border,
          borderRadius: BorderRadius.circular(size.height / 2),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: NouriSpace.x8,
              children: [
                Text(label, style: style, maxLines: 1, semanticsLabel: semanticLabel),
                if (trailingIcon case final icon?) NouriIcon(icon, size: 18, color: foreground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum NouriPillStyle {
  /// Outline on transparent ("Not today").
  outline,

  /// Outline on a card surface ("7 days · Change", "Ran out").
  surface,

  /// No outline, floating on a picture with a soft shadow ("Swap").
  floating,
}

/// A 44 px pill for secondary inline actions.
class NouriPill extends StatelessWidget {
  const NouriPill({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = NouriPillStyle.outline,
    this.textStyle,
    this.leadingIcon,
    this.trailingIcon,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  /// The label; a [Text] or a [Text.rich] for mixed colours.
  final Widget label;
  final VoidCallback? onPressed;
  final NouriPillStyle style;

  /// Defaults to 14/600 ink ([NouriText.label]).
  final TextStyle? textStyle;

  /// 16 px icon before the label ("Swap").
  final NouriIconData? leadingIcon;

  /// 14 px icon after the label (chevron).
  final NouriIconData? trailingIcon;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final (background, border, shadows) = switch (style) {
      NouriPillStyle.outline => (Colors.transparent, const BorderSide(color: NouriColors.outline), null),
      NouriPillStyle.surface => (NouriColors.surface, const BorderSide(color: NouriColors.outline), null),
      NouriPillStyle.floating => (NouriColors.floatingSurfaceStrong, BorderSide.none, NouriShadows.floating),
    };
    return SizedBox(
      height: NouriSize.touch,
      child: NouriTap(
        onTap: onPressed,
        color: background,
        border: border,
        shadows: shadows,
        borderRadius: BorderRadius.circular(NouriSize.touch / 2),
        child: Padding(
          padding: padding,
          child: DefaultTextStyle(
            style: textStyle ?? NouriText.label,
            maxLines: 1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: NouriSpace.x6,
              children: [
                if (leadingIcon case final icon?) NouriIcon(icon, size: 16, strokeWidth: 1.8),
                label,
                if (trailingIcon case final icon?) NouriIcon(icon, size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum NouriIconButtonStyle {
  /// No fill, no outline (back, close).
  plain,

  /// Round outline (steppers, swap on a row).
  outlined,

  /// Light disc with a shadow, on top of a picture (back on Recipe and Guess).
  floating,
}

/// A 44 px round icon button. Always give it a [semanticLabel].
class NouriIconButton extends StatelessWidget {
  const NouriIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.style = NouriIconButtonStyle.plain,
    this.iconSize = 20,
    this.strokeWidth = 2,
    this.color = NouriColors.ink,
  });

  final NouriIconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final NouriIconButtonStyle style;
  final double iconSize;
  final double strokeWidth;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final (background, border, shadows) = switch (style) {
      NouriIconButtonStyle.plain => (Colors.transparent, BorderSide.none, null),
      NouriIconButtonStyle.outlined => (Colors.transparent, const BorderSide(color: NouriColors.outline), null),
      NouriIconButtonStyle.floating => (NouriColors.floatingSurface, BorderSide.none, NouriShadows.floatingBack),
    };
    return Opacity(
      opacity: onPressed == null ? 0.35 : 1,
      child: SizedBox.square(
        dimension: NouriSize.touch,
        child: NouriTap(
          onTap: onPressed,
          color: background,
          border: border,
          shadows: shadows,
          semanticLabel: semanticLabel,
          borderRadius: BorderRadius.circular(NouriSize.touch / 2),
          child: Center(
            child: NouriIcon(icon, size: iconSize, strokeWidth: strokeWidth, color: color),
          ),
        ),
      ),
    );
  }
}

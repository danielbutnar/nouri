import 'package:material_ui/material_ui.dart';

/// The tappable surface under every Nouri control: a shape with a fill, an
/// optional border and shadow, an ink ripple clipped to the shape, and button
/// semantics. As in CSS, the border wraps the content: it adds to an
/// intrinsic width, and sits inside a fixed height.
class NouriTap extends StatelessWidget {
  const NouriTap({
    super.key,
    required this.onTap,
    required this.child,
    this.color = Colors.transparent,
    this.borderRadius = BorderRadius.zero,
    this.border = BorderSide.none,
    this.shadows,
    this.semanticLabel,
    this.selected,
    this.checked,
  });

  final VoidCallback? onTap;
  final Widget child;
  final Color color;
  final BorderRadius borderRadius;
  final BorderSide border;
  final List<BoxShadow>? shadows;

  /// Replaces the child's text for screen readers (icon-only buttons).
  final String? semanticLabel;

  /// For toggles and choices: announced as selected or not.
  final bool? selected;

  /// For ticks (consent, "also delete…"): announced as a checkbox, checked or not (review round 3: a consent tick
  /// read as a plain button left a screen-reader user unable to tell whether they had agreed).
  final bool? checked;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: borderRadius, side: border);
    Widget result = Material(
      color: color,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: Padding(padding: EdgeInsets.all(border.width), child: child),
      ),
    );
    if (shadows != null) {
      result = DecoratedBox(
        decoration: BoxDecoration(borderRadius: borderRadius, boxShadow: shadows),
        child: result,
      );
    }
    // Its own semantics node, so a button inside a header or a card is still
    // announced and tappable on its own.
    return Semantics(
      container: true,
      button: checked == null,
      enabled: onTap != null,
      selected: checked == null ? selected : null,
      checked: checked,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: result,
    );
  }
}

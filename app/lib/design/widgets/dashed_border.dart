import 'package:flutter/widgets.dart';

/// Paints a dashed rounded-rectangle outline over its child, like CSS
/// `border: 1px dashed`. Chromium draws 1 px dashes 3 px long with 3 px gaps.
class DashedBorder extends StatelessWidget {
  const DashedBorder({
    super.key,
    required this.color,
    required this.borderRadius,
    required this.child,
    this.strokeWidth = 1,
    this.dash = 3,
    this.gap = 3,
    this.insetChild = true,
  });

  final Color color;
  final BorderRadius borderRadius;
  final Widget child;
  final double strokeWidth;
  final double dash;
  final double gap;

  /// Whether the child sits inside the line, as a CSS border does. False
  /// draws the dashes over the child's own edge, so a tappable child keeps
  /// its full size (the Plan day chips: audit pre-pass A11Y-11).
  final bool insetChild;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _DashedPainter(color, borderRadius, strokeWidth, dash, gap),
      child: insetChild ? Padding(padding: EdgeInsets.all(strokeWidth), child: child) : child,
    );
  }
}

class _DashedPainter extends CustomPainter {
  _DashedPainter(this.color, this.radius, this.strokeWidth, this.dash, this.gap);

  final Color color;
  final BorderRadius radius;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;
    final rect = (Offset.zero & size).deflate(inset);
    final outline = Path()..addRRect(radius.toRRect(rect).deflate(0));
    final dashed = Path();
    for (final metric in outline.computeMetrics()) {
      // Spread the dashes evenly so the pattern closes without a stub.
      final count = (metric.length / (dash + gap)).round().clamp(1, 1 << 20);
      final step = metric.length / count;
      final on = step * dash / (dash + gap);
      for (var d = 0.0; d < metric.length; d += step) {
        dashed.addPath(metric.extractPath(d, d + on), Offset.zero);
      }
    }
    canvas.drawPath(
      dashed,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_DashedPainter old) =>
      old.color != color || old.radius != radius || old.strokeWidth != strokeWidth;
}

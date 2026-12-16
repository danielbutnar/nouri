import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// A bowl seen from the side (mockup A's 100 x 55 drawing), drawn at
/// [width]; the height follows (CSS `Math.round(w * 0.55)`).
class BowlDrawing extends StatelessWidget {
  const BowlDrawing({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(width, (width * 0.55).roundToDouble()), painter: const _BowlPainter());
}

class _BowlPainter extends CustomPainter {
  const _BowlPainter();

  // Illustration colours of the drawing (soup and glaze), not UI colours.
  static const _soup = Color(0xFFE8D3A8);
  static const _glaze = Color(0xFFC9653F);

  @override
  void paint(Canvas canvas, Size size) {
    // SVG `preserveAspectRatio` default: uniform scale, centred.
    final scale = math.min(size.width / 100, size.height / 55);
    canvas
      ..translate((size.width - 100 * scale) / 2, (size.height - 55 * scale) / 2)
      ..scale(scale);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = NouriColors.paprikaDeep;
    final rim = Rect.fromCenter(center: const Offset(50, 10), width: 96, height: 16);
    canvas
      ..drawOval(rim, Paint()..color = _soup)
      ..drawOval(rim, line);
    // SVG `M2 10 A48 44 0 0 0 98 10`: the lower half of a 48 x 44 ellipse.
    final body = Path()
      ..moveTo(2, 10)
      ..arcToPoint(const Offset(98, 10), radius: const Radius.elliptical(48, 44), clockwise: false);
    canvas
      ..drawPath(body, Paint()..color = _glaze)
      ..drawPath(body, line)
      ..drawLine(
        const Offset(38, 54),
        const Offset(62, 54),
        Paint()
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = NouriColors.paprikaDeep,
      );
  }

  @override
  bool shouldRepaint(_BowlPainter old) => false;
}

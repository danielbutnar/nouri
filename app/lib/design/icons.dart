// The mockup's line icons, drawn from the same SVG path data so they match
// stroke for stroke. Circles and rounded rects are written as path arcs.
import 'package:flutter/widgets.dart';
import 'package:path_drawing/path_drawing.dart';

import 'tokens.dart';

/// An icon as SVG path data on a [viewBox] (24 x 24 unless stated).
@immutable
class NouriIconData {
  const NouriIconData(this.path, {this.viewBox = const Size.square(24)});

  final String path;
  final Size viewBox;
}

/// Every icon used in mockup A.
abstract final class NouriIcons {
  // Navigation.
  static const today = NouriIconData('M4 11h16a8 8 0 0 1-16 0zM9 7.5c0-1.2 1-1.8 1-3M14 7.5c0-1.2 1-1.8 1-3');
  static const plan = NouriIconData('M4 6h16v14H4zM4 10.5h16M8.5 3.5v4M15.5 3.5v4');
  static const shop = NouriIconData('M4.5 9h15l-1.6 10.5H6.1zM9 9l3-5 3 5M9.5 13v3M14.5 13v3');
  static const me = NouriIconData(
    'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4.5 20.5c1.2-3.8 4.2-5.5 7.5-5.5s6.3 1.7 7.5 5.5',
  );

  // Chevrons and arrows.
  static const back = NouriIconData('M15 5l-7 7 7 7');
  static const chevronRight = NouriIconData('M9 5l7 7-7 7');
  static const chevronDown = NouriIconData('M6 9l6 6 6-6');
  static const arrowRight = NouriIconData('M5 12h14M13 6l6 6-6 6');
  static const arrowUp = NouriIconData('M12 19V5M6 11l6-6 6 6');

  // Actions.
  static const close = NouriIconData('M6 6l12 12M18 6L6 18');
  static const plus = NouriIconData('M12 5v14M5 12h14');
  static const minus = NouriIconData('M5 12h14');
  static const check = NouriIconData('M5 12.5l4.5 4.5L19 7');
  static const swap = NouriIconData('M7 7h12l-3-3M17 17H5l3 3');
  static const download = NouriIconData('M12 4v11M7 10l5 5 5-5M5 20h14');

  /// Search (food preferences). Not in mockup A; drawn in its line style.
  static const search = NouriIconData('M4 11a6.5 6.5 0 1 0 13 0a6.5 6.5 0 1 0-13 0zM15.8 15.8L20 20');

  /// Undo (food preferences). Not in mockup A; drawn in its line style.
  static const undo = NouriIconData('M9 6L4.5 10.5 9 15M5 10.5h9a5 5 0 0 1 0 10h-3');

  // Logging.
  static const camera = NouriIconData('M4 8h3l2-3h6l2 3h3v11H4zM8.5 13a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0-7 0z');
  static const mic = NouriIconData('M12 3a3 3 0 0 1 3 3v5a3 3 0 0 1-6 0V6a3 3 0 0 1 3-3zM5 11a7 7 0 0 0 14 0M12 18v3');
  static const barcode = NouriIconData('M4 6v12M7.5 6v12M11 6v12M15 6v12M17.5 6v12M20 6v12');
  static const pencil = NouriIconData('M4 20h4L19 9l-4-4L4 16z');
  static const bowl = NouriIconData('M4 11h16a8 8 0 0 1-16 0z');
  static const waterDrop = NouriIconData(
    'M7 1.5c2.3 3 4.5 5.3 4.5 8.2a4.5 4.5 0 0 1-9 0C2.5 6.8 4.7 4.5 7 1.5z',
    viewBox: Size(14, 16),
  );

  // Information.
  static const info = NouriIconData('M3 12a9 9 0 1 0 18 0a9 9 0 1 0-18 0zM12 11v5M12 8v.5');
  static const home = NouriIconData('M4 11l8-7 8 7v9H4z');
  static const timer = NouriIconData('M4 13a8 8 0 1 0 16 0a8 8 0 1 0-16 0zM12 9v4l2.5 2M10 3h4');
  static const clock = NouriIconData('M12 4a8 8 0 1 0 0 16 8 8 0 0 0 0-16zM12 8v4l3 2');
  static const person = NouriIconData(
    'M5.8 8a3.2 3.2 0 1 0 6.4 0a3.2 3.2 0 1 0-6.4 0zM3.5 19c.8-3.2 3-4.8 5.5-4.8s4.7 1.6 5.5 4.8',
  );
  static const people = NouriIconData(
    'M5.8 8a3.2 3.2 0 1 0 6.4 0a3.2 3.2 0 1 0-6.4 0zM14.6 9.5a2.4 2.4 0 1 0 4.8 0a2.4 2.4 0 1 0-4.8 0z'
    'M3.5 19c.8-3.2 3-4.8 5.5-4.8s4.7 1.6 5.5 4.8M15 14.6c2.6-.4 4.6.9 5.4 3.9',
  );
  static const document = NouriIconData('M6 3h9l3 3v15H6zM9 11h6M9 15h6');

  // Safety.
  static const phone = NouriIconData(
    'M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2z',
  );
  static const warning = NouriIconData('M12 3l9.5 17h-19zM12 10v4M12 17v.5');
  static const heart = NouriIconData('M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.6-7 10-7 10z');
}

/// Draws a [NouriIconData] as a stroked line icon (or filled, for the water drop).
///
/// SVG defaults apply: butt caps and miter joins. The tab bar and the Add
/// button use [round] caps and joins, as in the mockup.
class NouriIcon extends StatelessWidget {
  const NouriIcon(
    this.icon, {
    super.key,
    this.size = 20,
    this.color = NouriColors.ink,
    this.strokeWidth = 2,
    this.round = false,
    this.fill,
  });

  final NouriIconData icon;

  /// Width in px; the height follows the icon's aspect ratio.
  final double size;
  final Color color;

  /// Stroke width in the icon's own units (as in the SVG).
  final double strokeWidth;
  final bool round;

  /// Fill colour, for solid icons such as the full water drop.
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    final box = icon.viewBox;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(size, size * box.height / box.width),
        painter: _IconPainter(icon, color, strokeWidth, round, fill),
      ),
    );
  }
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.icon, this.color, this.strokeWidth, this.round, this.fill);

  final NouriIconData icon;
  final Color color;
  final double strokeWidth;
  final bool round;
  final Color? fill;

  static final _cache = <String, Path>{};

  @override
  void paint(Canvas canvas, Size size) {
    final path = _cache.putIfAbsent(icon.path, () => parseSvgPathData(icon.path));
    canvas.scale(size.width / icon.viewBox.width);
    if (fill case final fillColor?) {
      canvas.drawPath(path, Paint()..color = fillColor);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = color
        ..strokeWidth = strokeWidth
        ..strokeCap = round ? StrokeCap.round : StrokeCap.butt
        ..strokeJoin = round ? StrokeJoin.round : StrokeJoin.miter
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.icon != icon ||
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.round != round ||
      old.fill != fill;
}

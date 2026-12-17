// The illustration library (docs/design/v2/A/img-library), pre-rendered to
// WebP at 1x/2x/3x by tool/render_illustrations.mjs because the SVGs use
// filters that flutter_svg cannot draw.
import 'package:flutter/widgets.dart';

import 'drawn_pictures.g.dart';
import 'tokens.dart';

/// A picture file and its focal point: a [Picture] of the original library,
/// or a [DrawnPicture] made by the generator in tool/pictures/ (phase 3c).
abstract interface class PictureSource {
  /// The asset path (resolution-aware: 2.0x/ and 3.0x/ variants sit beside it).
  String get asset;

  /// The focal point as a Flutter [Alignment] (CSS `object-position`).
  Alignment get focus;
}

/// A drawing made by the generator (tool/pictures/, phase 3c) in the
/// library's style: one per recipe (file named by the recipe id, so a dish
/// never gets another dish's picture) and one per shopping class.
class DrawnPicture implements PictureSource {
  const DrawnPicture(this.asset, [this.focalX = 0.5, this.focalY = 0.5]);

  /// The drawing of the recipe [id], or null when it has none yet.
  static DrawnPicture? dish(String id) => switch (drawnDishes[id]) {
    (final x, final y) => DrawnPicture('assets/pictures/dish/$id.webp', x, y),
    null => null,
  };

  /// The drawing of the shopping class [id], or null when it has none yet.
  static DrawnPicture? shop(String id) =>
      drawnShopClasses.contains(id) ? DrawnPicture('assets/pictures/shop/$id.webp') : null;

  @override
  final String asset;
  final double focalX;
  final double focalY;

  @override
  Alignment get focus => Alignment(focalX * 2 - 1, focalY * 2 - 1);
}

/// One picture of the library, with its focal point from INDEX.md.
enum Picture implements PictureSource {
  // Dishes (square, opaque).
  ciorbaBurta('ciorba-burta', 0.47, 0.53),
  sarmaleMamaliga('sarmale-mamaliga', 0.43, 0.45),
  fasoleTocanita('fasole-tocanita', 0.47, 0.51),
  pastravLegume('pastrav-legume', 0.52, 0.48),
  salataVinete('salata-vinete', 0.48, 0.47),
  ovazIaurtFructe('ovaz-iaurt-fructe', 0.46, 0.53),
  omletaLegume('omleta-legume', 0.47, 0.51),
  papanasi('papanasi', 0.49, 0.55),
  supaCrema('supa-crema', 0.46, 0.53),
  puiOrez('pui-orez', 0.45, 0.55),
  zacuscaPaine('zacusca-paine', 0.50, 0.57),

  // Groceries (square, transparent).
  oua('oua'),
  lapte('lapte'),
  paine('paine'),
  mere('mere'),
  rosii('rosii'),
  ceapa('ceapa'),
  orez('orez'),
  iaurt('iaurt'),
  branza('branza'),
  ulei('ulei');

  const Picture(this.id, [this.focalX = 0.5, this.focalY = 0.5]);

  /// File stem, also used as the id in engine data (`Dish.picture`).
  final String id;

  /// Focal point as a fraction of width and height (CSS `object-position`).
  final double focalX;
  final double focalY;

  @override
  String get asset => 'assets/img/$id.webp';

  /// The focal point as a Flutter [Alignment]. For `BoxFit.cover` this is
  /// exactly CSS `object-position: x% y%`.
  @override
  Alignment get focus => Alignment(focalX * 2 - 1, focalY * 2 - 1);

  static final _byId = {for (final p in values) p.id: p};

  /// The picture for an id such as `fasole-tocanita`.
  static Picture byId(String id) => _byId[id] ?? (throw ArgumentError.value(id, 'id', 'No such picture'));

  /// The picture for [id], or null when the library has none (a recipe
  /// whose illustration is not drawn yet, 0011 point 2).
  static Picture? tryById(String id) => _byId[id];
}

/// A library picture filling its box (`object-fit: cover`) around its focal
/// point. Decorative: pictures carry no semantics; the text next to them does.
class Illustration extends StatelessWidget {
  const Illustration(
    Picture this.picture, {
    super.key,
    this.fit = BoxFit.cover,
    this.alignment,
    this.zoom = 1,
    this.zoomOrigin = Alignment.center,
    this.borderRadius = BorderRadius.zero,
    this.background = NouriColors.imageWell,
  });

  const Illustration._(
    this.picture, {
    super.key,
    this.fit = BoxFit.cover,
    this.alignment,
    this.zoom = 1,
    this.zoomOrigin = Alignment.center,
    this.borderRadius = BorderRadius.zero,
    this.background = NouriColors.imageWell,
  });

  /// The picture for a dish or grocery id: a library id such as
  /// `fasole-tocanita`, a recipe id (its own drawing), or a shopping class id
  /// (its product drawing), in that order. An id with no picture gets the
  /// neutral placeholder: an empty plate in the library's ink, never another
  /// dish's picture (0011 point 2; research/behaviour/15-food-images.md).
  Illustration.id(
    String id, {
    Key? key,
    BoxFit fit = BoxFit.cover,
    Alignment? alignment,
    double zoom = 1,
    Alignment zoomOrigin = Alignment.center,
    BorderRadius borderRadius = BorderRadius.zero,
    Color background = NouriColors.imageWell,
  }) : this._(
         Picture.tryById(id) ?? DrawnPicture.dish(id) ?? DrawnPicture.shop(id),
         key: key,
         fit: fit,
         alignment: alignment,
         zoom: zoom,
         zoomOrigin: zoomOrigin,
         borderRadius: borderRadius,
         background: background,
       );

  /// Null draws the placeholder.
  final PictureSource? picture;
  final BoxFit fit;

  /// Overrides the focal point; the mockup centres some thumbnails.
  final Alignment? alignment;

  /// Crops in on the picture (CSS `transform: scale()` with `transform-origin`).
  final double zoom;
  final Alignment zoomOrigin;
  final BorderRadius borderRadius;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final picture = this.picture;
    if (picture == null) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: const ColoredBox(
          color: NouriColors.imageWell,
          child: CustomPaint(painter: _PlatePainter(), child: SizedBox.expand()),
        ),
      );
    }
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return ClipRRect(
      borderRadius: borderRadius,
      child: ColoredBox(
        color: background,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final edge = constraints.biggest.longestSide;
            // Decode only as many pixels as the box shows (square pictures).
            final cacheEdge = edge.isFinite ? (edge * zoom * dpr).ceil() : null;
            Widget image = Image(
              image: ResizeImage.resizeIfNeeded(cacheEdge, cacheEdge, AssetImage(picture.asset)),
              fit: fit,
              alignment: alignment ?? picture.focus,
              width: constraints.maxWidth,
              height: constraints.maxHeight,
              excludeFromSemantics: true,
              gaplessPlayback: true,
            );
            if (zoom != 1) {
              image = Transform.scale(scale: zoom, alignment: zoomOrigin, child: image);
            }
            return image;
          },
        ),
      ),
    );
  }
}

/// The placeholder for a dish without its drawing: an empty plate seen from
/// above, rim and well in thin lines of the library's warm outline colour,
/// sized to the box. Neutral on purpose: it shows that a picture is missing
/// and never suggests a dish.
class _PlatePainter extends CustomPainter {
  const _PlatePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = size.shortestSide * 0.3;
    if (radius <= 0) return;
    final stroke = (size.shortestSide / 120).clamp(1.0, 2.5);
    canvas.drawCircle(centre, radius, Paint()..color = NouriColors.fillThumb);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = NouriColors.outline;
    canvas.drawCircle(centre, radius, line);
    canvas.drawCircle(centre, radius * 0.66, line);
  }

  @override
  bool shouldRepaint(_PlatePainter oldDelegate) => false;
}

// The illustration library (docs/design/v2/A/img-library), pre-rendered to
// WebP at 1x/2x/3x by tool/render_illustrations.mjs because the SVGs use
// filters that flutter_svg cannot draw.
import 'package:flutter/widgets.dart';

import 'tokens.dart';

/// One picture of the library, with its focal point from INDEX.md.
enum Picture {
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

  String get asset => 'assets/img/$id.webp';

  /// The focal point as a Flutter [Alignment]. For `BoxFit.cover` this is
  /// exactly CSS `object-position: x% y%`.
  Alignment get focus => Alignment(focalX * 2 - 1, focalY * 2 - 1);

  static final _byId = {for (final p in values) p.id: p};

  /// The picture for an id such as `fasole-tocanita`.
  static Picture byId(String id) =>
      _byId[id] ?? (throw ArgumentError.value(id, 'id', 'No such picture'));
}

/// A library picture filling its box (`object-fit: cover`) around its focal
/// point. Decorative: pictures carry no semantics; the text next to them does.
class Illustration extends StatelessWidget {
  const Illustration(
    this.picture, {
    super.key,
    this.fit = BoxFit.cover,
    this.alignment,
    this.zoom = 1,
    this.zoomOrigin = Alignment.center,
    this.borderRadius = BorderRadius.zero,
    this.background = NouriColors.imageWell,
  });

  /// The picture for a dish or grocery id such as `fasole-tocanita`.
  Illustration.id(
    String id, {
    Key? key,
    BoxFit fit = BoxFit.cover,
    Alignment? alignment,
    double zoom = 1,
    Alignment zoomOrigin = Alignment.center,
    BorderRadius borderRadius = BorderRadius.zero,
    Color background = NouriColors.imageWell,
  }) : this(
          Picture.byId(id),
          key: key,
          fit: fit,
          alignment: alignment,
          zoom: zoom,
          zoomOrigin: zoomOrigin,
          borderRadius: borderRadius,
          background: background,
        );

  final Picture picture;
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

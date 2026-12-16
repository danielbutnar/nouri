import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/demo_shopping.dart';
import '../../../design/design.dart';

/// A line's picture in a rounded tile. Grocery pictures sit whole with 6 px
/// around them; dish pictures are cropped in on the ingredient
/// ([shopPictureCrops]).
class GroceryThumb extends StatelessWidget {
  const GroceryThumb({super.key, required this.line, required this.size, required this.background});

  final ShoppingLine line;
  final double size;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final crop = shopPictureCrops[line.id];
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(NouriRadius.small)),
      child: switch (crop) {
        (:final zoom, :final x, :final y) => Illustration.id(
          line.picture,
          alignment: Alignment.center,
          zoom: zoom,
          zoomOrigin: Alignment(x * 2 - 1, y * 2 - 1),
          background: Colors.transparent,
        ),
        null => Padding(
          padding: const EdgeInsets.all(NouriSpace.x6),
          child: Illustration.id(
            line.picture,
            fit: BoxFit.contain,
            alignment: Alignment.center,
            background: Colors.transparent,
          ),
        ),
      },
    );
  }
}

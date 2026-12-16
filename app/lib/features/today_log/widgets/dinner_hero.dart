import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// Tonight's dinner as a full-width picture that opens the recipe.
class DinnerHero extends StatelessWidget {
  const DinnerHero({
    super.key,
    required this.picture,
    required this.name,
    required this.meta,
    required this.onTap,
    this.example = false,
  });

  /// Illustration id of the dish.
  final String picture;
  final String name;

  /// "45 min · Easy · pot for 3".
  final String meta;
  final VoidCallback onTap;

  /// An example dish (no checked recipe yet): said in the eyebrow.
  final bool example;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 256,
      child: NouriTap(
        onTap: onTap,
        color: NouriColors.imageWell,
        semanticLabel: 'Tonight${example ? ', an example dish' : ''}: $name, $meta. Open the recipe',
        child: Stack(
          fit: StackFit.expand,
          children: [
            Illustration.id(picture),
            const DecoratedBox(decoration: BoxDecoration(gradient: NouriColors.heroShade)),
            const Positioned(top: 16, right: NouriSpace.gutter, child: _RecipeTag()),
            Positioned(
              left: NouriSpace.gutter,
              right: NouriSpace.gutter,
              bottom: NouriSpace.x20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: NouriSpace.x4,
                children: [
                  Text(
                    (example ? 'Tonight · example dinner at 19:00' : 'Tonight · dinner at 19:00').toUpperCase(),
                    style: NouriText.eyebrow.inButton.copyWith(color: NouriColors.onPicture),
                  ),
                  Text(name, style: NouriText.display.copyWith(letterSpacing: 0, color: NouriColors.surface)),
                  Text(meta, style: NouriText.caption.inButton.copyWith(color: NouriColors.onPicture)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecipeTag extends StatelessWidget {
  const _RecipeTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x12),
      decoration: BoxDecoration(color: NouriColors.floatingSurface, borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: NouriSpace.x6,
        children: [
          Text('Recipe', style: NouriText.captionStrong),
          const NouriIcon(NouriIcons.chevronRight, size: 14),
        ],
      ),
    );
  }
}

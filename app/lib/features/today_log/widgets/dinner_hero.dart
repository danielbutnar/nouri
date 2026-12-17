import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// Today's main meal (tonight's dinner, or lunch when the person moved the
/// main meal there) as a full-width picture that opens the recipe.
class DinnerHero extends StatelessWidget {
  const DinnerHero({
    super.key,
    required this.picture,
    required this.name,
    required this.meta,
    required this.onTap,
    this.example = false,
    this.lunch = false,
    this.time = '19:00',
    this.romanian = false,
  });

  /// The app's language is Romanian.
  final bool romanian;

  /// The main meal is at lunch: "Today · lunch at 13:00", not "Tonight".
  final bool lunch;

  /// Local clock time of the meal, "HH:mm"; empty when unknown.
  final String time;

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
        semanticLabel: romanian
            ? '${lunch ? 'Prânzul de azi' : 'Diseară'}${example ? ', un fel de exemplu' : ''}: $name, $meta. '
                  'Deschide rețeta'
            : '${lunch ? 'Lunch today' : 'Tonight'}${example ? ', an example dish' : ''}: $name, $meta. Open the recipe',
        child: Stack(
          fit: StackFit.expand,
          children: [
            Illustration.id(picture),
            const DecoratedBox(decoration: BoxDecoration(gradient: NouriColors.heroShade)),
            Positioned(
              top: 16,
              right: NouriSpace.gutter,
              child: _RecipeTag(romanian: romanian),
            ),
            Positioned(
              left: NouriSpace.gutter,
              right: NouriSpace.gutter,
              bottom: NouriSpace.x20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: NouriSpace.x4,
                children: [
                  Text(
                    _eyebrow.toUpperCase(),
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

extension on DinnerHero {
  String get _eyebrow {
    if (romanian) {
      final meal = '${lunch ? 'prânz' : 'cină'}${example ? ' de exemplu' : ''}${time.isEmpty ? '' : ' la $time'}';
      return '${lunch ? 'Azi' : 'Diseară'} · $meal';
    }
    final meal = '${example ? 'example ' : ''}${lunch ? 'lunch' : 'dinner'}${time.isEmpty ? '' : ' at $time'}';
    return '${lunch ? 'Today' : 'Tonight'} · $meal';
  }
}

class _RecipeTag extends StatelessWidget {
  const _RecipeTag({this.romanian = false});

  final bool romanian;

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
          Text(romanian ? 'Rețetă' : 'Recipe', style: NouriText.captionStrong),
          const NouriIcon(NouriIcons.chevronRight, size: 14),
        ],
      ),
    );
  }
}

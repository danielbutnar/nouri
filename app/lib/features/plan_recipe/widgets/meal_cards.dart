import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../plan_copy.dart' show slotName;
import '../recipe_format.dart';
import 'button_eyebrow.dart';

/// What a plan card shows about one meal.
class PlannedMeal {
  const PlannedMeal({
    required this.meal,
    required this.dish,
    required this.leftover,
    this.portion,
    this.romanian = false,
  });

  final Meal meal;
  final Dish dish;

  /// "1¼ portions for you" when the plan raised the person's portion
  /// (`ownPortionText`); null otherwise.
  final String? portion;

  /// The dish line: time and level, and the plan's portion when it moved.
  String get meta => portion == null ? dishMeta(dish) : '${dishMeta(dish)} · $portion';

  /// Last night's dinner again; the card says so instead of the dish line.
  final bool leftover;

  /// "Lunch · 13:00", "Prânzul · 13:00": in the app's language, as the
  /// free meal's card beside it.
  String get eyebrow => '${slotName(meal.slot, romanian: romanian)} · ${meal.time}';

  /// The app's language is Română: the dish line is the recipe's Romanian
  /// subtitle (the dish name is Romanian in every language).
  final bool romanian;

  String get subtitle => leftover ? 'Leftovers from last night' : dish.subtitleFor(romanian: romanian);
}

final _subtitleStyle = NouriText.caption.inButton.copyWith(color: NouriColors.textMuted);
final _metaStyle = NouriText.captionStrong.inButton.copyWith(color: NouriColors.textSecondary);

/// The day's main meal: a 208 px picture over the dish, with Swap on top.
class FeaturedMealCard extends StatelessWidget {
  const FeaturedMealCard({super.key, required this.item, required this.onOpen, required this.onSwap});

  final PlannedMeal item;
  final VoidCallback onOpen;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NouriCard(
          onTap: onOpen,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: 208, child: Illustration.id(item.dish.picture)),
              Padding(
                padding: const EdgeInsets.all(NouriSpace.x16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: NouriSpace.x4,
                  children: [
                    ButtonEyebrow(item.eyebrow),
                    Text(item.dish.name, style: NouriText.title),
                    Text(item.subtitle, style: _subtitleStyle),
                    Text(item.meta, style: _metaStyle),
                  ],
                ),
              ),
            ],
          ),
        ),
        Positioned(
          top: NouriSpace.x12,
          right: NouriSpace.x12,
          child: NouriPill(
            style: NouriPillStyle.floating,
            padding: const EdgeInsets.only(left: 12, right: 16),
            leadingIcon: NouriIcons.swap,
            label: const Text('Swap'),
            onPressed: onSwap,
          ),
        ),
      ],
    );
  }
}

/// A smaller meal: an 88 px picture beside the dish, and a round Swap button.
class MealRowCard extends StatelessWidget {
  const MealRowCard({super.key, required this.item, required this.onOpen, required this.onSwap});

  final PlannedMeal item;
  final VoidCallback onOpen;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    return NouriCard(
      padding: const EdgeInsets.only(right: NouriSpace.x8),
      child: Row(
        children: [
          Expanded(
            child: NouriTap(
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.all(NouriSpace.x12),
                child: Row(
                  spacing: NouriSpace.x16,
                  children: [
                    SizedBox.square(
                      dimension: 88,
                      child: Illustration.id(item.dish.picture, borderRadius: BorderRadius.circular(NouriRadius.thumb)),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: NouriSpace.x2,
                        children: [
                          ButtonEyebrow(item.eyebrow),
                          Text(item.dish.name, style: NouriText.bodyStrong.inButton),
                          Text(item.subtitle, style: _subtitleStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text(item.meta, style: _metaStyle),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          NouriIconButton(
            icon: NouriIcons.swap,
            iconSize: 18,
            strokeWidth: 1.8,
            style: NouriIconButtonStyle.outlined,
            semanticLabel: 'Swap ${slotLabel(item.meal.slot).toLowerCase()}',
            onPressed: onSwap,
          ),
        ],
      ),
    );
  }
}

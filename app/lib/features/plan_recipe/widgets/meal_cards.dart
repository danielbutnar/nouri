import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../recipe_format.dart';

/// What a plan card shows about one meal.
class PlannedMeal {
  const PlannedMeal({required this.meal, required this.dish, required this.leftover});

  final Meal meal;
  final Dish dish;

  /// Last night's dinner again; the card says so instead of the dish line.
  final bool leftover;

  String get eyebrow => '${slotLabel(meal.slot)} · ${meal.time}';

  String get subtitle => leftover ? 'Leftovers from last night' : dish.subtitle;
}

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
                    Eyebrow(item.eyebrow),
                    Text(item.dish.name, style: NouriText.title),
                    Text(item.subtitle, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
                    Text(
                      dishMeta(item.dish),
                      style: NouriText.captionStrong.copyWith(color: NouriColors.textSecondary),
                    ),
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
    final muted = NouriText.caption.copyWith(color: NouriColors.textMuted);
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
                          Eyebrow(item.eyebrow),
                          Text(item.dish.name, style: NouriText.bodyStrong),
                          Text(item.subtitle, style: muted, maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text(
                            dishMeta(item.dish),
                            style: NouriText.captionStrong.copyWith(color: NouriColors.textSecondary),
                          ),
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

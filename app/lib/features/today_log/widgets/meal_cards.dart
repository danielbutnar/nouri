import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/format.dart';
import '../../../design/design.dart';
import '../log_demo.dart';

/// A logged meal on Today: picture, eyebrow, name and meta. Tapping the row
/// opens its ranges one tap down (0011 point 5).
class MealCard extends StatelessWidget {
  const MealCard({
    super.key,
    required this.picture,
    required this.eyebrow,
    required this.name,
    required this.meta,
    required this.expanded,
    required this.onToggle,
    required this.details,
    this.tag,
  });

  final String picture;
  final String eyebrow;
  final String name;
  final String meta;
  final bool expanded;
  final VoidCallback onToggle;

  /// Shown under a divider while [expanded].
  final Widget details;

  /// A small tag after the eyebrow ("Just added").
  final String? tag;

  @override
  Widget build(BuildContext context) {
    return NouriCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            expanded: expanded,
            child: NouriTap(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
                child: Row(
                  spacing: NouriSpace.x16,
                  children: [
                    SizedBox.square(
                      dimension: 72,
                      child: Illustration.id(picture, borderRadius: BorderRadius.circular(NouriRadius.thumb)),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: NouriSpace.x2,
                        children: [
                          Row(
                            spacing: NouriSpace.x8,
                            children: [
                              Text(
                                eyebrow.toUpperCase(),
                                style: NouriText.eyebrow.inButton.copyWith(color: NouriColors.textMuted),
                              ),
                              if (tag case final text?) _InlineTag(text),
                            ],
                          ),
                          Text(name, style: NouriText.bodyStrong.inButton),
                          Text(meta, style: NouriText.caption.inButton.copyWith(color: NouriColors.textMuted)),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: expanded ? 0.5 : 0,
                      duration: NouriDurations.short,
                      child: const NouriIcon(NouriIcons.chevronDown, color: NouriColors.textMuted, strokeWidth: 1.75),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const CardDivider(),
                  Padding(
                    padding: const EdgeInsets.only(top: NouriSpace.x12, bottom: NouriSpace.x16),
                    child: details,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// "Just added": an olive tag on the eyebrow line (line height of a button).
class _InlineTag extends StatelessWidget {
  const _InlineTag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: NouriColors.oliveTint, borderRadius: BorderRadius.circular(NouriRadius.tag)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x8),
        child: Text(text, style: NouriText.tag.inButton.copyWith(color: NouriColors.oliveDeep)),
      ),
    );
  }
}

/// A meal's details with "More than planned?" under them (audit X3): the
/// person starts the lapse flow, never Nouri.
class MealDetails extends StatelessWidget {
  const MealDetails({super.key, required this.child, required this.onMoreThanPlanned});

  final Widget child;
  final VoidCallback onMoreThanPlanned;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: NouriSpace.x4,
    children: [
      child,
      Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(
          height: NouriSize.touch,
          child: NouriTap(
            onTap: onMoreThanPlanned,
            child: Center(
              widthFactor: 1,
              child: Text('More than planned?', style: NouriText.label.copyWith(color: NouriColors.paprikaText)),
            ),
          ),
        ),
      ),
    ],
  );
}

/// Energy and protein as two range pills, with a note under them. Without
/// pills when numbers are off (0002 #3) or when the dish's numbers have no
/// source: then the note says so plainly, and says why. An example dish
/// (mockup numbers) is labelled as one; a checked recipe whose numbers are
/// not known (an ingredient without a value in the food table), or a dish
/// that has left the catalogue, is "Not known yet", as on the recipe screen.
class RangeDetails extends StatelessWidget {
  const RangeDetails({
    super.key,
    required this.ranges,
    required this.example,
    required this.note,
    this.numbersShown = true,
    this.romanian = false,
  });

  /// The app's language is Romanian (the phase-3 "Not known yet" line).
  final bool romanian;

  /// Already rounded by the engine; null when they have no source.
  final NutrientRanges? ranges;

  /// The dish is an example dish ([Dish.isExample]), not a checked recipe.
  final bool example;
  final String note;
  final bool numbersShown;

  static String _range(NumberRange range, String unit) =>
      '${formatDecimal(range.min)}–${formatDecimal(range.max)} $unit';

  @override
  Widget build(BuildContext context) {
    final ranges = this.ranges;
    final style = NouriText.caption.copyWith(color: NouriColors.textMuted);
    if (!numbersShown) {
      return Text('Numbers are off. Nouri will describe meals in words once its recipes are checked.', style: style);
    }
    if (ranges == null) {
      return Text(
        example
            ? "Example dish: its numbers have no checked source yet, so Nouri doesn't show them."
            : romanian
            ? 'Necunoscut încă: Nouri nu are cifre complete pentru acest fel, așa că nu arată un interval.'
            : "Not known yet: Nouri has no complete numbers for this dish, so it doesn't show a range.",
        style: style,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: NouriSpace.x8,
      children: [
        Row(
          spacing: NouriSpace.x8,
          children: [
            NouriTag(_range(ranges.kcal, 'kcal'), style: TagStyle.value),
            NouriTag(_range(ranges.proteinGrams, 'g protein'), style: TagStyle.value),
          ],
        ),
        Text(note, style: style),
      ],
    );
  }
}

/// A meal slot with nothing logged yet: a dashed card with three equal
/// ways on (research/behaviour/02 S2, the capture ladder): a photo, Add
/// (usuals, voice, barcode, typing) or Skip, which clears the card without
/// comment. Neutral words: nothing reads as a pending task (0013 Q2).
class EmptyMealCard extends StatelessWidget {
  const EmptyMealCard({
    super.key,
    required this.eyebrow,
    required this.onPhoto,
    required this.onAdd,
    required this.onSkip,
  });

  final String eyebrow;
  final VoidCallback onPhoto;
  final VoidCallback onAdd;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return NouriDashedCard(
      padding: const EdgeInsets.all(NouriSpace.x12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x12,
        children: [
          Row(
            spacing: NouriSpace.x16,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: NouriColors.fillMuted,
                  borderRadius: BorderRadius.circular(NouriRadius.thumb),
                ),
                alignment: Alignment.center,
                child: const NouriIcon(NouriIcons.camera, size: 24, strokeWidth: 1.6, color: NouriColors.textMuted),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: NouriSpace.x2,
                  children: [
                    Eyebrow(eyebrow),
                    Text(
                      'Add it if you like. A photo is enough.',
                      style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            spacing: NouriSpace.x8,
            children: [
              Expanded(
                child: NouriButton(label: 'Photo', onPressed: onPhoto, size: NouriButtonSize.small, expand: true),
              ),
              Expanded(
                child: NouriButton(
                  label: 'Add',
                  variant: NouriButtonVariant.secondary,
                  onPressed: onAdd,
                  size: NouriButtonSize.small,
                  expand: true,
                ),
              ),
              Expanded(
                child: NouriButton(
                  label: 'Skip',
                  variant: NouriButtonVariant.secondary,
                  onPressed: onSkip,
                  size: NouriButtonSize.small,
                  expand: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Snacks and small items added today, one row each.
class ExtrasCard extends StatelessWidget {
  const ExtrasCard({super.key, required this.items, this.romanian = false});

  final List<LoggedItem> items;

  /// Side names in Romanian.
  final bool romanian;

  @override
  Widget build(BuildContext context) {
    return NouriCard(
      padding: const EdgeInsets.symmetric(vertical: NouriSpace.x8, horizontal: NouriSpace.x16),
      child: Column(
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: NouriSpace.x8),
              child: Row(
                spacing: NouriSpace.x12,
                children: [
                  SizedBox.square(
                    dimension: 40,
                    child: Illustration.id(
                      item.picture,
                      background: NouriColors.paper,
                      borderRadius: BorderRadius.circular(NouriRadius.image),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, style: NouriText.bodyStrong),
                        // A photo's sides, kept with it (audit pre-pass BC-8).
                        if (item.sides.isNotEmpty)
                          Text(
                            '${romanian ? 'cu' : 'with'} ${sideNames(item.sides, romanian: romanian).join(', ')}',
                            style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                          ),
                      ],
                    ),
                  ),
                  Text('Snack · ${item.time}', style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// The sheet for one food or group: like, dislike or avoid (avoid asks why),
// and the sheet for one allergen on the avoid list. Every choice applies at
// once and can be undone from the bar on the page.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../chat_me/widgets/sheets.dart';
import '../food_copy.dart';
import '../food_prefs_state.dart';

/// Opens the choice sheet for [id]. With [startWithAvoid] (from the avoid
/// list) it opens on "Avoid", asking why.
Future<void> showFoodChoiceSheet(
  BuildContext context,
  String id, {
  bool startWithAvoid = false,
  VoidCallback? onBrowse,
}) => showNouriSheet(context, FoodChoiceSheet(id: id, startWithAvoid: startWithAvoid, onBrowse: onBrowse));

Future<void> showAllergenSheet(BuildContext context, Allergen allergen) =>
    showNouriSheet(context, AllergenSheet(allergen: allergen));

class FoodChoiceSheet extends ConsumerStatefulWidget {
  const FoodChoiceSheet({super.key, required this.id, this.startWithAvoid = false, this.onBrowse});

  final String id;
  final bool startWithAvoid;

  /// For a group: opens its list of foods ("See the 41 foods").
  final VoidCallback? onBrowse;

  @override
  ConsumerState<FoodChoiceSheet> createState() => _FoodChoiceSheetState();
}

class _FoodChoiceSheetState extends ConsumerState<FoodChoiceSheet> {
  /// "Avoid" tapped, waiting for a reason.
  late bool _askingWhy = widget.startWithAvoid;

  @override
  Widget build(BuildContext context) {
    final taxonomy = ref.watch(foodTaxonomyProvider);
    final preferences = ref.watch(foodPreferencesProvider);
    final controller = ref.read(foodPreferencesProvider.notifier);
    final node = taxonomy[widget.id];
    final own = preferences.foods[widget.id];
    final resolved = taxonomy.resolve(widget.id, preferences);
    final count = taxonomy.items(widget.id).length;
    final shown = _askingWhy ? FoodChoice.avoid : own?.choice;
    final path = taxonomy.path(widget.id).map((n) => n.nameRo).join(' › ');
    final subtitle = [?englishGloss(node), if (path.isNotEmpty) path].join(' · ');

    void set(FoodMark? mark) {
      final label = mark == null
          ? '${node.nameRo}: cleared'
          : '${node.nameRo}: ${choicePast[mark.choice]}${mark.reason == null ? '' : ' (${reasonLabels[mark.reason]!.toLowerCase()})'}';
      controller.setFood(widget.id, mark, label: label);
    }

    final note = inheritedNote(taxonomy, widget.id, resolved);
    // An avoid from an allergen, a group above or what the food is made of
    // is a hard rule: a choice here cannot lift it (engine resolve()).
    final locked = resolved.choice == FoodChoice.avoid && resolved.fromFood != widget.id;
    // "Avoid" tapped but no reason picked yet: nothing is saved, so say so
    // and don't offer "Done" as if it were.
    final pending = shown == FoodChoice.avoid && own?.choice != FoodChoice.avoid;
    return NouriSheet(
      title: node.nameRo,
      subtitle: subtitle.isEmpty ? null : subtitle,
      children: [
        if (node.isGroup)
          Text(
            own?.choice == FoodChoice.avoid
                ? 'Covers all $count foods in ${node.nameRo}, and dishes made with them.'
                : 'Covers all $count foods in ${node.nameRo}. You can still choose single ones differently.',
            style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
          ),
        if (note != null)
          _Note(
            locked
                ? '$note. It stays avoided while that is on your avoid list.'
                : '$note. A choice here is just for ${node.nameRo}.',
          ),
        Wrap(
          spacing: NouriSpace.x8,
          runSpacing: NouriSpace.x8,
          children: [
            for (final choice in FoodChoice.values)
              NouriChoiceChip(
                label: choiceLabels[choice]!,
                selected: shown == choice,
                onTap: () {
                  if (choice == FoodChoice.avoid) {
                    setState(() => _askingWhy = true);
                  } else {
                    setState(() => _askingWhy = false);
                    set(own?.choice == choice ? null : FoodMark(choice));
                  }
                },
              ),
          ],
        ),
        if (shown != null)
          Text(
            locked && shown != FoodChoice.avoid
                ? 'Saved for when that is off your avoid list. Until then Nouri never plans it.'
                : choiceEffects[shown]!,
            style: NouriText.caption.copyWith(color: NouriColors.textMuted),
          ),
        if (shown == FoodChoice.avoid) ...[
          const Eyebrow('Why do you avoid it?'),
          _ReasonChips(
            selected: own?.choice == FoodChoice.avoid ? own!.reason : null,
            onPick: (reason) => set(FoodMark.avoid(reason)),
          ),
          if (pending)
            Text(
              'Pick a reason to add it to your avoid list.',
              style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
            ),
        ],
        Row(
          spacing: NouriSpace.x12,
          children: [
            if (own != null || widget.onBrowse != null)
              Expanded(
                child: own != null
                    ? NouriButton(
                        label: 'No preference',
                        variant: NouriButtonVariant.secondary,
                        expand: true,
                        onPressed: () {
                          setState(() => _askingWhy = false);
                          set(null);
                        },
                      )
                    : NouriButton(
                        label: 'See the $count foods',
                        variant: NouriButtonVariant.secondary,
                        expand: true,
                        onPressed: () {
                          Navigator.of(context).pop();
                          widget.onBrowse!();
                        },
                      ),
              ),
            Expanded(
              child: NouriButton(
                label: pending ? 'Not now' : 'Done',
                variant: pending ? NouriButtonVariant.secondary : NouriButtonVariant.primary,
                expand: true,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One allergen on the avoid list: why it is avoided, or not avoided.
class AllergenSheet extends ConsumerWidget {
  const AllergenSheet({super.key, required this.allergen});

  final Allergen allergen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taxonomy = ref.watch(foodTaxonomyProvider);
    final reason = ref.watch(foodPreferencesProvider.select((p) => p.allergens[allergen]));
    final controller = ref.read(foodPreferencesProvider.notifier);
    final examples = taxonomy.itemsWith(allergen).take(6).map((id) => taxonomy[id].nameRo.toLowerCase());
    final total = taxonomy.itemsWith(allergen).length;
    return NouriSheet(
      title: allergen.nameEn,
      subtitle: allergen.isEu14
          ? '${allergen.nameRo} · one of the 14 EU allergens'
          : '${allergen.nameRo} · not one of the 14 EU allergens',
      children: [
        Text(
          'Covers $total foods in Nouri\'s list, such as ${examples.join(', ')}.',
          style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
        ),
        const Eyebrow('Why do you avoid it?'),
        _ReasonChips(
          selected: reason,
          onPick: (picked) => controller.setAllergen(
            allergen,
            picked,
            label: '${allergen.shortName}: avoided (${reasonLabels[picked]!.toLowerCase()})',
          ),
        ),
        Text(choiceEffects[FoodChoice.avoid]!, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
        Row(
          spacing: NouriSpace.x12,
          children: [
            if (reason != null)
              Expanded(
                child: NouriButton(
                  label: 'Not avoiding',
                  variant: NouriButtonVariant.secondary,
                  expand: true,
                  onPressed: () =>
                      controller.setAllergen(allergen, null, label: '${allergen.shortName}: no longer avoided'),
                ),
              ),
            Expanded(
              child: NouriButton(label: 'Done', expand: true, onPressed: () => Navigator.of(context).maybePop()),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReasonChips extends StatelessWidget {
  const _ReasonChips({required this.selected, required this.onPick});

  final AvoidReason? selected;
  final ValueChanged<AvoidReason> onPick;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: NouriSpace.x8,
    runSpacing: NouriSpace.x8,
    children: [
      for (final reason in AvoidReason.values)
        NouriChoiceChip(
          label: reasonLabels[reason]!,
          tone: ChipTone.paprika,
          selected: selected == reason,
          onTap: () => onPick(reason),
        ),
    ],
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: NouriColors.fillMuted, borderRadius: BorderRadius.circular(NouriRadius.medium)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12, horizontal: NouriSpace.x16),
      child: Text(text, style: NouriText.caption.copyWith(color: NouriColors.textNote)),
    ),
  );
}

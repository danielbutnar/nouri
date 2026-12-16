import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../../router.dart';
import 'plan_state.dart';
import 'recipe_format.dart';
import 'widgets/day_strip.dart';
import 'widgets/meal_cards.dart';
import 'widgets/shopping_card.dart';

/// The Plan tab: the plan's dates, a day strip and the selected day's meals.
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(planProvider);
    final selected = ref.watch(planSettingsProvider.select((s) => s.selectedDay));
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        ScreenHeader(
          eyebrow: '${formatShortDate(plan.first.date)} – ${formatShortDate(plan.last.date)}',
          title: 'Your plan',
          trailingPlacement: HeaderTrailing.besideTitle,
          trailing: _LengthButton(length: plan.length),
        ),
        const SizedBox(height: NouriSpace.x24),
        DayStrip(days: plan, selected: selected, onSelect: ref.read(planSettingsProvider.notifier).select),
        const Padding(
          padding: EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
          child: PlanLegend(),
        ),
        // Every dish is an example until the recipe pipeline (0008) exists.
        if (ref.watch(repositoryProvider).dishes.values.any((d) => d.isExample))
          const Padding(
            padding: EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
            child: NouriNote(
              text:
                  "Example meals: Nouri's own checked recipes are still being written. These show how planning "
                  'works; their numbers are not shown.',
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, 0),
          child: _DaySection(plan: plan, index: selected),
        ),
        const SizedBox(height: NouriSpace.x32),
      ],
    );
  }
}

/// "7 days · Change": opens the plan length sheet.
class _LengthButton extends StatelessWidget {
  const _LengthButton({required this.length});

  final int length;

  @override
  Widget build(BuildContext context) {
    return NouriPill(
      style: NouriPillStyle.surface,
      padding: const EdgeInsets.only(left: 16, right: 12),
      trailingIcon: NouriIcons.chevronDown,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: NouriSpace.x6,
        children: [
          // The mockup's template renders the number as its own flex item,
          // so a 6 px gap, not a space, separates it from "days".
          Text('$length'),
          const Text('days'),
          Text('· Change', style: NouriText.label.copyWith(color: NouriColors.paprika)),
        ],
      ),
      onPressed: () => context.go(Routes.planLength),
    );
  }
}

/// One day: its date and status, the main meal large, then the others, and
/// the shopping card.
class _DaySection extends ConsumerWidget {
  const _DaySection({required this.plan, required this.index});

  final List<PlanDay> plan;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(repositoryProvider);
    final day = plan[index];
    final meals = [
      for (final slot in plannedSlots)
        if (day.meal(slot) case final meal?)
          PlannedMeal(meal: meal, dish: repository.dish(meal.dishId), leftover: isLeftover(plan, index, slot)),
    ];
    void open(PlannedMeal item) => context.push(Routes.recipe(item.dish.id));
    void swap(PlannedMeal item) => context.go(Routes.swap(index, item.meal.slot));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x12,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Semantics(header: true, child: Text(formatShortDate(day.date), style: NouriText.title)),
            day.fixed ? const NouriTag('Fixed') : const NouriTag('Draft', style: TagStyle.draft),
          ],
        ),
        for (final (position, item) in meals.indexed)
          if (position == 0)
            FeaturedMealCard(item: item, onOpen: () => open(item), onSwap: () => swap(item))
          else
            MealRowCard(item: item, onOpen: () => open(item), onSwap: () => swap(item)),
        if ([
              for (final slot in plannedSlots)
                if (day.meal(slot) == null) slot,
            ]
            case final open when open.isNotEmpty)
          _OpenSlots(slots: open),
        const Padding(
          padding: EdgeInsets.only(top: NouriSpace.x12),
          child: ShoppingCard(),
        ),
      ],
    );
  }
}

/// Slots of a day that food preferences left empty (no dish Nouri knows
/// fits): say so plainly, never show a refused dish, and offer the way to
/// the preferences (as Today's "Dinner is still open").
class _OpenSlots extends StatelessWidget {
  const _OpenSlots({required this.slots});

  final List<MealSlot> slots;

  @override
  Widget build(BuildContext context) {
    final names = slots.map((s) => slotLabel(s).toLowerCase()).toList();
    final listed = names.length == 1
        ? names.single
        : '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';
    final title = '${listed[0].toUpperCase()}${listed.substring(1)} ${names.length == 1 ? 'is' : 'are'} still open';
    return NouriDashedCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x8,
        children: [
          Text(title, style: NouriText.title),
          Text(
            "None of Nouri's dishes fit your food preferences yet. More recipes are coming.",
            style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
          ),
          NouriButton(
            label: 'Food preferences',
            variant: NouriButtonVariant.secondary,
            size: NouriButtonSize.small,
            onPressed: () => context.push(Routes.food),
          ),
        ],
      ),
    );
  }
}

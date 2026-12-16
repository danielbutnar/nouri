import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../../router.dart';
import 'plan_state.dart';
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
        const Padding(
          padding: EdgeInsets.only(top: NouriSpace.x12),
          child: ShoppingCard(),
        ),
      ],
    );
  }
}

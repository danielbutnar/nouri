import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../data/current_date.dart';
import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../onboarding/profile_state.dart';
import 'plan_copy.dart';
import 'plan_portions.dart';
import 'plan_state.dart';
import 'widgets/day_strip.dart';
import 'widgets/meal_cards.dart';
import 'widgets/shopping_card.dart';
import 'widgets/what_to_plan.dart';

export 'plan_copy.dart' show planMedicinesNote, planMedicinesNoteRo, realPlanNote, slotSupplyNote;

/// The Plan tab: the plan's dates, a day strip, what to plan and the
/// selected day's meals.
///
/// Behaviour evidence: 0013 Q2 and Q3 (one main meal a day, three cooking
/// days, the free days never a failure; the other main meal, breakfasts and
/// whole days one tap away on the What-to-plan card and never pushed: Mills
/// 2017, PMID 28818089; research/behaviour/02 on effort); the notes are honest
/// labels with no evidence of their own (plan_copy.dart).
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
        // On real data: which meals are planned (0013 Q2), changed here in
        // one tap (Daniel, 2026-12-17: "It shows only dinner").
        if (ref.watch(repositoryProvider).library != null)
          const Padding(
            padding: EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
            child: WhatToPlanCard(),
          ),
        // On real data: what the recipes are and how the week is planned.
        if (ref.watch(repositoryProvider).library != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
            child: NouriNote(text: realPlanNote(ref.watch(planMealsProvider), romanian: ref.watch(romanianProvider))),
          ),
        // Too few of Nouri's recipes fit a planned breakfast or second main
        // meal (a fast day, a vegan pattern, allergens): say so plainly,
        // rather than repeat one or leave it empty without a word, and never
        // fill it with another meal's dishes (0013 Q2).
        for (final supply in ref.watch(slotSupplyProvider))
          Padding(
            padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
            child: NouriNote(
              key: ValueKey('plan-supply-${supply.slot.name}'),
              text: slotSupplyNote(supply, romanian: ref.watch(romanianProvider)),
            ),
          ),
        // Medicines typed at setup are not yet planner rules (the 0007
        // medicine list is not in), so the plan says so to anyone who typed
        // one, instead of looking as if it had checked them (0003).
        if (ref.watch(repositoryProvider).library != null &&
            ref.watch(profileProvider.select((p) => p.medicines.isNotEmpty)))
          Padding(
            padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
            child: NouriNote(
              key: const ValueKey('plan-medicines-note'),
              text: ref.watch(romanianProvider) ? planMedicinesNoteRo : planMedicinesNote,
            ),
          ),
        // In the demo every dish is an example.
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
    // On real data the planner plans the main meal (0013 Q2: dinner, or
    // lunch in one tap) and breakfasts only when the person added them;
    // what is not planned is never shown as a gap.
    final slots = repository.library == null ? plannedSlots : ref.watch(planMealsProvider).slots;
    final meals = [
      for (final slot in slots)
        if (day.meal(slot) case final meal?)
          PlannedMeal(
            meal: meal,
            dish: repository.dish(meal.dishId),
            leftover: isLeftover(plan, index, slot),
            portion: ownPortionText(meal, ref.watch(planEatersProvider), romanian: ref.watch(romanianProvider)),
            romanian: ref.watch(romanianProvider),
          ),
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
        // A whole day (0013 Q2, opt-in) that is not counted as complete
        // (0003 part 4.2): the engine's words, no number, no "below".
        if (repository.library != null &&
            (ref.watch(planSettingsProvider.select((s) => s.belowFloor.contains(index))) ||
                ref.watch(planSettingsProvider.select((s) => s.floorNotModelled.contains(index)))))
          NouriNote(
            key: const ValueKey('plan-incomplete-day'),
            text: incompleteDayNote(
              notModelled: ref.watch(planSettingsProvider.select((s) => s.floorNotModelled.contains(index))),
              romanian: ref.watch(romanianProvider),
            ),
          ),
        // The main meal first (its large card, or its free card when it is
        // free, 0013 Q3), then the others in the order they are eaten, as on
        // Today and in the demo's week (UX review, 2026-12-17: a lunch as
        // the large card, then breakfast, then the free dinner read as a
        // muddle).
        for (final slot in [slots.first, ...slots.skip(1).toList()..sort((a, b) => a.index.compareTo(b.index))])
          if (meals.where((item) => item.meal.slot == slot).firstOrNull case final item?)
            if (slot == slots.first)
              FeaturedMealCard(item: item, onOpen: () => open(item), onSwap: () => swap(item))
            else
              MealRowCard(item: item, onOpen: () => open(item), onSwap: () => swap(item))
          else if (day.free.contains(slot))
            _FreeSlot(
              slot: slot,
              today: day.date == ref.watch(currentDateProvider),
              romanian: ref.watch(romanianProvider),
              onPick: () => context.go(Routes.swap(index, slot)),
            ),
        // A breakfast with nothing that fits is never shown as a gap (0013
        // Q2); the plan's note says why ([slotSupplyNote]).
        if ([
              for (final slot in slots)
                if (slot != MealSlot.breakfast && day.meal(slot) == null && !day.free.contains(slot)) slot,
            ]
            case final open when open.isNotEmpty)
          _OpenSlots(slots: open, romanian: ref.watch(romanianProvider)),
        const Padding(
          padding: EdgeInsets.only(top: NouriSpace.x12),
          child: ShoppingCard(),
        ),
      ],
    );
  }
}

/// A main meal left free on purpose (0013 Q3: three cooking days a week,
/// the others easy or eaten out). Not a gap and not a failure: it says what
/// it is and offers a dish for those who want to cook. The wording follows
/// the main meal's slot: an evening for dinner, a day for lunch (0013 Q2).
class _FreeSlot extends StatelessWidget {
  const _FreeSlot({required this.slot, required this.today, required this.romanian, required this.onPick});

  final MealSlot slot;
  final bool romanian;

  /// The free slot is today's: "tonight" (or "today") only then, never for a
  /// later day.
  final bool today;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final copy = freeSlotCopy(slot, today: today, romanian: romanian);
    return NouriDashedCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x8,
        children: [
          Eyebrow(copy.eyebrow),
          Text(copy.title, style: NouriText.title),
          Text(copy.text, style: NouriText.caption.copyWith(color: NouriColors.textSecondary)),
          NouriButton(
            label: copy.button,
            variant: NouriButtonVariant.secondary,
            size: NouriButtonSize.small,
            onPressed: onPick,
          ),
        ],
      ),
    );
  }
}

/// Slots of a day that food preferences left empty (no dish Nouri knows
/// fits): say so plainly, never show a refused dish, and offer the way to
/// the preferences (as Today's "Dinner is still open").
class _OpenSlots extends StatelessWidget {
  const _OpenSlots({required this.slots, required this.romanian});

  final List<MealSlot> slots;
  final bool romanian;

  @override
  Widget build(BuildContext context) {
    final copy = openSlotsCopy(slots, romanian: romanian);
    return NouriDashedCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x8,
        children: [
          Text(copy.title, style: NouriText.title),
          Text(copy.text, style: NouriText.caption.copyWith(color: NouriColors.textSecondary)),
          NouriButton(
            label: copy.button,
            variant: NouriButtonVariant.secondary,
            size: NouriButtonSize.small,
            onPressed: () => context.push(Routes.food),
          ),
        ],
      ),
    );
  }
}

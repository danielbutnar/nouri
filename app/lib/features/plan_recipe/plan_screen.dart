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
        // On real data: what the recipes are and how the week is planned.
        if (ref.watch(repositoryProvider).library != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
            child: NouriNote(text: realPlanNote(ref.watch(planMealsProvider))),
          ),
        // Few breakfasts fit a fast day or a vegan pattern yet: say so,
        // rather than repeat one or leave breakfasts empty without a word.
        if (ref.watch(repositoryProvider).library != null && ref.watch(breakfastsLimitedProvider))
          const Padding(
            padding: EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
            child: NouriNote(key: ValueKey('plan-breakfast-limit'), text: breakfastLimitNote),
          ),
        // Medicines typed at setup are not yet planner rules (the 0007
        // medicine list is not in), so the plan says so to anyone who typed
        // one, instead of looking as if it had checked them (0003).
        if (ref.watch(repositoryProvider).library != null &&
            ref.watch(profileProvider.select((p) => p.medicines.isNotEmpty)))
          const Padding(
            padding: EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
            child: NouriNote(key: ValueKey('plan-medicines-note'), text: planMedicinesNote),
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

/// The plan's note on real data: what is planned (0013 Q2, Q3) and that no
/// recipe has been cooked for Nouri yet.
String realPlanNote(PlanMeals meals) {
  final main = meals.mainAtLunch
      ? 'Three cooking days a week, the main meal at lunch, from checked recipes of open collections; the other '
            'days stay free.'
      : 'Three cooking evenings a week from checked recipes of open collections; the other evenings stay free.';
  final breakfasts = meals.breakfasts ? ' A breakfast is planned each day, as you asked.' : '';
  return '$main$breakfasts Nobody has cooked these recipes for Nouri yet: each one says where it comes from.';
}

/// The plan's note when breakfasts are on but few of Nouri's breakfasts fit
/// the person's rules on the plan's days ([breakfastsLimitedProvider]).
const breakfastLimitNote =
    "Few of Nouri's breakfasts fit your food rules on these days yet (most have egg or milk, so few suit a fast "
    'day or a vegan pattern). Breakfasts repeat or stay yours until more are in; an empty breakfast is not a gap.';

/// The plan's note for anyone who added medicines: no medicine is checked
/// against the recipes yet.
const planMedicinesNote =
    'You added medicines. Nouri does not check recipes against medicines yet, so this plan does not take yours '
    'into account. Your doctor or pharmacist can tell you about any food to watch with them.';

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
        for (final slot in slots)
          if (day.free.contains(slot))
            _FreeSlot(
              slot: slot,
              today: day.date == ref.watch(currentDateProvider),
              onPick: () => context.go(Routes.swap(index, slot)),
            ),
        // A breakfast with nothing that fits is never shown as a gap (0013
        // Q2); the plan's note says why ([breakfastLimitNote]).
        if ([
              for (final slot in slots)
                if (slot != MealSlot.breakfast && day.meal(slot) == null && !day.free.contains(slot)) slot,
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

/// A main meal left free on purpose (0013 Q3: three cooking days a week,
/// the others easy or eaten out). Not a gap and not a failure: it says what
/// it is and offers a dish for those who want to cook. The wording follows
/// the main meal's slot: an evening for dinner, a day for lunch (0013 Q2).
class _FreeSlot extends StatelessWidget {
  const _FreeSlot({required this.slot, required this.today, required this.onPick});

  final MealSlot slot;

  /// The free slot is today's: "tonight" (or "today") only then, never for a
  /// later day.
  final bool today;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final (eyebrow, text) = freeSlotCopy(slot, today: today);
    return NouriDashedCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x8,
        children: [
          Eyebrow(eyebrow),
          Text('Something easy, leftovers or eating out', style: NouriText.title),
          Text(text, style: NouriText.caption.copyWith(color: NouriColors.textSecondary)),
          NouriButton(
            label: 'Pick a ${slotLabel(slot).toLowerCase()}',
            variant: NouriButtonVariant.secondary,
            size: NouriButtonSize.small,
            onPressed: onPick,
          ),
        ],
      ),
    );
  }
}

/// The free main meal's eyebrow and line: an evening when the main meal is
/// dinner, a day when it is lunch.
(String, String) freeSlotCopy(MealSlot slot, {required bool today}) => slot == MealSlot.lunch
    ? (
        '${slotLabel(slot)} · free day',
        'Nouri plans three cooking days a week, the main meal at lunch, so the others stay light. '
            '${today ? 'Want to cook today?' : 'Want to cook that day?'}',
      )
    : (
        '${slotLabel(slot)} · free evening',
        'Nouri plans three cooking evenings a week, so the others stay light. '
            '${today ? 'Want to cook tonight?' : 'Want to cook that evening?'}',
      );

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

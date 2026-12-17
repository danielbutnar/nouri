import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../food_prefs/food_prefs_state.dart';
import '../onboarding/profile_state.dart';
import 'food_detail_state.dart';
import 'plan_state.dart';
import 'recipe_format.dart';
import 'swap_ideas.dart';

/// Three dishes that could replace one planned meal; picking one swaps it.
class SwapSheet extends ConsumerStatefulWidget {
  const SwapSheet({super.key, required this.day, required this.slot});

  /// Day offset from the plan start (0 = first day).
  final int day;
  final MealSlot slot;

  @override
  ConsumerState<SwapSheet> createState() => _SwapSheetState();
}

class _SwapSheetState extends ConsumerState<SwapSheet> {
  @override
  void initState() {
    super.initState();
    // The plan behind the sheet shows the day being swapped, also when the
    // sheet is opened by its URL.
    Future.microtask(() => ref.read(planSettingsProvider.notifier).select(widget.day));
  }

  @override
  Widget build(BuildContext context) {
    final repository = ref.watch(repositoryProvider);
    final plan = ref.watch(planProvider);
    final index = widget.day.clamp(0, plan.length - 1);
    final day = plan[index];
    final current = day.meal(widget.slot)?.dishId ?? '';
    final library = repository.library;
    final pregnant = ref.watch(profileProvider.select((p) => p.pregnancy == Pregnancy.pregnant));
    // Never a dish with something the person avoids or dislikes (nor, in
    // pregnancy, one that is not pregnancy-safe); dishes with foods they
    // like first.
    final ideas = swapOptions(
      pool: library == null
          ? swapPool(widget.slot)
          : catalogSwapPool(
              library,
              widget.slot,
              day.date,
              pregnant: pregnant,
              rules: ref.watch(dietRulesProvider),
              overrides: ref.watch(foodOverridesProvider),
            ),
      current: current,
      allows: ref.watch(dishAllowedProvider),
      score: ref.watch(dishLikesProvider),
    ).map(repository.dish).toList();
    return NouriSheet(
      title: 'Swap ${slotLabel(widget.slot).toLowerCase()}, ${formatShortDate(day.date)}',
      subtitle: ideas.length == 3 ? 'Three ideas that fit your week' : 'Ideas that fit your food preferences',
      gap: NouriSpace.x12,
      children: [
        for (final dish in ideas)
          _SwapIdea(
            dish: dish,
            reason: library == null ? swapReasons[dish.id] : dish.subtitle,
            onTap: () => _pick(index, dish, day.fixed),
          ),
        if (ideas.isEmpty)
          Text(
            'No other dish fits your food preferences yet. Nouri is adding more recipes; your choices stay as they are.',
            style: NouriText.body.copyWith(color: NouriColors.textSecondary),
          ),
      ],
    );
  }

  void _pick(int day, Dish dish, bool fixed) {
    ref.read(planSettingsProvider.notifier).swap(day: day, slot: widget.slot, dishId: dish.id);
    ref
        .read(toastProvider.notifier)
        .show(
          fixed
              ? "${dish.name} is in. Added to this week's list."
              : '${dish.name} is in. Still a draft, change it any time.',
        );
    context.pop();
  }
}

class _SwapIdea extends StatelessWidget {
  const _SwapIdea({required this.dish, required this.reason, required this.onTap});

  final Dish dish;

  /// The line under the dish: why it fits (demo) or what it is (catalogue).
  final String? reason;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NouriTap(
      onTap: onTap,
      color: NouriColors.surface,
      border: const BorderSide(color: NouriColors.lineRule),
      borderRadius: BorderRadius.circular(NouriRadius.card),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(NouriSpace.x8, NouriSpace.x8, NouriSpace.x16, NouriSpace.x8),
        child: Row(
          spacing: NouriSpace.x16,
          children: [
            SizedBox.square(
              dimension: 88,
              child: Illustration.id(dish.picture, borderRadius: BorderRadius.circular(NouriRadius.thumb)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: NouriSpace.x2,
                children: [
                  Text(dish.name, style: NouriText.bodyStrong.inButton),
                  Text(dishMeta(dish), style: NouriText.caption.inButton.copyWith(color: NouriColors.textMuted)),
                  if (reason case final reason?)
                    Text(
                      reason,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: NouriText.caption.inButton.copyWith(color: NouriColors.oliveText),
                    ),
                ],
              ),
            ),
            const NouriIcon(NouriIcons.chevronRight, size: 18, strokeWidth: 1.8, color: NouriColors.textMuted),
          ],
        ),
      ),
    );
  }
}

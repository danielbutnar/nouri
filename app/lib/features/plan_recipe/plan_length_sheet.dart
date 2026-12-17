import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../data/current_date.dart';
import '../../data/demo_repository.dart';
import '../../design/design.dart';
import 'plan_state.dart';
import 'recipe_format.dart';

/// Pick how many days to plan and the first day; Apply rebuilds the plan.
class PlanLengthSheet extends ConsumerStatefulWidget {
  const PlanLengthSheet({super.key});

  @override
  ConsumerState<PlanLengthSheet> createState() => _PlanLengthSheetState();
}

class _PlanLengthSheetState extends ConsumerState<PlanLengthSheet> {
  late final PlanSettings _current = ref.read(planSettingsProvider);
  late int _length = _current.length;
  late int _startOffset = _current.startOffset;
  late PlanMeals _meals = ref.read(planMealsProvider);

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(currentDateProvider);
    final start = addDays(today, _startOffset);
    return NouriSheet(
      title: 'Plan length',
      children: [
        _Group(
          label: 'How many days',
          children: [
            for (final length in planLengths)
              _LengthOption(length: length, selected: length == _length, onTap: () => setState(() => _length = length)),
          ],
        ),
        _Group(
          label: 'Starting',
          children: [
            for (final offset in planStartOffsets)
              _StartChip(
                label: offset == 0 ? 'Today' : dayAndDate(addDays(today, offset)),
                selected: offset == _startOffset,
                onTap: () => setState(() => _startOffset = offset),
              ),
          ],
        ),
        // Real data only: which meals the planner plans (0013 Q2). The demo's
        // example week is fixed.
        if (ref.watch(repositoryProvider).library != null)
          _Group(
            label: 'Meals',
            children: [
              _StartChip(
                label: 'Add breakfasts',
                selected: _meals.breakfasts,
                onTap: () =>
                    setState(() => _meals = PlanMeals(breakfasts: !_meals.breakfasts, mainAtLunch: _meals.mainAtLunch)),
              ),
              _StartChip(
                label: 'Main meal at lunch',
                selected: _meals.mainAtLunch,
                onTap: () =>
                    setState(() => _meals = PlanMeals(breakfasts: _meals.breakfasts, mainAtLunch: !_meals.mainAtLunch)),
              ),
            ],
          ),
        NouriNote(text: _summary(start)),
        NouriButton(label: 'Apply to plan', expand: true, onPressed: () => _apply(start)),
      ],
    );
  }

  String _summary(DateTime start) {
    final dates = '$_length days, ${formatShortDate(start)} to ${formatShortDate(planEnd(start, _length))}.';
    final split = _length > fixedDays
        ? 'Days 1 to $fixedDays are fixed; days ${fixedDays + 1} to $_length stay drafts you can change.'
        : 'All $_length days are fixed.';
    if (ref.read(repositoryProvider).library == null) return '$dates $split';
    final main = _meals.mainAtLunch ? 'lunch' : 'dinner';
    final meals = _meals.breakfasts
        ? 'Nouri plans the main meal ($main) and a breakfast each day.'
        : 'Nouri plans the main meal ($main); breakfasts and snacks stay yours, never shown as gaps.';
    return '$dates $split $meals';
  }

  void _apply(DateTime start) {
    if (ref.read(repositoryProvider).library != null) ref.read(planMealsProvider.notifier).set(_meals);
    ref.read(planSettingsProvider.notifier).apply(length: _length, startOffset: _startOffset);
    ref.read(toastProvider.notifier).show('Plan set to $_length days from ${formatShortDate(start)}');
    context.pop();
  }
}

/// An eyebrow over four equal columns.
class _Group extends StatelessWidget {
  const _Group({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        Semantics(header: true, child: Eyebrow(label)),
        Row(
          spacing: NouriSpace.x8,
          children: [for (final child in children) Expanded(child: child)],
        ),
      ],
    );
  }
}

/// A 72 px tile: the number of days in large serif, "days" under it.
class _LengthOption extends StatelessWidget {
  const _LengthOption({required this.length, required this.selected, required this.onTap});

  final int length;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? NouriColors.surface : NouriColors.ink;
    return SizedBox(
      height: 72,
      child: NouriTap(
        onTap: onTap,
        selected: selected,
        semanticLabel: '$length days',
        color: selected ? NouriColors.ink : NouriColors.surface,
        border: const BorderSide(color: NouriColors.outline),
        borderRadius: BorderRadius.circular(NouriRadius.medium),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$length', style: NouriText.numeral.copyWith(color: foreground)),
            Text('days', style: NouriText.caption.inButton.copyWith(color: foreground)),
          ],
        ),
      ),
    );
  }
}

/// A 44 px start-day chip.
class _StartChip extends StatelessWidget {
  const _StartChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: NouriSize.touch,
      child: NouriTap(
        onTap: onTap,
        selected: selected,
        color: selected ? NouriColors.ink : NouriColors.surface,
        border: const BorderSide(color: NouriColors.outline),
        borderRadius: BorderRadius.circular(NouriSize.touch / 2),
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            style: NouriText.label.copyWith(color: selected ? NouriColors.surface : NouriColors.ink),
          ),
        ),
      ),
    );
  }
}

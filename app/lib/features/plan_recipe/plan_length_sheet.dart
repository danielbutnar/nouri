import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/current_date.dart';
import '../../data/demo_repository.dart';
import '../../design/design.dart';
import 'plan_copy.dart';
import 'plan_state.dart';
import 'widgets/what_to_plan.dart';

/// Plan settings: how many days to plan, the first day and, on real data,
/// what to plan (0013 Q2); Apply rebuilds the plan.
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
    final romanian = ref.watch(romanianProvider);
    final copy = planSettingsCopy(romanian: romanian);
    return NouriSheet(
      title: romanian ? 'Setările planului' : 'Plan settings',
      // With What to plan the sheet is taller than a small phone (360 x 640)
      // or a phone with large text: Apply must stay reachable.
      scrollable: true,
      children: [
        _Group(
          label: copy.howManyDays,
          children: [
            for (final length in planLengths)
              _LengthOption(
                length: length,
                unit: copy.days,
                semanticLabel: copy.lengthLabel(length),
                selected: length == _length,
                onTap: () => setState(() => _length = length),
              ),
          ],
        ),
        _Group(
          label: copy.starting,
          children: [
            for (final offset in planStartOffsets)
              _StartChip(
                label: offset == 0 ? copy.today : copy.startLabel(addDays(today, offset)),
                selected: offset == _startOffset,
                onTap: () => setState(() => _startOffset = offset),
              ),
          ],
        ),
        // Real data only: what to plan (0013 Q2), the What-to-plan card's
        // controls, applied with the rest of the sheet. The demo's example
        // week is fixed.
        if (ref.watch(repositoryProvider).library != null)
          WhatToPlanControls(meals: _meals, romanian: romanian, onChanged: (meals) => setState(() => _meals = meals)),
        NouriNote(text: _summary(start, copy, romanian: romanian)),
        NouriButton(label: copy.apply, expand: true, onPressed: () => _apply(start, copy)),
      ],
    );
  }

  /// The dates, the fixed and draft days and, on real data, what is
  /// planned: all in the app's language (one sentence never mixes two).
  String _summary(DateTime start, PlanSettingsCopy copy, {required bool romanian}) {
    final text = '${copy.dates(_length, start, planEnd(start, _length))} ${copy.split(_length)}';
    if (ref.read(repositoryProvider).library == null) return text;
    return '$text ${plannedMealsSummary(_meals, romanian: romanian)}';
  }

  void _apply(DateTime start, PlanSettingsCopy copy) {
    if (ref.read(repositoryProvider).library != null) ref.read(planMealsProvider.notifier).set(_meals);
    ref.read(planSettingsProvider.notifier).apply(length: _length, startOffset: _startOffset);
    ref.read(toastProvider.notifier).show(copy.applied(_length, start));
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
  const _LengthOption({
    required this.length,
    required this.unit,
    required this.semanticLabel,
    required this.selected,
    required this.onTap,
  });

  final int length;
  final String unit;
  final String semanticLabel;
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
        semanticLabel: semanticLabel,
        color: selected ? NouriColors.ink : NouriColors.surface,
        border: const BorderSide(color: NouriColors.outline),
        borderRadius: BorderRadius.circular(NouriRadius.medium),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$length', style: NouriText.numeral.copyWith(color: foreground)),
            Text(unit, style: NouriText.caption.inButton.copyWith(color: foreground)),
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

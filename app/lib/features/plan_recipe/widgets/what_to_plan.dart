// "What to plan" (0013 Q2): the main meal (dinner or lunch), the other main
// meal "with one tap", breakfasts and whole days. The card on Plan applies a
// change at once; Plan settings (the plan length sheet) applies it with the
// rest of the sheet.
//
// Behaviour evidence: 0013 Q2 (one main meal a day pre-filled, the rest
// visible and one tap away, whole days opt-in and never pushed: Mills 2017,
// PMID 28818089, the benefit sits with home-cooked main meals; every extra
// input competes for limited effort, research/behaviour/02; Wing 1996's whole
// days came with weekly human support, research/behaviour/01 [39]). The card
// opens in full on the first plan and folds to one line once the person has
// chosen: a design choice with no trial of its own (low burden, 0012).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../chat_me/household_state.dart';
import '../../chat_me/widgets/settings_rows.dart';
import '../plan_copy.dart';
import '../plan_state.dart';

/// The main-meal choice and the three switches, for [meals]; [onChanged]
/// gets the new choice. [compact] (the card on Plan): the main meal and the
/// three switches as 44 px chips, so the day's meals stay near the top; else
/// (Plan settings) a segmented control and switch rows with a line each.
class WhatToPlanControls extends StatelessWidget {
  const WhatToPlanControls({
    super.key,
    required this.meals,
    required this.onChanged,
    this.romanian = false,
    this.compact = false,
  });

  final PlanMeals meals;
  final ValueChanged<PlanMeals> onChanged;
  final bool romanian;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final copy = whatToPlanCopy(meals, romanian: romanian);
    final toggles = [
      (
        key: 'other',
        label: copy.addOther,
        note: copy.addOtherNote,
        on: meals.second,
        next: meals.copyWith(second: !meals.second),
      ),
      (
        key: 'breakfasts',
        label: copy.breakfasts,
        note: copy.breakfastsNote,
        on: meals.breakfasts,
        next: meals.copyWith(breakfasts: !meals.breakfasts),
      ),
      (
        key: 'whole-days',
        label: copy.wholeDays,
        note: copy.wholeDaysNote,
        on: meals.wholeDays,
        next: meals.withWholeDays(!meals.wholeDays),
      ),
    ];
    if (compact) {
      // Each group under its own visible label: "Lunch" (the main meal)
      // next to "Add lunch" (a second meal) read as the same thing in an
      // unlabelled row (UX review on a phone, 2026-12-17).
      Widget group(String label, List<Widget> chips) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x4,
        children: [
          Text(label, style: NouriText.captionStrong.copyWith(color: NouriColors.textSecondary)),
          Wrap(spacing: NouriSpace.x8, runSpacing: NouriSpace.x8, children: chips),
        ],
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x12,
        children: [
          group(copy.mainMeal, [
            for (final (lunch, label) in [(false, copy.dinner), (true, copy.lunch)])
              _Chip(
                key: ValueKey('what-to-plan-main-${lunch ? 'lunch' : 'dinner'}'),
                label: label,
                semanticLabel: '${copy.mainMeal}: $label',
                on: meals.mainAtLunch == lunch,
                onTap: () => onChanged(meals.copyWith(mainAtLunch: lunch)),
              ),
          ]),
          group(copy.alsoPlan, [
            for (final t in toggles)
              _Chip(
                key: ValueKey('what-to-plan-${t.key}'),
                label: t.label,
                on: t.on,
                toggle: true,
                onTap: () => onChanged(t.next),
              ),
          ]),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: NouriSpace.x8),
          child: Semantics(header: true, child: Eyebrow(copy.mainMeal)),
        ),
        NouriSegmented<bool>(
          segments: [(false, copy.dinner), (true, copy.lunch)],
          selected: meals.mainAtLunch,
          onChanged: (lunch) => onChanged(meals.copyWith(mainAtLunch: lunch)),
        ),
        const SizedBox(height: NouriSpace.x4),
        for (final t in toggles)
          SettingsSwitchRow(
            key: ValueKey('what-to-plan-${t.key}'),
            title: t.label,
            subtitle: t.note,
            value: t.on,
            onTap: () => onChanged(t.next),
          ),
      ],
    );
  }
}

/// A 44 px pill: ink when on. A [toggle] is announced as a switch, the main
/// meal's two pills as a choice.
class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.on,
    required this.onTap,
    this.semanticLabel,
    this.toggle = false,
  });

  final String label;
  final String? semanticLabel;
  final bool on;
  final bool toggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final chip = SizedBox(
      height: NouriSize.touch,
      child: NouriTap(
        onTap: onTap,
        selected: toggle ? null : on,
        semanticLabel: semanticLabel ?? label,
        color: on ? NouriColors.ink : NouriColors.surface,
        border: const BorderSide(color: NouriColors.outline),
        borderRadius: BorderRadius.circular(NouriSize.touch / 2),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              maxLines: 1,
              style: NouriText.label.copyWith(color: on ? NouriColors.surface : NouriColors.ink),
            ),
          ),
        ),
      ),
    );
    return toggle ? Semantics(toggled: on, child: chip) : chip;
  }
}

/// The What-to-plan card on Plan: the sentence of what is planned, and the
/// controls. Open in full until the person (or the household) has chosen,
/// then one line with "Change".
class WhatToPlanCard extends ConsumerStatefulWidget {
  const WhatToPlanCard({super.key});

  @override
  ConsumerState<WhatToPlanCard> createState() => _WhatToPlanCardState();
}

class _WhatToPlanCardState extends ConsumerState<WhatToPlanCard> {
  late bool _open = !ref.read(planMealsChosenProvider);

  @override
  Widget build(BuildContext context) {
    final meals = ref.watch(planMealsProvider);
    final romanian = ref.watch(romanianProvider);
    final copy = whatToPlanCopy(meals, romanian: romanian);
    return NouriCard(
      key: const ValueKey('what-to-plan'),
      padding: const EdgeInsets.fromLTRB(NouriSpace.x16, NouriSpace.x12, NouriSpace.x16, NouriSpace.x12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x4,
        children: [
          Row(
            children: [
              Expanded(child: Semantics(header: true, child: Eyebrow(copy.title))),
              if (!_open)
                NouriButton(
                  label: copy.change,
                  variant: NouriButtonVariant.secondary,
                  size: NouriButtonSize.small,
                  onPressed: () => setState(() => _open = true),
                ),
            ],
          ),
          Text(
            plannedMealsSummary(meals, romanian: romanian),
            style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
          ),
          if (_open) ...[
            const SizedBox(height: NouriSpace.x8),
            WhatToPlanControls(
              meals: meals,
              romanian: romanian,
              compact: true,
              onChanged: ref.read(planMealsProvider.notifier).set,
            ),
            if (cooksForOthers(ref.watch(householdProvider)))
              Text(copy.household, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
          ],
        ],
      ),
    );
  }
}

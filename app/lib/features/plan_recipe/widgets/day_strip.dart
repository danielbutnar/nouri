import 'dart:math' as math;

import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/format.dart';
import '../../../design/design.dart';
import '../recipe_format.dart';

/// The plan's days as a row of chips. Up to 7 days share the width; a
/// longer plan keeps 44 px chips and scrolls sideways.
class DayStrip extends StatelessWidget {
  const DayStrip({super.key, required this.days, required this.selected, required this.onSelect});

  final List<PlanDay> days;
  final int selected;
  final ValueChanged<int> onSelect;

  static const _gap = NouriSpace.x6;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxWidth - 2 * NouriSpace.gutter - _gap * (days.length - 1);
        final width = math.max(NouriSize.touch, room / days.length);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
          child: Row(
            spacing: _gap,
            children: [
              for (final (index, day) in days.indexed)
                SizedBox(
                  width: width,
                  height: 80,
                  child: _DayChip(day: day, selected: index == selected, onTap: () => onSelect(index)),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.day, required this.selected, required this.onTap});

  final PlanDay day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(NouriRadius.medium);
    final (background, line) = switch ((selected, day.fixed)) {
      (true, _) => (NouriColors.ink, NouriColors.ink),
      (false, true) => (NouriColors.surface, NouriColors.lineRule),
      (false, false) => (Colors.transparent, null),
    };
    final mark = day.fixed ? (selected ? NouriColors.onInk : NouriColors.olive) : Colors.transparent;
    final chip = NouriTap(
      onTap: onTap,
      selected: selected,
      semanticLabel: '${formatShortDate(day.date)}, ${day.fixed ? 'fixed' : 'draft'}',
      color: background,
      border: line == null ? BorderSide.none : BorderSide(color: line),
      borderRadius: radius,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: NouriSpace.x2,
        children: [
          Text(
            weekdayTag(day.date),
            style: NouriText.weekday.inButton.copyWith(color: selected ? NouriColors.onInk : NouriColors.textMuted),
          ),
          Text(
            '${day.date.day}',
            style: NouriText.title.copyWith(color: selected ? NouriColors.surface : NouriColors.ink),
          ),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: mark, borderRadius: BorderRadius.circular(3)),
          ),
        ],
      ),
    );
    if (line != null) return chip;
    // The dashes go over the chip's edge, not around it, so a draft day is as
    // big a target as a fixed one (44 px; audit pre-pass A11Y-11).
    return DashedBorder(color: NouriColors.outlineDraft, borderRadius: radius, insetChild: false, child: chip);
  }
}

/// "Fixed: shopping is set" and "Draft: still adjusts".
class PlanLegend extends StatelessWidget {
  const PlanLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final style = NouriText.caption.copyWith(color: NouriColors.textMuted);
    return Row(
      spacing: NouriSpace.x16,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: NouriSpace.x6,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: NouriColors.olive, borderRadius: BorderRadius.circular(3)),
            ),
            Text('Fixed: shopping is set', style: style),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: NouriSpace.x6,
          children: [
            DashedBorder(
              color: NouriColors.outlineDraftStrong,
              borderRadius: BorderRadius.circular(3),
              child: const SizedBox(width: 12, height: 10),
            ),
            Text('Draft: still adjusts', style: style),
          ],
        ),
      ],
    );
  }
}

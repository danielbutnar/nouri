import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// "This week": a ring of seven days and how many were good.
class GoodDaysCard extends StatelessWidget {
  const GoodDaysCard({super.key, required this.week});

  /// One entry per day: true good, false not, null still open.
  final List<bool?> week;

  @override
  Widget build(BuildContext context) {
    final good = week.where((day) => day == true).length;
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Row(
        spacing: NouriSpace.x16,
        children: [
          Semantics(
            image: true,
            label: '$good of ${week.length} good days',
            child: CustomPaint(size: const Size.square(88), painter: _WeekRingPainter(week, '$good/${week.length}')),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: NouriSpace.x4,
              children: [
                Text('$good good days', style: NouriText.title),
                Text(
                  'A good day is three meals you felt fine about. Today is still open.',
                  style: NouriText.caption.copyWith(height: 1.4, color: NouriColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Seven 8 px arcs on a 36 px radius with 4 px gaps (mockup: dasharray
/// 28.3 197.9, offset 32.3 per day, from 12 o'clock), and the count inside.
class _WeekRingPainter extends CustomPainter {
  _WeekRingPainter(this.week, this.label);

  final List<bool?> week;
  final String label;

  static const _radius = 36.0;
  static const _arc = 28.3;
  static const _pitch = 32.3;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: _radius);
    for (var i = 0; i < week.length; i++) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..color = switch (week[i]) {
          true => NouriColors.olive,
          false => NouriColors.imageWell,
          null => NouriColors.outline,
        };
      canvas.drawArc(rect, -math.pi / 2 + i * _pitch / _radius, _arc / _radius, false, paint);
    }
    final text = TextPainter(
      text: TextSpan(text: label, style: NouriText.title.copyWith(fontSize: 24, height: 1)),
      textDirection: TextDirection.ltr,
    )..layout();
    // SVG text: anchored in the middle, baseline at y = 50.
    final baseline = text.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    text.paint(canvas, Offset((size.width - text.width) / 2, 50 - baseline));
  }

  @override
  bool shouldRepaint(_WeekRingPainter old) => old.label != label || !listEquals(old.week, week);
}

/// A small card in the two-column grid under "This week".
class _StatCard extends StatelessWidget {
  const _StatCard({required this.eyebrow, required this.children});

  final String eyebrow;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [Eyebrow(eyebrow), ...children],
      ),
    );
  }
}

/// A big serif number with a small unit after it, on one baseline.
class _BigNumber extends StatelessWidget {
  const _BigNumber(this.value, this.unit);

  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: NouriSpace.x4,
      children: [
        Text(value, style: NouriText.display.copyWith(letterSpacing: 0)),
        Text(unit, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
      ],
    );
  }
}

/// Drinks today, with a drop per drink up to the top of the range and
/// one-tap buttons. The whole card opens the water page.
class WaterCard extends StatelessWidget {
  const WaterCard({
    super.key,
    required this.count,
    required this.unit,
    required this.drops,
    required this.filled,
    required this.noun,
    required this.onLess,
    required this.onMore,
    required this.onOpen,
  });

  /// The big number: drinks today ("5").
  final String count;

  /// After the number: "of 7–8 glasses".
  final String unit;

  /// Drops to draw (0: none).
  final int drops;

  /// Drops filled.
  final int filled;

  /// "glass", for the buttons' labels.
  final String noun;

  /// Null at 0 (nothing to take off): the button shows as off.
  final VoidCallback? onLess;

  /// Null at the engine's daily ceiling.
  final VoidCallback? onMore;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return NouriCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          const Row(
            children: [
              Expanded(child: Eyebrow('Water')),
              NouriIcon(NouriIcons.chevronRight, size: 14, strokeWidth: 1.8, color: NouriColors.textMuted),
            ],
          ),
          _BigNumber(count, unit),
          if (drops > 0)
            ExcludeSemantics(
              // Drops shrink to fit, like the mockup's SVGs in a narrow card.
              child: Row(
                spacing: NouriSpace.x4,
                children: [
                  for (var i = 0; i < drops; i++)
                    Flexible(
                      child: NouriIcon(
                        NouriIcons.waterDrop,
                        size: 14,
                        strokeWidth: 1.2,
                        color: i < filled ? NouriColors.water : NouriColors.outlineDraft,
                        fill: i < filled ? NouriColors.water : null,
                      ),
                    ),
                ],
              ),
            ),
          Row(
            spacing: NouriSpace.x8,
            children: [
              Expanded(
                child: _WaterButton(icon: NouriIcons.minus, label: 'One $noun less', onTap: onLess, dark: false),
              ),
              Expanded(
                child: _WaterButton(icon: NouriIcons.plus, label: 'One more $noun', onTap: onMore, dark: true),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WaterButton extends StatelessWidget {
  const _WaterButton({required this.icon, required this.label, required this.onTap, required this.dark});

  final NouriIconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: NouriSize.touch,
      // Off looks off, as NouriButton does it. An off button still takes
      // the tap, so a tap on it does not fall through and open the page.
      child: GestureDetector(
        onTap: onTap == null ? () {} : null,
        excludeFromSemantics: true,
        child: Opacity(
          opacity: onTap == null ? 0.35 : 1,
          child: NouriTap(
            onTap: onTap,
            semanticLabel: label,
            color: dark ? NouriColors.ink : Colors.transparent,
            border: dark ? BorderSide.none : const BorderSide(color: NouriColors.outline),
            borderRadius: BorderRadius.circular(NouriRadius.small),
            child: Center(child: NouriIcon(icon, size: 16, color: dark ? NouriColors.surface : NouriColors.ink)),
          ),
        ),
      ),
    );
  }
}

/// Steps and activity from Garmin.
class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.steps, required this.note});

  final String steps;
  final String note;

  @override
  Widget build(BuildContext context) {
    return _StatCard(
      eyebrow: 'Activity',
      children: [
        _BigNumber(steps, 'steps'),
        Text(note, style: NouriText.caption.copyWith(height: 1.4, color: NouriColors.textMuted)),
      ],
    );
  }
}

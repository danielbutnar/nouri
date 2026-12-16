import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// One segment per step; done and current steps are paprika.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.total, required this.current});

  final int total;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: NouriSpace.x4,
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: i <= current ? NouriColors.paprika : NouriColors.lineRule,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
      ],
    );
  }
}

/// "Start timer · 5 min"; while it runs, olive with the time left.
class StepTimerButton extends StatelessWidget {
  const StepTimerButton({super.key, required this.minutes, required this.left, required this.onPressed});

  final int minutes;

  /// Time left while the timer runs; null when it is stopped.
  final Duration? left;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final running = left != null;
    final foreground = running ? NouriColors.surface : NouriColors.ink;
    final label = switch (left) {
      final time? => 'Timer running · ${time.inMinutes}:${(time.inSeconds % 60).toString().padLeft(2, '0')}',
      null => 'Start timer · $minutes min',
    };
    return SizedBox(
      height: NouriSize.buttonMedium,
      child: NouriTap(
        onTap: onPressed,
        selected: running,
        color: running ? NouriColors.olive : NouriColors.surface,
        border: const BorderSide(color: NouriColors.outline),
        borderRadius: BorderRadius.circular(NouriSize.buttonMedium / 2),
        child: Padding(
          padding: const EdgeInsets.only(left: 16, right: 20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: NouriSpace.x8,
            children: [
              NouriIcon(NouriIcons.timer, size: 18, strokeWidth: 1.8, color: foreground),
              Text(
                label,
                style: NouriText.bodyStrong.copyWith(color: foreground, fontFeatures: tabularFigures),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What comes after this step.
class UpNextCard extends StatelessWidget {
  const UpNextCard({super.key, required this.label, required this.text});

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12, horizontal: NouriSpace.x16),
      decoration: BoxDecoration(color: NouriColors.fillThumb, borderRadius: BorderRadius.circular(NouriRadius.medium)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x4,
        children: [
          Eyebrow(label),
          Text(text, style: NouriText.body.copyWith(height: 1.4, color: NouriColors.inkSoft)),
        ],
      ),
    );
  }
}

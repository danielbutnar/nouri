import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import '../typography.dart';
import 'tap.dart';

enum SegmentedStyle {
  /// Settings rows in Me: 12 px track, 9 px segments, segment fill.
  compact,

  /// The store switch on Shop: 14 px track, 10 px segments, muted fill.
  large,
}

/// A row of 44 px segments; the selected one is ink.
class NouriSegmented<T> extends StatelessWidget {
  const NouriSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.style = SegmentedStyle.compact,
  });

  /// Values and their labels, in order.
  final List<(T, String)> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final SegmentedStyle style;

  @override
  Widget build(BuildContext context) {
    final large = style == SegmentedStyle.large;
    return Container(
      padding: const EdgeInsets.all(NouriSpace.x4),
      decoration: BoxDecoration(
        color: large ? NouriColors.fillMuted : NouriColors.fillSegment,
        borderRadius: BorderRadius.circular(large ? NouriRadius.thumb : NouriRadius.small),
      ),
      child: Row(
        spacing: NouriSpace.x4,
        children: [
          for (final (value, label) in segments)
            Expanded(
              child: SizedBox(
                height: NouriSize.touch,
                child: NouriTap(
                  onTap: () => onChanged(value),
                  selected: value == selected,
                  color: value == selected ? NouriColors.ink : Colors.transparent,
                  borderRadius: BorderRadius.circular(large ? NouriRadius.segmentLarge : NouriRadius.segment),
                  child: Center(
                    child: Text(
                      label,
                      maxLines: 1,
                      style: NouriText.label.copyWith(
                        color: value == selected ? NouriColors.surface : NouriColors.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import 'bowl_drawing.dart';

/// A tall tile for one bowl size: the drawing, its name and volume.
class BowlChoice extends StatelessWidget {
  const BowlChoice({
    super.key,
    required this.label,
    required this.volume,
    required this.drawingWidth,
    required this.selected,
    required this.onTap,
  });

  final String label;

  /// "550 ml".
  final String volume;
  final double drawingWidth;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 232,
      child: NouriTap(
        onTap: onTap,
        selected: selected,
        color: selected ? NouriColors.surface : Colors.transparent,
        border: selected
            ? const BorderSide(color: NouriColors.paprika, width: 2)
            : const BorderSide(color: NouriColors.outline),
        borderRadius: BorderRadius.circular(NouriRadius.card),
        child: Padding(
          padding: const EdgeInsets.only(bottom: NouriSpace.x16),
          child: Column(
            spacing: NouriSpace.x4,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: NouriSpace.x12),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: BowlDrawing(width: drawingWidth),
                  ),
                ),
              ),
              Text(
                label,
                style: NouriText.bodyStrong.inButton.copyWith(
                  color: selected ? NouriColors.paprika : NouriColors.textMuted,
                ),
              ),
              Text(volume, style: NouriText.caption.inButton.copyWith(color: NouriColors.textMuted)),
            ],
          ),
        ),
      ),
    );
  }
}

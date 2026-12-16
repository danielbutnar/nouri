import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'buttons.dart';

enum StepperStyle {
  /// Two outlined round buttons around a serif value (Me reminders, household portions).
  circles,

  /// One outlined pill holding - value + (recipe servings).
  pill,
}

/// A "- n +" control. Pass null for [onDecrement] or [onIncrement] at a
/// limit; that button dims to 35 % like the mockup.
class NouriStepper extends StatelessWidget {
  const NouriStepper({
    super.key,
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
    required this.decrementLabel,
    required this.incrementLabel,
    this.style = StepperStyle.circles,
    this.valueWidth = 24,
    this.iconSize = 16,
  });

  /// The value as shown ("2", "1,5", "3 servings").
  final String value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final String decrementLabel;
  final String incrementLabel;
  final StepperStyle style;

  /// Width of the value: 24 in Me, 48 in Household; at least 76 for the pill.
  final double valueWidth;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final buttonStyle = style == StepperStyle.circles ? NouriIconButtonStyle.outlined : NouriIconButtonStyle.plain;
    final minus = NouriIconButton(
      icon: NouriIcons.minus,
      iconSize: iconSize,
      style: buttonStyle,
      semanticLabel: decrementLabel,
      onPressed: onDecrement,
    );
    final plus = NouriIconButton(
      icon: NouriIcons.plus,
      iconSize: iconSize,
      style: buttonStyle,
      semanticLabel: incrementLabel,
      onPressed: onIncrement,
    );
    switch (style) {
      case StepperStyle.circles:
        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: NouriSpace.x12,
          children: [
            minus,
            SizedBox(
              width: valueWidth,
              child: Text(
                value,
                textAlign: TextAlign.center,
                style: NouriText.value.copyWith(fontFeatures: tabularFigures),
              ),
            ),
            plus,
          ],
        );
      case StepperStyle.pill:
        return Container(
          decoration: BoxDecoration(
            color: NouriColors.surface,
            border: Border.all(color: NouriColors.outline),
            borderRadius: BorderRadius.circular(NouriSize.touch / 2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: NouriSpace.x4,
            children: [
              minus,
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: valueWidth < 76 ? 76 : valueWidth),
                child: Text(value, textAlign: TextAlign.center, style: NouriText.label),
              ),
              plus,
            ],
          ),
        );
    }
  }
}

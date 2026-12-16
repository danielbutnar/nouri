import 'package:flutter/widgets.dart';

import '../../../design/design.dart';

/// An [Eyebrow] inside a tappable card, with the mockup's button line
/// height ([ButtonLineHeight]).
class ButtonEyebrow extends StatelessWidget {
  const ButtonEyebrow(this.text, {super.key, this.color = NouriColors.textMuted});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: NouriText.eyebrow.inButton.copyWith(color: color));
}

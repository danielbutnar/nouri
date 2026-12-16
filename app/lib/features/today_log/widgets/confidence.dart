import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';

/// Three rising bars and a word: two olive bars for "Fairly sure" (Nouri's
/// own guess), all three once the user picked the dish ("Your pick").
class Confidence extends StatelessWidget {
  const Confidence({super.key, required this.sure});

  /// True while the dish is Nouri's own guess.
  final bool sure;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: NouriSpace.x6,
      children: [
        ExcludeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: NouriSpace.x2,
            children: [
              for (final (i, height) in const [8.0, 12.0, 16.0].indexed)
                Container(
                  width: 4,
                  height: height,
                  decoration: BoxDecoration(
                    color: i < 2 || !sure ? NouriColors.olive : NouriColors.outline,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
            ],
          ),
        ),
        Text(sure ? 'Fairly sure' : 'Your pick', style: NouriText.captionStrong.copyWith(color: NouriColors.oliveText)),
      ],
    );
  }
}

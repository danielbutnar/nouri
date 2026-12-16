import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import '../typography.dart';
import 'dashed_border.dart';
import 'tap.dart';

/// The standard card: surface fill, 1 px card line, 20 px corners.
/// With [onTap] the whole card is one button.
class NouriCard extends StatelessWidget {
  const NouriCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.onTap,
    this.borderRadius = NouriRadius.card,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    const border = BorderSide(color: NouriColors.lineCard);
    if (onTap != null) {
      return NouriTap(
        onTap: onTap,
        color: NouriColors.surface,
        border: border,
        borderRadius: radius,
        child: Padding(padding: padding + const EdgeInsets.all(1), child: child),
      );
    }
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: padding,
      decoration: BoxDecoration(
        color: NouriColors.surface,
        border: const Border.fromBorderSide(border),
        borderRadius: radius,
      ),
      child: child,
    );
  }
}

/// A card with a dashed outline and no fill: something still to do
/// ("Lunch, not logged yet") or something set aside ("Covered at home").
class NouriDashedCard extends StatelessWidget {
  const NouriDashedCard({super.key, required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return DashedBorder(
      color: NouriColors.outlineDashed,
      borderRadius: BorderRadius.circular(NouriRadius.card),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// A 1 px divider between rows inside a card.
class CardDivider extends StatelessWidget {
  const CardDivider({super.key});

  @override
  Widget build(BuildContext context) =>
      const SizedBox(height: 1, width: double.infinity, child: ColoredBox(color: NouriColors.lineDivider));
}

/// A quiet explanatory note: muted fill, 16 px corners, 13 px text
/// ("Nouri remembers the bowl, not a number.").
class NouriNote extends StatelessWidget {
  const NouriNote({super.key, required this.text, this.leading});

  final String text;

  /// An optional 20 px icon before the text.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12, horizontal: NouriSpace.x16),
      decoration: BoxDecoration(
        color: NouriColors.fillMuted,
        borderRadius: BorderRadius.circular(NouriRadius.medium),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x12,
        children: [
          if (leading case final icon?) Padding(padding: const EdgeInsets.only(top: 1), child: icon),
          Expanded(child: Text(text, style: NouriText.caption.copyWith(color: NouriColors.textNote))),
        ],
      ),
    );
  }
}

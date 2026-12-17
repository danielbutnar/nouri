import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../shop_copy.dart';
import 'grocery_thumb.dart';

/// One aisle: its name, how many lines, and the lines in a card.
class AisleSection extends StatelessWidget {
  const AisleSection({
    super.key,
    required this.name,
    required this.entries,
    required this.isInBasket,
    required this.onTick,
    required this.onToggleHome,
    this.romanian = false,
  });

  final String name;
  final bool romanian;
  final List<ShoppingEntry> entries;
  final bool Function(ShoppingEntry entry) isInBasket;
  final ValueChanged<ShoppingEntry> onTick;
  final ValueChanged<ShoppingEntry> onToggleHome;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        SectionHeader(name, note: romanian ? itemCountRo(entries.length) : itemCount(entries.length)),
        NouriCard(
          padding: const EdgeInsets.only(left: NouriSpace.x4, right: NouriSpace.x16),
          child: Column(
            children: [
              for (final (index, entry) in entries.indexed)
                ShopLine(
                  entry: entry,
                  first: index == 0,
                  inBasket: isInBasket(entry),
                  onTick: () => onTick(entry),
                  onToggleHome: () => onToggleHome(entry),
                  romanian: romanian,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A line to buy: tick box, picture, name and price, the pack, what the
/// recipes need, and the at-home note when something is at home.
class ShopLine extends StatelessWidget {
  const ShopLine({
    super.key,
    required this.entry,
    required this.first,
    required this.inBasket,
    required this.onTick,
    required this.onToggleHome,
    this.romanian = false,
  });

  final ShoppingEntry entry;
  final bool romanian;

  /// The first line of its card has no divider above it.
  final bool first;
  final bool inBasket;
  final VoidCallback onTick;
  final VoidCallback onToggleHome;

  @override
  Widget build(BuildContext context) {
    final line = entry.line;
    final textColor = inBasket ? NouriColors.textMuted : NouriColors.ink;
    final nameStyle = NouriText.bodyStrong.copyWith(color: textColor);
    // The item is indented 4 px (CSS `margin-left: 4px`); its divider starts
    // there, while the tick button pulls back by 4 px.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!first)
          const Padding(
            padding: EdgeInsets.only(left: NouriSpace.x4),
            child: CardDivider(),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NouriSpace.x8,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: NouriSpace.x8,
                children: [
                  _TickButton(name: line.name, ticked: inBasket, onTap: onTick, romanian: romanian),
                  GroceryThumb(line: line, size: 56, background: NouriColors.fillThumb),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: NouriSpace.x4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: NouriSpace.x2,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            spacing: NouriSpace.x8,
                            children: [
                              Flexible(
                                child: Text(
                                  line.name,
                                  style: inBasket
                                      ? nameStyle.copyWith(decoration: TextDecoration.lineThrough)
                                      : nameStyle,
                                ),
                              ),
                              Text(
                                romanian ? linePriceRo(entry) : linePrice(entry),
                                style: entry.isPriced
                                    ? nameStyle.copyWith(fontFeatures: tabularFigures)
                                    : NouriText.caption.copyWith(color: NouriColors.textMuted),
                                maxLines: 1,
                              ),
                            ],
                          ),
                          Text(
                            romanian ? packTextRo(entry) : packText(entry),
                            style: NouriText.captionStrong.copyWith(color: NouriColors.textSecondary),
                          ),
                          Text(
                            romanian ? needTextRo(line) : needText(line),
                            style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (line.atHome != null)
                Padding(
                  padding: const EdgeInsets.only(left: 56),
                  child: _HomeNote(entry: entry, onToggle: onToggleHome, romanian: romanian),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The 24 px box in a 44 x 56 button: olive with a tick when in the basket.
class _TickButton extends StatelessWidget {
  const _TickButton({required this.name, required this.ticked, required this.onTap, this.romanian = false});

  final String name;
  final bool romanian;
  final bool ticked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Its own semantics node, so the label never merges into the aisle's.
    return Semantics(
      container: true,
      child: SizedBox(
        width: NouriSize.touch,
        height: 56,
        child: NouriTap(
          onTap: onTap,
          semanticLabel: romanian ? 'În coș: $name' : 'In the basket: $name',
          selected: ticked,
          borderRadius: BorderRadius.circular(NouriRadius.small),
          child: Center(
            child: AnimatedContainer(
              duration: NouriDurations.short,
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: ticked ? NouriColors.olive : NouriColors.surface,
                border: Border.all(color: ticked ? NouriColors.olive : NouriColors.outlineDraft, width: 1.5),
                borderRadius: BorderRadius.circular(NouriRadius.tag),
              ),
              alignment: Alignment.center,
              child: Opacity(
                opacity: ticked ? 1 : 0,
                child: const NouriIcon(NouriIcons.check, size: 14, strokeWidth: 3, color: NouriColors.surface),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "You have 2 onions at home, subtracted" with "Ran out", or, once it ran out,
/// "Not at home, so the full amount is listed" with "I have it".
class _HomeNote extends StatelessWidget {
  const _HomeNote({required this.entry, required this.onToggle, this.romanian = false});

  final ShoppingEntry entry;
  final bool romanian;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    // The note is 4 px taller than its 36 px button on each side; the
    // button's touch area takes that whole 44 px height.
    return Container(
      padding: const EdgeInsets.only(left: 10),
      decoration: BoxDecoration(color: NouriColors.oliveWash, borderRadius: BorderRadius.circular(NouriRadius.small)),
      child: Row(
        spacing: NouriSpace.x8,
        children: [
          const NouriIcon(NouriIcons.home, size: 14, color: NouriColors.oliveText),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: NouriSpace.x4),
              child: Text(
                romanian ? homeNoteRo(entry) : homeNote(entry),
                style: NouriText.caption.copyWith(height: 1.3, color: NouriColors.oliveDeep),
              ),
            ),
          ),
          _HomeButton(
            label: romanian ? (entry.ranOut ? 'Am' : 'S-a terminat') : (entry.ranOut ? 'I have it' : 'Ran out'),
            name: entry.line.name,
            onTap: onToggle,
          ),
        ],
      ),
    );
  }
}

/// A 36 px surface button inside a 44 px touch area.
class _HomeButton extends StatelessWidget {
  const _HomeButton({required this.label, required this.name, required this.onTap});

  final String label;

  /// The line's name, so a screen reader says which line the button is for.
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: '$label: $name',
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, NouriSpace.x4, NouriSpace.x4, NouriSpace.x4),
          child: SizedBox(
            height: 36,
            child: NouriTap(
              onTap: onTap,
              color: NouriColors.surface,
              borderRadius: BorderRadius.circular(NouriRadius.segmentLarge),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: NouriText.captionStrong.copyWith(color: NouriColors.paprikaText),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/format.dart';
import '../../../design/design.dart';
import '../shop_copy.dart';
import 'grocery_thumb.dart';

/// "Covered at home": lines home covers completely, subtracted from the
/// list, each with "Ran out" to put it back on.
class CoveredSection extends StatelessWidget {
  const CoveredSection({super.key, required this.entries, required this.onRanOut, this.romanian = false});

  final List<ShoppingEntry> entries;
  final bool romanian;
  final ValueChanged<ShoppingEntry> onRanOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        romanian
            ? const SectionHeader('Deja acasă', note: 'Scăzute din listă')
            : const SectionHeader('Covered at home', note: 'Subtracted from the list'),
        NouriDashedCard(
          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, entry) in entries.indexed) ...[
                if (index > 0) const CardDivider(),
                _CoveredRow(line: entry.line, onRanOut: () => onRanOut(entry), romanian: romanian),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CoveredRow extends StatelessWidget {
  const _CoveredRow({required this.line, required this.onRanOut, this.romanian = false});

  final ShoppingLine line;
  final bool romanian;
  final VoidCallback onRanOut;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
      child: Row(
        spacing: NouriSpace.x12,
        children: [
          GroceryThumb(line: line, size: 48, background: NouriColors.fillMuted),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: NouriSpace.x2,
              children: [
                Text(line.name, style: NouriText.bodyStrong),
                Text(
                  romanian ? coveredNoteRo(line) : coveredNote(line),
                  style: NouriText.caption.copyWith(color: NouriColors.oliveText),
                ),
              ],
            ),
          ),
          Semantics(
            container: true,
            child: SizedBox(
              height: NouriSize.touch,
              child: NouriTap(
                onTap: onRanOut,
                semanticLabel: '${romanian ? 'S-a terminat' : 'Ran out'}: ${line.name}',
                color: NouriColors.surface,
                border: const BorderSide(color: NouriColors.outline),
                borderRadius: BorderRadius.circular(22),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x12),
                  child: Center(
                    widthFactor: 1,
                    child: Text(romanian ? 'S-a terminat' : 'Ran out', maxLines: 1, style: NouriText.captionStrong),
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

/// "Check at home (3) · up to +12 lei": what Nouri only assumes is at home,
/// collapsed at the top, each with "Need it" and "Have it" (0013 Q6).
class CheckAtHomeSection extends StatefulWidget {
  const CheckAtHomeSection({
    super.key,
    required this.entries,
    required this.upToBani,
    required this.onNeed,
    required this.onHave,
    this.romanian = false,
  });

  final List<ShoppingEntry> entries;
  final bool romanian;

  /// What they would add if none were at home; null without prices.
  final int? upToBani;
  final ValueChanged<ShoppingEntry> onNeed;
  final ValueChanged<ShoppingEntry> onHave;

  @override
  State<CheckAtHomeSection> createState() => _CheckAtHomeSectionState();
}

class _CheckAtHomeSectionState extends State<CheckAtHomeSection> with AutomaticKeepAliveClientMixin {
  bool _open = false;

  // Stays open while the person scrolls to the line they just added.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final upTo = widget.upToBani;
    return NouriCard(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            expanded: _open,
            child: NouriTap(
              onTap: () => setState(() => _open = !_open),
              child: SizedBox(
                height: 56,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${widget.romanian ? 'Verifică acasă' : 'Check at home'} (${widget.entries.length})'
                        '${upTo == null || upTo == 0 ? '' : ' · ${widget.romanian ? 'până la' : 'up to'} +${formatLei(upTo)}'}',
                        style: NouriText.bodyStrong.inButton,
                      ),
                    ),
                    AnimatedRotation(
                      turns: _open ? 0.5 : 0,
                      duration: NouriDurations.short,
                      child: const NouriIcon(NouriIcons.chevronDown, color: NouriColors.textMuted, strokeWidth: 1.75),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_open)
            for (final entry in widget.entries) ...[
              const CardDivider(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
                child: Row(
                  spacing: NouriSpace.x8,
                  children: [
                    GroceryThumb(line: entry.line, size: 40, background: NouriColors.fillMuted),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(entry.line.name, style: NouriText.bodyStrong),
                          Text(
                            widget.romanian ? coveredNoteRo(entry.line) : coveredNote(entry.line),
                            style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    NouriButton(
                      label: widget.romanian ? 'Îmi trebuie' : 'Need it',
                      variant: NouriButtonVariant.secondary,
                      size: NouriButtonSize.small,
                      horizontalPadding: 12,
                      onPressed: () => widget.onNeed(entry),
                    ),
                    NouriButton(
                      label: widget.romanian ? 'Am' : 'Have it',
                      size: NouriButtonSize.small,
                      horizontalPadding: 12,
                      onPressed: () => widget.onHave(entry),
                    ),
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }
}

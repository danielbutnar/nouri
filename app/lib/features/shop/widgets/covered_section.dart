import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../shop_copy.dart';
import 'grocery_thumb.dart';

/// "Covered at home": lines home covers completely, subtracted from the
/// list, each with "Ran out" to put it back on.
class CoveredSection extends StatelessWidget {
  const CoveredSection({super.key, required this.entries, required this.onRanOut});

  final List<ShoppingEntry> entries;
  final ValueChanged<ShoppingEntry> onRanOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        const SectionHeader('Covered at home', note: 'Subtracted from the list'),
        NouriDashedCard(
          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, entry) in entries.indexed) ...[
                if (index > 0) const CardDivider(),
                _CoveredRow(line: entry.line, onRanOut: () => onRanOut(entry)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CoveredRow extends StatelessWidget {
  const _CoveredRow({required this.line, required this.onRanOut});

  final ShoppingLine line;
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
                Text(coveredNote(line), style: NouriText.caption.copyWith(color: NouriColors.oliveText)),
              ],
            ),
          ),
          Semantics(
            container: true,
            child: SizedBox(
              height: NouriSize.touch,
              child: NouriTap(
                onTap: onRanOut,
                semanticLabel: 'Ran out: ${line.name}',
                color: NouriColors.surface,
                border: const BorderSide(color: NouriColors.outline),
                borderRadius: BorderRadius.circular(22),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x12),
                  child: Center(widthFactor: 1, child: Text('Ran out', maxLines: 1, style: NouriText.captionStrong)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

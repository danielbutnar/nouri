import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/format.dart';
import '../../../design/design.dart';

/// The bar pinned above the tab bar: what is left to buy and the total at
/// the till.
class TotalsBar extends StatelessWidget {
  const TotalsBar({super.key, required this.summary});

  final ShoppingSummary summary;

  /// Height of the bar (CSS `height: 80px`, border included).
  static const height = 80.0;

  static final _amount = NouriText.title.copyWith(fontFeatures: tabularFigures);

  static final _total = _amount.copyWith(
    fontWeight: FontWeight.w600,
    fontVariations: const [FontVariation.weight(600), FontVariation.opticalSize(22)],
  );

  /// "No prices" where a sum would be: the store has no data in Nouri yet.
  static final _noPrice = NouriText.bodyStrong.copyWith(color: NouriColors.textMuted);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
      decoration: const BoxDecoration(
        color: NouriColors.surface,
        border: Border(top: BorderSide(color: NouriColors.lineRule)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: NouriSpace.x16,
        children: [
          _Figure(
            label: 'Left to buy · ${summary.leftCount}',
            value: summary.hasNoPrices ? 'No prices' : formatLei(summary.leftBani),
            style: summary.hasNoPrices ? _noPrice : _amount,
          ),
          const SizedBox(width: 1, height: 40, child: ColoredBox(color: NouriColors.lineRule)),
          _Figure(
            // A total that leaves lines out says how many it covers.
            label: summary.isFullyPriced
                ? 'Total at the till'
                : 'Total for ${summary.pricedCount} of ${summary.itemCount}',
            value: summary.hasNoPrices ? 'Not yet' : formatLei(summary.totalBani),
            style: summary.hasNoPrices ? _noPrice : _total,
            alignEnd: true,
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, required this.style, this.alignEnd = false});

  final String label;
  final String value;
  final TextStyle style;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        spacing: NouriSpace.x2,
        children: [
          Eyebrow(label),
          Text(value, style: style),
        ],
      ),
    );
  }
}

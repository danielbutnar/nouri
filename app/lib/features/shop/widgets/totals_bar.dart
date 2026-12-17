import 'package:engine/engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/format.dart';
import '../../../design/design.dart';
import '../shop_copy.dart';

/// The bar pinned above the tab bar: what is left to buy and the total,
/// both estimates (0013 Q8: "one ≈ total with date and source"; Nouri never
/// says what the person pays). The date of the prices sits under the total,
/// in paprika when they are older than a week ([stale]).
class TotalsBar extends StatelessWidget {
  const TotalsBar({super.key, required this.summary, this.stale = false, this.romanian = false});

  final ShoppingSummary summary;

  /// The app's language is Romanian (real data only).
  final bool romanian;

  /// The prices are older than [staleAfterDays] days.
  final bool stale;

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
    final from = summary.pricesFrom;
    final ro = romanian;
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
            label: '${ro ? 'De cumpărat' : 'Left to buy'} · ${summary.leftCount}',
            value: summary.hasNoPrices ? (ro ? 'Fără prețuri' : 'No prices') : '≈ ${formatLei(summary.leftBani)}',
            style: summary.hasNoPrices ? _noPrice : _amount,
          ),
          const SizedBox(width: 1, height: 40, child: ColoredBox(color: NouriColors.lineRule)),
          _Figure(
            // An estimate, never "what you pay"; one that leaves lines out
            // says how many it covers.
            label: summary.isFullyPriced || summary.hasNoPrices
                ? (ro ? 'Total estimat' : 'Estimated total')
                : ro
                ? 'Estimare, ${summary.pricedCount} din ${summary.itemCount}'
                : 'Estimate, ${summary.pricedCount} of ${summary.itemCount}',
            value: summary.hasNoPrices ? (ro ? 'Încă nu' : 'Not yet') : '≈ ${formatLei(summary.totalBani)}',
            style: summary.hasNoPrices ? _noPrice : _total,
            note: summary.hasNoPrices || from == null
                ? null
                : ro
                ? totalsDateNoteRo(from)
                : totalsDateNote(from),
            noteStyle: stale
                ? NouriText.captionStrong.copyWith(color: NouriColors.paprikaText)
                : NouriText.caption.copyWith(color: NouriColors.textMuted),
            alignEnd: true,
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.value,
    required this.style,
    this.note,
    this.noteStyle,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final TextStyle style;

  /// A caption under the value (the date of the prices).
  final String? note;
  final TextStyle? noteStyle;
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
          if (note case final text?) Text(text, style: noteStyle),
        ],
      ),
    );
  }
}

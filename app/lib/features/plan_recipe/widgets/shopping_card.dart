import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../common/format.dart';
import '../../../design/design.dart';
import '../../../router.dart';
import '../../shop/shop_state.dart';
import 'button_eyebrow.dart';

/// The dark card that closes a plan day: what the fixed days need from the
/// shop, priced by the shop engine, opening the Shop tab.
class ShoppingCard extends ConsumerWidget {
  const ShoppingCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(shoppingSummaryProvider);
    return NouriTap(
      onTap: () => context.go(Routes.shop),
      color: NouriColors.ink,
      borderRadius: BorderRadius.circular(NouriRadius.card),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(NouriSpace.x20, NouriSpace.x16, NouriSpace.x16, NouriSpace.x16),
        child: Row(
          spacing: NouriSpace.x16,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: NouriSpace.x2,
                children: [
                  const ButtonEyebrow('Shopping for days 1 to $fixedDays', color: NouriColors.onInkMuted),
                  Text(
                    summary.itemCount == 0
                        ? 'Nothing to buy yet'
                        : summary.hasNoPrices
                        ? '${summary.itemCount} ${summary.itemCount == 1 ? 'item' : 'items'} · no prices'
                        : '${summary.itemCount} items · ${formatLei(summary.totalBani)}',
                    style: NouriText.title.copyWith(color: NouriColors.surface),
                  ),
                ],
              ),
            ),
            Container(
              width: NouriSize.touch,
              height: NouriSize.touch,
              decoration: const BoxDecoration(color: NouriColors.paprika, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const NouriIcon(NouriIcons.arrowRight, size: 18, strokeWidth: 2, color: NouriColors.surface),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/demo_shopping.dart';
import '../../design/design.dart';
import '../chat_me/me_state.dart';
import '../plan_recipe/plan_state.dart';
import 'shop_copy.dart';
import 'shop_state.dart';
import 'widgets/covered_section.dart';
import 'widgets/shop_line.dart';
import 'widgets/totals_bar.dart';

/// The Shop tab: the list for the plan's fixed days, priced for one shop,
/// by aisle, with what home covers set apart and the totals pinned below.
class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(shoppingSummaryProvider);
    final controller = ref.read(shopChoicesProvider.notifier);
    // Lines to buy by aisle, in shop order; empty aisles are left out.
    final byAisle = {
      for (final aisle in aisles) aisle: [...summary.toBuy.where((e) => e.line.aisle == aisle)],
    }..removeWhere((_, entries) => entries.isEmpty);

    void toast(String text) => ref.read(toastProvider.notifier).show(text, bottom: ToastOffset.shop);

    void pickStore(Store store) {
      ref.read(settingsProvider.notifier).setStore(store);
      toast(storeToast(ref.read(shoppingSummaryProvider)));
    }

    void toggleHome(ShoppingEntry entry) {
      controller.toggleRanOut(entry.line.id);
      toast(entry.ranOut ? '${entry.line.name} covered at home' : '${entry.line.name} added to the list');
    }

    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.zero,
          children: [
            ScreenHeader(eyebrow: shopRange(ref.watch(planStartProvider)), title: 'Shopping'),
            _Section(
              top: NouriSpace.x16,
              child: _StoreSwitch(summary: summary, onPick: pickStore),
            ),
            _Section(
              top: NouriSpace.x16,
              child: _BasketProgress(summary: summary),
            ),
            for (final MapEntry(key: aisle, value: entries) in byAisle.entries)
              _Section(
                top: NouriSpace.x24,
                child: AisleSection(
                  name: aisle,
                  entries: entries,
                  isInBasket: summary.isInBasket,
                  onTick: (entry) => controller.toggleBasket(entry.line.id),
                  onToggleHome: toggleHome,
                ),
              ),
            if (summary.covered.isNotEmpty)
              _Section(
                top: NouriSpace.x24,
                child: CoveredSection(entries: summary.covered, onRanOut: toggleHome),
              ),
            const SizedBox(height: 112),
          ],
        ),
        Positioned(left: 0, right: 0, bottom: 0, child: TotalsBar(summary: summary)),
      ],
    );
  }
}

/// A block of the list with the screen's side margins.
class _Section extends StatelessWidget {
  const _Section({required this.top, required this.child});

  final double top;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: EdgeInsets.fromLTRB(NouriSpace.gutter, top, NouriSpace.gutter, 0), child: child);
}

/// Lidl, Kaufland or Auchan, and the dated price note below.
class _StoreSwitch extends StatelessWidget {
  const _StoreSwitch({required this.summary, required this.onPick});

  final ShoppingSummary summary;
  final ValueChanged<Store> onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        NouriSegmented<Store>(
          style: SegmentedStyle.large,
          segments: [for (final store in Store.values) (store, storeName(store))],
          selected: summary.store,
          onChanged: onPick,
        ),
        Text(priceNote(summary), style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
      ],
    );
  }
}

/// "2 of 12 in the basket", "3 covered at home" and the olive bar.
class _BasketProgress extends StatelessWidget {
  const _BasketProgress({required this.summary});

  final ShoppingSummary summary;

  @override
  Widget build(BuildContext context) {
    final style = NouriText.caption.copyWith(color: NouriColors.textSecondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${summary.inBasketCount} of ${summary.itemCount} in the basket', style: style),
            Text('${summary.coveredCount} covered at home', style: style),
          ],
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: Container(
            height: 4,
            color: NouriColors.lineRule,
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: summary.progressPercent / 100,
              child: const ColoredBox(color: NouriColors.olive, child: SizedBox.expand()),
            ),
          ),
        ),
      ],
    );
  }
}

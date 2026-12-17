import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../router.dart';
import '../chat_me/me_state.dart';
import '../chat_me/widgets/sheets.dart';
import '../../data/current_date.dart';
import '../../data/demo_repository.dart';
import '../plan_recipe/plan_copy.dart';
import '../plan_recipe/plan_state.dart';
import 'shop_copy.dart';
import 'shop_state.dart';
import 'stores_screen.dart';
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
    final real = ref.watch(repositoryProvider).library != null;
    final pack = ref.watch(listPricePackProvider);
    final today = ref.watch(currentDateProvider);
    // The real-data Shop follows the app's language; the demo's example
    // list stays English (it is for tests and screenshots).
    final ro = real && ref.watch(romanianProvider);
    // Prices older than a week show their date prominently (0013 Q8); only
    // a loaded pack's, as the demo's example prices are not dated data.
    final stale = real && pack != null && summary.pricesAreStale(today);
    // Lines to buy by aisle, in shop order; empty aisles are left out.
    final byAisle = {
      for (final aisle in ref.watch(shopAislesProvider))
        aisle.name: [...summary.toBuy.where((e) => e.line.aisle == aisle.id)],
    }..removeWhere((_, entries) => entries.isEmpty);

    void toast(String text) => ref.read(toastProvider.notifier).show(text, bottom: ToastOffset.shop);

    void pickStore(Store store) {
      ref.read(settingsProvider.notifier).setStore(store);
      final next = ref.read(shoppingSummaryProvider);
      toast(
        ro
            ? realStoreToastRo(next, pack)
            : real
            ? realStoreToast(next, pack)
            : storeToast(next),
      );
    }

    final haveIt = ref.watch(shopChoicesProvider.select((c) => c.haveIt));
    final store = ref.watch(settingsProvider.select((s) => s.store));
    final toCheck = [
      for (final e in summary.covered)
        if (!haveIt.contains(e.line.id)) e,
    ];
    final checked = [
      for (final e in summary.covered)
        if (haveIt.contains(e.line.id)) e,
    ];
    final prices = [for (final e in toCheck) ranOutPriceBani(e.line, store)];
    final upTo = prices.any((p) => p != null) ? totalBani([for (final p in prices) ?p]) : null;

    void toggleHome(ShoppingEntry entry) {
      controller.toggleRanOut(entry.line.id);
      toast(_homeToast(entry.line.name, covered: entry.ranOut, romanian: ro));
    }

    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.zero,
          children: [
            ScreenHeader(
              eyebrow: ro ? shopRangeRo(ref.watch(planStartProvider)) : shopRange(ref.watch(planStartProvider)),
              title: ro ? 'Cumpărături' : 'Shopping',
            ),
            _Section(
              top: NouriSpace.x16,
              child: NouriNote(
                text: ro
                    ? realListNoteRo(
                        ref.watch(planProvider).take(fixedDays).fold(0, (n, day) => n + day.meals.length),
                        lines: summary.itemCount,
                        typical: summary.toBuy.where((e) => !e.line.packsSeenAtShop).length,
                      )
                    : real
                    ? realListNote(
                        ref.watch(planProvider).take(fixedDays).fold(0, (n, day) => n + day.meals.length),
                        lines: summary.itemCount,
                        typical: summary.toBuy.where((e) => !e.line.packsSeenAtShop).length,
                      )
                    : exampleListNote,
              ),
            ),
            if (stale)
              _Section(
                top: NouriSpace.x16,
                child: _StaleNote(
                  text: ro
                      ? stalePriceNoteRo(summary.pricesFrom!, summary.priceAgeDays(today)!)
                      : stalePriceNote(summary.pricesFrom!, summary.priceAgeDays(today)!),
                ),
              ),
            _Section(
              top: NouriSpace.x16,
              child: _StoreSwitch(
                summary: summary,
                note: ro
                    ? realPriceNoteRo(summary, pack)
                    : real
                    ? realPriceNote(summary, pack)
                    : priceNote(summary),
                romanian: ro,
                stores: ref.watch(settingsProvider.select((s) => s.stores)),
                onPick: pickStore,
                onEditStores: () => context.push(Routes.stores),
              ),
            ),
            _Section(
              top: NouriSpace.x16,
              child: _BasketProgress(summary: summary, romanian: ro),
            ),
            if (toCheck.isNotEmpty)
              _Section(
                top: NouriSpace.x16,
                child: CheckAtHomeSection(
                  entries: toCheck,
                  upToBani: upTo,
                  romanian: ro,
                  onNeed: (entry) {
                    controller.needIt(entry.line.id);
                    toast(_homeToast(entry.line.name, covered: false, romanian: ro));
                  },
                  onHave: (entry) {
                    controller.confirmHave(entry.line.id);
                    toast(_homeToast(entry.line.name, covered: true, romanian: ro));
                  },
                ),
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
                  romanian: ro,
                ),
              ),
            if (checked.isNotEmpty)
              _Section(
                top: NouriSpace.x24,
                child: CoveredSection(entries: checked, onRanOut: toggleHome, romanian: ro),
              ),
            const SizedBox(height: 112),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: TotalsBar(summary: summary, stale: stale, romanian: ro),
        ),
      ],
    );
  }
}

/// The toast after a line moves between the list and home.
String _homeToast(String name, {required bool covered, required bool romanian}) => romanian
    ? (covered ? '$name: e deja acasă' : '$name: pus pe listă')
    : (covered ? '$name covered at home' : '$name added to the list');

/// A block of the list with the screen's side margins.
class _Section extends StatelessWidget {
  const _Section({required this.top, required this.child});

  final double top;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: EdgeInsets.fromLTRB(NouriSpace.gutter, top, NouriSpace.gutter, 0), child: child);
}

/// The prominent date of prices older than a week (0013 Q8), in paprika on
/// its tint so it is not read as one more grey note.
class _StaleNote extends StatelessWidget {
  const _StaleNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12, horizontal: NouriSpace.x16),
      decoration: BoxDecoration(
        color: NouriColors.paprikaTint,
        border: Border.all(color: NouriColors.paprikaTintLine),
        borderRadius: BorderRadius.circular(NouriRadius.medium),
      ),
      child: Text(text, style: NouriText.captionStrong.copyWith(color: NouriColors.paprikaDeep)),
    );
  }
}

/// Most stores a segmented control holds on a 390 px phone; more open a
/// picker sheet instead.
const _maxSegments = 3;

/// The person's stores and the dated price note below. One store: its name
/// only. Two or three: mockup A's segmented control. More: one button that
/// opens the picker sheet. "Add a store" leads to the store list.
class _StoreSwitch extends StatelessWidget {
  const _StoreSwitch({
    required this.summary,
    required this.note,
    required this.stores,
    required this.onPick,
    required this.onEditStores,
    this.romanian = false,
  });

  final ShoppingSummary summary;
  final bool romanian;

  /// The dated price note under the switch.
  final String note;
  final List<Store> stores;
  final ValueChanged<Store> onPick;
  final VoidCallback onEditStores;

  @override
  Widget build(BuildContext context) {
    final Widget picker;
    if (stores.length == 1) {
      picker = Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: NouriSpace.x8,
        children: [
          Eyebrow(romanian ? 'Prețuri la' : 'Prices at'),
          Text(storeName(summary.store), style: NouriText.title),
        ],
      );
    } else if (stores.length <= _maxSegments) {
      picker = NouriSegmented<Store>(
        style: SegmentedStyle.large,
        segments: [for (final store in stores) (store, storeName(store))],
        selected: summary.store,
        onChanged: onPick,
      );
    } else {
      picker = _PickerButton(
        store: summary.store,
        count: stores.length,
        romanian: romanian,
        onTap: () => showNouriSheet(context, StorePickerSheet(onPick: onPick, onEditStores: onEditStores)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        picker,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: NouriSpace.x12,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: NouriSpace.x12),
                child: Text(note, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
              ),
            ),
            NouriTap(
              onTap: onEditStores,
              borderRadius: BorderRadius.circular(NouriSize.touch / 2),
              child: SizedBox(
                height: NouriSize.touch,
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    romanian ? 'Adaugă un magazin' : 'Add a store',
                    style: NouriText.label.copyWith(color: NouriColors.paprikaText),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The store in use, as one wide button: "Prices at Kaufland · 5 stores".
class _PickerButton extends StatelessWidget {
  const _PickerButton({required this.store, required this.count, required this.onTap, this.romanian = false});

  final Store store;
  final bool romanian;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: NouriSize.touch + NouriSpace.x8,
      child: NouriTap(
        onTap: onTap,
        color: NouriColors.fillMuted,
        borderRadius: BorderRadius.circular(NouriRadius.thumb),
        semanticLabel: romanian
            ? 'Prețuri la ${storeName(store)}. Schimbă magazinul, ${storeCountRo(count)}'
            : 'Prices at ${storeName(store)}. Change store, $count stores',
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
          child: Row(
            spacing: NouriSpace.x8,
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: romanian ? 'Prețuri la ' : 'Prices at ',
                        style: NouriText.label.copyWith(color: NouriColors.textSecondary),
                      ),
                      TextSpan(text: storeName(store), style: NouriText.bodyStrong),
                    ],
                  ),
                  maxLines: 1,
                ),
              ),
              Text(
                romanian ? storeCountRo(count) : '$count stores',
                style: NouriText.caption.copyWith(color: NouriColors.textMuted),
              ),
              const NouriIcon(NouriIcons.chevronDown, size: 16, strokeWidth: 1.8),
            ],
          ),
        ),
      ),
    );
  }
}

/// "2 of 12 in the basket", "3 covered at home" and the olive bar.
class _BasketProgress extends StatelessWidget {
  const _BasketProgress({required this.summary, this.romanian = false});

  final ShoppingSummary summary;
  final bool romanian;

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
            Text(
              romanian
                  ? '${summary.inBasketCount} din ${summary.itemCount} în coș'
                  : '${summary.inBasketCount} of ${summary.itemCount} in the basket',
              style: style,
            ),
            Text(
              romanian ? '${summary.coveredCount} deja acasă' : '${summary.coveredCount} covered at home',
              style: style,
            ),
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

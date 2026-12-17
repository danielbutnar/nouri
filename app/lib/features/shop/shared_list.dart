// The household's shared list on the Shop tab (0013 Q11; phase 5 spec,
// "Household"): one list the household shops from, ticked by anyone, never
// saying who added or ticked what; prices shown unless the household hid
// them. Each line of the person's own list stays on their private shelf
// ("only for me") until they share it: items from a private plan default to
// private, because an item can reveal pregnancy or medicines (research/
// household §3.5).
//
// Only for a signed-in person in a household (a build with a backend). In
// the default and demo builds [sharedTicksProvider] is empty and nothing here
// is shown, so the Shop tab is exactly as before.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../common/format.dart';
import '../../design/design.dart';
import '../chat_me/widgets/sheets.dart';
import '../household/household_panel.dart';
import '../household/household_sync.dart';
import 'shop_copy.dart';

/// Ticks of the shared list by item id; empty outside a household. The shop
/// summary takes these over the person's own ticks for shared lines, so a
/// tick from anyone in the household shows on every member's list.
final sharedTicksProvider = Provider<Map<String, bool>>((ref) {
  final view = ref.watch(householdSyncProvider);
  if (!view.inHousehold) return const {};
  return {for (final i in view.list) i.id: i.ticked};
});

/// The person is in a household (a build with a backend, signed in).
final householdInProvider = Provider<bool>((ref) => ref.watch(householdSyncProvider.select((v) => v.inHousehold)));

/// The person's own basket with the shared list's ticks in place of the person's own for shared lines.
Set<String> basketWithShared(Set<String> own, Map<String, bool> shared) {
  if (shared.isEmpty) return own;
  return {
    for (final id in own)
      if (!shared.containsKey(id)) id,
    for (final MapEntry(:key, :value) in shared.entries)
      if (value) key,
  };
}

/// What goes on the shared list for one of the person's lines: name, the pack to buy, the aisle, the price. Never
/// what the recipes need in grams, and nothing about who.
SharedListItem sharedItemFor(ShoppingEntry entry, {bool ticked = false}) => SharedListItem(
  id: entry.line.id,
  name: entry.line.name,
  amount: entry.choice == null ? '' : packText(entry),
  category: entry.line.aisle,
  ticked: ticked,
  price: entry.priceBani,
);

/// The shared list: every item on it with its tick, and "Choose what to share".
///
/// The Shop tab stays built while another tab or a pushed page is in front (go_router's indexed stack mutes it with
/// [TickerMode]). So the section polls only while it is on screen, and coming back to it reads the household again
/// unless the last read is very recent ([HouseholdSync.refreshIfStale]): fresh ticks from the others without paying
/// reads for a tab nobody looks at (Spark: 50,000 reads a day; F3).
class SharedListSection extends ConsumerStatefulWidget {
  const SharedListSection({super.key, required this.ownEntries});

  /// The person's own lines to buy (for the private shelf sheet).
  final List<ShoppingEntry> ownEntries;

  @override
  ConsumerState<SharedListSection> createState() => _SharedListSectionState();
}

class _SharedListSectionState extends ConsumerState<SharedListSection> {
  bool? _onScreen;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final onScreen = TickerMode.valuesOf(context).enabled;
    // Back on screen after another tab or page: read again (the first build reads through [householdLiveProvider]).
    if (_onScreen == false && onScreen) unawaited(ref.read(householdSyncProvider.notifier).refreshIfStale());
    _onScreen = onScreen;
  }

  @override
  Widget build(BuildContext context) {
    final ownEntries = widget.ownEntries;
    if (_onScreen ?? true) ref.watch(householdLiveProvider);
    final view = ref.watch(householdSyncProvider);
    if (!view.inHousehold) {
      // Removed by the owner: the shared section does not just vanish without a word (review round 3).
      if (view.removedFrom case final name?) return RemovedFromHouseholdNote(name: name);
      return const SizedBox.shrink();
    }
    final sync = ref.read(householdSyncProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NouriSpace.x8,
      children: [
        SectionHeader('Shared with ${view.info?.name ?? 'the household'}', note: itemCount(view.list.length)),
        // A tick or share that did not reach the household is never shown as made without saying so.
        if (view.waiting > 0)
          NouriNote(text: waitingText(view.waiting))
        else if (view.problem case final p?)
          NouriNote(text: p),
        NouriCard(
          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Never read yet (Nouri opened without a connection, with changes waiting): only those show, and the
              // section says the rest is not known yet.
              if (view.info == null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: NouriSpace.x16),
                  child: Text(
                    "The shared list hasn't been read yet. It shows when you're online.",
                    style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                  ),
                )
              else if (view.list.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: NouriSpace.x16),
                  child: Text(
                    'Nothing shared yet. Your own items stay only yours until you share them.',
                    style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                  ),
                ),
              for (final (i, item) in view.list.indexed)
                _SharedLine(
                  item: item,
                  first: i == 0 && view.info != null,
                  hidePrice: view.hidePrices,
                  onTick: () => sync.tick(item.id, !item.ticked),
                ),
            ],
          ),
        ),
        NouriButton(
          label: 'Choose what to share',
          variant: NouriButtonVariant.secondary,
          expand: true,
          onPressed: () => showNouriSheet(context, PrivateShelfSheet(entries: ownEntries)),
        ),
      ],
    );
  }
}

class _SharedLine extends StatelessWidget {
  const _SharedLine({required this.item, required this.first, required this.hidePrice, required this.onTick});

  final SharedListItem item;
  final bool first;
  final bool hidePrice;
  final VoidCallback onTick;

  @override
  Widget build(BuildContext context) {
    final style = NouriText.bodyStrong.copyWith(
      color: item.ticked ? NouriColors.textMuted : NouriColors.ink,
      decoration: item.ticked ? TextDecoration.lineThrough : null,
    );
    return Container(
      foregroundDecoration: first
          ? null
          : const BoxDecoration(
              border: Border(top: BorderSide(color: NouriColors.lineDivider)),
            ),
      padding: const EdgeInsets.symmetric(vertical: NouriSpace.x4),
      child: Row(
        spacing: NouriSpace.x8,
        children: [
          Semantics(
            container: true,
            child: SizedBox(
              width: NouriSize.touch,
              height: NouriSize.touch,
              child: NouriTap(
                onTap: onTick,
                semanticLabel: 'Bought (shared): ${item.name}',
                selected: item.ticked,
                borderRadius: BorderRadius.circular(NouriRadius.small),
                child: Center(
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: item.ticked ? NouriColors.olive : NouriColors.surface,
                      border: Border.all(color: item.ticked ? NouriColors.olive : NouriColors.outlineDraft, width: 1.5),
                      borderRadius: BorderRadius.circular(NouriRadius.tag),
                    ),
                    alignment: Alignment.center,
                    child: item.ticked
                        ? const NouriIcon(NouriIcons.check, size: 14, strokeWidth: 3, color: NouriColors.surface)
                        : null,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: style),
                if (item.amount.isNotEmpty)
                  Text(item.amount, style: NouriText.caption.copyWith(color: NouriColors.textSecondary)),
              ],
            ),
          ),
          if (!hidePrice && item.price != null)
            Text(formatLei(item.price!), style: NouriText.bodyStrong.copyWith(fontFeatures: tabularFigures)),
        ],
      ),
    );
  }
}

/// The private shelf: one switch per line of the person's own list. Off ("Only for me") is the default; on puts
/// the line on the shared list, off again takes it back.
class PrivateShelfSheet extends ConsumerWidget {
  const PrivateShelfSheet({super.key, required this.entries});

  final List<ShoppingEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shared = ref.watch(householdSyncProvider.select((v) => v.sharedIds));
    final sync = ref.read(householdSyncProvider.notifier);
    return SheetScroll(
      child: NouriSheet(
        title: 'What to share',
        subtitle:
            'Items are only for you until you switch them on. The household sees the item, the pack and the price, '
            'never who shared or ticked it.',
        gap: NouriSpace.x8,
        children: [
          if (entries.isEmpty)
            Text('Your list is empty.', style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
          for (final e in entries)
            Row(
              spacing: NouriSpace.x12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.line.name, style: NouriText.bodyStrong),
                      Text(
                        shared.contains(e.line.id) ? 'Shared' : 'Only for me',
                        style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                      ),
                    ],
                  ),
                ),
                NouriSwitch(
                  value: shared.contains(e.line.id),
                  semanticLabel: 'Share ${e.line.name} with the household',
                  onChanged: (on) => on ? sync.share(sharedItemFor(e)) : sync.unshare(e.line.id),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

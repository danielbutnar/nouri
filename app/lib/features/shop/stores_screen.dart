// Me › Stores (and Shop › Add a store): which of the Monitorul Prețurilor
// chains the person uses, in their order, and the default the list is
// priced for. 0013 rule 5: the shops are the person's to change; Q8: one
// default shop, kept until the person changes it. Chains without prices in
// Nouri are offered too, and say so (research/prices: the Monitor is the
// one source, and its data is not flowing yet).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../chat_me/me_state.dart';
import '../chat_me/widgets/settings_rows.dart';
import 'shop_copy.dart';
import 'shop_state.dart';

/// The chains that have at least one price in Nouri's data: the demo's
/// example list, or the loaded price pack (none in the public build).
final storesWithPricesProvider = Provider<Set<Store>>((ref) {
  final repository = ref.watch(repositoryProvider);
  if (repository.library == null) return storesWithPrices(repository.shoppingLines);
  final pack = ref.watch(listPricePackProvider);
  if (pack == null) return const {};
  return {
    for (final store in Store.values)
      if (repository.library!.shop.classes.any((c) => pack.productsAt(store, c.id).isNotEmpty)) store,
  };
});

class StoresScreen extends ConsumerWidget {
  const StoresScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final withPrices = ref.watch(storesWithPricesProvider);
    final others = [
      for (final store in Store.values)
        if (!settings.stores.contains(store)) store,
    ];
    void toast(String text) => ref.read(toastProvider.notifier).show(text);
    final caption = NouriText.caption.copyWith(color: NouriColors.textMuted);

    return NouriBackPage(
      eyebrow: 'Prices for the shopping list',
      title: 'Stores',
      onBack: () => context.canPop() ? context.pop() : context.go(Routes.me),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x12, NouriSpace.gutter, 0),
          child: Text(
            'Shop prices the list at one store at a time. Pick the stores you use, put them in your order, '
            'and tap one to make it the default.',
            style: NouriText.body.copyWith(color: NouriColors.textSecondary),
          ),
        ),
        const GroupLabel('Your stores'),
        SettingsCard(
          rows: [
            for (final (index, store) in settings.stores.indexed)
              _StoreRow(
                store: store,
                isDefault: store == settings.store,
                status: storePriceStatus(store, withPrices),
                onMakeDefault: () {
                  if (store == settings.store) return;
                  controller.setStore(store);
                  toast('${storeName(store)} is your default store');
                },
                onUp: index > 0 ? () => controller.moveStore(store, -1) : null,
                onDown: index < settings.stores.length - 1 ? () => controller.moveStore(store, 1) : null,
                onRemove: settings.stores.length > 1
                    ? () {
                        controller.removeStore(store);
                        final next = ref.read(settingsProvider).store;
                        toast(
                          store == settings.store
                              ? '${storeName(store)} removed; ${storeName(next)} is now the default'
                              : '${storeName(store)} removed',
                        );
                      }
                    : null,
              ),
          ],
        ),
        if (settings.stores.length == 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x8, NouriSpace.gutter, 0),
            child: Text('Shop needs one store, so the last one stays.', style: caption),
          ),
        const GroupLabel('Add a store'),
        if (others.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
            child: Text('Every chain in the Monitorul Prețurilor is on your list.', style: caption),
          )
        else
          SettingsCard(
            rows: [
              for (final store in others)
                SettingsTapRow(
                  title: storeName(store),
                  subtitle: storePriceStatus(store, withPrices),
                  trailing: const NouriIcon(NouriIcons.plus, size: 18, strokeWidth: 1.8, color: NouriColors.paprika),
                  onTap: () {
                    controller.addStore(store);
                    toast('${storeName(store)} added');
                  },
                ),
            ],
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
          child: Text(
            "Nouri's prices are to come from the Competition Council's Monitorul Prețurilor, which lists these "
            'chains. A store without prices in Nouri yet still shows the packs to buy, and says it has no price; '
            'Nouri never borrows a price from another chain.',
            style: caption,
          ),
        ),
      ],
    );
  }
}

/// One of the person's stores: tap to make it the default; move it up or
/// down; remove it.
class _StoreRow extends StatelessWidget {
  const _StoreRow({
    required this.store,
    required this.isDefault,
    required this.status,
    required this.onMakeDefault,
    required this.onUp,
    required this.onDown,
    required this.onRemove,
  });

  final Store store;
  final bool isDefault;
  final String status;
  final VoidCallback onMakeDefault;
  final VoidCallback? onUp;
  final VoidCallback? onDown;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final name = storeName(store);
    // A missing move or remove leaves its space empty, so the rows line up
    // and nothing on screen does nothing.
    Widget slot(NouriIconData icon, String label, VoidCallback? onTap) => onTap == null
        ? const SizedBox.square(dimension: NouriSize.touch)
        : NouriIconButton(icon: icon, semanticLabel: label, iconSize: 18, strokeWidth: 1.8, onPressed: onTap);
    return Row(
      children: [
        Expanded(
          child: NouriTap(
            onTap: onMakeDefault,
            selected: isDefault,
            semanticLabel: isDefault ? '$name, default store. $status' : 'Make $name the default. $status',
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: NouriSpace.x2,
                  children: [
                    // A Wrap, so on a narrow phone the tag moves under the
                    // name instead of breaking the name mid-word.
                    Wrap(
                      spacing: NouriSpace.x8,
                      runSpacing: NouriSpace.x2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(name, style: NouriText.bodyStrong),
                        if (isDefault) const NouriTag('Default', style: TagStyle.small),
                      ],
                    ),
                    Text(status, style: NouriText.caption.copyWith(color: NouriColors.textMuted)),
                  ],
                ),
              ),
            ),
          ),
        ),
        slot(NouriIcons.arrowUp, 'Move $name up', onUp),
        RotatedBox(quarterTurns: 2, child: slot(NouriIcons.arrowUp, 'Move $name down', onDown)),
        slot(NouriIcons.close, 'Remove $name', onRemove),
      ],
    );
  }
}

/// Shop's picker when the person has more stores than fit in a segmented
/// control: every store in their order, the one in use ticked.
class StorePickerSheet extends ConsumerWidget {
  const StorePickerSheet({super.key, required this.onPick, required this.onEditStores});

  final ValueChanged<Store> onPick;
  final VoidCallback onEditStores;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final withPrices = ref.watch(storesWithPricesProvider);
    return NouriSheet(
      title: 'Price the list at',
      subtitle: 'Your stores, in your order',
      gap: NouriSpace.x12,
      children: [
        NouriCard(
          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
          child: Column(
            children: [
              for (final (i, store) in settings.stores.indexed) ...[
                if (i > 0) const CardDivider(),
                Semantics(
                  selected: store == settings.store,
                  child: SettingsTapRow(
                    title: storeName(store),
                    subtitle: storePriceStatus(store, withPrices),
                    trailing: store == settings.store
                        ? const NouriIcon(NouriIcons.check, size: 20, strokeWidth: 2.2, color: NouriColors.olive)
                        : null,
                    onTap: () {
                      Navigator.of(context).pop();
                      onPick(store);
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        NouriButton(
          label: 'Add or remove stores',
          variant: NouriButtonVariant.secondary,
          size: NouriButtonSize.medium,
          expand: true,
          onPressed: () {
            Navigator.of(context).pop();
            onEditStores();
          },
        ),
      ],
    );
  }
}

// The store list (Me › Stores, and "Add a store" on Shop) and how Shop
// follows it: one store shows its name only, two or three a segmented
// control, more a picker sheet. A chain without prices in Nouri says so on
// every line and in the totals; no price is borrowed or invented.
import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/shop/shop_screen.dart';
import 'package:nouri/features/shop/stores_screen.dart';
import 'package:nouri/features/shop/widgets/shop_line.dart';
import 'package:nouri/features/shop/widgets/totals_bar.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import 'shop_tester.dart' show reveal;

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(NouriApp)), listen: false);

Settings _settings(WidgetTester tester) => _container(tester).read(settingsProvider);

GoRouter _router(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Navigator).first));

String _location(WidgetTester tester) => _router(tester).routerDelegate.currentConfiguration.last.matchedLocation;

Finder _toast(String text) => find.descendant(of: find.byType(NouriToast), matching: find.text(text));

/// Taps [finder] on whatever page is on top, scrolling it into view first.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Future<void> _dismissToast(WidgetTester tester) async {
  await tester.pump(NouriDurations.toast);
  await tester.pumpAndSettle();
}

List<String?> _totals(WidgetTester tester) => [
  for (final e in find.descendant(of: find.byType(TotalsBar), matching: find.byType(Text)).evaluate())
    (e.widget as Text).data,
];

void main() {
  testWidgets('the store list shows your stores in order, and the Monitor chains to add', (tester) async {
    await pumpRoute(tester, Routes.stores);
    expect(find.text('Stores'), findsOneWidget);
    expect(find.text('YOUR STORES'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
    expect(find.text('Has prices in Nouri'), findsNWidgets(3));
    for (final chain in ['Carrefour', 'Mega Image', 'Penny', 'Profi', 'Selgros']) {
      expect(find.text(chain), findsOneWidget);
    }
    expect(find.text('No prices in Nouri yet'), findsNWidgets(5));
    // Lidl is first, so it cannot move up; Auchan is last.
    expect(find.bySemanticsLabel('Move Lidl up'), findsNothing);
    expect(find.bySemanticsLabel('Move Auchan down'), findsNothing);
  });

  testWidgets('every control on the store list does what it says', (tester) async {
    await pumpRoute(tester, Routes.stores);

    await _tap(tester, find.bySemanticsLabel('Move Kaufland up'));
    expect(_settings(tester).stores, [Store.kaufland, Store.lidl, Store.auchan]);
    await _tap(tester, find.bySemanticsLabel('Move Kaufland down'));
    expect(_settings(tester).stores, [Store.lidl, Store.kaufland, Store.auchan]);

    await _tap(tester, find.bySemanticsLabel(RegExp('^Make Auchan the default')));
    expect(_settings(tester).store, Store.auchan);
    expect(_toast('Auchan is your default store'), findsOneWidget);
    await _dismissToast(tester);

    await _tap(tester, find.text('Carrefour'));
    expect(_settings(tester).stores, [Store.lidl, Store.kaufland, Store.auchan, Store.carrefour]);
    expect(_toast('Carrefour added'), findsOneWidget);
    await _dismissToast(tester);

    await _tap(tester, find.bySemanticsLabel('Remove Auchan'));
    expect(_settings(tester).stores, [Store.lidl, Store.kaufland, Store.carrefour]);
    expect(_settings(tester).store, Store.lidl, reason: 'removing the default falls back to the first store');
    expect(_toast('Auchan removed; Lidl is now the default'), findsOneWidget);
    await _dismissToast(tester);

    await _tap(tester, find.bySemanticsLabel('Remove Kaufland'));
    await _dismissToast(tester);
    await _tap(tester, find.bySemanticsLabel('Remove Carrefour'));
    await _dismissToast(tester);
    // One store left: it cannot be removed, and the page says why.
    expect(_settings(tester).stores, [Store.lidl]);
    expect(find.bySemanticsLabel('Remove Lidl'), findsNothing);
    expect(find.text('Shop needs one store, so the last one stays.'), findsOneWidget);

    await _tap(tester, find.bySemanticsLabel('Back'));
    expect(_location(tester), Routes.me);
  });

  testWidgets('every chain added: the add list says so', (tester) async {
    await pumpRoute(tester, Routes.stores);
    for (final chain in ['Carrefour', 'Mega Image', 'Penny', 'Profi', 'Selgros']) {
      await _tap(tester, find.text(chain).last);
      await _dismissToast(tester);
    }
    expect(_settings(tester).stores.length, Store.values.length);
    expect(find.text('Every chain in the Monitorul Prețurilor is on your list.'), findsOneWidget);
  });

  testWidgets('Shop › Add a store opens the list; a fourth store turns the switch into a picker', (tester) async {
    await pumpRoute(tester, Routes.shop);
    expect(find.byType(NouriSegmented<Store>), findsOneWidget);
    await _tap(tester, find.text('Add a store'));
    expect(find.byType(StoresScreen), findsOneWidget);
    await _tap(tester, find.text('Carrefour'));
    await _tap(tester, find.bySemanticsLabel('Back'));
    expect(find.byType(ShopScreen), findsOneWidget);
    expect(find.byType(NouriSegmented<Store>), findsNothing);

    // The picker: every store in order, the one in use ticked.
    await _tap(tester, find.bySemanticsLabel('Prices at Lidl. Change store, 4 stores'));
    expect(find.text('Price the list at'), findsOneWidget);
    expect(find.descendant(of: find.byType(StorePickerSheet), matching: find.text('Carrefour')), findsOneWidget);
    await _tap(tester, find.descendant(of: find.byType(StorePickerSheet), matching: find.text('Kaufland')));
    expect(find.byType(StorePickerSheet), findsNothing);
    expect(_settings(tester).store, Store.kaufland);
    expect(_toast('Example prices from Kaufland, 14 Dec'), findsOneWidget);
    await _dismissToast(tester);

    // "Add or remove stores" in the picker leads to the list too.
    await _tap(tester, find.bySemanticsLabel('Prices at Kaufland. Change store, 4 stores'));
    await _tap(tester, find.text('Add or remove stores'));
    expect(find.byType(StoresScreen), findsOneWidget);
  });

  testWidgets('a chain without prices shows the packs, says "No price" and gives no total', (tester) async {
    await pumpRoute(tester, Routes.stores);
    await _tap(tester, find.text('Penny'));
    await _tap(tester, find.bySemanticsLabel(RegExp('^Make Penny the default')));
    await _tap(tester, find.bySemanticsLabel('Back'));
    _router(tester).go(Routes.shop);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No prices from Penny in Nouri yet, so there is no total. '
        'The packs are shown; prices will come from the Monitorul Prețurilor.',
      ),
      findsOneWidget,
    );
    final tomatoes = find.ancestor(of: find.text('Roșii'), matching: find.byType(ShopLine));
    expect(find.descendant(of: tomatoes, matching: find.text('No price')), findsOneWidget);
    expect(find.descendant(of: tomatoes, matching: find.text('1 kg, loose')), findsOneWidget);
    expect(find.textContaining(' lei'), findsNothing);
    expect(_totals(tester), ['LEFT TO BUY · 12', 'No prices', 'TOTAL FOR 0 OF 12', 'Not yet']);
    // No price, so no "up to" sum on what is left to check at home.
    await reveal(tester, find.text('Check at home (3)'));
    expect(find.textContaining(' lei'), findsNothing);
  });

  testWidgets('with one store Shop shows its name only, no switch', (tester) async {
    await pumpRoute(tester, Routes.stores);
    await _tap(tester, find.bySemanticsLabel('Remove Kaufland'));
    await _dismissToast(tester);
    await _tap(tester, find.bySemanticsLabel('Remove Auchan'));
    await _dismissToast(tester);
    _router(tester).go(Routes.shop);
    await tester.pumpAndSettle();
    expect(find.byType(NouriSegmented<Store>), findsNothing);
    expect(find.text('PRICES AT'), findsOneWidget);
    expect(find.text('Lidl'), findsOneWidget);
    expect(find.text('Add a store'), findsOneWidget);
  });
}

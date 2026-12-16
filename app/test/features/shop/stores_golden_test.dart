// Goldens at 390 x 844 for the store list and the Shop states it adds: a
// chain without prices, and the picker sheet for more than three stores.
// Regenerate: flutter test --update-goldens test/features/shop/stores_golden_test.dart
@Tags(['golden'])
library;

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';

Future<void> _golden(WidgetTester tester, String name) =>
    expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/$name.png'));

SettingsController _settings(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(NouriApp)), listen: false).read(settingsProvider.notifier);

Future<void> _settle(WidgetTester tester) async {
  await tester.pump(NouriDurations.toast);
  await tester.pumpAndSettle();
  await precacheImages(tester);
}

void main() {
  testWidgets('stores', (tester) async {
    await pumpRoute(tester, Routes.stores);
    await _golden(tester, 'stores');
  });

  testWidgets('shop at a chain without prices', (tester) async {
    await pumpRoute(tester, Routes.shop);
    _settings(tester).setStore(Store.penny);
    await _settle(tester);
    await _golden(tester, 'shop_no_prices');
  });

  testWidgets('shop store picker', (tester) async {
    await pumpRoute(tester, Routes.shop);
    _settings(tester)
      ..addStore(Store.carrefour)
      ..addStore(Store.megaImage);
    await _settle(tester);
    await tester.tap(find.bySemanticsLabel('Prices at Lidl. Change store, 5 stores'));
    await tester.pumpAndSettle();
    await _golden(tester, 'shop_store_picker');
  });
}

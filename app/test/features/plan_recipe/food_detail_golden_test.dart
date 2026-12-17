// Goldens of the food detail view (0006 point 1), opened from the onion of
// the sarmale recipe on the real food table: the table's values with their
// sources, and the same food with the person's own potassium value.
// Regenerate: flutter test --update-goldens test/features/plan_recipe/food_detail_golden_test.dart
@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/plan_recipe/food_detail_state.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';

Future<void> _pumpFood(WidgetTester tester, MemoryUserDataRepository store) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(store: store, demo: false),
      child: NouriApp(initialLocation: Routes.recipeFood('sarma-sour-cabbage-rolls', 20034)),
    ),
  );
  for (var i = 0; i < 15; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await precacheImages(tester);
}

void main() {
  testWidgets('food view: onion, values and sources', (tester) async {
    await _pumpFood(tester, setUpStore());
    await expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/food_detail.png'));
  });

  testWidgets('food view: onion with your own potassium value', (tester) async {
    final store = setUpStore();
    await UserRecords(store).save(foodOverridesRecord, {
      20034: {'potassium_mg': 250.5},
    });
    await _pumpFood(tester, store);
    await Scrollable.ensureVisible(tester.element(find.byKey(const ValueKey('nutrient-potassium_mg'))), alignment: 0.3);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await expectLater(find.byType(NouriApp), matchesGoldenFile('goldens/food_detail_own_value.png'));
  });
}

// Honest labels on Today (phase 3, done criterion 6): a checked recipe whose
// numbers are not known (an ingredient without a value in the food table)
// and a dish that has left the catalogue say "Not known yet", as the recipe
// screen does; only a mockup example dish is called an example.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/catalog.dart';
import 'package:nouri/data/demo_dishes.dart';
import 'package:nouri/data/repository.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/router.dart';

import '../support/pump.dart' show phone;
import '../support/seed.dart';

const _puttanesca = 'spaghetti-alla-puttanesca';
const _notKnown = "Not known yet: Nouri has no complete numbers for this dish, so it doesn't show a range.";
const _example = "Example dish: its numbers have no checked source yet, so Nouri doesn't show them.";

Future<ProviderContainer> _pumpToday(WidgetTester tester) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(store: setUpStore(), demo: false),
      child: const NouriApp(initialLocation: Routes.today),
    ),
  );
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  return ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
}

Future<void> _openDinner(WidgetTester tester, ProviderContainer app) async {
  app.read(todayProvider.notifier).toggle(TodayMeal.dinner);
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  test('puttanesca is a checked recipe whose numbers are not known (the case under test)', () {
    final app = ProviderContainer(overrides: testOverrides(store: setUpStore(), demo: false));
    addTearDown(app.dispose);
    final dish = app.read(repositoryProvider).dish(_puttanesca);
    expect(demoDishes.keys, isNot(contains(_puttanesca)));
    expect(dish.checked, isTrue);
    expect(dish.nutrientSource, isNull, reason: 'an ingredient has no energy value in the food table');
    expect(dish.isExample, isFalse);
  });

  test('a dish that left the catalogue is never an example dish', () {
    expect(missingDish('gone').isExample, isFalse);
  });

  testWidgets('Cook › Done cooking puttanesca: Today says "Not known yet", not "Example dish"', (tester) async {
    final app = await _pumpToday(tester);
    app.read(todayProvider.notifier).logDinnerFromCooking(_puttanesca);
    await _openDinner(tester, app);
    expect(app.read(todayProvider).dinner?.dishId, _puttanesca);
    await tester.scrollUntilVisible(find.text(_notKnown), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text(_notKnown), findsOneWidget);
    expect(find.text(_example), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a logged dinner whose recipe left the catalogue: "Not known yet"', (tester) async {
    final app = await _pumpToday(tester);
    app.read(todayProvider.notifier).logDinnerFromCooking('a-recipe-that-left');
    await _openDinner(tester, app);
    await tester.scrollUntilVisible(find.text(_notKnown), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text(_notKnown), findsOneWidget);
    expect(find.text(_example), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });
}

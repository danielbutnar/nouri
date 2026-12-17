// Independent review of "App on real data" (phase 3, criterion 6): the plan
// as a person who opens Nouri every day sees it, and the free evening's
// wording on days that are not today.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/demo_mode.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/plan_recipe/plan_state.dart';
import 'package:nouri/router.dart';

import '../support/pump.dart' show phone;
import '../support/seed.dart';

/// The family build on [store] as opened at [now].
ProviderContainer _openAt(UserDataRepository store, DateTime now) {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => now),
      userDataProvider.overrideWithValue(store),
      demoContentProvider.overrideWithValue(false),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('opened every morning for three weeks: always three cooking evenings in the plan', () async {
    // Found in review: the day the plan gained each morning was always a free
    // evening, so after a week of daily openings the plan had no dinner left.
    final store = setUpStore();
    List<String?>? yesterday;
    for (var i = 0; i < 21; i++) {
      final app = _openAt(store, demoNow.add(Duration(days: i)));
      final days = app.read(planProvider);
      final dinners = [for (final d in days) d.meal(MealSlot.dinner)?.dishId];
      expect(dinners.whereType<String>().length, 3, reason: 'day $i: $dinners');
      if (yesterday != null) expect(dinners.take(6), yesterday.skip(1), reason: 'day $i keeps the planned days');
      yesterday = dinners;
      await Future<void>.delayed(Duration.zero);
    }
  });

  testWidgets('a free evening says "tonight" only on today', (tester) async {
    tester.view
      ..physicalSize = phone
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(store: setUpStore(), demo: false),
        child: const NouriApp(initialLocation: Routes.plan),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final container = ProviderScope.containerOf(tester.element(find.byType(NouriApp)));
    final days = container.read(planProvider);
    expect(days.first.free, contains(MealSlot.dinner), reason: 'the mockup day starts with a free evening');
    expect(find.textContaining('Want to cook tonight?'), findsOneWidget);
    final later = days.indexWhere((d) => d.free.contains(MealSlot.dinner), 1);
    container.read(planSettingsProvider.notifier).select(later);
    await tester.pump();
    expect(find.textContaining('tonight'), findsNothing);
    expect(find.textContaining('Want to cook that evening?'), findsOneWidget);
  });

  testWidgets('a recipe without a range does not claim computed numbers', (tester) async {
    // spaghetti-alla-puttanesca has an ingredient without a value: "Not
    // known yet" on top, so the note below must not say the numbers are computed.
    tester.view
      ..physicalSize = phone
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(store: setUpStore(), demo: false),
        child: NouriApp(initialLocation: Routes.recipe('spaghetti-alla-puttanesca')),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Not known yet'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('Energy and protein per portion'), 300);
    expect(find.textContaining('are not shown yet'), findsOneWidget);
    expect(find.textContaining('are computed by Nouri'), findsNothing);
  });
}

// 0013 Q14: on the web the planner runs in time slices, yielding to the
// screen between them, without changing the plan. With
// planInSlicesProvider on (as on the web), the plan tab shows the dates at
// once, then the same plan, stored the same way, as the plan made at once.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/demo_mode.dart';
import 'package:nouri/data/demo_repository.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/plan_recipe/plan_screen.dart';
import 'package:nouri/features/plan_recipe/plan_state.dart';
import 'package:nouri/router.dart';

import '../support/pump.dart' show phone;
import '../support/seed.dart';

ProviderContainer _open(UserDataRepository store, {required bool slices}) {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => demoNow),
      userDataProvider.overrideWithValue(store),
      demoContentProvider.overrideWithValue(false),
      planInSlicesProvider.overrideWithValue(slices),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

List<String?> _dinners(List<PlanDay> days) => [for (final d in days) d.meal(MealSlot.dinner)?.dishId];

/// Lets the sliced run finish (each slice waits for the next event-loop turn).
Future<void> _settle(ProviderContainer app) async {
  for (var i = 0; i < 500 && app.read(planProvider).every((d) => d.meals.isEmpty && d.free.isEmpty); i++) {
    await Future<void>.delayed(Duration.zero);
  }
  // Any run a swap started.
  for (var i = 0; i < 500; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('off by default off the web', () {
    final app = ProviderContainer();
    addTearDown(app.dispose);
    expect(app.read(planInSlicesProvider), isFalse);
  });

  test('in slices: the dates at once, then the plan made at once, stored the same', () async {
    final syncStore = setUpStore(), slicedStore = setUpStore();
    final expected = _open(syncStore, slices: false).read(planProvider);

    final app = _open(slicedStore, slices: true);
    final waiting = app.read(planProvider);
    expect([for (final d in waiting) d.date], [for (final d in expected) d.date]);
    expect(waiting.every((d) => d.meals.isEmpty), isTrue, reason: 'nothing planned before the run ends');
    expect(slicedStore.documents['plan'], isNull, reason: 'nothing stored before the run ends');

    await _settle(app);
    final days = app.read(planProvider);
    expect(_dinners(days), _dinners(expected));
    expect([for (final d in days) d.free], [for (final d in expected) d.free]);
    expect(storedJson(slicedStore, 'plan'), storedJson(syncStore, 'plan'));

    // The next opening keeps the stored plan, in slices too.
    final again = _open(slicedStore, slices: true);
    await _settle(again);
    expect(_dinners(again.read(planProvider)), _dinners(expected));
  });

  test('a swap in slices gives the plan the swap gives at once', () async {
    final sync = _open(setUpStore(), slices: false);
    final app = _open(setUpStore(), slices: true);
    await _settle(app);
    final library = app.read(repositoryProvider).library!;
    final before = _dinners(app.read(planProvider));
    final pick = library.recipes.keys.firstWhere(
      (id) => library.recipes[id]!.meals.contains(MealType.dinner) && !before.contains(id),
    );
    sync.read(planProvider);
    sync.read(planSettingsProvider.notifier).swap(day: 0, slot: MealSlot.dinner, dishId: pick);
    app.read(planSettingsProvider.notifier).swap(day: 0, slot: MealSlot.dinner, dishId: pick);
    expect(_dinners(app.read(planProvider)), before, reason: 'the last plan shows until the new one is made');
    await _settle(app);
    expect(_dinners(app.read(planProvider)), _dinners(sync.read(planProvider)));
    expect(_dinners(app.read(planProvider)).first, pick);
  });

  test('a newer run wins: two quick swaps end on the second', () async {
    final app = _open(setUpStore(), slices: true);
    await _settle(app);
    final library = app.read(repositoryProvider).library!;
    final before = _dinners(app.read(planProvider));
    final picks = library.recipes.keys
        .where((id) => library.recipes[id]!.meals.contains(MealType.dinner) && !before.contains(id))
        .take(2)
        .toList();
    app.read(planSettingsProvider.notifier).swap(day: 0, slot: MealSlot.dinner, dishId: picks[0]);
    app.read(planSettingsProvider.notifier).swap(day: 0, slot: MealSlot.dinner, dishId: picks[1]);
    await _settle(app);
    expect(_dinners(app.read(planProvider)).first, picks[1]);
  });

  test('two quick swaps in slices give the plan the same two swaps give at once', () async {
    // The second swap must start from the plan the first one made, as it does
    // at once; else the web's plan would depend on how fast the person taps.
    final sync = _open(setUpStore(), slices: false);
    final app = _open(setUpStore(), slices: true);
    await _settle(app);
    final library = app.read(repositoryProvider).library!;
    final before = _dinners(app.read(planProvider));
    expect(before, _dinners(sync.read(planProvider)));
    final picks = library.recipes.keys
        .where((id) => library.recipes[id]!.meals.contains(MealType.dinner) && !before.contains(id))
        .take(2)
        .toList();
    for (final c in [sync, app]) {
      c.read(planSettingsProvider.notifier).swap(day: 0, slot: MealSlot.dinner, dishId: picks[0]);
      c.read(planSettingsProvider.notifier).swap(day: 3, slot: MealSlot.dinner, dishId: picks[1]);
    }
    await _settle(app);
    expect(_dinners(app.read(planProvider)), _dinners(sync.read(planProvider)));
    expect(app.read(planSettingsProvider).planned, sync.read(planSettingsProvider).planned);
  });

  test('a new length then a quick swap, in slices, give the plan they give at once', () async {
    final sync = _open(setUpStore(), slices: false);
    final app = _open(setUpStore(), slices: true);
    await _settle(app);
    sync.read(planProvider);
    final library = app.read(repositoryProvider).library!;
    final pick = library.recipes.keys.lastWhere((id) => library.recipes[id]!.meals.contains(MealType.dinner));
    for (final c in [sync, app]) {
      c.read(planSettingsProvider.notifier).apply(length: 14, startOffset: 0);
      c.read(planSettingsProvider.notifier).swap(day: 9, slot: MealSlot.dinner, dishId: pick);
    }
    await _settle(app);
    expect(_dinners(app.read(planProvider)), _dinners(sync.read(planProvider)));
    expect(app.read(planSettingsProvider).planned, sync.read(planSettingsProvider).planned);
  });

  testWidgets('the plan screen shows the plan made in slices', (tester) async {
    tester.view
      ..physicalSize = phone
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...testOverrides(store: setUpStore(), demo: false),
          planInSlicesProvider.overrideWithValue(true),
        ],
        child: const NouriApp(initialLocation: Routes.plan),
      ),
    );
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final container = ProviderScope.containerOf(tester.element(find.byType(PlanScreen)));
    final days = container.read(planProvider);
    final cook = days.indexWhere((d) => d.meal(MealSlot.dinner) != null);
    expect(cook, isNonNegative, reason: 'the plan was made');
    container.read(planSettingsProvider.notifier).select(cook);
    await tester.pump();
    final name = container.read(repositoryProvider).dish(days[cook].meal(MealSlot.dinner)!.dishId).name;
    expect(find.text(name), findsWidgets);
  });
}

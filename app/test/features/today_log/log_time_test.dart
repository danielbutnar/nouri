// Audit pre-pass FSD-4 / BC-2, BC-3, BC-8 and FSD-8: each log is stamped
// with the clock's time and goes on the clock's slot, a meal already logged
// is never replaced silently, the photo's sides are kept, and the empty
// lunch card waits for lunch.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nouri/app.dart';
import 'package:nouri/data/demo_repository.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/design/design.dart';
import 'package:nouri/features/chat_me/export/data_export.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/reminders/reminders_state.dart';
import 'package:nouri/features/today_log/learned_screen.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/features/today_log/today_screen.dart';
import 'package:nouri/router.dart';

import '../../support/pump.dart';
import '../../support/seed.dart';
import 'today_log_test.dart' show tapOn, tapText;

/// Today's calendar date, as the app keys it.
final _today = DateTime.utc(2026, 12, 16);

DateTime _at(int hour, int minute) => DateTime(2026, 12, 16, hour, minute);

/// Opens the app on [location] with a clock the test moves ([clock]).
Future<ProviderContainer> _open(
  WidgetTester tester, {
  required String location,
  required DateTime Function() clock,
  UserDataRepository? store,
  bool demo = true,
}) async {
  tester.view
    ..physicalSize = phone
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: testOverrides(store: store, clock: clock, demo: demo),
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: NouriApp(initialLocation: location),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

/// Opens [location], as the Add button does.
Future<void> _go(WidgetTester tester, String location) async {
  GoRouter.of(tester.element(find.byType(Navigator).first)).go(location);
  await tester.pumpAndSettle();
}

Finder _toast(String text) => find.descendant(of: find.byType(NouriToast), matching: find.text(text));

Future<void> _dismissToast(WidgetTester tester) async {
  await tester.pump(NouriDurations.toast);
  await tester.pumpAndSettle();
}

/// A finished setup whose today holds [day].
MemoryUserDataRepository _storeWith(TodayState day) =>
    storeWith((records) => unawaited(records.save(todayRecord(DemoRepository().bowls), day)));

LoggedMeal _meal(String dishId, String name, String time) =>
    LoggedMeal(dishId: dishId, name: name, portion: DemoRepository().bowls[1], time: time);

void main() {
  group('FSD-4 / BC-2: each log is stamped with the clock', () {
    testWidgets('usuals at 08:30 and 19:15 make a counted day, and the check-in sees two', (tester) async {
      var now = _at(8, 30);
      final store = setUpStore();
      final container = await _open(
        tester,
        location: Routes.add(Routes.today),
        clock: () => now,
        store: store,
        demo: false,
      );
      await tapText(tester, 'Iaurt cu miere');
      expect(_toast('Added: Iaurt cu miere'), findsOneWidget);
      expect(container.read(reminderRecordProvider).state.occasions[_today], 1);
      // One occasion: the evening check-in is still planned.
      expect(container.read(reminderScheduleProvider).plannedFor(_today), isNotEmpty);
      await _dismissToast(tester);

      now = _at(19, 15);
      await _go(tester, Routes.add(Routes.today));
      await tapText(tester, 'Un măr');
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(_toast('Added: Un măr. Second meal today, so today counts.'), findsOneWidget);

      // Stored: two times, two occasions.
      final today = storedJson(store, 'today')!['data']! as Map<String, Object?>;
      expect(
        [for (final item in today['extras']! as List<Object?>) (item! as Map<String, Object?>)['time']],
        ['08:30', '19:15'],
      );
      expect(container.read(reminderRecordProvider).state.occasions, {_today: 2});
      final reminders = storedJson(store, 'reminders')!['data']! as Map<String, Object?>;
      expect((reminders['state']! as Map<String, Object?>)['occasions'], {'2026-12-16': 2});
      // "It is skipped when you have logged two meals by then": nothing left.
      expect(container.read(reminderScheduleProvider).plannedFor(_today), isEmpty);
      expect(container.read(reminderScheduleProvider).active(_at(19, 45)), isNull);

      await tester.scrollUntilVisible(find.text('1 of 7 days counted'), 200, scrollable: find.byType(Scrollable).first);
      expect(find.text('1 of 7 days counted'), findsOneWidget);
      expect(find.text('Snack · 08:30'), findsOneWidget);
      expect(find.text('Snack · 19:15'), findsOneWidget);
    });

    testWidgets('a photo is stamped with the clock and goes on its slot: 08:40 is breakfast', (tester) async {
      final container = await _open(tester, location: Routes.portion, clock: () => _at(8, 40), store: setUpStore());
      await tapText(tester, 'Confirm: large bowl');
      expect(find.text("On today's card · breakfast".toUpperCase()), findsOneWidget);
      await tapText(tester, 'Back to Today');
      final today = container.read(todayProvider);
      expect(today.breakfast?.time, '08:40');
      expect(today.breakfast?.source, MealSource.photo);
      expect(today.lunch, isNull);
      expect(_toast('Breakfast added: Ciorbă de burtă'), findsOneWidget);
      expect(find.text('Large bowl · from your photo · with bread, hot pepper'), findsOneWidget);
    });
  });

  group('BC-3: a second photo never replaces the first lunch', () {
    testWidgets('lunch taken: the photo is its own entry, the toast says so, a new size corrects it', (tester) async {
      final store = _storeWith(TodayState(date: _today, lunch: _meal('ciorba', 'Ciorbă de perișoare', '12:30')));
      final container = await _open(tester, location: Routes.portion, clock: () => _at(13, 50), store: store);
      await tapText(tester, 'Confirm: large bowl');
      expect(find.text("On today's card · its own entry".toUpperCase()), findsOneWidget);
      // "Not right? Change the size" corrects the same entry, never adds twice.
      await tapText(tester, 'Not right? Change the size');
      await tapText(tester, 'Small bowl');
      await tapText(tester, 'Confirm: small bowl');
      expect(find.byType(LearnedScreen), findsOneWidget);
      await tapText(tester, 'Back to Today');

      final today = container.read(todayProvider);
      expect(today.lunch?.name, 'Ciorbă de perișoare');
      expect(today.lunch?.time, '12:30');
      expect(today.extras, hasLength(1));
      expect(today.extras.single.name, 'Ciorbă de burtă');
      expect(today.extras.single.time, '13:50');
      expect(today.extras.single.sides, ['bread', 'pepper']);
      expect(
        _toast(
          'Added: Ciorbă de burtă. Added as its own entry; lunch stays Ciorbă de perișoare. '
          'Second meal today, so today counts.',
        ),
        findsOneWidget,
      );
      expect(find.text('Lunch added: Ciorbă de burtă'), findsNothing);
      expect(find.text('with bread, hot pepper'), findsOneWidget);
    });

    testWidgets('a known bowl: the one-tap second photo keeps the first lunch', (tester) async {
      final store = storeWith((records) {
        unawaited(records.save(todayRecord(DemoRepository().bowls), TodayState(date: _today)));
        unawaited(records.save(settingsRecord, demoSettings().copyWith(bowlLearned: true)));
      });
      final container = await _open(tester, location: Routes.portion, clock: () => _at(13, 20), store: store);
      await tapText(tester, 'Confirm: large bowl');
      expect(container.read(todayProvider).lunch?.time, '13:20');
      await _dismissToast(tester);

      await _go(tester, Routes.add(Routes.today));
      await tapText(tester, 'Take a photo');
      await tapOn(tester, find.bySemanticsLabel('Take photo'));
      await tapText(tester, "That's right");
      final today = container.read(todayProvider);
      expect(today.lunch?.time, '13:20');
      expect(today.extras.single.name, 'Ciorbă de burtă');
      expect(find.textContaining('Added as its own entry; lunch stays Ciorbă de burtă'), findsOneWidget);
    });

    testWidgets('"Done cooking" keeps a dinner already logged and adds its own entry', (tester) async {
      final store = _storeWith(TodayState(date: _today, dinner: _meal('ciorba', 'Ciorbă de burtă', '19:00')));
      final container = await _open(tester, location: Routes.today, clock: () => _at(19, 40), store: store);
      container.read(todayProvider.notifier).logDinnerFromCooking('fasole');
      await tester.pumpAndSettle();
      final today = container.read(todayProvider);
      expect(today.dinner?.name, 'Ciorbă de burtă');
      expect(today.extras.single.time, '19:40');
      expect(find.textContaining('Added as its own entry; dinner stays Ciorbă de burtă'), findsOneWidget);
    });
  });

  group('BC-8: the tray sides are kept', () {
    testWidgets('stored, read back, shown and exported', (tester) async {
      final store = setUpStore();
      final container = await _open(tester, location: Routes.guess, clock: () => _at(13, 20), store: store);
      await tapText(tester, 'Extra smântână');
      await tapText(tester, "That's right");
      await tapText(tester, 'Confirm: large bowl');
      await tapText(tester, 'Back to Today');
      expect(container.read(todayProvider).lunch?.sides, ['bread', 'pepper', 'smantana']);
      expect(
        find.text('Large bowl · from your photo · 13:20 · with bread, hot pepper, extra smântână'),
        findsOneWidget,
      );

      final stored = storedJson(store, 'today')!['data']! as Map<String, Object?>;
      expect((stored['lunch']! as Map<String, Object?>)['sides'], ['bread', 'pepper', 'smantana']);
      final back = todayRecord(DemoRepository().bowls).decode(stored);
      expect(back.lunch?.sides, ['bread', 'pepper', 'smantana']);
      expect(back.lunch?.source, MealSource.photo);
      final records = buildExport(store, demoNow)['records']! as Map<String, Object?>;
      expect(records.toString(), contains('smantana'));
    });

    test('a meal stored before sides were kept reads with none, and its usual source', () {
      final record = todayRecord(DemoRepository().bowls);
      final old = record.decode({
        'date': '2026-12-16',
        'paused': false,
        'lunch': {'dishId': 'ciorba', 'name': 'Ciorbă de burtă', 'portion': 'usual', 'time': '13:20'},
        'extras': [
          {'name': 'Iaurt', 'picture': 'iaurt', 'time': '13:40'},
        ],
      });
      expect(old.lunch?.sides, isEmpty);
      expect(old.lunch?.sourceIn(MealSlot.lunch), MealSource.photo);
      expect(old.extras.single.sides, isEmpty);
    });
  });

  group('FSD-8: the empty lunch card waits for lunch', () {
    for (final (time, shown) in [(_at(7, 0), false), (_at(10, 29), false), (_at(10, 30), true), (_at(17, 0), true)]) {
      testWidgets('at ${time.hour}:${time.minute.toString().padLeft(2, '0')} it is ${shown ? 'shown' : 'not shown'}', (
        tester,
      ) async {
        await _open(tester, location: Routes.today, clock: () => time, store: setUpStore());
        expect(find.text('Add it if you like. A photo is enough.'), shown ? findsOneWidget : findsNothing);
      });
    }
  });

  test('slotAt reads the clock against the plan times', () {
    expect(slotAt(_at(0, 0)), MealSlot.breakfast);
    expect(slotAt(_at(10, 29)), MealSlot.breakfast);
    expect(slotAt(_at(10, 30)), MealSlot.lunch);
    expect(slotAt(_at(15, 59)), MealSlot.lunch);
    expect(slotAt(_at(16, 0)), MealSlot.dinner);
    expect(slotAt(_at(23, 59)), MealSlot.dinner);
  });
}

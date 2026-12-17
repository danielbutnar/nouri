// Every slice of the person's data is written, the app "reloads" (a new
// ProviderContainer on the same store) and the slice is read back. Also:
// day rollover by the local date, the first-run state, safety state across
// reloads, the migration hook and the shared_preferences store itself.
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/data/current_date.dart';
import 'package:nouri/data/demo_mode.dart';
import 'package:nouri/data/demo_repository.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/chat_state.dart';
import 'package:nouri/features/chat_me/household_state.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/features/food_prefs/food_prefs_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/plan_recipe/plan_state.dart';
import 'package:nouri/features/shop/shop_state.dart';
import 'package:nouri/features/today_log/log_demo.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/features/today_log/water_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../support/seed.dart';

/// A mutable clock, so a test can move to the next day.
class _Clock {
  _Clock(this.now);

  DateTime now;
}

/// Opens the app's state on [store] at [clock], as a reload would; the
/// family build unless [demo].
ProviderContainer _open(UserDataRepository store, _Clock clock, {bool demo = false}) {
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => clock.now),
      userDataProvider.overrideWithValue(store),
      demoContentProvider.overrideWithValue(demo),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

/// Adds [glasses] of 250 ml to today's water.
void _addGlasses(ProviderContainer app, int glasses) => app.read(waterLogProvider.notifier).addMl(glasses * 250);

/// Today's water in glasses of 250 ml.
int _glasses(ProviderContainer app) => app.read(todayWaterProvider) ~/ 250;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MemoryUserDataRepository store;
  late _Clock clock;

  setUp(() {
    store = MemoryUserDataRepository();
    clock = _Clock(demoNow);
  });

  ProviderContainer reload({bool demo = false}) => _open(store, clock, demo: demo);

  group('first run', () {
    test('starts from the documented defaults and stores nothing until a change', () {
      final app = reload();
      expect(app.read(userRecordsProvider).isFirstRun, isTrue);
      final today = app.read(todayProvider);
      expect(today.date, DateTime.utc(2026, 12, 16));
      expect(_glasses(app), 0);
      expect(today.paused, isFalse);
      expect(today.breakfast, isNull);
      expect(today.lunch, isNull);
      expect(today.extras, isEmpty);
      expect(app.read(planSettingsProvider).length, 7);
      expect(app.read(planStartProvider), DateTime.utc(2026, 12, 16));
      expect(app.read(shopChoicesProvider).inBasket, isEmpty);
      expect(app.read(settingsProvider).reminders, 1);
      expect(app.read(foodPreferencesProvider), FoodPreferences.none);
      // A new person's household is just them, eating one portion (0014).
      final household = app.read(householdProvider);
      expect(household.single.role, MemberRole.owner);
      expect(potPortions(household), 1);
      expect(app.read(emergencyHoldProvider), isFalse);
      // Before setup is finished nothing is stored, not even the plan Nouri
      // made (the same holds right after "Delete all my data").
      expect(store.keys, isEmpty);

      _addGlasses(app, 1);
      expect(store.keys, ['water']);
      expect(app.read(userRecordsProvider).isFirstRun, isFalse);
    });

    test('records are versioned JSON envelopes', () {
      final app = reload();
      app.read(todayProvider.notifier).pause();
      final envelope = storedJson(store, 'today')!;
      expect(envelope['version'], 2);
      expect(envelope['savedAt'], startsWith('2026-12-16T09:00'));
      expect(envelope['data'], {'date': '2026-12-16', 'paused': true, 'extras': <Object?>[]});
      _addGlasses(app, 2);
      final water = storedJson(store, 'water')!;
      expect(water['version'], 1);
      expect(water['data'], {
        'size': 'glass',
        'days': {'2026-12-16': 500},
      });
    });
  });

  group('each slice survives a reload', () {
    test('today: water, lunch, snacks and "Not today"', () {
      final before = reload();
      _addGlasses(before, 3);
      final today = before.read(todayProvider.notifier)
        ..addItems(LogDemo.usuals.take(2))
        ..pause();
      today.logLunch(
        LoggedMeal(
          dishId: 'ciorba',
          name: 'Ciorbă de burtă',
          portion: DemoRepository().bowls.last,
          time: LogDemo.lunchTime,
        ),
      );

      final reloaded = reload();
      final after = reloaded.read(todayProvider);
      expect(_glasses(reloaded), 3);
      expect(after.paused, isTrue);
      expect(after.lunch!.name, 'Ciorbă de burtă');
      expect(after.lunch!.portion.id, 'large');
      expect(after.lunch!.time, '13:20');
      expect([for (final item in after.extras) item.name], ['Iaurt cu miere', 'Un măr']);
    });

    test("today: the demo day's breakfast is read back", () {
      final seeded = demoStore();
      final app = _open(seeded, clock);
      final day = app.read(todayProvider);
      expect(day.breakfast!.dishId, 'ovaz');
      expect(day.breakfast!.time, '08:10');
      expect(_glasses(app), 5);
    });

    test('chat: answers and sent messages', () {
      reload().read(chatProvider.notifier)
        ..answerLunch(LunchAnswer.yes)
        ..answerBread(BreadAnswer.twoSlices)
        ..answerCookingFor(CookingFor.justMe)
        ..sendCoffee()
        ..sendWater();
      final app = reload();
      final chat = app.read(chatProvider);
      expect(chat.lunch, LunchAnswer.yes);
      expect(chat.bread, BreadAnswer.twoSlices);
      expect(chat.cookingFor, CookingFor.justMe);
      expect(chat.sentCoffee, isTrue);
      expect(chat.sentWater, isTrue);
      // What the chat logged is on Today too.
      expect(_glasses(app), ChatDemo.waterGlasses);
      expect(app.read(todayProvider).lunch, isNotNull);
    });

    // The demo's rotation plan; the planner's plan on real data is in
    // real_data_test.dart.
    test('plan: length, start and swaps', () {
      reload(demo: true).read(planSettingsProvider.notifier)
        ..apply(length: 14, startOffset: 1)
        ..swap(day: 2, slot: MealSlot.dinner, dishId: 'pui')
        ..select(4);
      expect(storedJson(store, 'plan')!['data'], {
        'start': '2026-12-17',
        'length': 14,
        'swaps': {
          '2': {'dinner': 'pui'},
        },
      });
      final app = reload(demo: true);
      final plan = app.read(planSettingsProvider);
      expect(plan.length, 14);
      expect(plan.startOffset, 1);
      expect(plan.swaps, {
        2: {MealSlot.dinner: 'pui'},
      });
      expect(plan.selectedDay, 0, reason: 'the selected day is not stored');
      expect(app.read(planProvider)[2].meal(MealSlot.dinner)!.dishId, 'pui');
    });

    test('shop: basket ticks and "ran out"', () {
      reload().read(shopChoicesProvider.notifier)
        ..toggleBasket('rosii')
        ..toggleBasket('ceapa')
        ..toggleBasket('rosii')
        ..toggleRanOut('ulei');
      final choices = reload().read(shopChoicesProvider);
      expect(choices.inBasket, {'ceapa'});
      expect(choices.ranOut, {'ulei'});
    });

    test('settings: every field', () {
      reload().read(settingsProvider.notifier)
        ..toggleNumbers()
        ..setLanguage(Language.romanian)
        ..setAddress(Address.formal)
        ..moreReminders()
        ..moreReminders()
        ..setStore(Store.kaufland)
        ..setUsualBowl('small');
      final settings = reload().read(settingsProvider);
      expect(settings.numbers, isFalse);
      expect(settings.language, Language.romanian);
      expect(settings.address, Address.formal);
      expect(settings.reminders, 3);
      expect(settings.store, Store.kaufland);
      expect(settings.stores, defaultStores);
      expect(settings.usualBowl, 'small');
      expect(settings.bowlLearned, isTrue, reason: 'a bowl chosen in Me is not overwritten by the next photo');
      expect(settings.garmin, isFalse, reason: 'nothing connects Garmin yet');
    });

    test('household (demo build): shares and who sees the plan, on top of the seed members', () {
      reload(demo: true).read(householdProvider.notifier)
        ..more('ana')
        ..less('mihai')
        ..toggleSharing('ana');
      final members = {for (final m in reload(demo: true).read(householdProvider)) m.id: m};
      expect(members['ana']!.portions, 1.5);
      expect(members['ana']!.seesPlan, isFalse);
      expect(members['mihai']!.portions, 0.5, reason: 'already at the smallest share');
      expect(members['you']!.portions, 1.5);
      expect(members['you']!.name, 'You', reason: 'names come from the seed, not the record');
    });
  });

  group('safety state (0003)', () {
    test('an emergency hold survives a reload until "I\'m safe now"', () {
      reload().read(safetyProvider.notifier).hold(chestPainStop);
      final again = reload();
      expect(again.read(emergencyHoldProvider), isTrue);
      // Opening the emergency screen again after the reload is the same emergency.
      again.read(safetyProvider.notifier).hold(chestPainStop);
      expect(again.read(safetyProvider).events, hasLength(1));
      expect(again.read(safetyProvider).events.single.at, demoNow);

      again.read(safetyProvider.notifier).release();
      expect(reload().read(emergencyHoldProvider), isFalse);
    });

    test('telling the household is kept, and a new emergency asks again', () {
      final app = reload();
      app.read(safetyProvider.notifier)
        ..hold(_stop('first'))
        ..release()
        ..tellHousehold();
      expect(reload().read(toldHouseholdProvider), isTrue);

      final next = reload();
      next.read(safetyProvider.notifier).hold(_stop('second'));
      expect(next.read(toldHouseholdProvider), isFalse);
      expect([for (final e in reload().read(safetyProvider).events) e.message], ['first', 'second']);
    });

    test('the emergency hold does not end with the day', () {
      reload().read(safetyProvider.notifier).hold(chestPainStop);
      clock.now = DateTime(2026, 12, 17, 7);
      expect(reload().read(emergencyHoldProvider), isTrue);
    });
  });

  group('day rollover by the local date', () {
    test('a reload on the next day starts an empty day; settings and the shop stay', () {
      final before = reload();
      _addGlasses(before, 4);
      before.read(todayProvider.notifier).pause();
      before.read(chatProvider.notifier).sendCoffee();
      before.read(settingsProvider.notifier).toggleNumbers();
      before.read(shopChoicesProvider.notifier).toggleBasket('rosii');

      clock.now = DateTime(2026, 12, 17, 0, 0, 30);
      final after = reload();
      final today = after.read(todayProvider);
      expect(today.date, DateTime.utc(2026, 12, 17));
      expect(_glasses(after), 0);
      expect(after.read(waterWeekProvider).map((d) => d.ml).toList(), [0, 0, 0, 0, 0, 1000, 0]);
      expect(today.paused, isFalse, reason: '"Not today" ends with the day');
      expect(today.extras, isEmpty);
      expect(after.read(chatProvider).sentCoffee, isFalse);
      expect(after.read(settingsProvider).numbers, isFalse);
      expect(after.read(shopChoicesProvider).inBasket, {'rosii'});
    });

    test('just before midnight it is still the same day', () {
      _addGlasses(reload(), 2);
      clock.now = DateTime(2026, 12, 16, 23, 59, 59);
      expect(_glasses(reload()), 2);
    });

    test('an open app turns to the new day when the date changes', () {
      final app = reload();
      _addGlasses(app, 6);
      app.read(todayProvider.notifier).pause();
      clock.now = DateTime(2026, 12, 17, 8);
      app.read(currentDateProvider.notifier).check();
      expect(app.read(todayProvider).date, DateTime.utc(2026, 12, 17));
      expect(_glasses(app), 0);
      expect(app.read(todayProvider).paused, isFalse);
      expect(app.read(planStartProvider), DateTime.utc(2026, 12, 17));
    });

    test('a plan from an earlier day rolls forward and keeps each swap on its date', () {
      reload(demo: true).read(planSettingsProvider.notifier)
        ..apply(length: 7, startOffset: 0)
        ..swap(day: 1, slot: MealSlot.dinner, dishId: 'pui')
        ..swap(day: 4, slot: MealSlot.lunch, dishId: 'vinete');
      clock.now = DateTime(2026, 12, 18, 9);
      final app = reload(demo: true);
      final plan = app.read(planSettingsProvider);
      expect(app.read(planStartProvider), DateTime.utc(2026, 12, 18));
      expect(plan.length, 7);
      expect(plan.swaps, {
        2: {MealSlot.lunch: 'vinete'},
      });
      // Sunday 20 December still has the swapped lunch.
      final days = app.read(planProvider);
      expect(days[2].date, DateTime.utc(2026, 12, 20));
      expect(days[2].meal(MealSlot.lunch)!.dishId, 'vinete');
    });

    test('the dishes of a date do not change from one day to the next', () {
      // Once setup is finished, the plan Nouri made is kept, so the same
      // dinners show tomorrow and the list stays what was shopped.
      final setUp = reload();
      setUp
          .read(profileProvider.notifier)
          .save(setUp.read(profileProvider).copyWith(completedOn: DateTime.utc(2026, 12, 1)));
      final first = reload().read(planProvider);
      expect(store.keys, contains('plan'));
      clock.now = DateTime(2026, 12, 17, 9);
      final next = reload().read(planProvider);
      expect(next.first.date, first[1].date);
      expect(next.first.meals.map((m) => m.dishId), first[1].meals.map((m) => m.dishId));
    });
  });

  group('stores and water', () {
    test('stores: the list, its order and the default survive a reload', () {
      reload().read(settingsProvider.notifier)
        ..addStore(Store.carrefour)
        ..moveStore(Store.carrefour, -3)
        ..removeStore(Store.auchan)
        ..setStore(Store.carrefour);
      final settings = reload().read(settingsProvider);
      expect(settings.stores, [Store.carrefour, Store.lidl, Store.kaufland]);
      expect(settings.store, Store.carrefour);
      expect(storedJson(store, 'settings')!['version'], 3);
    });

    test('removing the default makes the first store the default; the last store stays', () {
      final app = reload();
      final settings = app.read(settingsProvider.notifier)
        ..setStore(Store.kaufland)
        ..removeStore(Store.kaufland);
      expect(app.read(settingsProvider).store, Store.lidl);
      settings
        ..removeStore(Store.lidl)
        ..removeStore(Store.auchan);
      expect(app.read(settingsProvider).stores, [Store.auchan]);
      expect(app.read(settingsProvider).store, Store.auchan);
    });

    test('picking a store not on the list adds it', () {
      final app = reload();
      app.read(settingsProvider.notifier).setStore(Store.profi);
      expect(app.read(settingsProvider).stores, [...defaultStores, Store.profi]);
    });

    test('settings version 2 (three fixed stores) keeps its store and gets the three', () {
      store.documents['settings'] = jsonEncode({
        'version': 2,
        'data': {
          'numbers': true,
          'language': 'english',
          'address': 'informal',
          'reminders': 1,
          'store': 'auchan',
          'usualBowl': 'usual',
          'garmin': true,
        },
      });
      final settings = reload().read(settingsProvider);
      expect(settings.store, Store.auchan);
      expect(settings.stores, defaultStores);
    });

    test('today version 1 hands its glasses to the water log, once', () {
      store.documents['today'] = jsonEncode({
        'version': 1,
        'data': {'date': '2026-12-16', 'paused': false, 'water': 3, 'extras': <Object?>[]},
      });
      final app = reload();
      expect(_glasses(app), 3);
      expect(app.read(todayProvider).paused, isFalse);
      _addGlasses(app, 1);
      expect(_glasses(reload()), 4);
    });

    test("an older day's glasses are not today's", () {
      store.documents['today'] = jsonEncode({
        'version': 1,
        'data': {'date': '2026-12-15', 'paused': false, 'water': 3, 'extras': <Object?>[]},
      });
      expect(_glasses(reload()), 0);
    });

    test('the water log keeps two weeks and the drink size', () {
      final app = reload();
      _addGlasses(app, 2);
      app.read(waterLogProvider.notifier).setSize(DrinkSize.bottle);
      clock.now = DateTime(2026, 12, 29, 9);
      final later = reload();
      expect(later.read(waterLogProvider).days.keys, [DateTime.utc(2026, 12, 16)]);
      later.read(waterLogProvider.notifier).addOne();
      clock.now = DateTime(2026, 12, 30, 9);
      final after = reload();
      after.read(waterLogProvider.notifier).addOne();
      expect(after.read(waterLogProvider).days, {DateTime.utc(2026, 12, 29): 500, DateTime.utc(2026, 12, 30): 500});
      expect(after.read(waterLogProvider).size, DrinkSize.bottle);
    });
  });

  group('records', () {
    final v2 = RecordType<int>(
      key: 'counter',
      version: 2,
      encode: (value) => {'count': value},
      decode: (data) => data['count']! as int,
      migrate: (data, from) =>
          from == 1 ? {'count': int.parse(data['n']! as String)} : RecordType.noMigration(data, from),
    );

    test('an older record goes through the migration hook', () {
      store.documents['counter'] = jsonEncode({
        'version': 1,
        'data': {'n': '41'},
      });
      expect(UserRecords(store).load(v2), 41);
    });

    test('a record without a migration path starts fresh', () {
      store.documents['counter'] = jsonEncode({
        'version': 0,
        'data': {'n': '1'},
      });
      expect(UserRecords(store).load(v2), isNull);
    });

    test('a record from a newer app or a corrupt one starts fresh and is left as it was', () {
      final newer = jsonEncode({
        'version': 3,
        'data': {'count': 1},
      });
      store.documents['counter'] = newer;
      expect(UserRecords(store).load(v2), isNull);
      expect(store.documents['counter'], newer);

      store.documents['counter'] = '{not json';
      expect(UserRecords(store).load(v2), isNull);
    });

    test('a corrupt slice falls back to its default instead of crashing', () {
      store.documents['settings'] = jsonEncode({
        'version': 1,
        'data': {'numbers': 'yes'},
      });
      store.documents['today'] = 'garbage';
      final app = reload();
      expect(app.read(settingsProvider).numbers, isTrue);
      expect(app.read(todayProvider).breakfast, isNull);
      expect(_glasses(app), 0);
    });
  });

  group('shared_preferences store', () {
    setUp(() => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData({'other': 'kept'}));

    test('writes, reopens and reads back; delete all removes only Nouri keys', () async {
      final first = await LocalUserDataRepository.open();
      final app = _open(first, clock);
      _addGlasses(app, 3);
      app.read(todayProvider.notifier).pause();
      app.read(settingsProvider.notifier).setStore(Store.auchan);
      await pumpEventQueue();

      final reopened = await LocalUserDataRepository.open();
      expect(reopened.keys, {'water', 'today', 'settings'});
      final again = _open(reopened, clock);
      expect(_glasses(again), 3);
      expect(again.read(settingsProvider).store, Store.auchan);

      await again.read(userRecordsProvider).deleteAll();
      final afterDelete = await LocalUserDataRepository.open();
      expect(afterDelete.keys, isEmpty);
      expect(await SharedPreferencesAsync().getAll(), {'other': 'kept'});
    });
  });
}

/// A stop like the chest-pain one, raised by [message].
RedFlagStop _stop(String message) =>
    RedFlagStop(id: chestPainStop.id, message: message, headline: chestPainStop.headline, steps: chestPainStop.steps);

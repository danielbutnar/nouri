// Test fixtures for stored data: a fixed clock on the mockup's day, and the
// mockup's demo day (breakfast oats, 5 glasses of water) and its two
// dislikes as stored records, so goldens and flow tests show mockup A. The
// real app starts empty.
import 'dart:async';
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:nouri/data/demo_mode.dart';
import 'package:nouri/data/demo_repository.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/chat_me/me_state.dart';
import 'package:nouri/features/chat_me/safety_state.dart';
import 'package:nouri/features/cut_down/cut_down_flags.dart';
import 'package:nouri/features/food_prefs/food_prefs_state.dart';
import 'package:nouri/features/onboarding/profile_state.dart';
import 'package:nouri/features/today_log/log_demo.dart';
import 'package:nouri/features/today_log/today_log_state.dart';
import 'package:nouri/features/today_log/water_state.dart';

/// Mockup A's day: Wednesday 16 December 2026, 09:00 local time.
final demoNow = DateTime(2026, 12, 16, 9);

/// Today's record on the mockup's demo day.
TodayState demoDay(DateTime now) {
  final bowls = DemoRepository().bowls;
  return TodayState(
    date: calendarDate(now),
    breakfast: LoggedMeal(
      dishId: LogDemo.breakfastDishId,
      name: DemoRepository().dish(LogDemo.breakfastDishId).name,
      portion: bowls.firstWhere((b) => b.id == 'usual'),
      time: LogDemo.breakfastTime,
    ),
  );
}

/// The demo day's water: [LogDemo.waterStart] glasses of 250 ml.
WaterLog demoWater(DateTime now) => WaterLog(days: {calendarDate(now): LogDemo.waterStart * DrinkSize.glass.ml});

/// A store holding a finished setup ([demoProfile]) and what [write]
/// saves, as the app would have written it. (Memory writes finish
/// synchronously.) Tests of setup itself start from an empty
/// [MemoryUserDataRepository] instead.
MemoryUserDataRepository storeWith(void Function(UserRecords records) write) {
  final store = MemoryUserDataRepository();
  final records = UserRecords(store, clock: () => demoNow);
  unawaited(records.save(profileRecord, demoProfile()));
  write(records);
  return store;
}

/// Mockup A's settings: the defaults.
Settings demoSettings() => Settings(usualBowl: closestPortion(DemoRepository().bowls, LogDemo.photoVolumeMl).id);

/// The two dislikes mockup A shows (liver and mushrooms), now in the food
/// preferences record (a real first run has none).
FoodPreferences demoFoodPreferences() =>
    FoodPreferences.none.withFood('liver', const FoodMark.dislike()).withFood('mushrooms', const FoodMark.dislike());

/// A finished setup: an adult who answered the eating questions (negative
/// screen) and shared nothing else, so the screens behind setup open. No
/// name, so Me shows "You" as in the mockup.
Profile demoProfile() => Profile(
  birthDate: DateTime.utc(1990, 5, 1),
  sex: Sex.male,
  eatingScreen: EatingScreen(
    takenOn: DateTime.utc(2026, 12, 16),
    positive: false,
    history: EatingDisorderHistory.no,
    restrictsForOtherReasons: false,
  ),
  completedOn: DateTime.utc(2026, 12, 16),
);

/// A store holding only a finished setup: the first day after setup.
MemoryUserDataRepository setUpStore() => storeWith((_) {});

/// The demo dishes as if their numbers had a checked source, to test how
/// sourced numbers show (the real demo dishes are examples: no numbers).
class SourcedDemoRepository extends DemoRepository {
  @override
  Map<String, Dish> get dishes => {
    for (final d in super.dishes.values)
      d.id: Dish(
        id: d.id,
        name: d.name,
        subtitle: d.subtitle,
        picture: d.picture,
        minutes: d.minutes,
        level: d.level,
        perPortion: d.perPortion,
        nutrientSource: 'test fixture',
      ),
  };

  @override
  Dish dish(String id) => dishes[id] ?? (throw ArgumentError.value(id, 'id', 'No such dish'));
}

/// A store with the mockup's demo day and settings.
MemoryUserDataRepository demoStore() => storeWith((records) {
  unawaited(records.save(todayRecord(DemoRepository().bowls), demoDay(demoNow)));
  unawaited(records.save(waterRecord, demoWater(demoNow)));
  unawaited(records.save(settingsRecord, demoSettings()));
  unawaited(records.save(foodPreferencesRecord, demoFoodPreferences()));
});

/// The demo day while an emergency holds: what a red flag (the demo link)
/// stores before the emergency screen opens. The router opens that screen
/// only while a hold stands.
MemoryUserDataRepository emergencyStore() {
  final store = demoStore();
  unawaited(
    UserRecords(store, clock: () => demoNow).save(
      safetyRecord,
      SafetyState(
        hold: true,
        events: [SafetyEvent(at: demoNow, message: chestPainStop.message, rule: chestPainStop.id)],
      ),
    ),
  );
  return store;
}

/// The demo day after "I'm safe now" ended today's emergency: what the
/// Safe screen needs to open (the router sends it to Today otherwise, audit
/// pre-pass B1). [rule], [lang] and [pause] stand for the emergency that
/// fired (a part 2.1 one starts a pause). [base] is the store to add it to
/// (default: the demo day; the family build's tests pass [setUpStore]).
MemoryUserDataRepository safeStore({
  MemoryUserDataRepository? base,
  String rule = 'chest-pain',
  String message = 'Chest pain with trouble breathing',
  String lang = 'en',
  SafetyPause? pause,
  Settings? settings,
  bool toldHousehold = false,
}) {
  final store = base ?? demoStore();
  final records = UserRecords(store, clock: () => demoNow);
  unawaited(
    records.save(
      safetyRecord,
      SafetyState(
        toldHousehold: toldHousehold,
        pause: pause,
        events: [SafetyEvent(at: demoNow, message: message, rule: rule, lang: lang)],
      ),
    ),
  );
  if (settings != null) unawaited(records.save(settingsRecord, settings));
  return store;
}

/// Overrides every test app uses: the fixed clock and [store] (default: the
/// demo day). [clock] replaces the fixed clock with one the test moves.
///
/// [demo] picks the build: true (the default) shows mockup A's demo content
/// (the household of three, the typed chat), as the goldens do; false is
/// the family build, where a new person's household is just them.
/// [cutDown] stands for `--dart-define=NOURI_CUT_DOWN=...` (default: none,
/// as in the Pages and CI builds).
List<Override> testOverrides({
  UserDataRepository? store,
  DateTime? now,
  DemoRepository? repository,
  bool demo = true,
  DateTime Function()? clock,
  Set<CutDownKind> cutDown = const {},
}) => [
  clockProvider.overrideWithValue(clock ?? () => now ?? demoNow),
  demoContentProvider.overrideWithValue(demo),
  cutDownFlagProvider.overrideWithValue(cutDown),
  userDataProvider.overrideWithValue(store ?? demoStore()),
  if (repository != null) repositoryProvider.overrideWithValue(repository),
];

/// Decodes what [store] holds under [key], for checks on the stored JSON.
Map<String, Object?>? storedJson(MemoryUserDataRepository store, String key) {
  final text = store.documents[key];
  return text == null ? null : jsonDecode(text) as Map<String, Object?>;
}

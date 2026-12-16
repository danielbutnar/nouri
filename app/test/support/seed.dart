// Test fixtures for stored data: a fixed clock on the mockup's day and the
// mockup's demo day (breakfast oats, 5 glasses of water) as a stored record,
// so goldens and flow tests show mockup A. The real app starts empty.
import 'dart:async';
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:nouri/data/demo_repository.dart';
import 'package:nouri/data/storage/records.dart';
import 'package:nouri/data/storage/user_data_repository.dart';
import 'package:nouri/features/today_log/log_demo.dart';
import 'package:nouri/features/today_log/today_log_state.dart';

/// Mockup A's day: Wednesday 16 December 2026, 09:00 local time.
final demoNow = DateTime(2026, 12, 16, 9);

/// Today's record on the mockup's demo day.
TodayState demoDay(DateTime now) {
  final bowls = DemoRepository().bowls;
  return TodayState(
    date: calendarDate(now),
    water: LogDemo.waterStart,
    breakfast: LoggedMeal(
      dishId: LogDemo.breakfastDishId,
      name: DemoRepository().dish(LogDemo.breakfastDishId).name,
      portion: bowls.firstWhere((b) => b.id == 'usual'),
      time: LogDemo.breakfastTime,
    ),
  );
}

/// A store holding what [write] saves, as the app would have written it.
/// (Memory writes finish synchronously.)
MemoryUserDataRepository storeWith(void Function(UserRecords records) write) {
  final store = MemoryUserDataRepository();
  write(UserRecords(store, clock: () => demoNow));
  return store;
}

/// A store with the mockup's demo day.
MemoryUserDataRepository demoStore() =>
    storeWith((records) => unawaited(records.save(todayRecord(DemoRepository().bowls), demoDay(demoNow))));

/// Overrides every test app uses: the fixed clock and [store] (default: the
/// demo day).
List<Override> testOverrides({UserDataRepository? store, DateTime? now}) => [
  clockProvider.overrideWithValue(() => now ?? demoNow),
  userDataProvider.overrideWithValue(store ?? demoStore()),
];

/// Decodes what [store] holds under [key], for checks on the stored JSON.
Map<String, Object?>? storedJson(MemoryUserDataRepository store, String key) {
  final text = store.documents[key];
  return text == null ? null : jsonDecode(text) as Map<String, Object?>;
}

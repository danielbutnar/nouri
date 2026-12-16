// Water on Today and its detail page: what was drunk each day (ml, by local
// date), the drink size the person logs with, and the range the engine
// works out from their answers (engine hydration.dart, from
// research/areas/08-hydration.md). Kept on the device (0009) for two weeks,
// enough for the week view; older days are dropped when the log is saved.
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/storage/records.dart';
import '../onboarding/profile_state.dart';

/// Days of drinks kept on the device.
const waterDaysKept = 14;

@immutable
class WaterLog {
  const WaterLog({this.days = const {}, this.size = DrinkSize.glass});

  /// Millilitres of drinks by calendar date (UTC midnight, engine dates.dart).
  final Map<DateTime, int> days;

  /// What one tap of + or − adds or takes off.
  final DrinkSize size;

  int on(DateTime date) => days[date] ?? 0;

  WaterLog copyWith({Map<DateTime, int>? days, DrinkSize? size}) =>
      WaterLog(days: days ?? this.days, size: size ?? this.size);
}

/// The water log, version 1: `{"size": "glass", "days": {"2026-12-16": 1250}}`.
final waterRecord = RecordType<WaterLog>(
  key: 'water',
  version: 1,
  encode: (log) => {
    'size': log.size.name,
    'days': {for (final MapEntry(:key, :value) in log.days.entries) isoDate(key): value},
  },
  decode: (data) => WaterLog(
    size: DrinkSize.values.asNameMap()[data['size']] ?? DrinkSize.glass,
    days: {
      for (final MapEntry(:key, :value) in (data['days'] as Json).entries)
        parseIsoDate(key): (value as int).clamp(0, maxLoggedDayMl),
    },
  ),
);

final waterLogProvider = NotifierProvider<WaterController, WaterLog>(WaterController.new);

class WaterController extends Notifier<WaterLog> with PersistedNotifier<WaterLog> {
  @override
  RecordType<WaterLog> get record => waterRecord;

  @override
  WaterLog build() => loadStored() ?? _fromTodayRecord() ?? const WaterLog();

  DateTime get _today => ref.read(currentDateProvider);

  /// One drink of the chosen size more today.
  void addOne() => addMl(state.size.ml);

  /// One drink of the chosen size less today, never below 0.
  void removeOne() => addMl(-state.size.ml);

  /// [ml] more today (negative: less), kept between 0 and the engine's
  /// daily ceiling.
  void addMl(int ml) {
    final today = _today;
    final oldest = addDays(today, -(waterDaysKept - 1));
    state = state.copyWith(
      days: {
        for (final MapEntry(:key, :value) in state.days.entries)
          if (!key.isBefore(oldest) && key != today) key: value,
        today: addDrink(state.on(today), ml),
      },
    );
  }

  void setSize(DrinkSize size) => state = state.copyWith(size: size);

  /// Before the water log existed, Today's record (version 1) held today's
  /// glasses of 250 ml. Read once, so an update keeps today's count.
  WaterLog? _fromTodayRecord() {
    final text = ref.watch(userRecordsProvider).repository.read('today');
    if (text == null) return null;
    try {
      final envelope = jsonDecode(text) as Json;
      if (envelope['version'] != 1) return null;
      final data = envelope['data'] as Json;
      final glasses = data['water'] as int? ?? 0;
      if (glasses <= 0 || parseIsoDate(data['date'] as String) != ref.watch(currentDateProvider)) return null;
      return WaterLog(days: {ref.watch(currentDateProvider): glasses * DrinkSize.glass.ml});
    } on Object {
      return null;
    }
  }
}

/// Millilitres drunk today.
final todayWaterProvider = Provider<int>((ref) => ref.watch(waterLogProvider).on(ref.watch(currentDateProvider)));

/// The drinks range for the person, from their answers (engine
/// [fluidTarget]).
final fluidTargetProvider = Provider<FluidTarget>((ref) {
  ref.watch(currentDateProvider); // a birthday can change the range
  return fluidTarget(ref.watch(profileProvider), ref.watch(clockProvider)());
});

/// The seven days ending today, oldest first.
final waterWeekProvider = Provider<List<FluidDay>>(
  (ref) => fluidWeek(ref.watch(waterLogProvider).days, ref.watch(currentDateProvider)),
);

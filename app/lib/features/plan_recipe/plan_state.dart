// The plan the Plan tab shows: its length, start day, selected day and the
// user's swaps. The days themselves come from the engine (buildPlan).
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/demo_repository.dart';
import '../../data/storage/records.dart';
import '../food_prefs/food_prefs_state.dart';
import 'swap_ideas.dart';

@immutable
class PlanSettings {
  const PlanSettings({required this.length, this.startOffset = 0, this.selectedDay = 0, this.swaps = const {}});

  /// Days in the plan, one of [planLengths].
  final int length;

  /// First day, in days from today (one of [planStartOffsets]).
  final int startOffset;

  /// The day shown below the day strip, from the plan start.
  final int selectedDay;

  /// The user's swaps by day (from the plan start) and slot.
  final Map<int, Map<MealSlot, String>> swaps;

  PlanSettings copyWith({int? selectedDay, Map<int, Map<MealSlot, String>>? swaps}) => PlanSettings(
    length: length,
    startOffset: startOffset,
    selectedDay: selectedDay ?? this.selectedDay,
    swaps: swaps ?? this.swaps,
  );
}

/// The plan as stored: its first date, length and swaps. The selected day
/// is not stored (the plan opens on its first day).
typedef StoredPlan = ({DateTime start, int length, Map<int, Map<MealSlot, String>> swaps});

/// Plan record, version 1: `{"start": "2026-12-16", "length": 7,
/// "swaps": {"1": {"dinner": "pui"}}}` (swap keys: days from the start).
final planRecord = RecordType<StoredPlan>(
  key: 'plan',
  version: 1,
  encode: (plan) => {
    'start': isoDate(plan.start),
    'length': plan.length,
    'swaps': {
      for (final MapEntry(key: day, value: slots) in plan.swaps.entries)
        '$day': {for (final MapEntry(key: slot, value: dish) in slots.entries) slot.name: dish},
    },
  },
  decode: (data) {
    final length = data['length'] as int;
    if (!planLengths.contains(length)) throw FormatException('Unknown plan length $length');
    return (
      start: parseIsoDate(data['start'] as String),
      length: length,
      swaps: {
        for (final MapEntry(key: day, value: slots) in (data['swaps'] as Json).entries)
          int.parse(day): {
            for (final MapEntry(key: slot, value: dish) in (slots as Json).entries)
              MealSlot.values.byName(slot): dish as String,
          },
      },
    );
  },
);

final planSettingsProvider = NotifierProvider<PlanController, PlanSettings>(PlanController.new);

/// The plan's settings, kept on the device. A plan saved on an earlier day
/// rolls forward to start today (engine `rollPlan`), keeping each swap on
/// its date.
class PlanController extends Notifier<PlanSettings> {
  late DateTime _today;

  @override
  PlanSettings build() {
    _today = ref.watch(currentDateProvider);
    final stored = ref.watch(userRecordsProvider).load(planRecord);
    if (stored == null) return PlanSettings(length: ref.read(repositoryProvider).planLength);
    final rolled = rollPlan(start: stored.start, swaps: stored.swaps, today: _today);
    return PlanSettings(length: stored.length, startOffset: daysBetween(_today, rolled.start), swaps: rolled.swaps);
  }

  @override
  set state(PlanSettings value) {
    super.state = value;
    // Every change is saved; the selected day is not part of the record.
    unawaited(
      ref
          .read(userRecordsProvider)
          .save(planRecord, (start: addDays(_today, value.startOffset), length: value.length, swaps: value.swaps))
          .catchError((Object error) => debugPrint('Nouri: could not save the plan ($error).')),
    );
  }

  void select(int day) => state = state.copyWith(selectedDay: day.clamp(0, state.length - 1));

  /// Rebuilds the plan: a new length and start, the first day selected and
  /// earlier swaps dropped (they belonged to other dates).
  void apply({required int length, required int startOffset}) =>
      state = PlanSettings(length: length, startOffset: startOffset);

  void swap({required int day, required MealSlot slot, required String dishId}) => state = state.copyWith(
    swaps: withSwap(state.swaps, day: day, slot: slot, dishId: dishId),
  );
}

/// The first day of the plan.
final planStartProvider = Provider<DateTime>(
  (ref) => addDays(ref.watch(currentDateProvider), ref.watch(planSettingsProvider.select((s) => s.startOffset))),
);

/// The dishes that can fill each planned slot when food preferences rule
/// out the rotation's dish.
final planPools = {
  MealSlot.breakfast: swapPool(MealSlot.breakfast),
  MealSlot.lunch: swapPool(MealSlot.lunch),
  MealSlot.dinner: swapPool(MealSlot.dinner),
};

/// The plan's days, built by the engine. A dish with something the person
/// avoids or dislikes is never planned (food_prefs_state.dart).
final planProvider = Provider<List<PlanDay>>((ref) {
  final repository = ref.watch(repositoryProvider);
  final settings = ref.watch(planSettingsProvider);
  return buildPlan(
    start: ref.watch(planStartProvider),
    length: settings.length,
    rotation: repository.planRotation,
    swaps: settings.swaps,
    rotationStart: repository.rotationStart,
    times: DemoRepository.mealTimes,
    allows: ref.watch(dishAllowedProvider),
    pools: planPools,
  );
});

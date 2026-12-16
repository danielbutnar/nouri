// The plan the Plan tab shows: its length, start day, selected day and the
// user's swaps. The days themselves come from the engine (buildPlan).
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_repository.dart';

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

final planSettingsProvider = NotifierProvider<PlanController, PlanSettings>(PlanController.new);

class PlanController extends Notifier<PlanSettings> {
  @override
  PlanSettings build() => PlanSettings(length: ref.read(repositoryProvider).planLength);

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
  (ref) => addDays(ref.watch(repositoryProvider).today, ref.watch(planSettingsProvider.select((s) => s.startOffset))),
);

/// The plan's days, built by the engine.
final planProvider = Provider<List<PlanDay>>((ref) {
  final repository = ref.watch(repositoryProvider);
  final settings = ref.watch(planSettingsProvider);
  return buildPlan(
    start: ref.watch(planStartProvider),
    length: settings.length,
    rotation: repository.planRotation,
    swaps: settings.swaps,
    rotationStart: repository.planStart,
    times: DemoRepository.mealTimes,
  );
});

// OWNER: plan_recipe feature agent.
import 'models/plan.dart';

/// The plan lengths the user can pick (0011 point 7).
const planLengths = [3, 5, 7, 14];

/// The days a plan can start on, as offsets from today: today, tomorrow,
/// the coming weekend and the next week (mockup A: Today, Thu 17, Sat 19, Mon 21).
const planStartOffsets = [0, 1, 3, 5];

/// The first days of a plan are fixed (shopping is set); the rest are drafts.
const fixedDays = 3;

/// The meal slots a plan day shows, in the order cards are listed: the main
/// meal first (0013 Q2), then breakfast and lunch.
const plannedSlots = [MealSlot.dinner, MealSlot.breakfast, MealSlot.lunch];

/// Default local clock times of planned meals.
const defaultMealTimes = {MealSlot.breakfast: '08:00', MealSlot.lunch: '13:00', MealSlot.dinner: '19:00'};

/// The calendar day [days] after [date], at UTC midnight.
DateTime addDays(DateTime date, int days) => DateTime.utc(date.year, date.month, date.day + days);

/// Whole calendar days from [from] to [to] (negative when [to] is earlier).
int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// The last day of a plan of [length] days from [start].
DateTime planEnd(DateTime start, int length) => addDays(start, length - 1);

/// A plan of [length] days from [start], filled from the weekly [rotation]
/// (one dish id per slot and weekday offset), with [swaps] applied
/// (key: day offset from [start], then slot).
///
/// Day `k` takes the rotation entry for its distance from [rotationStart]
/// (default: [start]), so a plan that starts later keeps each date's meals.
/// The first [fixedDays] days are fixed. Throws an [ArgumentError] for a
/// length below 1 or an empty rotation.
List<PlanDay> buildPlan({
  required DateTime start,
  required int length,
  required List<Map<MealSlot, String>> rotation,
  Map<int, Map<MealSlot, String>> swaps = const {},
  DateTime? rotationStart,
  Map<MealSlot, String> times = defaultMealTimes,
}) {
  if (length < 1) throw ArgumentError.value(length, 'length', 'A plan has at least 1 day');
  if (rotation.isEmpty) throw ArgumentError.value(rotation, 'rotation', 'Must not be empty');
  final shift = daysBetween(rotationStart ?? start, start);
  return [
    for (var k = 0; k < length; k++)
      PlanDay(
        date: addDays(start, k),
        fixed: k < fixedDays,
        meals: [
          for (final MapEntry(key: slot, value: dishId) in {
            ...rotation[(shift + k) % rotation.length],
            ...?swaps[k],
          }.entries)
            Meal(slot: slot, dishId: dishId, time: times[slot] ?? ''),
        ],
      ),
  ];
}

/// Whether the [slot] meal on day [day] of [plan] is last night's dinner
/// eaten again: a lunch with the same dish as the previous day's dinner.
bool isLeftover(List<PlanDay> plan, int day, MealSlot slot) {
  if (slot != MealSlot.lunch || day < 1 || day >= plan.length) return false;
  final lunch = plan[day].meal(MealSlot.lunch);
  final lastDinner = plan[day - 1].meal(MealSlot.dinner);
  return lunch != null && lunch.dishId == lastDinner?.dishId;
}

/// Up to [count] dishes from [pool], in pool order, that could replace
/// [current]: never [current] itself, never the same dish twice.
List<String> swapOptions({required List<String> pool, required String current, int count = 3}) {
  if (count < 0) throw ArgumentError.value(count, 'count', 'Must not be negative');
  return pool.where((id) => id != current).toSet().take(count).toList();
}

/// [swaps] with day [day]'s [slot] set to [dishId]; other days and slots keep
/// their swaps. The input is not changed.
Map<int, Map<MealSlot, String>> withSwap(
  Map<int, Map<MealSlot, String>> swaps, {
  required int day,
  required MealSlot slot,
  required String dishId,
}) => {
  ...swaps,
  day: {...?swaps[day], slot: dishId},
};

/// A stored plan seen again on [today]. A plan never starts in the past:
/// when [start] is before [today], the days already gone drop off the front,
/// the plan runs from [today] with the same length (a rolling plan, 0013),
/// and each kept swap stays on its date. A plan that starts today or later
/// is returned unchanged.
({DateTime start, Map<int, Map<MealSlot, String>> swaps}) rollPlan({
  required DateTime start,
  required Map<int, Map<MealSlot, String>> swaps,
  required DateTime today,
}) {
  final gone = daysBetween(start, today);
  if (gone <= 0) return (start: addDays(start, 0), swaps: swaps);
  return (
    start: addDays(today, 0),
    swaps: {
      for (final MapEntry(key: day, value: slots) in swaps.entries)
        if (day - gone >= 0) day - gone: slots,
    },
  );
}

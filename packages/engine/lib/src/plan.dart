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
///
/// Food preferences: when [allows] is given, a dish it refuses (something
/// the person avoids or dislikes) is never planned. A refused swap falls
/// back to the rotation's dish; a refused rotation dish is replaced by the
/// first allowed dish of [pools] for that slot, counted from a point that
/// moves one step a day (so replacements vary), skipping the dish of the
/// day before and dishes already on that day where it can. With no allowed
/// dish at all the slot stays empty: nothing is better than a refused dish.
List<PlanDay> buildPlan({
  required DateTime start,
  required int length,
  required List<Map<MealSlot, String>> rotation,
  Map<int, Map<MealSlot, String>> swaps = const {},
  DateTime? rotationStart,
  Map<MealSlot, String> times = defaultMealTimes,
  bool Function(String dishId)? allows,
  Map<MealSlot, List<String>> pools = const {},
}) {
  if (length < 1) throw ArgumentError.value(length, 'length', 'A plan has at least 1 day');
  if (rotation.isEmpty) throw ArgumentError.value(rotation, 'rotation', 'Must not be empty');
  final shift = daysBetween(rotationStart ?? start, start);
  final days = <PlanDay>[];
  for (var k = 0; k < length; k++) {
    final planned = rotation[_mod(shift + k, rotation.length)];
    final dishes = {...planned, ...?swaps[k]};
    final meals = <Meal>[];
    final usedToday = <String>{};
    for (final MapEntry(key: slot, value: chosen) in dishes.entries) {
      var dishId = chosen;
      if (allows != null && !allows(dishId)) {
        final yesterday = days.isEmpty ? null : days.last.meal(slot)?.dishId;
        dishId = switch (planned[slot]) {
          final fromRotation? when fromRotation != chosen && allows(fromRotation) => fromRotation,
          _ => _replacement(pools[slot] ?? const [], allows, shift + k, avoid: {?yesterday, ...usedToday}) ?? '',
        };
        if (dishId.isEmpty) continue;
      }
      usedToday.add(dishId);
      meals.add(Meal(slot: slot, dishId: dishId, time: times[slot] ?? ''));
    }
    days.add(PlanDay(date: addDays(start, k), fixed: k < fixedDays, meals: meals));
  }
  return days;
}

/// [a] modulo [n], never negative (a plan can start before its rotation).
int _mod(int a, int n) => ((a % n) + n) % n;

/// The first dish of [pool] that [allows] accepts, counted from [offset];
/// one not in [avoid] if there is one.
String? _replacement(List<String> pool, bool Function(String) allows, int offset, {required Set<String> avoid}) {
  final allowed = [
    for (var i = 0; i < pool.length; i++)
      if (allows(pool[_mod(offset + i, pool.length)])) pool[_mod(offset + i, pool.length)],
  ];
  if (allowed.isEmpty) return null;
  return allowed.firstWhere((id) => !avoid.contains(id), orElse: () => allowed.first);
}

/// Whether the [slot] meal on day [day] of [plan] is last night's dinner
/// eaten again: a lunch with the same dish as the previous day's dinner.
bool isLeftover(List<PlanDay> plan, int day, MealSlot slot) {
  if (slot != MealSlot.lunch || day < 1 || day >= plan.length) return false;
  final lunch = plan[day].meal(MealSlot.lunch);
  final lastDinner = plan[day - 1].meal(MealSlot.dinner);
  return lunch != null && lunch.dishId == lastDinner?.dishId;
}

/// Up to [count] dishes from [pool] that could replace [current]: never
/// [current] itself, never the same dish twice, never one [allows] refuses
/// (food preferences). With [score] (liked foods in a dish), higher scores
/// come first; ties keep pool order.
List<String> swapOptions({
  required List<String> pool,
  required String current,
  int count = 3,
  bool Function(String dishId)? allows,
  int Function(String dishId)? score,
}) {
  if (count < 0) throw ArgumentError.value(count, 'count', 'Must not be negative');
  final candidates = pool.where((id) => id != current && (allows?.call(id) ?? true)).toSet().toList();
  return (score == null ? candidates : rankByScore(candidates, score)).take(count).toList();
}

/// [ids] by [score], highest first; equal scores keep their order.
List<String> rankByScore(List<String> ids, int Function(String id) score) {
  final indexed = [for (final (i, id) in ids.indexed) (i, id, score(id))];
  indexed.sort((a, b) => b.$3 != a.$3 ? b.$3.compareTo(a.$3) : a.$1.compareTo(b.$1));
  return [for (final (_, id, _) in indexed) id];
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

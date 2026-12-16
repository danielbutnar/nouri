// OWNER: plan_recipe feature agent. Stub: replace the bodies, keep the file.
import 'models/plan.dart';

/// The plan lengths the user can pick (0011 point 7).
const planLengths = [3, 5, 7, 14];

/// The first days of a plan are fixed (shopping is set); the rest are drafts.
const fixedDays = 3;

/// A plan of [length] days from [start], filled from the weekly [rotation]
/// (one dish id per slot and weekday offset), with [swaps] applied
/// (key: day offset from [start], then slot).
List<PlanDay> buildPlan({
  required DateTime start,
  required int length,
  required List<Map<MealSlot, String>> rotation,
  Map<int, Map<MealSlot, String>> swaps = const {},
}) =>
    throw UnimplementedError('TODO(plan_recipe): buildPlan');

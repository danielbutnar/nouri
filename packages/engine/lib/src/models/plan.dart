/// A meal slot in a day.
enum MealSlot { breakfast, lunch, dinner, snack }

/// A planned or logged meal.
class Meal {
  const Meal({required this.slot, required this.dishId, required this.time});

  final MealSlot slot;
  final String dishId;

  /// Local clock time, "HH:mm".
  final String time;
}

/// One day of a plan.
///
/// A fixed day has its shopping set; a draft day still adjusts (0011 point 7).
class PlanDay {
  const PlanDay({required this.date, required this.meals, required this.fixed, this.free = const {}});

  /// Calendar date (UTC midnight; the engine takes dates as explicit inputs, 0005).
  final DateTime date;
  final List<Meal> meals;
  final bool fixed;

  /// Slots left free on purpose: "easy / eat out" main meals on days that are
  /// not cooking days (0013 Q3). A free slot has no meal and is not a gap.
  final Set<MealSlot> free;

  Meal? meal(MealSlot slot) {
    for (final m in meals) {
      if (m.slot == slot) return m;
    }
    return null;
  }
}

/// A meal slot in a day.
enum MealSlot { breakfast, lunch, dinner, snack }

/// A standard portion in quarters of a serving (one serving as written).
const standardQuarters = 4;

/// A planned or logged meal.
class Meal {
  const Meal({required this.slot, required this.dishId, required this.time, this.portions = const {}});

  final MealSlot slot;
  final String dishId;

  /// Local clock time, "HH:mm".
  final String time;

  /// The planner's portion step per eater id, in quarters of that eater's
  /// share (4 = their usual share, 5 = a quarter more; 0013 Q14 stage 7).
  /// An eater not named keeps the standard step.
  final Map<String, int> portions;

  /// The portion step of eater [eaterId] in quarters ([standardQuarters]
  /// when the plan named none).
  int step(String eaterId) => portions[eaterId] ?? standardQuarters;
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

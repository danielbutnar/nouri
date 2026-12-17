// The measurement behind tool/planner_gates.dart, shared with its test.
import 'package:engine/engine.dart';

/// [base] with the whole-plan exhaustive search allowed up to the
/// validator's limit (1,000,000 combinations), so a 7-day dinner plan
/// (3 cooking slots of at most 100 candidates) is solved exactly.
PlannerTuning exactTuning([PlannerTuning base = defaultPlannerTuning]) => PlannerTuning(
  tiers: base.tiers,
  relaxOrder: base.relaxOrder,
  maxRunDays: base.maxRunDays,
  repeatWindowDays: base.repeatWindowDays,
  weeknightMaxMinutes: base.weeknightMaxMinutes,
  energyNutrient: base.energyNutrient,
  lowCoverage: base.lowCoverage,
  leftoversEnabled: base.leftoversEnabled,
  fridgeDays: base.fridgeDays,
  riceDays: base.riceDays,
  iterationBudget: base.iterationBudget,
  exactLimit: 1000000,
  dayEnumLimit: base.dayEnumLimit,
);

/// The planner's objective entries in order (see `_Planner.score`).
const objectiveNames = [
  'empty slots',
  'varietyRun',
  'repeatNextDay',
  'nutrients',
  'weeknightTime',
  'useSoon',
  'budget',
  'time',
  'preferences',
  'variety',
];

/// One start date's comparison.
class GateCase {
  GateCase(this.start, this.heuristic, this.exact, this.exactWasExact, this.micros7, this.micros14, this.micros7x3);

  final DateTime start;
  final List<int> heuristic;
  final List<int> exact;
  final bool exactWasExact;
  final int micros7;
  final int micros14;

  /// A 7-day plan of breakfast, lunch and dinner (the Q14 timing gate's size).
  final int micros7x3;

  /// The nutrient tier's gap in per cent of the exact value (0 when equal).
  int get nutrientGapPercent {
    final h = heuristic[3], e = exact[3];
    if (h == e) return 0;
    return e == 0 ? 100 : ((e - h).abs() * 100) ~/ e.abs();
  }

  /// Positive when the exact plan is better than the heuristic's, 0 when
  /// equal, negative when the heuristic beats the exact search (a bug).
  int get compare => compareObjective(exact, heuristic);

  /// The first objective entry where the two differ, by name; null when equal.
  String? get firstGap {
    for (var k = 0; k < heuristic.length; k++) {
      if (heuristic[k] != exact[k]) return objectiveNames[k];
    }
    return null;
  }
}

class GateReport {
  GateReport(this.cases);

  final List<GateCase> cases;

  int get equal => cases.where((c) => c.compare == 0).length;
  int get worse => cases.where((c) => c.compare > 0).length;
  int get better => cases.where((c) => c.compare < 0).length;

  /// The objective entries on which the heuristic fell short at least once.
  Set<String> get gapTiers => {for (final c in cases) ?c.firstGap};

  /// The value at percentile [p] (nearest rank below).
  int percentile(List<int> xs, int p) => _pct(xs, p);

  int _pct(List<int> xs, int p) {
    final s = [...xs]..sort();
    return s[((s.length - 1) * p) ~/ 100];
  }

  String describe() {
    final t7 = [for (final c in cases) c.micros7];
    final t14 = [for (final c in cases) c.micros14];
    final t3 = [for (final c in cases) c.micros7x3];
    final nut = [for (final c in cases) c.nutrientGapPercent];
    final gaps = [
      for (final c in cases)
        if (c.compare != 0)
          '${c.start.toIso8601String().substring(0, 10)}: first gap on ${c.firstGap}: '
              '${c.heuristic} vs exact ${c.exact}',
    ];
    return [
      'Planner release gates (0013 Q14), public catalogue, 7-day dinner plans, ${cases.length} start dates',
      'exact solver really exhaustive on every case: ${cases.every((c) => c.exactWasExact)}',
      'heuristic objective equal to exact: $equal, worse: $worse, better (impossible): $better',
      if (gaps.isNotEmpty) ...gaps,
      '7-day plan: median ${_pct(t7, 50) ~/ 1000} ms, max ${_pct(t7, 100) ~/ 1000} ms',
      'nutrient-tier gap: median ${_pct(nut, 50)} %, 95th percentile ${_pct(nut, 95)} % (gates: 5 % and 10 %)',
      '14-day plan: median ${_pct(t14, 50) ~/ 1000} ms, max ${_pct(t14, 100) ~/ 1000} ms',
      '7-day plan of 3 meals: median ${_pct(t3, 50) ~/ 1000} ms, max ${_pct(t3, 100) ~/ 1000} ms (gate: 2 s on a '
          'low-end phone and in Safari, not measurable here)',
    ].join('\n');
  }
}

/// Plans [dates] start dates (every 15 days from 2026-12-16, so the Orthodox
/// fasts and ordinary weeks are both in) with the default and the exact tuning.
GateReport measureGates(RecipeLibrary library, {int dates = 24}) {
  // Warm up the library's caches and the JIT, so the times are steady.
  planFromLibrary(library, start: DateTime.utc(2026, 12, 1), length: 14);
  final cases = <GateCase>[];
  for (var k = 0; k < dates; k++) {
    final start = DateTime.utc(2026, 12, 16).add(Duration(days: 15 * k));
    // Every other date keeps the strict Orthodox fast (fewer candidates).
    final rules = k.isOdd ? const DietRules(fasting: Fasting.orthodoxStrict) : DietRules.none;
    final watch = Stopwatch()..start();
    final h = planFromLibrary(library, start: start, length: 7, rules: rules).result!;
    final micros7 = watch.elapsedMicroseconds;
    watch
      ..reset()
      ..start();
    planFromLibrary(library, start: start, length: 14, rules: rules);
    final micros14 = watch.elapsedMicroseconds;
    watch
      ..reset()
      ..start();
    planFromLibrary(
      library,
      start: start,
      length: 7,
      rules: rules,
      meals: const [MealSlot.dinner, MealSlot.breakfast, MealSlot.lunch],
    );
    final micros7x3 = watch.elapsedMicroseconds;
    final e = planFromLibrary(library, start: start, length: 7, rules: rules, tuning: exactTuning()).result!;
    cases.add(GateCase(start, h.objective, e.objective, e.exact, micros7, micros14, micros7x3));
  }
  return GateReport(cases);
}

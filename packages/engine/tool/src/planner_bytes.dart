// The planner gate set as text, for comparing the plans of the Dart VM and
// the JavaScript build byte for byte (0013 Q14: every platform makes the
// same plan). Pure Dart (no dart:io), so it also compiles to JavaScript.
import 'package:engine/engine.dart';

/// Every field of [r] as one line: slots (day, meal, kind, recipe,
/// portions, use-soon items, reasons, leftover day), then the objective and
/// the search counters. Integers only.
String plannerResultText(PlannerResult r) => [
  for (final s in r.slots)
    [
      s.day,
      s.meal.name,
      s.kind.name,
      s.recipeId ?? '-',
      [for (final e in s.portions.entries) '${e.key}=${e.value}'].join('+'),
      s.usesSoon.join('+'),
      [for (final x in s.reasons) x.name].join('+'),
      s.leftoverFromDay ?? '-',
    ].join(','),
  'objective=${r.objective.join(',')}',
  'iterations=${r.iterations}',
  'evaluations=${r.evaluations}',
  'exact=${r.exact}',
  'max=${r.maxIntermediate}',
].join('|');

/// The plans of the gate set (the dates and diet rules of `measureGates`):
/// per date a 7-day dinner plan, a 14-day one, a 7-day plan of 3 meals (also
/// run in slices of 50 evaluations, which must give the same line) and the
/// exact solver's 7-day plan. One line per plan.
List<String> gatePlanLines(RecipeLibrary library, {required int dates, PlannerTuning? exact}) {
  final lines = <String>[];
  for (var k = 0; k < dates; k++) {
    final start = DateTime.utc(2026, 12, 16).add(Duration(days: 15 * k));
    final rules = k.isOdd ? const DietRules(fasting: Fasting.orthodoxStrict) : DietRules.none;
    final date = start.toIso8601String().substring(0, 10);
    String text(LibraryPlan p) => plannerResultText(p.result!);
    lines
      ..add('$date d7 ${text(planFromLibrary(library, start: start, length: 7, rules: rules))}')
      ..add('$date d14 ${text(planFromLibrary(library, start: start, length: 14, rules: rules))}');
    const three = [MealSlot.dinner, MealSlot.breakfast, MealSlot.lunch];
    lines.add('$date d7x3 ${text(planFromLibrary(library, start: start, length: 7, rules: rules, meals: three))}');
    final sliced = startLibraryPlan(library, start: start, length: 7, rules: rules, meals: three);
    while (!sliced.step(evaluations: 50)) {}
    lines.add('$date d7x3-sliced ${text(sliced.plan)}');
    if (exact != null) {
      lines.add('$date exact ${text(planFromLibrary(library, start: start, length: 7, rules: rules, tuning: exact))}');
    }
  }
  return lines;
}

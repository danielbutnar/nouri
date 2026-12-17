// Swap ideas from mockup A (DCLogic `pool` and `notes`): the dishes offered
// for each kind of meal, and the one-line reason shown under each idea.
// Demo content; on real data the ideas come from the recipe catalogue
// (catalogSwapPool).
import 'package:engine/engine.dart';

const _breakfasts = ['ovaz', 'omleta', 'zacusca', 'papanasi'];
const _mains = ['pastrav', 'pui', 'supa', 'vinete', 'fasole', 'ciorba', 'sarmale'];

/// The dishes that can take a [slot].
List<String> swapPool(MealSlot slot) => slot == MealSlot.breakfast ? _breakfasts : _mains;

/// Why a dish fits the week, by dish id.
const swapReasons = {
  'ovaz': 'Uses the yogurt you have',
  'omleta': 'Eggs already on the list',
  'zacusca': 'Jar at home, no cooking',
  'papanasi': 'A Sunday favourite',
  'pastrav': 'Fish counter, 30 min',
  'pui': 'Rice at home',
  'supa': 'Cheapest this week',
  'vinete': 'Light, keeps 3 days',
  'fasole': 'Beans at home',
  'ciorba': 'Pot for 3 days',
  'sarmale': 'Weekend cook',
};

/// The catalogue's dishes that can take [slot], in an order that changes
/// with [date] (the engine's seed hash), so each day offers other ideas:
/// recipes for that meal, pregnancy-safe ones only when [pregnant] (0003),
/// only those that keep the person's [rules] on [date] (eating pattern, the
/// fast that day, allergens, conditions) and, at every meal, the per-meal
/// salt limit (on the tables and on the person's own values, [overrides]: the
/// stricter), as the planner keeps it at every planned meal (0003; 0013 Q2):
/// an idea the planner would refuse is never offered.
/// With [eaters] (everyone at the table, `planEatersProvider`) every
/// eater's own rules and daily limits apply instead of [pregnant] and
/// [rules] (engine `RecipeLibrary.eaterAllows`, 0013 Q14, 0014).
/// On a weeknight, dishes within the weeknight time band come first (0013
/// Q3: weekday sessions favour short recipes; longer cooks go to the
/// weekend). Food preferences are applied by `swapOptions`.
List<String> catalogSwapPool(
  RecipeLibrary library,
  MealSlot slot,
  DateTime date, {
  bool pregnant = false,
  DietRules rules = DietRules.none,
  Map<int, Map<String, double>> overrides = const {},
  List<LibraryEater>? eaters,
}) {
  final seed = date.year * 10000 + date.month * 100 + date.day;
  final weeknight = date.weekday <= DateTime.friday;
  final ids = [
    for (final id in library.recipes.keys)
      if (library.plannerRecipe(id).meals.contains(slot) &&
          (eaters == null
              ? (!pregnant || library.pregnancySafe(id)) && library.keeps(id, rules, date)
              : eaters.every((e) => library.eaterAllows(e, id, date, overrides: overrides))) &&
          library.saltAllows(id, overrides: overrides))
        id,
  ];
  int band(String id) => weeknight && library.recipes[id]!.minutes > defaultPlannerTuning.weeknightMaxMinutes ? 1 : 0;
  final keys = {for (final id in ids) id: (band(id), seedHash(seed, id))};
  return ids..sort((a, b) {
    final (ba, ha) = keys[a]!;
    final (bb, hb) = keys[b]!;
    if (ba != bb) return ba.compareTo(bb);
    return ha != hb ? ha.compareTo(hb) : a.compareTo(b);
  });
}

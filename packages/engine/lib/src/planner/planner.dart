/// The meal planner (decision 0013 Q14, done criterion 5 of phase 3).
///
/// A deterministic, staged heuristic in pure Dart, integers only:
///
/// 1. **Expand slots**: days × planned meals. The first meal is the main meal
///    (Q2: dinner). Main meals are cooked on the person's cooking days (Q3:
///    3 a week, spread evenly unless days are given); the other main meals are
///    "easy / eat out" free slots that never count against anyone. Other meals
///    the person ticked (breakfast, lunch) are planned every day.
/// 2. **Hard filters per slot** (T1): every eater's [EaterRules.allows]
///    (allergens, avoid list, never-again, pregnancy, fast day, medicine rules)
///    and the meal type. Daily upper limits are checked per day at the
///    smallest portion, so a feasible portion always exists; weekly counts
///    ([EaterRules.weeklyMax]: fish meals in pregnancy) over every 7 days
///    running, a leftover counting as a serving. Hard rules are
///    never relaxed; a slot with no candidate stays empty (`nothingFits`).
/// 3. **Integer sub-scores by tier** (Q7): nutrient goals by goal programming
///    (T3), the weeknight time band (above T4), use-soon pantry items (T4),
///    budget (T5), time (T6), preferences (T7), variety (T8). Each tier is
///    `floor(raw × weight / band)` with weight and band from the knowledge
///    file (ε-lexicographic tiers, research/planning/03 §4.3). Above them sit
///    the variety caps (at most [PlannerTuning.maxRunDays] days running of a
///    variety key; no recipe on two days running), counted as violations and
///    relaxed in the knowledge file's order, and the number of empty slots
///    (a dropped locked dish counts more than every other empty slot).
/// 4. **Greedy build**, locked slots first, then most-constrained slot first (fewest candidates), ties
///    by the engine's seed hash, then recipe id.
/// 5. **Improvement**: exhaustive search of the whole plan when the candidate
///    product is small ([PlannerTuning.exactLimit]); otherwise large-
///    neighbourhood search that re-fills one day, or two days, exactly by
///    enumeration when small ([PlannerTuning.dayEnumLimit]) and swaps two
///    slots otherwise. The budget is counted in iterations, never time, so
///    every device gives the same plan. A move is kept only if strictly better.
///    The search compares the banded objective first, then each tier's raw
///    (unbanded) value, so a move that brings a plan nearer the next band
///    (5 minutes less on the 15-minute time band) counts: without it the
///    one-day neighbourhoods plateaued on the time tier (2026-12-17 gates).
///    The objective reported, and what the exact search is judged on, is
///    the banded one. The search runs in resumable steps ([PlannerRun]), so
///    the web can run it in time slices with the same result.
/// 6. **Leftovers** (only when the knowledge file enables them, Q2/Q3/Q9): a
///    session's second portion goes to the next free main meal within the
///    fridge window (2 days, rice 1), keeping at least one free slot a week.
/// 7. **Portion steps** in quarters (3/4 .. 6/4) per eater, aimed at the
///    eater's main-meal energy (a target, or a band) within every daily
///    upper limit and every per-meal limit (the energy aim is the main meal's
///    only; other meals keep the standard portion where the limits allow;
///    the per-meal limits hold at every meal), and only at steps
///    that give the eater's share a whole quarter of a serving
///    ([EaterRules.wholeStep]), so the screens show exactly what was checked.
///    Then the 0003 daily floor ([EaterRules.dailyEnergyFloor]), only when
///    the plan holds the whole day ([PlannerInput.wholeDay]) and every meal
///    of a day is planned: portions are raised one step at a time (first
///    slot first) within every daily upper limit; a day still under the
///    floor, or with unknown energy, is marked `belowDailyFloor`.
/// 8. **Re-validate** every hard rule on the final plan; a slot that fails is
///    emptied (`failedRecheck`): a bug, never a refused dish.
/// 9. **Reason codes** per slot.
///
/// Evidence (all grade C for the method; see 0013 Q14 and
/// research/planning/03-planner-algorithm.md): dishes in slots with bounded
/// repeats give realistic menus (Benvenuti 2020, PMID 33240916); free gram
/// optimisation gives absurd diets (Eustachio Colombo 2019, PMID 31438517);
/// metaheuristics come close to exact methods (Bello 2020, PMID 31978089);
/// feasible combinations can be scarce, hence explicit relaxation
/// (Marić 2026, PMID 42884591); goal programming for nutrient targets
/// (Paidipati 2021, PMID 34360135); home-cooked main meals carry the benefit
/// (Mills 2017, PMID 28818089). Language models never pick dishes or amounts
/// (0005); they only word the reason codes.
///
/// Every intermediate integer stays within ±(2^53 − 1): inputs are bounded
/// (see [plannerBound]) and the scorer checks each sum and product at run
/// time. No `hashCode`, no bitwise operators, no floating point.
library;

import '../models/plan.dart';
import 'model.dart';
import 'seed.dart';

/// Compares two objective vectors: positive when [a] is better.
int compareObjective(List<int> a, List<int> b) {
  for (var i = 0; i < a.length && i < b.length; i++) {
    if (a[i] != b[i]) return a[i] > b[i] ? 1 : -1;
  }
  return a.length - b.length;
}

/// The worst-case absolute value any scorer intermediate can reach for
/// [input], from the input bounds. Always below 2^53 for valid inputs.
int plannerBound(PlannerInput input) {
  var weight = 1;
  for (final t in input.tuning.tiers) {
    if (t.weight > weight) weight = t.weight;
  }
  final slots = input.days * input.meals.length;
  // One serving's nutrient penalty: goals × goal weight × deviation (≤ 2 × max value).
  final perServing = maxPlannerGoals * maxGoalWeight * 2 * maxPlannerValue;
  return slots * perServing * weight;
}

/// The cooking days the planner uses when none are given: [sessionsPerWeek]
/// main meals per 7 days, spread evenly over each week of a [days]-day plan
/// (a shorter last week gets its share, rounded half up).
Set<int> defaultCookingDays(int days, int sessionsPerWeek) {
  final out = <int>{};
  final s = sessionsPerWeek;
  for (var start = 0; start < days; start += 7) {
    final length = days - start < 7 ? days - start : 7;
    var n = (2 * s * length + 7) ~/ 14;
    if (n > length) n = length;
    for (var i = 0; i < n; i++) {
      out.add(start + ((2 * i + 1) * length) ~/ (2 * n));
    }
  }
  return out;
}

/// Plans [input]. Throws an [ArgumentError] when an input is out of range.
PlannerResult planMeals(PlannerInput input) => _Planner(input).run();

/// Evaluations per slice in [planMealsInSlices] by default: a few
/// milliseconds on a phone, so the screen keeps drawing between slices.
const defaultSliceEvaluations = 1000;

/// A planner run that can be paused (0013 Q14: on the web the engine runs in
/// time slices, yielding to the screen). Each [step] runs whole search steps
/// (one greedy slot, or one improvement iteration) until at least the given
/// number of objective evaluations were made, so a slice can overrun by one
/// step (at most [PlannerTuning.dayEnumLimit] evaluations, or
/// [PlannerTuning.exactLimit] for the whole-plan enumeration). The result is
/// the same, bit for bit, as [planMeals]: the same steps run in the same
/// order; only the pauses differ. Slices are counted in evaluations, never
/// time, so every device makes the same plan.
class PlannerRun {
  /// Starts a run. Throws an [ArgumentError] when an input is out of range.
  PlannerRun(PlannerInput input) : _p = _Planner(input) {
    _steps = _p._searchSteps().iterator;
  }

  final _Planner _p;
  late final Iterator<void> _steps;
  PlannerResult? _result;

  /// Whether the plan is made ([result] is ready).
  bool get done => _result != null;

  /// Objective evaluations so far.
  int get evaluations => _p.evaluations;

  /// Runs the next slice: whole steps until [evaluations] more objective
  /// evaluations were made, or the plan is made. Returns [done].
  bool step({int evaluations = defaultSliceEvaluations}) {
    if (_result != null) return true;
    final stop = _p.evaluations + (evaluations < 1 ? 1 : evaluations);
    while (_p.evaluations < stop) {
      if (!_steps.moveNext()) {
        _result = _p._finish();
        return true;
      }
    }
    return false;
  }

  /// The plan. Throws a [StateError] before [done].
  PlannerResult get result => _result ?? (throw StateError('PlannerRun: the plan is not made yet'));
}

/// Plans [input] in slices of [sliceEvaluations] objective evaluations,
/// awaiting [pause] between slices (by default the next event-loop turn, so
/// the screen can draw). Same result as [planMeals].
Future<PlannerResult> planMealsInSlices(
  PlannerInput input, {
  int sliceEvaluations = defaultSliceEvaluations,
  Future<void> Function()? pause,
}) async {
  final run = PlannerRun(input);
  while (!run.step(evaluations: sliceEvaluations)) {
    await (pause ?? _nextTurn)();
  }
  return run.result;
}

Future<void> _nextTurn() => Future<void>.delayed(Duration.zero);

/// Scores cooking assignments for one [PlannerInput] exactly as the planner
/// does: for exact comparisons in tests and for checking a plan.
class PlannerScorer {
  PlannerScorer(PlannerInput input) : _p = _Planner(input);

  final _Planner _p;

  /// The objective of [assignment] (day → meal → recipe id); slots without an
  /// entry, or with an unknown id, count as empty.
  List<int> score(Map<int, Map<MealSlot, String>> assignment) {
    final values = List<int>.filled(_p.cookSlots.length, -1);
    for (final (i, s) in _p.cookSlots.indexed) {
      final id = assignment[s.day]?[s.meal];
      if (id != null) values[i] = _p.recipeIndex[id] ?? -1;
    }
    return _p.score(values);
  }
}

/// The objective of one cooking [assignment] for [input] (see [PlannerScorer]).
List<int> plannerObjective(PlannerInput input, Map<int, Map<MealSlot, String>> assignment) =>
    PlannerScorer(input).score(assignment);

/// The cooking slots of [input] in planning order (day, then meal): the
/// slots the search fills. Free slots are not listed.
List<(int day, MealSlot meal)> plannerCookSlots(PlannerInput input) => [
  for (final s in _Planner(input).cookSlots) (s.day, s.meal),
];

/// Whether every eater's per-slot hard rules allow [recipe] on [day] at [meal].
/// The per-meal limits ([EaterRules.mainMealMax], salt) hold at every planned
/// meal, not only the main one (0003: tightened, never loosened; a second
/// main meal or a breakfast is a meal too, 0013 Q2).
bool plannerAllows(PlannerInput input, PlannerRecipe recipe, int day, MealSlot meal) =>
    recipe.meals.contains(meal) &&
    input.eaters.every((e) => e.allows(recipe, day, meal) && _mainMealFits(e, recipe, e.minQuarters));

/// Whether [recipe] at [quarters] of a serving keeps every per-main-meal
/// limit of [e] ([EaterRules.mainMealMax]); a missing value is never under a
/// limit.
bool _mainMealFits(EaterRules e, PlannerRecipe recipe, int quarters) {
  for (final MapEntry(key: id, value: max) in e.mainMealMax.entries) {
    final value = recipe.nutrients[id];
    if (value == null || value * quarters > max * 4) return false;
  }
  return true;
}

class _Slot {
  _Slot(this.day, this.mealIndex, this.meal, {required this.lockedId});
  final int day;
  final int mealIndex;
  final MealSlot meal;
  final String? lockedId;
  bool get main => mealIndex == 0;
  List<int> candidates = const [];
}

class _Planner {
  _Planner(this.input) : tuning = input.tuning {
    _validate();
    recipes = [...input.recipes]..sort((a, b) => a.id.compareTo(b.id));
    for (final (i, r) in recipes.indexed) {
      if (recipeIndex.containsKey(r.id)) throw ArgumentError.value(r.id, 'recipes', 'Duplicate recipe id');
      recipeIndex[r.id] = i;
    }
    eaters = [...input.eaters]..sort((a, b) => a.id.compareTo(b.id));
    goals = [...input.goals]..sort((a, b) => a.id.compareTo(b.id));
    items = input.useSoonItems.keys.toList()..sort();
    tieKey = [for (final r in recipes) seedHash(input.seed, r.id)];
    _expand();
    _precompute();
  }

  final PlannerInput input;
  final PlannerTuning tuning;
  late final List<PlannerRecipe> recipes;
  final recipeIndex = <String, int>{};
  late final List<EaterRules> eaters;
  late final List<NutrientGoal> goals;
  late final List<String> items;
  late final List<int> tieKey;

  /// Every slot by day then meal, and the cooking ones (the search's variables).
  final slots = <_Slot>[];
  final cookSlots = <_Slot>[];
  final cookDays = <int>{};

  /// Per recipe: nutrient penalty (T3, raw), cost, use-soon item indices.
  late final List<int> nutrientPenalty;
  late final List<int> cost;
  late final List<List<int>> itemsUsed;

  /// Cook slot indices per day, and the main cook slot per day (or -1).
  late final List<List<int>> slotsOfDay;
  late final List<int> mainOfDay;

  int maxSeen = 0;
  int evaluations = 0;

  // --- validation -----------------------------------------------------------

  void _validate() {
    void range(int v, int lo, int hi, String name) {
      if (v < lo || v > hi) throw ArgumentError.value(v, name, 'Must be in $lo..$hi');
    }

    range(input.days, 1, 28, 'days');
    range(input.startWeekday, DateTime.monday, DateTime.sunday, 'startWeekday');
    range(input.meals.length, 1, 4, 'meals');
    if (input.meals.toSet().length != input.meals.length) throw ArgumentError.value(input.meals, 'meals', 'Repeated');
    range(input.cookingSessionsPerWeek, 0, 7, 'cookingSessionsPerWeek');
    range(input.goals.length, 0, maxPlannerGoals, 'goals');
    range(input.useSoonItems.length, 0, maxUseSoonItems, 'useSoonItems');
    range(input.recipes.length, 0, 100000, 'recipes');
    range(input.seed, -maxSafeInteger, maxSafeInteger, 'seed');
    input.tuning.validate();
    const v = maxPlannerValue;
    for (final r in input.recipes) {
      range(r.minutes, 0, v, 'minutes');
      range(r.costBani ?? 0, 0, v, 'costBani');
      range(r.preference, -v, v, 'preference');
      for (final n in r.nutrients.values) {
        range(n, 0, v, 'nutrients');
      }
    }
    for (final g in input.goals) {
      range(g.min, 0, v, 'goal.min');
      range(g.max, g.min, v, 'goal.max');
      range(g.weight, 0, maxGoalWeight, 'goal.weight');
      range(g.missingPenalty, 0, v, 'goal.missingPenalty');
    }
    final ids = <String>{};
    for (final e in input.eaters) {
      if (!ids.add(e.id)) throw ArgumentError.value(e.id, 'eaters', 'Duplicate eater id');
      range(e.minQuarters, 3, 6, 'minQuarters');
      range(e.maxQuarters, e.minQuarters, 6, 'maxQuarters');
      range(e.shareQuarters, 1, 40, 'shareQuarters');
      range(e.mainMealEnergy ?? 0, 0, v, 'mainMealEnergy');
      if (e.mainMealEnergyMax case final max?) range(max, e.mainMealEnergy ?? 0, v, 'mainMealEnergyMax');
      for (final m in e.mainMealMax.values) {
        range(m, 0, v, 'mainMealMax');
      }
      range(e.dailyEnergyFloor ?? 0, 0, v, 'dailyEnergyFloor');
      for (final m in e.dailyMax.values) {
        range(m, 0, v, 'dailyMax');
      }
      for (final m in e.weeklyMax.values) {
        range(m, 0, v, 'weeklyMax');
      }
    }
  }

  // --- stage 1: expand slots ------------------------------------------------

  Set<int> _defaultCookingDays() => defaultCookingDays(input.days, input.cookingSessionsPerWeek);

  void _expand() {
    final cooking = input.cookingDays ?? _defaultCookingDays();
    cookDays.addAll(cooking.where((d) => d >= 0 && d < input.days));
    for (var d = 0; d < input.days; d++) {
      for (final (m, meal) in input.meals.indexed) {
        final slot = _Slot(d, m, meal, lockedId: input.locked[d]?[meal]);
        slots.add(slot);
        if (slot.lockedId != null || m > 0 || cookDays.contains(d)) cookSlots.add(slot);
      }
    }
    slotsOfDay = List.generate(input.days, (_) => <int>[]);
    mainOfDay = List.filled(input.days, -1);
    for (final (i, s) in cookSlots.indexed) {
      slotsOfDay[s.day].add(i);
      if (s.main) mainOfDay[s.day] = i;
    }
  }

  // --- stage 2: hard filters --------------------------------------------------

  void _precompute() {
    nutrientPenalty = [for (final r in recipes) _penalty(r)];
    var maxKnown = 0;
    for (final r in recipes) {
      if ((r.costBani ?? 0) > maxKnown) maxKnown = r.costBani!;
    }
    // An unknown price counts as the dearest known one, so it never wins on budget.
    cost = [for (final r in recipes) r.costBani ?? maxKnown];
    itemsUsed = [
      for (final r in recipes)
        [
          for (final (i, item) in items.indexed)
            if (r.useSoon.contains(item)) i,
        ],
    ];
    for (final s in cookSlots) {
      final locked = s.lockedId;
      bool ok(int r) => plannerAllows(input, recipes[r], s.day, s.meal) && _fitsAlone(r);
      if (locked != null) {
        final r = recipeIndex[locked];
        s.candidates = r != null && ok(r) ? [r] : const [];
      } else {
        s.candidates = [
          for (var r = 0; r < recipes.length; r++)
            if (ok(r)) r,
        ]..sort((a, b) => tieKey[a] != tieKey[b] ? tieKey[a].compareTo(tieKey[b]) : a.compareTo(b));
      }
    }
  }

  int _penalty(PlannerRecipe r) {
    var total = 0;
    for (final g in goals) {
      final v = r.nutrients[g.id];
      final dev = v == null ? g.missingPenalty : (v < g.min ? g.min - v : (v > g.max ? v - g.max : 0));
      total = _check(total + _check(dev * g.weight));
    }
    return total;
  }

  /// Whether recipe [r] alone, at every eater's smallest portion, is within
  /// that eater's daily limits.
  bool _fitsAlone(int r) {
    for (final e in eaters) {
      for (final MapEntry(key: id, value: max) in e.dailyMax.entries) {
        if (_check(recipes[r].nutrients[id]! * e.minQuarters) > max * 4) return false;
      }
    }
    return true;
  }

  /// Whether the cook slots of [day] in [values], at the smallest portions,
  /// stay within every eater's daily limits.
  bool _dayFits(List<int> values, int day) {
    for (final e in eaters) {
      for (final MapEntry(key: id, value: max) in e.dailyMax.entries) {
        var sum = 0;
        for (final i in slotsOfDay[day]) {
          if (values[i] >= 0) sum = _check(sum + recipes[values[i]].nutrients[id]! * e.minQuarters);
        }
        if (sum > max * 4) return false;
      }
    }
    return _weekFits(values, day);
  }

  /// Whether every 7-day window of the plan that holds [day] (the whole
  /// plan when it is shorter) keeps each eater's [EaterRules.weeklyMax],
  /// counting one serving per planned slot: the cook slots of [values] and
  /// the leftovers of [leftoverOf] (slot index → cook slot index).
  bool _weekFits(List<int> values, int day, [Map<int, int> leftoverOf = const {}]) {
    for (final e in eaters) {
      if (e.weeklyMax.isEmpty) continue;
      final lastStart = input.days > 7 ? input.days - 7 : 0;
      final from = day > 6 ? day - 6 : 0;
      final to = day < lastStart ? day : lastStart;
      for (var start = from; start <= to; start++) {
        final end = start + 7 < input.days ? start + 7 : input.days;
        for (final MapEntry(key: id, value: max) in e.weeklyMax.entries) {
          var sum = 0;
          for (var d = start; d < end; d++) {
            for (final i in slotsOfDay[d]) {
              if (values[i] >= 0) sum = _check(sum + recipes[values[i]].nutrients[id]!);
            }
          }
          for (final MapEntry(key: t, value: i) in leftoverOf.entries) {
            final d = slots[t].day;
            if (d >= start && d < end) sum = _check(sum + recipes[values[i]].nutrients[id]!);
          }
          if (sum > max) return false;
        }
      }
    }
    return true;
  }

  // --- stage 3: the objective ---------------------------------------------------

  int _check(int v) {
    final a = v < 0 ? -v : v;
    if (a > maxSeen) {
      maxSeen = a;
      if (a > maxSafeInteger) throw StateError('planner: an intermediate left ±2^53 ($v)');
    }
    return v;
  }

  static int _floorDiv(int a, int b) => (a - a % b) ~/ b;

  bool _weeknight(int day) => (input.startWeekday - 1 + day) % 7 < 5;

  /// Cap violations: [varietyRun] and [repeatNextDay] counts, and the slots involved.
  (int run, int repeat) _caps(List<int> values, [Set<int>? runSlots, Set<int>? repeatSlots]) {
    var run = 0;
    final k = tuning.maxRunDays;
    for (var d = k; d < input.days; d++) {
      final last = mainOfDay[d];
      if (last < 0 || values[last] < 0) continue;
      final key = recipes[values[last]].varietyKey;
      if (key.isEmpty) continue;
      var same = true;
      for (var back = 1; back <= k && same; back++) {
        final i = mainOfDay[d - back];
        same = i >= 0 && values[i] >= 0 && recipes[values[i]].varietyKey == key;
      }
      if (same) {
        run++;
        for (var back = 0; back <= k; back++) {
          runSlots?.add(mainOfDay[d - back]);
        }
      }
    }
    var repeat = 0;
    for (var d = 0; d < input.days; d++) {
      for (final i in slotsOfDay[d]) {
        if (values[i] < 0) continue;
        for (final j in [...slotsOfDay[d].where((j) => j > i), if (d + 1 < input.days) ...slotsOfDay[d + 1]]) {
          if (values[j] == values[i]) {
            repeat++;
            repeatSlots
              ?..add(i)
              ..add(j);
          }
        }
      }
    }
    return (run, repeat);
  }

  /// The objective of a cooking assignment ([values]: recipe index per cook
  /// slot, -1 for empty). Higher is better; compared with [compareObjective].
  List<int> score(List<int> values) => _score(values, fine: false);

  /// The search's objective: [score], then each soft tier's raw (unbanded)
  /// value, so among plans the banded objective calls equal the search still
  /// prefers the one nearer the next band (fewer minutes, fewer bani). It
  /// never ranks a plan with a worse banded objective higher.
  List<int> fine(List<int> values) => _score(values, fine: true);

  List<int> _score(List<int> values, {required bool fine}) {
    evaluations++;
    var empty = 0, dropped = 0, nutrient = 0, weeknight = 0, budget = 0, time = 0, pref = 0, variety = 0;
    final covered = List<bool>.filled(items.length, false);
    for (final (i, s) in cookSlots.indexed) {
      final r = values[i];
      if (r < 0) {
        if (s.candidates.isNotEmpty) empty++;
        if (s.candidates.isNotEmpty && s.lockedId != null) dropped++;
        continue;
      }
      final recipe = recipes[r];
      nutrient = _check(nutrient - nutrientPenalty[r]);
      if (s.main && _weeknight(s.day) && recipe.minutes > tuning.weeknightMaxMinutes) weeknight--;
      budget = _check(budget - cost[r]);
      time = _check(time - recipe.minutes);
      pref = _check(pref + recipe.preference);
      for (final item in itemsUsed[r]) {
        if (s.day <= input.useSoonItems[items[item]]!) covered[item] = true;
      }
      // Repeats of the same recipe within the window, and the same key on consecutive days.
      for (var j = i + 1; j < cookSlots.length; j++) {
        final t = cookSlots[j];
        if (t.day - s.day >= tuning.repeatWindowDays) break;
        if (values[j] == r) variety--;
        if (s.main && t.main && t.day == s.day + 1 && values[j] >= 0) {
          final key = recipe.varietyKey;
          if (key.isNotEmpty && recipes[values[j]].varietyKey == key) variety--;
        }
      }
    }
    final useSoon = covered.where((c) => c).length;
    final (run, repeat) = _caps(values);
    final raw = {
      'nutrients': nutrient,
      'weeknightTime': weeknight,
      'useSoon': useSoon,
      'budget': budget,
      'time': time,
      'preferences': pref,
      'variety': variety,
    };
    final caps = {'varietyRun': run, 'repeatNextDay': repeat};
    return [
      // A locked dish the person chose outweighs any number of other empty
      // slots: it is dropped only when two locks cannot share a day's limits.
      // "0 -", not unary minus: -0 would print as "-0.0" in the web build.
      0 - _check(dropped * (cookSlots.length + 1) + empty),
      for (final c in tuning.relaxOrder.reversed) 0 - caps[c]!,
      for (final t in tuning.tiers) _floorDiv(_check(raw[t.id]! * t.weight), t.band),
      if (fine)
        for (final t in tuning.tiers) _check(raw[t.id]! * t.weight),
    ];
  }

  // --- stage 4: greedy, most constrained slot first --------------------------------

  /// Best value for slot [i] given the rest of [values]; keeps the current
  /// value on ties. Returns whether it changed.
  bool _bestFor(List<int> values, int i, {required List<int> best}) {
    final current = values[i];
    var bestValue = current;
    var bestScore = best;
    for (final r in [...cookSlots[i].candidates, -1]) {
      if (r == current) continue;
      values[i] = r;
      if (r >= 0 && !_dayFits(values, cookSlots[i].day)) continue;
      final s = fine(values);
      if (compareObjective(s, bestScore) > 0) {
        bestScore = s;
        bestValue = r;
      }
    }
    values[i] = bestValue;
    best
      ..clear()
      ..addAll(bestScore);
    return bestValue != current;
  }

  /// The greedy build into [values] (all empty on entry), one slot per step.
  Iterable<void> _greedySteps(List<int> values) sync* {
    final order = [for (var i = 0; i < cookSlots.length; i++) i]
      ..sort((a, b) {
        // Locked slots first, so another slot never takes the day's limits from them.
        final la = cookSlots[a].lockedId != null, lb = cookSlots[b].lockedId != null;
        if (la != lb) return la ? -1 : 1;
        final ca = cookSlots[a].candidates.length, cb = cookSlots[b].candidates.length;
        return ca != cb ? ca.compareTo(cb) : a.compareTo(b);
      });
    for (final i in order) {
      List<int>? best;
      var bestValue = -1;
      // Candidates are in seed-hash order, so ties go to the seed's pick.
      for (final r in cookSlots[i].candidates) {
        values[i] = r;
        if (!_dayFits(values, cookSlots[i].day)) continue;
        final s = fine(values);
        if (best == null || compareObjective(s, best) > 0) {
          best = s;
          bestValue = r;
        }
      }
      values[i] = bestValue;
      yield null;
    }
  }

  // --- stage 5: exact search when small, else large-neighbourhood search -------

  /// The number of combinations of [indices] (candidates + empty each), capped just above [limit].
  int _product(Iterable<int> indices, int limit) {
    var p = 1;
    for (final i in indices) {
      // Each candidate or empty; a slot with no candidate has one option (empty).
      p = p * (cookSlots[i].candidates.length + 1);
      if (p > limit) return limit + 1;
    }
    return p;
  }

  /// Enumerates every value of [indices] (each candidate, then empty) in
  /// [values], keeping the best; ties keep the earlier (current values first).
  void _enumerate(List<int> values, List<int> indices) {
    final keep = [...values];
    var bestValues = [...values];
    var best = fine(values);
    void walk(int k) {
      if (k == indices.length) {
        final s = fine(values);
        if (compareObjective(s, best) > 0) {
          best = s;
          bestValues = [...values];
        }
        return;
      }
      final i = indices[k];
      for (final r in [...cookSlots[i].candidates, -1]) {
        if (cookSlots[i].candidates.isEmpty && r < 0) {
          values[i] = -1;
          walk(k + 1);
          continue;
        }
        values[i] = r;
        if (r >= 0 && !_dayFits(values, cookSlots[i].day)) continue;
        walk(k + 1);
      }
      values[i] = keep[i];
    }

    walk(0);
    values.setAll(0, bestValues);
  }

  /// The search's result: recipe index per cook slot (-1 empty), the
  /// improvement iterations made and whether the whole plan was enumerated.
  late final List<int> _values = List<int>.filled(cookSlots.length, -1);
  int _iterations = 0;
  bool _exact = false;

  /// Stage 5 as resumable steps: it yields after each greedy slot and after
  /// each improvement iteration (the whole-plan enumeration, at most
  /// [PlannerTuning.exactLimit] evaluations, is one step). Pausing between
  /// steps changes nothing: the same steps run in the same order.
  Iterable<void> _searchSteps() sync* {
    final values = _values;
    final all = [for (var i = 0; i < cookSlots.length; i++) i];
    if (_product(all, tuning.exactLimit) <= tuning.exactLimit) {
      _enumerate(values, all);
      _exact = true;
      return;
    }
    yield* _greedySteps(values);
    final days = [
      for (var d = 0; d < input.days; d++)
        if (slotsOfDay[d].any((i) => cookSlots[i].lockedId == null)) d,
    ];
    if (days.isEmpty) return;
    var current = fine(values);
    final offset = seedHashInt(input.seed, 0) % days.length;
    var idle = 0;
    var it = 0;
    while (it < tuning.iterationBudget && idle < 2 * days.length + 2) {
      final d1 = days[(offset + it) % days.length];
      List<int> open(int d) => slotsOfDay[d].where((i) => cookSlots[i].lockedId == null).toList();
      // The neighbourhood: day d1, grown by more days while exact enumeration
      // stays within the limit. Even iterations take the following days (caps
      // span consecutive days), odd ones days picked by the seed hash.
      final joint = open(d1);
      final chosen = {d1};
      for (var k = 1; k < days.length; k++) {
        final step = it % 2 == 0 ? k : 1 + seedHashInt(input.seed, it * days.length + k) % (days.length - 1);
        final d = days[(days.indexOf(d1) + step) % days.length];
        if (!chosen.add(d)) continue;
        final grown = [...joint, ...open(d)];
        if (_product(grown, tuning.dayEnumLimit) > tuning.dayEnumLimit) break;
        joint
          ..clear()
          ..addAll(grown);
      }
      final before = [...values];
      if (_product(joint, tuning.dayEnumLimit) <= tuning.dayEnumLimit) {
        _enumerate(values, joint);
      } else {
        // Too many candidates for exact re-fill: best response per slot, then
        // swaps with another day's dishes.
        for (final i in joint) {
          _bestFor(values, i, best: [...fine(values)]);
        }
        if (days.length > 1) {
          final other = days[(days.indexOf(d1) + 1 + seedHashInt(input.seed, it) % (days.length - 1)) % days.length];
          for (final a in joint) {
            for (final b in open(other)) {
              _swap(values, a, b);
            }
          }
        }
      }
      final next = fine(values);
      if (compareObjective(next, current) > 0) {
        current = next;
        idle = 0;
      } else {
        values.setAll(0, before);
        idle++;
      }
      it++;
      _iterations = it;
      yield null;
    }
  }

  /// Swaps the recipes of slots [a] and [b] when both stay hard-feasible and
  /// the objective improves.
  void _swap(List<int> values, int a, int b) {
    final ra = values[a], rb = values[b];
    if (ra == rb) return;
    if (ra >= 0 && !cookSlots[b].candidates.contains(ra)) return;
    if (rb >= 0 && !cookSlots[a].candidates.contains(rb)) return;
    final before = fine(values);
    values[a] = rb;
    values[b] = ra;
    final ok = _dayFits(values, cookSlots[a].day) && _dayFits(values, cookSlots[b].day);
    if (!ok || compareObjective(fine(values), before) <= 0) {
      values[a] = ra;
      values[b] = rb;
    }
  }

  // --- stages 6-9 -------------------------------------------------------------------

  PlannerResult run() {
    for (final _ in _searchSteps()) {}
    return _finish();
  }

  /// Stages 6-9 on the search's result.
  PlannerResult _finish() {
    final values = _values;
    final objective = score(values);
    final byKey = <int, int>{for (final (i, s) in cookSlots.indexed) s.day * 4 + s.mealIndex: i};

    // Stage 6: leftovers (off until the knowledge file enables them).
    final leftoverOf = <int, int>{}; // slot index (in [slots]) -> cook slot index
    if (tuning.leftoversEnabled && input.leftovers) {
      final freeInWeek = <int, int>{};
      for (final s in slots) {
        if (s.main && !byKey.containsKey(s.day * 4)) freeInWeek[s.day ~/ 7] = (freeInWeek[s.day ~/ 7] ?? 0) + 1;
      }
      final usedInWeek = <int, int>{};
      for (final (i, s) in cookSlots.indexed) {
        if (!s.main || values[i] < 0) continue;
        final r = recipes[values[i]];
        final window = r.containsRice ? tuning.riceDays : tuning.fridgeDays;
        for (var d = s.day + 1; d <= s.day + window && d < input.days; d++) {
          final target = d * input.meals.length;
          if (byKey.containsKey(d * 4) || leftoverOf.containsKey(target)) continue;
          final week = d ~/ 7;
          if ((usedInWeek[week] ?? 0) >= (freeInWeek[week] ?? 0) - 1) continue;
          if (!plannerAllows(input, r, d, slots[target].meal)) continue;
          if (!_leftoverFits(values, values[i], d)) continue;
          leftoverOf[target] = i;
          // A leftover is a serving too: it must keep every weekly count.
          if (!_weekFits(values, d, leftoverOf)) {
            leftoverOf.remove(target);
            continue;
          }
          usedInWeek[week] = (usedInWeek[week] ?? 0) + 1;
          break;
        }
      }
    }

    // Stage 7: portions per eater, in day order.
    final portions = List<Map<String, int>>.generate(cookSlots.length, (_) => {});
    final leftoverTwin = <int, int>{for (final MapEntry(key: t, value: i) in leftoverOf.entries) i: slots[t].day};
    for (final e in eaters) {
      int dayLoad(int day, String id, {int? except}) {
        var sum = 0;
        for (final i in slotsOfDay[day]) {
          if (values[i] < 0) continue;
          final q = i == except ? 0 : (portions[i][e.id] ?? e.minQuarters);
          sum = _check(sum + recipes[values[i]].nutrients[id]! * q);
        }
        for (final MapEntry(key: t, value: i) in leftoverOf.entries) {
          if (slots[t].day == day && i != except) {
            sum = _check(sum + recipes[values[i]].nutrients[id]! * (portions[i][e.id] ?? e.minQuarters));
          }
        }
        return sum;
      }

      for (final (i, s) in cookSlots.indexed) {
        if (values[i] < 0) continue;
        final r = recipes[values[i]];
        final twinDay = leftoverTwin[i];
        int? bestQ;
        var bestKey = 0;
        for (var q = e.minQuarters; q <= e.maxQuarters; q++) {
          // Only a step the screens can show exactly (a whole quarter of food).
          if (!e.wholeStep(q)) continue;
          var fits = true;
          for (final MapEntry(key: id, value: max) in e.dailyMax.entries) {
            final per = _check(r.nutrients[id]! * q);
            if (_check(dayLoad(s.day, id, except: i) + per) > max * 4) fits = false;
            if (twinDay != null && _check(dayLoad(twinDay, id, except: i) + per) > max * 4) fits = false;
          }
          if (!_mainMealFits(e, r, q)) fits = false;
          if (!fits) continue;
          final energy = r.nutrients[tuning.energyNutrient];
          // Only the main meal aims at the main-meal energy; other meals keep the standard portion.
          final target = s.main ? e.mainMealEnergy : null;
          final high = e.mainMealEnergyMax ?? target;
          final miss = target == null || energy == null
              ? 0
              : _check(energy * q) < target * 4
              ? _check(target * 4 - energy * q)
              : _check(energy * q) > high! * 4
              ? _check(energy * q - high * 4)
              : 0;
          // Closest to the energy target, then closest to a standard portion, then smaller.
          final key = _check(miss * 8 + (q - 4).abs());
          if (bestQ == null || key < bestKey) {
            bestQ = q;
            bestKey = key;
          }
        }
        portions[i][e.id] = bestQ ?? e.minQuarters;
      }
    }

    // Stage 7b: the 0003 daily floor, when the plan holds the whole day.
    // The food of day d: its cook slots and the leftovers eaten on it.
    List<int> eatenOn(int d) => [
      for (final i in slotsOfDay[d])
        if (values[i] >= 0) i,
      for (final MapEntry(key: t, value: i) in leftoverOf.entries)
        if (slots[t].day == d) i,
    ];
    bool fullyPlanned(int d) => eatenOn(d).length == input.meals.length;
    int? dayEnergy(EaterRules e, int d) {
      var sum = 0;
      for (final i in eatenOn(d)) {
        final energy = recipes[values[i]].nutrients[tuning.energyNutrient];
        if (energy == null) return null;
        sum = _check(sum + energy * (portions[i][e.id] ?? e.minQuarters));
      }
      return sum;
    }

    if (input.wholeDay) {
      for (final e in eaters) {
        final floor = e.dailyEnergyFloor;
        if (floor == null) continue;
        for (var d = 0; d < input.days; d++) {
          if (!fullyPlanned(d)) continue;
          while ((dayEnergy(e, d) ?? floor * 4) < floor * 4) {
            // Raise the first portion that can grow within every daily
            // upper limit on each day it is eaten (a leftover shares its
            // session's portion); stop when none can.
            int? raise;
            var raiseTo = 0;
            for (final i in eatenOn(d)) {
              final q = portions[i][e.id] ?? e.minQuarters;
              // The next step the screens can show exactly ([EaterRules.wholeStep]).
              var next = q + 1;
              while (next <= e.maxQuarters && !e.wholeStep(next)) {
                next++;
              }
              if (next > e.maxQuarters) continue;
              if (!_mainMealFits(e, recipes[values[i]], next)) continue;
              final days = {
                cookSlots[i].day,
                for (final MapEntry(key: t, value: j) in leftoverOf.entries)
                  if (j == i) slots[t].day,
              };
              var fits = true;
              for (final MapEntry(key: id, value: max) in e.dailyMax.entries) {
                for (final day in days) {
                  var load = 0;
                  for (final j in eatenOn(day)) {
                    load = _check(load + recipes[values[j]].nutrients[id]! * (portions[j][e.id] ?? e.minQuarters));
                  }
                  if (_check(load + recipes[values[i]].nutrients[id]! * (next - q)) > max * 4) fits = false;
                }
              }
              if (fits) {
                raise = i;
                raiseTo = next;
                break;
              }
            }
            if (raise == null) break;
            portions[raise][e.id] = raiseTo;
          }
        }
      }
    }

    // Stage 8: re-validate every hard rule on the final plan.
    final failed = <int>{};
    for (final (i, s) in cookSlots.indexed) {
      if (values[i] < 0) continue;
      final r = recipes[values[i]];
      if (!plannerAllows(input, r, s.day, s.meal)) failed.add(i);
      for (final e in eaters) {
        final q = portions[i][e.id]!;
        if (q < e.minQuarters || q > e.maxQuarters || !e.wholeStep(q)) failed.add(i);
        if (!_mainMealFits(e, r, q)) failed.add(i);
      }
    }
    for (final MapEntry(key: t, value: i) in leftoverOf.entries) {
      if (!plannerAllows(input, recipes[values[i]], slots[t].day, slots[t].meal)) failed.add(i);
    }
    for (var d = 0; d < input.days; d++) {
      for (final e in eaters) {
        for (final MapEntry(key: id, value: max) in e.dailyMax.entries) {
          var sum = 0;
          for (final i in slotsOfDay[d]) {
            if (values[i] >= 0) sum = _check(sum + recipes[values[i]].nutrients[id]! * portions[i][e.id]!);
          }
          for (final MapEntry(key: t, value: i) in leftoverOf.entries) {
            if (slots[t].day == d) sum = _check(sum + recipes[values[i]].nutrients[id]! * portions[i][e.id]!);
          }
          if (sum > max * 4) {
            failed.addAll(slotsOfDay[d].where((i) => values[i] >= 0));
            failed.addAll([
              for (final MapEntry(key: t, value: i) in leftoverOf.entries)
                if (slots[t].day == d) i,
            ]);
          }
        }
      }
      // The weekly counts ([EaterRules.weeklyMax]), leftovers included.
      if (!_weekFits(values, d, leftoverOf)) {
        failed.addAll(slotsOfDay[d].where((i) => values[i] >= 0));
        failed.addAll([
          for (final MapEntry(key: t, value: i) in leftoverOf.entries)
            if (slots[t].day == d) i,
        ]);
      }
    }

    // The 0003 daily floor on the final portions: a fully planned day of a
    // whole-day plan under an eater's floor, or with unknown energy.
    final belowFloor = <int>{};
    if (input.wholeDay) {
      for (var d = 0; d < input.days; d++) {
        if (!fullyPlanned(d)) continue;
        for (final e in eaters) {
          final floor = e.dailyEnergyFloor;
          if (floor == null) continue;
          final energy = dayEnergy(e, d);
          if (energy == null || energy < floor * 4) belowFloor.add(d);
        }
      }
    }

    // Stage 9: reason codes.
    final runSlots = <int>{}, repeatSlots = <int>{};
    _caps(values, runSlots, repeatSlots);
    final firstUse = <int, List<String>>{};
    for (final (k, item) in items.indexed) {
      for (final (i, s) in cookSlots.indexed) {
        if (values[i] >= 0 &&
            !failed.contains(i) &&
            s.day <= input.useSoonItems[item]! &&
            itemsUsed[values[i]].contains(k)) {
          (firstUse[i] ??= []).add(item);
          break;
        }
      }
    }
    final out = <PlannedSlot>[];
    for (final (t, s) in slots.indexed) {
      final i = byKey[s.day * 4 + s.mealIndex];
      final twin = leftoverOf[t];
      if (twin != null && !failed.contains(twin)) {
        out.add(
          PlannedSlot(
            day: s.day,
            meal: s.meal,
            kind: SlotKind.leftover,
            recipeId: recipes[values[twin]].id,
            portions: Map.unmodifiable(portions[twin]),
            reasons: [PlanReason.leftover, if (belowFloor.contains(s.day)) PlanReason.belowDailyFloor],
            leftoverFromDay: cookSlots[twin].day,
          ),
        );
      } else if (i == null || (twin != null && failed.contains(twin))) {
        out.add(PlannedSlot(day: s.day, meal: s.meal, kind: SlotKind.free, reasons: const [PlanReason.free]));
      } else if (values[i] < 0 || failed.contains(i)) {
        final reason = failed.contains(i)
            ? PlanReason.failedRecheck
            : (s.lockedId != null ? PlanReason.lockedRefused : PlanReason.nothingFits);
        out.add(PlannedSlot(day: s.day, meal: s.meal, kind: SlotKind.empty, reasons: [reason]));
      } else {
        final r = recipes[values[i]];
        final weekend = !_weeknight(s.day);
        final long = r.minutes > tuning.weeknightMaxMinutes;
        out.add(
          PlannedSlot(
            day: s.day,
            meal: s.meal,
            kind: SlotKind.cook,
            recipeId: r.id,
            portions: Map.unmodifiable(portions[i]),
            usesSoon: List.unmodifiable(firstUse[i] ?? const <String>[]),
            reasons: List.unmodifiable([
              if (s.lockedId != null) PlanReason.locked,
              if (s.lockedId == null && s.candidates.length < tuning.lowCoverage) PlanReason.lowCoverage,
              if (firstUse.containsKey(i)) PlanReason.usesSoon,
              if (goals.isNotEmpty && nutrientPenalty[values[i]] == 0) PlanReason.fitsGoals,
              if (s.main && !weekend && !long) PlanReason.quickWeeknight,
              if (s.main && weekend && long) PlanReason.longOnWeekend,
              if (r.preference > 0) PlanReason.liked,
              if (runSlots.contains(i)) PlanReason.relaxedVarietyRun,
              if (repeatSlots.contains(i)) PlanReason.relaxedRepeatNextDay,
              if (belowFloor.contains(s.day)) PlanReason.belowDailyFloor,
            ]),
          ),
        );
      }
    }
    return PlannerResult(
      slots: List.unmodifiable(out),
      objective: objective,
      iterations: _iterations,
      evaluations: evaluations,
      exact: _exact,
      maxIntermediate: maxSeen,
    );
  }

  /// Whether recipe [r] as a leftover on [day], at the smallest portions, keeps
  /// that day within every eater's daily limits.
  bool _leftoverFits(List<int> values, int r, int day) {
    for (final e in eaters) {
      for (final MapEntry(key: id, value: max) in e.dailyMax.entries) {
        var sum = _check(recipes[r].nutrients[id]! * e.minQuarters);
        for (final i in slotsOfDay[day]) {
          if (values[i] >= 0) sum = _check(sum + recipes[values[i]].nutrients[id]! * e.minQuarters);
        }
        if (sum > max * 4) return false;
      }
    }
    return true;
  }
}

import '../models/plan.dart';

/// The fast a recipe satisfies, or a fast day requires (0008 `fast`).
///
/// An ordered lattice, strictest first: strict ⊂ oil ⊂ fish ⊂ none
/// (research/planning/03 §4.3 step 2). A recipe fits a day when it is at
/// least as strict as the day requires: a strict-fast recipe fits any day.
enum RecipeFast {
  strict,
  oil,
  fish,
  none;

  /// Whether a recipe with this fast fits a day that requires [required].
  bool fits(RecipeFast required) => index <= required.index;
}

/// The largest absolute value allowed for any integer attribute of a recipe or
/// goal. With [maxPlannerWeight], at most [maxPlannerSlots] slots and
/// [maxPlannerGoals] goals, every sum the scorer forms stays far below 2^53
/// (the bound is worked out in [plannerBound] and checked at run time).
const maxPlannerValue = 10000000;

/// The largest tier weight the tuning may set.
const maxPlannerWeight = 1000;

/// The largest weight of one nutrient goal.
const maxGoalWeight = 100;

/// The most use-soon pantry items one plan may weigh.
const maxUseSoonItems = 1000;

/// The most planned slots (days × meals) one plan may have.
const maxPlannerSlots = 112;

/// The most nutrient goals one plan may have.
const maxPlannerGoals = 32;

/// The largest integer exactly representable on every platform (2^53 − 1).
const maxSafeInteger = 9007199254740991;

/// A recipe as the planner sees it: integer attributes only.
///
/// The caller computes these from the recipe file, the food table and the
/// price pack (0006, 0008); the planner only compares them.
class PlannerRecipe {
  const PlannerRecipe({
    required this.id,
    this.meals = const {MealSlot.dinner},
    this.minutes = 0,
    this.costBani,
    this.nutrients = const {},
    this.allergens = const {},
    this.foods = const {},
    this.fast = RecipeFast.none,
    this.pregnancySafe = false,
    this.containsRice = false,
    this.preference = 0,
    this.varietyKey = '',
    this.useSoon = const {},
  });

  /// Stable id; recipes are ordered by id, so list order never matters.
  final String id;

  /// The meals this recipe can be planned for.
  final Set<MealSlot> meals;

  /// Total time in minutes.
  final int minutes;

  /// Cost of one serving in bani; null when no price pack covers it.
  final int? costBani;

  /// Nutrients of one serving, integer units the caller fixes per id
  /// (for example kcal, mg, µg). A missing id is unknown, never 0.
  final Map<String, int> nutrients;

  /// Allergen ids (computed by 0008 from the food-list taxonomy).
  final Set<String> allergens;

  /// Food ids in the recipe (for avoid lists).
  final Set<String> foods;

  final RecipeFast fast;

  /// Hand-set and checked per 0008.
  final bool pregnancySafe;

  /// Rice or a dish with rice: leftovers keep 1 day, not 2 (0013 Q9).
  final bool containsRice;

  /// Liked foods minus learned swaps (higher is better), computed by the caller.
  final int preference;

  /// Similarity key (dish family or main protein) for variety caps.
  final String varietyKey;

  /// Pantry items marked "use soon" that this recipe uses.
  final Set<String> useSoon;

  /// This recipe with [costBani] as its cost per serving (null: unknown).
  PlannerRecipe withCost(int? costBani) => _with(costBani, nutrients);

  /// This recipe with [nutrients] in place of its own.
  PlannerRecipe withNutrients(Map<String, int> nutrients) => _with(costBani, nutrients);

  PlannerRecipe _with(int? costBani, Map<String, int> nutrients) => PlannerRecipe(
    id: id,
    meals: meals,
    minutes: minutes,
    costBani: costBani,
    nutrients: nutrients,
    allergens: allergens,
    foods: foods,
    fast: fast,
    pregnancySafe: pregnancySafe,
    containsRice: containsRice,
    preference: preference,
    varietyKey: varietyKey,
    useSoon: useSoon,
  );
}

/// One eater's hard rules (tier T1). The planner never trades these off.
///
/// [allows] is the per-slot predicate; [dailyMax] is checked per day once
/// portions are known. A missing nutrient value under a [dailyMax] refuses the
/// recipe: an unknown amount cannot be shown to be under a limit.
class EaterRules {
  const EaterRules({
    required this.id,
    this.allergens = const {},
    this.avoidFoods = const {},
    this.neverAgain = const {},
    this.pregnant = false,
    this.fastDays = const {},
    this.dailyMax = const {},
    this.weeklyMax = const {},
    this.minQuarters = 3,
    this.maxQuarters = 6,
    this.mainMealEnergy,
    this.mainMealEnergyMax,
    this.mainMealMax = const {},
    this.shareQuarters = 4,
    this.dailyEnergyFloor,
    this.extra,
  });

  final String id;

  /// Allergens this eater must not have.
  final Set<String> allergens;

  /// Foods this eater avoids (allergy, intolerance, medical advice, religion).
  final Set<String> avoidFoods;

  /// Recipe ids marked "never again".
  final Set<String> neverAgain;

  /// Only pregnancy-safe recipes.
  final bool pregnant;

  /// Day index (0-based) → the fast that day requires.
  final Map<int, RecipeFast> fastDays;

  /// Nutrient id → most allowed per day, summed over planned slots at the
  /// chosen portions (upper limits, 0003 and 0015).
  final Map<String, int> dailyMax;

  /// Nutrient id → most allowed in any 7 days running of the plan (the
  /// whole plan when it is shorter), summed over every planned slot this
  /// eater eats from, cooked or leftover, one serving each whatever the
  /// portion: a count, such as fish meals a week in pregnancy and while
  /// breastfeeding (0003 part 5; at most 3: FDA/EPA 2–3 servings a week,
  /// EFSA 1–2 up to 3–4). A missing value refuses the recipe. Days before
  /// the plan's first day are not known to the planner.
  final Map<String, int> weeklyMax;

  /// Portion bounds in quarters (3/4 .. 6/4 by default). Set [minQuarters] to 4
  /// where 0003 allows no deficit, so a plan never shrinks that eater's meal.
  final int minQuarters;
  final int maxQuarters;

  /// Target energy of the main meal for portion steps, in the unit of the
  /// tuning's energy nutrient; null keeps the standard portion. With
  /// [mainMealEnergyMax] it is the lower end of a band: a portion whose
  /// energy is anywhere in [mainMealEnergy]..[mainMealEnergyMax] meets it,
  /// so a dish already in the band keeps the standard portion.
  final int? mainMealEnergy;

  /// Upper end of the main-meal energy band (null: [mainMealEnergy] is a
  /// single target). At least [mainMealEnergy].
  final int? mainMealEnergyMax;

  /// Nutrient id → most allowed in one planned meal at the chosen portion,
  /// per standard serving (checked as value × quarters ≤ max × 4, like
  /// [dailyMax]): a larger portion never passes a per-meal limit that one
  /// standard serving had to pass (0003: tightened, never loosened). It holds
  /// at every planned meal (the main meal, a second main meal, a breakfast;
  /// 0013 Q2), as the main-meal salt limit is the per-meal one. A missing
  /// value under such a limit refuses the recipe at any meal.
  final Map<String, int> mainMealMax;

  /// This eater's share of the pot in quarters of a serving (1,5 portions
  /// → 6; 1..40). A portion step is taken only when it gives this share a
  /// whole number of quarters ([wholeStep]): the screens and the shopping
  /// list show and buy whole quarters, so a step whose amount would be
  /// rounded (1,5 × 5/4 = 1,875 → 2 portions) would show more than the
  /// limits were checked on (0003). [minQuarters] is always allowed.
  final int shareQuarters;

  /// Whether step [quarters] gives this eater a whole number of quarters of
  /// a serving ([shareQuarters] × [quarters] / 4), or is [minQuarters].
  bool wholeStep(int quarters) => quarters == minQuarters || shareQuarters * quarters % 4 == 0;

  /// The 0003 daily calorie floor (part 4.2: about 1,200 kcal a day for
  /// women, 1,500 for men, unless a clinician set another value), in the
  /// unit of the tuning's energy nutrient; null when none applies. It acts
  /// only when the plan holds the whole day ([PlannerInput.wholeDay]) and a
  /// day has every meal planned: portions are raised (within [maxQuarters]
  /// and every [dailyMax]) until the day reaches it, and a day that still
  /// cannot, or whose energy is not known, carries
  /// [PlanReason.belowDailyFloor] on each of its slots, so no screen shows
  /// it as a complete day.
  final int? dailyEnergyFloor;

  /// Further hard rules (medicine rules, equipment), true when allowed.
  final bool Function(PlannerRecipe recipe, int day, MealSlot meal)? extra;

  /// Whether this eater's per-slot hard rules allow [recipe] on [day] at [meal].
  bool allows(PlannerRecipe recipe, int day, MealSlot meal) {
    if (neverAgain.contains(recipe.id)) return false;
    if (recipe.allergens.any(allergens.contains)) return false;
    if (recipe.foods.any(avoidFoods.contains)) return false;
    if (pregnant && !recipe.pregnancySafe) return false;
    final fast = fastDays[day];
    if (fast != null && !recipe.fast.fits(fast)) return false;
    for (final id in dailyMax.keys) {
      if (!recipe.nutrients.containsKey(id)) return false;
    }
    for (final MapEntry(key: id, value: max) in weeklyMax.entries) {
      final value = recipe.nutrients[id];
      if (value == null || value > max) return false;
    }
    return extra?.call(recipe, day, meal) ?? true;
  }
}

/// A nutrient goal per serving, scored by goal programming (tier T3):
/// deviation below [min] or above [max], times [weight]. A missing value
/// counts as [missingPenalty] (default: [max]), so an unknown does not beat a
/// known value that is close to the goal.
class NutrientGoal {
  const NutrientGoal({required this.id, required this.min, required this.max, this.weight = 1, int? missingPenalty})
    : missingPenalty = missingPenalty ?? (max > 0 ? max : 1);

  final String id;
  final int min;
  final int max;
  final int weight;
  final int missingPenalty;
}

/// A soft tier of the objective with its tolerance band (0013 Q7).
///
/// Its value is `floor(raw × weight / band)`: plans whose raw scores fall in
/// the same band count as equal on this tier, so later tiers still act
/// (ε-lexicographic tiers, research/planning/03 §4.3 verification fix).
class TierSpec {
  const TierSpec(this.id, {this.weight = 1, this.band = 1});

  factory TierSpec.fromJson(Map<String, Object?> json) =>
      TierSpec(json['id']! as String, weight: (json['weight'] as int?) ?? 1, band: (json['band'] as int?) ?? 1);

  /// One of [plannerTierIds].
  final String id;
  final int weight;
  final int band;
}

/// The soft tiers the planner knows, in the default order of 0013 Q7.
const plannerTierIds = ['nutrients', 'weeknightTime', 'useSoon', 'budget', 'time', 'preferences', 'variety'];

/// The variety caps, which act above every soft tier and are relaxed (broken
/// as little as possible) in the order the tuning gives.
const plannerCapIds = ['varietyRun', 'repeatNextDay'];

/// The planner's knowledge-file values (0004): tier order, weights, bands,
/// caps, leftovers and the search budget. Read from
/// `knowledge/planning/planner.json` by the app; never a user setting (Q14).
class PlannerTuning {
  const PlannerTuning({
    required this.tiers,
    required this.relaxOrder,
    required this.maxRunDays,
    required this.repeatWindowDays,
    required this.weeknightMaxMinutes,
    required this.energyNutrient,
    required this.lowCoverage,
    required this.leftoversEnabled,
    required this.fridgeDays,
    required this.riceDays,
    required this.iterationBudget,
    required this.exactLimit,
    required this.dayEnumLimit,
  });

  /// Reads the knowledge file's JSON. Throws a [FormatException] on an unknown
  /// tier or cap, a weight or band out of range, or a missing field.
  factory PlannerTuning.fromJson(Map<String, Object?> json) {
    T field<T>(Map<String, Object?> map, String key) {
      final value = map[key];
      if (value is! T) throw FormatException('planner tuning: "$key" missing or of the wrong type');
      return value;
    }

    final tiers = [for (final t in field<List<Object?>>(json, 'tiers')) TierSpec.fromJson(t! as Map<String, Object?>)];
    final leftovers = field<Map<String, Object?>>(json, 'leftovers');
    final search = field<Map<String, Object?>>(json, 'search');
    final tuning = PlannerTuning(
      tiers: tiers,
      relaxOrder: [for (final c in field<List<Object?>>(json, 'relaxOrder')) c! as String],
      maxRunDays: field<int>(json, 'maxRunDays'),
      repeatWindowDays: field<int>(json, 'repeatWindowDays'),
      weeknightMaxMinutes: field<int>(json, 'weeknightMaxMinutes'),
      energyNutrient: field<String>(json, 'energyNutrient'),
      lowCoverage: field<int>(json, 'lowCoverage'),
      leftoversEnabled: field<bool>(leftovers, 'enabled'),
      fridgeDays: field<int>(leftovers, 'fridgeDays'),
      riceDays: field<int>(leftovers, 'riceDays'),
      iterationBudget: field<int>(search, 'iterationBudget'),
      exactLimit: field<int>(search, 'exactLimit'),
      dayEnumLimit: field<int>(search, 'dayEnumLimit'),
    );
    tuning.validate();
    return tuning;
  }

  /// Soft tiers in priority order (T3..T8 of 0013 Q7).
  final List<TierSpec> tiers;

  /// Caps in the order they may be broken: the first is relaxed first.
  final List<String> relaxOrder;

  /// The same variety key on at most this many consecutive days (Q7: 2).
  final int maxRunDays;

  /// Repeats of a recipe within this many days count against variety (T8).
  final int repeatWindowDays;

  /// The weeknight time band (Q3, Q7): longer dishes go to the weekend.
  final int weeknightMaxMinutes;

  /// The nutrient id portion steps aim with ([EaterRules.mainMealEnergy]).
  final String energyNutrient;

  /// Fewer hard-feasible candidates than this marks a slot `lowCoverage`.
  final int lowCoverage;

  /// Leftovers ship only when the knowledge file says so (Q2, Q3, Q9).
  final bool leftoversEnabled;

  /// Fridge days for cooked leftovers and for rice (Q9: 2 and 1).
  final int fridgeDays;
  final int riceDays;

  /// Improvement iterations; never wall-clock time (Q14).
  final int iterationBudget;

  /// Whole-plan exhaustive search when the candidate product is at most this.
  final int exactLimit;

  /// Exact re-fill of one day when its candidate product is at most this.
  final int dayEnumLimit;

  /// Throws a [FormatException] when a value is out of range.
  void validate() {
    final ids = {for (final t in tiers) t.id};
    if (ids.length != tiers.length || !ids.every(plannerTierIds.contains)) {
      throw FormatException('planner tuning: tiers must be distinct ids from $plannerTierIds');
    }
    for (final t in tiers) {
      if (t.weight < 0 || t.weight > maxPlannerWeight || t.band < 1 || t.band > maxPlannerValue) {
        throw FormatException('planner tuning: tier ${t.id} weight 0..$maxPlannerWeight, band 1..$maxPlannerValue');
      }
    }
    if (relaxOrder.toSet().length != plannerCapIds.length || !relaxOrder.every(plannerCapIds.contains)) {
      throw FormatException('planner tuning: relaxOrder must list each of $plannerCapIds once');
    }
    final counts = [maxRunDays, repeatWindowDays, weeknightMaxMinutes, lowCoverage, fridgeDays, riceDays];
    final search = [iterationBudget, exactLimit, dayEnumLimit];
    if (counts.any((v) => v < 0 || v > 10000) || search.any((v) => v < 0 || v > 1000000)) {
      throw const FormatException('planner tuning: a count or search limit is out of range');
    }
    if (maxRunDays < 1) throw const FormatException('planner tuning: maxRunDays must be at least 1');
  }
}

/// The values of `knowledge/planning/planner.json` (a test keeps them equal).
///
/// Every number is a design choice graded C in 0013 Q7 and Q14; the source is
/// the knowledge file, this constant only mirrors it for tests and defaults.
const defaultPlannerTuning = PlannerTuning(
  tiers: [
    TierSpec('nutrients', band: 50),
    TierSpec('weeknightTime'),
    TierSpec('useSoon'),
    TierSpec('budget', band: 500),
    TierSpec('time', band: 15),
    TierSpec('preferences'),
    TierSpec('variety'),
  ],
  relaxOrder: ['varietyRun', 'repeatNextDay'],
  maxRunDays: 2,
  repeatWindowDays: 7,
  weeknightMaxMinutes: 45,
  energyNutrient: 'energy_kcal',
  lowCoverage: 5,
  leftoversEnabled: false,
  fridgeDays: 2,
  riceDays: 1,
  iterationBudget: 400,
  exactLimit: 4096,
  dayEnumLimit: 512,
);

/// What the person (or household) asked for, plus the candidates and rules.
class PlannerInput {
  const PlannerInput({
    required this.days,
    required this.recipes,
    this.startWeekday = DateTime.monday,
    this.meals = const [MealSlot.dinner],
    this.cookingSessionsPerWeek = 3,
    this.cookingDays,
    this.wholeDay = false,
    this.leftovers = true,
    this.eaters = const [],
    this.goals = const [],
    this.useSoonItems = const {},
    this.locked = const {},
    this.seed = 0,
    this.tuning = defaultPlannerTuning,
  });

  /// Plan length in days (1..28).
  final int days;

  /// Weekday of day 0 ([DateTime.monday] .. [DateTime.sunday]).
  final int startWeekday;

  /// Planned meals per day; the first is the main meal (Q2: dinner).
  final List<MealSlot> meals;

  /// Main meals cooked per 7 days (Q3: 3; 0..7, the person's stepper).
  final int cookingSessionsPerWeek;

  /// Day indices to cook on; null spreads the sessions evenly.
  final Set<int>? cookingDays;

  /// True when [meals] are everything the eaters eat in a day, so a fully
  /// planned day is a day's intake and the 0003 daily floor
  /// ([EaterRules.dailyEnergyFloor]) applies to it. False (the default) when
  /// the plan holds only some meals (the app plans dinner only): the day's
  /// other food is the person's own, so no planned sum is a day's intake.
  final bool wholeDay;

  /// The person's leftover switch; acts only when the tuning enables leftovers.
  final bool leftovers;

  final List<PlannerRecipe> recipes;

  /// Everyone eating; every eater's hard rules apply to every slot (0014).
  final List<EaterRules> eaters;

  final List<NutrientGoal> goals;

  /// Pantry item id → last day index (0-based) it is good for "use soon" (Q7).
  final Map<String, int> useSoonItems;

  /// Day index → meal → recipe id the person locked. A locked slot is cooked.
  final Map<int, Map<MealSlot, String>> locked;

  /// "Show me another" changes the seed; same seed, same plan.
  final int seed;

  final PlannerTuning tuning;
}

/// What a slot holds.
enum SlotKind {
  /// A meal cooked from a recipe.
  cook,

  /// A leftover portion of an earlier cooking session (Q2, Q3).
  leftover,

  /// "Easy / eat out": never counts against anyone (Q1, Q3).
  free,

  /// Nothing fits every hard rule: left empty rather than a refused dish.
  empty,
}

/// Why a slot holds what it does; the language model turns these into
/// positive sentences (0005). Never a waste warning or a freshness verdict.
enum PlanReason {
  free,
  locked,
  lockedRefused,
  nothingFits,
  lowCoverage,
  leftover,
  usesSoon,
  fitsGoals,
  quickWeeknight,
  longOnWeekend,
  liked,
  relaxedVarietyRun,
  relaxedRepeatNextDay,
  failedRecheck,

  /// The plan holds the whole day, and this day stays under an eater's 0003
  /// daily floor at the largest portions the limits allow (or its energy is
  /// not known): it must not be shown as a complete day.
  belowDailyFloor,
}

/// One planned slot of the result.
class PlannedSlot {
  const PlannedSlot({
    required this.day,
    required this.meal,
    required this.kind,
    this.recipeId,
    this.portions = const {},
    this.reasons = const [],
    this.usesSoon = const [],
    this.leftoverFromDay,
  });

  final int day;
  final MealSlot meal;
  final SlotKind kind;
  final String? recipeId;

  /// Eater id → portion in quarters (3 = 3/4 .. 6 = 6/4).
  final Map<String, int> portions;
  final List<PlanReason> reasons;

  /// Use-soon items this slot is the first in the plan to use.
  final List<String> usesSoon;

  /// For a leftover, the day it was cooked.
  final int? leftoverFromDay;
}

/// The plan and how it was found.
class PlannerResult {
  const PlannerResult({
    required this.slots,
    required this.objective,
    required this.iterations,
    required this.evaluations,
    required this.exact,
    required this.maxIntermediate,
  });

  /// Slots by day, then by the input's meal order.
  final List<PlannedSlot> slots;

  /// The objective vector of the chosen cooking assignment (higher is better).
  final List<int> objective;

  /// Improvement iterations used (at most the tuning's budget).
  final int iterations;

  /// Objective evaluations made (the work done, independent of the device).
  final int evaluations;

  /// Whether the whole plan was found by exhaustive search.
  final bool exact;

  /// The largest absolute integer the scorer formed (≤ 2^53 − 1, checked).
  final int maxIntermediate;
}

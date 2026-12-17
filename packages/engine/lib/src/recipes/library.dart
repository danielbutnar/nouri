/// The recipe catalogue as the app uses it (phase 3, done criterion 6): the
/// compiled public recipes (`app/assets/data/recipes.json`), plus a private
/// pack the person loaded on their own device (share-alike or private-use
/// recipes, 0002 audit answer C), checked against the food table and the
/// shopping classes, and turned into the app's [Dish] and [Recipe] models,
/// the planner's [PlannerRecipe]s and a plan.
///
/// Every number here comes from the engine: nutrients per serving from the
/// food table (0006, `facts.dart`), display ranges from [servingRanges]
/// (0011 point 5), dishes per slot from the planner (0013 Q14).
library;

import '../food/food_table.dart';
import '../food/taxonomy.dart';
import '../models/amount.dart';
import '../models/dish.dart';
import '../models/member.dart';
import '../models/plan.dart';
import '../models/recipe.dart';
import '../plan.dart';
import '../planner/model.dart';
import '../planner/planner.dart';
import '../portions.dart';
import '../prices/plan_shopping.dart';
import 'catalog.dart';
import 'facts.dart';
import 'recipe_pack.dart';
import 'shop_classes.dart';

/// How far each end of a displayed per-serving range sits from the computed
/// value: ±10 %. A design choice (grade C): recipe calculations from food
/// tables differ from analysed dishes by about this much and more, and
/// people trust a range about as much as a point (research/logging
/// l1-portion-size, point 7: "store a range; show a range or no number";
/// ranges widen with uncertainty). The ends are then rounded to the card
/// steps of `portions.dart` (10 kcal, 1 g protein).
const servingRangeShare = 0.10;

/// Energy and protein of one serving as display ranges, or null when either
/// is unknown or only partly known (an ingredient line without a value makes
/// the sum a floor, and Nouri does not show a floor as a range).
NutrientRanges? servingRanges(Map<String, ServingNutrient> perServing) {
  final energy = perServing['energy_kcal'];
  final protein = perServing['protein_g'];
  if (energy == null || protein == null) return null;
  if (energy.amount == null || protein.amount == null || !energy.isComplete || !protein.isComplete) return null;
  NumberRange around(double v) => NumberRange(v * (1 - servingRangeShare), v * (1 + servingRangeShare));
  return NutrientRanges(
    kcal: roundRange(around(energy.amount!), kcalStep),
    proteinGrams: roundRange(around(protein.amount!), proteinStep),
  );
}

/// The app's amount for a recipe's household measure (`2 tbsp`, `0,5 kg`).
Amount measureAmount(Measure measure) => switch (measure.unit) {
  'g' => Amount.grams(measure.value),
  'kg' => Amount.grams(measure.value * 1000),
  'ml' => Amount.millilitres(measure.value),
  'l' => Amount.millilitres(measure.value * 1000),
  'piece' => Amount.pieces(measure.value),
  final unit => Amount(measure.value, Unit.values.byName(unit)),
};

MealSlot _slotOf(MealType meal) => switch (meal) {
  MealType.dinner => MealSlot.dinner,
  MealType.lunch => MealSlot.lunch,
  MealType.breakfast => MealSlot.breakfast,
  MealType.snack => MealSlot.snack,
};

RecipeFast _fastOf(FastType fast) => switch (fast) {
  FastType.strict => RecipeFast.strict,
  FastType.oil => RecipeFast.oil,
  FastType.fish => RecipeFast.fish,
  FastType.none => RecipeFast.none,
};

/// The public recipes plus the private ones of this device, checked and
/// ready for the screens and the planner.
class RecipeLibrary {
  RecipeLibrary._(this.foods, this.shop, this.taxonomy, this.recipes, this.privateIds, this.skipped);

  /// Builds the library. Every recipe is checked with `checkRecipe` against
  /// [foods] and [shop]; one that fails (a private pack written for another
  /// food table, say) is left out and named in [skipped], never half-used.
  /// A private recipe whose id is already public is left out too: the public
  /// one stands.
  factory RecipeLibrary({
    required FoodTable foods,
    required ShopCatalog shop,
    required RecipePack public,
    RecipePack? private,
    FoodTaxonomy? taxonomy,
  }) {
    final tax = taxonomy ?? FoodTaxonomy.standard;
    final recipes = <String, CatalogRecipe>{};
    final privateIds = <String>{};
    final skipped = <String, String>{};
    void add(CatalogRecipe recipe, {required bool isPrivate}) {
      if (recipes.containsKey(recipe.id)) {
        skipped[recipe.id] = 'the id is already used by a public recipe';
        return;
      }
      final errors = checkRecipe(recipe, foods, shopClasses: shop.ids, taxonomy: tax);
      if (errors.isNotEmpty) {
        skipped[recipe.id] = errors.first;
        return;
      }
      recipes[recipe.id] = recipe;
      if (isPrivate) privateIds.add(recipe.id);
    }

    for (final r in public.recipes.values) {
      add(r, isPrivate: false);
    }
    if (private != null) {
      for (final r in private.recipes.values) {
        add(r, isPrivate: true);
      }
    }
    final sorted = {for (final id in recipes.keys.toList()..sort()) id: recipes[id]!};
    return RecipeLibrary._(
      foods,
      shop,
      tax,
      Map.unmodifiable(sorted),
      Set.unmodifiable(privateIds),
      Map.unmodifiable(skipped),
    );
  }

  final FoodTable foods;
  final ShopCatalog shop;
  final FoodTaxonomy taxonomy;

  /// Every usable recipe by id, sorted by id.
  final Map<String, CatalogRecipe> recipes;

  /// Ids of the recipes from the private pack (kept on this device only).
  final Set<String> privateIds;

  /// Recipes left out, with the first reason.
  final Map<String, String> skipped;

  bool isPrivate(String id) => privateIds.contains(id);

  final _perServing = <String, Map<String, ServingNutrient>>{};
  final _dishes = <String, Dish>{};
  final _planner = <String, PlannerRecipe>{};

  /// Nutrients of one serving as written (optional lines left out).
  Map<String, ServingNutrient> perServing(String id) => _perServing[id] ??= nutrientsPerServing(_recipe(id), foods);

  CatalogRecipe _recipe(String id) => recipes[id] ?? (throw ArgumentError.value(id, 'id', 'No such recipe'));

  /// Where the energy and protein numbers of [id] come from: the food tables
  /// whose values were summed, by name. Null when there is no range to show.
  String? nutrientSource(String id) {
    final per = perServing(id);
    if (servingRanges(per) == null) return null;
    final sources = {...per['energy_kcal']!.sources, ...per['protein_g']!.sources};
    final names = [
      if (sources.contains('ciqual')) 'CIQUAL 2025',
      if (sources.any((s) => s.startsWith('usda:'))) 'USDA FoodData Central',
    ];
    return 'Computed by Nouri from ${names.join(' and ')}';
  }

  /// The dish card for [id]: Romanian name, English subtitle, no picture yet
  /// (an empty id: the app draws a neutral placeholder, never another dish's
  /// picture), and the per-serving ranges with their source.
  Dish dish(String id) => _dishes[id] ??= () {
    final r = _recipe(id);
    final ranges = servingRanges(perServing(id));
    return Dish(
      id: r.id,
      name: r.name.ro,
      subtitle: r.subtitle.en,
      picture: '',
      minutes: r.minutes,
      level: r.level,
      perPortion: ranges ?? const NutrientRanges(kcal: NumberRange(0, 0), proteinGrams: NumberRange(0, 0)),
      nutrientSource: nutrientSource(id),
      checked: true,
    );
  }();

  /// The recipe as the recipe and cooking screens show it, steps in
  /// Romanian when [romanian], else in English. Ingredient names are
  /// Romanian with the English gloss below (as the design shows).
  Recipe recipe(String id, {bool romanian = false}) {
    final r = _recipe(id);
    return Recipe(
      dishId: r.id,
      servings: r.servings.toDouble(),
      ingredients: [
        for (final i in r.ingredients)
          Ingredient(
            id: i.shop ?? 'water',
            name: i.optional ? '${i.name.ro} (opțional)' : i.name.ro,
            nameEn: i.optional ? '${i.name.en}, optional' : i.name.en,
            amount: measureAmount(i.measure),
            grams: i.grams,
            food: i.taxon,
          ),
      ],
      steps: [for (final s in r.steps) RecipeStep(romanian ? s.ro : s.en, timerMinutes: s.timerMinutes)],
    );
  }

  /// Pregnancy-safe: hand-set and checked against the computed hazards
  /// (0003, 0008).
  bool pregnancySafe(String id) {
    final r = _recipe(id);
    return r.pregnancySafe && pregnancyHazards(r, foods).isEmpty;
  }

  /// The recipe as the planner sees it: integers only. Nutrients are
  /// whole kcal and whole grams per serving, and only when every line has a
  /// value (an unknown is never 0).
  PlannerRecipe plannerRecipe(String id) => _planner[id] ??= () {
    final r = _recipe(id);
    final per = perServing(id);
    int? whole(String nutrient) {
      final n = per[nutrient];
      return n == null || n.amount == null || !n.isComplete ? null : n.amount!.round();
    }

    final energy = whole('energy_kcal');
    final protein = whole('protein_g');
    return PlannerRecipe(
      id: r.id,
      meals: {for (final m in r.meals) _slotOf(m)},
      minutes: r.minutes,
      nutrients: {'energy_kcal': ?energy, 'protein_g': ?protein},
      allergens: {for (final a in recipeAllergens(r, foods, taxonomy: taxonomy)) a.name},
      foods: {for (final i in r.ingredients) ?i.taxon},
      fast: _fastOf(r.fast),
      pregnancySafe: pregnancySafe(id),
      containsRice: r.ingredients.any((i) => i.shop == 'rice'),
      varietyKey: _varietyKey(r),
    );
  }();

  /// The main protein of a dish, for the planner's variety caps: the food
  /// family (`chicken`, `pork`) of the heaviest meat or fish line, or ''
  /// for a dish without one.
  String _varietyKey(CatalogRecipe r) {
    CatalogIngredient? main;
    for (final i in r.ingredients) {
      final taxon = i.taxon;
      if (taxon == null || !taxonomy.contains(taxon)) continue;
      final top = taxonomy.topGroup(taxon).id;
      if (top != 'meat' && top != 'fish-seafood') continue;
      if (main == null || i.grams > main.grams) main = i;
    }
    if (main == null) return '';
    return taxonomy[main.taxon!].parentId ?? main.taxon!;
  }
}

/// A plan made by the planner from a [RecipeLibrary].
class LibraryPlan {
  const LibraryPlan({required this.days, required this.planned});

  final List<PlanDay> days;

  /// What each slot holds, to keep the plan the same from one opening to
  /// the next: day → slot → recipe id, or '' for a free slot.
  final Map<int, Map<MealSlot, String>> planned;
}

/// Main meals cooked per 7 days by default (0013 Q3).
const defaultCookingSessions = 3;

/// What the planner aims one main-meal serving at (tier T3, goal
/// programming): 450–850 kcal and 20–60 g protein, protein weighted 10 so a
/// gram counts like 10 kcal. Grade C design choices: a main meal of about a
/// third of a 2,000 kcal day give or take, and protein spread over meals
/// (research/planning/03 §4.3; 0013 Q7 puts nutrients first among the soft
/// tiers). Without them the planner would happily serve a side salad as
/// dinner. They are soft: nothing is refused for missing them.
const mainMealGoals = [
  NutrientGoal(id: 'energy_kcal', min: 450, max: 850),
  NutrientGoal(id: 'protein_g', min: 20, max: 60, weight: 10),
];

/// Whether day [day] is a cooking day that keeps [sessionsPerWeek] cooking
/// days in every 7 days, given the cooking days already decided before it
/// ([cooking], days from the plan start). It looks at the 6 days before
/// [day]: a day cooks when they hold fewer than [sessionsPerWeek] cooking
/// days. Days of that window before the plan start (already gone, so
/// unknown) count as their even share, rounded half up. On a plan that
/// rolls forward one day at a time this repeats the week exactly: the new
/// day cooks when the day 7 days earlier did.
bool keepsCookingRhythm(int day, Set<int> cooking, int sessionsPerWeek) {
  final from = day - 6;
  final unknown = from < 0 ? -from : 0;
  var count = (2 * sessionsPerWeek * unknown + 7) ~/ 14;
  for (var d = from < 0 ? 0 : from; d < day; d++) {
    if (cooking.contains(d)) count++;
  }
  return count < sessionsPerWeek;
}

/// A [length]-day plan from [start], made by the planner (0013 Q14) from
/// [library] for the [meals] (the first is the main meal; 0013 Q2: dinner).
///
/// Stable from one opening to the next: each slot of [planned] (the last
/// plan, keyed by day from [start]) is kept when its recipe still exists and
/// is still allowed, a recipe in [swaps] wins over it, and a day stays a
/// cooking day or a free day as [planned] says. Only slots without a kept
/// recipe are planned again. Ids that no longer exist are dropped, never an
/// error.
///
/// Hard rules: [allows] (the person's food preferences) and, when
/// [pregnant], pregnancy-safe recipes only. Portions never go below the
/// standard one (`minQuarters` 4), so no plan makes a deficit 0003 does
/// not allow. Same inputs, same plan: the seed is the start date.
LibraryPlan planFromLibrary(
  RecipeLibrary library, {
  required DateTime start,
  required int length,
  Map<int, Map<MealSlot, String>> swaps = const {},
  Map<int, Map<MealSlot, String>> planned = const {},
  bool Function(String id)? allows,
  bool pregnant = false,
  List<MealSlot> meals = const [MealSlot.dinner],
  int cookingSessionsPerWeek = defaultCookingSessions,
  Map<MealSlot, String> times = defaultMealTimes,
  List<NutrientGoal> goals = mainMealGoals,
}) {
  if (length < 1) throw ArgumentError.value(length, 'length', 'A plan has at least 1 day');
  bool fits(String id, MealSlot slot) {
    final recipe = library.recipes[id];
    if (recipe == null || !recipe.meals.map(_slotOf).contains(slot)) return false;
    if (allows != null && !allows(id)) return false;
    return !pregnant || library.pregnancySafe(id);
  }

  final main = meals.first;
  final locked = <int, Map<MealSlot, String>>{};
  for (var d = 0; d < length; d++) {
    for (final slot in meals) {
      final swap = swaps[d]?[slot];
      final kept = planned[d]?[slot];
      final id = swap != null && fits(swap, slot) ? swap : (kept != null && fits(kept, slot) ? kept : null);
      if (id != null) (locked[d] ??= {})[slot] = id;
    }
  }
  Set<int>? cookingDays;
  if (planned.isNotEmpty || locked.isNotEmpty) {
    final spread = defaultCookingDays(length, cookingSessionsPerWeek);
    // A day the last plan did not cover (the new last day after the plan
    // rolled forward, or a day whose slot came out empty) keeps the weekly
    // rhythm of the days before it; without a last plan, the even spread.
    final rhythm = planned.values.any((slots) => slots.containsKey(main));
    final cooking = <int>{};
    for (var d = 0; d < length; d++) {
      final kept = planned[d]?[main];
      final cook = locked[d]?[main] != null
          ? true
          : kept != null
          ? kept.isNotEmpty
          : rhythm
          ? keepsCookingRhythm(d, cooking, cookingSessionsPerWeek)
          : spread.contains(d);
      if (cook) cooking.add(d);
    }
    cookingDays = cooking;
  }
  final result = planMeals(
    PlannerInput(
      days: length,
      startWeekday: start.weekday,
      meals: meals,
      cookingSessionsPerWeek: cookingSessionsPerWeek,
      cookingDays: cookingDays,
      recipes: [for (final id in library.recipes.keys) library.plannerRecipe(id)],
      eaters: [EaterRules(id: 'eater', pregnant: pregnant, minQuarters: 4, extra: (r, _, slot) => fits(r.id, slot))],
      goals: goals,
      locked: locked,
      seed: start.year * 10000 + start.month * 100 + start.day,
    ),
  );
  final byDay = <int, List<PlannedSlot>>{};
  for (final s in result.slots) {
    (byDay[s.day] ??= []).add(s);
  }
  return LibraryPlan(
    days: [
      for (var d = 0; d < length; d++)
        PlanDay(
          date: addDays(start, d),
          fixed: d < fixedDays,
          meals: [
            for (final s in byDay[d] ?? const <PlannedSlot>[])
              if (s.recipeId case final id? when s.kind == SlotKind.cook || s.kind == SlotKind.leftover)
                Meal(slot: s.meal, dishId: id, time: times[s.meal] ?? ''),
          ],
          free: {
            for (final s in byDay[d] ?? const <PlannedSlot>[])
              if (s.kind == SlotKind.free) s.meal,
          },
        ),
    ],
    planned: {
      for (final MapEntry(key: day, value: slots) in byDay.entries)
        if (slots.any((s) => s.kind != SlotKind.empty))
          day: {
            for (final s in slots)
              if (s.kind == SlotKind.free)
                s.meal: ''
              else if (s.recipeId case final id? when s.kind != SlotKind.empty)
                s.meal: id,
          },
    },
  );
}

/// Each eater's share of the pot in quarters of a serving (1,5 portions →
/// 6), at least a quarter: what the shopping list buys for (0013 Q1).
List<int> potQuarters(Iterable<Member> members) => [for (final m in members) (m.portions * 4).round().clamp(1, 40)];

/// The cookings to shop for now: the main meals of the plan's fixed days,
/// each for the whole pot. Ids missing from [library] add nothing.
List<PlannedCooking> fixedDayCookings(List<PlanDay> days, RecipeLibrary library, List<int> quarters) => [
  for (final day in days.take(fixedDays))
    for (final meal in day.meals)
      if (library.recipes[meal.dishId] case final recipe?) PlannedCooking(recipe: recipe, portionQuarters: quarters),
];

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

import '../food/allergens.dart';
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
import '../models/shopping.dart';
import '../prices/price_pack.dart';
import '../scaling.dart';
import '../profile/profile.dart';
import 'catalog.dart';
import 'computed_tags.dart';
import 'diet_rules.dart';
import 'eaters.dart';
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

MealSlot? _slotOf(MealType meal) => switch (meal) {
  MealType.dinner => MealSlot.dinner,
  MealType.lunch => MealSlot.lunch,
  MealType.breakfast => MealSlot.breakfast,
  MealType.snack => MealSlot.snack,
  MealType.side => null,
};

RecipeFast _fastOf(FastType fast) => switch (fast) {
  FastType.strict => RecipeFast.strict,
  FastType.oil => RecipeFast.oil,
  FastType.fish => RecipeFast.fish,
  FastType.none => RecipeFast.none,
};

/// What an optional ingredient line says after its name: it is left out of
/// the numbers per serving and of the shopping list, so the line says so
/// ("brown bread, to serve, optional: not in the numbers or the list").
const optionalNoteEn = ', optional: not in the numbers or the list';
const optionalNoteRo = '(opțional: nu e în calcule și nici pe listă)';

/// What a discarded line (`discarded`: drained soaking salt) says after its
/// name: it is bought and used, but thrown away, so it is not counted as
/// eaten.
const discardedNoteEn = ', thrown away: not counted as eaten';
const discardedNoteRo = '(se aruncă: nu e socotită ca mâncată)';

/// [name] without an "(optional)" a source already wrote into it.
String _withoutOptional(String name) =>
    name.replaceAll(RegExp(r'\s*\((optional|opțional)\)\s*$', caseSensitive: false), '');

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
  final _contents = <String, Set<FastContent>>{};
  final _dishes = <String, Dish>{};
  final _planner = <String, PlannerRecipe>{};
  final _tags = <String, RecipeTags>{};

  /// The computed tags of one serving of [id] as written: potassium and
  /// vitamin K1 bands, the tyramine flag (`computed_tags.dart`). With
  /// [overrides] (one person's own values, 0006 point 1) the bands use them.
  RecipeTags tags(String id, {Map<int, Map<String, double>> overrides = const {}}) {
    final own = ownValuesFor(id, overrides);
    if (own.isNotEmpty) return recipeTags(_recipe(id), perServing(id, overrides: own), taxonomy: taxonomy);
    return _tags[id] ??= recipeTags(_recipe(id), perServing(id), taxonomy: taxonomy);
  }

  /// The part of [overrides] (food code -> nutrient id -> the person's value
  /// per 100 g) that [id] uses: foods of its lines, nutrients the table has.
  /// A stored value for a nutrient the table no longer has is left out, never
  /// an error.
  Map<int, Map<String, double>> ownValuesFor(String id, Map<int, Map<String, double>> overrides) {
    if (overrides.isEmpty) return const {};
    final known = {for (final n in foods.nutrients) n.id};
    final own = <int, Map<String, double>>{};
    for (final ing in _recipe(id).ingredients) {
      final values = overrides[ing.food];
      if (values == null) continue;
      final kept = {
        for (final MapEntry(:key, :value) in values.entries)
          if (known.contains(key) && value.isFinite && value >= 0) key: value,
      };
      if (kept.isNotEmpty) own[ing.food] = kept;
    }
    return own;
  }

  /// The cost of one serving of [id] from [prices] (at [store], or the
  /// median of the chains); null when no price pack is loaded.
  ServingCost? costPerServing(String id, PricePack? prices, {Store? store}) =>
      computeCostPerServing(_recipe(id), shop, prices, store: store);

  /// Nutrients of one serving as written (optional lines left out); with
  /// [overrides] (one person's own values) those win for that person.
  Map<String, ServingNutrient> perServing(String id, {Map<int, Map<String, double>> overrides = const {}}) {
    final own = ownValuesFor(id, overrides);
    if (own.isNotEmpty) return nutrientsPerServing(_recipe(id), foods, overrides: own);
    return _perServing[id] ??= nutrientsPerServing(_recipe(id), foods);
  }

  CatalogRecipe _recipe(String id) => recipes[id] ?? (throw ArgumentError.value(id, 'id', 'No such recipe'));

  /// Where the energy and protein numbers of [id] come from: the food tables
  /// whose values were summed, by name. Null when there is no range to show.
  String? nutrientSource(String id, {Map<int, Map<String, double>> overrides = const {}}) {
    final per = perServing(id, overrides: overrides);
    if (servingRanges(per) == null) return null;
    final sources = {...per['energy_kcal']!.sources, ...per['protein_g']!.sources};
    final names = [
      if (sources.contains('ciqual')) 'CIQUAL 2025',
      if (sources.any((s) => s.startsWith('usda:'))) 'USDA FoodData Central',
      if (sources.contains(userSource)) 'your own values',
    ];
    return 'Computed by Nouri from ${names.join(' and ')}';
  }

  /// The dish card for [id]: Romanian name, subtitle in both languages, no picture yet
  /// (an empty id: the app draws a neutral placeholder, never another dish's
  /// picture), and the per-serving ranges with their source.
  Dish dish(String id) => _dishes[id] ??= _dish(id, const {});

  /// [dish] with one person's own values (0006 point 1) in its ranges and
  /// source; the plain [dish] when none of them is used by [id].
  Dish dishFor(String id, Map<int, Map<String, double>> overrides) {
    final own = ownValuesFor(id, overrides);
    return own.isEmpty ? dish(id) : _dish(id, own);
  }

  Dish _dish(String id, Map<int, Map<String, double>> own) {
    final r = _recipe(id);
    final ranges = servingRanges(perServing(id, overrides: own));
    return Dish(
      id: r.id,
      name: r.name.ro,
      subtitle: r.subtitle.en,
      subtitleRo: r.subtitle.ro,
      picture: '',
      minutes: r.minutes,
      level: r.level,
      perPortion: ranges ?? const NutrientRanges(kcal: NumberRange(0, 0), proteinGrams: NumberRange(0, 0)),
      nutrientSource: nutrientSource(id, overrides: own),
      checked: true,
    );
  }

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
            name: i.optional
                ? '${_withoutOptional(i.name.ro)} $optionalNoteRo'
                : i.discarded
                ? '${i.name.ro} $discardedNoteRo'
                : i.name.ro,
            nameEn: i.optional
                ? '${_withoutOptional(i.name.en)}$optionalNoteEn'
                : i.discarded
                ? '${i.name.en}$discardedNoteEn'
                : i.name.en,
            amount: measureAmount(i.measure),
            grams: i.grams,
            food: i.taxon,
          ),
      ],
      steps: [for (final s in r.steps) RecipeStep(romanian ? s.ro : s.en, timerMinutes: s.timerMinutes)],
    );
  }

  /// What the ingredients of [id] hold that an eating pattern or a fast
  /// cares about (optional lines included: the app cannot know they are
  /// left out).
  Set<FastContent> contents(String id) =>
      _contents[id] ??= {for (final i in _recipe(id).ingredients) ...fastContents(i, foods, taxonomy: taxonomy)};

  /// The food-list ids of [id] whose pack label the cook should check for
  /// allergens ([labelCheckFoods]); empty when every allergen is known.
  List<String> labelCheck(String id) => labelCheckFoods(_recipe(id), taxonomy: taxonomy);

  /// The note the recipe screen shows when [labelCheck] is not empty: which
  /// foods, that their allergens vary by brand, and that Nouri therefore
  /// does not plan the dish for anyone who avoids an allergen they may carry
  /// (0003: an unknown is never taken as absent), naming those allergens
  /// (`recipeAllergensMayCarry`, EU 14 only: lactose comes with milk) unless
  /// they may carry any. Null when nothing needs a check. Food names come
  /// from the food list; an id not in it is shown as is.
  String? labelCheckNote(String id, {bool romanian = false}) {
    final ids = labelCheck(id);
    if (ids.isEmpty) return null;
    final names = [
      for (final f in ids)
        taxonomy.contains(f) ? (romanian ? taxonomy[f].nameRo : taxonomy[f].nameEn).toLowerCase() : f,
    ].join(', ');
    final may = recipeAllergensMayCarry(_recipe(id), taxonomy: taxonomy);
    final named = Allergen.values.every(may.contains)
        ? ''
        : [
            for (final a in Allergen.values)
              if (a.isEu14 && may.contains(a)) (romanian ? a.nameRo : a.shortName).toLowerCase(),
          ].join(', ');
    if (romanian) {
      return 'Verifică alergenii pe eticheta de la: $names. Ce conțin diferă de la o marcă la alta, așa că '
          'Nouri nu planifică acest fel pentru cine evită un alergen${named.isEmpty ? '' : ' pe care îl pot conține: $named'}.';
    }
    return 'Check the pack label for allergens: $names. What these carry differs by brand, so Nouri '
        "doesn't plan this dish for anyone who avoids an allergen${named.isEmpty ? '' : ' they may carry: $named'}.";
  }

  /// Whether [id] keeps [rules] on [date]: eating pattern, allergens,
  /// conditions, the fast that date requires and the medicine rule.
  bool keeps(String id, DietRules rules, DateTime date) {
    final r = _recipe(id);
    final planner = plannerRecipe(id);
    final fast = rules.fastFor(date);
    if (fast != null && !planner.fast.fits(fast)) return false;
    if (!rules.fitsFoods(
      contents: contents(id),
      foods: {for (final i in r.ingredients) ?i.taxon},
      recipeAllergens: recipeAllergens(r, foods, taxonomy: taxonomy),
      allergensUnknown: recipeAllergensUnknown(r, taxonomy: taxonomy),
      allergensMayCarry: recipeAllergensMayCarry(r, taxonomy: taxonomy),
    )) {
      return false;
    }
    return rules.medicine?.call(r, date) ?? true;
  }

  /// Whether one serving of [id] is shown to be within [mainMealMaxSalt] g
  /// of salt ([mainMealSaltRefusal]). A floor (a line without a salt value,
  /// a `salt_floor` stand-in, a discarded line) is never taken as the value:
  /// the most the serving can hold ([saltUpperBound]) must be under the
  /// limit, and a floor without an upper bound is refused (0003: an unknown
  /// amount cannot be shown to be under a limit).
  ///
  /// With [overrides] (one person's own values, 0006 point 1) the stricter
  /// of the two decides: the dish must pass on the food tables and on the
  /// person's values, so their value can tighten the limit, never loosen it
  /// (0003).
  bool saltAllows(String id, {Map<int, Map<String, double>> overrides = const {}}) {
    if (mainMealSaltRefusal(_recipe(id), foods) != null) return false;
    final own = ownValuesFor(id, overrides);
    return own.isEmpty || mainMealSaltRefusal(_recipe(id), foods, overrides: own) == null;
  }

  /// Whether [eater] may have one serving of [id] on [date]: their food
  /// preferences, pregnancy-safe dishes in pregnancy and while breastfeeding
  /// ([LibraryEater.foodSafetyRules], 0003 part 5), their [DietRules]
  /// (eating pattern, the fast that date, allergens, conditions, the empty
  /// medicine predicate), no honey under 1 year ([honeySources]: infants are
  /// left out of household planning, this is defence in depth), and the
  /// dish alone, at their share, within each
  /// of their daily limits, its amount known (0003: an unknown amount is
  /// never under a limit). The planner also checks the limits over each
  /// day's planned meals together.
  bool eaterAllows(LibraryEater eater, String id, DateTime date, {Map<int, Map<String, double>> overrides = const {}}) {
    if (eater.allows != null && !eater.allows!(id)) return false;
    if (eater.foodSafetyRules && !pregnancySafe(id)) return false;
    // No honey under 1 year (infant botulism; 0003 part 5, 2026-12-17).
    if (isInfant(eater.age) && honeySources(_recipe(id), foods, taxonomy: taxonomy).isNotEmpty) return false;
    final nutrients = plannerRecipe(id, overrides: overrides).nutrients;
    for (final MapEntry(key: nutrient, value: max) in eater.plannerDailyMax.entries) {
      final value = nutrients[nutrient];
      if (value == null || value > max) return false;
    }
    return keeps(id, eater.rules, date);
  }

  /// Pregnancy-safe: hand-set and checked against the computed hazards
  /// (0003, 0008).
  bool pregnancySafe(String id) {
    final r = _recipe(id);
    return r.pregnancySafe && pregnancyHazards(r, foods).isEmpty;
  }

  /// The recipe as the planner sees it: integers only. Nutrients are
  /// whole kcal and whole grams per serving, and only when every line has a
  /// value (an unknown is never 0). With [prices], its cost per serving
  /// ([costPerServing] at [store], or the chains' median) is the budget
  /// tier's cost (0013 Q14 T5); null when a line has no price, and always
  /// null without a price pack.
  ///
  /// Salt ([saltNutrient]) is the most a serving can hold, in whole mg
  /// rounded up, and absent when it cannot be bounded; caffeine
  /// ([caffeineNutrient]) is 0 for a recipe without a caffeine source
  /// ([caffeineSources]) and absent otherwise (the food table has no
  /// caffeine values). With [overrides] (one person's own values) the salt
  /// is the higher of the tables' bound and theirs, so their values can
  /// tighten a daily limit, never loosen it (0003).
  PlannerRecipe plannerRecipe(
    String id, {
    PricePack? prices,
    Store? store,
    Map<int, Map<String, double>> overrides = const {},
  }) {
    var recipe = _plannerRecipe(id);
    final own = ownValuesFor(id, overrides);
    if (own.isNotEmpty) {
      final table = recipe.nutrients[saltNutrient];
      final theirs = _saltMg(saltUpperBound(_recipe(id), foods, overrides: own));
      final salt = table == null || theirs == null ? null : (theirs > table ? theirs : table);
      recipe = recipe.withNutrients({
        for (final MapEntry(:key, :value) in recipe.nutrients.entries)
          if (key != saltNutrient) key: value,
        saltNutrient: ?salt,
      });
    }
    if (prices == null) return recipe;
    return recipe.withCost(costPerServing(id, prices, store: store)?.bani);
  }

  static int? _saltMg(double? grams) => grams == null ? null : (grams * 1000).ceil();

  PlannerRecipe _plannerRecipe(String id) => _planner[id] ??= () {
    final r = _recipe(id);
    final per = perServing(id);
    int? whole(String nutrient) {
      final n = per[nutrient];
      return n == null || n.amount == null || !n.isComplete ? null : n.amount!.round();
    }

    final energy = whole('energy_kcal');
    final protein = whole('protein_g');
    // A dish below the main-meal minimum is never planned as a main meal.
    // An incomplete energy sum is a floor: the dish is a main meal only when
    // that floor reaches the minimum; with no energy at all, never (an
    // unknown is never taken as enough: independent review of phase 3,
    // finding 19).
    final energyFloor = per['energy_kcal']?.amount;
    bool fitsSlot(MealSlot slot) =>
        (slot != MealSlot.dinner && slot != MealSlot.lunch) || (energyFloor != null && energyFloor >= mainMealMinKcal);
    return PlannerRecipe(
      id: r.id,
      meals: {
        for (final m in r.meals)
          if (_slotOf(m) case final slot? when fitsSlot(slot)) slot,
      },
      minutes: r.minutes,
      nutrients: {
        'energy_kcal': ?energy,
        'protein_g': ?protein,
        saltNutrient: ?_saltMg(saltUpperBound(r, foods)),
        if (caffeineSources(r, foods, taxonomy: taxonomy).isEmpty) caffeineNutrient: 0,
        // Fish or seafood, or contents not known (never taken as no fish).
        fishServingsNutrient: contents(id).any((c) => c == FastContent.fish || c == FastContent.unknown) ? 1 : 0,
      },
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
  const LibraryPlan({
    required this.days,
    required this.planned,
    this.belowDailyFloor = const {},
    this.floorNotModelled = const {},
    this.result,
  });

  final List<PlanDay> days;

  /// Day indices of a whole-day plan that stay under an eater's 0003 daily
  /// floor, or whose energy is not known: never shown as a complete day.
  /// Always empty for a plan of some meals only (the app plans dinner only).
  final Set<int> belowDailyFloor;

  /// Day indices of a whole-day plan with an eater whose floor is not
  /// modelled ([LibraryEater.dailyEnergyFloor] null: a child, an unknown
  /// age) or whose need is above the floor and not modelled
  /// ([LibraryEater.needNotModelled]: pregnant, breastfeeding, BMI under
  /// 18.5, eating answers; a day at the adult floor would be a deficit 0003
  /// part 4.2 does not allow them). Its own reason, never "below": what such
  /// a day may say has no number and no "below" ([floorNotModelledNote]).
  /// Never shown as a complete day either. Always empty for a plan of some
  /// meals only.
  final Set<int> floorNotModelled;

  /// What a [floorNotModelled] day may say: no number, no "below", nobody
  /// named (0003 part 4.2; 0012: no shaming wording).
  static String floorNotModelledNote({bool romanian = false}) => romanian
      ? 'Nouri nu calculează tot ce are nevoie fiecare într-o zi, așa că ziua aceasta nu e socotită completă.'
      : "Nouri doesn't work out everything each person needs in a day, so this day isn't counted as complete.";

  /// What a [belowDailyFloor] day may say: no number, no "below", nobody
  /// named, no advice to eat more or less (0003 part 4.2; 0012: no shaming
  /// wording). The person's own food fills the day.
  static String incompleteDayNote({bool romanian = false}) => romanian
      ? 'Mesele planificate în ziua aceasta nu fac o zi întreagă, așa că Nouri nu o socotește completă.'
      : "This day's planned meals don't make a whole day, so Nouri doesn't count it as complete.";

  /// The planner's own result (objective, iterations, whether it was exact).
  final PlannerResult? result;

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
/// dinner. They are soft: nothing is refused for missing them. Salt is a
/// hard limit instead ([mainMealMaxSalt], see [RecipeLibrary.saltAllows]): as
/// a soft goal on this tier it outweighed variety (the lowest tier), and the
/// planner served the one dish that met every goal three times a week.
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

/// A [planFromLibrary] run that can be paused: the planner's [PlannerRun]
/// and the step that turns its result into a [LibraryPlan]. On the web the
/// app runs it in time slices ([inSlices], 0013 Q14); the plan is the same,
/// bit for bit, as [planFromLibrary]'s.
class LibraryPlanRun {
  LibraryPlanRun._(this.run, this._finish);

  /// The planner run.
  final PlannerRun run;
  final LibraryPlan Function(PlannerResult) _finish;
  LibraryPlan? _plan;

  /// Whether the plan is made.
  bool get done => run.done;

  /// Runs the next slice ([PlannerRun.step]). Returns [done].
  bool step({int evaluations = defaultSliceEvaluations}) => run.step(evaluations: evaluations);

  /// The plan. Throws a [StateError] before [done].
  LibraryPlan get plan => _plan ??= _finish(run.result);

  /// Runs to the end without pausing.
  LibraryPlan complete() {
    while (!run.step(evaluations: maxSafeInteger)) {}
    return plan;
  }

  /// Runs to the end in slices of [sliceEvaluations], awaiting [pause]
  /// between them (by default the next event-loop turn, so the screen can
  /// draw); stops early, returning null, when [cancelled] says so.
  Future<LibraryPlan?> inSlices({
    int sliceEvaluations = defaultSliceEvaluations,
    Future<void> Function()? pause,
    bool Function()? cancelled,
  }) async {
    while (!run.step(evaluations: sliceEvaluations)) {
      await (pause ?? () => Future<void>.delayed(Duration.zero))();
      if (cancelled?.call() ?? false) return null;
    }
    return plan;
  }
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
/// With [prices] (a loaded price pack; [store] the person's chain, or the
/// chains' median), each recipe's cost per serving feeds the budget tier
/// (0013 Q14 T5); without one every cost is unknown and the tier is flat.
///
/// Hard rules: [allows] (the person's food preferences), when [pregnant]
/// pregnancy-safe recipes only, and [rules] (eating pattern, the fast each
/// date requires, avoided allergens, conditions, medicine rule). With
/// [eaters] (everyone at the table, the person first: `householdEaters`,
/// 0013 Q14, 0014) each eater's own rules apply instead, and a dish must
/// pass every one of them; then [allows], [pregnant] and [rules] must be
/// left out. Breastfeeding eaters get the pregnancy-safe rule too (0003
/// part 5). Every eater's 0003 daily upper limits
/// ([LibraryEater.dailyLimits]: salt, and caffeine in pregnancy and while
/// breastfeeding) are checked on the planned meals of each day at that
/// eater's share of the pot; an amount that is not known is never under a
/// limit, so such a dish is refused. A dish
/// below [mainMealMinKcal] is never the main meal. Portions never go below the
/// standard one (`minQuarters` 4), so no plan makes a deficit 0003 does
/// not allow. Same inputs, same plan: the seed is the start date.
///
/// [overrides] (the person's own values, 0006 point 1) only tighten the
/// main-meal salt limit (the stricter of the tables and their values,
/// [RecipeLibrary.saltAllows]); the planner's energy and protein goals stay
/// on the food tables.
LibraryPlan planFromLibrary(
  RecipeLibrary library, {
  required DateTime start,
  required int length,
  Map<int, Map<MealSlot, String>> swaps = const {},
  Map<int, Map<MealSlot, String>> planned = const {},
  bool Function(String id)? allows,
  bool pregnant = false,
  DietRules rules = DietRules.none,
  List<LibraryEater>? eaters,
  List<MealSlot> meals = const [MealSlot.dinner],
  int cookingSessionsPerWeek = defaultCookingSessions,
  Map<MealSlot, String> times = defaultMealTimes,
  List<NutrientGoal> goals = mainMealGoals,
  int? dailyEnergyFloor,
  PlannerTuning tuning = defaultPlannerTuning,
  Map<int, Map<String, double>> overrides = const {},
  PricePack? prices,
  Store? store,
}) => startLibraryPlan(
  library,
  start: start,
  length: length,
  swaps: swaps,
  planned: planned,
  allows: allows,
  pregnant: pregnant,
  rules: rules,
  eaters: eaters,
  meals: meals,
  cookingSessionsPerWeek: cookingSessionsPerWeek,
  times: times,
  goals: goals,
  dailyEnergyFloor: dailyEnergyFloor,
  tuning: tuning,
  overrides: overrides,
  prices: prices,
  store: store,
).complete();

/// Starts [planFromLibrary] as a [LibraryPlanRun] (same inputs, same plan)
/// that the caller runs at once or in slices.
LibraryPlanRun startLibraryPlan(
  RecipeLibrary library, {
  required DateTime start,
  required int length,
  Map<int, Map<MealSlot, String>> swaps = const {},
  Map<int, Map<MealSlot, String>> planned = const {},
  bool Function(String id)? allows,
  bool pregnant = false,
  DietRules rules = DietRules.none,
  List<LibraryEater>? eaters,
  List<MealSlot> meals = const [MealSlot.dinner],
  int cookingSessionsPerWeek = defaultCookingSessions,
  Map<MealSlot, String> times = defaultMealTimes,
  List<NutrientGoal> goals = mainMealGoals,
  int? dailyEnergyFloor,
  PlannerTuning tuning = defaultPlannerTuning,
  Map<int, Map<String, double>> overrides = const {},
  PricePack? prices,
  Store? store,
}) {
  if (length < 1) throw ArgumentError.value(length, 'length', 'A plan has at least 1 day');
  if (eaters != null && (allows != null || pregnant || !identical(rules, DietRules.none))) {
    throw ArgumentError('Pass the person\'s rules either in eaters or as allows, pregnant and rules, not both');
  }
  if (eaters != null && eaters.isEmpty) throw ArgumentError.value(eaters, 'eaters', 'A plan has at least 1 eater');
  final table =
      eaters ??
      [
        LibraryEater(
          id: 'eater',
          rules: rules,
          pregnancy: pregnant ? Pregnancy.pregnant : Pregnancy.none,
          allows: allows,
        ),
      ];
  // What every eater shares: the recipe exists, takes the meal, and keeps
  // the per-meal salt limit (on the tables and the person's own values) at
  // every planned meal, not only the main one (0003: tightened; a second
  // main meal or a breakfast is a meal too, 0013 Q2).
  bool common(String id, MealSlot slot) {
    if (library.recipes[id] == null || !library.plannerRecipe(id).meals.contains(slot)) return false;
    return library.saltAllows(id, overrides: overrides);
  }

  // One eater's own hard rules ([RecipeLibrary.eaterAllows]); the daily
  // limits over a whole day are the planner's.
  bool eaterFits(LibraryEater e, String id, int day) =>
      library.eaterAllows(e, id, addDays(start, day), overrides: overrides);

  // A swap or a kept dish stays only when every eater may have it (its
  // daily limits are checked by the planner on the locked slot).
  bool fits(String id, MealSlot slot, int day) => common(id, slot) && table.every((e) => eaterFits(e, id, day));

  final main = meals.first;
  final locked = <int, Map<MealSlot, String>>{};
  for (var d = 0; d < length; d++) {
    for (final slot in meals) {
      final swap = swaps[d]?[slot];
      final kept = planned[d]?[slot];
      final id = swap != null && fits(swap, slot, d) ? swap : (kept != null && fits(kept, slot, d) ? kept : null);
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
  // A day's intake only when breakfast, lunch and dinner are all planned;
  // the app plans one main meal (and breakfasts when added), so the person's
  // own meals fill the day.
  final wholeDay = meals.toSet().containsAll(const {MealSlot.breakfast, MealSlot.lunch, MealSlot.dinner});
  // Each eater's daily calorie floor (0003 part 4.2), derived in the engine
  // for every eater (independent review of phase 3, finding 18): the
  // eater's own, raised by the caller's [dailyEnergyFloor] for the first.
  final floors = [
    for (final (i, e) in table.indexed)
      switch ((e.dailyEnergyFloor, i == 0 ? dailyEnergyFloor : null)) {
        (final own?, final given?) => own > given ? own : given,
        (final own, final given) => own ?? given,
      },
  ];
  // A whole day with an eater whose floor is not modelled (a child, an
  // unknown age), or whose need is above the floor and not modelled
  // ([LibraryEater.needNotModelled]: pregnant, breastfeeding, BMI under
  // 18.5, eating answers; 0003 part 4.2 "no deficit at all"), is never
  // shown as complete, and never called below a floor: its days get their
  // own reason ([LibraryPlan.floorNotModelled]).
  final floorNotModelled =
      wholeDay && table.indexed.any((x) => floors[x.$1] == null || x.$2.noDeficit || x.$2.foodSafetyRules);
  // The main-meal energy goal, as the band portion steps aim at.
  final energyBand = goals.where((g) => g.id == 'energy_kcal').firstOrNull;
  final run = PlannerRun(
    PlannerInput(
      days: length,
      startWeekday: start.weekday,
      meals: meals,
      cookingSessionsPerWeek: cookingSessionsPerWeek,
      cookingDays: cookingDays,
      wholeDay: wholeDay,
      recipes: [
        for (final id in library.recipes.keys)
          library.plannerRecipe(id, prices: prices, store: store, overrides: overrides),
      ],
      eaters: [
        for (final (i, e) in table.indexed)
          EaterRules(
            id: e.id,
            // Pregnancy-safe dishes in pregnancy and while breastfeeding (0003 part 5).
            pregnant: e.foodSafetyRules,
            allergens: {for (final a in e.rules.allAllergens) a.name},
            fastDays: {for (var d = 0; d < length; d++) d: ?e.rules.fastFor(addDays(start, d))},
            // The 0003 daily upper limits on this eater's own share; a dish
            // whose amount is not known is refused (0003).
            dailyMax: e.plannerDailyMax,
            // Weekly counts (fish in pregnancy and breastfeeding, 0003 part 5),
            // leftovers included.
            weeklyMax: e.weeklyLimits,
            minQuarters: 4,
            // Portion steps reach [Meal.portions], so the recipe, Today and
            // Shop show and buy them: the main meal is raised a quarter at a
            // time (to 6/4) when one serving is under the main-meal energy
            // band ([mainMealGoals]); a dish in the band keeps 4/4. A larger
            // portion never passes the per-serving main-meal salt limit
            // ([mainMealMaxSalt]) nor a daily upper limit (0003).
            maxQuarters: 6,
            mainMealEnergy: energyBand?.min,
            mainMealEnergyMax: energyBand?.max,
            mainMealMax: {saltNutrient: (mainMealMaxSalt * 1000).floor()},
            // Steps the screens and the list show exactly ([eatenQuarters]
            // is then share × step / 4 with no rounding).
            shareQuarters: e.shareQuarters.clamp(1, 40),
            // Each eater's 0003 floor ([LibraryEater.dailyEnergyFloor]); a
            // caller's [dailyEnergyFloor] for the first eater can only raise it.
            dailyEnergyFloor: floors[i],
            extra: (r, day, slot) => common(r.id, slot) && eaterFits(e, r.id, day),
          ),
      ],
      goals: goals,
      locked: locked,
      seed: start.year * 10000 + start.month * 100 + start.day,
      tuning: tuning,
    ),
  );
  return LibraryPlanRun._(run, (result) {
    final byDay = <int, List<PlannedSlot>>{};
    for (final s in result.slots) {
      (byDay[s.day] ??= []).add(s);
    }
    return LibraryPlan(
      result: result,
      belowDailyFloor: {
        for (final s in result.slots)
          if (s.reasons.contains(PlanReason.belowDailyFloor)) s.day,
      },
      floorNotModelled: {
        if (floorNotModelled)
          for (final s in result.slots) s.day,
      },
      days: [
        for (var d = 0; d < length; d++)
          PlanDay(
            date: addDays(start, d),
            fixed: d < fixedDays,
            meals: [
              for (final s in byDay[d] ?? const <PlannedSlot>[])
                if (s.recipeId case final id? when s.kind == SlotKind.cook || s.kind == SlotKind.leftover)
                  Meal(
                    slot: s.meal,
                    dishId: id,
                    time: times[s.meal] ?? '',
                    portions: {
                      for (final MapEntry(:key, :value) in s.portions.entries)
                        if (value != standardQuarters) key: value,
                    },
                  ),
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
  });
}

/// Each eater's share of the pot in quarters of a serving (1,5 portions →
/// 6), at least a quarter: what the shopping list buys for (0013 Q1).
List<int> potQuarters(Iterable<Member> members) => [for (final m in members) (m.portions * 4).round().clamp(1, 40)];

/// The cookings to shop for now: every planned meal of the plan's fixed
/// days (the main meal, and the breakfasts when the person added them; free
/// slots plan nothing), each for the whole pot. Ids missing from [library]
/// add nothing.
List<PlannedCooking> fixedDayCookings(List<PlanDay> days, RecipeLibrary library, List<int> quarters) => [
  for (final day in days.take(fixedDays))
    for (final meal in day.meals)
      if (library.recipes[meal.dishId] case final recipe?) PlannedCooking(recipe: recipe, portionQuarters: quarters),
];

/// What eater [shareQuarters] eats at the planner's portion [step], in
/// quarters of a serving: share × step / 4, rounded up to a whole quarter
/// (a 1,5 share at 5/4 is 7,5 → 8 quarters), so nothing shown or bought is
/// less than the plan's portion.
int eatenQuarters(int shareQuarters, int step) => (shareQuarters * step + 3) ~/ 4;

/// Each eater's quarters of [meal] ([eatenQuarters] of their share and the
/// meal's step for them), in [eaters] order: the pot of that cooking.
List<int> mealPotQuarters(Meal meal, List<LibraryEater> eaters) => [
  for (final e in eaters) eatenQuarters(e.shareQuarters, meal.step(e.id)),
];

/// Whole servings to cook for a pot of [quarters] (one entry per eater):
/// the sum rounded up, kept within [minServings] and [maxServings], as
/// `servingsForPot` does for the household's shares.
int servingsForQuarters(Iterable<int> quarters) =>
    ((quarters.fold(0, (a, b) => a + b) + 3) ~/ 4).clamp(minServings, maxServings);

/// [fixedDayCookings] at the plan's own portions: each meal of the fixed
/// days for [eaters] at the step the planner chose for each of them
/// ([mealPotQuarters]), so the list sums the chosen portions (a main meal
/// raised to 5/4 buys a quarter more).
List<PlannedCooking> fixedDayCookingsFor(List<PlanDay> days, RecipeLibrary library, List<LibraryEater> eaters) => [
  for (final day in days.take(fixedDays))
    for (final meal in day.meals)
      if (library.recipes[meal.dishId] case final recipe?)
        PlannedCooking(recipe: recipe, portionQuarters: mealPotQuarters(meal, eaters)),
];

/// The first planned meal of [dishId] in [days] (the plan from today on),
/// or null: the recipe screen opens a dish by its id and shows the portion
/// the plan chose for it.
Meal? plannedMealOf(List<PlanDay> days, String dishId) {
  for (final day in days) {
    for (final meal in day.meals) {
      if (meal.dishId == dishId) return meal;
    }
  }
  return null;
}

/// The recipes that may fill [slot] on at least one day of a plan from
/// [start] for [length] days: the meal type, the per-meal salt limit and
/// every eater's own hard rules on that day ([RecipeLibrary.eaterAllows]:
/// preferences, pregnancy and breastfeeding, eating pattern, the fast that
/// day, allergens with their label checks, conditions, and the dish alone
/// within each daily upper limit). The same filter [planFromLibrary] puts
/// on each slot, so a recipe outside this set is never planned there. Used
/// to say plainly when too few fit (0013 Q2: never pad a breakfast with a
/// dinner; [SlotSupply]).
Set<String> recipesFittingSlot(
  RecipeLibrary library, {
  required DateTime start,
  required int length,
  required MealSlot slot,
  required List<LibraryEater> eaters,
  Map<int, Map<String, double>> overrides = const {},
}) => {
  for (final id in library.recipes.keys)
    if (library.plannerRecipe(id).meals.contains(slot) &&
        library.saltAllows(id, overrides: overrides) &&
        Iterable<int>.generate(length)
            .any((d) => eaters.every((e) => library.eaterAllows(e, id, addDays(start, d), overrides: overrides))))
      id,
};

/// How well the recipes cover one planned meal of a plan (0013 Q2), so the
/// plan can say so plainly instead of padding the slot with another meal's
/// dishes or leaving it empty without a word.
class SlotSupply {
  const SlotSupply({required this.slot, required this.fitting, required this.days, this.emptyDays = 0});

  /// The meal.
  final MealSlot slot;

  /// Recipes that may fill it on at least one day ([recipesFittingSlot]).
  final int fitting;

  /// Days the plan holds this meal.
  final int days;

  /// Days on which the plan left it empty (nothing fitted that day).
  final int emptyDays;

  /// Nothing fits at all: the meal stays the person's own.
  bool get none => fitting == 0;

  /// Fewer fitting recipes than days: some days repeat (or stay empty).
  bool get few => fitting > 0 && (fitting < days || emptyDays > 0);

  /// Whether the plan should say anything about this meal.
  bool get limited => none || few;

  @override
  bool operator ==(Object other) =>
      other is SlotSupply &&
      other.slot == slot &&
      other.fitting == fitting &&
      other.days == days &&
      other.emptyDays == emptyDays;

  @override
  int get hashCode => Object.hash(slot, fitting, days, emptyDays);

  @override
  String toString() => 'SlotSupply(${slot.name}: $fitting fit, $days days, $emptyDays empty)';
}

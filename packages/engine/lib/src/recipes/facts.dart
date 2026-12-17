/// What the engine computes from a recipe (0008 point 3): nutrients per
/// serving from the food table (0006), allergens from the food list and the
/// ingredient's food, the fast-day type the ingredients allow, the pregnancy
/// hazards, and the consistency check that fails the build when a hand-set
/// tag disagrees with the ingredients.
library;

import '../food/allergens.dart';
import '../food/food_table.dart';
import '../food/taxonomy.dart';
import 'catalog.dart';

/// One nutrient of one serving, summed over the ingredient lines.
class ServingNutrient {
  const ServingNutrient({
    required this.nutrient,
    required this.unit,
    required this.amount,
    required this.missingFrom,
    required this.traceFrom,
    required this.belowLimitFrom,
    required this.sources,
  });

  final String nutrient;
  final String unit;

  /// The sum of the known values for one serving; null when no line has a value.
  final double? amount;

  /// Indexes of ingredient lines whose food has no value: the sum is a floor.
  final List<int> missingFrom;

  /// Lines with traces only (counted as nothing, never as a guess).
  final List<int> traceFrom;

  /// Lines below a detection limit (counted as nothing; their limit is not added).
  final List<int> belowLimitFrom;

  /// The sources of the values summed (`ciqual`, `usda:<fdc_id>`).
  final Set<String> sources;

  /// True when every line gave a number, a trace or a limit.
  bool get isComplete => missingFrom.isEmpty;
}

/// The nutrients a `salt_floor` line leaves as a floor.
const saltNutrients = ['salt_g', 'sodium_mg'];

/// Nutrients for one serving of [recipe], keyed by nutrient id. Optional
/// lines are left out unless [withOptional]. [overrides] holds one person's
/// own values per 100 g (food code -> nutrient id -> value, 0006 point 1):
/// each wins over the table for that person only and is summed with the
/// source [userSource].
Map<String, ServingNutrient> nutrientsPerServing(
  CatalogRecipe recipe,
  FoodTable table, {
  bool withOptional = false,
  Map<int, Map<String, double>> overrides = const {},
}) {
  final sums = <String, double?>{};
  final missing = <String, List<int>>{};
  final trace = <String, List<int>>{};
  final below = <String, List<int>>{};
  final sources = <String, Set<String>>{};
  for (final n in table.nutrients) {
    sums[n.id] = null;
    missing[n.id] = [];
    trace[n.id] = [];
    below[n.id] = [];
    sources[n.id] = {};
  }
  for (final (i, ing) in recipe.ingredients.indexed) {
    if (ing.optional && !withOptional) continue;
    final values = table.nutrientsFor(
      ing.food,
      ing.edibleGrams / recipe.servings,
      overrides: overrides[ing.food] ?? const {},
    );
    // Thrown away after cooking (drained soaking salt): nothing is summed,
    // and every nutrient it has makes the sum a floor (some may stay in).
    if (ing.discarded) {
      for (final v in values.values) {
        if (v.kind != NutrientValueKind.missing && (v.amount ?? 0) > 0) missing[v.nutrient]!.add(i);
      }
      continue;
    }
    // A stand-in without the real food's salt: its value is summed, and the
    // line counts as missing for salt and sodium, so the sum is a floor.
    if (ing.saltFloor) {
      for (final id in saltNutrients) {
        missing[id]?.add(i);
      }
    }
    for (final v in values.values) {
      switch (v.kind) {
        case NutrientValueKind.value:
          sums[v.nutrient] = (sums[v.nutrient] ?? 0) + v.amount!;
          sources[v.nutrient]!.add(v.source!);
        case NutrientValueKind.trace:
          sums[v.nutrient] ??= 0;
          trace[v.nutrient]!.add(i);
        case NutrientValueKind.lessThan:
          sums[v.nutrient] ??= 0;
          below[v.nutrient]!.add(i);
        case NutrientValueKind.missing:
          if (!ing.saltFloor || !saltNutrients.contains(v.nutrient)) missing[v.nutrient]!.add(i);
      }
    }
  }
  return {
    for (final n in table.nutrients)
      n.id: ServingNutrient(
        nutrient: n.id,
        unit: n.unit,
        amount: sums[n.id],
        missingFrom: List.unmodifiable(missing[n.id]!),
        traceFrom: List.unmodifiable(trace[n.id]!),
        belowLimitFrom: List.unmodifiable(below[n.id]!),
        sources: Set.unmodifiable(sources[n.id]!),
      ),
  };
}

/// What an ingredient brings that matters on a fast day.
enum FastContent { meat, fish, dairy, egg, oil, unknown }

/// CIQUAL groups whose foods carry no allergen and need no food-list id:
/// water and other plain drinks, salt, spices, herbs, sugars and honey.
const _plainGroups = {'0601', '1004', '1005', '1006', '0701'};

/// Words in a CIQUAL English name that mean an EU allergen the food list
/// would have to declare (a spice mix with celery or mustard).
final _allergenWords = RegExp(
  r'\b(celery|mustard|sesame|nuts?|wheat|milk|eggs?|soy|soya|lupin)\b',
  caseSensitive: false,
);

/// The fast-relevant contents of one ingredient line, from the food list
/// (top group, allergens, what the food is made of) and the CIQUAL group of
/// its food. Composite foods without a food-list id are [FastContent.unknown].
Set<FastContent> fastContents(CatalogIngredient ing, FoodTable table, {FoodTaxonomy? taxonomy}) {
  final tax = taxonomy ?? FoodTaxonomy.standard;
  final out = <FastContent>{};
  final food = table.food(ing.food);
  if (food == null) return {FastContent.unknown};
  final group = food.groupCode;
  final sub = food.subgroupCode;
  final subsub = food.subsubgroupCode;
  if (group == '04') {
    if (const {'0405', '0406', '0407', '0408', '0409'}.contains(sub)) {
      out.add(FastContent.fish);
    } else if (sub == '0410') {
      out.add(FastContent.egg);
    } else if (subsub != '040309') {
      out.add(FastContent.meat);
    }
  } else if (group == '05') {
    if (!const {'050205', '050306'}.contains(subsub)) out.add(FastContent.dairy);
  } else if (group == '08') {
    out.add(FastContent.dairy);
  } else if (group == '09') {
    switch (sub) {
      case '0901':
        out.add(FastContent.dairy);
      case '0902' || '0903':
        out.add(FastContent.oil);
      case '0904':
        out.add(FastContent.fish);
      default:
        out.add(FastContent.meat); // lard, goose fat and other animal fats
    }
  } else if (sub == '060204') {
    out.add(FastContent.dairy);
  } else if (group == '01' || group == '11' || (group == '07' && !const {'0701', '0704'}.contains(sub))) {
    // A composite food: what is in it is known only through the food list.
    if (ing.taxon == null) out.add(FastContent.unknown);
  } else if (group == '10' && (sub == '1001' || sub == '1003') && ing.taxon == null) {
    out.add(FastContent.unknown);
  }
  final taxon = ing.taxon;
  if (taxon != null && tax.contains(taxon)) out.addAll(_taxonContents(taxon, tax, {}));
  return out;
}

Set<FastContent> _taxonContents(String id, FoodTaxonomy tax, Set<String> seen) {
  if (!seen.add(id)) return const {};
  final out = <FastContent>{};
  final top = tax.topGroup(id).id;
  if (top == 'meat') out.add(FastContent.meat);
  if (top == 'fish-seafood') out.add(FastContent.fish);
  final allergens = tax.allergensOf(id);
  if (allergens.contains(Allergen.eggs)) out.add(FastContent.egg);
  if (allergens.contains(Allergen.milk)) out.add(FastContent.dairy);
  if (allergens.any((a) => const {Allergen.fish, Allergen.crustaceans, Allergen.molluscs}.contains(a))) {
    out.add(FastContent.fish);
  }
  if (const {'sunflower-oil', 'olive-oil', 'rapeseed-oil', 'coconut-oil', 'margarine'}.contains(id)) {
    out.add(FastContent.oil);
  }
  if (id == 'lard') out.add(FastContent.meat);
  for (final part in tax[id].contains) {
    out.addAll(_taxonContents(part, tax, seen));
  }
  return out;
}

/// The strictest fast-day type the ingredients allow (optional lines
/// included: the app cannot know they are left out).
FastType fastFit(CatalogRecipe recipe, FoodTable table, {FoodTaxonomy? taxonomy}) {
  final all = {for (final ing in recipe.ingredients) ...fastContents(ing, table, taxonomy: taxonomy)};
  if (all.contains(FastContent.meat) ||
      all.contains(FastContent.dairy) ||
      all.contains(FastContent.egg) ||
      all.contains(FastContent.unknown)) {
    return FastType.none;
  }
  if (all.contains(FastContent.fish)) return FastType.fish;
  if (all.contains(FastContent.oil)) return FastType.oil;
  return FastType.strict;
}

/// The allergens of [recipe], from each line's food-list id and its CIQUAL
/// food (eggs, milk, fish and seafood groups). Optional lines are included.
Set<Allergen> recipeAllergens(CatalogRecipe recipe, FoodTable table, {FoodTaxonomy? taxonomy}) {
  final tax = taxonomy ?? FoodTaxonomy.standard;
  final out = <Allergen>{};
  for (final ing in recipe.ingredients) {
    final taxon = ing.taxon;
    if (taxon != null && tax.contains(taxon)) out.addAll(tax.allergensOf(taxon));
    final food = table.food(ing.food);
    if (food == null) continue;
    if (food.subgroupCode == '0410') out.add(Allergen.eggs);
    if (food.groupCode == '05' && !const {'050205', '050306'}.contains(food.subsubgroupCode)) {
      out.add(Allergen.milk);
      if (taxon == null || !tax.contains(taxon)) out.add(Allergen.lactose);
    }
    if (food.subgroupCode == '0901') out.add(Allergen.milk);
    if (const {'0405', '0406', '0409'}.contains(food.subgroupCode) && (taxon == null || !_isShellfish(taxon, tax))) {
      out.add(Allergen.fish);
    }
    if (const {'0407', '0408'}.contains(food.subgroupCode) && (taxon == null || !tax.contains(taxon))) {
      out.addAll(const {Allergen.crustaceans, Allergen.molluscs});
    }
  }
  return out;
}

bool _isShellfish(String taxon, FoodTaxonomy tax) =>
    tax.contains(taxon) && tax.allergensOf(taxon).any((a) => a == Allergen.crustaceans || a == Allergen.molluscs);

/// A reason a recipe is not safe in pregnancy (0008: raw egg,
/// unpasteurised cheese, liver; 0003 food-safety hard rules: no alcohol, no
/// raw or undercooked meat or fish).
enum PregnancyHazard { liver, unpasteurisedCheese, coldSmokedFish, rawEgg, alcohol, undercookedMeatOrFish }

/// Food-list ids that carry a pregnancy hazard whatever the method.
const _hazardTaxa = {
  'liver': PregnancyHazard.liver,
  'chicken-liver': PregnancyHazard.liver,
  'pate': PregnancyHazard.liver,
  'drob': PregnancyHazard.liver,
  'burduf': PregnancyHazard.unpasteurisedCheese,
  'smoked-salmon': PregnancyHazard.coldSmokedFish,
};

final _liverWords = RegExp(r'\bliver\b|\bfoie\b|pâté|\bpate\b', caseSensitive: false);
final _rawMilkWords = RegExp(r'raw milk|lait cru', caseSensitive: false);

/// Food-list ids of alcoholic drinks (0003: no alcohol in pregnancy). Foods
/// with alcohol in the food table are caught by their value as well.
const _alcoholTaxa = {'beer', 'wine', 'spirits', 'liqueur', 'cooking-wine'};

/// Grams of alcohol per 100 g from which a food counts as an alcoholic drink.
const _alcoholPer100g = 0.5;

final _undercookedWords = RegExp(
  r'\b(rare|medium[- ]rare|pink in the middle|tartare|carpaccio|sushi|sashimi|ceviche|crudo|raw (fish|meat|beef|salmon|tuna))\b|în sânge|tartar|carpaccio|pește crud|carne crudă',
  caseSensitive: false,
);
final _rawEggWords = RegExp(
  r'raw egg|uncooked egg|runny yolk|soft[- ]boiled|ou crud|ouă crude|gălbenuș crud|gălbenușuri crude',
  caseSensitive: false,
);

/// The hazards found in [recipe]: from the food list, the CIQUAL names of
/// the foods (liver, raw milk), the alcohol value of the foods (wine, beer)
/// and the step texts (raw or runny egg, rare or raw meat or fish). A raw
/// egg inside a cooked dish cannot be seen in the data, so the step words
/// are the only computed guard for it; the reviewer checks the rest.
Set<PregnancyHazard> pregnancyHazards(CatalogRecipe recipe, FoodTable table) {
  final out = <PregnancyHazard>{};
  var hasEgg = false;
  for (final ing in recipe.ingredients) {
    final hazard = _hazardTaxa[ing.taxon];
    if (hazard != null) out.add(hazard);
    final food = table.food(ing.food);
    if (food == null) continue;
    final name = '${food.nameEn ?? ''} ${food.nameFr}';
    if (const {'040108', '040208', '040305'}.contains(food.subsubgroupCode) && _liverWords.hasMatch(name)) {
      out.add(PregnancyHazard.liver);
    }
    if (food.groupCode == '05' && _rawMilkWords.hasMatch(name)) out.add(PregnancyHazard.unpasteurisedCheese);
    if (food.subgroupCode == '0410' || ing.taxon == 'chicken-egg') hasEgg = true;
    if (_alcoholTaxa.contains(ing.taxon)) out.add(PregnancyHazard.alcohol);
    final alcohol = table.nutrientsFor(ing.food, 100)['alcohol_g'];
    if (alcohol != null && alcohol.kind == NutrientValueKind.value && alcohol.amount! >= _alcoholPer100g) {
      out.add(PregnancyHazard.alcohol);
    }
  }
  if (recipe.steps.any((s) => _undercookedWords.hasMatch(s.en) || _undercookedWords.hasMatch(s.ro))) {
    out.add(PregnancyHazard.undercookedMeatOrFish);
  }
  if (hasEgg && recipe.steps.any((s) => _rawEggWords.hasMatch(s.en) || _rawEggWords.hasMatch(s.ro))) {
    out.add(PregnancyHazard.rawEgg);
  }
  return out;
}

/// Water: the only line that may have no shopping class.
bool isWaterFood(Food food) => food.subgroupCode == '0601' && (food.nameEn ?? '').toLowerCase().startsWith('water');

/// Grams per millilitre a liquid or soft food may plausibly have, for
/// checking a line's grams against its measure in ml or l.
const _minDensity = 0.3;
const _maxDensity = 1.6;

/// Plausible grams for one counted household unit, from the lightest food
/// to the heaviest ever measured that way (a pinch of chilli to a pinch of
/// salt, a bay leaf to a cabbage leaf, one peppercorn to one cabbage). A
/// line outside its range is a typing or conversion error (1 kg of salt
/// written as 1 tsp). Grade C: kitchen conversion values.
const _gramsPerUnit = {
  'pinch': (0.05, 1.5),
  'tsp': (0.1, 12.0),
  'tbsp': (1.0, 30.0),
  'cup': (5.0, 350.0),
  'clove': (2.0, 15.0),
  'leaf': (0.05, 30.0),
  'sprig': (0.1, 10.0),
  'bunch': (5.0, 300.0),
  'slice': (3.0, 100.0),
  'can': (100.0, 900.0),
  'piece': (0.03, 3000.0),
};

/// Salt per serving above which a recipe is taken as a typing or scaling
/// error (1 kg of salt): about twice the WHO daily limit of 5 g. Grade C.
const maxSaltPerServing = 10.0;

/// Energy per serving above which a recipe is taken as a typing or scaling
/// error (servings wrong by a factor). Grade C.
const maxEnergyPerServing = 2500;

/// The least energy one serving needs to be planned as a main meal (dinner
/// or lunch, 0013 Q2): 250 kcal, about an eighth of a 2,000 kcal day. A
/// grade C design choice: below it a dish is a side or a starter (a
/// vegetable stir-fry, a clear soup), and planning it alone as the day's
/// main meal would leave the person short (0003 never plans a deficit it
/// does not allow). The public build refuses a dinner- or lunch-tagged
/// recipe below it; a private recipe below it is kept but not planned as a
/// main meal.
const mainMealMinKcal = 250;

/// The most salt one main-meal serving may have: 3 g, three fifths of the
/// WHO adult limit of 5 g a day (research/areas/07: Romanian salt intake is
/// high, and hypertension makes salt rules matter more). A grade C design
/// choice. The public build refuses a recipe above it ([launchSetErrors];
/// [maxSaltPerServing] only catches typing errors), and the planner never
/// plans a main meal above it (`RecipeLibrary.saltAllows`). Launch recipes
/// whose source salted more were lowered toward 2 g a serving, each change
/// recorded in the recipe's `source.changes`.
const mainMealMaxSalt = 3.0;

/// What the public launch set asks of a recipe beyond consistency (0013 Q2
/// and Q7, phase 3 done criterion 2): a dinner or lunch serving has at
/// least [mainMealMinKcal] (else it is tagged `side`), and no serving has more
/// than [mainMealMaxSalt] g of salt. Empty when it passes. Private
/// packs are not held to it (the planner still never plans a light dish as
/// a main meal, and aims salt low).
List<String> launchSetErrors(CatalogRecipe recipe, FoodTable table) {
  final errors = <String>[];
  final per = nutrientsPerServing(recipe, table);
  final energy = per['energy_kcal']?.amount;
  final main = recipe.meals.where((m) => m == MealType.dinner || m == MealType.lunch).toList();
  if (main.isNotEmpty && energy != null && energy < mainMealMinKcal) {
    errors.add(
      'meals: ${main.map((m) => m.name).join(', ')} needs at least $mainMealMinKcal kcal a serving, '
      'this has ${energy.round()} (tag it side)',
    );
  }
  final salt = per['salt_g']?.amount;
  if (salt != null && salt > mainMealMaxSalt) {
    errors.add('salt: ${salt.toStringAsFixed(2)} g a serving is above $mainMealMaxSalt g');
  } else if (main.isNotEmpty) {
    final reason = mainMealSaltRefusal(recipe, table);
    if (reason != null) errors.add('meals: ${main.map((m) => m.name).join(', ')}: $reason (tag it side)');
  }
  return errors;
}

/// The most salt one serving of [recipe] can hold, in g, or null when it
/// cannot be bounded (0003: an unknown amount is never shown to be under a
/// limit). When every line gives a salt value this is the salt per serving.
/// Otherwise each line that leaves salt a floor adds the most it can bring:
/// a discarded line (drained soaking salt) all of its salt, as if none were
/// drained; a line whose food has no salt value but a sodium value, that
/// sodium as salt (salt = sodium × 2.5, Regulation (EU) 1169/2011 Annex I;
/// baking powder's sodium is counted in full). A `salt_floor` stand-in
/// (sauerkraut brine, a smoked cure) has no reviewed upper bound, so it gives
/// null, as does a line with neither value. [overrides] are one person's own
/// values per 100 g (0006 point 1).
double? saltUpperBound(CatalogRecipe recipe, FoodTable table, {Map<int, Map<String, double>> overrides = const {}}) {
  final salt = nutrientsPerServing(recipe, table, overrides: overrides)['salt_g'];
  if (salt == null) return null;
  var bound = salt.amount ?? 0;
  for (final i in salt.missingFrom) {
    final ing = recipe.ingredients[i];
    if (ing.saltFloor) return null;
    final values = table.nutrientsFor(
      ing.food,
      ing.edibleGrams / recipe.servings,
      overrides: overrides[ing.food] ?? const {},
    );
    final lineSalt = values['salt_g'];
    final sodium = values['sodium_mg'];
    if (lineSalt != null && lineSalt.kind == NutrientValueKind.value) {
      // Only a discarded line reaches here with a salt value: count it all.
      bound += lineSalt.amount!;
    } else if (sodium != null && sodium.kind == NutrientValueKind.value) {
      bound += sodium.amount! * 2.5 / 1000;
    } else {
      return null;
    }
  }
  return bound;
}

/// Why one serving of [recipe] cannot be planned as a main meal for its salt,
/// or null when it can: its salt is above [mainMealMaxSalt], or only a floor
/// is known and the most it can hold ([saltUpperBound]) is above the limit or
/// not known. A floor below the limit is never taken as the value: a
/// stand-in can undercount by grams (sour cabbage leaves in brine).
String? mainMealSaltRefusal(
  CatalogRecipe recipe,
  FoodTable table, {
  Map<int, Map<String, double>> overrides = const {},
}) {
  final salt = nutrientsPerServing(recipe, table, overrides: overrides)['salt_g'];
  final amount = salt?.amount;
  if (salt != null && salt.isComplete) {
    if (amount != null && amount > mainMealMaxSalt) {
      return '${amount.toStringAsFixed(1)} g salt a serving, above $mainMealMaxSalt g';
    }
    return null;
  }
  final bound = saltUpperBound(recipe, table, overrides: overrides);
  final floor = amount == null ? '' : 'at least ${amount.toStringAsFixed(1)} g, ';
  if (bound == null) {
    return 'salt a serving not known (${floor}no upper bound), so not shown under $mainMealMaxSalt g';
  }
  if (bound > mainMealMaxSalt) {
    return 'up to ${bound.toStringAsFixed(1)} g salt a serving (${floor}not shown under $mainMealMaxSalt g)';
  }
  return null;
}

/// Every consistency error of [recipe] against the food table, the food
/// list and the shopping classes (0008 point 3: a recipe tagged "strict
/// fast" with dairy fails the build). Empty when it is consistent.
List<String> checkRecipe(
  CatalogRecipe recipe,
  FoodTable table, {
  required Set<String> shopClasses,
  FoodTaxonomy? taxonomy,
}) {
  final tax = taxonomy ?? FoodTaxonomy.standard;
  final errors = <String>[];
  for (final (i, ing) in recipe.ingredients.indexed) {
    final where = 'ingredients[$i] (${ing.name.en})';
    final food = table.food(ing.food);
    if (food == null) {
      errors.add('$where: ciqual:${ing.food} is not in the food table');
      continue;
    }
    final taxon = ing.taxon;
    if (taxon != null && !tax.contains(taxon)) errors.add('$where: taxon "$taxon" is not in the food list');
    if (taxon == null) {
      final plain = _plainGroups.contains(food.subgroupCode);
      if (!plain) errors.add('$where: ciqual:${ing.food} needs a food-list id (taxon) for its allergens');
      if (_allergenWords.hasMatch(food.nameEn ?? '')) {
        errors.add('$where: "${food.nameEn}" may carry an allergen; give it a food-list id');
      }
    }
    final shop = ing.shop;
    if (shop == null) {
      if (!isWaterFood(food)) errors.add('$where: only water may have no shopping class');
    } else if (!shopClasses.contains(shop)) {
      errors.add('$where: shopping class "$shop" does not exist');
    }
    final m = ing.measure;
    switch (m.unit) {
      case 'g':
        if ((m.value - ing.grams).abs() > 0.5) errors.add('$where: ${m.value} g measured but g is ${ing.grams}');
      case 'kg':
        if ((m.value * 1000 - ing.grams).abs() > 0.5) {
          errors.add('$where: ${m.value} kg measured but g is ${ing.grams}');
        }
      case 'ml' || 'l':
        final ml = m.unit == 'l' ? m.value * 1000 : m.value;
        if (ing.grams < ml * _minDensity || ing.grams > ml * _maxDensity) {
          errors.add('$where: ${m.value} ${m.unit} cannot weigh ${ing.grams} g');
        }
      default:
        final range = _gramsPerUnit[m.unit];
        final each = ing.grams / m.value;
        if (range != null && (each < range.$1 || each > range.$2)) {
          errors.add('$where: ${m.value} ${m.unit} cannot weigh ${ing.grams} g (${range.$1}-${range.$2} g each)');
        }
    }
  }
  if (errors.isNotEmpty) return errors;

  final perServing = nutrientsPerServing(recipe, table, withOptional: true);
  final salt = perServing['salt_g']?.amount;
  if (salt != null && salt > maxSaltPerServing) {
    errors.add('salt: ${salt.toStringAsFixed(1)} g per serving is not plausible (above $maxSaltPerServing g)');
  }
  final energy = perServing['energy_kcal']?.amount;
  if (energy != null && energy > maxEnergyPerServing) {
    errors.add('energy: ${energy.round()} kcal per serving is not plausible (above $maxEnergyPerServing kcal)');
  }

  final fit = fastFit(recipe, table, taxonomy: tax);
  if (recipe.fast != fit) {
    final why = <String>[];
    for (final ing in recipe.ingredients) {
      final c = fastContents(ing, table, taxonomy: tax);
      if (c.isNotEmpty) why.add('${ing.name.en}: ${c.map((x) => x.name).join('+')}');
    }
    errors.add('fast: set to "${recipe.fast.name}" but the ingredients allow "${fit.name}" (${why.join(', ')})');
  }
  final hazards = pregnancyHazards(recipe, table);
  if (recipe.pregnancySafe && hazards.isNotEmpty) {
    errors.add('pregnancy_safe: true but the recipe has ${hazards.map((h) => h.name).join(', ')}');
  }
  // Steps can run side by side ("meanwhile"), so only the longest single timer must fit the total time.
  final longest = recipe.steps.fold<int>(0, (m, s) => s.timerMinutes > m ? s.timerMinutes : m);
  if (longest > recipe.minutes) errors.add('minutes: ${recipe.minutes} but one step alone takes $longest');
  if (recipe.source.isShareAlike && !recipe.source.credit.contains('CC BY-SA')) {
    errors.add('source.credit: a share-alike credit line must name the licence (CC BY-SA)');
  }
  final ids = <String>{};
  for (final ing in recipe.ingredients) {
    if (!ids.add('${ing.food}|${ing.name.en}')) errors.add('ingredients: "${ing.name.en}" is listed twice');
  }
  return errors;
}

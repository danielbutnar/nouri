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

/// What an ingredient brings that matters on a fast day. [alcohol] (wine,
/// beer, spirits): strict fast days remove wine as they remove oil
/// (research/areas/07 [24]–[27]: "on strict days fish, oil and wine"), so a
/// dish with it is at most an oil-day dish (independent review of phase 3,
/// finding 8).
enum FastContent { meat, fish, dairy, egg, oil, alcohol, unknown }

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
  if (isAlcoholLine(ing, table)) out.add(FastContent.alcohol);
  return out;
}

/// Whether [ing] is an alcoholic drink: its food-list id is one, or its food
/// has at least [_alcoholPer100g] g of alcohol per 100 g in the food table.
bool isAlcoholLine(CatalogIngredient ing, FoodTable table) {
  if (_alcoholTaxa.contains(ing.taxon)) return true;
  final alcohol = table.nutrientsFor(ing.food, 100)['alcohol_g'];
  return alcohol != null && alcohol.kind == NutrientValueKind.value && alcohol.amount! >= _alcoholPer100g;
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
  if (all.contains(FastContent.oil) || all.contains(FastContent.alcohol)) return FastType.oil;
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

/// Whether [recipe]'s allergens are not all known: a line's food-list id is
/// a label-check food whose allergens vary by product
/// ([FoodTaxonomy.allergensVary]: a stock cube, a sausage, bread), or is not
/// in the food list. [recipeAllergens] then lists only what is always
/// carried, and [recipeAllergensMayCarry] what the products may add: the
/// dish is refused for anyone who avoids one of those (0003: an unknown is
/// never taken as absent). Optional lines are included.
bool recipeAllergensUnknown(CatalogRecipe recipe, {FoodTaxonomy? taxonomy}) {
  final tax = taxonomy ?? FoodTaxonomy.standard;
  return recipe.ingredients.any((ing) {
    final taxon = ing.taxon;
    return taxon != null && (!tax.contains(taxon) || tax.allergensVary(taxon));
  });
}

/// The allergens [recipe] may carry beyond [recipeAllergens] because a
/// line's product varies: the union of [FoodTaxonomy.mayCarry] over its
/// label-check foods, and every allergen for a food-list id not in the list
/// (an unknown is never taken as absent, 0003). Empty exactly when
/// [recipeAllergensUnknown] is false. Optional lines are included. A dish is
/// refused only for avoiders of these (independent review of phase 3,
/// 2026-12-17: refusing it for every avoider left a peanut avoider one dish).
Set<Allergen> recipeAllergensMayCarry(CatalogRecipe recipe, {FoodTaxonomy? taxonomy}) {
  final tax = taxonomy ?? FoodTaxonomy.standard;
  final out = <Allergen>{};
  for (final ing in recipe.ingredients) {
    final taxon = ing.taxon;
    if (taxon == null) continue;
    out.addAll(tax.contains(taxon) ? tax.mayCarry(taxon) : Allergen.values);
  }
  return out;
}

/// The food-list ids of [recipe] whose allergens Nouri cannot know, in
/// recipe order without repeats: label-check foods
/// ([FoodTaxonomy.allergensVary]: a stock cube, a sausage, bread) and ids
/// not in the food list. Whoever cooks the dish is told to check the pack
/// label of each (independent review of phase 3, finding 9): what such a
/// food carries depends on the brand. Optional lines are included. Empty
/// exactly when [recipeAllergensUnknown] is false.
List<String> labelCheckFoods(CatalogRecipe recipe, {FoodTaxonomy? taxonomy}) {
  final tax = taxonomy ?? FoodTaxonomy.standard;
  final out = <String>[];
  for (final ing in recipe.ingredients) {
    final taxon = ing.taxon;
    if (taxon == null || out.contains(taxon)) continue;
    if (!tax.contains(taxon) || tax.allergensVary(taxon)) out.add(taxon);
  }
  return out;
}

bool _isShellfish(String taxon, FoodTaxonomy tax) =>
    tax.contains(taxon) && tax.allergensOf(taxon).any((a) => a == Allergen.crustaceans || a == Allergen.molluscs);

/// A reason a recipe is not safe in pregnancy or while breastfeeding (0008:
/// raw egg, unpasteurised cheese, liver; 0003 part 5 food-safety hard rules,
/// which hold for "pregnancy and breastfeeding": no alcohol, no raw or
/// undercooked meat or fish, fish limited to low-mercury kinds).
///
/// [fishNotKnownLowMercury]: 0003 part 5 limits fish to low-mercury kinds.
/// The list is sourced in research/verification/v6-low-mercury-fish.md
/// (2026-12-17): a fish is low only when it is on the FDA/EPA 2017 "Best
/// choices" (as reproduced in Taylor et al., Public Health Nutr 2018,
/// PMC6033312) or the EU 0.3 mg/kg maximum-level group (0.5 for
/// crustaceans; EFSA Journal 2026;24(2):e9865, PMC12895293, Appendix A),
/// and on no EU, EFSA or FDA limit or avoid list. A fish or seafood line is
/// this hazard unless its food-list id is in [lowMercuryFishTaxa] and, when
/// its CIQUAL food is a fish or seafood food, that food is in
/// [lowMercuryFishFoods] too (both must hold: a tuna food under a salmon id
/// stays refused). Everything else (tuna, cod, hake, herring, pike, carp,
/// generic and mixed-species ids, fish with no food-list id) stays refused,
/// failing closed (independent review of phase 3, finding 7). How much: the
/// FDA/EPA advise 2–3 servings a week from "Best choices" in pregnancy and
/// breastfeeding, EFSA 1–2 up to 3–4; the planner caps planned fish and
/// seafood at 3 servings in any 7 days running, leftovers included
/// (`pregnancyFishMaxPerWeek`, 2026-12-17).
///
/// [coldSmokedFish]: the listeria rule of 0003 part 5 ("cold smoked fish"),
/// by food-list id (smoked salmon; smoked mackerel, whose smoking method the
/// id does not say, is taken as cold-smoked) and by a fish or seafood CIQUAL
/// food named smoked. A raw-cured fish food (carpaccio, marinated, tartare)
/// is [undercookedMeatOrFish] whatever the steps say.
enum PregnancyHazard {
  liver,
  unpasteurisedCheese,
  coldSmokedFish,
  rawEgg,
  alcohol,
  undercookedMeatOrFish,
  fishNotKnownLowMercury,
}

/// Food-list ids of fish and seafood shown by a sourced list to be low in
/// mercury, for [PregnancyHazard.fishNotKnownLowMercury]. Each is LOW in
/// research/verification/v6-low-mercury-fish.md (read 2026-12-17): (A) is
/// the FDA/EPA 2017 "Best choices" list as reproduced in Taylor et al. 2018
/// (PMC6033312), (B) the EU maximum-level groups in EFSA Journal 2026
/// e9865 (PMC12895293), Appendix A. An id goes here only with its source
/// line; mercury only (the listeria and raw rules still apply).
const lowMercuryFishTaxa = {
  'trout', // (A) "trout (freshwater)"; (B) 0.3 "Trout"
  'salmon', // (A) "salmon"; (B) 0.3 "Salmon"
  'smoked-salmon', // as salmon; refused anyway as cold-smoked fish (listeria)
  'pollock', // (A) "pollock"; (B) 0.3 "Pollock", "Saithe, Coalfish"
  'mackerel', // (A) "Atlantic mackerel", "Pacific chub mackerel"; (B) 0.3 "Mackerel"
  'smoked-mackerel', // as mackerel; refused anyway as smoked fish (listeria)
  'sardines', // (A) "sardine"; (B) 0.3 "Sardine or Pilchard"
  'anchovies', // (A) "anchovy"; (B) 0.3 "Anchovy"
  'shrimp', // (A) "shrimp"; (B) 0.5 "Crustaceans (prawns, shrimps, lobsters etc.)"
  'crab', // (A) "crab"; (B) 0.5 crustaceans
  'lobster', // (A) "lobster (American and spiny)"; (B) 0.5 crustaceans
  'crayfish', // (A) "crawfish"; (B) 0.5 crustaceans
  // Not mussels: on no FDA/EPA list, and (B) puts "Molluscs (mussel, …)" in
  // the 0.3 column of Appendix A while its own text gives 0.3 only to
  // "cephalopods, marine gastropods and 19 fish species"; bivalves are not
  // clearly 0.3 (independent review of v6, fails closed).
  'squid', // (A) "squid"; (B) 0.3 "Molluscs (mussel, squid, octopus etc.)"
  'octopus', // (B) 0.3 "Molluscs (mussel, squid, octopus etc.)"
};

/// CIQUAL fish and seafood foods (subgroups 0405–0409, 0904) that are LOW in
/// the appendix of research/verification/v6-low-mercury-fish.md, by the
/// same rule as [lowMercuryFishTaxa]. A line whose CIQUAL food is a fish or
/// seafood food must have its food here as well as its id in
/// [lowMercuryFishTaxa]: every other fish food (tuna, cod, hake, herring,
/// oysters, clams, fish oils, mixed or unnamed species) stays refused.
const lowMercuryFishFoods = {
  10000, // Winkle, cooked (marine gastropod)
  10001, // Squid, raw (cephalopod)
  10003, // Scallop, with coral, raw (scallop)
  10004, // Scallop, with coral, cooked (scallop)
  10005, // Flaked crab and/or decorticated crab leg, canned, drained (crab)
  10006, // Grey shrimp, boiled (shrimp)
  10007, // Shrimp or prawn, boiled (shrimp)
  10009, // Lobster, boiled/cooked in water (lobster)
  10010, // Lobster, raw (lobster)
  10015, // Spiny lobster, raw (lobster)
  10016, // Cuttlefish, raw (cephalopod)
  10018, // Octopus, common, raw (cephalopod)
  10019, // Whelk, raw (marine gastropod)
  10020, // Whelk, cooked (marine gastropod)
  10021, // Shrimp or prawn, raw (shrimp)
  10022, // Spiny lobster, boiled/cooked in water (lobster)
  10025, // Crab, boiled/cooked in water (crab)
  10030, // Crayfish, raw (crayfish)
  10031, // Crayfish, cooked (crayfish)
  10033, // Prawn, "bouquet", wild, boiled (shrimp)
  10037, // Squid, boiled/cooked in water (cephalopod)
  10038, // Shrimp or prawn, frozen, raw (shrimp)
  10039, // Crab, raw (crab)
  10041, // Abalone or ormer or sea ear, raw (marine gastropod)
  10045, // Scallop, without coral, raw (scallop)
  10048, // American or Canadian sea scallop, without coral, raw (scallop)
  10049, // Peru sea scallop, without coral, raw (scallop)
  10057, // Spinous spider crab, boiled/cooked in water (crab)
  10061, // White shrimp or tropical shrimp (rose), boiled (shrimp)
  10062, // Tropical tiger prawn, boiled (shrimp)
  10064, // Pinkspotted shrimp, boiled (shrimp)
  10074, // Winkle, raw (marine gastropod)
  10079, // Octopus, common, cooked (cephalopod)
  10084, // Squid, fried or pan-fried, with fat (cephalopod)
  10086, // Shrimp or prawn, peeled, boiled, refrigerated, prepacked (shrimp)
  10088, // Crayfish, peeled, cooked, refrigerated, prepacked (crayfish)
  10089, // Grey shrimp, peeled, boiled, refrigerated, prepacked (shrimp)
  10100, // Shrimp or prawn, wild, boiled (shrimp)
  10101, // Shrimp or prawn, farmed, boiled (average) (shrimp)
  25537, // Salmon carpaccio, with marinade, home-made (salmon)
  25992, // Salmon, smoked, with spices (salmon)
  25993, // Salmon, smoked, marinated with dill and lemon (salmon)
  25994, // Mackerel, grilled filet, canned in sauce, drained (mackerel)
  25996, // Salmon, cooked (average) (salmon)
  25999, // Anchovy, fillets, rolled with capers, salted, in oil, semi-preserved, drained (anchovy)
  26000, // Anchovy, fillets, marinated in oil, semi-preserved, drained (anchovy)
  26003, // European plaice, steamed (plaice/sole)
  26006, // Alaska pollock, raw (pollock)
  26008, // Haddock, steamed (haddock)
  26015, // Saithe, cooked (saithe)
  26019, // Mackerel, roasted/baked (mackerel)
  26020, // Mackerel, fried (mackerel)
  26027, // Pilchard, in tomato sauce, canned, drained (sardine)
  26034, // European pilchard or sardine, in oil, canned, drained (sardine)
  26035, // European pilchard or sardine, in tomato sauce, canned, drained (sardine)
  26036, // Salmon, raw, farmed (salmon)
  26037, // Salmon, smoked (salmon)
  26038, // Salmon, steamed (salmon)
  26040, // European pilchard or sardine, in olive oil, canned, drained (sardine)
  26047, // Saithe, frozen, raw (saithe)
  26051, // Mackerel, raw (mackerel)
  26055, // European plaice, raw (plaice/sole)
  26058, // Common sole, raw (plaice/sole)
  26059, // Common sole, steamed (plaice/sole)
  26060, // Common sole, roasted/baked (plaice/sole)
  26061, // Common sole, boiled/cooked in water (plaice/sole)
  26062, // Common sole, fried (plaice/sole)
  26065, // European pilchard or sardine, raw (sardine)
  26079, // Anchovy, raw (anchovy)
  26083, // Pond smelt, raw (smelt)
  26086, // Mackerel, fillet, in tomato sauce, canned, drained (mackerel)
  26087, // Mackerel, smoked (mackerel)
  26090, // Haddock, smoked (haddock)
  26096, // Mackerel, fillet, in mustard sauce, canned, drained (mackerel)
  26097, // Mackerel, fillet in white wine, canned, drained (mackerel)
  26102, // Atlantic chub mackerel, raw (mackerel)
  26119, // Salmon, canned, drained (salmon)
  26122, // Haddock, raw (haddock)
  26123, // Mackerel, fillet (grilled or not grilled), canned in brine, drained (mackerel)
  26126, // Haddock, grilled/pan-fried without added fat (haddock)
  26134, // Saithe, raw (saithe)
  26136, // European pilchard or sardine, grilled/pan-fried without added fat (sardine)
  26152, // Alaska pollock, smoked (pollock)
  26161, // Salmon, wild, raw (salmon)
  26173, // European sprat, raw (sprat)
  26175, // European whitefish, raw (whitefish)
  26177, // Anchovy, fillets, salted, in oil, semi-preserved, drained (anchovy)
  26186, // Mackerel, marinated (mackerel)
  26192, // Pollock, cooked (pollock)
  26211, // Salmon, microwaved, farmed (salmon)
  26217, // Salmon, boiled/cooked in water, farmed (salmon)
  26223, // Coho salmon, raw (salmon)
  26229, // Salmon, grilled/pan-fried without added fat (salmon)
  26230, // Salmon, farmed, roasted/baked (salmon)
  26231, // European pilchard or sardine, fillets without fishbone, in olive oil, canned, drained (sardine)
  26248, // Common sole, grilled/pan-fried without added fat (plaice/sole)
  26692, // Anchovy, fillets, marinated in oriental style (oil,chili pepper…), semi-preserved, drained (anchovy)
  26693, // Anchovy, fillets, salted, in sunflower oil, semi-preserved, drained (anchovy)
  26694, // Anchovy, fillets, salted, in olive oil, semi-preserved, drained (anchovy)
  26695, // Salmon, wild, smoked (salmon)
  26696, // Salmon, smoked, farmed (salmon)
  26697, // European pilchard or sardine, in sunflower oil, canned, drained (sardine)
  26698, // European pilchard or sardine, in peanut oil, canned, drained (sardine)
  26700, // Anchovy, marinated, semi-preserved, drained (average) (anchovy)
  27006, // Trout, roasted/baked (trout)
  27007, // Trout, steamed (trout)
  27008, // Trout, raw, farmed (trout)
  27009, // Rainbow trout, raw, farmed (trout)
  27014, // Rainbow trout, farmed, roasted/baked (trout)
  27015, // Rainbow trout, farmed, steamed (trout)
  27019, // Tilapia, raw (tilapia)
  27029, // Trout, smoked, farmed (trout)
};

/// Words in a fish or seafood CIQUAL food name that mean it is smoked
/// (0003 part 5 listeria rule: cold smoked fish; hot or cold is not said).
final _smokedWords = RegExp(r'\bsmoked\b|\bfum[ée]', caseSensitive: false);

/// Words in a fish or seafood CIQUAL food name that mean it is eaten raw or
/// raw-cured (0003 part 5: no raw or undercooked fish).
final _rawCuredWords = RegExp(
  r'\b(carpaccio|tartare|sushi|sashimi|ceviche|gravlax|marinated)\b|\bmarin[ée]',
  caseSensitive: false,
);

/// CIQUAL subgroups of fish and seafood foods (fish oils included).
const _fishSubgroups = {'0405', '0406', '0407', '0408', '0409', '0904'};

/// Fish or seafood named in a CIQUAL food outside the fish subgroups (a
/// mixed dish, sandwich, pizza, sauce or stock: "Pizza, tuna", "Sandwich,
/// baguette, smoked salmon", "Sushi or maki", "Paëlla … colin"), English or
/// French. Checked on the name with [_notFishPhrases] removed.
final _fishNameWords = RegExp(
  r'\b(fish|seafoods?|tuna|salmon|cod|hake|sardines?|pilchards?|anchov(y|ies)|mackerel|herrings?|shrimps?|'
  r'prawns?|crabs?|lobsters?|crayfish|mussels?|squid|octopus|cuttlefish|surimi|sushi|sashimi|maki|'
  r'taramasalata|trout|pollock|saithe|haddock|swordfish|clams?|oysters?|scallops?|whelks?|cockles?|plaice|'
  r'poissons?|thon|saumon|cabillaud|merlu|maquereau|hareng|anchois|crevettes?|moules?|crabe|homard|calmars?|'
  r'poulpe|fruits? de mer|huîtres?|saint-jacques|truite|colin|morue)\b',
  caseSensitive: false,
);

/// Food names that use a fish word for something else.
final _notFishPhrases = RegExp(r'oyster mushroom|groseille à maquereau', caseSensitive: false);

/// Whether [food] is a fish or seafood food: in a CIQUAL fish subgroup, or
/// a food elsewhere whose name says it holds fish or seafood (fails closed
/// for mixed dishes, whose species the low-mercury list does not cover).
bool isFishOrSeafoodFood(Food food) {
  if (_fishSubgroups.contains(food.subgroupCode)) return true;
  final name = '${food.nameEn ?? ''} ${food.nameFr}'.replaceAll(_notFishPhrases, ' ');
  return _fishNameWords.hasMatch(name);
}

/// Whether [ing]'s fish or seafood is known to be low in mercury: its
/// food-list id is in [lowMercuryFishTaxa] and its CIQUAL food, when a fish
/// or seafood food ([isFishOrSeafoodFood], mixed dishes naming fish
/// included), is in [lowMercuryFishFoods].
bool isLowMercuryFishLine(CatalogIngredient ing, Food? food) {
  if (!lowMercuryFishTaxa.contains(ing.taxon)) return false;
  return food == null || !isFishOrSeafoodFood(food) || lowMercuryFishFoods.contains(food.code);
}

/// Food-list ids that carry a pregnancy hazard whatever the method.
const _hazardTaxa = {
  'liver': PregnancyHazard.liver,
  'chicken-liver': PregnancyHazard.liver,
  'pate': PregnancyHazard.liver,
  'drob': PregnancyHazard.liver,
  'burduf': PregnancyHazard.unpasteurisedCheese,
  'smoked-salmon': PregnancyHazard.coldSmokedFish,
  // The id does not say hot or cold smoked: taken as cold-smoked (0003 part
  // 5 listeria rule, failing closed; v6-low-mercury-fish.md leaves the
  // smoking method to this rule).
  'smoked-mackerel': PregnancyHazard.coldSmokedFish,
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
/// the foods (liver, raw milk), the alcohol value of the foods (wine, beer),
/// any fish or seafood line (fish, CIQUAL fish groups, fish allergens;
/// low-mercury lines excepted, [isLowMercuryFishLine]), smoked or raw-cured
/// fish foods by their CIQUAL name, and the step texts (raw or runny egg, rare or raw meat or fish). A raw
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
    if (isAlcoholLine(ing, table)) out.add(PregnancyHazard.alcohol);
    if (isFishOrSeafoodFood(food)) {
      if (_smokedWords.hasMatch(name)) out.add(PregnancyHazard.coldSmokedFish);
      if (_rawCuredWords.hasMatch(name)) out.add(PregnancyHazard.undercookedMeatOrFish);
    }
  }
  // Every line, also one whose CIQUAL food is not in the table (its fish is
  // then known from the food-list id alone).
  final tax = FoodTaxonomy.standard;
  for (final ing in recipe.ingredients) {
    final taxon = ing.taxon;
    final food = table.food(ing.food);
    final fish =
        fastContents(ing, table).contains(FastContent.fish) ||
        (food != null && isFishOrSeafoodFood(food)) ||
        (taxon != null && tax.contains(taxon) && _taxonContents(taxon, tax, {}).contains(FastContent.fish));
    if (fish && !isLowMercuryFishLine(ing, food)) {
      out.add(PregnancyHazard.fishNotKnownLowMercury);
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
  if (main.isNotEmpty && (energy == null || energy < mainMealMinKcal)) {
    errors.add(
      'meals: ${main.map((m) => m.name).join(', ')} needs at least $mainMealMinKcal kcal a serving, '
      'this has ${energy == null ? 'no known energy' : energy.round()} (tag it side)',
    );
  }
  // Every recipe, optional lines included: a "to serve" line is eaten
  // (independent review of phase 3, findings 1 and 20). A recipe the planner
  // can plan (any meal but side) must be shown under the limit by its upper
  // bound, never a floor. A side-only recipe is never planned (it has no
  // slot: `RecipeLibrary.plannerRecipe`, and nothing pairs sides), so its
  // bound must be under the limit when it is known, and its floor always.
  final planned = recipe.meals.where((m) => m != MealType.side).toList();
  final reason = mainMealSaltRefusal(recipe, table);
  if (planned.isNotEmpty) {
    if (reason != null) errors.add('meals: ${planned.map((m) => m.name).join(', ')}: $reason (tag it side)');
  } else {
    final bound = saltUpperBound(recipe, table);
    final floor = nutrientsPerServing(recipe, table, withOptional: true)['salt_g']?.amount;
    if ((bound != null && bound > mainMealMaxSalt) || (floor != null && floor > mainMealMaxSalt)) {
      errors.add('salt: $reason');
    }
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
/// values per 100 g (0006 point 1). Optional lines ("to serve" bread, a
/// garnish) are counted: the app cannot know they are left out, so a limit
/// is never met by leaving them out (independent review of phase 3, finding 1).
double? saltUpperBound(CatalogRecipe recipe, FoodTable table, {Map<int, Map<String, double>> overrides = const {}}) {
  final salt = nutrientsPerServing(recipe, table, withOptional: true, overrides: overrides)['salt_g'];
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
/// Optional lines are counted, as in [saltUpperBound].
String? mainMealSaltRefusal(
  CatalogRecipe recipe,
  FoodTable table, {
  Map<int, Map<String, double>> overrides = const {},
}) {
  final salt = nutrientsPerServing(recipe, table, withOptional: true, overrides: overrides)['salt_g'];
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

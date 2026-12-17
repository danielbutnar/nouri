/// Computed tags of a recipe serving (0008 point 3, contract "computed
/// tags"): the potassium band, the vitamin K1 band, the tyramine flag and the
/// cost per serving from a loaded price pack. Every threshold and food list
/// here, with its evidence, is in `research/recipes/computed-tags.md`.
///
/// These are facts about a dish, never about a person: nothing here
/// diagnoses or tells anyone what to eat. They exist so that medicine and
/// condition rules (0007, research/areas/06) have something to act on;
/// [RecipeFoodRule] turns them into a predicate that only ever removes
/// dishes (0003 can be tightened, never loosened). No medicine rule is
/// bundled yet (0007: the medicine list is not in), so the app passes no
/// rule and the predicate stays empty.
library;

import '../food/taxonomy.dart';
import '../models/shopping.dart';
import '../prices/plan_shopping.dart';
import '../prices/price_pack.dart';
import 'catalog.dart';
import 'facts.dart';
import 'shop_classes.dart';

/// How much of a nutrient one serving has, in bands.
enum NutrientBand { low, moderate, high, veryHigh }

/// The band limits of one nutrient, per serving, in the nutrient's unit.
class BandLimits {
  const BandLimits({required this.nutrient, required this.moderate, required this.high, this.veryHigh});

  final String nutrient;

  /// From this amount a serving is [NutrientBand.moderate].
  final double moderate;

  /// From this amount a serving is [NutrientBand.high].
  final double high;

  /// From this amount a serving is [NutrientBand.veryHigh]; null when the
  /// nutrient has no such band.
  final double? veryHigh;

  /// The highest band this nutrient has.
  NutrientBand get topBand => veryHigh == null ? NutrientBand.high : NutrientBand.veryHigh;

  NutrientBand bandOf(double amount) {
    final top = veryHigh;
    if (top != null && amount >= top) return NutrientBand.veryHigh;
    if (amount >= high) return NutrientBand.high;
    if (amount >= moderate) return NutrientBand.moderate;
    return NutrientBand.low;
  }
}

/// Potassium per serving: moderate from 15 % and high from 30 % of the EU
/// nutrient reference value of 2,000 mg (Regulation (EU) 1169/2011 Annex
/// XIII: 15 % is a "significant amount"; Regulation (EC) 1924/2006: "high"
/// is twice "source of"). A labelling convention used as a band, not a
/// clinical limit (those are a clinician's, 0003 part 7). Grade C.
const potassiumLimits = BandLimits(nutrient: 'potassium_mg', moderate: 300, high: 600);

/// Vitamin K1 per serving: moderate from 15 % and high from 30 % of the EU
/// nutrient reference value of 75 µg (same rules as [potassiumLimits]);
/// very high from 150 µg, the daily intake above which an effect on INR was
/// seen (research/areas/06 A1, Violi 2016 PMID 26962786). Vitamin K2 is
/// known for too few foods (175 of 3,484) to be summed, so it is not in
/// the band and the app says so. Grade C.
const vitaminK1Limits = BandLimits(nutrient: 'vit_k1_ug', moderate: 11.25, high: 22.5, veryHigh: 150);

/// A nutrient band of one serving.
class BandTag {
  const BandTag({required this.limits, required this.band, required this.amount, required this.missingFrom});

  final BandLimits limits;

  /// The band; null when it is not known (some lines have no value and the
  /// known part stays below the high band).
  final NutrientBand? band;

  /// The summed amount per serving (a floor when [isFloor]); null when no
  /// line has a value.
  final double? amount;

  /// Lines whose food has no value for this nutrient.
  final List<int> missingFrom;

  /// True when the amount is a floor: some lines are not counted.
  bool get isFloor => missingFrom.isNotEmpty;

  bool get isKnown => band != null;

  /// True when the band is known and the true amount cannot be in a higher
  /// band: a complete sum, or a floor already in the top band.
  bool get isExact => band != null && (!isFloor || band == limits.topBand);

  /// True when the dish is known to be below the top band (very high when
  /// the nutrient has one): a complete sum below it. A floor never is.
  bool get isBelowTopBand => band != null && !isFloor && band != limits.topBand;
}

/// The band of [limits] for one serving. A floor is given a band only when
/// it already reaches [BandLimits.high] (it can only be higher); a floor
/// below that is not known, never "low".
BandTag bandTag(Map<String, ServingNutrient> perServing, BandLimits limits) {
  final n = perServing[limits.nutrient];
  if (n == null) throw ArgumentError.value(limits.nutrient, 'limits', 'Not a nutrient of the table');
  final amount = n.amount;
  NutrientBand? band;
  if (amount != null) {
    final b = limits.bandOf(amount);
    if (n.isComplete || b == NutrientBand.high || b == NutrientBand.veryHigh) band = b;
  }
  return BandTag(limits: limits, band: band, amount: amount, missingFrom: n.missingFrom);
}

/// Food-list ids that are aged, cured or fermented foods with a tyramine
/// risk on a classic MAO inhibitor or linezolid (research/areas/06 A8 and
/// A9: aged cheese, cured or fermented meat, tap beer, soy sauce; Van den
/// Eynde 2022 PMID 35721816; Cantarini 2004 PMID 15521893), plus the
/// fermented vegetables and soy that classic MAOI lists name (sauerkraut,
/// tempeh), added to be strict (0003 may be tightened). The food list
/// cannot tell aged from young cheese or tap from bottled beer, so every
/// hard or matured cheese and every beer is flagged. Each id here must be
/// in the food list (a test checks it). Grade C. Kept equal to `tyramine` in
/// knowledge/food/specialist-lists.yaml (a test checks it).
const tyramineFoods = {
  // Aged and matured cheeses (the food list's "Cașcaval și brânzeturi maturate").
  'cascaval': 'aged cheese',
  'smoked-cheese': 'aged cheese',
  'parmesan': 'aged cheese',
  'cheddar': 'aged cheese',
  'gouda': 'aged cheese',
  'emmental': 'aged cheese',
  'blue-cheese': 'aged cheese',
  'burduf': 'aged cheese',
  // Dry-cured and fermented meats.
  'salami': 'cured or fermented meat',
  'smoked-sausage': 'cured or fermented meat',
  'pastrami': 'cured or fermented meat',
  // Fermented soy and vegetables, beer.
  'soy-sauce': 'fermented soy',
  'tempeh': 'fermented soy',
  'sauerkraut': 'fermented vegetable',
  'beer': 'beer (may be tap beer)',
};

/// One ingredient line that carries a tyramine flag.
class TyramineHit {
  const TyramineHit({required this.line, required this.foodId, required this.kind, required this.gramsPerServing});

  /// Index of the ingredient line.
  final int line;

  /// The flagged food-list id (the line's own, or one it is made of).
  final String foodId;

  /// What kind of food it is ("aged cheese").
  final String kind;

  /// Grams of the line in one serving (as bought).
  final double gramsPerServing;
}

/// The lines of [recipe] with a tyramine flag, from each line's food-list id
/// and what that food is made of (sarmale: sauerkraut). Optional lines are
/// included: the app cannot know they are left out.
List<TyramineHit> tyramineHits(CatalogRecipe recipe, {FoodTaxonomy? taxonomy}) {
  final tax = taxonomy ?? FoodTaxonomy.standard;
  final hits = <TyramineHit>[];
  for (final (i, ing) in recipe.ingredients.indexed) {
    final taxon = ing.taxon;
    if (taxon == null || !tax.contains(taxon)) continue;
    final found = _tyramineIn(taxon, tax, {});
    if (found != null) {
      hits.add(
        TyramineHit(line: i, foodId: found, kind: tyramineFoods[found]!, gramsPerServing: ing.grams / recipe.servings),
      );
    }
  }
  return hits;
}

String? _tyramineIn(String id, FoodTaxonomy tax, Set<String> seen) {
  if (!seen.add(id)) return null;
  if (tyramineFoods.containsKey(id)) return id;
  for (final part in tax[id].contains) {
    final found = _tyramineIn(part, tax, seen);
    if (found != null) return found;
  }
  return null;
}

/// The cost of one serving from a loaded price pack (0013 Q8: an estimate
/// with date and source, never "what you pay").
class ServingCost {
  const ServingCost({
    required this.bani,
    required this.knownBani,
    required this.missingFrom,
    required this.store,
    required this.collectedOn,
    required this.oldestSeenOn,
    required this.source,
  });

  /// Bani per serving for the amounts the recipe uses; null when a line has
  /// no price (then [knownBani] is only the priced part).
  final int? bani;

  /// Bani per serving of the lines with a price.
  final int knownBani;

  /// Lines (not optional, not water) with no price in the pack.
  final List<int> missingFrom;

  /// The chain the prices are from; null when each class is the median of
  /// the chains' lowest unit prices.
  final Store? store;

  /// The pack's collection date and its oldest shelf date used.
  final DateTime collectedOn;
  final DateTime? oldestSeenOn;

  /// "Monitorul Prețurilor (Consiliul Concurenței)".
  final String source;

  bool get isComplete => missingFrom.isEmpty;
}

/// The cost of one serving of [recipe] for the grams it uses (as bought),
/// not the packs a shopping trip buys: per line, the class's lowest unit
/// price (bani per gram) at [store], or without a store the median of each
/// chain's lowest unit price. Optional lines and water are left out. Null
/// when no pack is loaded (the public build has none): never a made-up
/// price.
ServingCost? computeCostPerServing(CatalogRecipe recipe, ShopCatalog shop, PricePack? prices, {Store? store}) {
  if (prices == null) return null;
  var total = 0.0;
  final missing = <int>[];
  DateTime? oldest;
  for (final (i, ing) in recipe.ingredients.indexed) {
    final classId = ing.shop;
    if (ing.optional || classId == null) continue;
    final shopClass = shop[classId];
    final unit = shopClass == null ? null : _unitPrice(prices, shopClass, store);
    if (unit == null) {
      missing.add(i);
      continue;
    }
    total += shopClass!.boughtGrams(ing.food, ing.grams) * unit.baniPerGram;
    if (oldest == null || unit.seenOn.isBefore(oldest)) oldest = unit.seenOn;
  }
  final known = (total / recipe.servings).round();
  return ServingCost(
    bani: missing.isEmpty ? known : null,
    knownBani: known,
    missingFrom: List.unmodifiable(missing),
    store: store,
    collectedOn: prices.collectedOn,
    oldestSeenOn: oldest,
    source: prices.source,
  );
}

({double baniPerGram, DateTime seenOn})? _unitPrice(PricePack prices, ShopClass shopClass, Store? store) {
  ({double baniPerGram, DateTime seenOn})? lowestAt(List<PricedProduct> products) {
    ({double baniPerGram, DateTime seenOn})? best;
    for (final p in products) {
      final grams = productGrams(p.size, shopClass);
      if (grams == null || grams <= 0) continue;
      final each = p.bani / grams;
      if (best == null || each < best.baniPerGram) best = (baniPerGram: each, seenOn: p.seenOn);
    }
    return best;
  }

  if (store != null) return lowestAt(prices.productsAt(store, shopClass.id));
  final perChain = [for (final products in prices.productsFor(shopClass.id).values) ?lowestAt(products)]
    ..sort((a, b) => a.baniPerGram.compareTo(b.baniPerGram));
  if (perChain.isEmpty) return null;
  final mid = perChain.length ~/ 2;
  if (perChain.length.isOdd) return perChain[mid];
  final lo = perChain[mid - 1];
  final hi = perChain[mid];
  return (
    baniPerGram: (lo.baniPerGram + hi.baniPerGram) / 2,
    seenOn: lo.seenOn.isBefore(hi.seenOn) ? lo.seenOn : hi.seenOn,
  );
}

/// The computed tags of one serving of a recipe as written.
class RecipeTags {
  const RecipeTags({required this.potassium, required this.vitaminK1, required this.tyramine});

  final BandTag potassium;
  final BandTag vitaminK1;
  final List<TyramineHit> tyramine;

  bool get hasTyramine => tyramine.isNotEmpty;
}

/// The tags of [recipe] (optional lines left out of the bands, as in the
/// nutrients per serving; included in the tyramine flag).
RecipeTags recipeTags(CatalogRecipe recipe, Map<String, ServingNutrient> perServing, {FoodTaxonomy? taxonomy}) =>
    RecipeTags(
      potassium: bandTag(perServing, potassiumLimits),
      vitaminK1: bandTag(perServing, vitaminK1Limits),
      tyramine: tyramineHits(recipe, taxonomy: taxonomy),
    );

/// A dish-level food rule a medicine or condition rule (0007,
/// research/areas/06 rules 1, 6 and 7) can ask for. Each only removes
/// dishes; an unknown amount under a limit is refused, as everywhere in the
/// planner. None is bundled to any medicine yet.
enum RecipeFoodRule {
  /// No dish with a tyramine flag (classic MAOI, high-dose selegiline,
  /// linezolid: research/areas/06 rule 6).
  avoidTyramine,

  /// No dish whose vitamin K1 is very high or not known (vitamin K
  /// antagonists: keep intake steady, no very large amounts; rule 1, A1).
  noVeryHighVitaminK,

  /// No dish whose potassium is high or not known (potassium-sparing
  /// medicines, or ACE inhibitors and ARBs with kidney disease: rule 7).
  limitPotassium,
}

/// Whether a dish with [tags] keeps every rule of [rules]. True for an
/// empty set.
bool keepsFoodRules(RecipeTags tags, Set<RecipeFoodRule> rules) {
  for (final rule in rules) {
    switch (rule) {
      case RecipeFoodRule.avoidTyramine:
        if (tags.hasTyramine) return false;
      case RecipeFoodRule.noVeryHighVitaminK:
        final band = tags.vitaminK1.band;
        // A floor below very high is not known to stay below it: the lines
        // with no value could carry it over (unknown is never low).
        if (band == null || band == NutrientBand.veryHigh || !tags.vitaminK1.isBelowTopBand) return false;
      case RecipeFoodRule.limitPotassium:
        final band = tags.potassium.band;
        if (band == null || band == NutrientBand.high || band == NutrientBand.veryHigh) return false;
    }
  }
  return true;
}

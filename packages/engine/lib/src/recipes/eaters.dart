/// Everyone at the table, as the library planner sees them (0013 Q14: "for
/// households, every eater's hard rules"; 0014 point 6: hard rules are never
/// relaxed): each eater's own dish rules (eating pattern, fasts, allergens,
/// conditions), pregnancy, food preferences, their share of the pot, and the
/// daily upper limits that apply to them (0003).
///
/// A dish is planned only when it passes every eater's hard rules. A daily
/// limit is checked on the eater's own share; an amount that is not known
/// is never taken as under a limit (0003), so a dish without the value is
/// refused for that eater.
///
/// Medicines: no rule is derived from a typed medicine name (0007: the
/// bundled medicine list is not in, and Nouri never diagnoses), so the
/// medicine predicate of [DietRules] stays empty.
library;

import '../food/food_table.dart';
import '../food/taxonomy.dart';
import '../household.dart';
import '../models/member.dart';
import '../profile/gates.dart';
import '../profile/profile.dart';
import 'catalog.dart';
import 'diet_rules.dart';

/// The planner's caffeine id: whole mg per serving.
const caffeineNutrient = 'caffeine_mg';

/// The planner's salt id: whole mg per serving, rounded up, from the most
/// salt a serving can hold (`saltUpperBound`).
const saltNutrient = 'salt_mg';

/// Caffeine in pregnancy and while breastfeeding: at most 200 mg a day from
/// all sources (0003 part 5, "caffeine ≤ 200 mg/day"; EFSA topic page,
/// heading "Pregnant/lactating women": "up to 200mg per day ... do not raise
/// safety concerns for the foetus", opened 2026-12-16,
/// research/verification/p-efsa-eu-law.md E13). Planned dishes are only
/// part of a day, so this is a ceiling on them, never an allowance.
const pregnancyCaffeineMaxMg = 200;

/// The planner's fish count: 1 per serving of a dish with fish or seafood
/// (or a line whose contents are not known), else 0.
const fishServingsNutrient = 'fish_servings';

/// Fish and seafood in pregnancy and while breastfeeding: at most 3 planned
/// servings in any 7 days running, leftovers included (0003 part 5 "fish
/// limited to low-mercury kinds"; FDA/EPA 2017: "Eat 2–3 servings per week"
/// from "Best choices" in pregnancy and breastfeeding; EFSA NDA 2014: "about
/// 1–2 servings per week up to 3–4"; research/verification/v6-low-mercury-
/// fish.md (A)). 3 is the top of the FDA/EPA range and within EFSA's. A
/// ceiling on planned meals, never an allowance.
const pregnancyFishMaxPerWeek = 3;

/// Salt: less than 5 g a day for adults (WHO sodium and healthy-diet fact
/// sheets, research/verification/p-kidney-who.md; EFSA 2019: 2.0 g sodium a
/// day, the same for pregnancy and lactation; the main-meal limit of
/// `mainMealMaxSalt` is three fifths of it). A ceiling on the planned meals
/// of a day; children get [dailySaltMaxMgFor].
const dailySaltMaxMg = 5000;

/// The daily salt ceiling for an eater of [age] whole years, in mg of salt:
/// EFSA's safe and adequate sodium intakes (EFSA NDA 2019, DRVs for sodium,
/// EFSA J 17(9):e05778, abstract read via PubMed 2026-12-17,
/// research/verification/v5-salt-efsa-ro.md 4.10): 1.1 g sodium a day at 1–3
/// years, 1.3 g at 4–6, 1.7 g at 7–10, 2.0 g at 11–17 and for adults; an
/// adequate intake of 0.2 g for infants of 7–11 months (used for any age
/// under 1). Salt = sodium × 2.5 (Regulation (EU) 1169/2011 Annex I). An
/// unknown age gets the adult ceiling ([dailySaltMaxMg]): named gap, a
/// member recorded without an age who is a child is held to the adult value
/// (independent review of phase 3, finding 21).
int dailySaltMaxMgFor(int? age) => switch (age) {
  null => dailySaltMaxMg,
  < 1 => 500,
  < 4 => 2750,
  < 7 => 3250,
  < 11 => 4250,
  _ => dailySaltMaxMg,
};

/// The 0003 part 4.2 daily calorie floors: about 1,200 kcal a day for
/// women and 1,500 for men (grade C, a Nouri choice; NICE NG246 and
/// AHA/ACC/TOS 2013 in 0003's sources).
const dailyEnergyFloorWomenKcal = 1200;
const dailyEnergyFloorMenKcal = 1500;

/// One eater's 0003 daily calorie floor in kcal, or null when it is not
/// modelled: under 18 or of unknown age (a child's need is not an adult
/// floor; the day is then marked `LibraryPlan.floorNotModelled`, never
/// "below"). A woman gets [dailyEnergyFloorWomenKcal]; a man, any other
/// answer or no answer the higher [dailyEnergyFloorMenKcal] (a floor is
/// never lowered by a missing answer).
///
/// Pregnancy and breastfeeding keep the adult floor (independent review of
/// phase 3, 2026-12-17: returning null for them, as for low body weight and
/// eating answers in [dailyEnergyFloorOf], took the floor away from exactly
/// the people 0003 part 4.2 allows no deficit at all, so their portions were
/// never raised). 0003 asks more for them (energy rises by trimester, no
/// deficit), never less; Nouri does not know the trimester, so the floor is
/// the adult one, a minimum and not their need. [pregnancy] is kept for
/// callers and changes nothing below the adult floor.
int? dailyEnergyFloorFor({Sex? sex, int? age, Pregnancy pregnancy = Pregnancy.none}) {
  if (age == null || age < adultAge) return null;
  return sex == Sex.female ? dailyEnergyFloorWomenKcal : dailyEnergyFloorMenKcal;
}

/// [dailyEnergyFloorFor] for the person on [today]. Low body weight (BMI
/// under 18.5) and eating answers (0003 parts 4.1–4.2: no deficit) keep the
/// adult floor too; they never lose it (independent review of phase 3,
/// 2026-12-17).
int? dailyEnergyFloorOf(Profile profile, DateTime today) {
  final gates = SafetyGates.of(profile, today);
  return dailyEnergyFloorFor(
    sex: profile.referenceValuesSex,
    age: gates.age,
    pregnancy: profile.pregnancy ?? Pregnancy.none,
  );
}

/// The 0003 part 4.2 "no deficit at all" adults whose daily need is above
/// the adult floor and not modelled: pregnant, breastfeeding, BMI under
/// 18.5, or with eating answers ([LibraryEater.noDeficit]). They keep the
/// floor ([dailyEnergyFloorOf]), but a whole day that reaches it is not
/// shown as complete (`LibraryPlan.floorNotModelled`): 1,200 kcal is a
/// deficit for almost anyone pregnant (independent review of the engine
/// safety fixes, 2026-12-17).
const noDeficitBlocks = {
  DeficitBlock.pregnancy,
  DeficitBlock.breastfeeding,
  DeficitBlock.lowBodyWeight,
  DeficitBlock.eatingAnswers,
};

/// Whether the person on [today] is a [noDeficitBlocks] adult.
bool noDeficitOf(Profile profile, DateTime today) =>
    SafetyGates.of(profile, today).deficitBlocks.any(noDeficitBlocks.contains);

/// One eater at the table.
class LibraryEater {
  const LibraryEater({
    required this.id,
    this.rules = DietRules.none,
    this.pregnancy = Pregnancy.none,
    this.allows,
    this.shareQuarters = 4,
    this.age,
    this.dailyEnergyFloor,
    this.noDeficit = false,
  });

  /// Stable id (the household member's id).
  final String id;

  /// Eating pattern, fasts, allergens, conditions (and the medicine
  /// predicate, empty for now).
  final DietRules rules;

  /// Pregnant or breastfeeding: pregnancy-safe dishes only (0003 part 5's
  /// food-safety hard rules hold for "pregnancy and breastfeeding": no
  /// alcohol, no liver, no listeria-risk foods, no raw or undercooked meat or
  /// fish, low-mercury fish only; [foodSafetyRules]) and the caffeine limit
  /// (EFSA's 200 mg covers lactation). Trying to conceive: neither.
  final Pregnancy pregnancy;

  /// Food preferences (avoided or disliked foods), when this eater has any
  /// on this phone; null allows every dish.
  final bool Function(String id)? allows;

  /// This eater's share of the pot in quarters of a serving (1,5 portions →
  /// 6): daily limits are checked on what they eat.
  final int shareQuarters;

  bool get pregnant => pregnancy == Pregnancy.pregnant;

  /// Whether 0003 part 5's food-safety hard rules apply: pregnant or
  /// breastfeeding (independent review of phase 3, finding 2: breastfeeding
  /// had the caffeine cap only).
  bool get foodSafetyRules => pregnancy == Pregnancy.pregnant || pregnancy == Pregnancy.breastfeeding;

  /// Whole years, when known: sets the salt ceiling ([dailySaltMaxMgFor]).
  final int? age;

  /// This eater's 0003 daily calorie floor in kcal ([dailyEnergyFloorFor]),
  /// or null when it is not modelled (a child, an unknown age): a whole-day
  /// plan with such an eater is never shown as a complete day, and its days
  /// are `LibraryPlan.floorNotModelled`, never "below".
  final int? dailyEnergyFloor;

  /// A 0003 part 4.2 "no deficit at all" adult whose need is above the
  /// floor and not modelled (BMI under 18.5, eating answers: [noDeficitOf]).
  /// Pregnancy and breastfeeding count without it ([needNotModelled]).
  final bool noDeficit;

  /// Whether a whole day reaching [dailyEnergyFloor] still may not be shown
  /// as complete for this eater: no floor (a child, an unknown age), or a
  /// need above it that is not modelled ([noDeficit], pregnant or
  /// breastfeeding). Such days are `LibraryPlan.floorNotModelled`.
  bool get needNotModelled => dailyEnergyFloor == null || noDeficit || foodSafetyRules;

  /// The 0003 daily upper limits that apply to planned meals, per day, in
  /// the planner's units ([saltNutrient], [caffeineNutrient]).
  Map<String, int> get dailyLimits => {
    saltNutrient: dailySaltMaxMgFor(age),
    if (pregnancy == Pregnancy.pregnant || pregnancy == Pregnancy.breastfeeding)
      caffeineNutrient: pregnancyCaffeineMaxMg,
  };

  /// The weekly counts that apply to planned meals, in the planner's units
  /// (`EaterRules.weeklyMax`): fish servings in pregnancy and while
  /// breastfeeding ([pregnancyFishMaxPerWeek]). One planned slot is one
  /// serving whatever this eater's share.
  Map<String, int> get weeklyLimits => {if (foodSafetyRules) fishServingsNutrient: pregnancyFishMaxPerWeek};

  /// [dailyLimits] as the planner's `EaterRules.dailyMax`, which counts one
  /// standard serving per planned slot (4 quarters): each limit times 4 over
  /// [shareQuarters], rounded down, so a larger share gets a lower per-serving
  /// ceiling and rounding never loosens a limit.
  Map<String, int> get plannerDailyMax {
    final share = shareQuarters < 1 ? 1 : shareQuarters;
    return {for (final MapEntry(:key, :value) in dailyLimits.entries) key: value * 4 ~/ share};
  }
}

/// The member behind each eater of [householdEaters], in the same order:
/// the owner's member first (null when [members] has none), then every
/// other member. The screens name a plan's per-eater portions with it.
List<Member?> householdEaterMembers(Iterable<Member> members) {
  final ownerMember = members.where((m) => m.role == MemberRole.owner || m.id == ownerId).firstOrNull;
  return [
    ownerMember,
    for (final m in members)
      if (!identical(m, ownerMember) && !isInfant(m.age)) m,
  ];
}

/// Under 1 year: milk feeding and first foods, which are outside what Nouri
/// plans (0003 part 5, infants, added 2026-12-17). Infants are left out of
/// planning entirely ([householdEaters], [householdEaterMembers]); a screen
/// that lists them says [infantPlanningNote]. Honey is refused for them as
/// well ([honeySources], defence in depth): it can carry Clostridium
/// botulinum spores (infant botulism; NHS, "Foods to avoid giving babies and
/// young children", reviewed 18 February 2026: "Do not give your child honey
/// until they're over 1 year old"; research/verification/v7-infant-honey.md).
const infantAgeYears = 1;

/// Whether whole years [age] is under 1. An unknown age is not taken as an
/// infant (named gap: a member recorded without an age).
bool isInfant(int? age) => age != null && age < infantAgeYears;

/// The members of [members] left out of planning as infants ([isInfant]).
List<Member> infantMembers(Iterable<Member> members) => [
  for (final m in members)
    if (m.role != MemberRole.owner && m.id != ownerId && isInfant(m.age)) m,
];

/// What a screen says about an infant left out of planning: plain, no
/// numbers, no advice beyond who to ask (0003: never diagnose).
String infantPlanningNote({bool romanian = false}) => romanian
    ? 'Nouri nu planifică mesele bebelușilor sub 1 an: alăptarea, laptele praf și primele alimente nu țin de Nouri. '
          'Medicul pediatru sau medicul de familie vă poate ajuta cu ele.'
    : "Nouri doesn't plan meals for babies under 1: milk feeding and first foods are outside what Nouri covers. "
          'A paediatrician or health visitor can help with them.';

/// Every household member as a [LibraryEater]: the owner is [owner] (their
/// rules come from their profile and food preferences), with the owner's
/// pot share; every other member gets their own recorded food facts
/// ([Member.allergens], eating pattern, fasting, conditions, pregnancy) and
/// share. The owner is first and always present, even when [members] has no
/// owner. A member under 1 ([isInfant]) is left out: Nouri does not plan
/// for infants.
///
/// Every eater gets a distinct id (the planner refuses duplicates): a member
/// whose id is already taken, by the owner or another member, gets a suffix,
/// so no member is ever dropped and the plan never fails on an id.
List<LibraryEater> householdEaters(Iterable<Member> members, {required LibraryEater owner}) {
  int quarters(Member m) => (m.portions * 4).round().clamp(1, 40);
  final ownerMember = members.where((m) => m.role == MemberRole.owner || m.id == ownerId).firstOrNull;
  final taken = <String>{owner.id};
  String unique(String id) {
    var candidate = id;
    for (var n = 2; !taken.add(candidate); n++) {
      candidate = '$id~$n';
    }
    return candidate;
  }

  return [
    LibraryEater(
      id: owner.id,
      rules: owner.rules,
      pregnancy: owner.pregnancy,
      allows: owner.allows,
      shareQuarters: ownerMember == null ? owner.shareQuarters : quarters(ownerMember),
      age: owner.age,
      dailyEnergyFloor: owner.dailyEnergyFloor,
      noDeficit: owner.noDeficit,
    ),
    for (final m in members)
      if (!identical(m, ownerMember) && !isInfant(m.age))
        LibraryEater(
          id: unique(m.id),
          rules: DietRules(
            eatingPattern: m.eatingPattern,
            fasting: m.fasting,
            allergens: m.allergens,
            conditions: m.conditions,
          ),
          pregnancy: m.pregnancy,
          shareQuarters: quarters(m),
          age: m.age,
          // A member has no recorded sex: the higher floor (never lowered).
          dailyEnergyFloor: dailyEnergyFloorFor(age: m.age, pregnancy: m.pregnancy),
        ),
  ];
}

/// Food-list groups and items that can hold caffeine: coffee and tea (the
/// whole hot-drinks group, herbal tea included, as Nouri cannot tell a
/// blend), chocolate and cocoa, cola and other fizzy drinks, energy drinks.
/// Kept equal to `caffeine.taxa` in knowledge/food/specialist-lists.yaml.
const caffeineTaxa = {'hot-drinks', 'chocolate', 'fizzy-drinks', 'energy-drinks'};

/// Words in a CIQUAL food name (English or French) that can mean caffeine,
/// including desserts whose name hides their coffee or chocolate (tiramisu,
/// opera cake, éclair: independent review, 2026-12-17, as CIQUAL 19699,
/// 23008 and 23477 matched no word before). A false match only refuses a
/// dish under a caffeine limit; a missed one would count a source as 0 mg.
/// Kept equal to `caffeine.words` in knowledge/food/specialist-lists.yaml
/// (a test checks it).
const caffeineWordPattern =
    r'(?<![a-zà-ÿ])(coffee|caf[eé]|espresso|cappuccino|mocha|moka|tea|th[eé]|matcha|cocoa|cacao|chocolat[a-z]*|cola|kola|guarana|mat[eé]|energy drinks?|boisson[a-z]* [eé]nergisante?s?|caf[eé]ine|caffeine|tiramisu|op[eé]ra|[eé]clairs?)(?![a-zà-ÿ])';

final _caffeineWords = RegExp(caffeineWordPattern, caseSensitive: false);

/// The ingredient lines of [recipe] that may hold caffeine: by food-list id
/// (the item, its groups and what it is made of, [caffeineTaxa]) or by a
/// word in the CIQUAL food's name. The food table has no caffeine values,
/// so a recipe with none of these lines holds 0 mg (caffeine comes only
/// from coffee, tea, cocoa, kola, guarana and maté), and a recipe with one
/// has an unknown amount, which no caffeine limit accepts. Grade C: a
/// classification, not a measurement.
List<CatalogIngredient> caffeineSources(CatalogRecipe recipe, FoodTable table, {FoodTaxonomy? taxonomy}) {
  final tax = taxonomy ?? FoodTaxonomy.standard;
  bool taxonHolds(String id, Set<String> seen) {
    if (!seen.add(id) || !tax.contains(id)) return false;
    if (caffeineTaxa.contains(id) || tax.ancestors(id).any((n) => caffeineTaxa.contains(n.id))) return true;
    return tax[id].contains.any((c) => taxonHolds(c, seen));
  }

  return [
    for (final i in recipe.ingredients)
      if ((i.taxon != null && taxonHolds(i.taxon!, {})) ||
          switch (table.food(i.food)) {
            final food? => _caffeineWords.hasMatch('${food.nameEn ?? ''} ${food.nameFr}'),
            null => true,
          })
        i,
  ];
}

/// Words in a CIQUAL food name (English or French) that mean honey. A false
/// match only refuses a dish for an infant.
/// Gingerbread (pain d'épices), nougat and baklava are made with honey
/// though their names do not say it (independent review, 2026-12-17: CIQUAL
/// "Pain d'épices", "Nougat tendre" and "Baklava" matched no word before).
final _honeyWords = RegExp(
  r"(?<![a-zà-ÿ])(honey|miel|gingerbread|pain d'[eé]pices|nougat|baklava|baklawa)(?![a-zà-ÿ])",
  caseSensitive: false,
);

/// The ingredient lines of [recipe] that are or may hold honey: the food-list
/// id `honey`, a food made of it, or a CIQUAL food named honey (or with no
/// CIQUAL food: unknown, so taken as honey). Refused for infants
/// ([infantAgeYears]).
List<CatalogIngredient> honeySources(CatalogRecipe recipe, FoodTable table, {FoodTaxonomy? taxonomy}) {
  final tax = taxonomy ?? FoodTaxonomy.standard;
  bool taxonHolds(String id, Set<String> seen) {
    if (!seen.add(id) || !tax.contains(id)) return false;
    if (id == 'honey' || tax.ancestors(id).any((n) => n.id == 'honey')) return true;
    return tax[id].contains.any((c) => taxonHolds(c, seen));
  }

  return [
    for (final i in recipe.ingredients)
      if ((i.taxon != null && taxonHolds(i.taxon!, {})) ||
          switch (table.food(i.food)) {
            final food? => _honeyWords.hasMatch('${food.nameEn ?? ''} ${food.nameFr}'),
            null => true,
          })
        i,
  ];
}

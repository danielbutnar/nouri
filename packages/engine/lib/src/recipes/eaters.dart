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

/// Salt: less than 5 g a day for adults (WHO sodium and healthy-diet fact
/// sheets, research/verification/p-kidney-who.md; the main-meal limit of
/// `mainMealMaxSalt` is three fifths of it). Applied to every eater as a
/// ceiling on the planned meals of a day. WHO adjusts it downward for
/// children by energy need and gives no fixed number, so a child's lower
/// limit is not modelled: for a child this is a ceiling, not their limit.
const dailySaltMaxMg = 5000;

/// One eater at the table.
class LibraryEater {
  const LibraryEater({
    required this.id,
    this.rules = DietRules.none,
    this.pregnancy = Pregnancy.none,
    this.allows,
    this.shareQuarters = 4,
  });

  /// Stable id (the household member's id).
  final String id;

  /// Eating pattern, fasts, allergens, conditions (and the medicine
  /// predicate, empty for now).
  final DietRules rules;

  /// Pregnant: pregnancy-safe dishes only and the caffeine limit.
  /// Breastfeeding: the caffeine limit (EFSA's 200 mg covers lactation).
  final Pregnancy pregnancy;

  /// Food preferences (avoided or disliked foods), when this eater has any
  /// on this phone; null allows every dish.
  final bool Function(String id)? allows;

  /// This eater's share of the pot in quarters of a serving (1,5 portions →
  /// 6): daily limits are checked on what they eat.
  final int shareQuarters;

  bool get pregnant => pregnancy == Pregnancy.pregnant;

  /// The 0003 daily upper limits that apply to planned meals, per day, in
  /// the planner's units ([saltNutrient], [caffeineNutrient]).
  Map<String, int> get dailyLimits => {
    saltNutrient: dailySaltMaxMg,
    if (pregnancy == Pregnancy.pregnant || pregnancy == Pregnancy.breastfeeding)
      caffeineNutrient: pregnancyCaffeineMaxMg,
  };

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
      if (!identical(m, ownerMember)) m,
  ];
}

/// Every household member as a [LibraryEater]: the owner is [owner] (their
/// rules come from their profile and food preferences), with the owner's
/// pot share; every other member gets their own recorded food facts
/// ([Member.allergens], eating pattern, fasting, conditions, pregnancy) and
/// share. The owner is first and always present, even when [members] has no
/// owner.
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
    ),
    for (final m in members)
      if (!identical(m, ownerMember))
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

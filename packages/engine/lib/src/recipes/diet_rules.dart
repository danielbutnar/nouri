/// The person's own hard rules for which dishes Nouri may plan (0013 Q14
/// hard filters "allergens, medicine rules, pregnancy, fast days"): their
/// eating pattern, their fasting answer (a fast-day lattice per date,
/// `fasting.dart`), the allergens they avoid, what a diagnosed condition
/// rules out, and a medicine predicate.
///
/// Rules only ever remove dishes (0003 can be tightened, never loosened):
/// an ingredient whose contents are unknown is taken as not fitting a
/// pattern, as an unknown amount is refused under a limit.
library;

import '../food/allergens.dart';
import '../planner/model.dart';
import '../profile/profile.dart';
import 'catalog.dart';
import 'facts.dart';
import 'fasting.dart';

/// What a diagnosed condition rules out of a planned dish, where the rule is
/// a food rule Nouri can apply without numbers: coeliac disease rules out
/// gluten (research/areas/07; EU allergen list). Other conditions on the
/// list have no dish-level food rule yet (their limits need a clinician's
/// numbers, 0003 part 7), so they add nothing here.
const conditionAllergens = {Condition.coeliacDisease: Allergen.gluten};

/// Contents an eating pattern rules out ([FastContent.unknown] always: a
/// composite food without a food-list id might hold anything).
const patternExcludes = {
  EatingPattern.vegan: {FastContent.meat, FastContent.fish, FastContent.dairy, FastContent.egg, FastContent.unknown},
  EatingPattern.vegetarian: {FastContent.meat, FastContent.fish, FastContent.unknown},
  EatingPattern.pescatarian: {FastContent.meat, FastContent.unknown},
};

/// Food-list ids a vegan does not eat that are not meat, fish, dairy or egg.
const nonVeganFoods = {'honey'};

/// One person's dish rules.
class DietRules {
  const DietRules({
    this.eatingPattern,
    this.fasting,
    this.allergens = const {},
    this.conditions = const {},
    this.medicine,
  });

  /// The rules from [profile] (eating pattern, fasting, conditions) and the
  /// allergens the person avoids (food preferences). [medicine] is the
  /// medicine predicate; Nouri has no medicine rule data yet (0007: the
  /// bundled medicine list is not in), so callers pass none for now.
  factory DietRules.of(
    Profile profile, {
    Set<Allergen> allergens = const {},
    bool Function(CatalogRecipe recipe, DateTime date)? medicine,
  }) => DietRules(
    eatingPattern: profile.eatingPattern,
    fasting: profile.fasting,
    allergens: allergens,
    conditions: profile.conditions,
    medicine: medicine,
  );

  final EatingPattern? eatingPattern;
  final Fasting? fasting;

  /// Allergens the person avoids.
  final Set<Allergen> allergens;

  /// Diagnosed conditions (self-report, kept only with consent).
  final Set<Condition> conditions;

  /// Medicine rules: true when the dish is allowed on that date.
  final bool Function(CatalogRecipe recipe, DateTime date)? medicine;

  static const none = DietRules();

  /// Every allergen to keep out: the avoided ones and those a condition rules out.
  Set<Allergen> get allAllergens => {...allergens, for (final c in conditions) ?conditionAllergens[c]};

  /// The fast [date] requires, or null.
  RecipeFast? fastFor(DateTime date) => fastOn(date, fasting);

  /// Whether a recipe with these [contents] (union of `fastContents` over its
  /// lines), these food-list ids and [recipeAllergens] fits the pattern, the
  /// allergens and the conditions. The fast and the medicine rule depend on
  /// the date and are checked by the caller. [allergensMayCarry] are the
  /// allergens its label-check foods may carry (`recipeAllergensMayCarry`):
  /// the dish is refused for anyone who avoids one of them, or has a
  /// condition that rules one out, as an unknown is never taken as absent
  /// (0003). [allergensUnknown] without [allergensMayCarry] means any
  /// allergen may be there.
  bool fitsFoods({
    required Set<FastContent> contents,
    required Set<String> foods,
    required Set<Allergen> recipeAllergens,
    bool allergensUnknown = false,
    Set<Allergen>? allergensMayCarry,
  }) {
    final excluded = patternExcludes[eatingPattern];
    if (excluded != null && contents.any(excluded.contains)) return false;
    if (eatingPattern == EatingPattern.vegan && foods.any(nonVeganFoods.contains)) return false;
    final avoid = allAllergens;
    if (allergensMayCarry == null) {
      if (allergensUnknown && avoid.isNotEmpty) return false;
    } else if (allergensMayCarry.any(avoid.contains)) {
      return false;
    }
    return !recipeAllergens.any(avoid.contains);
  }
}

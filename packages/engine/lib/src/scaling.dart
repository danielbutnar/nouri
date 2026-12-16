// OWNER: plan_recipe feature agent.
import 'models/amount.dart';
import 'models/member.dart';
import 'models/recipe.dart';

/// The fewest servings a recipe can be scaled to.
const minServings = 1;

/// The most servings a recipe can be scaled to (one large pot).
const maxServings = 8;

/// [recipe] rewritten for [servings] portions: every ingredient amount and
/// gram weight scales; steps stay the same.
///
/// Throws an [ArgumentError] when [servings] is not a positive finite number,
/// or when the recipe itself is written for no servings.
Recipe scaleRecipe(Recipe recipe, double servings) {
  if (!servings.isFinite || servings <= 0) {
    throw ArgumentError.value(servings, 'servings', 'Must be more than 0');
  }
  if (!recipe.servings.isFinite || recipe.servings <= 0) {
    throw ArgumentError.value(recipe.servings, 'recipe.servings', 'The recipe must be written for more than 0');
  }
  final factor = servings / recipe.servings;
  return Recipe(
    dishId: recipe.dishId,
    servings: servings,
    ingredients: [
      for (final i in recipe.ingredients)
        Ingredient(
          id: i.id,
          name: i.name,
          nameEn: i.nameEn,
          amount: i.amount * factor,
          grams: i.grams * factor,
          atHome: i.atHome,
          food: i.food,
        ),
    ],
    steps: recipe.steps,
    alsoContains: recipe.alsoContains,
  );
}

/// Total portions in a shared pot, for example 1,5 + 1 + 0,5 = 3.
double potPortions(Iterable<Member> members) => members.fold(0, (sum, m) => sum + m.portions);

/// Whole servings to cook so everyone in the pot gets their share: the pot
/// rounded up, kept within [minServings] and [maxServings].
int servingsForPot(Iterable<Member> members) => potPortions(members).ceil().clamp(minServings, maxServings);

/// [servings] moved by [delta], kept within [minServings] and [maxServings].
int stepServings(int servings, int delta) => (servings + delta).clamp(minServings, maxServings);

/// How many of the recipe's ingredients are already at home.
int ingredientsAtHome(Recipe recipe) => recipe.ingredients.where((i) => i.atHome).length;

/// [amount] rounded the way a cook measures it.
///
/// Grams and millilitres: from 100 up to the nearest 10, below 100 to the
/// nearest 5 and never under 5. Countable units (pieces, spoons, cloves):
/// to the nearest half, never under ½. Zero stays zero.
Amount kitchenAmount(Amount amount) {
  final q = amount.value;
  if (q == 0) return amount;
  final rounded = switch (amount.unit) {
    Unit.g || Unit.ml => q >= 100 ? (q / 10).round() * 10.0 : ((q / 5).round() * 5.0).clamp(5.0, double.infinity),
    _ => ((q * 2).round() / 2).clamp(0.5, double.infinity),
  };
  return Amount(rounded.toDouble(), amount.unit);
}

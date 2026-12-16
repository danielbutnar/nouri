import 'amount.dart';

/// One ingredient line of a recipe.
class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.nameEn,
    required this.amount,
    required this.grams,
    this.atHome = false,
  });

  /// Shopping id this ingredient maps to, for example `ceapa`.
  final String id;

  /// Romanian name, for example "Fasole albă fiartă".
  final String name;

  /// English gloss shown under it, for example "cooked white beans". May be empty.
  final String nameEn;

  /// The amount as a cook measures it (600 g, 2 pieces, 2 tbsp).
  final Amount amount;

  /// The same amount in grams (or millilitres for liquids), for scaling and shopping.
  final double grams;

  /// Already in the pantry, so the shopping list subtracts it.
  final bool atHome;
}

/// One method step.
class RecipeStep {
  const RecipeStep(this.text, {this.timerMinutes = 0});

  final String text;

  /// Minutes for the step's timer; 0 means no timer.
  final int timerMinutes;

  bool get hasTimer => timerMinutes > 0;
}

/// A recipe for a dish, written for [servings] portions.
class Recipe {
  const Recipe({
    required this.dishId,
    required this.servings,
    required this.ingredients,
    required this.steps,
  });

  final String dishId;
  final double servings;
  final List<Ingredient> ingredients;
  final List<RecipeStep> steps;
}

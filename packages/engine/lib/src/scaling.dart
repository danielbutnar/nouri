// OWNER: plan_recipe feature agent. Stub: replace the bodies, keep the file.
import 'models/member.dart';
import 'models/recipe.dart';

/// [recipe] rewritten for [servings] portions: every ingredient amount and
/// gram weight scales; steps stay the same.
Recipe scaleRecipe(Recipe recipe, double servings) =>
    throw UnimplementedError('TODO(plan_recipe): scaleRecipe');

/// Total portions in a shared pot, for example 1,5 + 1 + 0,5 = 3.
double potPortions(Iterable<Member> members) =>
    throw UnimplementedError('TODO(plan_recipe): potPortions');

/// Nouri's engine: pure Dart, deterministic, no Flutter and no network.
///
/// It owns every number the app shows (0005). Screens read models from here
/// and ask these functions for portions, scaling, shopping and plans.
library;

export 'src/models/amount.dart';
export 'src/models/dish.dart';
export 'src/models/member.dart';
export 'src/models/plan.dart';
export 'src/models/recipe.dart';
export 'src/models/shopping.dart';
export 'src/behaviour.dart';
export 'src/dates.dart';
export 'src/food/allergens.dart';
export 'src/food/food_table.dart';
export 'src/food/preferences.dart';
export 'src/food/taxonomy.dart';
export 'src/household.dart';
export 'src/hydration.dart';
export 'src/plan.dart';
export 'src/planner/model.dart';
export 'src/planner/planner.dart';
export 'src/planner/seed.dart';
export 'src/portions.dart';
export 'src/prices.dart';
export 'src/recipes/catalog.dart';
export 'src/recipes/computed_tags.dart';
export 'src/recipes/diet_rules.dart';
export 'src/recipes/eaters.dart';
export 'src/recipes/fasting.dart';
export 'src/recipes/facts.dart';
export 'src/recipes/library.dart';
export 'src/recipes/recipe_pack.dart';
export 'src/recipes/shop_classes.dart';
export 'src/scaling.dart';
export 'src/shopping.dart';
export 'src/reminders.dart';
export 'src/ai/ai.dart';
export 'src/safety/red_flags.dart';
export 'src/cut_down/cut_down.dart';
export 'src/profile/gates.dart';
export 'src/profile/profile.dart';
export 'src/profile/scoff.dart';
export 'src/conditions/conditions.dart';
export 'src/learn/learn.dart';
export 'src/learn/topics.dart';
export 'src/pathway/adherence.dart';
export 'src/pathway/baseline.dart';
export 'src/pathway/eating_log.dart';
export 'src/pathway/gates.dart';
export 'src/pathway/goal.dart';
export 'src/pathway/ladder.dart';
export 'src/pathway/lapse.dart';
export 'src/pathway/mirror.dart';
export 'src/pathway/pathway.dart';
export 'src/pathway/plan_hints.dart';
export 'src/pathway/review.dart';

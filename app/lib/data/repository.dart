// What the screens read dishes, recipes and seed content from. Two kinds:
//
// - the catalogue repository (catalog.dart): the family build, on the real
//   recipe catalogue (0008), the food table (0006) and the planner (0013);
// - the demo repository (demo_repository.dart): mockup A's example dishes,
//   for tests, goldens and the demo build (`NOURI_DEMO`).
//
// State: Riverpod. One choice for the whole app because providers are
// compile-time safe, need no BuildContext (go_router redirects and tests can
// read them), and tests swap any of them with `overrides`. No code
// generation, so feature agents can work in parallel without a build_runner
// step.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/plan_recipe/food_detail_state.dart';
import 'catalog.dart';
import 'demo_mode.dart';
import 'demo_repository.dart';

abstract class NouriRepository {
  /// Every dish Nouri can plan, by id.
  Map<String, Dish> get dishes;

  /// Every recipe, by dish id.
  Map<String, Recipe> get recipes;

  /// The dish [id].
  Dish dish(String id);

  /// The real recipe catalogue; null in the demo (which plans from a fixed
  /// weekly rotation and shops from an example list).
  RecipeLibrary? get library => null;

  /// Bowl sizes for photo logging. Factors are provisional (portions.dart).
  List<Portion> get bowls => standardBowls;

  /// The seed household (demo build only; the family build starts with just
  /// the person).
  List<Member> get members => const [];

  /// The example shopping list of the demo; empty on real data, where the
  /// list is summed from the planned recipes.
  List<ShoppingLine> get shoppingLines => const [];

  /// A new plan runs this many days from today.
  int get planLength => 7;
}

/// Bowl sizes for photo logging. Factors are provisional (portions.dart).
const standardBowls = [
  Portion(id: 'small', volumeMl: 250, factor: 0.7),
  Portion(id: 'usual', volumeMl: 400, factor: 1),
  Portion(id: 'large', volumeMl: 550, factor: 1.3),
];

/// The repository in use: the demo in the demo build (and in tests that ask
/// for it), otherwise the real catalogue. The app shows its loading screen
/// until the catalogue is in (appDataProvider), so screens never see the
/// demo's dishes in the family build, not even for a frame.
final repositoryProvider = Provider<NouriRepository>((ref) {
  if (ref.watch(demoContentProvider)) return DemoRepository();
  final library = ref.watch(recipeLibraryProvider);
  if (library == null) throw StateError('The recipe catalogue is not loaded yet');
  // The person's own food values (0006 point 1) win in every dish range
  // they see: Plan, Today, the recipe.
  return CatalogRepository(library, overrides: ref.watch(foodOverridesProvider));
});

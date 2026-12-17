import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../food_prefs/food_copy.dart';
import '../food_prefs/food_prefs_state.dart';
import 'plan_copy.dart';
import 'recipe_format.dart';
import 'recipe_state.dart';
import 'widgets/recipe_parts.dart';
import 'widgets/recipe_source.dart';
import 'widgets/recipe_tags.dart';

/// A recipe: picture, facts, the household pot, ingredients scaled to the
/// chosen servings, the method, and Start cooking.
class RecipeScreen extends ConsumerWidget {
  const RecipeScreen({super.key, required this.dishId});

  final String dishId;

  /// The bottom bar: 8 px above a 48 px button, then the home-indicator area.
  static const _barHeight = 88.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(hasRecipeProvider(dishId))) return const MissingRecipePage();
    final repository = ref.watch(repositoryProvider);
    final library = repository.library;
    final dish = repository.dish(dishId);
    final recipe = ref.watch(scaledRecipeProvider(dishId));
    final ro = ref.watch(romanianProvider);
    final eyebrow = dish.isExample
        ? (ro ? 'Rețetă de exemplu · din planul tău' : 'Example recipe · from your plan')
        : (library?.isPrivate(dishId) ?? false)
        ? (ro ? 'Rețetă privată · doar pe acest telefon' : 'Private recipe · on this phone only')
        : (ro ? 'Rețetă · din planul tău' : 'Recipe · from your plan');
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            bottom: _barHeight,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(height: 360, child: Illustration.id(dish.picture)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: NouriSpace.x8,
                    children: [
                      Eyebrow(eyebrow),
                      Semantics(header: true, child: Text(dish.name, style: NouriText.display)),
                      // The recipe's own Romanian subtitle in Romanian (the
                      // dish card carries the English one).
                      Text(
                        dish.subtitleFor(romanian: ro),
                        style: NouriText.body.copyWith(color: NouriColors.textSecondary),
                      ),
                      if (library?.recipes[dishId] case final catalogued?)
                        Text(
                          ro
                              ? '${qualityLabel(catalogued.quality, romanian: true)} · din ${catalogued.source.name}'
                              : '${qualityLabel(catalogued.quality)} · from ${catalogued.source.name}',
                          style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                        ),
                    ],
                  ),
                ),
                _PreferenceNote(dishId: dishId),
                if (library?.recipes.containsKey(dishId) ?? false)
                  if (library!.labelCheckNote(dishId, romanian: ro) case final note?) _LabelCheckNote(note),
                Padding(
                  padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
                  // The person's own food values win for them (0006 point 1):
                  // the repository's dishes already use them.
                  child: RecipeFacts(dish: dish),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
                  child: HouseholdPotButton(dishId: dishId),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x32, NouriSpace.gutter, 0),
                  child: _IngredientsHeader(dishId: dishId, recipe: recipe),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x8, NouriSpace.gutter, 0),
                  child: Column(
                    children: [
                      for (final (index, i) in recipe.ingredients.indexed)
                        IngredientRow(
                          ingredient: i,
                          romanian: ro,
                          onOpenFood: switch (library?.recipes[dishId]?.ingredients) {
                            final lines? when index < lines.length => () => context.push(
                              Routes.recipeFood(dishId, lines[index].food),
                            ),
                            _ => null,
                          },
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x32, NouriSpace.gutter, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(header: true, child: Text(ro ? 'Mod de preparare' : 'Method', style: NouriText.title)),
                      const SizedBox(height: NouriSpace.x8),
                      for (final (index, step) in recipe.steps.indexed) MethodStep(number: index + 1, step: step),
                    ],
                  ),
                ),
                if (library != null && library.recipes.containsKey(dishId))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x32, NouriSpace.gutter, 0),
                    child: RecipeTagsSection(library: library, recipeId: dishId),
                  ),
                if (library != null && library.recipes.containsKey(dishId))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x32, NouriSpace.gutter, 0),
                    child: RecipeSourceSection(library: library, recipeId: dishId),
                  ),
                const SizedBox(height: NouriSpace.x32),
              ],
            ),
          ),
          Positioned(
            top: NouriInsets.top(context) + NouriSpace.x8,
            left: NouriSpace.gutter,
            child: NouriIconButton(
              icon: NouriIcons.back,
              semanticLabel: 'Back',
              style: NouriIconButtonStyle.floating,
              onPressed: () => context.canPop() ? context.pop() : context.go(Routes.plan),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _barHeight,
            child: Container(
              padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x8, NouriSpace.gutter, 0),
              decoration: const BoxDecoration(
                color: NouriColors.paper,
                border: Border(top: BorderSide(color: NouriColors.lineRule)),
              ),
              alignment: Alignment.topCenter,
              child: NouriButton(
                label: ro ? 'Începe să gătești' : 'Start cooking',
                size: NouriButtonSize.medium,
                trailingIcon: NouriIcons.arrowRight,
                expand: true,
                onPressed: () => context.push(Routes.cook(dishId)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Ingredients", how many are at home, and the servings stepper.
class _IngredientsHeader extends ConsumerWidget {
  const _IngredientsHeader({required this.dishId, required this.recipe});

  final String dishId;
  final Recipe recipe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servings = ref.watch(servingsProvider(dishId));
    final ro = ref.watch(romanianProvider);
    final controller = ref.read(servingsProvider(dishId).notifier);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: NouriSpace.x12,
      children: [
        // Flexible so the count wraps, not overflows, on a narrow phone.
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: NouriSpace.x2,
            children: [
              Semantics(header: true, child: Text(ro ? 'Ingrediente' : 'Ingredients', style: NouriText.title)),
              Text(
                ro
                    ? '${ingredientsAtHome(recipe)} din ${recipe.ingredients.length} sunt deja acasă'
                    : '${ingredientsAtHome(recipe)} of ${recipe.ingredients.length} already at home',
                style: NouriText.caption.copyWith(color: NouriColors.textMuted),
              ),
            ],
          ),
        ),
        NouriStepper(
          style: StepperStyle.pill,
          value: servingsLabel(servings),
          valueWidth: 76,
          decrementLabel: 'Fewer servings',
          incrementLabel: 'More servings',
          onDecrement: servings > minServings ? controller.less : null,
          onIncrement: servings < maxServings ? controller.more : null,
        ),
      ],
    );
  }
}

/// When the dish has something the person avoids or dislikes (it can still
/// be opened from a link or the log): which food, and that Nouri won't
/// plan it. Plain words, no warning colour for a dislike (0012).
class _PreferenceNote extends ConsumerWidget {
  const _PreferenceNote({required this.dishId});

  final String dishId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final check = ref.watch(dishFitProvider)[dishId];
    if (check == null || check.isOk) return const SizedBox.shrink();
    final taxonomy = ref.watch(foodTaxonomyProvider);
    final hit = check.hits.first;
    final name = taxonomy[hit.foodId].nameRo.toLowerCase();
    final avoided = check.fit == Fit.avoided;
    final why = switch (hit.resolved) {
      ResolvedChoice(fromAllergen: final allergen?, :final reason) =>
        ' (${allergen.shortName.toLowerCase()}, ${reasonLabels[reason]!.toLowerCase()})',
      ResolvedChoice(:final reason?) => ' (${reasonLabels[reason]!.toLowerCase()})',
      _ => '',
    };
    final text = avoided
        ? "Has $name, which you avoid$why. Nouri won't plan it."
        : "Has $name, which you'd rather not eat. Nouri won't suggest it.";
    return Padding(
      padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: NouriColors.fillMuted,
          borderRadius: BorderRadius.circular(NouriRadius.medium),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.x16, NouriSpace.x12, NouriSpace.x8, NouriSpace.x4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text, style: NouriText.caption.copyWith(color: NouriColors.textNote)),
              Align(
                alignment: Alignment.centerRight,
                child: NouriPill(
                  label: const Text('Food preferences'),
                  style: NouriPillStyle.outline,
                  onPressed: () => context.push(avoided ? Routes.foodAvoid : Routes.food),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Which foods of the dish carry allergens that differ by brand (a stock
/// cube, a sausage, bread), so the cook checks their pack labels; the
/// engine writes the text ([RecipeLibrary.labelCheckNote]). Shown to
/// everyone who opens the recipe, since the person cooking for an allergic
/// guest may not be the one whose profile lists the allergen (0003: an
/// unknown allergen is never taken as absent). Plain words in the note
/// colour, no warning colour (0012): it is a check, not an alarm.
class _LabelCheckNote extends StatelessWidget {
  const _LabelCheckNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: NouriColors.fillMuted,
          borderRadius: BorderRadius.circular(NouriRadius.medium),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16, vertical: NouriSpace.x12),
          child: Text(text, style: NouriText.caption.copyWith(color: NouriColors.textNote)),
        ),
      ),
    );
  }
}

/// A recipe link or stored id that names a recipe Nouri no longer has: say
/// so, with the way back, instead of failing.
class MissingRecipePage extends ConsumerWidget {
  const MissingRecipePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ro = ref.watch(romanianProvider);
    return NouriBackPage(
      eyebrow: ro ? 'Rețetă' : 'Recipe',
      title: ro ? 'Această rețetă nu mai e în Nouri' : 'This recipe is no longer in Nouri',
      onBack: () => context.canPop() ? context.pop() : context.go(Routes.plan),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x12, NouriSpace.gutter, 0),
          child: Text(
            ro
                ? 'Poate a ieșit din catalog sau era o rețetă privată care nu mai e pe acest telefon. '
                      'Planul tău alege alt fel.'
                : 'It may have left the catalogue, or it was a private recipe that is no longer on this phone. '
                      'Your plan picks another dish.',
            style: NouriText.body.copyWith(color: NouriColors.textSecondary),
          ),
        ),
      ],
    );
  }
}

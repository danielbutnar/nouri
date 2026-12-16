import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../../router.dart';
import 'recipe_format.dart';
import 'recipe_state.dart';
import 'widgets/recipe_parts.dart';

/// A recipe: picture, facts, the household pot, ingredients scaled to the
/// chosen servings, the method, and Start cooking.
class RecipeScreen extends ConsumerWidget {
  const RecipeScreen({super.key, required this.dishId});

  final String dishId;

  /// The bottom bar: 8 px above a 48 px button, then the home-indicator area.
  static const _barHeight = 88.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dish = ref.watch(repositoryProvider).dish(dishId);
    final recipe = ref.watch(scaledRecipeProvider(dishId));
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
                      const Eyebrow('Recipe · from your plan'),
                      Semantics(header: true, child: Text(dish.name, style: NouriText.display)),
                      Text(dish.subtitle, style: NouriText.body.copyWith(color: NouriColors.textSecondary)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
                  child: RecipeFacts(dish: dish),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
                  child: HouseholdPotButton(),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x32, NouriSpace.gutter, 0),
                  child: _IngredientsHeader(dishId: dishId, recipe: recipe),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x8, NouriSpace.gutter, 0),
                  child: Column(children: [for (final i in recipe.ingredients) IngredientRow(ingredient: i)]),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x32, NouriSpace.gutter, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(header: true, child: Text('Method', style: NouriText.title)),
                      const SizedBox(height: NouriSpace.x8),
                      for (final (index, step) in recipe.steps.indexed) MethodStep(number: index + 1, step: step),
                    ],
                  ),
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
                label: 'Start cooking',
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
              Semantics(header: true, child: Text('Ingredients', style: NouriText.title)),
              Text(
                '${ingredientsAtHome(recipe)} of ${recipe.ingredients.length} already at home',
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

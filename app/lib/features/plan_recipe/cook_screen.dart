import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../today_log/today_log_state.dart';
import 'recipe_format.dart';
import 'recipe_screen.dart';
import 'recipe_state.dart';
import 'widgets/cook_parts.dart';

/// Cooking mode: one step at a time, large, with its timer and what comes next.
class CookScreen extends ConsumerWidget {
  const CookScreen({super.key, required this.dishId});

  final String dishId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(hasRecipeProvider(dishId))) return const MissingRecipePage();
    final dish = ref.watch(repositoryProvider).dish(dishId);
    final steps = ref.watch(recipeProvider(dishId)).steps;
    final servings = ref.watch(servingsProvider(dishId));
    final cook = ref.watch(cookProvider(dishId));
    final controller = ref.read(cookProvider(dishId).notifier);
    final step = steps[cook.step];
    final isLast = cook.step == steps.length - 1;
    void close() => context.canPop() ? context.pop() : context.go(Routes.recipe(dishId));

    return Scaffold(
      backgroundColor: NouriColors.paperRaised,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: NouriInsets.top(context)),
          SizedBox(
            height: 56,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  NouriIconButton(icon: NouriIcons.close, semanticLabel: 'Close cooking mode', onPressed: close),
                  Eyebrow('Step ${cook.step + 1} of ${steps.length}'),
                  const SizedBox(width: NouriSize.touch),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
            child: StepProgress(total: steps.length, current: cook.step),
          ),
          // The step, its timer and what comes next scroll on short phones;
          // Back and Next always stay in reach.
          Expanded(
            child: _FillOrScroll(
              children: [
                Container(
                  height: 216,
                  margin: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, 0),
                  child: Illustration.id(dish.picture, borderRadius: BorderRadius.circular(NouriRadius.card)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: NouriSpace.x16,
                    children: [
                      Eyebrow('${dish.name} · ${servingsLabel(servings)}'),
                      Semantics(liveRegion: true, child: Text(step.text, style: NouriText.displayStep)),
                      if (step.hasTimer)
                        StepTimerButton(
                          minutes: step.timerMinutes,
                          left: cook.timerLeft,
                          onPressed: controller.toggleTimer,
                        ),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, 0, NouriSpace.gutter, NouriSpace.x16),
                  child: UpNextCard(
                    label: isLast ? 'Last step' : 'Up next · step ${cook.step + 2}',
                    text: isLast
                        ? "Serve it. Nouri puts ${ref.watch(mainSlotProvider) == MealSlot.lunch ? 'lunch' : 'dinner'} "
                              "on today's card when you tap Done."
                        : steps[cook.step + 1].text,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(NouriSpace.gutter, 0, NouriSpace.gutter, NouriInsets.bottom(context)),
            child: Row(
              spacing: NouriSpace.x12,
              children: [
                if (cook.step > 0)
                  SizedBox(
                    width: 120,
                    child: NouriButton(
                      label: 'Back',
                      variant: NouriButtonVariant.secondary,
                      expand: true,
                      onPressed: controller.back,
                    ),
                  ),
                Expanded(
                  child: isLast
                      ? NouriButton(
                          label: 'Done cooking',
                          variant: NouriButtonVariant.olive,
                          expand: true,
                          // The cook's tap logs dinner as a side effect, the
                          // lowest-effort rung (research/behaviour/02 S2), at
                          // the person's own bowl, and says so (audit R2).
                          onPressed: () {
                            ref.read(todayProvider.notifier).logDinnerFromCooking(dishId);
                            close();
                          },
                        )
                      : NouriButton(label: 'Next step', expand: true, onPressed: controller.next),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// [children] in a column at least as tall as the space given, so a
/// [Spacer] among them pushes the rest down; it scrolls when they need more.
class _FillOrScroll extends StatelessWidget {
  const _FillOrScroll({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ),
      ),
    );
  }
}

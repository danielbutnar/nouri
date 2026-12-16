import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../plan_recipe/recipe_format.dart';
import 'log_demo.dart';
import 'today_log_state.dart';
import 'widgets/dinner_hero.dart';
import 'widgets/meal_cards.dart';
import 'widgets/tell_nouri_bar.dart';
import 'widgets/week_cards.dart';

/// Today: tonight's dinner, what was eaten earlier, the week, and the
/// "Tell Nouri" bar (mockup A, Today).
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(repositoryProvider);
    final state = ref.watch(todayProvider);
    final today = ref.read(todayProvider.notifier);
    final dinner = repository.dish(ref.watch(tonightProvider).dishId);
    final pot = formatDecimal(potPortions(repository.members));

    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.zero,
          children: [
            ScreenHeader(
              eyebrow: formatLongDate(repository.today),
              title: 'Today',
              trailing: state.paused
                  ? null
                  : NouriPill(
                      label: const Text('Not today'),
                      textStyle: NouriText.labelQuiet,
                      onPressed: () {
                        today.pause();
                        ref
                            .read(toastProvider.notifier)
                            .show('No prompts today. Nouri is back tomorrow morning.', bottom: ToastOffset.today);
                      },
                    ),
            ),
            if (state.paused)
              Padding(
                padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
                child: PausedNotice(onUndo: today.unpause),
              ),
            const SizedBox(height: NouriSpace.x24),
            DinnerHero(
              picture: dinner.picture,
              name: dinner.name,
              meta: '${dishMeta(dinner)} · pot for $pot',
              onTap: () => context.push(Routes.recipe(dinner.id)),
            ),
            _Section(
              title: 'Earlier today',
              note: 'Tap a meal for details',
              children: [
                const _Breakfast(),
                const _Lunch(),
                if (state.extras.isNotEmpty) ExtrasCard(items: state.extras),
              ],
            ),
            _Section(
              title: 'This week',
              children: [
                const GoodDaysCard(week: LogDemo.week),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: NouriSpace.x12,
                    children: [
                      Expanded(
                        child: WaterCard(
                          glasses: state.water,
                          goal: LogDemo.waterGoal,
                          onLess: () => today.addWater(-1),
                          onMore: () => today.addWater(1),
                        ),
                      ),
                      const Expanded(
                        child: ActivityCard(steps: LogDemo.steps, note: LogDemo.activityNote),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 96),
          ],
        ),
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 72,
          child: IgnorePointer(
            child: DecoratedBox(decoration: BoxDecoration(gradient: NouriColors.paperFade)),
          ),
        ),
        Positioned(
          left: NouriSpace.gutter,
          right: NouriSpace.gutter,
          bottom: NouriSpace.x16,
          child: TellNouriBar(onTap: () => context.push(Routes.chat)),
        ),
      ],
    );
  }
}

/// A titled group of cards (CSS `padding: 32px 20px 0; gap: 12px`).
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children, this.note});

  final String title;
  final String? note;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x32, NouriSpace.gutter, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x12,
        children: [
          SectionHeader(title, note: note),
          ...children,
        ],
      ),
    );
  }
}

class _Breakfast extends ConsumerWidget {
  const _Breakfast();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(repositoryProvider);
    final dish = repository.dish(LogDemo.breakfastDishId);
    final ranges = rangesForPortion(dish, repository.bowls.firstWhere((b) => b.id == 'usual'));
    return MealCard(
      picture: dish.picture,
      eyebrow: 'Breakfast · ${LogDemo.breakfastTime}',
      name: dish.name,
      meta: 'From your usuals',
      expanded: ref.watch(todayProvider.select((s) => s.expanded == TodayMeal.breakfast)),
      onToggle: () => ref.read(todayProvider.notifier).toggle(TodayMeal.breakfast),
      details: RangeDetails(
        kcal: rangeText(ranges.kcal, 'kcal'),
        protein: rangeText(ranges.proteinGrams, 'g protein'),
        note: 'Ranges from your meal card. Bowls vary, so Nouri never pretends to be exact.',
      ),
    );
  }
}

class _Lunch extends ConsumerWidget {
  const _Lunch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lunch = ref.watch(todayProvider.select((s) => s.lunch));
    if (lunch == null) {
      return EmptyMealCard(eyebrow: 'Lunch', onAdd: () => context.go(Routes.add(Routes.today)));
    }
    final dish = ref.watch(repositoryProvider).dish(lunch.dishId);
    final ranges = rangesForPortion(dish, lunch.portion);
    return MealCard(
      picture: dish.picture,
      eyebrow: 'Lunch',
      tag: 'Just added',
      name: lunch.name,
      meta: '${bowlName(lunch.portion)} · from your photo · ${LogDemo.lunchTime}',
      expanded: ref.watch(todayProvider.select((s) => s.expanded == TodayMeal.lunch)),
      onToggle: () => ref.read(todayProvider.notifier).toggle(TodayMeal.lunch),
      details: RangeDetails(
        kcal: rangeText(ranges.kcal, 'kcal'),
        protein: rangeText(ranges.proteinGrams, 'g protein'),
        note: 'From the ciorbă card, scaled to your bowl.',
      ),
    );
  }
}

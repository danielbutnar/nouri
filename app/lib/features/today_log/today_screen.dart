import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../data/demo_repository.dart';
import '../../data/storage/records.dart';
import '../../design/design.dart';
import '../../router.dart';
import '../chat_me/widgets/sheets.dart';
import '../onboarding/profile_state.dart';
import '../plan_recipe/recipe_format.dart';
import '../reminders/reminder_banner.dart';
import '../reminders/reminders_state.dart';
import '../chat_me/chat_state.dart';
import '../chat_me/household_state.dart';
import '../chat_me/safety_state.dart';
import '../cut_down/cut_down_card.dart';
import '../cut_down/cut_down_state.dart';
import 'day_notes_state.dart';
import 'log_demo.dart';
import 'today_log_state.dart';
import 'water_copy.dart';
import 'water_state.dart';
import 'widgets/day_parts.dart';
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
    final tonight = ref.watch(tonightProvider);
    final dinner = tonight == null ? null : repository.dish(tonight.dishId);
    final pot = potText(ref.watch(householdProvider));
    // While the capture reminder shows, its own "Not today" is the one way
    // out (0012 §5 lists it among the reminder's actions): the header's
    // would be a second button doing the same, read twice by a screen
    // reader (audit pre-pass round 2).
    final reminder = ref.watch(reminderScheduleProvider).active(ref.read(clockProvider)());
    final captureReminder = reminder != null && reminder.winBack == null && !reminder.isCue;

    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.zero,
          children: [
            ScreenHeader(
              eyebrow: formatLongDate(state.date),
              title: 'Today',
              trailing: state.paused || captureReminder
                  ? null
                  : NouriPill(
                      label: const Text('Not today'),
                      textStyle: NouriText.labelQuiet,
                      onPressed: () {
                        ref.read(reminderRecordProvider.notifier).notToday();
                        ref
                            .read(toastProvider.notifier)
                            .show('Logged as a rest day. No prompts until tomorrow.', bottom: ToastOffset.today);
                      },
                    ),
            ),
            if (state.paused)
              Padding(
                padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
                // "Not today" is a rest day (with an optional rating) and
                // can be undone; a pause after the emergency screen asks
                // nothing and has no Undo: one stray tap must never bring
                // today's prompts back after a 112 stop (0003 part 2, 0012
                // §3; audit pre-pass round 2).
                child: ref.watch(restDayProvider)
                    ? RestDayNotice(onUndo: ref.read(reminderRecordProvider.notifier).undoNotToday)
                    : PausedNotice(safetyPause: ref.watch(safetyPauseRecordProvider) != null),
              ),
            // A reminder that is due shows here while there is no server to
            // send notifications (0012 "Delivery").
            const ReminderBanner(),
            if (ref.watch(welcomeBackProvider) != null)
              const Padding(
                padding: EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
                child: WelcomeBackCard(),
              ),
            if (ref.watch(weeklyReviewProvider) case final review?)
              Padding(
                padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x16, NouriSpace.gutter, 0),
                child: WeeklyReviewCard(review: review),
              ),
            const SizedBox(height: NouriSpace.x24),
            if (dinner == null)
              const _OpenDinner()
            else
              DinnerHero(
                picture: dinner.picture,
                name: dinner.name,
                meta: '${dishMeta(dinner)} · $pot',
                example: dinner.isExample,
                onTap: () => context.push(Routes.recipe(dinner.id)),
              ),
            if (dinner?.isExample ?? false)
              Padding(
                padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x8, NouriSpace.gutter, 0),
                child: Text(
                  "Nouri's own checked recipes are still being written; until then its meals are examples.",
                  style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                ),
              ),
            _Section(
              title: 'Earlier today',
              note: state.breakfast != null || state.lunch != null || state.dinner != null
                  ? 'Tap a meal for details'
                  : null,
              children: [
                if (state.breakfast != null) const _Breakfast(),
                if (state.lunch != null || !state.lunchSkipped) const _Lunch(),
                if (state.dinner != null) const _Dinner(),
                if (state.extras.isNotEmpty) ExtrasCard(items: state.extras),
                if (state.breakfast == null && state.lunch == null && state.lunchSkipped && state.dinner == null)
                  if (state.extras.isEmpty)
                    Text(
                      'Nothing here today. Add a meal any time.',
                      style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                    ),
                const _YesterdayLink(),
              ],
            ),
            _Section(
              title: 'This week',
              children: [
                WeekCard(week: ref.watch(weekMarksProvider), gated: ref.watch(completenessGateProvider)),
                const _Water(),
                const HabitCard(),
                // Only with a goal, so Today is unchanged without one.
                if (ref.watch(hasCutDownGoalProvider)) const CutDownCard(),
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
          child: TellNouriBar(onTap: () => context.push(Routes.chat), typing: ref.watch(chatTypingProvider)),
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

/// When food preferences rule out every dinner Nouri knows: say so kindly
/// and offer the way to the preferences, never a refused dish.
class _OpenDinner extends StatelessWidget {
  const _OpenDinner();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
    child: NouriDashedCard(
      padding: const EdgeInsets.all(NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: NouriSpace.x8,
        children: [
          const Eyebrow('Tonight · dinner'),
          Text('Dinner is still open', style: NouriText.title),
          Text(
            "None of Nouri's dinners fit your food preferences yet. More recipes are coming.",
            style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
          ),
          NouriButton(
            label: 'Food preferences',
            variant: NouriButtonVariant.secondary,
            size: NouriButtonSize.small,
            onPressed: () => context.push(Routes.food),
          ),
        ],
      ),
    ),
  );
}

/// Water in the week grid: today's drinks against the engine's range.
class _Water extends ConsumerWidget {
  const _Water();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ml = ref.watch(todayWaterProvider);
    final size = ref.watch(waterLogProvider.select((log) => log.size));
    final target = ref.watch(fluidTargetProvider);
    final water = ref.read(waterLogProvider.notifier);
    return WaterCard(
      count: drinkCount(ml, size),
      unit: cardUnit(target, ml, size),
      drops: cardDrops(target, size),
      filled: drinksOf(ml, size).floor(),
      noun: drinkNoun(size, 1),
      onLess: ml > 0 ? water.removeOne : null,
      onMore: ml < maxLoggedDayMl ? water.addOne : null,
      onOpen: () => context.push(Routes.water),
    );
  }
}

class _Breakfast extends ConsumerWidget {
  const _Breakfast();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final breakfast = ref.watch(todayProvider.select((s) => s.breakfast))!;
    final dish = ref.watch(repositoryProvider).dish(breakfast.dishId);
    return MealCard(
      picture: dish.picture,
      eyebrow: 'Breakfast · ${breakfast.time}',
      name: breakfast.name,
      meta: 'From your usuals',
      expanded: ref.watch(todayProvider.select((s) => s.expanded == TodayMeal.breakfast)),
      onToggle: () => ref.read(todayProvider.notifier).toggle(TodayMeal.breakfast),
      details: MealDetails(
        onMoreThanPlanned: () => showNouriSheet(context, const LapseSheet()),
        child: RangeDetails(
          ranges: sourcedRangesForPortion(dish, breakfast.portion),
          numbersShown: ref.watch(numbersShownProvider),
          note: 'Ranges from your meal card. Bowls vary, so Nouri never pretends to be exact.',
        ),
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
      return EmptyMealCard(
        eyebrow: 'Lunch',
        onPhoto: () {
          ref.read(photoLogProvider.notifier).reset();
          context.push(Routes.camera);
        },
        onAdd: () => context.go(Routes.add(Routes.today)),
        onSkip: ref.read(todayProvider.notifier).skipLunch,
      );
    }
    final dish = ref.watch(repositoryProvider).dish(lunch.dishId);
    return MealCard(
      picture: dish.picture,
      eyebrow: 'Lunch',
      tag: 'Just added',
      name: lunch.name,
      meta: '${bowlName(lunch.portion)} · from your photo · ${lunch.time}',
      expanded: ref.watch(todayProvider.select((s) => s.expanded == TodayMeal.lunch)),
      onToggle: () => ref.read(todayProvider.notifier).toggle(TodayMeal.lunch),
      details: MealDetails(
        onMoreThanPlanned: () => showNouriSheet(context, const LapseSheet()),
        child: RangeDetails(
          ranges: sourcedRangesForPortion(dish, lunch.portion),
          numbersShown: ref.watch(numbersShownProvider),
          note: 'From the ciorbă card, scaled to your bowl.',
        ),
      ),
    );
  }
}

class _Dinner extends ConsumerWidget {
  const _Dinner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dinner = ref.watch(todayProvider.select((s) => s.dinner))!;
    final dish = ref.watch(repositoryProvider).dish(dinner.dishId);
    return MealCard(
      picture: dish.picture,
      eyebrow: 'Dinner · ${dinner.time}',
      name: dinner.name,
      meta: cooksForOthers(ref.watch(householdProvider))
          ? 'Your share of the pot · from cooking'
          : 'Your portion · from cooking',
      expanded: ref.watch(todayProvider.select((s) => s.expanded == TodayMeal.dinner)),
      onToggle: () => ref.read(todayProvider.notifier).toggle(TodayMeal.dinner),
      details: MealDetails(
        onMoreThanPlanned: () => showNouriSheet(context, const LapseSheet()),
        child: RangeDetails(
          ranges: sourcedRangesForPortion(dish, dinner.portion),
          numbersShown: ref.watch(numbersShownProvider),
          note: cooksForOthers(ref.watch(householdProvider))
              ? 'Your usual share of the pot. Bowls vary, so Nouri never pretends to be exact.'
              : 'Your usual portion. Bowls vary, so Nouri never pretends to be exact.',
        ),
      ),
    );
  }
}

/// "Yesterday, roughly": the short recall, one tap away (audit A3).
class _YesterdayLink extends StatelessWidget {
  const _YesterdayLink();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: SizedBox(
      height: NouriSize.touch,
      child: NouriTap(
        onTap: () => context.push(Routes.recall),
        child: Center(
          widthFactor: 1,
          child: Text('Add yesterday, roughly', style: NouriText.label.copyWith(color: NouriColors.paprikaText)),
        ),
      ),
    ),
  );
}

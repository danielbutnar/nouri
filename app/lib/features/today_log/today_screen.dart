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
import '../plan_recipe/plan_copy.dart';
import '../plan_recipe/plan_portions.dart';
import '../plan_recipe/plan_state.dart';
import '../plan_recipe/recipe_format.dart';
import '../plan_recipe/widgets/meal_cards.dart' show MealRowCard, PlannedMeal;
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
///
/// Behaviour evidence: a day counts at 2 eating occasions, any way they are
/// logged, and each log is stamped with its own time so the count is true
/// (0012; research/behaviour/01 S1 and 02 S1; audit pre-pass FSD-4); the
/// empty meal card is one of the capture ladder's low-effort ways on
/// (02 S2, C), shown only once its slot has come, and can be skipped
/// without comment (02 S2); nothing reads as a missed task (0013 Q2). That
/// the empty card waits for its slot (audit pre-pass FSD-8) is a design
/// choice with no trial of its own. "Also on today's plan" lists only the
/// meals the person switched on in What to plan (0013 Q2: one main meal by
/// default, the rest one tap away, nothing unplanned shown as a gap).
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
    // The person's portion when the plan raised it ("1¼ portions for you").
    final ownPortion = tonight == null
        ? null
        : ownPortionText(tonight, ref.watch(planEatersProvider), romanian: ref.watch(romanianProvider));

    return _ListUnderBar(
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
              _OpenDinner(
                why: ref.watch(tonightOpenProvider) ?? TonightOpen.nothingFits,
                slot: ref.watch(mainSlotProvider),
                romanian: ref.watch(romanianProvider),
              )
            else
              DinnerHero(
                picture: dinner.picture,
                name: dinner.name,
                meta: '${dishMeta(dinner)} · ${ownPortion ?? pot}',
                example: dinner.isExample,
                lunch: tonight!.slot == MealSlot.lunch,
                time: tonight.time,
                romanian: ref.watch(romanianProvider),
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
            // The other meals switched on in What to plan (0013 Q2).
            if (ref.watch(alsoPlannedTodayProvider) case final planned when planned.isNotEmpty)
              _Section(
                title: ref.watch(romanianProvider) ? 'Tot în planul de azi' : "Also on today's plan",
                children: [
                  for (final (:day, :meal) in planned)
                    MealRowCard(
                      key: ValueKey('today-planned-${meal.slot.name}'),
                      item: PlannedMeal(
                        meal: meal,
                        dish: repository.dish(meal.dishId),
                        leftover: false,
                        portion: ownPortionText(
                          meal,
                          ref.watch(planEatersProvider),
                          romanian: ref.watch(romanianProvider),
                        ),
                        romanian: ref.watch(romanianProvider),
                      ),
                      onOpen: () => context.push(Routes.recipe(meal.dishId)),
                      onSwap: () => context.go(Routes.swap(day, meal.slot)),
                    ),
                ],
              ),
            _Section(
              title: 'Earlier today',
              note: state.breakfast != null || state.lunch != null || state.dinner != null
                  ? 'Tap a meal for details'
                  : null,
              children: [
                if (state.breakfast != null) const _Breakfast(),
                // The empty lunch card shows once lunch has come (audit
                // pre-pass FSD-8): not at 07:00, before it.
                if (state.lunch != null ||
                    (!state.lunchSkipped && slotAt(ref.read(clockProvider)()) != MealSlot.breakfast))
                  const _Lunch(),
                if (state.dinner != null) const _Dinner(),
                if (state.extras.isNotEmpty) ExtrasCard(items: state.extras, romanian: ref.watch(romanianProvider)),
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

/// The day's list with the fade and the Tell Nouri bar floating over it
/// ([children]: the list first, then the layers above it). The list is one
/// focus traversal group, so Tab takes all of it before the bar. Without
/// the group the bar is sorted among the list's controls by where it
/// floats, and as Tab scrolls the list under it the bar comes round twice
/// (audit A11Y-14; WCAG 2.4.3 focus order).
class _ListUnderBar extends StatelessWidget {
  const _ListUnderBar({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FocusTraversalGroup(child: children.first),
        ...children.skip(1),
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

/// Today's main meal (dinner, or lunch when the person moved it, 0013 Q2) is
/// not planned: a free day, a plan that starts later, or food preferences
/// that rule out every main meal Nouri knows. Says which kindly and offers
/// the way on, never a refused dish.
class _OpenDinner extends StatelessWidget {
  const _OpenDinner({required this.why, required this.slot, this.romanian = false});

  final TonightOpen why;
  final bool romanian;

  /// The main meal's slot: dinner or lunch.
  final MealSlot slot;

  @override
  Widget build(BuildContext context) {
    final lunch = slot == MealSlot.lunch;
    final meal = slotLabel(slot).toLowerCase();
    final (title, text, button, route) = romanian
        ? _romanian(lunch)
        : switch (why) {
            TonightOpen.free => (
              lunch ? 'A free day' : 'A free evening',
              lunch
                  ? 'Nouri plans three cooking days a week, the main meal at lunch; today is an easy one: leftovers, '
                        'something simple or eating out. Want to cook? Pick a lunch.'
                  : 'Nouri plans three cooking evenings a week; tonight is an easy one: leftovers, something simple or '
                        'eating out. Want to cook? Pick a dinner.',
              'Pick a $meal',
              Routes.swap(0, slot),
            ),
            TonightOpen.laterPlan => (
              lunch ? 'No plan for today' : 'No plan for tonight',
              'Your plan starts on a later day.',
              'See your plan',
              Routes.plan,
            ),
            TonightOpen.nothingFits => (
              '${slotLabel(slot)} is still open',
              "None of Nouri's ${meal}s fit your food preferences yet. More recipes are coming.",
              'Food preferences',
              Routes.food,
            ),
          };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
      child: NouriDashedCard(
        padding: const EdgeInsets.all(NouriSpace.x16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: NouriSpace.x8,
          children: [
            Eyebrow(
              romanian ? (lunch ? 'Azi · prânz' : 'Diseară · cină') : (lunch ? 'Today · lunch' : 'Tonight · dinner'),
            ),
            Text(title, style: NouriText.title),
            Text(text, style: NouriText.caption.copyWith(color: NouriColors.textSecondary)),
            NouriButton(
              label: button,
              variant: NouriButtonVariant.secondary,
              size: NouriButtonSize.small,
              onPressed: () => why == TonightOpen.nothingFits ? context.push(route) : context.go(route),
            ),
          ],
        ),
      ),
    );
  }
}

extension on _OpenDinner {
  /// The card's title, line, button and route in Romanian.
  (String, String, String, String) _romanian(bool lunch) {
    final name = slotName(slot, romanian: true);
    return switch (why) {
      TonightOpen.free => (
        lunch ? 'O zi liberă' : 'O seară liberă',
        lunch
            ? 'Nouri planifică trei zile de gătit pe săptămână, cu masa principală la prânz; azi e una ușoară: '
                  'resturi, ceva simplu sau o masă în oraș. Vrei să gătești? Alege un prânz.'
            : 'Nouri planifică trei seri de gătit pe săptămână; diseară e una ușoară: resturi, ceva simplu sau o '
                  'masă în oraș. Vrei să gătești? Alege o cină.',
        lunch ? 'Alege un prânz' : 'Alege o cină',
        Routes.swap(0, slot),
      ),
      TonightOpen.laterPlan => (
        lunch ? 'Niciun plan pentru azi' : 'Niciun plan pentru diseară',
        'Planul tău începe mai târziu.',
        'Vezi planul',
        Routes.plan,
      ),
      TonightOpen.nothingFits => (
        '$name ${lunch ? 'e încă liber' : 'e încă liberă'}',
        '${lunch ? 'Niciunul dintre prânzurile' : 'Niciuna dintre cinele'} lui Nouri nu se potrivește încă '
            'preferințelor tale. Vin rețete noi.',
        'Preferințe alimentare',
        Routes.food,
      ),
    };
  }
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
      meta: _meta(ref, breakfast, MealSlot.breakfast),
      expanded: ref.watch(todayProvider.select((s) => s.expanded == TodayMeal.breakfast)),
      onToggle: () => ref.read(todayProvider.notifier).toggle(TodayMeal.breakfast),
      details: MealDetails(
        onMoreThanPlanned: () => showNouriSheet(context, const LapseSheet()),
        child: RangeDetails(
          ranges: sourcedRangesForPortion(dish, breakfast.portion),
          example: dish.isExample,
          numbersShown: ref.watch(numbersShownProvider),
          romanian: ref.watch(romanianProvider),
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
      meta: _meta(ref, lunch, MealSlot.lunch, time: true),
      expanded: ref.watch(todayProvider.select((s) => s.expanded == TodayMeal.lunch)),
      onToggle: () => ref.read(todayProvider.notifier).toggle(TodayMeal.lunch),
      details: MealDetails(
        onMoreThanPlanned: () => showNouriSheet(context, const LapseSheet()),
        child: RangeDetails(
          ranges: sourcedRangesForPortion(dish, lunch.portion),
          example: dish.isExample,
          numbersShown: ref.watch(numbersShownProvider),
          romanian: ref.watch(romanianProvider),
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
      meta: _meta(ref, dinner, MealSlot.dinner),
      expanded: ref.watch(todayProvider.select((s) => s.expanded == TodayMeal.dinner)),
      onToggle: () => ref.read(todayProvider.notifier).toggle(TodayMeal.dinner),
      details: MealDetails(
        onMoreThanPlanned: () => showNouriSheet(context, const LapseSheet()),
        child: RangeDetails(
          ranges: sourcedRangesForPortion(dish, dinner.portion),
          example: dish.isExample,
          numbersShown: ref.watch(numbersShownProvider),
          romanian: ref.watch(romanianProvider),
          note: cooksForOthers(ref.watch(householdProvider))
              ? 'Your usual share of the pot. Bowls vary, so Nouri never pretends to be exact.'
              : 'Your usual portion. Bowls vary, so Nouri never pretends to be exact.',
        ),
      ),
    );
  }
}

/// The line under a meal on Today, by how it was logged: "Usual bowl · from
/// your photo · 13:20 · with bread, hot pepper" (the photo's sides are kept,
/// audit pre-pass BC-8), "From your usuals", "Your portion · from cooking".
/// [time] adds the time for a card whose eyebrow does not show it.
String _meta(WidgetRef ref, LoggedMeal meal, MealSlot slot, {bool time = false}) {
  final romanian = ref.watch(romanianProvider);
  final sides = sideNames(meal.sides, romanian: romanian);
  return switch (meal.sourceIn(slot)) {
    MealSource.usual => 'From your usuals',
    MealSource.cooking =>
      cooksForOthers(ref.watch(householdProvider))
          ? 'Your share of the pot · from cooking'
          : 'Your portion · from cooking',
    MealSource.photo => [
      bowlName(meal.portion),
      'from your photo',
      if (time) meal.time,
      if (sides.isNotEmpty) '${romanian ? 'cu' : 'with'} ${sides.join(', ')}',
    ].join(' · '),
  };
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

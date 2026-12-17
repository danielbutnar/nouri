// Words for the spine screens (phase 10). English first, like the rest of
// setup; the Romanian copy follows with the language pass (a named blind
// spot in docs/phases/phase-10-spine.md). Wording rules: offers, not
// commands; no "should", "must", "failed" or "missed" (0012 §5); under the
// gate no counts and no completeness (0012 §1).
import 'package:engine/engine.dart';

/// The compile-time flag for the unfinished spine screens. Off in the
/// family build; a test build turns them on with
/// `--dart-define=NOURI_SPINE=true`. The eating log itself is always kept
/// (it is data, not a screen).
const spineDefine = bool.fromEnvironment('NOURI_SPINE');

/// The tile question for each item: about the past 7 days (03 S8).
const baselineQuestions = <BaselineItem, String>{
  BaselineItem.breakfast: 'Breakfast',
  BaselineItem.fruit: 'Fruit',
  BaselineItem.vegetables: 'Vegetables with a meal',
  BaselineItem.homeCookedMains: 'Evenings you cooked at home',
  BaselineItem.caffeine: 'Coffee, or another caffeine drink',
  BaselineItem.sugaryDrinks: 'Sweet drinks (fizzy drinks, juice, iced tea)',
  BaselineItem.sweets: 'Sweets or pastries',
  BaselineItem.takeaway: 'Fast food or takeaway',
  BaselineItem.lateSnacks: 'Eating late in the evening',
  BaselineItem.alcohol: 'Alcohol',
};

/// The band chips under a tile.
String bandLabel(Days days) => switch ((days.low, days.high)) {
  (0, 0) => 'None',
  (7, 7) => 'Every day',
  (final l, final h) when l == h => '$l',
  (final l, final h) => '$l–$h',
};

const mainMealLabels = <MainMealAnswer, String>{
  MainMealAnswer.lunch: 'Lunch',
  MainMealAnswer.dinner: 'Dinner',
  MainMealAnswer.both: 'Both',
  MainMealAnswer.varies: 'It varies',
};

/// A step's name, for every source.
String stepTitle(StepCandidate step) => switch ((step.source, step.kind)) {
  (StepSource.habit, 'regularMeals') => 'Regular meals, with a planned snack',
  (StepSource.habit, 'homeBreakfast') => 'A breakfast at home',
  (StepSource.habit, 'fruitDaily') => 'A piece of fruit',
  (StepSource.habit, 'vegetablesAtMeals') => 'Vegetables with a main meal',
  (StepSource.habit, 'waterForSweetDrink') => 'Water or sparkling water in place of a sweet drink',
  (StepSource.habit, 'fruitFirstDessert') => 'Fruit first when you want something sweet after dinner',
  (StepSource.habit, 'plannedEveningSnack') => 'A planned evening snack, a little earlier',
  (StepSource.habit, 'ifThen') => 'Your own plan',
  (StepSource.planLoad, 'cooking') => 'One more evening cooking at home',
  (StepSource.planLoad, 'lunchToo') => 'Plan lunch as well',
  (StepSource.planLoad, 'wholeDays') => 'Plan whole days',
  (StepSource.planLoad, 'defaultSnacks') => 'Three go-to snacks on the shopping list',
  (StepSource.cutDown, 'sweetDrinks') => 'Fewer sweet drinks',
  (StepSource.cutDown, 'sweets') => 'Fewer sweets',
  (StepSource.cutDown, 'caffeine') => 'Less caffeine',
  (StepSource.cutDown, 'fastFood') => 'Fewer fast-food meals',
  _ => 'A step from your approach',
};

/// This week's goal in words. Words only: no number at all.
String goalLine(ProcessGoal goal, {required bool wordsOnly}) {
  if (goal.open) return 'As many days as feels right';
  if (wordsOnly) return goal.atMost ? 'A little less than before, this week' : 'On some days this week';
  final n = goal.days!;
  if (goal.atMost) return n == 0 ? 'None this week' : '$n or fewer this week';
  return n == 7 ? 'Every day this week' : 'On $n days this week';
}

/// The observe-first expectation (SG-9; 01 S11). Under the gate nothing
/// about how much to log.
String observeLine({required bool quiet}) => quiet
    ? 'For about two weeks Nouri just learns how you eat. Log what is easy; there is nothing to complete. '
          'Then you can pick one small step, if you want.'
    : 'For about two weeks Nouri just learns how you eat. Two meals on most days is enough. Then you pick one '
          'small step at a time.';

const _slotNames = {MealSlot.breakfast: 'Breakfast', MealSlot.lunch: 'Lunch', MealSlot.dinner: 'Dinner'};

const _partNames = {
  DayPart.morning: 'in the morning',
  DayPart.midday: 'around midday',
  DayPart.afternoon: 'in the afternoon',
  DayPart.evening: 'in the evening',
  DayPart.late: 'late in the evening',
};

const _cueNames = {
  EatingCue.atHome: 'at home',
  EatingCue.atWork: 'at work',
  EatingCue.out: 'when out',
  EatingCue.alone: 'when alone',
  EatingCue.withOthers: 'with others',
  EatingCue.tired: 'when tired',
  EatingCue.stressed: 'when stressed',
  EatingCue.bored: 'when bored',
  EatingCue.treat: 'as a treat',
};

const _drinkNames = {
  DrinkKind.water: 'Water',
  DrinkKind.coffee: 'Coffee',
  DrinkKind.tea: 'Tea',
  DrinkKind.sweetDrink: 'A sweet drink',
  DrinkKind.juice: 'Juice',
  DrinkKind.energyDrink: 'An energy drink',
  DrinkKind.alcohol: 'A drink with alcohol',
  DrinkKind.other: 'A drink',
};

/// One mirror line in plain words. [wordsOnly] leaves out every count.
String noticingLine(Noticing n, {required bool wordsOnly}) => switch (n) {
  UsualTime(:final slot, :final minute) => '${_slotNames[slot]} is usually around ${hhmmOf(minute)}.',
  MainMealsMostly(:final home, :final count, :final of) =>
    wordsOnly
        ? 'Most of your main meals were ${home ? 'made at home' : 'eaten out or ready-made'}.'
        : '$count of $of main meals were ${home ? 'made at home' : 'eaten out or ready-made'}.',
  OftenEats(:final usual) => '${usual.label} is one of your usual ${_slotNames[usual.slot]!.toLowerCase()}s.',
  DrinkHabit(:final kind, :final days) =>
    wordsOnly ? '${_drinkNames[kind]} is part of most days.' : '${_drinkNames[kind]} on $days of the days you logged.',
  HabitMoment(:final moment) =>
    'Sweet things and snacks come most often ${_partNames[moment.part]}'
        '${moment.cue == null ? '' : ', often ${_cueNames[moment.cue]}'}.',
  WhichIsCloser(:final item, :final said) =>
    wordsOnly
        ? 'The log shows ${baselineQuestions[item]!.toLowerCase()} on fewer days than you said. Which is closer?'
        : 'You said ${baselineQuestions[item]!.toLowerCase()} on ${bandLabel(said).toLowerCase()} days a week; '
              'the log shows fewer. Which is closer?',
};

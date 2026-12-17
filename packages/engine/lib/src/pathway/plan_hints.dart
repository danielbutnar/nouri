// What the planner and the shop read from the path (spine gaps SG-11,
// SG-22 input, SG-23, SG-24, SG-25): the main meal slot or slots, the
// meal times, the cooking sessions, breakfasts, the fast-food replacement
// night, the free-slot wording, alcohol absent and a soft goal tier. The
// app passes these straight to `startLibraryPlan` (meals, times,
// cookingSessionsPerWeek) and to the planner's diet rules; phase 3 owns
// how each is used.
//
// Evidence (grades as the research files give them):
// - One main meal a day, dinner by default, lunch with one tap; the "What
//   to plan" card pre-filled; whole days only as a ladder step (0013 Q2;
//   Mills 2017, C).
// - Cooking sessions one step above the person's baseline, 2 for 0–1
//   evenings, never above 6 of 7; the person sets the number; it moves one
//   step at a time with consent (0013 Q3; 03 S9, A for goal setting, C for
//   the rule).
// - While a fast-food step is active, the usual takeaway night is planned
//   as a quick home meal and free slots stop suggesting "eating out"
//   (habits.md fast night, C; 03 S6 home food environment, B).
// - A soft planner tier for the active goal's foods, never a hard filter,
//   and none under the eating-disorder gate (gaps S2, C).
// - Planning defaults are starting points the baseline overrides as soon
//   as it is known (0012 "The spine").
import '../models/plan.dart';
import '../plan.dart' show defaultMealTimes;
import 'baseline.dart';
import 'eating_log.dart';
import 'gates.dart';
import 'ladder.dart';
import 'pathway.dart';

/// The planner's default cooking sessions (0013 Q3; library.dart
/// `defaultCookingSessions`, repeated here so this file does not import the
/// recipe library).
const plannerDefaultCookingSessions = 3;

/// The free slots' wording.
enum FreeSlotWording {
  /// "Easy or eat out" (0013 Q3).
  easyOrEatOut,

  /// "Something easy": no "eating out" while a fast-food step is active.
  easyOnly,
}

/// What the plan should follow.
class PlanHints {
  const PlanHints({
    required this.meals,
    required this.times,
    required this.cookingSessionsPerWeek,
    required this.freeSlots,
    this.breakfastsSuggested = false,
    this.replacementNight,
    this.alcoholAbsent = false,
    this.softGoalTags = const {},
    this.why = const {},
  });

  /// The main meal slots, dinner by default (0013 Q2).
  final List<MealSlot> meals;

  /// Meal times: the defaults with any time the person accepted.
  final Map<MealSlot, String> times;

  /// Cooking sessions a week (0013 Q3).
  final int cookingSessionsPerWeek;

  /// How free slots are worded.
  final FreeSlotWording freeSlots;

  /// The active step is about breakfast: the "Add breakfasts" toggle is
  /// suggested (never switched on by itself).
  final bool breakfastsSuggested;

  /// The weekday (DateTime.monday = 1) planned as a quick home meal
  /// instead of the usual takeaway, while a fast-food step is active.
  final int? replacementNight;

  /// No alcohol in any recipe, plan, swap or step.
  final bool alcoholAbsent;

  /// Tags the planner leans away from, softly (SG-25). Empty under the
  /// eating-disorder gate or under 18.
  final Set<EatingTag> softGoalTags;

  /// Why each default was chosen (SG-9: "show why each default was chosen"),
  /// keyed by hint name.
  final Map<String, HintReason> why;
}

/// Where a hint's value came from.
enum HintReason {
  /// The plan's own default.
  planDefault,

  /// The person's "Where you are now" answers or the log.
  baseline,

  /// The person set it.
  person,

  /// The active step.
  step,

  /// A protection (0003 or a condition).
  gate,
}

/// The hints from [baseline], [pathway] and [gates].
PlanHints planHints({required Baseline baseline, required Pathway pathway, required PathGates gates}) {
  final why = <String, HintReason>{};
  final step = pathway.active?.step;

  // Main slots. The planner treats the first as the main meal (salt
  // check, the main-meal floor), so the person's main meal comes first.
  final lunchMain = baseline.mainMeal == MainMealAnswer.lunch;
  final List<MealSlot> meals;
  if (step?.source == StepSource.planLoad && step?.kind == PlanStep.lunchToo.name) {
    meals = lunchMain ? const [MealSlot.lunch, MealSlot.dinner] : const [MealSlot.dinner, MealSlot.lunch];
    why['meals'] = HintReason.step;
  } else if (lunchMain) {
    meals = const [MealSlot.lunch];
    why['meals'] = HintReason.baseline;
  } else {
    meals = const [MealSlot.dinner];
    why['meals'] = baseline.mainMeal == null ? HintReason.planDefault : HintReason.baseline;
  }

  // Times: defaults, then whatever the person accepted.
  final times = {...defaultMealTimes, ...pathway.acceptedTimes};
  why['times'] = pathway.acceptedTimes.isEmpty ? HintReason.planDefault : HintReason.person;

  // Cooking sessions: the active cooking step's goal (which the stepper
  // moves too, Pathway.chooseCooking), else the person's number, else one
  // above the baseline.
  final int cooking;
  if (step?.kind == PlanStep.cooking.name && pathway.active!.goal.days != null) {
    cooking = pathway.active!.goal.days!;
    why['cooking'] = HintReason.step;
  } else if (pathway.cookingChosen != null) {
    cooking = pathway.cookingChosen!;
    why['cooking'] = HintReason.person;
  } else {
    final base = baseline.typicalDays(BaselineItem.homeCookedMains);
    cooking = cookingSessionsFor(base, defaultSessions: plannerDefaultCookingSessions);
    why['cooking'] = base == null ? HintReason.planDefault : HintReason.baseline;
  }

  final fastFood = step != null && (step.kind == 'fastFood' || step.item == BaselineItem.takeaway);
  if (fastFood) why['freeSlots'] = HintReason.step;
  if (gates.alcoholAbsent) why['alcohol'] = HintReason.gate;

  final soft = <EatingTag>{
    if (step != null && step.direction.restricts && !gates.noRestriction) ...?_tagsOf[step.item],
  };

  return PlanHints(
    meals: meals,
    times: times,
    cookingSessionsPerWeek: cooking,
    freeSlots: fastFood ? FreeSlotWording.easyOnly : FreeSlotWording.easyOrEatOut,
    breakfastsSuggested: step?.item == BaselineItem.breakfast,
    replacementNight: fastFood ? baseline.takeawayWeekday : null,
    alcoholAbsent: gates.alcoholAbsent,
    softGoalTags: soft,
    why: why,
  );
}

const _tagsOf = <BaselineItem, Set<EatingTag>>{
  BaselineItem.sweets: {EatingTag.sweet},
  BaselineItem.sugaryDrinks: {EatingTag.sweetDrink},
  BaselineItem.takeaway: {EatingTag.takeaway},
  BaselineItem.caffeine: {EatingTag.caffeine},
  BaselineItem.alcohol: {EatingTag.alcohol},
};

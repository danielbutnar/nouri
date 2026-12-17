// The ten dimensions under the condition approaches (research/behaviour/
// conditions/README.md §4; decision 0015). Each approach sets values on
// these. The person never sees them: they see approaches and changes. One
// rule per dimension settles clashes, so two or three approaches never
// contradict each other. For anything protective, the more protective value
// wins (0003 part 7).
//
// Every value here has a "neutral" form, which is the 0012 default. An
// approach change is a partial [Dimensions]: whatever it does not set stays
// neutral, and neutral never wins over a set value.
import '../reminders.dart' show maxRemindersPerDay;

/// The ten dimensions, for labelling approach changes.
enum DimensionKind {
  /// D1.
  goal,

  /// D2.
  planning,

  /// D3.
  reminderStyle,

  /// D4.
  reminderCount,

  /// D5.
  feedback,

  /// D6.
  reward,

  /// D7.
  lapse,

  /// D8.
  tone,

  /// D9.
  bodySignals,

  /// D10.
  foodRange,
}

/// An approach set a value the rules cannot settle. 0003 part 7: no
/// ambiguity ships, so this fails the build through the exhaustive tests.
class UnresolvedClash extends StateError {
  UnresolvedClash(super.message);
}

bool _sameSet<T>(Set<T> a, Set<T> b) => a.length == b.length && a.containsAll(b);

T _max<T extends Enum>(Iterable<T> values, T neutral) =>
    values.fold(neutral, (best, value) => value.index > best.index ? value : best);

int? _minOrNull(Iterable<int?> values) =>
    values.fold<int?>(null, (best, value) => value == null ? best : (best == null || value < best ? value : best));

/// D1 goal pace, ordered from least to most protective. Most protective
/// wins (README §4 D1; 0003 part 7). "No deficit" is not here: deficits are
/// blocked only by 0003 (SafetyGates) or paused by default
/// ([GoalDimension.deficitPausedByDefault]).
enum GoalPace {
  normal,

  /// Process goals only ("vegetables at lunch"), tied to an event.
  processOnly,

  /// Steady goals, no stretch goals.
  steady,

  /// No new goals and no step-ups: "just keep the thread".
  noNewGoals,
}

/// D1. Goal pace and type.
class GoalDimension {
  const GoalDimension({
    this.pace = GoalPace.normal,
    this.regularEatingFirst = false,
    this.deficitPausedByDefault = false,
  });

  static const neutral = GoalDimension();

  final GoalPace pace;

  /// Three meals and planned snacks come before any other goal (gaps S1).
  final bool regularEatingFirst;

  /// No new deficit by default. An approach-set default the person can
  /// switch off in the preview. It never lifts or replaces a 0003 block.
  final bool deficitPausedByDefault;

  /// Most protective pace wins; the flags are kept if any approach sets them.
  static GoalDimension combine(Iterable<GoalDimension> values) => GoalDimension(
    pace: _max(values.map((v) => v.pace), GoalPace.normal),
    regularEatingFirst: values.any((v) => v.regularEatingFirst),
    deficitPausedByDefault: values.any((v) => v.deficitPausedByDefault),
  );

  @override
  bool operator ==(Object other) =>
      other is GoalDimension &&
      other.pace == pace &&
      other.regularEatingFirst == regularEatingFirst &&
      other.deficitPausedByDefault == deficitPausedByDefault;

  @override
  int get hashCode => Object.hash(pace, regularEatingFirst, deficitPausedByDefault);
}

/// The 0013 plan length, in days.
const defaultHorizonDays = 7;

/// D2. Planning load.
class PlanningDimension {
  const PlanningDimension({
    this.horizonDays = defaultHorizonDays,
    this.maxChoices,
    this.anchorMeals = false,
    this.standingShoppingList = false,
    this.noEnergyMeal = false,
    this.noCookOptions = false,
    this.predictableWeek = false,
    this.foodBeforeDrinks = false,
  });

  static const neutral = PlanningDimension();

  /// How far ahead plans reach.
  final int horizonDays;

  /// The most options shown at once; null is the app's default.
  final int? maxChoices;

  /// A few repeating meals the person likes.
  final bool anchorMeals;

  /// A shopping list that fills itself from the anchor meals.
  final bool standingShoppingList;

  /// One fallback meal for "no energy, no plan" days.
  final bool noEnergyMeal;
  final bool noCookOptions;

  /// The same structure each week.
  final bool predictableWeek;

  /// One plan for the person's usual drinking evening: food before drinks
  /// and a late-night meal chosen in advance. addiction [X12] (B/C, lab);
  /// README §3.5 Planning load (C).
  final bool foodBeforeDrinks;

  /// Shortest horizon and fewest choices win; every anchor is kept
  /// (README §4 D2, grade C).
  static PlanningDimension combine(Iterable<PlanningDimension> values) => PlanningDimension(
    horizonDays: values.fold(defaultHorizonDays, (best, v) => v.horizonDays < best ? v.horizonDays : best),
    maxChoices: _minOrNull(values.map((v) => v.maxChoices)),
    anchorMeals: values.any((v) => v.anchorMeals),
    standingShoppingList: values.any((v) => v.standingShoppingList),
    noEnergyMeal: values.any((v) => v.noEnergyMeal),
    noCookOptions: values.any((v) => v.noCookOptions),
    predictableWeek: values.any((v) => v.predictableWeek),
    foodBeforeDrinks: values.any((v) => v.foodBeforeDrinks),
  );

  @override
  bool operator ==(Object other) =>
      other is PlanningDimension &&
      other.horizonDays == horizonDays &&
      other.maxChoices == maxChoices &&
      other.anchorMeals == anchorMeals &&
      other.standingShoppingList == standingShoppingList &&
      other.noEnergyMeal == noEnergyMeal &&
      other.noCookOptions == noCookOptions &&
      other.predictableWeek == predictableWeek &&
      other.foodBeforeDrinks == foodBeforeDrinks;

  @override
  int get hashCode => Object.hash(
    horizonDays,
    maxChoices,
    anchorMeals,
    standingShoppingList,
    noEnergyMeal,
    noCookOptions,
    predictableWeek,
    foodBeforeDrinks,
  );
}

/// D3. Reminder style. The timing styles (event anchors, fixed times, best
/// time of day) never move a reminder the person scheduled themselves (a
/// cutting-down cue, reminders.dart); its time is theirs.
class ReminderStyleDimension {
  const ReminderStyleDimension({
    this.anchorToEvents = false,
    this.fixedTimes = false,
    this.bestTimeOfDay = false,
    this.beforeNamedEvent = false,
    this.neverRelativeDelay = false,
    this.noRepeats = false,
    this.neverLateAtNight = false,
    this.neverNagAboutLogging = false,
  });

  static const neutral = ReminderStyleDimension();

  /// Tied to an event the person chose (waking, dose, getting home).
  final bool anchorToEvents;

  /// Same time every day.
  final bool fixedTimes;

  /// At the person's best time of day, asked once.
  final bool bestTimeOfDay;

  /// A cue before an event the person names (a party, a craving time).
  final bool beforeNamedEvent;

  /// Never "in 2 hours".
  final bool neverRelativeDelay;

  /// A missed reminder is dropped, never re-sent.
  final bool noRepeats;
  final bool neverLateAtNight;

  /// Never "you haven't logged".
  final bool neverNagAboutLogging;

  /// Fixed-time anchors win: when both are set, an event anchor gets a
  /// fixed usual time ("breakfast at 08:00, after your dose"). README §4 D3,
  /// adhd §3 Reminders (C, a design inference; [H5], [H6] are lab timing
  /// over seconds to minutes, unresearched for reminders); mood [M26] (C).
  bool get eventAnchorGetsFixedTime => anchorToEvents && fixedTimes;

  /// Every flag is kept if any approach sets it.
  static ReminderStyleDimension combine(Iterable<ReminderStyleDimension> values) => ReminderStyleDimension(
    anchorToEvents: values.any((v) => v.anchorToEvents),
    fixedTimes: values.any((v) => v.fixedTimes),
    bestTimeOfDay: values.any((v) => v.bestTimeOfDay),
    beforeNamedEvent: values.any((v) => v.beforeNamedEvent),
    neverRelativeDelay: values.any((v) => v.neverRelativeDelay),
    noRepeats: values.any((v) => v.noRepeats),
    neverLateAtNight: values.any((v) => v.neverLateAtNight),
    neverNagAboutLogging: values.any((v) => v.neverNagAboutLogging),
  );

  @override
  bool operator ==(Object other) =>
      other is ReminderStyleDimension &&
      other.anchorToEvents == anchorToEvents &&
      other.fixedTimes == fixedTimes &&
      other.bestTimeOfDay == bestTimeOfDay &&
      other.beforeNamedEvent == beforeNamedEvent &&
      other.neverRelativeDelay == neverRelativeDelay &&
      other.noRepeats == noRepeats &&
      other.neverLateAtNight == neverLateAtNight &&
      other.neverNagAboutLogging == neverNagAboutLogging;

  @override
  int get hashCode => Object.hash(
    anchorToEvents,
    fixedTimes,
    bestTimeOfDay,
    beforeNamedEvent,
    neverRelativeDelay,
    noRepeats,
    neverLateAtNight,
    neverNagAboutLogging,
  );
}

/// The reminders a day Nouri suggests by default (0012). The person's own
/// choice within 0–3 always rules.
const defaultReminderOffer = 1;

/// D4. How many reminders a day Nouri may offer. It is only an offer: the
/// default stays 1 and the person picks. The person's own cue reminder
/// (reminders.dart) counts inside that number, never on top.
class ReminderCountDimension {
  const ReminderCountDimension({this.offerUpTo = defaultReminderOffer, this.lowPeriod = false});

  static const neutral = ReminderCountDimension();

  /// The highest number Nouri may offer.
  final int offerUpTo;

  /// A low-period state is on in some approach.
  final bool lowPeriod;

  /// The highest offer wins, but no offer above 1 while any approach is in
  /// a low period, and never above the 0012 cap. README §4 D4; mood table
  /// (C); 0012.
  static ReminderCountDimension combine(Iterable<ReminderCountDimension> values) {
    final low = values.any((v) => v.lowPeriod);
    var offer = values.fold(defaultReminderOffer, (best, v) => v.offerUpTo > best ? v.offerUpTo : best);
    if (offer > maxRemindersPerDay) offer = maxRemindersPerDay;
    if (low && offer > 1) offer = 1;
    return ReminderCountDimension(offerUpTo: offer, lowPeriod: low);
  }

  /// The offer, never above [maxReminders] (SafetyGates.maxReminders).
  int cappedBy(int maxReminders) => offerUpTo < maxReminders ? offerUpTo : maxReminders;

  @override
  bool operator ==(Object other) =>
      other is ReminderCountDimension && other.offerUpTo == offerUpTo && other.lowPeriod == lowPeriod;

  @override
  int get hashCode => Object.hash(offerUpTo, lowPeriod);
}

/// D5 feedback form, from least to most protective. Words beat a trend; a
/// trend beats daily numbers (README §4 D5; 0003 part 4).
enum FeedbackForm {
  numbers,

  /// Ranges, weekly patterns or a smoothed trend; no daily dots.
  trend,

  /// Words only: no numbers at all.
  words,
}

/// D5. Feedback timing and form.
class FeedbackDimension {
  const FeedbackDimension({
    this.immediate = false,
    this.form = FeedbackForm.numbers,
    this.noNorms = false,
    this.noAlcoholCalories = false,
    this.oneLineOneIcon = false,
  });

  static const neutral = FeedbackDimension();

  /// Right after each log.
  final bool immediate;

  /// The most numeric form allowed. [FeedbackForm.numbers] means "as the
  /// person and the gates choose"; it never turns numbers on.
  final FeedbackForm form;

  /// No "you drink more than most people".
  final bool noNorms;

  /// Drinks as counts and drink-free days, never calories.
  final bool noAlcoholCalories;
  final bool oneLineOneIcon;

  /// Immediacy kept if any approach sets it; most protective form wins.
  static FeedbackDimension combine(Iterable<FeedbackDimension> values) => FeedbackDimension(
    immediate: values.any((v) => v.immediate),
    form: _max(values.map((v) => v.form), FeedbackForm.numbers),
    noNorms: values.any((v) => v.noNorms),
    noAlcoholCalories: values.any((v) => v.noAlcoholCalories),
    oneLineOneIcon: values.any((v) => v.oneLineOneIcon),
  );

  @override
  bool operator ==(Object other) =>
      other is FeedbackDimension &&
      other.immediate == immediate &&
      other.form == form &&
      other.noNorms == noNorms &&
      other.noAlcoholCalories == noAlcoholCalories &&
      other.oneLineOneIcon == oneLineOneIcon;

  @override
  int get hashCode => Object.hash(immediate, form, noNorms, noAlcoholCalories, oneLineOneIcon);
}

/// D6. Reward pressure.
class RewardDimension {
  const RewardDimension({
    this.ringEnoughDays,
    this.streaksHidden = false,
    this.noResettingCounters = false,
    this.noBadges = false,
  });

  static const neutral = RewardDimension();

  /// Days out of 7 that count as "enough" on the week ring; null is the
  /// 0012 default.
  final int? ringEnoughDays;
  final bool streaksHidden;

  /// No "days sober" run that breaks; a cumulative count only.
  final bool noResettingCounters;
  final bool noBadges;

  /// Lowest ring threshold; every flag kept (README §4 D6; 01 S4, C).
  static RewardDimension combine(Iterable<RewardDimension> values) => RewardDimension(
    ringEnoughDays: _minOrNull(values.map((v) => v.ringEnoughDays)),
    streaksHidden: values.any((v) => v.streaksHidden),
    noResettingCounters: values.any((v) => v.noResettingCounters),
    noBadges: values.any((v) => v.noBadges),
  );

  @override
  bool operator ==(Object other) =>
      other is RewardDimension &&
      other.ringEnoughDays == ringEnoughDays &&
      other.streaksHidden == streaksHidden &&
      other.noResettingCounters == noResettingCounters &&
      other.noBadges == noBadges;

  @override
  int get hashCode => Object.hash(ringEnoughDays, streaksHidden, noResettingCounters, noBadges);
}

/// D7 lapse scripts, ordered so the one that wins comes last. The
/// binge-eating script wins over all; otherwise the gentlest. The order is
/// a design choice, grade C (README §4 D7).
enum LapseScript {
  /// The 0012 self-compassion protocol (04 S3).
  standard,

  /// "The plan didn't fit the day", then one tweak (ADHD).
  planDidNotFit,

  /// A lapse, not a relapse; one next step (alcohol).
  lapseNotRelapse,

  /// One kind line, then done; no "what triggered it?" (depression).
  oneKindLine,

  /// The next step is the next regular meal, never skipping one (binge
  /// eating; gaps S1).
  nextRegularMeal,
}

/// D7. Lapse script.
class LapseDimension {
  const LapseDimension({this.script = LapseScript.standard});

  static const neutral = LapseDimension();

  final LapseScript script;

  /// Never "make up for it" with food. Always true, whatever the approach
  /// (README §4 D7; addiction [X19], C; gaps S1).
  bool get noCompensation => true;

  static LapseDimension combine(Iterable<LapseDimension> values) =>
      LapseDimension(script: _max(values.map((v) => v.script), LapseScript.standard));

  @override
  bool operator ==(Object other) => other is LapseDimension && other.script == script;

  @override
  int get hashCode => script.hashCode;
}

/// A word Nouri never uses about the person, in both app languages.
class BannedWord {
  const BannedWord(this.en, this.ro);

  final String en;
  final String ro;

  /// The pair as one string, for comparing (a const set cannot hold a type
  /// that overrides ==).
  String get key => '$en|$ro';

  @override
  String toString() => '$en/$ro';
}

/// D8. Tone.
class ToneDimension {
  const ToneDimension({
    this.bannedWords = const {},
    this.short = false,
    this.gentle = false,
    this.literal = false,
    this.noExclamation = false,
    this.noWillpowerLanguage = false,
    this.oneIdeaPerMessage = false,
  });

  static const neutral = ToneDimension();

  final Set<BannedWord> bannedWords;
  final bool short;
  final bool gentle;
  final bool literal;
  final bool noExclamation;
  final bool noWillpowerLanguage;
  final bool oneIdeaPerMessage;

  Set<String> get keys => {for (final w in bannedWords) w.key};

  /// Every banned word, English and Romanian.
  Set<String> get words => {
    for (final w in bannedWords) ...[w.en, w.ro],
  };

  /// Union of banned words; the shortest, gentlest, most literal register
  /// (README §4 D8; 05 S1, addiction §3, C).
  static ToneDimension combine(Iterable<ToneDimension> values) => ToneDimension(
    bannedWords: {
      for (final w in {
        for (final v in values)
          for (final w in v.bannedWords) w.key: w,
      }.values)
        w,
    },
    short: values.any((v) => v.short),
    gentle: values.any((v) => v.gentle),
    literal: values.any((v) => v.literal),
    noExclamation: values.any((v) => v.noExclamation),
    noWillpowerLanguage: values.any((v) => v.noWillpowerLanguage),
    oneIdeaPerMessage: values.any((v) => v.oneIdeaPerMessage),
  );

  @override
  bool operator ==(Object other) =>
      other is ToneDimension &&
      _sameSet(other.keys, keys) &&
      other.short == short &&
      other.gentle == gentle &&
      other.literal == literal &&
      other.noExclamation == noExclamation &&
      other.noWillpowerLanguage == noWillpowerLanguage &&
      other.oneIdeaPerMessage == oneIdeaPerMessage;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(keys),
    short,
    gentle,
    literal,
    noExclamation,
    noWillpowerLanguage,
    oneIdeaPerMessage,
  );
}

/// D9. Body signals and medicines.
class BodySignalsDimension {
  const BodySignalsDimension({
    this.hungerCheckWithLastMeal = false,
    this.askAppetiteDirection = false,
    this.doseAnchors = const {},
    this.quitWindowEnds,
  });

  static const neutral = BodySignalsDimension();

  /// The hunger check comes with "when did you last eat?" (adhd [H23]).
  final bool hungerCheckWithLastMeal;

  /// "Has your appetite changed: less, more, or the same?" (mood [M1]).
  final bool askAppetiteDirection;

  /// Meal anchors at these minutes of the day (dose and wear-off times the
  /// person gave; area 11 J1).
  final Set<int> doseAnchors;

  /// The last day of the quit-smoking window, a calendar date.
  final DateTime? quitWindowEnds;

  /// Union of every check and anchor; the latest quit window (README §4 D9).
  static BodySignalsDimension combine(Iterable<BodySignalsDimension> values) => BodySignalsDimension(
    hungerCheckWithLastMeal: values.any((v) => v.hungerCheckWithLastMeal),
    askAppetiteDirection: values.any((v) => v.askAppetiteDirection),
    doseAnchors: {for (final v in values) ...v.doseAnchors},
    quitWindowEnds: values.fold<DateTime?>(
      null,
      (latest, v) => v.quitWindowEnds == null || (latest != null && !v.quitWindowEnds!.isAfter(latest))
          ? latest
          : v.quitWindowEnds,
    ),
  );

  @override
  bool operator ==(Object other) =>
      other is BodySignalsDimension &&
      other.hungerCheckWithLastMeal == hungerCheckWithLastMeal &&
      other.askAppetiteDirection == askAppetiteDirection &&
      _sameSet(other.doseAnchors, doseAnchors) &&
      other.quitWindowEnds == quitWindowEnds;

  @override
  int get hashCode =>
      Object.hash(hungerCheckWithLastMeal, askAppetiteDirection, Object.hashAllUnordered(doseAnchors), quitWindowEnds);
}

/// D10. Food range and substances.
class FoodRangeDimension {
  const FoodRangeDimension({this.alcoholAbsent = false, this.triggerFoodDistance = false});

  static const neutral = FoodRangeDimension();

  /// Alcohol never appears in recipes, plans, swaps or chat.
  final bool alcoholAbsent;

  /// Distance from one trigger food the person picks (03 S1).
  final bool triggerFoodDistance;

  /// Union, except trigger-food distance is removed while the
  /// eating-disorder gate applies (README §4 D10; gaps S2).
  static FoodRangeDimension combine(Iterable<FoodRangeDimension> values, {bool eatingDisorderGate = false}) =>
      FoodRangeDimension(
        alcoholAbsent: values.any((v) => v.alcoholAbsent),
        triggerFoodDistance: !eatingDisorderGate && values.any((v) => v.triggerFoodDistance),
      );

  @override
  bool operator ==(Object other) =>
      other is FoodRangeDimension &&
      other.alcoholAbsent == alcoholAbsent &&
      other.triggerFoodDistance == triggerFoodDistance;

  @override
  int get hashCode => Object.hash(alcoholAbsent, triggerFoodDistance);
}

/// All ten dimensions. An approach change is a partial value: whatever it
/// does not set stays [neutral].
class Dimensions {
  const Dimensions({
    this.goal = GoalDimension.neutral,
    this.planning = PlanningDimension.neutral,
    this.reminderStyle = ReminderStyleDimension.neutral,
    this.reminderCount = ReminderCountDimension.neutral,
    this.feedback = FeedbackDimension.neutral,
    this.reward = RewardDimension.neutral,
    this.lapse = LapseDimension.neutral,
    this.tone = ToneDimension.neutral,
    this.bodySignals = BodySignalsDimension.neutral,
    this.foodRange = FoodRangeDimension.neutral,
  });

  /// The 0012 defaults: what a person with no approach gets.
  static const neutral = Dimensions();

  final GoalDimension goal;
  final PlanningDimension planning;
  final ReminderStyleDimension reminderStyle;
  final ReminderCountDimension reminderCount;
  final FeedbackDimension feedback;
  final RewardDimension reward;
  final LapseDimension lapse;
  final ToneDimension tone;
  final BodySignalsDimension bodySignals;
  final FoodRangeDimension foodRange;

  /// Applies every dimension's rule. [eatingDisorderGate] removes
  /// trigger-food distance (gaps S2). Throws [UnresolvedClash] if a value is
  /// out of range, so no ambiguity ships (0003 part 7).
  static Dimensions combine(Iterable<Dimensions> values, {bool eatingDisorderGate = false}) {
    final all = values.toList();
    final combined = Dimensions(
      goal: GoalDimension.combine(all.map((d) => d.goal)),
      planning: PlanningDimension.combine(all.map((d) => d.planning)),
      reminderStyle: ReminderStyleDimension.combine(all.map((d) => d.reminderStyle)),
      reminderCount: ReminderCountDimension.combine(all.map((d) => d.reminderCount)),
      feedback: FeedbackDimension.combine(all.map((d) => d.feedback)),
      reward: RewardDimension.combine(all.map((d) => d.reward)),
      lapse: LapseDimension.combine(all.map((d) => d.lapse)),
      tone: ToneDimension.combine(all.map((d) => d.tone)),
      bodySignals: BodySignalsDimension.combine(all.map((d) => d.bodySignals)),
      foodRange: FoodRangeDimension.combine(all.map((d) => d.foodRange), eatingDisorderGate: eatingDisorderGate),
    );
    combined._check();
    return combined;
  }

  void _check() {
    if (planning.horizonDays < 1) throw UnresolvedClash('Plan horizon below 1 day');
    if (planning.maxChoices case final n? when n < 1) throw UnresolvedClash('Fewer than 1 choice');
    if (reminderCount.offerUpTo < 0 || reminderCount.offerUpTo > maxRemindersPerDay) {
      throw UnresolvedClash('Reminder offer outside 0–$maxRemindersPerDay');
    }
    if (reminderCount.lowPeriod && reminderCount.offerUpTo > 1) throw UnresolvedClash('Offer above 1 in a low period');
    if (reward.ringEnoughDays case final n? when n < 1 || n > 7) throw UnresolvedClash('Ring threshold outside 1–7');
    for (final m in bodySignals.doseAnchors) {
      if (m < 0 || m >= 24 * 60) throw UnresolvedClash('Dose anchor outside the day');
    }
    for (final w in tone.bannedWords) {
      if (w.en.trim().isEmpty || w.ro.trim().isEmpty) throw UnresolvedClash('Banned word missing a language');
    }
  }

  /// True when every protective output here is at least as protective as
  /// in [other]: goal pace, deficit pause, feedback form, alcohol absent,
  /// streaks hidden, no resetting counters, ring threshold, plan horizon,
  /// fewest choices, and the lapse script never compensating.
  bool isAtLeastAsProtectiveAs(Dimensions other) =>
      goal.pace.index >= other.goal.pace.index &&
      (goal.regularEatingFirst || !other.goal.regularEatingFirst) &&
      (goal.deficitPausedByDefault || !other.goal.deficitPausedByDefault) &&
      feedback.form.index >= other.feedback.form.index &&
      (feedback.noAlcoholCalories || !other.feedback.noAlcoholCalories) &&
      (feedback.noNorms || !other.feedback.noNorms) &&
      (foodRange.alcoholAbsent || !other.foodRange.alcoholAbsent) &&
      (reward.streaksHidden || !other.reward.streaksHidden) &&
      (reward.noResettingCounters || !other.reward.noResettingCounters) &&
      (reward.ringEnoughDays ?? 7) <= (other.reward.ringEnoughDays ?? 7) &&
      planning.horizonDays <= other.planning.horizonDays &&
      (planning.maxChoices ?? 1 << 30) <= (other.planning.maxChoices ?? 1 << 30) &&
      tone.keys.containsAll(other.tone.keys);

  /// The short tags the language model may see (0015 decision 7). They describe
  /// how to speak and plan, never a condition.
  List<String> get modelTags {
    final tags = <String>{
      if (goal.pace == GoalPace.processOnly) 'process_goals',
      if (goal.pace == GoalPace.steady) 'steady_goals',
      if (goal.pace == GoalPace.noNewGoals) 'no_new_goals',
      if (goal.regularEatingFirst) 'regular_eating_first',
      if (goal.deficitPausedByDefault) 'no_new_deficit',
      if (planning.horizonDays < defaultHorizonDays) 'short_plans',
      if (planning.maxChoices != null) 'few_choices',
      if (planning.noCookOptions) 'no_cook',
      if (planning.anchorMeals) 'anchor_meals',
      if (feedback.form == FeedbackForm.words) 'words_only',
      if (feedback.form == FeedbackForm.trend) 'trend_only',
      if (feedback.noNorms) 'no_norms',
      if (feedback.noAlcoholCalories) 'no_alcohol_calories',
      if (reward.streaksHidden) 'no_streaks',
      if (lapse.script != LapseScript.standard) 'lapse_${lapse.script.name}',
      if (tone.short) 'short',
      if (tone.gentle) 'gentle',
      if (tone.literal) 'literal',
      if (tone.noExclamation) 'no_exclamation',
      if (tone.noWillpowerLanguage) 'no_willpower',
      if (tone.oneIdeaPerMessage) 'one_idea',
      if (bodySignals.hungerCheckWithLastMeal) 'ask_last_meal',
      if (foodRange.alcoholAbsent) 'no_alcohol',
    };
    return tags.toList()..sort();
  }

  @override
  bool operator ==(Object other) =>
      other is Dimensions &&
      other.goal == goal &&
      other.planning == planning &&
      other.reminderStyle == reminderStyle &&
      other.reminderCount == reminderCount &&
      other.feedback == feedback &&
      other.reward == reward &&
      other.lapse == lapse &&
      other.tone == tone &&
      other.bodySignals == bodySignals &&
      other.foodRange == foodRange;

  @override
  int get hashCode =>
      Object.hash(goal, planning, reminderStyle, reminderCount, feedback, reward, lapse, tone, bodySignals, foodRange);
}

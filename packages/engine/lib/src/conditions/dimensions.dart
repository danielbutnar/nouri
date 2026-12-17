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

int? _maxOrNull(Iterable<int?> values) =>
    values.fold<int?>(null, (best, value) => value == null ? best : (best == null || value > best ? value : best));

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

/// D1 activity stance, ordered from least to most protective. Most
/// protective wins (index max), as 0015 decision 4 says for activity. The
/// values are cumulative: each one forbids everything the lower values
/// forbid, so a person with bipolar disorder and chronic pain keeps the
/// "more is better" ban (docs/phases/phase-6b-conditions-design.md, review
/// fix 1).
enum ActivityStance {
  normal,

  /// Activity is never shown as "more is better"; no "do more" pushes.
  /// mood-anxiety [M26] (C).
  noMoreIsBetter,

  /// Also: a movement goal only if the person chooses it, sized by them,
  /// never raised by Nouri. pain-fatigue [P3] 1.2.2, [P4] (A); the app rule
  /// is grade C.
  noEscalation,

  /// Also: no exercise, step, active-minute or "go for a walk" suggestion
  /// from any source (other approaches and 0012 defaults included), no
  /// scheduled or automatic increase, no prompt to return to an earlier
  /// level after a flare-up, no activity or heart-rate logging asks.
  /// pain-fatigue [P1] 1.11.2, 1.11.9, 1.11.14–16, 1.11.7 (A guideline; C
  /// beneath).
  noActivityNudges;

  /// "More is better" framing and "do more" pushes are banned.
  bool get bansMoreIsBetter => index >= noMoreIsBetter.index;

  /// Nouri never proposes, raises or schedules a movement goal.
  bool get bansEscalation => index >= noEscalation.index;

  /// No activity suggestion of any kind, from any source.
  bool get bansActivityNudges => index >= noActivityNudges.index;
}

/// D1. Goal pace and type.
class GoalDimension {
  const GoalDimension({
    this.pace = GoalPace.normal,
    this.regularEatingFirst = false,
    this.deficitPausedByDefault = false,
    this.activity = ActivityStance.normal,
    this.sleepGoalOffered = false,
  });

  static const neutral = GoalDimension();

  final GoalPace pace;

  /// Three meals and planned snacks come before any other goal (gaps S1).
  final bool regularEatingFirst;

  /// No new deficit by default. An approach-set default the person can
  /// switch off in the preview. It never lifts or replaces a 0003 block.
  final bool deficitPausedByDefault;

  /// What Nouri may say or suggest about activity.
  final ActivityStance activity;

  /// The opt-in "more sleep" if-then goal is offered. other-and-model
  /// [O15] (B).
  final bool sleepGoalOffered;

  /// Most protective pace and activity stance win; the flags are kept if any
  /// approach sets them.
  static GoalDimension combine(Iterable<GoalDimension> values) => GoalDimension(
    pace: _max(values.map((v) => v.pace), GoalPace.normal),
    regularEatingFirst: values.any((v) => v.regularEatingFirst),
    deficitPausedByDefault: values.any((v) => v.deficitPausedByDefault),
    activity: _max(values.map((v) => v.activity), ActivityStance.normal),
    sleepGoalOffered: values.any((v) => v.sleepGoalOffered),
  );

  @override
  bool operator ==(Object other) =>
      other is GoalDimension &&
      other.pace == pace &&
      other.regularEatingFirst == regularEatingFirst &&
      other.deficitPausedByDefault == deficitPausedByDefault &&
      other.activity == activity &&
      other.sleepGoalOffered == sleepGoalOffered;

  @override
  int get hashCode => Object.hash(pace, regularEatingFirst, deficitPausedByDefault, activity, sleepGoalOffered);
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
    this.noFastingPlans = false,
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

  /// No fasting, time-restricted-eating or meal-skipping plans are offered.
  /// wave2-evidence [Q6], [Q10] (C). Separate from the lithium safety rule,
  /// which keys on the medicine (0003 part 2.3).
  final bool noFastingPlans;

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
    noFastingPlans: values.any((v) => v.noFastingPlans),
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
      other.foodBeforeDrinks == foodBeforeDrinks &&
      other.noFastingPlans == noFastingPlans;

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
    noFastingPlans,
  );
}

/// Minutes in a day; minute-of-day values run from 0 to [minutesPerDay] - 1.
const minutesPerDay = 24 * 60;

/// A daily window in which no reminder is sent, in minutes after midnight.
/// It may cross midnight (23:00–07:00 is `QuietWindow(1380, 420)`). The
/// start is inside the window and the end is not. A window whose start and
/// end are the same covers no minute: an odd answer never silences the
/// whole day by accident (design choice, C).
class QuietWindow {
  const QuietWindow(this.startMinute, this.endMinute);

  final int startMinute;
  final int endMinute;

  /// Both ends are minutes of a day (0–1439).
  bool get isValid => startMinute >= 0 && startMinute < minutesPerDay && endMinute >= 0 && endMinute < minutesPerDay;

  /// The window crosses midnight.
  bool get crossesMidnight => endMinute < startMinute;

  /// [minute] (taken modulo a day) is inside this window.
  bool covers(int minute) {
    final m = minute % minutesPerDay;
    if (startMinute == endMinute) return false;
    return crossesMidnight ? m >= startMinute || m < endMinute : m >= startMinute && m < endMinute;
  }

  /// The window as one value, for comparing (a const set cannot hold a type
  /// that overrides ==, as for [BannedWord]).
  int get key => startMinute * minutesPerDay + endMinute;

  @override
  String toString() => 'QuietWindow($startMinute–$endMinute)';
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
    this.notAfterWeighing = false,
    this.skipIfLogged = false,
    this.oneTapDone = false,
    this.quietWindows = const {},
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

  /// Never right after weighing. README §3.3 Reminders (C).
  final bool notAfterWeighing;

  /// No reminder for a meal already logged. A design inference, grade C
  /// (wave2-evidence §1.6).
  final bool skipIfLogged;

  /// One tap marks the reminder done. other-and-model A4 (C).
  final bool oneTapDone;

  /// No reminder inside any of these windows (the person's own sleep
  /// window). other-and-model A3, B6 (C). Read by the `sleep-window-quiet`
  /// rule through `ReminderContext.extraQuiet`.
  final Set<QuietWindow> quietWindows;

  Set<int> get quietKeys => {for (final w in quietWindows) w.key};

  /// A minute is quiet if any window covers it.
  bool isQuietAt(int minute) => quietWindows.any((w) => w.covers(minute));

  /// Fixed-time anchors win: when both are set, an event anchor gets a
  /// fixed usual time ("breakfast at 08:00, after your dose"). README §4 D3,
  /// adhd §3 Reminders (C, a design inference; [H5], [H6] are lab timing
  /// over seconds to minutes, unresearched for reminders); mood [M26] (C).
  bool get eventAnchorGetsFixedTime => anchorToEvents && fixedTimes;

  /// Every flag is kept if any approach sets it; quiet windows are united
  /// (a minute is quiet if any window covers it).
  static ReminderStyleDimension combine(Iterable<ReminderStyleDimension> values) => ReminderStyleDimension(
    anchorToEvents: values.any((v) => v.anchorToEvents),
    fixedTimes: values.any((v) => v.fixedTimes),
    bestTimeOfDay: values.any((v) => v.bestTimeOfDay),
    beforeNamedEvent: values.any((v) => v.beforeNamedEvent),
    neverRelativeDelay: values.any((v) => v.neverRelativeDelay),
    noRepeats: values.any((v) => v.noRepeats),
    neverLateAtNight: values.any((v) => v.neverLateAtNight),
    neverNagAboutLogging: values.any((v) => v.neverNagAboutLogging),
    notAfterWeighing: values.any((v) => v.notAfterWeighing),
    skipIfLogged: values.any((v) => v.skipIfLogged),
    oneTapDone: values.any((v) => v.oneTapDone),
    quietWindows: {
      for (final w in {
        for (final v in values)
          for (final w in v.quietWindows) w.key: w,
      }.values)
        w,
    },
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
      other.neverNagAboutLogging == neverNagAboutLogging &&
      other.notAfterWeighing == notAfterWeighing &&
      other.skipIfLogged == skipIfLogged &&
      other.oneTapDone == oneTapDone &&
      _sameSet(other.quietKeys, quietKeys);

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
    notAfterWeighing,
    skipIfLogged,
    oneTapDone,
    Object.hashAllUnordered(quietKeys),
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
    this.minTrendWeeks,
    this.nutrientGapsInWords = false,
    this.possibleCausesOnRequest = false,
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

  /// A weight trend is smoothed over at least this many weeks; null is the
  /// app's default. README §3.3 Feedback (C). Never touches the 0003 part
  /// 4.4 rapid-loss window, which has its own 3-week rule.
  final int? minTrendWeeks;

  /// Nutrient gaps are named in words, never as a shortfall number. README
  /// §3.7 Feedback (C).
  final bool nutrientGapsInWords;

  /// Level 0–1 possibilities spotted from logs wait in a visible "worth
  /// checking" list until the person asks (README §3.3; 0015 decision 5).
  /// Never level 2–3 and never a symptom the person raised: the
  /// `possible-causes-hold-guard` rule enforces that.
  final bool possibleCausesOnRequest;

  /// Immediacy kept if any approach sets it; most protective form and the
  /// longest smoothing win.
  static FeedbackDimension combine(Iterable<FeedbackDimension> values) => FeedbackDimension(
    immediate: values.any((v) => v.immediate),
    form: _max(values.map((v) => v.form), FeedbackForm.numbers),
    noNorms: values.any((v) => v.noNorms),
    noAlcoholCalories: values.any((v) => v.noAlcoholCalories),
    oneLineOneIcon: values.any((v) => v.oneLineOneIcon),
    minTrendWeeks: _maxOrNull(values.map((v) => v.minTrendWeeks)),
    nutrientGapsInWords: values.any((v) => v.nutrientGapsInWords),
    possibleCausesOnRequest: values.any((v) => v.possibleCausesOnRequest),
  );

  @override
  bool operator ==(Object other) =>
      other is FeedbackDimension &&
      other.immediate == immediate &&
      other.form == form &&
      other.noNorms == noNorms &&
      other.noAlcoholCalories == noAlcoholCalories &&
      other.oneLineOneIcon == oneLineOneIcon &&
      other.minTrendWeeks == minTrendWeeks &&
      other.nutrientGapsInWords == nutrientGapsInWords &&
      other.possibleCausesOnRequest == possibleCausesOnRequest;

  @override
  int get hashCode => Object.hash(
    immediate,
    form,
    noNorms,
    noAlcoholCalories,
    oneLineOneIcon,
    minTrendWeeks,
    nutrientGapsInWords,
    possibleCausesOnRequest,
  );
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
  const LapseDimension({this.script = LapseScript.standard, this.safeFoodDaysNeverLapse = false});

  static const neutral = LapseDimension();

  final LapseScript script;

  /// Eating only safe foods is never a lapse. README §3.7 Lapses (C).
  final bool safeFoodDaysNeverLapse;

  /// Never "make up for it" with food. Always true, whatever the approach
  /// (README §4 D7; addiction [X19], C; gaps S1).
  bool get noCompensation => true;

  static LapseDimension combine(Iterable<LapseDimension> values) => LapseDimension(
    script: _max(values.map((v) => v.script), LapseScript.standard),
    safeFoodDaysNeverLapse: values.any((v) => v.safeFoodDaysNeverLapse),
  );

  @override
  bool operator ==(Object other) =>
      other is LapseDimension && other.script == script && other.safeFoodDaysNeverLapse == safeFoodDaysNeverLapse;

  @override
  int get hashCode => Object.hash(script, safeFoodDaysNeverLapse);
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
    this.noCureClaims = false,
  });

  static const neutral = ToneDimension();

  final Set<BannedWord> bannedWords;
  final bool short;
  final bool gentle;
  final bool literal;
  final bool noExclamation;
  final bool noWillpowerLanguage;
  final bool oneIdeaPerMessage;

  /// No diet, supplement, exercise or weight loss is presented as a cure or
  /// a fix. pain-fatigue [P1] 1.11.14, 1.12.15, 1.12.24, [P5], [P8], [P9]
  /// (C); README [O9], [O10] (A).
  final bool noCureClaims;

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
    noCureClaims: values.any((v) => v.noCureClaims),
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
      other.oneIdeaPerMessage == oneIdeaPerMessage &&
      other.noCureClaims == noCureClaims;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(keys),
    short,
    gentle,
    literal,
    noExclamation,
    noWillpowerLanguage,
    oneIdeaPerMessage,
    noCureClaims,
  );
}

/// D9. Body signals and medicines.
class BodySignalsDimension {
  const BodySignalsDimension({
    this.hungerCheckWithLastMeal = false,
    this.askAppetiteDirection = false,
    this.doseAnchors = const {},
    this.quitWindowEnds,
    this.shortSleepCheck = false,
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

  /// The "Slept badly?" tap: plan, don't target, expect more hunger. gaps
  /// S5 (A for the intake effect); the tap is grade C.
  final bool shortSleepCheck;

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
    shortSleepCheck: values.any((v) => v.shortSleepCheck),
  );

  @override
  bool operator ==(Object other) =>
      other is BodySignalsDimension &&
      other.hungerCheckWithLastMeal == hungerCheckWithLastMeal &&
      other.askAppetiteDirection == askAppetiteDirection &&
      _sameSet(other.doseAnchors, doseAnchors) &&
      other.quitWindowEnds == quitWindowEnds &&
      other.shortSleepCheck == shortSleepCheck;

  @override
  int get hashCode => Object.hash(
    hungerCheckWithLastMeal,
    askAppetiteDirection,
    Object.hashAllUnordered(doseAnchors),
    quitWindowEnds,
    shortSleepCheck,
  );
}

/// A sensory need respected like an allergy (README §3.7 Planning, C). It
/// never masks restriction: falling intake or weight still opens the 0003
/// part 4.4 check-in (MaskingLabel.safeFoods; 0003 part 2.3).
enum SensoryAvoid { textures, strongSmells, mixedFoods, foodsTouching }

/// D10. Food range and substances.
class FoodRangeDimension {
  const FoodRangeDimension({
    this.alcoholAbsent = false,
    this.triggerFoodDistance = false,
    this.safeFoodsFirst = false,
    this.sensoryAvoid = const {},
    this.widening = false,
  });

  static const neutral = FoodRangeDimension();

  /// Alcohol never appears in recipes, plans, swaps or chat.
  final bool alcoholAbsent;

  /// Distance from one trigger food the person picks (03 S1).
  final bool triggerFoodDistance;

  /// Plans and nutrient goals start from the person's safe foods.
  /// other-and-model A1 (C).
  final bool safeFoodsFirst;

  /// Sensory needs the person named. README §3.7 Planning (C).
  final Set<SensoryAvoid> sensoryAvoid;

  /// "Help widening your foods": one tiny step a week, chosen by the person
  /// (wave2-evidence [Q12], C; no evidence for self-guided widening in an
  /// app, §2.3). Removed under the eating-disorder gate here; the resolver
  /// also keeps it off under 18 or with a low adult BMI (adaptation.dart),
  /// and `arfid-widening-guard` stops it on falling weight or intake.
  final bool widening;

  /// Union, except trigger-food distance and widening are removed while the
  /// eating-disorder gate applies (README §4 D10; gaps S2; exposure is
  /// clinician-led, [O33], [Q12]).
  static FoodRangeDimension combine(Iterable<FoodRangeDimension> values, {bool eatingDisorderGate = false}) =>
      FoodRangeDimension(
        alcoholAbsent: values.any((v) => v.alcoholAbsent),
        triggerFoodDistance: !eatingDisorderGate && values.any((v) => v.triggerFoodDistance),
        safeFoodsFirst: values.any((v) => v.safeFoodsFirst),
        sensoryAvoid: {for (final v in values) ...v.sensoryAvoid},
        widening: !eatingDisorderGate && values.any((v) => v.widening),
      );

  @override
  bool operator ==(Object other) =>
      other is FoodRangeDimension &&
      other.alcoholAbsent == alcoholAbsent &&
      other.triggerFoodDistance == triggerFoodDistance &&
      other.safeFoodsFirst == safeFoodsFirst &&
      _sameSet(other.sensoryAvoid, sensoryAvoid) &&
      other.widening == widening;

  @override
  int get hashCode =>
      Object.hash(alcoholAbsent, triggerFoodDistance, safeFoodsFirst, Object.hashAllUnordered(sensoryAvoid), widening);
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
    if (feedback.minTrendWeeks case final n? when n < 1) throw UnresolvedClash('Trend shorter than 1 week');
    for (final w in reminderStyle.quietWindows) {
      if (!w.isValid) throw UnresolvedClash('Quiet window outside the day');
    }
    for (final m in bodySignals.doseAnchors) {
      if (m < 0 || m >= 24 * 60) throw UnresolvedClash('Dose anchor outside the day');
    }
    for (final w in tone.bannedWords) {
      if (w.en.trim().isEmpty || w.ro.trim().isEmpty) throw UnresolvedClash('Banned word missing a language');
    }
  }

  /// True when every protective output here is at least as protective as
  /// in [other]: goal pace, deficit pause, activity stance, feedback form,
  /// trend smoothing, alcohol absent, streaks hidden, no resetting counters,
  /// ring threshold, plan horizon, fewest choices, no fasting plans, quiet
  /// windows (a superset, minute by minute), safe-food days never a lapse,
  /// no cure claims, safe foods first, sensory needs (a superset), banned
  /// words, and the lapse script never compensating.
  bool isAtLeastAsProtectiveAs(Dimensions other) =>
      goal.pace.index >= other.goal.pace.index &&
      goal.activity.index >= other.goal.activity.index &&
      (planning.noFastingPlans || !other.planning.noFastingPlans) &&
      _quietCovers(reminderStyle, other.reminderStyle) &&
      (feedback.minTrendWeeks ?? 0) >= (other.feedback.minTrendWeeks ?? 0) &&
      (lapse.safeFoodDaysNeverLapse || !other.lapse.safeFoodDaysNeverLapse) &&
      (tone.noCureClaims || !other.tone.noCureClaims) &&
      (foodRange.safeFoodsFirst || !other.foodRange.safeFoodsFirst) &&
      foodRange.sensoryAvoid.containsAll(other.foodRange.sensoryAvoid) &&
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

  /// Every minute [other] keeps quiet, [mine] keeps quiet too.
  static bool _quietCovers(ReminderStyleDimension mine, ReminderStyleDimension other) {
    if (other.quietWindows.isEmpty || mine.quietKeys.containsAll(other.quietKeys)) return true;
    for (var m = 0; m < minutesPerDay; m++) {
      if (other.isQuietAt(m) && !mine.isQuietAt(m)) return false;
    }
    return true;
  }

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
      // Cumulative, as the stances are: a stronger stance keeps every
      // weaker ban, so the model never loses one (bipolar's "more is better"
      // ban survives chronic pain's no-escalation; spec review fix 1).
      if (goal.activity.bansMoreIsBetter) 'no_more_is_better',
      if (goal.activity.bansEscalation) 'no_activity_escalation',
      if (goal.activity.bansActivityNudges) 'no_activity_nudges',
      if (planning.noFastingPlans) 'no_fasting_plans',
      if (tone.noCureClaims) 'no_cure_claims',
      if (foodRange.safeFoodsFirst) 'safe_foods_first',
      if (feedback.nutrientGapsInWords) 'nutrient_gaps_words',
      if (feedback.possibleCausesOnRequest) 'hold_possible_causes',
      if (goal.sleepGoalOffered) 'sleep_goal',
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

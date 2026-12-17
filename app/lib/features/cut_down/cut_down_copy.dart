// Every word the cutting-down screens show (research/behaviour/habits.md,
// "H" below: "Wording rules", S7, "Taste message", "Caffeine withdrawal
// headache", "Who gets what"; 0012 section 5; 0003 parts 1, 3 and 6).
//
// - Reflect, don't confirm: no labels, no "addict", no "detox", no
//   streaks, no "slip", no compensation (H S7, "Wording rules"; B/C).
// - Use "sweet drinks", "fast-food meals", "cups of coffee", "fewer than
//   your usual", "a heavier day", "back to your plan" (H).
// - Caffeine is always "about" (EFSA notes all figures are approximate [9]).
// - No pain reliever is ever named (0003 part 3); no single withdrawal
//   percentage (H).
// - No "should", "must", "missed" or other 0012 section 5 words.
// Fixed engine lines (the taste message, the pain-reliever line, the
// pregnancy headache text, ...) are shown as the engine words them.
// test/features/cut_down/cut_down_copy_test.dart scans every string here.
import 'package:engine/engine.dart';

// Kinds.

String kindName(CutDownKind kind) => switch (kind) {
  CutDownKind.sweetDrinks => 'Fewer sweet drinks',
  CutDownKind.sweets => 'Fewer sweets',
  CutDownKind.caffeine => 'Less coffee or caffeine',
  CutDownKind.fastFood => 'Less fast food or takeaway',
};

String kindBlurb(CutDownKind kind) => switch (kind) {
  CutDownKind.sweetDrinks => 'Soft drinks, juice and sweet coffee-shop drinks, one swap at a time.',
  CutDownKind.sweets => 'Keep the sweet moments you enjoy most; swap the automatic ones.',
  CutDownKind.caffeine => 'Step down slowly, about a cup at a time, so it stays comfortable.',
  CutDownKind.fastFood => 'You name what counts. A quick meal at home for your usual night.',
};

/// What is counted, plural ("sweet drinks", "cups").
String countNoun(CutDownKind kind) => switch (kind) {
  CutDownKind.sweetDrinks => 'sweet drinks',
  CutDownKind.sweets => 'sweet moments',
  CutDownKind.caffeine => 'cups',
  CutDownKind.fastFood => 'fast-food meals',
};

/// How a gated form works, said kindly and with no reason asked (design
/// "Screens"). Null for the full goal. Without [mgShown] no mg are named
/// (H "Progress feedback").
String? formLine(CutDownForm form, {required bool mgShown}) => switch (form) {
  CutDownForm.full => null,
  CutDownForm.swapFirst => 'For now this goal starts with swaps.',
  CutDownForm.addAndSwap => 'For you this goal is about adding and swapping, without counting.',
  CutDownForm.cupsOnly => 'Counted in cups and times of day.',
  CutDownForm.fixedLimit =>
    mgShown ? 'A steady limit of about 200 mg a day, rather than steps.' : 'A steady daily limit, rather than steps.',
  CutDownForm.waitsForDoctor => 'This one starts once your doctor knows.',
  CutDownForm.paused => 'Counting is paused for now.',
};

// The picker.

const pickerEyebrow = 'One goal at a time';
const pickerTitle = 'Cutting down';
const pickerIntro =
    'Pick one thing to have less of, at your pace. You choose the goal and where to end up; '
    'Nouri suggests small steps and never changes a goal for you.';
const yourGoalTag = 'Your goal';
const nextUpTag = 'Next up';
const startLabel = 'Start';
const openLabel = 'Open';
const queueLabel = 'Queue for later';
const startNowLabel = 'Start it now';
const stopGoalLabel = 'Stop this goal';
const stoppedToast = 'Goal stopped. Start another any time.';
const queuedToast = 'Queued. It starts when your goal is done or stopped.';
const oneAtATimeLine = 'One goal at a time. This one can wait in line.';
const maintenanceTag = 'Kept up';

/// Me › "Cutting down" without a goal, and the link on "One small step".
const meRowEmpty = 'One small goal at a time';
const habitLinkLabel = 'Part of your Cutting down goal';

// Setup.

const notAvailableLine = 'This goal is not in Nouri yet.';

/// "Less coffee or caffeine · 3 of 9".
String setupProgress(CutDownKind kind, int step, int of) => '${kindName(kind)} · $step of $of';

String activeGoalLine(CutDownKind kind) => 'Your goal: ${kindName(kind)}.';

String planSentence(String cue, String action) => 'When I $cue, I will $action.';

const dietDrinkNote = 'A diet or zero drink: $dietDrinkLabel.';

/// The in-app evidence note for fast food (H "Less fast food", 0012). The
/// weight sentence is left out under 18, in pregnancy and breastfeeding,
/// and whenever the eating-disorder gate is not negative (0003 parts 4, 5).
String fastFoodEvidence({required bool withWeight}) => [
  if (withWeight) 'Studies link frequent fast food with weight gain.',
  'There are few trials of ways to cut back, and one household trial did not reduce how often people went, so '
      'Nouri uses methods that worked for similar habits: a quick meal planned for your usual night, a plan you '
      'write yourself, and small steps.',
].join(' ');

const setupEyebrow = 'Cutting down';
const nextLabel = 'Next';
const skipLabel = 'Skip';
const notNowLabel = 'Not now';
const startGoalLabel = 'Start the goal';
const startedToast = 'Your goal is on Today. Change or stop it any time.';

const wordsTitle = 'In your words';
const wordsPrompt = 'What would you like to change? Only if you like.';
const wordsLabel = 'In a few words';
const fastFoodWordsPrompt = 'What counts for you? Delivery, the drive-through, pizza night: you name it.';
const fastFoodWordsLabel = 'What counts';
const fastFoodWordIdeas = ['delivery', 'drive-through', 'pizza night', 'the kebab place'];

/// One reflection before any suggestion (H "Wording rules"; 03 S7). Each
/// states an experience, so it shows only when the person's words carry
/// its theme (the engine's reflectionFits); otherwise [neutralReflection].
String reflection(CutDownKind kind) => switch (kind) {
  CutDownKind.sweetDrinks =>
    "It sounds like sweet drinks have become a habit. That's very common, and small swaps work.",
  CutDownKind.sweets =>
    "It sounds like sweet things are hard to stop once you start. That's common, and there are ways to make it easier.",
  CutDownKind.caffeine =>
    "It sounds like coffee is hard to go without. That's very common, and cutting down slowly usually makes it much "
        'easier.',
  CutDownKind.fastFood => "It sounds like ordering in is hard to cut back. That's very common, and small changes work.",
};

/// A reflection that claims no experience: the person's own words, quoted
/// (MI simple reflection, 03 S7; H "Reflect, don't confirm"). Long text is
/// shortened to its first [_quoteLength] characters.
String neutralReflection(String words) {
  final text = words.trim().replaceAll(RegExp(r'\s+'), ' ');
  final quote = text.length > _quoteLength ? '${text.substring(0, _quoteLength).trimRight()}…' : text;
  return 'In your words: "$quote". The next questions fit the plan around that.';
}

const _quoteLength = 120;

/// The person's own word quoted, never asserted, and an offer, not a
/// command (H "Wording rules"; 0012 section 5). [word] is the word as they
/// typed it (the engine's quotableWordIn: "addiction", or the Romanian
/// "dependență" or "adicție"); Nouri never uses these nouns otherwise.
String quotedWord(CutDownKind kind, String word) =>
    'You called it "$word". Whatever we call it, you want fewer ${countNoun(kind)}. '
    'Want to see where they happen?';

/// After nothing typed in "In your words": no reflection of words the
/// person never said (MI spirit, 03 S7).
const reflectionSkippedLine = 'No words needed. The next questions are enough to start.';

/// After loss-of-control words about eating (H "Wording rules": routed, not
/// only reflected). The binge-eating screen is not in Nouri yet. Not for
/// caffeine, which is not about eating; "starts with swaps" is said only
/// where the form is swap-first (formLine).
const lostControlLine =
    "It sounds like eating sometimes feels out of control. That's common and treatable, and a GP can help.";

/// The interim 0003 part 4.4 check-in (design rule 9) after words about
/// coffee or drinks to eat less, or "appetite or weight" as the why.
/// Design wording (C): it states no effect of caffeine on eating (no source
/// found), only what Nouri does (regular meals first: H's binge-eating
/// pathway, gaps S1) and that a GP can help (0003 part 4.4).
const checkInTitle = 'A kind check-in';
const appetiteCheckInLine =
    'Thanks for telling Nouri. Using coffee or drinks to keep hunger away is something a GP can talk through with '
    'you, without judging. Nouri keeps regular meals first. Your goal can still start.';

/// After words about skipping or cutting insulin (0003 part 4.4 (d)).
const insulinCheckInLine =
    "Thanks for telling Nouri. Cutting or skipping insulin can be dangerous, and it's more common than people think. "
    'Your diabetes team or GP can help, without judging.';
const rescreenLabel = 'Answer the eating questions again';

const medicineTitle = 'One question first';
const medicineQuestion = 'Do you take clozapine, lithium, theophylline or an MAO inhibitor?';
const medicineNote = 'Only your answer is kept, never a medicine name.';

String medicineAnswerLabel(CaffeineMedicineAnswer answer) => switch (answer) {
  CaffeineMedicineAnswer.noneOfThese => 'None of these',
  CaffeineMedicineAnswer.yesDoctorKnows => 'Yes, and my doctor knows',
  CaffeineMedicineAnswer.yes => 'Yes',
};

const doctorTitle = 'Your doctor first';
const doctorLine =
    'Talk to your doctor before changing how much caffeine you have. With some medicines, caffeine changes how much '
    'of the medicine is in your body, and decaf counts as a change too.';
const doctorKnowsLabel = 'My doctor knows';

const whyTitle = 'What is it mostly for?';
const whyNote = 'One tap, so the plan fits.';

String whyLabel(CaffeineWhy why) => switch (why) {
  CaffeineWhy.sleep => 'Sleep',
  CaffeineWhy.jitteryOrAnxious => 'Feeling jittery or anxious',
  CaffeineWhy.stomach => 'My stomach',
  CaffeineWhy.money => 'Money',
  CaffeineWhy.healthInGeneral => 'Health in general',
  CaffeineWhy.appetiteOrWeight => 'Appetite or weight',
  CaffeineWhy.other => 'Something else',
};

const notesTitle = 'Before you start';

/// The information lines from H "Who gets what". Without [mgShown] no mg
/// are named (H "Progress feedback").
String noteLine(CutDownNote note, {required bool mgShown}) => switch (note) {
  CutDownNote.doctorFirst => doctorLine,
  CutDownNote.helpfulToCut => 'With your medicine, caffeine stays in your body longer, so less coffee may feel better.',
  CutDownNote.levothyroxineTiming => 'Keep your thyroid tablet and coffee well apart, as now, and the same with decaf.',
  CutDownNote.smokingStopped =>
    'Since you stopped smoking, the same coffee may feel stronger for a few weeks. A one-step cut or half-caf can '
        'help.',
  CutDownNote.smokingRuleFirst =>
    'With your medicine, stopping smoking comes first: talk to your doctor about that change before this one.',
  CutDownNote.stimulantNote => 'If you notice your heart racing or poor sleep, tell your doctor.',
  CutDownNote.tryingToConceive =>
    mgShown
        ? 'A suggestion: end at or under about 200 mg a day, the pregnancy limit, so nothing changes if you become '
              'pregnant.'
        : 'A suggestion: end at or under the pregnancy limit, so nothing changes if you become pregnant.',
  CutDownNote.treatLowNeverCounts => 'Sugar you take to treat a low is never counted.',
  CutDownNote.tellTeamBeforeCut => tellTeamLine,
  CutDownNote.maoiHeadacheRedFlag =>
    'On your medicine, a severe headache, a pounding heart or a stiff neck means call 112 now. Nouri never puts it '
        'down to less coffee.',
  CutDownNote.riseWarning => 'Nouri mentions it if your caffeine suddenly goes up.',
  CutDownNote.proteinFastNight => 'Quick meals on your usual night keep enough protein.',
};

/// H "Cutting sweet drinks on insulin", exact.
const tellTeamLine =
    'If you take insulin or a sulfonylurea, drinking fewer sweet drinks can lower your blood sugar. '
    'Tell your diabetes team, and check your sugar more often for the first weeks.';

/// Lines for the restrictions the person would notice.
String? flagLine(CutDownFlag flag) => switch (flag) {
  CutDownFlag.fluidLimit => 'Swaps keep to your fluid limit: one drink for another, never an extra glass.',
  CutDownFlag.replaceVolume => 'Each drink you cut is swapped for another, so you drink as much as before.',
  CutDownFlag.plainWaterOnly => 'Near your tablet, plain water only.',
  CutDownFlag.conditionLimitSwaps => "Swaps here keep to your condition's limits.",
  CutDownFlag.homeFraming => 'Ideas for home and family.',
  CutDownFlag.fastHoldsSteps => 'During the fast your current step holds; nothing new starts until it ends.',
  CutDownFlag.approachHoldsSteps => approachHoldsLine,
  _ => null,
};

// Baseline.

const baselineTitle = 'A usual day';

/// Fast food is counted by the week (H "Less fast food").
const fastFoodBaselineTitle = 'A usual week';
const caffeineBaselinePrompt = 'What do you usually drink, and when?';
const addDrinkLabel = 'Add this drink';
const removeLabel = 'Remove';
const drinkEyebrow = 'Drink';
const timeEyebrow = 'When';
const sizeEyebrow = 'Cup size';

String drinkName(CaffeineDrink drink) => switch (drink) {
  CaffeineDrink.espresso => 'Espresso',
  CaffeineDrink.filterCoffee => 'Filter coffee',
  CaffeineDrink.largeCafeCoffee => 'Large café coffee',
  CaffeineDrink.instantCoffee => 'Instant coffee',
  CaffeineDrink.blackTea => 'Black tea',
  CaffeineDrink.greenTea => 'Green tea',
  CaffeineDrink.cola => 'Cola',
  CaffeineDrink.energyDrink => 'Energy drink',
  CaffeineDrink.plainChocolate => 'Plain chocolate',
  CaffeineDrink.milkChocolate => 'Milk chocolate',
  CaffeineDrink.caffeineTablet => 'Caffeine tablet',
};

/// A drink as it is now made ("Filter coffee, half-caf").
String drinkLabel(DrinkAt drink) => switch (drink.brew) {
  Brew.regular => drinkName(drink.drink),
  Brew.halfCaf => '${drinkName(drink.drink)}, half-caf',
  Brew.decaf => '${drinkName(drink.drink)}, decaf',
};

String slotName(DaySlot slot) => switch (slot) {
  DaySlot.morning => 'Morning',
  DaySlot.midday => 'Midday',
  DaySlot.afternoon => 'Afternoon',
  DaySlot.evening => 'Evening',
};

String sizeName(CupSize size) => switch (size) {
  CupSize.small => 'Small',
  CupSize.usual => 'Usual',
  CupSize.large => 'Large',
};

/// "Filter coffee at 15:30".
String drinkAtLine(DrinkAt drink) => '${drinkLabel(drink)} at ${clockText(drink.minute)}';

/// A day's caffeine: mg (about) when shown, else cups.
String dayAmount({required double mg, required bool atLeast, required int cups, required bool mgShown}) => mgShown
    ? '${atLeast ? 'At least about' : 'About'} ${aboutMg(mg)} mg a day'
    : '$cups ${cups == 1 ? 'cup' : 'cups'} a day';

String countBaselinePrompt(CutDownKind kind) => switch (kind) {
  CutDownKind.sweetDrinks => 'On a usual day, how many sweet drinks do you have?',
  CutDownKind.sweets => 'On a usual day, how many sweet moments do you have?',
  _ => 'About how many times a week, usually?',
};

String countBaselineNote(CutDownKind kind) => switch (kind) {
  CutDownKind.sweetDrinks => 'A can or glass is about 250 to 330 mL; fruit juice counts. Diet drinks do not.',
  CutDownKind.sweets => 'Cake, biscuits, chocolate, sweets or ice cream. Fruit and plain yoghurt do not count.',
  _ => 'Your own guess is fine.',
};

String bucketLabel(FastFoodBucket bucket) => switch (bucket) {
  FastFoodBucket.none => '0',
  FastFoodBucket.one => '1',
  FastFoodBucket.two => '2',
  FastFoodBucket.three => '3',
  FastFoodBucket.fourToSix => '4–6',
  FastFoodBucket.sevenPlus => '7+',
};

String perDay(int n) => '$n a day';

String perWeek(int n) => '$n a week';

// The goal.

const goalTitle = 'Your goal';
const modeQuestion = 'Have less, or stop one specific thing?';
const reduceLabel = 'Have less';
const stopOneLabel = 'Stop one specific thing';
const stopOneItemLabel = 'Which one thing?';
const firstGoalLine = 'For the first weeks Nouri suggests about a quarter fewer than usual. You can change it.';
const endQuestion = 'Where would you like to end up?';
const timesOutLabel = 'Times out a week';
const lessLabel = 'Less';
const moreLabel = 'More';
const earlierLabel = 'Earlier';
const laterLabel = 'Later';

String endLabel(EndPoint point) => switch (point) {
  EndPoint.oneADay => '1 a day',
  EndPoint.aFewAWeek => 'A few a week',
  EndPoint.onlyWhenOut => 'Only when out',
  EndPoint.none => 'None',
};

String fastFoodTargetLine(int? weekly) => weekly == null
    ? 'A better order when you go, rather than fewer times.'
    : 'One fewer a week than usual: ${perWeek(weekly)}.';

String caffeineGoalLabel(CaffeineGoal goal) => switch (goal) {
  CaffeineGoal.lessCoffee => 'Less coffee',
  CaffeineGoal.lessCaffeine => 'Less caffeine overall',
  CaffeineGoal.noneAfterLunch => 'No caffeine after lunch',
  CaffeineGoal.coffeeFree => 'Coffee-free',
};

const coffeeCupsLabel = 'Cups of coffee a day';
const mgTargetLabel = 'About mg a day';
const bedtimeLabel = 'Your usual bedtime';

String cutOffLine(int bedtime) =>
    'No caffeine after ${clockText(cutOffMinute(bedtime))}, about 9 hours before your bedtime.';

/// The limit that applies: in mg when mg are shown, else as cups of [cup]
/// (the engine's limitUnitCup: name and mg from the same drink, never an
/// energy drink, cola or tablet under 18), else with no number at all (H
/// "Progress feedback": no mg with numbers off or under 18).
String limitLine(CaffeineLimit limit, {required bool mgShown, DrinkAt? cup}) {
  if (mgShown) return 'Your limit: about ${aboutMg(limit.mgPerDay)} mg a day.';
  final cupMg = cup?.mg;
  final cups = cup == null || cupMg == null ? 0 : cupsWithin(limit.mgPerDay, cupMg);
  if (cup == null || cups == 0) return limitNoNumberLine;
  return 'Your limit: about $cups ${drinkName(cup.drink).toLowerCase()}${cups == 1 ? '' : 's'} a day.';
}

/// [limitLine] when no usual drink can word it.
const limitNoNumberLine = 'Nouri keeps a daily caffeine limit for you and says if a day goes over it.';

// The taper.

const taperTitle = 'Step by step';
const taperIntro = 'About 6 weeks, one change a week. Hold any step for as long as you like.';
const stepByStepLabel = 'Step by step';
const stopAllLabel = 'Stop all at once';
const quarterStepsLabel = 'Bigger steps, a quarter of the start';
const alreadyThereLine = 'Your usual day is already there. Nouri keeps it as it is.';

String changeLine(TaperChange change) {
  final from = '${drinkLabel(change.from).toLowerCase()} at ${clockText(change.from.minute)}';
  final to = change.to;
  if (to == null) return 'The $from goes';
  if (to.drink == CaffeineDrink.energyDrink) return 'The $from becomes half a can';
  return switch (to.brew) {
    Brew.halfCaf => 'The $from becomes half-caf',
    Brew.decaf => 'The $from becomes decaf',
    Brew.regular => 'The $from changes',
  };
}

/// "Week 2: the filter coffee at 13:00 becomes decaf · about 200 mg".
String taperWeekLine(int index, TaperWeek week, {required bool mgShown}) {
  final changes = [for (final c in week.changes) changeLine(c)].join('; ').toLowerCase();
  final amount = mgShown ? 'about ${aboutMg(week.mg)} mg' : '${week.cups} ${week.cups == 1 ? 'cup' : 'cups'}';
  return 'Week ${index + 1}: $changes · $amount${week.overStep ? ' (a bigger change: holding is fine)' : ''}';
}

// Swaps and ideas.

const swapTitle = 'One swap to try';
const swapNote = 'Pick one, or skip. You can change it later.';
const decafNote = 'Decaf has a little caffeine, which is fine for most goals.';

String caffeineSwapLabel(CaffeineSwap swap) => switch (swap) {
  CaffeineSwap.halfCaf => 'Half-caf in the same cup',
  CaffeineSwap.decaf => 'Decaf in the same cup',
  CaffeineSwap.blackTea => 'Tea instead of coffee',
  CaffeineSwap.herbalTea => 'Herbal tea',
  CaffeineSwap.water => 'Water',
  CaffeineSwap.breakRitual => 'A 5-minute walk instead of a coffee break',
};

const sparklingSwap = 'Sparkling water with lemon, mint or cucumber';
const dietDrinkSwap = 'A diet or zero drink';

const coffeeSwap = 'Coffee without sugar';

/// The sweet-drink swaps in H's order (H "Swaps"; S3). No coffee swap under
/// 18 (H "Caffeine hidden in swaps": a swap must not add caffeine there).
List<String> sweetDrinkSwaps({required bool dietDrinks, required bool sparkling, bool coffee = true}) => [
  'Water',
  if (sparkling) sparklingSwap,
  'Unsweetened tea, hot or cold',
  if (coffee) coffeeSwap,
  if (sparkling) 'Half juice, half sparkling water',
  if (dietDrinks) dietDrinkSwap,
];

/// The sweets swaps (H "Swaps"). Under condition limits or the MAO-inhibitor
/// tyramine rule (0003 part 3) only the ones that add nothing new to check.
List<String> sweetsSwaps({required bool conditionLimits, bool tyramine = false}) => [
  if (!conditionLimits && !tyramine) 'Fruit with yoghurt',
  'A smaller portion of the real thing, eaten slowly',
  if (!conditionLimits && !tyramine) 'Nuts',
  'A hot drink',
];

/// "Better order when you go" (H "Less fast food"), plus the planned quick
/// meal (H S6). Under condition limits or the tyramine rule, nothing that
/// adds a food to check (design: the limits apply "also on better order").
List<String> fastFoodSwaps({required bool dietDrinks, bool conditionLimits = false, bool tyramine = false}) => [
  'A quick meal at home on your usual night',
  'A regular size, not large',
  dietDrinks ? 'Water or a diet drink instead of a sugary one' : 'Water instead of a sugary drink',
  if (!conditionLimits && !tyramine) 'Add a salad or vegetable side',
  'Share the fries',
  'Grilled, not fried',
];

/// A swap that changes the day's caffeine by about a cup or a quarter, for
/// the groups H names (H "More fixed rules": "Caffeine hidden in swaps").
/// [change] is in mg a day, up or down; mg only when numbers are shown.
String swapCaffeineLine(double change, {required bool mgShown}) {
  final up = change > 0;
  if (mgShown) {
    return up
        ? 'This swap adds about ${aboutMg(change.abs())} mg of caffeine a day.'
        : 'This swap lowers your caffeine by about ${aboutMg(change.abs())} mg a day.';
  }
  return up ? 'This swap adds caffeine to your day.' : 'This swap lowers your caffeine noticeably.';
}

const environmentTitle = 'One change around you';

/// The one food-distance idea: sweets out of sight and farther away (H S5
/// [83]; "Sweets" step 7: distance only with a negative binge-eating screen).
const sweetsDistanceIdea = 'Sweets in a box you cannot see into, on a high shelf';

/// Environment ideas (H S5 and per goal). Without [distance] (the engine's
/// `noDistance`, and the add-and-swap form: H "Who gets what", no food
/// distance) the food-distance idea is left out; the pack size, a smaller
/// glass and things in view stay (they move no food away, [82]). The
/// energy-drink idea only when the person has energy drinks.
List<String> environmentIdeas(CutDownKind kind, {required bool energyDrinks, required bool distance}) => switch (kind) {
  CutDownKind.sweetDrinks => [
    'No multipack of soft drinks at home, or the smallest pack',
    'Water where you can see it',
    'A smaller glass',
  ],
  CutDownKind.sweets => [if (distance) sweetsDistanceIdea, 'Fruit where you can see it'],
  CutDownKind.caffeine => [
    'A smaller cup',
    'Decaf next to the regular beans',
    'The machine set to decaf after noon',
    if (energyDrinks) 'No energy drinks in the fridge',
  ],
  CutDownKind.fastFood => [
    'Delivery-app notifications off',
    'The app off your home screen',
    'The saved card removed from the app',
    'One quick meal in the freezer',
  ],
};

// The plan.

const planTitle = 'An if-then plan';
const planLine =
    'A plan works best for your biggest moment, after a week or two of noticing. Make one now only if you like.';
const makePlanLabel = 'Make a plan now';
const planCueLabel = 'When I…';
const planActionLabel = 'I will…';
const planAvoidLine = 'Plans that say what you will do work better. What could you have or do instead?';

String existingPlanLine(String sentence) => 'You already have a plan: $sentence';
const replacePlanLabel = 'Use the new one';
const queuePlanLabel = 'Keep mine; save the new one';

/// If-then ideas from H, as (when, then).
List<(String, String)> planIdeas(CutDownKind kind) => switch (kind) {
  CutDownKind.caffeine => [
    ('feel the afternoon slump', 'take a 5-minute walk and drink a glass of water'),
    ('am at the office machine after lunch', 'press decaf'),
    ('meet a friend for coffee', 'order a half-caf'),
  ],
  CutDownKind.sweetDrinks => [
    ('sit down for lunch', 'have sparkling water with lemon'),
    ('feel thirsty in the afternoon', 'have a glass of cold tea'),
  ],
  CutDownKind.sweets => [
    ('want something sweet at my desk in the afternoon', 'have the fruit I packed'),
    ('am at the till and see chocolate', 'pick up chewing gum'),
  ],
  CutDownKind.fastFood => [
    ('am tired on Friday evening', 'make the 15-minute wrap'),
    ('open the delivery app', "look at tonight's quick meal first"),
    ('go to the drive-through', 'order a regular size with water'),
  ],
};

// The cue reminder (0012; H "Reminders").

const cueTitle = 'A reminder before your moment';
const cueLine =
    'Optional. One reminder at a time you choose, on the days you choose. You can change or remove it later.';

/// The engine puts the cue in place of the earliest check-in in force that
/// day (reminders.dart), so the line names none.
const cueBudgetNote = 'On your plan days it takes the place of one check-in, so you get no extra reminders.';

/// A cue time inside the quiet hours is never sent (0012).
const cueQuietLine = 'That time is inside your quiet hours, so this one would stay quiet. Pick another time.';
const remindMeLabel = 'Remind me';
const cueTimeLabel = 'Time';
const cueOffLine = 'Reminders are off in Me, so this one would stay quiet.';
const removeCueLabel = 'Remove the reminder';

String cueSetLine(int minute) => 'Reminder before your moment: ${clockText(minute)}.';

String cueGenericLine(int minute) => 'It says only "Your ${clockText(minute)} plan".';

const weekdayLetters = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

// The card on Today.

const cardEyebrow = 'Cutting down';
const changeLabel = 'Change';
const todayLabel = 'Today';
const addOneLabel = 'Add one';
const takeOneBackLabel = 'Take one back';
const moreThanPlannedLabel = 'Had more than planned';
const celebrationLabel = 'Today is a celebration';
const specialWeekLine = 'A special week: shown, not judged.';
const somethingWrongLabel = 'Something feels wrong';
const holdLabel = 'Hold this step';
const backStepLabel = 'Go back one step';
const nextStepLabel = 'Yes, next step';
const notYetLabel = 'Not yet';
const easeLabel = 'Make it easier';
const keepLabel = 'Keep it';
const tryItLabel = 'Try it';
const keepGoingLabel = 'Keep going';
const heldToast = 'Holding this step. Stay as long as you need.';
const backToast = 'Back one step. Take your time.';
const nextToast = 'Next step set. Hold it any time.';
const cueChipsEyebrow = 'What was going on? Only if you like';
const lostControlChip = 'It felt out of control';
const treatingLowChip = 'Treating a low';

String cueChipLabel(CueChip chip) => switch (chip) {
  CueChip.atHome => 'At home',
  CueChip.atWork => 'At work',
  CueChip.out => 'Out',
  CueChip.alone => 'Alone',
  CueChip.withOthers => 'With others',
  CueChip.tired => 'Tired',
  CueChip.stressed => 'Stressed',
  CueChip.bored => 'Bored',
  CueChip.treat => 'A treat',
};

String countToday(int n) => '$n today';

String countWeek(int n, int? goal, CutDownKind kind) =>
    goal == null ? 'This week: $n ${countNoun(kind)}' : 'This week: $n, your goal is ${perWeek(goal)}';

String daysAtOrUnderLine(int days) => '$days ${days == 1 ? 'day' : 'days'} at or under your goal this month';

String swapLine(String swap) => 'Your swap: $swap';

String environmentLine(String idea) => 'Around you: $idea';

String advanceLine(int next) => 'Ready for the next step? ${perWeek(next)}.';

const advanceFastFoodLine = 'Ready for the next step on your ladder?';
const easeLine = 'This step feels big right now. Make it easier for a while?';
const betterOrderLine = 'One fewer has been hard to fit in. Try a better order when you go instead?';

String fastFoodStepLine(FastFoodStep step) => switch (step) {
  FastFoodStep.oneFewer => 'Now: one fewer a week than usual.',
  FastFoodStep.planReplacementNight => 'Now: a planned quick meal on your usual night.',
  FastFoodStep.betterOrder => 'Now: a better order when you go.',
  FastFoodStep.ownCeiling => 'Now: your own ceiling.',
};

/// The goal reached (H S9). An end of none is worded as what the person did,
/// not as a count of zero (H "Progress feedback": identity from action), and
/// claims only what was recorded: the plan kept, never how (H "Reflect,
/// don't confirm"; fix round 2026-12-17).
String reachedLine(CutDownKind kind, int? weekly) => switch (weekly) {
  null => "You've kept to your goal for a month.",
  0 => "You've kept to your plan for a month.",
  final n => "You've kept to ${perWeek(n)} for a month.",
};

const caffeineReachedLine = "You've kept to your caffeine goal for 4 weeks.";
const maintenanceQuestion = 'What would you like now?';

String maintenanceLabel(MaintenanceMode mode) => switch (mode) {
  MaintenanceMode.keepCounting => 'Keep counting',
  MaintenanceMode.weeklyEstimate => 'A weekly estimate',
  MaintenanceMode.stopTracking => 'Stop tracking',
};

/// The weekly estimate (H S9), with what is counted. Caffeine has none
/// (the engine's maintenanceModes).
String estimateQuestion(CutDownKind kind) => 'About how many ${countNoun(kind)} this week?';
const saveLabel = 'Save';
const estimateSavedToast = 'Saved. Thanks.';
const driftLine = 'The last two weeks were above your goal. Want to restart at your last step?';
const restartLabel = 'Restart at my last step';
const holdForNowLine = 'This step holds for now.';

/// The regular-eating anchor (H "Sweets" step 3).
const anchorLine = 'Some of these come after 4 hours or more without eating. A planned snack at that time comes first.';
const anchorPlanLabel = 'Plan a snack';
const anchorCue = 'have gone 4 hours without eating';
const overPrecisionLine =
    'Counting can start to feel like a lot. Rounding is fine, and so is counting less often. '
    'If you like, answer the eating questions again.';

String insightLine(CueInsight insight, CutDownKind kind) {
  final where = switch (insight.cue) {
    null => '',
    final cue => ', ${cueChipLabel(cue).toLowerCase()}',
  };
  return 'Most of your ${countNoun(kind)} are ${clockText(insight.fromMinute)}–${clockText(insight.toMinute)}$where.';
}

// Caffeine on the card.

const planThisWeekEyebrow = "This week's plan";
const tapHintLine = 'Tap a drink when you have one.';

String caffeineToday({required double mg, required bool atLeast, required int cups, required bool mgShown}) => mgShown
    ? 'Today: ${atLeast ? 'at least about' : 'about'} ${aboutMg(mg)} mg'
    : 'Today: $cups ${cups == 1 ? 'cup' : 'cups'}';

String tapLabel(DrinkAt drink) => drinkLabel(drink);

/// What a screen reader says for a drink pill: a tap adds one.
String tapSemanticsLabel(DrinkAt drink) => 'Add one: ${tapLabel(drink)}';

String nextChangeLine(TaperWeek week) => 'Ready for the next step? ${changeLine(week.changes.first)}.';

/// The next change is bigger than a step: holding is the default (taper
/// `overStep`; H step 4).
const biggerChangeNote = 'It is a bigger change than a usual step, so holding is fine too.';
const overLimitLine = "That's over your limit today. A half-caf or decaf can help tomorrow.";

/// Neutral on purpose: nothing about withdrawal before the red flags are
/// asked (H "Caffeine withdrawal headache").
const checkInDueLine = 'A quick check-in after your last step.';
const checkInLabel = 'Check in';
const stopAllCardLine = 'You chose to stop all at once. Count what you have, if you like.';

String atOnceLine(double mg) =>
    "That's about ${aboutMg(mg)} mg of caffeine at once; EFSA's single-dose level for adults is 200 mg.";

const riseMaoiLine =
    'Your caffeine went up a lot today. On your medicine that can bring a headache or high blood pressure; '
    'if you feel unwell, see a doctor.';
const riseCypLine = 'Your caffeine went up a lot today. With your medicine it stays in your body longer.';

/// On lithium a sudden rise opens the lithium check-in (0003 part 2.1).
const riseLithiumLine = 'Your caffeine went up a lot today. On lithium, a quick check-in is worth it.';

// Pauses and holds (phase 6 plug-in).

/// Phase 6's safety pause: no reason is named.
const safetyPauseLine = 'Your goal is paused for now. Nothing is counted and nothing new is asked of you.';

/// The hydration watch (0003 part 5).
const hydrationPauseLine = 'Counting is paused for now, so drinking enough comes first.';

/// An approach's low period (phase 6 D1 noNewGoals).
const approachHoldsLine = 'For now your current step holds; nothing new starts.';
const approachNoNewGoalLine = 'For now Nouri starts no new goal. It will be here when you want it.';

/// The lines for a paused goal, one per reason (lost control first: it
/// routes to a GP).
List<String> pauseLines(Set<CutDownPauseReason> reasons) => [
  if (reasons.contains(CutDownPauseReason.lostControl)) lostControlPauseLine,
  if (reasons.contains(CutDownPauseReason.safetyPause)) safetyPauseLine,
  if (reasons.contains(CutDownPauseReason.hydration)) hydrationPauseLine,
  if (reasons.contains(CutDownPauseReason.fourFour) || reasons.isEmpty) 'Counting is paused for now.',
];

// The medicine question without the consent (0003 part 6).

const medicineConsentLine =
    'To ask about your medicines, Nouri needs your yes to keep conditions, medicines and limits. '
    'Switching it off later deletes them, and this answer too.';
const medicineConsentLabel = 'Keep conditions, medicines and limits';

// The lapse sheet (04 S3; H "Lapses").

const lapseTitle = 'Had more than planned?';
const lapseSubtitle = "That's one day. Tomorrow's plan is the same.";
const lapseNextEyebrow = 'One next step';
const lapseBackLabel = 'Back to my plan tomorrow';
const lapseBackToast = "Fine. Tomorrow's plan is the same.";
const lapsePlanLabel = 'Add this moment to my plan';
const lapseNothingLabel = 'Nothing now';
const lapseNothingToast = 'OK. Nothing else to do.';
const lapseLostControlLine =
    "It sounds like eating felt out of control. That's common and treatable, and a GP can help.";

// The withdrawal check-in (H "Withdrawal-aware messages"; headache.dart).

const headacheTitle = 'How are you feeling?';

/// Neutral on purpose: the withdrawal wording ([commonLine]) shows only
/// after the red flags, at level 0 (H "Caffeine withdrawal headache").
const headacheSubtitle = 'Any headache or tiredness today? Pick what fits.';
const redFlagsEyebrow = 'A few quick questions first';
const yesLabel = 'Yes';
const noLabel = 'No';
const continueLabel = 'Continue';
const doneLabel = 'Done';

String headacheAnswerLabel(HeadacheAnswer answer) => switch (answer) {
  HeadacheAnswer.fine => 'Fine',
  HeadacheAnswer.aBit => 'A bit',
  HeadacheAnswer.hard => 'Hard',
  HeadacheAnswer.veryBad => 'Very bad or unusual',
};

/// The red-flag questions (headache.dart; worded from NHS "Headaches" and
/// SNNOOP10 as research/behaviour/headache-check.md L3–L9 set out, checked
/// 2026-12-17; thunderclap, confusionOrFainting and newKind widened to NICE
/// CG150 1.1.1 the same day, G1–G3). Romanian: [redFlagQuestionRo].
String redFlagQuestion(RedFlag flag) => switch (flag) {
  RedFlag.thunderclap =>
    'Did it start suddenly, and either reach its worst within about 5 minutes or become extremely painful?',
  RedFlag.feverStiffNeckOrRash =>
    'Do you have a very high temperature, a stiff neck, a rash, or does bright light bother '
        'your eyes?',
  RedFlag.fever => 'Do you have a fever, or feel hot and shivery?',
  RedFlag.confusionOrFainting =>
    'Any confusion, trouble remembering things, a change in personality or behaviour, drowsiness, fainting or a '
        'seizure?',
  RedFlag.neurologicalSigns =>
    'Any new weakness, numbness, trouble speaking, walking or keeping your balance, or double or lost vision?',
  RedFlag.headInjury => 'Did it start after a head injury?',
  RedFlag.pregnancySigns => 'Any changes in your sight, swelling of your face or hands, or pain under your ribs?',
  RedFlag.coughStrainOrPosture =>
    'Does coughing, sneezing, straining or exercise bring it on, or is it worse lying down or standing?',
  RedFlag.worseDayByDay => 'Is it getting worse day by day?',
  RedFlag.newKind => 'Is this a new kind of headache for you, or very different from your usual headaches?',
  RedFlag.cancerOrWeakImmunity => 'Have you had cancer or a weakened immune system?',
  RedFlag.painfulRedEye => 'Is one eye red and painful, or is anything new wrong with your eyes or sight?',
  RedFlag.vomiting => 'Are you being sick (vomiting)?',
  RedFlag.jawOrScalp => 'Does your jaw hurt when you eat, or is your scalp sore or tender?',
  RedFlag.newMedicine => 'Did you start a new medicine just before this headache began?',
  RedFlag.lithiumConfusion => 'Are you confused, or is your thinking muddled?',
  RedFlag.lithiumUnsteady => 'Is your walking unsteady?',
  RedFlag.lithiumShaking => 'Any large, jerky shaking, worse than usual?',
  RedFlag.lithiumShakingMild => 'Are you a bit more shaky than usual?',
  RedFlag.lithiumVomitingOrDiarrhoea => 'Have you been sick or had diarrhoea in the last few days?',
  RedFlag.maoiHeartOrNeck => 'Is your heart pounding, or is your neck stiff?',
  RedFlag.pregnancyFever =>
    'If you are pregnant or gave birth in the last 6 weeks: do you have a fever, or feel flu-like?',
};

const birthQuestion = 'Have you given birth in the last 6 weeks?';

/// ICHD-3 8.2's lower threshold (headache-check.md L11).
const painRelieversQuestion = 'Have you needed a pain reliever on 10 or more days in the last month?';

/// ICHD-3 8.3.1 C2b across steps (headache-check.md L10): asked with any
/// headache, as the step count restarts at each step.
const overAWeekQuestion = 'Has this headache been there most days for more than a week?';
const levelTwoLine =
    'Please see a doctor soon about this headache, today if you can. It is not something to put down to less '
    'coffee.';

/// The engine's level-1 lines (cutDownSafetyCopy, English).
const levelOneLine = headacheAskGpText;
const notUsualPatternLine = headacheNotUsualPatternText;
const newMedicineLine = headacheNewMedicineText;

/// [notUsualPatternLine] before any step was taken (the baseline week, the
/// fixed limit, no goal): the same level 1, without "after a caffeine step".
const notUsualNoStepLine =
    "This headache doesn't look like the usual one from cutting down caffeine, so it is worth a talk with your GP.";

/// Romanian for [notUsualNoStepLine] (native review pending, as below).
const notUsualNoStepLineRo =
    'Această durere de cap nu seamănă cu cea obișnuită de la reducerea cofeinei, așa că merită discutată cu medicul '
    'de familie.';

/// H "Withdrawal-aware messages", verbatim after its question, then its
/// offer ([holdOfferLine]).
const commonLine =
    "That's common in the first couple of days. For most people it passes within a few days to a week; sometimes it "
    'takes up to about 9 days.';
const holdOfferLine = 'Want to hold this step?';

/// "Very bad or unusual" with no to every red flag, at level 0: never called
/// "common" (the person has just called it unusual), and hold is pre-selected
/// as for "hard". Added 2026-12-17 after the browser review, a tightening; no
/// behaviour evidence exists either way (a Nouri choice, C).
const veryBadLine =
    'Thanks for telling Nouri. None of those signs is there, but a very bad or unusual headache is still worth a '
    'talk with your GP.';

/// Shown at the top of the check-in when the app is in Romanian: the
/// check-in is still in English (its Romanian waits for a native speaker's
/// review), so the person knows the safety questions are not hidden from
/// them. Formal and informal, by the form of address. Added 2026-12-17 after
/// the browser review.
const englishOnlyNoteRoFormal =
    'Întrebările de siguranță sunt deocamdată în engleză. Dacă nu sunteți sigur(ă) și vă simțiți foarte rău, '
    'sunați la 112.';
const englishOnlyNoteRoInformal =
    'Întrebările de siguranță sunt deocamdată în engleză. Dacă nu ești sigur(ă) și te simți foarte rău, sună la 112.';
const fineLine = 'Good. Keep going at your pace.';

/// Romanian for the check-in questions (the cutting-down screens are in
/// English for now; these wait for the screens' Romanian, and, as the
/// rest of Nouri's Romanian, for a native speaker's review). The thunderclap,
/// confusionOrFainting and newKind lines were reworded for NICE CG150 on
/// 2026-12-17 (G1–G3): native review pending.
String redFlagQuestionRo(RedFlag flag) => switch (flag) {
  RedFlag.thunderclap =>
    'A început brusc și fie a ajuns la maximum în aproximativ 5 minute, fie a devenit extrem de dureroasă?',
  RedFlag.feverStiffNeckOrRash =>
    'Aveți febră foarte mare, gâtul înțepenit, o erupție pe piele, sau vă deranjează ochii lumina puternică?',
  RedFlag.fever => 'Aveți febră, sau aveți senzație de căldură și frisoane?',
  RedFlag.confusionOrFainting =>
    'Aveți confuzie, greutăți în a vă aminti lucruri, o schimbare de personalitate sau de comportament, somnolență, '
        'leșin sau o criză?',
  RedFlag.neurologicalSigns =>
    'Aveți o slăbiciune nouă, amorțeală, greutăți la vorbit, la mers sau în a vă ține echilibrul, ori vedeți '
        'dublu sau nu mai vedeți?',
  RedFlag.headInjury => 'A început după o lovitură la cap?',
  RedFlag.pregnancySigns => 'Aveți tulburări de vedere, umflături pe față sau pe mâini, ori durere sub coaste?',
  RedFlag.coughStrainOrPosture =>
    'O declanșează tusea, strănutul, efortul sau sportul, ori e mai rea culcat sau în picioare?',
  RedFlag.worseDayByDay => 'Se înrăutățește de la o zi la alta?',
  RedFlag.newKind =>
    'Este un fel nou de durere de cap pentru dumneavoastră, sau este foarte diferită de durerile de cap pe care le '
        'aveți de obicei?',
  RedFlag.cancerOrWeakImmunity => 'Ați avut cancer sau aveți imunitatea slăbită?',
  RedFlag.painfulRedEye => 'Aveți un ochi roșu și dureros, sau ceva nou în neregulă cu ochii sau cu vederea?',
  RedFlag.vomiting => 'Aveți vărsături (vomitați)?',
  RedFlag.jawOrScalp => 'Vă doare maxilarul când mâncați, sau vă doare ori e sensibilă pielea capului?',
  RedFlag.newMedicine => 'Ați început un medicament nou chiar înainte să înceapă această durere de cap?',
  RedFlag.lithiumConfusion => 'Sunteți confuz sau aveți gândurile încâlcite?',
  RedFlag.lithiumUnsteady => 'Mergeți nesigur pe picioare?',
  RedFlag.lithiumShaking => 'Aveți un tremur mare, sacadat, mai rău decât de obicei?',
  RedFlag.lithiumShakingMild => 'Tremurați puțin mai mult decât de obicei?',
  RedFlag.lithiumVomitingOrDiarrhoea => 'Ați vărsat sau ați avut diaree în ultimele zile?',
  RedFlag.maoiHeartOrNeck => 'Vă bate inima foarte tare, sau aveți gâtul înțepenit?',
  RedFlag.pregnancyFever =>
    'Dacă sunteți însărcinată sau ați născut în ultimele 6 săptămâni: aveți febră sau vă simțiți ca la gripă?',
};

/// Romanian for [painRelieversQuestion] and [overAWeekQuestion] (native
/// review pending, as above).
const painRelieversQuestionRo = 'Ați avut nevoie de un calmant în 10 sau mai multe zile în ultima lună?';
const overAWeekQuestionRo = 'Durerea de cap a fost prezentă în cele mai multe zile, mai mult de o săptămână?';
const stepHeldLine = 'Nouri holds this step for now.';
const keepStepLabel = 'Keep going';

/// Every fixed string above, for the copy test (the functions are checked
/// over every value of their inputs there).
const cutDownFixedStrings = [
  notAvailableLine,
  riseLithiumLine,
  safetyPauseLine,
  hydrationPauseLine,
  approachHoldsLine,
  approachNoNewGoalLine,
  medicineConsentLine,
  medicineConsentLabel,
  dietDrinkNote,
  pickerEyebrow,
  pickerTitle,
  pickerIntro,
  yourGoalTag,
  nextUpTag,
  startLabel,
  openLabel,
  queueLabel,
  startNowLabel,
  stopGoalLabel,
  stoppedToast,
  queuedToast,
  oneAtATimeLine,
  maintenanceTag,
  meRowEmpty,
  habitLinkLabel,
  setupEyebrow,
  nextLabel,
  skipLabel,
  notNowLabel,
  startGoalLabel,
  startedToast,
  wordsTitle,
  wordsPrompt,
  wordsLabel,
  fastFoodWordsPrompt,
  fastFoodWordsLabel,
  ...fastFoodWordIdeas,
  reflectionSkippedLine,
  lostControlLine,
  checkInTitle,
  appetiteCheckInLine,
  insulinCheckInLine,
  rescreenLabel,
  medicineTitle,
  medicineQuestion,
  medicineNote,
  doctorTitle,
  doctorLine,
  doctorKnowsLabel,
  whyTitle,
  whyNote,
  notesTitle,
  tellTeamLine,
  baselineTitle,
  fastFoodBaselineTitle,
  caffeineBaselinePrompt,
  addDrinkLabel,
  removeLabel,
  drinkEyebrow,
  timeEyebrow,
  sizeEyebrow,
  goalTitle,
  modeQuestion,
  reduceLabel,
  stopOneLabel,
  stopOneItemLabel,
  firstGoalLine,
  endQuestion,
  timesOutLabel,
  lessLabel,
  moreLabel,
  earlierLabel,
  laterLabel,
  coffeeCupsLabel,
  mgTargetLabel,
  bedtimeLabel,
  taperTitle,
  taperIntro,
  stepByStepLabel,
  stopAllLabel,
  quarterStepsLabel,
  alreadyThereLine,
  swapTitle,
  swapNote,
  decafNote,
  sparklingSwap,
  dietDrinkSwap,
  environmentTitle,
  planTitle,
  planLine,
  makePlanLabel,
  planCueLabel,
  planActionLabel,
  planAvoidLine,
  replacePlanLabel,
  queuePlanLabel,
  cueTitle,
  cueLine,
  cueBudgetNote,
  cueQuietLine,
  remindMeLabel,
  cueTimeLabel,
  cueOffLine,
  removeCueLabel,
  ...weekdayLetters,
  cardEyebrow,
  changeLabel,
  todayLabel,
  addOneLabel,
  takeOneBackLabel,
  moreThanPlannedLabel,
  celebrationLabel,
  specialWeekLine,
  somethingWrongLabel,
  holdLabel,
  backStepLabel,
  nextStepLabel,
  notYetLabel,
  easeLabel,
  keepLabel,
  tryItLabel,
  keepGoingLabel,
  heldToast,
  backToast,
  nextToast,
  cueChipsEyebrow,
  lostControlChip,
  treatingLowChip,
  advanceFastFoodLine,
  easeLine,
  betterOrderLine,
  caffeineReachedLine,
  maintenanceQuestion,
  saveLabel,
  estimateSavedToast,
  driftLine,
  restartLabel,
  holdForNowLine,
  anchorLine,
  anchorPlanLabel,
  anchorCue,
  overPrecisionLine,
  planThisWeekEyebrow,
  tapHintLine,
  biggerChangeNote,
  overLimitLine,
  checkInDueLine,
  checkInLabel,
  stopAllCardLine,
  riseMaoiLine,
  riseCypLine,
  lapseTitle,
  lapseSubtitle,
  lapseNextEyebrow,
  lapseBackLabel,
  lapseBackToast,
  lapsePlanLabel,
  lapseNothingLabel,
  lapseNothingToast,
  lapseLostControlLine,
  headacheTitle,
  headacheSubtitle,
  redFlagsEyebrow,
  yesLabel,
  noLabel,
  continueLabel,
  doneLabel,
  birthQuestion,
  painRelieversQuestion,
  overAWeekQuestion,
  levelTwoLine,
  levelOneLine,
  notUsualPatternLine,
  notUsualNoStepLine,
  newMedicineLine,
  commonLine,
  holdOfferLine,
  veryBadLine,
  limitNoNumberLine,
  sweetsDistanceIdea,
  fineLine,
  stepHeldLine,
  keepStepLabel,
];

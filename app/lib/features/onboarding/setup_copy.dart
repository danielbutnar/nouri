// Words for the answers, shared by the setup steps and Me › Your answers.
// Plain, non-judging wording (research/behaviour/05 S1 tone rules: no
// "must", "should" or "failed"); conditions are named as the person would
// say them, never as Nouri's conclusion (0003: Nouri never diagnoses).
import 'package:engine/engine.dart';

import '../../design/design.dart';

const sexLabels = {Sex.female: 'Female', Sex.male: 'Male', Sex.other: 'Something else, or rather not say'};

const pregnancyLabels = {
  Pregnancy.none: 'None of these',
  Pregnancy.tryingToConceive: 'Trying to get pregnant',
  Pregnancy.pregnant: 'Pregnant',
  Pregnancy.breastfeeding: 'Breastfeeding',
};

const eatingPatternLabels = {
  EatingPattern.omnivore: 'I eat everything',
  EatingPattern.pescatarian: 'No meat, but fish',
  EatingPattern.vegetarian: 'Vegetarian',
  EatingPattern.vegan: 'Vegan',
  EatingPattern.other: 'Something else',
};

const fastingLabels = {
  Fasting.none: 'No fasting',
  Fasting.orthodoxGeneral: 'Orthodox fasts, general',
  Fasting.orthodoxStrict: 'Orthodox fasts, strict',
  Fasting.orthodoxMonastic: 'Orthodox fasts, monastic',
  Fasting.ramadan: 'Ramadan',
  Fasting.other: 'Another fast or eating window',
};

const conditionLabels = {
  Condition.diabetes: 'Diabetes',
  Condition.highBloodPressure: 'High blood pressure',
  Condition.kidneyDisease: 'Kidney disease',
  Condition.heartFailure: 'Heart failure',
  Condition.liverDisease: 'Liver disease',
  Condition.coeliacDisease: 'Coeliac disease',
  Condition.adhd: 'ADHD',
  Condition.depression: 'Depression',
  Condition.anxiety: 'Anxiety',
  Condition.bipolarDisorder: 'Bipolar disorder',
  Condition.alcohol: 'Drinking less, or in recovery',
  Condition.bingeEating: 'Binge eating',
  // Wide enough that people with ARFID but no autism can report it (spec
  // "Autism, ARFID and narrow eating"; no new Condition value).
  Condition.autism: 'Autism, ARFID or very narrow eating',
  Condition.quittingSmoking: 'Quitting smoking',
  Condition.insomnia: 'Insomnia',
  Condition.chronicPainOrMeCfs: 'Chronic pain or ME/CFS',
  Condition.memoryProblems: 'Memory problems',
};

/// The short list of 0002 #5 (research/README.md §3.2).
const bodyConditions = [
  Condition.diabetes,
  Condition.highBloodPressure,
  Condition.kidneyDisease,
  Condition.heartFailure,
  Condition.liverDisease,
  Condition.coeliacDisease,
];

/// 0015's optional line: "Anything that affects how you'd like Nouri to work?"
const howNouriWorksConditions = [
  Condition.adhd,
  Condition.depression,
  Condition.anxiety,
  Condition.bipolarDisorder,
  Condition.alcohol,
  Condition.bingeEating,
  Condition.autism,
  Condition.quittingSmoking,
  Condition.insomnia,
  Condition.chronicPainOrMeCfs,
  Condition.memoryProblems,
];

const limitLabels = {
  LimitKind.fluid: 'Fluids',
  LimitKind.protein: 'Protein',
  LimitKind.potassium: 'Potassium',
  LimitKind.salt: 'Salt',
  LimitKind.sugarOrCarbohydrate: 'Sugar or carbohydrate',
  LimitKind.energy: 'Calories',
  LimitKind.other: 'Something else',
};

const goalLabels = {
  Goal.everydayHealth: 'Everyday health',
  Goal.longevity: 'Healthy for longer',
  Goal.endurance: 'Endurance',
  Goal.strength: 'Strength',
  Goal.loseWeight: 'Lose body fat',
};

const goalDetails = {
  Goal.everydayHealth: 'Energy, sleep, mood and focus',
  Goal.longevity: 'Health for the years ahead',
  Goal.endurance: 'Running, cycling, swimming, long sessions',
  Goal.strength: 'Lifting, muscle, power',
  Goal.loseWeight: 'Slowly, without dropping below a safe floor',
};

const whyLabels = {
  Why.energy: 'Energy',
  Why.healthLater: 'Health for later years',
  Why.performance: 'Performance',
  Why.feelingInControl: 'Feeling in control',
  Why.other: 'Something else',
};

const activityLabels = {
  Activity.mostlySitting: 'Mostly sitting',
  Activity.onFeetSome: 'On my feet some of the day',
  Activity.active: 'Active job or daily exercise',
  Activity.veryActive: 'Very active, or hard training most days',
};

const historyLabels = {
  EatingDisorderHistory.no: 'No',
  EatingDisorderHistory.yes: 'Yes',
  EatingDisorderHistory.ratherNotSay: "I'd rather not say",
};

/// Countries the first version names; anything else is typed (0002 #8:
/// Romania first, EU-ready).
const countries = {'RO': 'Romania', 'MD': 'Moldova'};

/// "Romania", or the name typed for another country.
String countryName(String? code) => countries[code] ?? code ?? '';

const reminderLabels = ['No reminders', '1 a day, at dinner', '2 a day, lunch and dinner', '3 a day, every meal'];

/// "A, B and C".
String joinAnd(List<String> items) =>
    items.length < 2 ? items.join() : '${items.sublist(0, items.length - 1).join(', ')} and ${items.last}';

/// Why numbers stay off, in words that never name a score or a diagnosis.
/// "What you told Nouri" covers both the eating questions and a reported
/// binge-eating disorder (gates.dart), so the reason stays true when the
/// chip alone set the lock (0015 decision 2 and criterion 3: every change visible with its why;
/// design choice, grade C).
String numbersLockReason(Set<NumbersLock> locks) {
  if (locks.contains(NumbersLock.eatingAnswers)) {
    return 'Numbers stay off because of what you told Nouri about eating. Nouri describes meals in words instead.';
  }
  if (locks.contains(NumbersLock.age)) {
    return 'Numbers stay off under 18. Nouri focuses on energy, growth and sport, never weight.';
  }
  return 'Numbers stay off until the eating questions are answered.';
}

/// Why reminders are held to one a day (SafetyGates.maxReminders; 0012
/// "Reminders": at most 1 under 18 or with the eating-disorder gate). A
/// reported binge-eating disorder sets that gate too, so the reason names
/// "what you told Nouri", as [numbersLockReason] does (0015 decision 2 and
/// criterion 3: every change visible with its why; design choice, grade C).
String reminderCapReason(Set<NumbersLock> locks) =>
    locks.contains(NumbersLock.eatingAnswers) ? 'because of what you told Nouri about eating' : 'under 18';

/// The sentence shown wherever the reminder count is held to one a day.
String reminderCapNote(Set<NumbersLock> locks) =>
    'Nouri keeps it to one a day ${reminderCapReason(locks)}, or none if you prefer.';

/// Why a weight-loss goal is not offered. [binge] is the stored answer to
/// the binge-eating questions: a "Rather not say" was already asked, so it
/// is not told to answer them (phase 6b verify round 2, EV2-1).
String weightLossBlockReason(Set<DeficitBlock> blocks, {BingeScreen binge = BingeScreen.notAvailable}) {
  if (blocks.contains(DeficitBlock.eatingAnswers)) return 'because of what you told Nouri about eating';
  if (blocks.contains(DeficitBlock.age)) return 'under 18';
  if (blocks.contains(DeficitBlock.pregnancy)) return 'during pregnancy';
  if (blocks.contains(DeficitBlock.breastfeeding)) return 'while breastfeeding';
  if (blocks.contains(DeficitBlock.lowBodyWeight)) return 'at your current height and weight';
  // 0003 part 4.1: the binge-eating screen for weight goals is always asked
  // (audit prepass BC-1; built 2026-12-17 as Nouri's own last questions on
  // the eating step, research/behaviour/conditions/binge-screen.md). Until
  // they are answered and clear it ("Not now" or "Rather not say" keep the
  // block), weight loss stays off. The line names no
  // condition and no result, only that a few questions come first (0003
  // part 4.1: screens are gates, never shown as a result). Every change
  // visible with its why (0015 decision 2 and criterion 3; design choice,
  // grade C); no behaviour evidence exists for the wording itself.
  // It comes before notScreened: answering the eating questions does not
  // lift this block, so "until the eating questions are answered" would be
  // untrue (review of BC-1).
  if (blocks.contains(DeficitBlock.bingeScreenMissing)) {
    // Names no result (0003 part 4.1), as for the other eating answers.
    if (binge == BingeScreen.declined) return 'because of what you told Nouri about eating';
    return 'until the last questions about eating are answered (you can answer them in Me, Your answers)';
  }
  if (blocks.contains(DeficitBlock.notScreened)) return 'until the eating questions are answered';
  return 'without your height and weight, which Nouri needs to keep it safe';
}

/// The kind GP note for a positive screen or a reported eating-disorder
/// history (0003 part 4.1): no number but 112 ships (part 2.2), no result.
const gpNote =
    'If food or eating has been on your mind, your GP can help, and talking to them is confidential. '
    'Nouri is here alongside that, not instead of it.';

const gpNoteIcon = NouriIcon(NouriIcons.heart, size: 18, strokeWidth: 1.8, color: NouriColors.textNote);

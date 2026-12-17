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
  Condition.autism: 'Autism',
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
  // Audit pre-pass FSD-1: without a birth date Nouri keeps the care it keeps under 18.
  if (locks.contains(NumbersLock.ageUnknown)) {
    return 'Numbers stay off until Nouri knows your birth date (Me › Your answers).';
  }
  if (locks.contains(NumbersLock.answersElsewhere)) return answersElsewhereNote;
  return 'Numbers stay off until the eating questions are answered.';
}

/// The eating questions were answered on another device and the answers are
/// not on this one (review round 1): every protection stays on here. Names
/// the health kind that carries them (S5.9 R13; S5.5).
const answersElsewhereNote =
    'You answered the eating questions on another device, and those answers stay there. Until they are here too '
    '("Conditions, medicines and eating answers" in sync), Nouri keeps the same care on this device: numbers off and '
    'at most 1 reminder a day.';

/// Why reminders are held to one a day (SafetyGates.maxReminders; 0012
/// "Reminders": at most 1 under 18 or with the eating-disorder gate). A
/// reported binge-eating disorder sets that gate too, so the reason names
/// "what you told Nouri", as [numbersLockReason] does (0015 decision 2 and
/// criterion 3: every change visible with its why; design choice, grade C).
String reminderCapReason(Set<NumbersLock> locks) => locks.contains(NumbersLock.eatingAnswers)
    ? 'because of what you told Nouri about eating'
    : (locks.contains(NumbersLock.ageUnknown) && !locks.contains(NumbersLock.age)
          ? 'until it knows your birth date'
          : 'under 18');

/// The sentence shown wherever the reminder count is held to one a day.
String reminderCapNote(Set<NumbersLock> locks) =>
    'Nouri keeps it to one a day ${reminderCapReason(locks)}, or none if you prefer.';

/// Why a weight-loss goal is not offered.
String weightLossBlockReason(Set<DeficitBlock> blocks) {
  if (blocks.contains(DeficitBlock.eatingAnswers)) return 'because of what you told Nouri about eating';
  if (blocks.contains(DeficitBlock.age)) return 'under 18';
  if (blocks.contains(DeficitBlock.pregnancy)) return 'during pregnancy';
  if (blocks.contains(DeficitBlock.breastfeeding)) return 'while breastfeeding';
  if (blocks.contains(DeficitBlock.lowBodyWeight)) return 'at your current height and weight';
  if (blocks.contains(DeficitBlock.notScreened)) return 'until the eating questions are answered';
  if (blocks.contains(DeficitBlock.answersElsewhere)) return 'while your eating answers are on another device';
  return 'without your height and weight, which Nouri needs to keep it safe';
}

/// The kind GP note for a positive screen or a reported eating-disorder
/// history (0003 part 4.1): no number but 112 ships (part 2.2), no result.
const gpNote =
    'If food or eating has been on your mind, your GP can help, and talking to them is confidential. '
    'Nouri is here alongside that, not instead of it.';

const gpNoteIcon = NouriIcon(NouriIcons.heart, size: 18, strokeWidth: 1.8, color: NouriColors.textNote);

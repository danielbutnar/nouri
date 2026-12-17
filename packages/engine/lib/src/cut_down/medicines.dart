// Medicine policy for a cutting-down goal (research/behaviour/habits.md,
// "H" below: "Who gets what", "Medicines in the knowledge file", "More
// fixed rules"). Recognition lives in phase 6's one table,
// conditions/safety/medicine_classes.dart ([MedicineClass],
// [medicineClassesOf]); this file keeps only which classes get which rule
// (design "Plug-in to phase 6", done at the phase 8 merge).
//
// Matching never guesses: an unrecognised name gives no class, which is
// why "known" also needs the person to have answered (see
// [medicinesKnown]).
//
// Grades (H): clozapine B (Romanian Leponex RCP via area 11 K3); lithium C
// (case reports [14, 15]); theophylline C [105]; MAO inhibitors C (case
// reports, titles only [106, 107]); fluvoxamine B [110]; ciprofloxacin B
// [16, 111]; levothyroxine C (area 06 A12); bisphosphonates (area 06 A14);
// stimulants not graded (area 11 J4); insulin and sulfonylureas C (no
// source opened for the size of the effect on lows).
import '../conditions/safety/medicine_classes.dart';
import '../profile/profile.dart';

/// "Talk to your doctor before changing how much caffeine you have": the
/// plan waits for "My doctor knows" (H "Who gets what": clozapine B,
/// lithium C, theophylline C).
const doctorFirstClasses = {MedicineClass.clozapine, MedicineClass.lithium, MedicineClass.theophylline};

/// The doctor-first classes among the medicines the person typed (none
/// when medicines are not known). "My doctor knows" is stored per class
/// for these only, so a doctor-first medicine typed later makes the plan
/// wait again (0003 part 6). The classes a one-tap "yes" stands for are
/// covered by the answer "Yes, and my doctor knows" instead, never by a
/// stored class: that answer names no medicine, so it cannot cover one
/// typed later.
Set<MedicineClass> typedDoctorFirstClasses(Profile profile) =>
    medicinesKnown(profile) ? medicineClassesOfAll(profile.medicines).intersection(doctorFirstClasses) : const {};

/// Both MAO-inhibitor classes, which share every rule.
const maoiClasses = {MedicineClass.maoiIrreversible, MedicineClass.maoiReversible};

/// Strong CYP1A2 inhibitors: cutting caffeine helps (H rows "Fluvoxamine",
/// "Ciprofloxacin"; B).
const cyp1a2InhibitorClasses = {MedicineClass.fluvoxamine, MedicineClass.ciprofloxacin};

/// Medicines that can cause a low, so sugar used to treat one is never
/// counted (H "Hypoglycaemia overrides everything").
const lowRiskClasses = {MedicineClass.insulin, MedicineClass.sulfonylurea};

/// The classes H gives a cutting-down rule to. A typed name counts as
/// recognised ([allMedicinesRecognised]) only when it has one of these: a
/// name that is only an antidepressant to phase 6 (sertraline) says
/// nothing about lithium or clozapine, so the one-tap question is still
/// asked.
const cutDownRelevantClasses = {
  MedicineClass.clozapine,
  MedicineClass.olanzapine,
  MedicineClass.lithium,
  MedicineClass.theophylline,
  MedicineClass.fluvoxamine,
  MedicineClass.ciprofloxacin,
  MedicineClass.levothyroxine,
  MedicineClass.bisphosphonate,
  MedicineClass.maoiIrreversible,
  MedicineClass.maoiReversible,
  MedicineClass.stimulant,
  MedicineClass.insulin,
  MedicineClass.sulfonylurea,
};

/// The cutting-down classes named in the [typed] medicine names (as the
/// person typed them, any case, with or without diacritics).
Set<MedicineClass> medicineClasses(Iterable<String> typed) =>
    medicineClassesOfAll(typed).intersection(cutDownRelevantClasses);

/// Medicines are known only with consent and an answer: a list, or "No
/// medicines" tapped (design "medicines.dart"; consent withdrawn empties
/// the list, which must not read as "none").
bool medicinesKnown(Profile profile) =>
    profile.consent.conditionsAndMedicines && (profile.medicines.isNotEmpty || profile.noMedicines);

/// Every typed medicine maps to a class, or "No medicines" was tapped. A
/// name the table does not know (a brand or spelling not listed, "litium")
/// is never read as "none of these": caffeine setup then asks the one-tap
/// question (more protective; C). A name only phase 6's classes know (an
/// antidepressant, an antipsychotic other than clozapine or olanzapine)
/// is not recognised here, so "litium și sertralină" still asks.
bool allMedicinesRecognised(Profile profile) =>
    profile.medicines.every((name) => medicineClassesOf(name).any(cutDownRelevantClasses.contains));

/// The one-tap question asked in caffeine setup when medicines are not
/// known (H "Goal structure" step 1): "Do you take clozapine, lithium,
/// theophylline or an MAO inhibitor?" Only the answer is stored, never a
/// medicine name (0003 part 6).
enum CaffeineMedicineAnswer {
  noneOfThese,

  /// "Yes, and my doctor knows".
  yesDoctorKnows,
  yes,
}

/// The classes a "yes" answer stands for. The answer does not say which, so
/// each of them is assumed (more protective; C): the doctor step, the
/// lithium questions and the MAO-inhibitor headache rule all apply.
const answeredYesClasses = {
  MedicineClass.clozapine,
  MedicineClass.lithium,
  MedicineClass.theophylline,
  MedicineClass.maoiIrreversible,
};

/// The classes Nouri acts on: those typed, when [medicinesKnown], plus the
/// ones a "yes" [answer] stands for.
Set<MedicineClass> effectiveMedicineClasses(Profile profile, {CaffeineMedicineAnswer? answer}) => {
  if (medicinesKnown(profile)) ...medicineClassesOfAll(profile.medicines),
  if (answer == CaffeineMedicineAnswer.yes || answer == CaffeineMedicineAnswer.yesDoctorKnows) ...answeredYesClasses,
};

/// The medicine words a caffeine [answer] gives phase 4's free-text red-flag
/// check (`RedFlagContext.meds`): a "yes" stands for each class in
/// [answeredYesClasses], so lithium's and the MAO inhibitors' two-part rules
/// apply to typed words too (more protective; C). Added 2026-12-17 (0003
/// parts 2.1 and 2.4: the most urgent level wins). Only adds context.
Set<String> redFlagMedsForAnswer(CaffeineMedicineAnswer? answer) =>
    answer == CaffeineMedicineAnswer.yes || answer == CaffeineMedicineAnswer.yesDoctorKnows
    ? const {'lithium', 'maoi', 'clozapine', 'theophylline'}
    : const {};

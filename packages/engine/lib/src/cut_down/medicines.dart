// Medicine classes that change a cutting-down goal (research/behaviour/
// habits.md, "H" below: "Who gets what", "Medicines in the knowledge file",
// "More fixed rules"). Interim: phase 6's medicine_classes.dart replaces this
// file at merge (design "Plug-in to phase 6").
//
// Names are matched as whole words on folded text (text.dart), by INN in
// English and Romanian and by common brand names. Matching never guesses:
// an unrecognised name gives no class, which is why "known" also needs the
// person to have answered (see [medicinesKnown]).
//
// Grades (H): clozapine B (Romanian Leponex RCP via area 11 K3); lithium C
// (case reports [14, 15]); theophylline C [105]; MAO inhibitors C (case
// reports, titles only [106, 107]); fluvoxamine B [110]; ciprofloxacin B
// [16, 111]; levothyroxine C (area 06 A12); bisphosphonates (area 06 A14);
// stimulants not graded (area 11 J4); insulin and sulfonylureas C (no
// source opened for the size of the effect on lows).
import '../profile/profile.dart';
import '../text.dart';

/// The classes H gives a rule to.
enum CutDownMedicine {
  clozapine,
  olanzapine,
  lithium,
  theophylline,
  fluvoxamine,
  ciprofloxacin,
  levothyroxine,
  bisphosphonate,

  /// Phenelzine, tranylcypromine, isocarboxazid, and the MAO-B inhibitors
  /// selegiline and rasagiline (added as more protective; C).
  maoiIrreversible,

  /// Moclobemide. It gets every MAO-inhibitor rule: "reversible" is a label
  /// and never weakens a row (design "medicines.dart").
  maoiReversible,

  /// ADHD stimulants.
  stimulant,
  insulin,
  sulfonylurea,
}

/// "Talk to your doctor before changing how much caffeine you have": the
/// plan waits for "My doctor knows" (H "Who gets what": clozapine B,
/// lithium C, theophylline C).
const doctorFirstClasses = {CutDownMedicine.clozapine, CutDownMedicine.lithium, CutDownMedicine.theophylline};

/// Both MAO-inhibitor classes, which share every rule.
const maoiClasses = {CutDownMedicine.maoiIrreversible, CutDownMedicine.maoiReversible};

/// Strong CYP1A2 inhibitors: cutting caffeine helps (H rows "Fluvoxamine",
/// "Ciprofloxacin"; B).
const cyp1a2InhibitorClasses = {CutDownMedicine.fluvoxamine, CutDownMedicine.ciprofloxacin};

/// Medicines that can cause a low, so sugar used to treat one is never
/// counted (H "Hypoglycaemia overrides everything").
const lowRiskClasses = {CutDownMedicine.insulin, CutDownMedicine.sulfonylurea};

/// Folded names (INN in English and Romanian, and brands) per class. Some
/// entries are phrases ("acid alendronic").
const medicineNames = <CutDownMedicine, List<String>>{
  CutDownMedicine.clozapine: ['clozapine', 'clozapina', 'clozapin', 'leponex', 'clozaril', 'zaponex', 'denzapine'],
  CutDownMedicine.olanzapine: ['olanzapine', 'olanzapina', 'olanzapin', 'zyprexa', 'zalasta', 'olazax', 'egolanza'],
  CutDownMedicine.lithium: [
    'lithium',
    'litiu',
    'litiul',
    'lithiofor',
    'priadel',
    'camcolit',
    'liskonum',
    'quilonum',
    'eskalith',
  ],
  CutDownMedicine.theophylline: [
    'theophylline',
    'teofilina',
    'teofilin',
    'aminophylline',
    'aminofilina',
    'miofilin',
    'theospirex',
    'euphyllin',
    'uniphyllin',
    'nuelin',
    'teotard',
    'theotard',
  ],
  CutDownMedicine.fluvoxamine: ['fluvoxamine', 'fluvoxamina', 'fevarin', 'faverin', 'luvox'],
  CutDownMedicine.ciprofloxacin: [
    'ciprofloxacin',
    'ciprofloxacina',
    'ciprofloxacine',
    'cipro',
    'ciprinol',
    'ciprobay',
    'ciproxin',
    'ciprofar',
  ],
  CutDownMedicine.levothyroxine: [
    'levothyroxine',
    'levotiroxina',
    'levothyroxin',
    'thyroxine',
    'thyroxin',
    'tiroxina',
    'euthyrox',
    'eutirox',
    'letrox',
    'synthroid',
    'eltroxin',
    'thyrax',
    'berlthyrox',
  ],
  CutDownMedicine.bisphosphonate: [
    'alendronate',
    'alendronat',
    'acid alendronic',
    'alendronic acid',
    'fosamax',
    'risedronate',
    'risedronat',
    'acid risedronic',
    'actonel',
    'ibandronate',
    'ibandronat',
    'acid ibandronic',
    'bonviva',
    'bisphosphonate',
    'bifosfonat',
    'bisfosfonat',
  ],
  CutDownMedicine.maoiIrreversible: [
    'phenelzine',
    'fenelzina',
    'nardil',
    'tranylcypromine',
    'tranilcipromina',
    'parnate',
    'isocarboxazid',
    'marplan',
    'selegiline',
    'selegilina',
    'jumex',
    'emsam',
    'rasagiline',
    'rasagilina',
    'azilect',
    'maoi',
    'imao',
    'mao inhibitor',
    'inhibitor mao',
  ],
  CutDownMedicine.maoiReversible: ['moclobemide', 'moclobemida', 'aurorix', 'manerix'],
  CutDownMedicine.stimulant: [
    'methylphenidate',
    'metilfenidat',
    'ritalin',
    'concerta',
    'medikinet',
    'equasym',
    'lisdexamfetamine',
    'lisdexamfetamina',
    'elvanse',
    'vyvanse',
    'dexamfetamine',
    'dexamfetamina',
    'amphetamine',
    'amfetamina',
    'adderall',
  ],
  CutDownMedicine.insulin: [
    'insulin',
    'insulina',
    'insuline',
    'glargine',
    'glargina',
    'detemir',
    'degludec',
    'aspart',
    'lispro',
    'glulisine',
    'glulizina',
    'lantus',
    'levemir',
    'tresiba',
    'toujeo',
    'abasaglar',
    'semglee',
    'novorapid',
    'fiasp',
    'humalog',
    'lyumjev',
    'apidra',
    'actrapid',
    'humulin',
    'insulatard',
    'mixtard',
    'novomix',
    'insuman',
  ],
  CutDownMedicine.sulfonylurea: [
    'gliclazide',
    'gliclazida',
    'diaprel',
    'diamicron',
    'glimepiride',
    'glimepirida',
    'amaryl',
    'glibenclamide',
    'glibenclamida',
    'glyburide',
    'maninil',
    'daonil',
    'glipizide',
    'glipizida',
    'glucotrol',
    'minidiab',
    'gliquidone',
    'glurenorm',
  ],
};

/// The classes named in the [typed] medicine names (as the person typed
/// them, any case, with or without diacritics).
Set<CutDownMedicine> medicineClasses(Iterable<String> typed) => {
  for (final name in typed)
    for (final entry in medicineNames.entries)
      if (phrasesIn(name, entry.value).isNotEmpty) entry.key,
};

/// Medicines are known only with consent and an answer: a list, or "No
/// medicines" tapped (design "medicines.dart"; consent withdrawn empties
/// the list, which must not read as "none").
bool medicinesKnown(Profile profile) =>
    profile.consent.conditionsAndMedicines && (profile.medicines.isNotEmpty || profile.noMedicines);

/// Every typed medicine maps to a class, or "No medicines" was tapped. A
/// name the table does not know (a brand or spelling not listed, "litium")
/// is never read as "none of these": caffeine setup then asks the one-tap
/// question (more protective; C).
bool allMedicinesRecognised(Profile profile) => profile.medicines.every((name) => medicineClasses([name]).isNotEmpty);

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
  CutDownMedicine.clozapine,
  CutDownMedicine.lithium,
  CutDownMedicine.theophylline,
  CutDownMedicine.maoiIrreversible,
};

/// The classes Nouri acts on: those typed, when [medicinesKnown], plus the
/// ones a "yes" [answer] stands for.
Set<CutDownMedicine> effectiveMedicineClasses(Profile profile, {CaffeineMedicineAnswer? answer}) => {
  if (medicinesKnown(profile)) ...medicineClasses(profile.medicines),
  if (answer == CaffeineMedicineAnswer.yes || answer == CaffeineMedicineAnswer.yesDoctorKnows) ...answeredYesClasses,
};

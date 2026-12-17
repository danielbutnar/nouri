// Interim recognition of typed medicine names, for the classes the safety
// rules need (docs/phases/phase-6-conditions-design.md, slice B; and, since
// the phase 8 merge, the cutting-down classes of research/behaviour/
// habits.md "Medicines in the knowledge file"). Interim until 0007's
// bundled medicine list replaces it. It recognises a name only to switch a
// safety rule on; it never advises on a medicine (0003 part 3: Nouri never
// starts, stops, changes or doses a medicine). This is the only medicine
// recognition table: cut_down/medicines.dart keeps only its policy.
//
// Names are international non-proprietary names (INN) in English and
// Romanian spelling, plus a few well-known brands. Two matchers, and a
// class matches if either hits (a union never weakens a match):
// - stems, matched at the start of a word on folded text, so "Olanzapină
//   10 mg" and "olanzapine" both match (phase 6);
// - whole words and phrases on folded text (phase 8's names). The new
//   phase 8 classes stay whole-word only: "cipro" as a stem would hit
//   ciproheptadina (cyproheptadine) and "aspart" magnesium aspartat.
// A miss only means a rule that needs the medicine does not fire; rules
// that key on symptoms still do.
import '../../text.dart' show phrasesIn;
import 'fold.dart';
import 'urgency.dart';
import 'messages.dart';

/// The classes the safety rules use. The first five are wave 1's
/// ([wave1MedicineClasses]); then the classes that came with the phase 8
/// merge (H below is research/behaviour/habits.md), then the wave-2
/// condition classes (medicines-weight.md F1–F7 and §5). New values go at
/// the end.
enum MedicineClass {
  /// Lithium (mood-anxiety.md F9 [M18]; the lithium red flag, 0003 part 2.1).
  lithium,

  /// Antipsychotics (mood-anxiety.md F9 [M19]: all led to more weight gain).
  antipsychotic,

  /// ADHD stimulants (adhd.md §1.4, §1.9).
  stimulant,

  /// Antidepressants, including mirtazapine (mood-anxiety.md F9 [M15]–[M17])
  /// and the MAO inhibitors used for depression.
  antidepressant,

  /// Any of lithium, antipsychotics or antidepressants: the "psychiatric
  /// medicine" of the level-1 appetite rule (0003 part 2.1). Never insulin,
  /// levothyroxine or any other non-psychiatric class.
  psychiatric,

  /// Clozapine (H; B). Also an antipsychotic.
  clozapine,

  /// Olanzapine (H). Also an antipsychotic.
  olanzapine,

  /// Theophylline and aminophylline (H; C [105]).
  theophylline,

  /// Fluvoxamine (H; B [110]). Also an antidepressant.
  fluvoxamine,

  /// Ciprofloxacin (H; B [16, 111]).
  ciprofloxacin,

  /// Levothyroxine (H; area 06 A12, C).
  levothyroxine,

  /// Bisphosphonates (H; area 06 A14).
  bisphosphonate,

  /// Phenelzine, tranylcypromine, isocarboxazid, and the MAO-B inhibitors
  /// selegiline and rasagiline (H, added as more protective; C). The ones
  /// used for depression are antidepressants too; selegiline and
  /// rasagiline are not.
  maoiIrreversible,

  /// Moclobemide. It gets every MAO-inhibitor rule: "reversible" is a label
  /// and never weakens a row. Also an antidepressant.
  maoiReversible,

  /// Insulin (H "Hypoglycaemia overrides everything"; C).
  insulin,

  /// Sulfonylureas (H; C).
  sulfonylurea,

  /// Pregabalin, gabapentin, mirogabalin (medicines-weight.md F1).
  gabapentinoid,

  /// Opioid painkillers (medicines-weight.md F2). No weight note: no
  /// evidence on direction ([MW19], C).
  opioidPainkiller,

  /// Methadone and buprenorphine for opioid dependence (medicines-weight.md
  /// F2). Only methadone gets a weight note ([isMethadone]).
  opioidDependenceTreatment,

  /// Tricyclics: amitriptyline, nortriptyline and others (F3). Also
  /// [antidepressant].
  tricyclic,

  /// SSRIs (F4). Also [antidepressant].
  ssri,

  /// Mirtazapine (F5). Also [antidepressant].
  mirtazapine,

  /// Duloxetine (F3). Also [antidepressant].
  duloxetine,

  /// Oral corticosteroids (F6). Whether use is long term (≥ 3 months, area
  /// 11 I2) needs a start date; the name alone cannot say.
  oralSteroid,

  /// Valproate (F7). An antiseizure medicine.
  valproate,

  /// Lamotrigine (F7): weight-neutral, no weight note. An antiseizure
  /// medicine.
  lamotrigine,
}

/// The classes wave 1's rules read ([classesOf] returns only these).
const wave1MedicineClasses = {
  MedicineClass.lithium,
  MedicineClass.antipsychotic,
  MedicineClass.stimulant,
  MedicineClass.antidepressant,
  MedicineClass.psychiatric,
};

// Lithionit and lithum added 2026-12-17 (phase 8), as in phase 4's red-flag table (safety/red_flag_rules.dart).
const _lithium = [
  'lithium',
  'litiu',
  'priadel',
  'camcolit',
  'liskonum',
  'lithiofor',
  'quilonum',
  'eskalith',
  'lithionit',
  'lithum',
];

/// The classes the [MedicineClass.psychiatric] row covers.
const _psychiatricClasses = {MedicineClass.lithium, MedicineClass.antipsychotic, MedicineClass.antidepressant};

/// The wave-2 classes whose appetite or weight change is worth raising
/// with the prescriber (medicines-weight.md §2, first row).
const weightChangingClasses = {
  MedicineClass.gabapentinoid,
  MedicineClass.opioidPainkiller,
  MedicineClass.opioidDependenceTreatment,
  MedicineClass.tricyclic,
  MedicineClass.ssri,
  MedicineClass.mirtazapine,
  MedicineClass.duloxetine,
  MedicineClass.oralSteroid,
  MedicineClass.valproate,
  MedicineClass.lamotrigine,
};

/// The classes the condition safety rules read: wave 1's and wave 2's
/// ([classesOf] returns only these; phase 8's classes stay with its own
/// rules).
const conditionMedicineClasses = {...wave1MedicineClasses, ...weightChangingClasses};

/// Clozapine and olanzapine, marked: quitting smoking raises their levels
/// (conditions README §3.8; area 11 K4).
const _clozapine = ['clozapin', 'leponex', 'clozaril'];
const _olanzapine = ['olanzapin', 'zyprexa', 'zalasta'];
const _clozapineOrOlanzapine = [..._clozapine, ..._olanzapine];

const _antipsychotics = [
  ..._clozapineOrOlanzapine,
  'quetiapin',
  'seroquel',
  'risperidon',
  'risperdal',
  'rispolept',
  'aripiprazol',
  'abilify',
  'haloperidol',
  'paliperidon',
  'invega',
  'xeplion',
  'amisulprid',
  'solian',
  'ziprasidon',
  'lurasidon',
  'latuda',
  'cariprazin',
  'reagila',
  'vraylar',
  'sertindol',
  'chlorpromazin',
  'clorpromazin',
  'levomepromazin',
  'flupentixol',
  'zuclopentixol',
  'zuclopenthixol',
  'sulpirid',
  'asenapin',
  'brexpiprazol',
];

const _stimulants = [
  'methylphenidat',
  'metilfenidat',
  'ritalin',
  'concerta',
  'medikinet',
  'equasym',
  'lisdexamfetamin',
  'lisdexamphetamin',
  'elvanse',
  'vyvanse',
  'dexamfetamin',
  'dexamphetamin',
  'dextroamphetamin',
  'attentin',
  'adderall',
  'amfetamin',
  'amphetamin',
];

const _antidepressants = [
  'sertralin',
  'zoloft',
  'asentra',
  'fluoxetin',
  'prozac',
  'paroxetin',
  'seroxat',
  'paxil',
  'citalopram',
  'escitalopram',
  'cipralex',
  'lexapro',
  'fluvoxamin',
  'venlafaxin',
  'efectin',
  'effexor',
  'desvenlafaxin',
  'duloxetin',
  'cymbalta',
  'mirtazapin',
  'remeron',
  'mirzaten',
  'bupropion',
  'wellbutrin',
  'elontril',
  'amitriptilin',
  'amitriptylin',
  'nortriptilin',
  'nortriptylin',
  'clomipramin',
  'imipramin',
  'trazodon',
  'trittico',
  'agomelatin',
  'valdoxan',
  'vortioxetin',
  'brintellix',
  'tianeptin',
  'coaxil',
  'moclobemid',
  'phenelzin',
  'milnacipran',
];

const _gabapentinoids = ['pregabalin', 'lyrica', 'gabapentin', 'neurontin', 'mirogabalin', 'tarlige'];

const _opioidPainkillers = [
  'morfin',
  'morphin',
  'sevredol',
  'oxycodon',
  'oxicodon',
  'oxycontin',
  'oxynorm',
  'targin',
  'hydromorphon',
  'hidromorfon',
  'fentanyl',
  'fentanil',
  'durogesic',
  'tramadol',
  'tramal',
  'zaldiar',
  'tapentadol',
  'palexia',
  'codein',
  'dihydrocodein',
  'tilidin',
  'pethidin',
  'petidin',
];

const _methadone = ['methadon', 'metadon'];

const _opioidDependenceTreatment = [..._methadone, 'buprenorphin', 'buprenorfin', 'suboxone', 'subutex', 'espranor'];

const _tricyclics = [
  'amitriptilin',
  'amitriptylin',
  'nortriptilin',
  'nortriptylin',
  'clomipramin',
  'anafranil',
  'imipramin',
  'dosulepin',
  'doxepin',
  'trimipramin',
];

const _ssris = [
  'sertralin',
  'zoloft',
  'asentra',
  'fluoxetin',
  'prozac',
  'paroxetin',
  'seroxat',
  'paxil',
  'citalopram',
  'escitalopram',
  'cipralex',
  'lexapro',
  'fluvoxamin',
];

const _mirtazapine = ['mirtazapin', 'remeron', 'mirzaten'];

const _duloxetine = ['duloxetin', 'cymbalta', 'yentreve'];

// Inhaled and skin steroids (budesonide, fluticasone, hydrocortisone
// cream) are left out: the rule is about steroids taken by mouth.
const _oralSteroids = [
  'prednison',
  'prednisolon',
  'methylprednisolon',
  'metilprednisolon',
  'medrol',
  'dexamethason',
  'dexametazon',
  'decortin',
  'encorton',
  'deflazacort',
];

const _valproate = ['valpro', 'depakin', 'depakot', 'convulex', 'orfiril', 'epilim'];

const _lamotrigine = ['lamotrigin', 'lamictal'];

/// Whole-word names and phrases per class (phase 8's table, H "Medicines
/// in the knowledge file"), matched with [phrasesIn] on folded text. Some
/// entries are phrases ("acid alendronic").
const _phrases = <MedicineClass, List<String>>{
  MedicineClass.lithium: [
    'lithium',
    'litiu',
    'litiul',
    'lithiofor',
    'priadel',
    'camcolit',
    'liskonum',
    'quilonum',
    'eskalith',
    'lithionit',
    'lithum',
  ],
  MedicineClass.clozapine: ['clozapine', 'clozapina', 'clozapin', 'leponex', 'clozaril', 'zaponex', 'denzapine'],
  MedicineClass.olanzapine: ['olanzapine', 'olanzapina', 'olanzapin', 'zyprexa', 'zalasta', 'olazax', 'egolanza'],
  MedicineClass.theophylline: [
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
  MedicineClass.fluvoxamine: ['fluvoxamine', 'fluvoxamina', 'fevarin', 'faverin', 'luvox'],
  MedicineClass.ciprofloxacin: [
    'ciprofloxacin',
    'ciprofloxacina',
    'ciprofloxacine',
    'cipro',
    'ciprinol',
    'ciprobay',
    'ciproxin',
    'ciprofar',
  ],
  MedicineClass.levothyroxine: [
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
  MedicineClass.bisphosphonate: [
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
  MedicineClass.maoiIrreversible: [..._maoiForDepression, ..._maoB],
  MedicineClass.maoiReversible: ['moclobemide', 'moclobemida', 'aurorix', 'manerix'],
  MedicineClass.stimulant: [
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
    'dextroamphetamine',
    'amphetamine',
    'amfetamina',
    'adderall',
    'attentin',
  ],
  MedicineClass.insulin: insulinNames,
  MedicineClass.sulfonylurea: [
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

/// Irreversible MAO inhibitors used for depression, and the generic words:
/// antidepressants too (a tightening of the level-1 appetite rule).
const _maoiForDepression = [
  'phenelzine',
  'fenelzina',
  'nardil',
  'tranylcypromine',
  'tranilcipromina',
  'parnate',
  'isocarboxazid',
  'izocarboxazid',
  'marplan',
  'emsam',
  'maoi',
  'imao',
  'mao inhibitor',
  'inhibitor mao',
];

/// MAO-B inhibitors (Parkinson's), and the antibiotic linezolid, an MAO
/// inhibitor too: MAO-inhibitor rules, not antidepressants. Eldepryl,
/// safinamide and linezolid added 2026-12-17 (phase 8), as in phase 4's
/// red-flag table (safety/red_flag_rules.dart), which counts linezolid as an
/// MAO inhibitor.
const _maoB = [
  'selegiline',
  'selegilina',
  'jumex',
  'eldepryl',
  'rasagiline',
  'rasagilina',
  'azilect',
  'safinamide',
  'safinamida',
  'xadago',
  'linezolid',
  'linezolide',
  'zyvox',
  'zyvoxid',
];

/// Insulin names and brands, as whole words (also used by the cutting-down
/// insulin-omission words, cut_down/wording.dart).
const insulinNames = [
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
];

/// The words of [text], folded. An invisible character is read both ways,
/// dropped and as a space, so it can neither split nor join a name (as
/// [phrasesIn] reads it); this only ever adds words.
List<String> _words(String text) => {
  for (final folded in [foldDiacritics(text), foldDiacritics(text.replaceAll(_invisible, ' '))])
    ...folded.split(RegExp('[^a-z0-9]+')).where((w) => w.isNotEmpty),
}.toList();

final _invisible = RegExp('[\u00AD\u200B-\u200D\u2060\uFEFF]');

bool _hasAny(String name, List<String> stems) => _words(name).any((word) => stems.any(word.startsWith));

bool _says(String name, MedicineClass c) => phrasesIn(name, _phrases[c] ?? const []).isNotEmpty;

/// Every class of one typed medicine [name]: both matchers, unioned, with
/// the classes each implies (clozapine and olanzapine are antipsychotics;
/// fluvoxamine, moclobemide and the MAO inhibitors for depression are
/// antidepressants), and [MedicineClass.psychiatric] for lithium, an
/// antipsychotic or an antidepressant only.
Set<MedicineClass> medicineClassesOf(String name) {
  final classes = <MedicineClass>{
    for (final c in _phrases.keys)
      if (_says(name, c)) c,
    if (_hasAny(name, _lithium)) MedicineClass.lithium,
    if (_hasAny(name, _clozapine)) MedicineClass.clozapine,
    if (_hasAny(name, _olanzapine)) MedicineClass.olanzapine,
    if (_hasAny(name, _antipsychotics)) MedicineClass.antipsychotic,
    if (_hasAny(name, _stimulants)) MedicineClass.stimulant,
    if (_hasAny(name, _antidepressants)) MedicineClass.antidepressant,
    if (_hasAny(name, const ['fluvoxamin'])) MedicineClass.fluvoxamine,
    if (_hasAny(name, const ['moclobemid'])) MedicineClass.maoiReversible,
    if (_hasAny(name, const ['phenelzin'])) MedicineClass.maoiIrreversible,
    if (_hasAny(name, _gabapentinoids)) MedicineClass.gabapentinoid,
    if (_hasAny(name, _opioidPainkillers)) MedicineClass.opioidPainkiller,
    if (_hasAny(name, _opioidDependenceTreatment)) MedicineClass.opioidDependenceTreatment,
    if (_hasAny(name, _tricyclics)) MedicineClass.tricyclic,
    if (_hasAny(name, _ssris)) MedicineClass.ssri,
    if (_hasAny(name, _mirtazapine)) MedicineClass.mirtazapine,
    if (_hasAny(name, _duloxetine)) MedicineClass.duloxetine,
    if (_hasAny(name, _oralSteroids)) MedicineClass.oralSteroid,
    if (_hasAny(name, _valproate)) MedicineClass.valproate,
    if (_hasAny(name, _lamotrigine)) MedicineClass.lamotrigine,
  };
  if (classes.contains(MedicineClass.clozapine) || classes.contains(MedicineClass.olanzapine)) {
    classes.add(MedicineClass.antipsychotic);
  }
  // Fluvoxamine, moclobemide and MAO inhibitors for depression (phase 8),
  // and every tricyclic, SSRI, mirtazapine and duloxetine (wave 2), are
  // antidepressants: adding one only widens the level-1 appetite rule, a
  // tightening.
  if (classes.contains(MedicineClass.fluvoxamine) ||
      classes.contains(MedicineClass.maoiReversible) ||
      phrasesIn(name, _maoiForDepression).isNotEmpty ||
      classes.any(
        (c) =>
            c == MedicineClass.tricyclic ||
            c == MedicineClass.ssri ||
            c == MedicineClass.mirtazapine ||
            c == MedicineClass.duloxetine,
      )) {
    classes.add(MedicineClass.antidepressant);
  }
  if (classes.any(_psychiatricClasses.contains)) classes.add(MedicineClass.psychiatric);
  return classes;
}

/// Every class of every medicine in [names].
Set<MedicineClass> medicineClassesOfAll(Iterable<String> names) => {
  for (final name in names) ...medicineClassesOf(name),
};

/// The condition classes of one typed medicine [name] ([conditionMedicineClasses]).
Set<MedicineClass> classesOf(String name) => medicineClassesOf(name).intersection(conditionMedicineClasses);

/// The condition classes of every medicine in [names].
Set<MedicineClass> classesOfAll(Iterable<String> names) => {for (final name in names) ...classesOf(name)};

/// Whether [name] is methadone (the one opioid-dependence treatment with a
/// weight note; buprenorphine has none, medicines-weight.md review fix 5).
bool isMethadone(String name) => _hasAny(name, _methadone);

/// Every name stem the lists hold, for tests that check safety copy never
/// names a medicine.
List<String> get medicineNameStems => [
  ..._lithium,
  ..._antipsychotics,
  ..._stimulants,
  ..._antidepressants,
  ..._gabapentinoids,
  ..._opioidPainkillers,
  ..._opioidDependenceTreatment,
  ..._tricyclics,
  ..._ssris,
  ..._mirtazapine,
  ..._duloxetine,
  ..._oralSteroids,
  ..._valproate,
  ..._lamotrigine,
];

/// Whether [name] is clozapine or olanzapine.
bool isClozapineOrOlanzapine(String name) {
  final classes = medicineClassesOf(name);
  return classes.contains(MedicineClass.clozapine) || classes.contains(MedicineClass.olanzapine);
}

/// Quitting smoking while on clozapine or olanzapine: "tell your prescriber
/// you are quitting" (conditions README §3.8 and §5; addiction.md §3
/// "Cross-links"; area 11 K4; grade C). Keys on what the person says
/// (they are quitting) and on their medicines, never on an approach.
SafetyFinding? quitSmokingPrescriberNote({required bool quitting, required Iterable<String> medicines}) {
  if (!quitting || !medicines.any(isClozapineOrOlanzapine)) return null;
  return const SafetyFinding(
    level: Urgency.askDoctor,
    ruleId: SafetyRuleIds.quitSmokingAntipsychoticNote,
    trigger: 'quitting-on-clozapine-or-olanzapine',
    messageKey: SafetyMessages.quitSmokingTellPrescriber,
    evidence: [
      SafetySource(SafetyFiles.conditions, '§3.8', 'C'),
      SafetySource(SafetyFiles.addiction, '§3 Cross-links (area 11 K4)', 'C'),
    ],
  );
}

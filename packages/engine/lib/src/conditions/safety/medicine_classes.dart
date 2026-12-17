// Interim recognition of typed medicine names, for the classes the safety
// rules need (docs/phases/phase-6-conditions-design.md, slice B). Interim
// until 0007's bundled medicine list replaces it. It recognises a name
// only to switch a safety rule on; it never advises on a medicine
// (0003 part 3: Nouri never starts, stops, changes or doses a medicine).
//
// Names are international non-proprietary names (INN) in English and
// Romanian spelling, plus a few well-known brands. Matching folds case and
// diacritics and accepts a name at the start of a word, so "Olanzapină
// 10 mg" and "olanzapine" both match. A miss only means a rule that needs
// the medicine does not fire; rules that key on symptoms still do.
import 'fold.dart';
import 'urgency.dart';
import 'messages.dart';

/// The classes the safety rules use (wave 1, then wave 2 from
/// medicines-weight.md F1–F7 and §5).
enum MedicineClass {
  /// Lithium (mood-anxiety.md F9 [M18]; the lithium red flag, 0003 part 2.1).
  lithium,

  /// Antipsychotics (mood-anxiety.md F9 [M19]: all led to more weight gain).
  antipsychotic,

  /// ADHD stimulants (adhd.md §1.4, §1.9).
  stimulant,

  /// Antidepressants, including mirtazapine (mood-anxiety.md F9 [M15]–[M17]).
  antidepressant,

  /// Any of lithium, antipsychotics or antidepressants: the "psychiatric
  /// medicine" of the level-1 appetite rule (0003 part 2.1).
  psychiatric,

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

const _lithium = ['lithium', 'litiu', 'priadel', 'camcolit', 'liskonum', 'lithiofor', 'quilonum'];

/// Clozapine and olanzapine, marked: quitting smoking raises their levels
/// (conditions README §3.8; area 11 K4).
const _clozapineOrOlanzapine = ['clozapin', 'leponex', 'clozaril', 'olanzapin', 'zyprexa', 'zalasta'];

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

List<String> _words(String text) =>
    foldDiacritics(text).split(RegExp('[^a-z0-9]+')).where((w) => w.isNotEmpty).toList();

bool _hasAny(String name, List<String> stems) => _words(name).any((word) => stems.any(word.startsWith));

/// The classes of one typed medicine [name].
Set<MedicineClass> classesOf(String name) {
  final classes = <MedicineClass>{
    if (_hasAny(name, _lithium)) MedicineClass.lithium,
    if (_hasAny(name, _antipsychotics)) MedicineClass.antipsychotic,
    if (_hasAny(name, _stimulants)) MedicineClass.stimulant,
    if (_hasAny(name, _antidepressants)) MedicineClass.antidepressant,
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
  // Every tricyclic, SSRI, mirtazapine and duloxetine is an antidepressant
  // (the wave-1 list may miss a name the wave-2 lists hold; adding it only
  // widens the level-1 appetite rule, a tightening).
  if (classes.any(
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

/// The classes of every medicine in [names].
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
bool isClozapineOrOlanzapine(String name) => _hasAny(name, _clozapineOrOlanzapine);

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

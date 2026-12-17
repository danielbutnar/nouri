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

/// The classes the wave-1 safety rules use.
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
}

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
  };
  if (classes.any((c) => c != MedicineClass.stimulant)) classes.add(MedicineClass.psychiatric);
  return classes;
}

/// The classes of every medicine in [names].
Set<MedicineClass> classesOfAll(Iterable<String> names) => {for (final name in names) ...classesOf(name)};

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

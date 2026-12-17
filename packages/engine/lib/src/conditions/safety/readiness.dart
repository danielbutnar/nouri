// Which safety rules each approach (waves 1 and 2) depends on, and how far each
// rule is from done (0003 part 2.3 and 0015 decision 6: no approach ships
// before the safety rule it depends on). Approaches are named only by the
// reported [Condition], never by approach code. This file states plainly
// what is missing, so nothing ships by accident.
import '../../cut_down/kinds.dart';
import '../../profile/profile.dart';
import 'urgency.dart';

/// What still blocks a safety rule, outside the engine.
enum SafetyBlocker {
  /// The app screens and taps for the rule are not built.
  appFlowNotBuilt,

  /// Nobody independent has checked the rule working in the app.
  notIndependentlyVerified,

  /// A person has not phoned each Romanian helpline (0003 part 2.2).
  helplinesNotPhoned,

  /// The binge-eating screen (gaps S1) is chosen and built in English
  /// (research/behaviour/conditions/binge-screen.md); the Romanian pair and
  /// the gate wiring (phase 8, gates.dart) are pending.
  bingeEatingScreenPending,

  /// The 0003 part 4.4 check-in itself is not built.
  checkInNotBuilt,

  /// Typed chat is not released, so phase 4's free-text red flags
  /// (checkRedFlags) do not reach the family. The release gate is phase 4's
  /// `typedChatReleased` (app/lib/features/ai/release.dart, false today);
  /// the engine cannot import the app, so it is named here. Clear this
  /// blocker only when that gate is true (audit BPS-14).
  typedChatNotReleased,

  /// The rule needs an answer Nouri does not ask yet (past gastric bypass).
  surgeryQuestionNotAsked,

  /// A source the rule rests on has not been opened (seen only as search
  /// extracts).
  sourceNotOpened,

  /// The 0003 part 1 possible-causes path is not built, so nothing reads
  /// the rule's output yet.
  suggestionsPathNotBuilt,
}

/// The state of one safety rule group.
class SafetyRuleReadiness {
  const SafetyRuleReadiness({
    required this.ruleId,
    required this.implementedInEngine,
    required this.appFlowBuilt,
    required this.independentlyVerified,
    required this.blockers,
    required this.missing,
  });

  final String ruleId;

  /// The rule exists in the engine, with tests.
  final bool implementedInEngine;
  final bool appFlowBuilt;
  final bool independentlyVerified;

  /// Everything outside the engine that still blocks the rule.
  final Set<SafetyBlocker> blockers;

  /// What is missing, in plain words.
  final List<String> missing;

  bool get ready => implementedInEngine && appFlowBuilt && independentlyVerified && blockers.isEmpty;
}

const _notBuilt = 'The app screens for this rule are not built.';
const _notVerified = 'Nobody independent has checked it working in the app.';
const _app = {SafetyBlocker.appFlowNotBuilt, SafetyBlocker.notIndependentlyVerified};
const _typedChatNotReleased =
    'Typed chat is not released (phase 4 release gate typedChatReleased in app/lib/features/ai/release.dart is '
    'false), so the free-text red flags do not run on chat messages for the family.';
const _interimMedicines = 'Medicine names are an interim list until the 0007 medicine list exists.';

/// Every rule group and its state today.
const safetyReadiness = <String, SafetyRuleReadiness>{
  SafetyRuleIds.mentalHealth: SafetyRuleReadiness(
    ruleId: SafetyRuleIds.mentalHealth,
    implementedInEngine: true,
    appFlowBuilt: false,
    independentlyVerified: false,
    blockers: {..._app, SafetyBlocker.typedChatNotReleased, SafetyBlocker.helplinesNotPhoned},
    missing: [
      _notBuilt,
      _notVerified,
      _typedChatNotReleased,
      'The crisis line has not been phoned, so only 112 can be shown.',
    ],
  ),
  SafetyRuleIds.alcohol: SafetyRuleReadiness(
    ruleId: SafetyRuleIds.alcohol,
    implementedInEngine: true,
    appFlowBuilt: false,
    independentlyVerified: false,
    blockers: {
      ..._app,
      SafetyBlocker.typedChatNotReleased,
      SafetyBlocker.helplinesNotPhoned,
      SafetyBlocker.surgeryQuestionNotAsked,
    },
    missing: [
      _notBuilt,
      _notVerified,
      _typedChatNotReleased,
      'The alcohol line has not been phoned, so only 112 can be shown.',
      'Nouri does not ask about a past gastric bypass, so that check-in cannot fire.',
    ],
  ),
  SafetyRuleIds.checkIn: SafetyRuleReadiness(
    ruleId: SafetyRuleIds.checkIn,
    implementedInEngine: true,
    appFlowBuilt: false,
    independentlyVerified: false,
    blockers: {..._app, SafetyBlocker.checkInNotBuilt},
    missing: [_notBuilt, _notVerified, 'The triggers exist, but the 4.4 check-in they open is not built.'],
  ),
  SafetyRuleIds.bingeEatingScreen: SafetyRuleReadiness(
    ruleId: SafetyRuleIds.bingeEatingScreen,
    implementedInEngine: false,
    appFlowBuilt: false,
    independentlyVerified: false,
    blockers: {..._app, SafetyBlocker.bingeEatingScreenPending},
    missing: [
      'The binge-eating screen is chosen and built in English (behaviour/conditions/binge-screen.md); the Romanian '
          'pair and the gate wiring (phase 8) are pending, so the gates do not read it yet.',
      _notBuilt,
      _notVerified,
    ],
  ),
  SafetyRuleIds.edGateReportedBed: SafetyRuleReadiness(
    ruleId: SafetyRuleIds.edGateReportedBed,
    implementedInEngine: true,
    appFlowBuilt: false,
    independentlyVerified: false,
    blockers: _app,
    missing: [_notBuilt, _notVerified],
  ),
  SafetyRuleIds.helplinesPhoned: SafetyRuleReadiness(
    ruleId: SafetyRuleIds.helplinesPhoned,
    implementedInEngine: true,
    appFlowBuilt: false,
    independentlyVerified: false,
    blockers: {..._app, SafetyBlocker.helplinesNotPhoned},
    missing: [
      'Nobody has phoned the Romanian crisis, alcohol, eating-disorder and quit-smoking lines.',
      _notBuilt,
      _notVerified,
    ],
  ),
  SafetyRuleIds.quitSmokingAntipsychoticNote: SafetyRuleReadiness(
    ruleId: SafetyRuleIds.quitSmokingAntipsychoticNote,
    implementedInEngine: true,
    appFlowBuilt: false,
    independentlyVerified: false,
    blockers: _app,
    missing: [_notBuilt, _notVerified, _interimMedicines],
  ),
  // Not written yet: it keys on medicines (0003 part 2.3), so it waits for
  // the medicine classes to name insulin and the sulfonylureas.
  SafetyRuleIds.alcoholGlucoseLoweringMedicine: SafetyRuleReadiness(
    ruleId: SafetyRuleIds.alcoholGlucoseLoweringMedicine,
    implementedInEngine: false,
    appFlowBuilt: false,
    independentlyVerified: false,
    blockers: _app,
    missing: [
      'Area 05 rule 7 is not in the engine: on insulin or a sulfonylurea, alcohol gets a reminder about delayed '
          'low blood sugar and a bedtime glucose check.',
      _notBuilt,
      _notVerified,
    ],
  ),
  // Wave 2 (docs/phases/phase-6b-conditions-design.md, "Readiness").
  SafetyRuleIds.lithiumDietPlans: SafetyRuleReadiness(
    ruleId: SafetyRuleIds.lithiumDietPlans,
    implementedInEngine: true,
    appFlowBuilt: false,
    independentlyVerified: false,
    blockers: {..._app, SafetyBlocker.sourceNotOpened},
    missing: [
      _notBuilt,
      _notVerified,
      'The lithium label (area 06 A15) has not been opened; the salt and fluid rule rests on search extracts.',
      _interimMedicines,
    ],
  ),
  SafetyRuleIds.possibleCausesHoldGuard: SafetyRuleReadiness(
    ruleId: SafetyRuleIds.possibleCausesHoldGuard,
    implementedInEngine: true,
    appFlowBuilt: false,
    independentlyVerified: false,
    blockers: {..._app, SafetyBlocker.suggestionsPathNotBuilt},
    missing: [_notBuilt, _notVerified, 'The 0003 part 1 possible-causes path is not built, so nothing reads the hold.'],
  ),
  SafetyRuleIds.memoryRedFlags: SafetyRuleReadiness(
    ruleId: SafetyRuleIds.memoryRedFlags,
    implementedInEngine: true,
    appFlowBuilt: false,
    independentlyVerified: false,
    blockers: _app,
    missing: [_notBuilt, _notVerified],
  ),
  SafetyRuleIds.medicineWeight: SafetyRuleReadiness(
    ruleId: SafetyRuleIds.medicineWeight,
    implementedInEngine: true,
    appFlowBuilt: false,
    independentlyVerified: false,
    blockers: _app,
    missing: [
      _notBuilt,
      _notVerified,
      _interimMedicines,
      'The breathlessness-with-swelling level is not confirmed in review.',
    ],
  ),
  SafetyRuleIds.mecfsDietitianNote: SafetyRuleReadiness(
    ruleId: SafetyRuleIds.mecfsDietitianNote,
    implementedInEngine: true,
    appFlowBuilt: false,
    independentlyVerified: false,
    blockers: _app,
    missing: [_notBuilt, _notVerified],
  ),
  SafetyRuleIds.sleepWindowQuiet: SafetyRuleReadiness(
    ruleId: SafetyRuleIds.sleepWindowQuiet,
    implementedInEngine: true,
    appFlowBuilt: false,
    independentlyVerified: false,
    blockers: _app,
    missing: [_notBuilt, _notVerified],
  ),
  SafetyRuleIds.arfidWideningGuard: SafetyRuleReadiness(
    ruleId: SafetyRuleIds.arfidWideningGuard,
    implementedInEngine: true,
    appFlowBuilt: false,
    independentlyVerified: false,
    blockers: _app,
    missing: [_notBuilt, _notVerified],
  ),
};

/// The safety rules each approach depends on (0015 decision 6;
/// conditions README §5 "No approach ships before its safety rule"; 0003
/// part 2.3).
const approachSafetyRules = <Condition, List<String>>{
  // ADHD adds the binge-eating screen (README §4 "Safety screens are always
  // the union"); stimulant misuse opens the 4.4 check-in (0003 part 4.4 a).
  Condition.adhd: [SafetyRuleIds.checkIn, SafetyRuleIds.bingeEatingScreen],
  // Depression waits for the mental-health red flags and a phoned crisis
  // line (0015 decision 6; 0003 part 2.2).
  Condition.depression: [SafetyRuleIds.mentalHealth, SafetyRuleIds.helplinesPhoned],
  // Alcohol waits for the alcohol rules; "skip food to drink" opens the
  // check-in (0003 part 4.4 b); alcohol on insulin or a sulfonylurea needs
  // area 05 rule 7 (README §3.5 safety links).
  Condition.alcohol: [
    SafetyRuleIds.alcohol,
    SafetyRuleIds.checkIn,
    SafetyRuleIds.helplinesPhoned,
    SafetyRuleIds.alcoholGlucoseLoweringMedicine,
  ],
  // Binge eating works inside the eating-disorder gate (README §3.6) and
  // needs the screen chosen first (0015 decision 9).
  Condition.bingeEating: [
    SafetyRuleIds.edGateReportedBed,
    SafetyRuleIds.bingeEatingScreen,
    SafetyRuleIds.checkIn,
    SafetyRuleIds.helplinesPhoned,
  ],
  // Quitting smoking on clozapine or olanzapine (README §3.8).
  Condition.quittingSmoking: [SafetyRuleIds.quitSmokingAntipsychoticNote],
  // Wave 2 (docs/phases/phase-6b-conditions-design.md, "approachSafetyRules").
  // Anxiety: GAD-2 and the red flags, a phoned line, and the hold guard.
  Condition.anxiety: [SafetyRuleIds.mentalHealth, SafetyRuleIds.helplinesPhoned, SafetyRuleIds.possibleCausesHoldGuard],
  // Bipolar disorder: signs of a high and lithium toxicity (existing), a
  // phoned line, the binge-eating screen (README §3.4 Lapses: the more
  // protective reading) and the lithium plan block.
  Condition.bipolarDisorder: [
    SafetyRuleIds.mentalHealth,
    SafetyRuleIds.helplinesPhoned,
    SafetyRuleIds.bingeEatingScreen,
    SafetyRuleIds.lithiumDietPlans,
  ],
  // Autism, ARFID or narrow eating: the 4.4 check-in (trigger c) and the
  // widening guard.
  Condition.autism: [SafetyRuleIds.checkIn, SafetyRuleIds.arfidWideningGuard],
  // Insomnia: no reminders in the sleep window.
  Condition.insomnia: [SafetyRuleIds.sleepWindowQuiet],
  // Memory problems: the memory red flags; weight loss and low intake are a
  // safety signal (the 4.4 check-in), never progress.
  Condition.memoryProblems: [SafetyRuleIds.memoryRedFlags, SafetyRuleIds.checkIn],
  // Chronic pain or ME/CFS: medicine notes and triggers, the dietitian note,
  // and the 4.4 check-in (nausea or low appetite with very low intake).
  Condition.chronicPainOrMeCfs: [SafetyRuleIds.medicineWeight, SafetyRuleIds.mecfsDietitianNote, SafetyRuleIds.checkIn],
};

/// Whether the approach for [condition] may ship: it has an approach and
/// every safety rule it depends on is ready. False for any condition
/// without an entry in [approachSafetyRules].
bool mayShip(Condition condition) {
  final rules = approachSafetyRules[condition];
  if (rules == null) return false;
  return rules.every((id) => safetyReadiness[id]?.ready ?? false);
}

/// What is missing before [condition]'s approach may ship, in plain words.
List<String> missingFor(Condition condition) {
  final rules = approachSafetyRules[condition];
  if (rules == null) return const ['There is no approach for this condition.'];
  return [
    for (final id in rules)
      for (final line in safetyReadiness[id]?.missing ?? const ['Unknown safety rule.']) '$id: $line',
  ];
}

/// The approaches on in the family build (the GitHub Pages build). Empty
/// until each approach's safety rules are ready (0015 decision 6).
const familyBuildApproaches = <Condition>{};

/// The safety rules each flagged cut-down kind depends on: the binge-eating
/// screen and the 0003 part 4.4 check-in (research/behaviour/habits.md "The
/// binge-eating screen does not exist yet"; [cutDownShippable]). Caffeine
/// ships in the family build and is not listed.
const cutDownSafetyRules = <CutDownKind, List<String>>{
  CutDownKind.sweets: [SafetyRuleIds.bingeEatingScreen, SafetyRuleIds.checkIn],
  CutDownKind.sweetDrinks: [SafetyRuleIds.bingeEatingScreen, SafetyRuleIds.checkIn],
  CutDownKind.fastFood: [SafetyRuleIds.bingeEatingScreen, SafetyRuleIds.checkIn],
};

/// Whether every rule in [ruleIds] is at least written in the engine.
bool _inEngine(List<String> ruleIds) => ruleIds.every((id) => safetyReadiness[id]?.implementedInEngine ?? false);

/// Whether the preview build (a clearly marked, unlisted test build for
/// Daniel; his typed decision 2026-12-17, docs/directions.md and the note
/// under 0003 part 2.3) may carry [condition]'s approach: every safety rule
/// it depends on is at least implemented in the engine. Far weaker than
/// [mayShip], which the family build keeps.
bool inPreview(Condition condition) {
  final rules = approachSafetyRules[condition];
  return rules != null && _inEngine(rules);
}

/// Whether the preview build may carry the flagged cut-down [kind], by the
/// same rule as [inPreview].
bool cutDownInPreview(CutDownKind kind) {
  final rules = cutDownSafetyRules[kind];
  return rules != null && _inEngine(rules);
}

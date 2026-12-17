// The condition approaches of wave 1 (decision 0015; research/behaviour/
// conditions/README.md §3.1, §3.2, §3.5, §3.6, §3.8), the registry of all
// eleven, and the types every approach uses. Wave 2 lives in
// approaches_wave2.dart (docs/phases/phase-6b-conditions-design.md). An
// approach exists only when the person reported the condition and opted in
// to it: nothing here switches on by itself, and nothing here diagnoses.
//
// Each change says which dimension it sets (README §4), in plain words in
// English and Romanian, and carries its evidence as data. The exact feature
// changes are grade C design choices unless the source grades them
// (README §3: "All feature changes are grade C unless a grade is given").
//
// Safety does not live here. Safety keys on symptoms, answers, medicines and
// age, never on an approach (0003 part 2.3). Each approach only names the
// safety rules it depends on ([ConditionApproach.safetyRules]), so the
// readiness registry can hold it back until they exist (0015 decision 6).
import '../profile/profile.dart';
import 'approach_state.dart';
import 'approaches_wave2.dart';
import 'dimensions.dart';
import 'evidence.dart';

/// The safety rules the approaches depend on, by id. The readiness
/// registry (conditions/safety, with its own SafetyRuleIds) matches these
/// strings.
abstract final class ApproachRuleIds {
  /// 0003 part 2.1 mental-health red flags (README §5, row 1).
  static const mentalHealthRedFlags = 'mental-health-red-flags';

  /// 0003 part 2 alcohol red flags (addiction §3; README §5).
  static const alcoholRedFlags = 'alcohol-red-flags';

  /// The 0003 part 4.4 check-in (stimulant misuse; skipping food to drink).
  static const checkIn44 = 'check-in-4.4';

  /// The binge-eating questions (research/behaviour/conditions/binge-screen.md;
  /// gaps S1): built in English, the gate wiring (phase 8) pending.
  static const bingeEatingScreen = 'binge-eating-screen';

  /// A reported binge-eating disorder counts as an eating-disorder answer
  /// in SafetyGates (0003 parts 4.1–4.3).
  static const edGateReportedBed = 'ed-gate-reported-bed';

  /// Each helpline verified from official sources, re-checked yearly; the
  /// id keeps its old spelling (0003 part 2.2; helplines.dart).
  static const helplinesPhoned = 'helplines-phoned';

  /// Quitting smoking on clozapine or olanzapine: "tell your prescriber"
  /// (area 11 K4).
  static const quitSmokingAntipsychoticNote = 'quit-smoking-antipsychotic-note';

  /// Alcohol on insulin or a sulfonylurea: delayed hypoglycaemia (area 05
  /// rule 7; README §3.5).
  static const alcoholGlucoseLoweringMedicine = 'alcohol-glucose-lowering-medicine';

  // Wave 2 (docs/phases/phase-6b-conditions-design.md, "New safety rules").
  // Each keys on symptoms, answers, medicines or age, never on an approach
  // (0003 part 2.3).

  /// Anxiety: a held "worth checking" item is only ever level 0–1 and
  /// spotted from logs; level 2–3 and anything the person raised is shown at
  /// once; removing the preference releases every held item.
  static const possibleCausesHoldGuard = 'possible-causes-hold-guard';

  /// On lithium: no fasting, time-restricted, very-low-calorie or low-salt
  /// plans; religious fasting days get "check with your prescriber first".
  static const lithiumDietPlans = 'lithium-diet-plans';

  /// Memory problems: choking, food sticking, new confusion, or forgetting
  /// meals with weight loss → level 2. Never from missed reminders.
  static const memoryRedFlags = 'memory-red-flags';

  /// Neutral weight notes per medicine class and the prescriber triggers.
  static const medicineWeight = 'medicine-weight';

  /// ME/CFS: weight change, a restrictive diet or being housebound →
  /// level 1 "a dietitian who knows ME/CFS can help".
  static const mecfsDietitianNote = 'mecfs-dietitian-note';

  /// No reminder inside the person's own sleep window.
  static const sleepWindowQuiet = 'sleep-window-quiet';

  /// Food widening stops on the eating-disorder gate, a low adult BMI,
  /// under 18, falling weight or intake, or an open 0003 part 4.4 check-in.
  static const arfidWideningGuard = 'arfid-widening-guard';
}

/// Every safety rule id an approach may name.
const safetyRuleIds = <String>[
  ApproachRuleIds.mentalHealthRedFlags,
  ApproachRuleIds.alcoholRedFlags,
  ApproachRuleIds.checkIn44,
  ApproachRuleIds.bingeEatingScreen,
  ApproachRuleIds.edGateReportedBed,
  ApproachRuleIds.helplinesPhoned,
  ApproachRuleIds.quitSmokingAntipsychoticNote,
  ApproachRuleIds.alcoholGlucoseLoweringMedicine,
  ApproachRuleIds.possibleCausesHoldGuard,
  ApproachRuleIds.lithiumDietPlans,
  ApproachRuleIds.memoryRedFlags,
  ApproachRuleIds.medicineWeight,
  ApproachRuleIds.mecfsDietitianNote,
  ApproachRuleIds.sleepWindowQuiet,
  ApproachRuleIds.arfidWideningGuard,
];

/// When a change applies, from the inside answers and today's date.
typedef AppliesWhen = bool Function(InsideAnswers answers, DateTime today);

/// The part of a change's effect that comes from the person's answers
/// (dose times, the quit date).
typedef EffectFromAnswers = Dimensions Function(InsideAnswers answers);

/// One change an approach makes, shown in the preview with its own switch.
class ApproachChange {
  const ApproachChange({
    required this.id,
    required this.dimension,
    required this.summary,
    required this.summaryRo,
    required this.effect,
    required this.evidence,
    this.fromAnswers,
    this.defaultOn = true,
    this.switchable = true,
    this.appliesWhen,
    this.alsoSets = const {},
    this.displayOnly = false,
  });

  /// Stable id, stored in [ApproachChoice.offChanges].
  final String id;

  /// The dimension this change mainly sets (for a [displayOnly] change, the
  /// one it is shown under).
  final DimensionKind dimension;

  /// Other dimensions the same change sets, when one person-facing change
  /// needs several values (bipolar fixed meal times set planning and
  /// reminder style; the "Low energy today" state sets five).
  final Set<DimensionKind> alsoSets;

  /// Shows the person something and sets no dimension value (the chronic
  /// pain or ME/CFS "your own activity level" line).
  final bool displayOnly;

  /// Every dimension this change sets; empty for a [displayOnly] change.
  Set<DimensionKind> get dimensions => displayOnly ? const {} : {dimension, ...alsoSets};

  /// Plain English, one or two short sentences.
  final String summary;
  final String summaryRo;

  /// The dimension values this change sets; everything else stays neutral.
  final Dimensions effect;
  final EffectFromAnswers? fromAnswers;
  final List<Evidence> evidence;

  /// On when the approach starts. Off-by-default changes are opt-in.
  final bool defaultOn;

  /// The person may switch it off. Not switchable: a change that repeats a
  /// 0003 protection (a switch would do nothing), one whose own state is the
  /// person's switch (the low period), and the binge-eating core that works
  /// inside the eating-disorder gate (regular eating, never skipping a meal
  /// to make up; gaps S1, 0003 part 4.4). Every other change has a switch
  /// (0015 decision 2).
  final bool switchable;

  /// Null: always applies while the approach is active.
  final AppliesWhen? appliesWhen;

  /// The person keeps this change on, given their [choice].
  bool isOnFor(ApproachChoice choice) {
    if (!switchable) return true;
    return defaultOn ? !choice.offChanges.contains(id) : choice.onChanges.contains(id);
  }

  /// This change applies to [answers] on [today].
  bool appliesTo(InsideAnswers answers, DateTime today) => appliesWhen?.call(answers, today) ?? true;

  /// The dimension values for [answers].
  Dimensions effectFor(InsideAnswers answers) {
    final extra = fromAnswers;
    return extra == null ? effect : Dimensions.combine([effect, extra(answers)]);
  }
}

/// A question asked once at the start of an approach, then only when it
/// matters (README §7.3).
class InsideQuestion {
  const InsideQuestion({required this.id, required this.text, required this.textRo});

  final String id;
  final String text;
  final String textRo;
}

/// The approach for one reported condition.
class ConditionApproach {
  const ConditionApproach({
    required this.condition,
    required this.name,
    required this.nameRo,
    required this.wave,
    required this.changes,
    required this.insideQuestions,
    required this.safetyRules,
    required this.evidence,
  });

  final Condition condition;

  /// How Nouri names what the person told it, in "Because you told Nouri
  /// about …". The person's report, never a label Nouri gives.
  final String name;
  final String nameRo;

  /// Ship order (README §10.1).
  final int wave;
  final List<ApproachChange> changes;
  final List<InsideQuestion> insideQuestions;

  /// Ids from [safetyRuleIds] that must be live before this ships.
  final List<String> safetyRules;

  /// Why the approach is specific to this condition.
  final List<Evidence> evidence;

  ApproachChange? change(String id) => changes.where((c) => c.id == id).firstOrNull;
}

// Predicates, as top-level functions so the registry stays const.

// Up to 3 only on an explicit yes: an unanswered question keeps the 0012
// offer of 1, because no approach may be used to raise engagement (0003
// part 2.3; behaviour/05 S8). Design choice, grade C.
bool _wantsThree(InsideAnswers a, DateTime today) => a.wantsUpToThree == true;
// On medicine and at least one time set: with no time there is no anchor,
// so nothing is in force yet (0015 decision 2 and criterion 3; design
// choice, grade C).
bool _onStimulantWithTimes(InsideAnswers a, DateTime today) =>
    a.takesStimulant == true && _doseAnchors(a).bodySignals.doseAnchors.isNotEmpty;
bool _lowPeriod(InsideAnswers a, DateTime today) => a.lowPeriodActive(today);
bool _appetiteLess(InsideAnswers a, DateTime today) => a.appetite == Appetite.less;
bool _drinkLess(InsideAnswers a, DateTime today) => a.alcoholGoal == AlcoholGoal.drinkLess;
bool _notAtAll(InsideAnswers a, DateTime today) => a.alcoholGoal == AlcoholGoal.notAtAll;
bool _inQuitWindow(InsideAnswers a, DateTime today) => a.inQuitWindow(today);

Dimensions _doseAnchors(InsideAnswers a) => Dimensions(
  bodySignals: BodySignalsDimension(
    doseAnchors: {
      if (a.doseMinute case final m? when m >= 0 && m < 24 * 60) m,
      if (a.wearOffMinute case final m? when m >= 0 && m < 24 * 60) m,
    },
  ),
);

Dimensions _quitWindow(InsideAnswers a) =>
    Dimensions(bodySignals: BodySignalsDimension(quitWindowEnds: a.quitWindowLastDay));

const _f = EvidenceFiles.conditions;
const _adhd = EvidenceFiles.adhd;
const _mood = EvidenceFiles.mood;
const _add = EvidenceFiles.addiction;
const _gaps = EvidenceFiles.gaps;

/// ADHD (README §3.1; adhd.md §1–3).
const adhdApproach = ConditionApproach(
  condition: Condition.adhd,
  name: 'ADHD',
  nameRo: 'ADHD',
  wave: 1,
  evidence: [
    Evidence(file: _adhd, ref: '[H1]–[H3]', grade: Grade.b, note: 'reward now beats reward later (d 0.43–0.47)'),
    Evidence(file: _adhd, ref: '[H5], [H6]', grade: Grade.b, note: 'time is hard to feel (g 0.69)'),
    Evidence(file: _adhd, ref: '[H10]', grade: Grade.a, note: 'stimulants cut appetite in children (RR 3.66)'),
    Evidence(file: _adhd, ref: '[H12]', grade: Grade.b, note: 'stimulants cut appetite in adults (RR 1.77)'),
  ],
  insideQuestions: [
    InsideQuestion(
      id: 'adhd.medicine',
      text: 'Do you take ADHD medicine? About when does it start and wear off?',
      textRo: 'Iei medicamente pentru ADHD? Cam când încep să acționeze și când trece efectul?',
    ),
    InsideQuestion(
      id: 'adhd.reminders',
      text: 'Would up to 3 reminders a day help?',
      textRo: 'Te-ar ajuta până la 3 mementouri pe zi?',
    ),
  ],
  // Binge-eating screen even without a weight goal (gaps S1); stimulant
  // misuse and "lighter day" never replace the 4.4 check-in (adhd §1.9,
  // [H29]–[H31]).
  safetyRules: [ApproachRuleIds.bingeEatingScreen, ApproachRuleIds.checkIn44],
  changes: [
    ApproachChange(
      id: 'adhd.process-goal',
      dimension: DimensionKind.goal,
      summary: 'One if-then goal tied to an event, like "after my morning dose, I eat breakfast". What it gives you today comes first.',
      summaryRo: 'Un singur obiectiv de tipul „dacă…, atunci…”, legat de un moment din zi, de exemplu „după doza de dimineață, iau micul dejun”. Întâi vezi ce îți aduce azi.',
      effect: Dimensions(goal: GoalDimension(pace: GoalPace.processOnly)),
      evidence: [
        Evidence(file: _adhd, ref: '[H18a]', grade: Grade.b, note: 'if-then plans work in children with ADHD'),
        Evidence(file: _adhd, ref: '[H1]', grade: Grade.b, note: 'a reward today counts more than one later'),
        Evidence(file: _f, ref: '§3.1 Goals', grade: Grade.c),
      ],
    ),
    ApproachChange(
      id: 'adhd.short-plans',
      dimension: DimensionKind.planning,
      summary: 'Plans reach 1 to 3 days ahead, from 3 to 5 meals you repeat. A shopping list that fills itself, and one meal for days with no energy.',
      summaryRo: 'Planurile țin 1–3 zile, din 3–5 mese pe care le repeți. O listă de cumpărături care se completează singură și o masă pentru zilele fără energie.',
      effect: Dimensions(
        planning: PlanningDimension(horizonDays: 3, anchorMeals: true, standingShoppingList: true, noEnergyMeal: true),
      ),
      evidence: [Evidence(file: _adhd, ref: '§3 Planning load', grade: Grade.c)],
    ),
    ApproachChange(
      id: 'adhd.event-reminders',
      dimension: DimensionKind.reminderStyle,
      summary: 'Reminders are tied to events or alarms you choose, never "in 2 hours". A missed one is not sent again.',
      summaryRo: 'Mementourile sunt legate de momente sau alarme alese de tine, niciodată „peste 2 ore”. Unul ratat nu se mai trimite.',
      effect: Dimensions(
        reminderStyle: ReminderStyleDimension(anchorToEvents: true, neverRelativeDelay: true, noRepeats: true),
      ),
      evidence: [
        // adhd.md §3 is a design inference (C); its verification table marks
        // event anchors over "in X hours" unresearched. [H5], [H6] are lab
        // timing tasks of seconds to minutes, so they are named only as the
        // mechanism, as for adhd.short-plans (verify round 4).
        Evidence(
          file: _adhd,
          ref: '§3 Reminders: count and timing',
          grade: Grade.c,
          note: 'design inference; the mechanism is lab timing over seconds to minutes ([H5], [H6], B for that only)',
        ),
        Evidence(file: _gaps, ref: 'S4', grade: Grade.c, note: 'drop, do not queue'),
      ],
    ),
    ApproachChange(
      id: 'adhd.up-to-three',
      dimension: DimensionKind.reminderCount,
      summary: 'Nouri offers up to 3 reminders a day. The default stays 1. You choose.',
      summaryRo: 'Nouri îți oferă până la 3 mementouri pe zi. Implicit rămâne 1. Tu alegi.',
      effect: Dimensions(reminderCount: ReminderCountDimension(offerUpTo: 3)),
      appliesWhen: _wantsThree,
      evidence: [Evidence.designChoice(file: _adhd, ref: '§3 Reminders: count and timing')],
    ),
    ApproachChange(
      id: 'adhd.dose-anchors',
      dimension: DimensionKind.bodySignals,
      summary: 'On medicine days: breakfast before your usual dose, and a meal when it wears off. You set both times.',
      summaryRo: 'În zilele cu medicament: micul dejun înainte de doza obișnuită și o masă când trece efectul. Tu alegi ambele ore.',
      effect: Dimensions(),
      fromAnswers: _doseAnchors,
      appliesWhen: _onStimulantWithTimes,
      evidence: [
        Evidence(file: _adhd, ref: '[H10]', grade: Grade.a, note: 'stimulants cut appetite in children'),
        Evidence(file: _adhd, ref: '[H12]', grade: Grade.b, note: 'stimulants cut appetite in adults'),
        Evidence(file: _f, ref: '§3.1 Reminders', grade: Grade.c, note: 'anchors from area 11 J1'),
      ],
    ),
    ApproachChange(
      id: 'adhd.quick-feedback',
      dimension: DimensionKind.feedback,
      // Ranges only with numbers on (adhd.md §3 Feedback and numbers), so
      // the line stays true when a 0003 lock keeps numbers off (0015
      // criterion 3; verify round 4).
      summary:
          'Right after each log: one line and one icon. Weekly patterns instead of daily totals, as ranges when '
          'numbers are on.',
      summaryRo:
          'Imediat după fiecare notare: un rând și o iconiță. Tipare pe săptămână, nu totaluri zilnice, ca intervale '
          'când cifrele sunt pornite.',
      effect: Dimensions(feedback: FeedbackDimension(immediate: true, oneLineOneIcon: true, form: FeedbackForm.trend)),
      evidence: [
        Evidence(
          file: _adhd,
          ref: '[H1]',
          grade: Grade.b,
          note: 'a reward now counts more than one later (lab money choices)',
        ),
        Evidence(
          file: _adhd,
          ref: '§3 Feedback and numbers',
          grade: Grade.c,
          note: 'feedback right after a log is a design inference from [H1]',
        ),
      ],
    ),
    ApproachChange(
      id: 'adhd.gentle-ring',
      dimension: DimensionKind.reward,
      summary: '3 days out of 7 is enough on the week ring. Streaks are off. No badges.',
      summaryRo: '3 zile din 7 sunt de ajuns pe cercul săptămânii. Fără serii. Fără insigne.',
      effect: Dimensions(reward: RewardDimension(ringEnoughDays: 3, streaksHidden: true, noBadges: true)),
      evidence: [
        Evidence(file: _gaps, ref: 'P2', grade: Grade.c, note: '3 of 7 is enough to learn your week'),
        Evidence(file: _adhd, ref: '[H18f]', grade: Grade.c, note: 'no reward loops'),
      ],
    ),
    ApproachChange(
      id: 'adhd.plan-did-not-fit',
      dimension: DimensionKind.lapse,
      summary: 'After an uneven day: "the plan didn\'t fit the day", then one small tweak to the plan.',
      summaryRo: 'După o zi mai dezordonată: „planul nu s-a potrivit cu ziua”, apoi o mică ajustare a planului.',
      effect: Dimensions(lapse: LapseDimension(script: LapseScript.planDidNotFit)),
      evidence: [Evidence.designChoice(file: _adhd, ref: '§3 Lapse handling')],
    ),
    ApproachChange(
      id: 'adhd.short-tone',
      dimension: DimensionKind.tone,
      summary: 'Short messages. One idea and one question at a time. No talk of willpower.',
      summaryRo: 'Mesaje scurte. O idee și o întrebare pe rând. Fără discuții despre voință.',
      effect: Dimensions(
        tone: ToneDimension(
          short: true,
          oneIdeaPerMessage: true,
          noWillpowerLanguage: true,
          bannedWords: {BannedWord('willpower', 'voință'), BannedWord('just focus', 'doar concentrează-te')},
        ),
      ),
      evidence: [
        Evidence.designChoice(file: _adhd, ref: '§3 Chat tone'),
        Evidence(file: _adhd, ref: '[H18d]', grade: Grade.c, note: 'a warm tone was liked in a pilot'),
      ],
    ),
    ApproachChange(
      id: 'adhd.hunger-last-meal',
      dimension: DimensionKind.bodySignals,
      summary: 'The hunger check also asks "when did you last eat?".',
      summaryRo: 'Verificarea foamei te întreabă și „când ai mâncat ultima oară?”.',
      effect: Dimensions(bodySignals: BodySignalsDimension(hungerCheckWithLastMeal: true)),
      // adhd.md §3 Lapse handling gives the pairing no grade, so C (§3: "All
      // grades below are C ... unless stated"); [H23] is the mechanism only
      // (verify round 7).
      evidence: [
        Evidence(
          file: _adhd,
          ref: '§3 Lapse handling',
          grade: Grade.c,
          note: 'design inference: pairing the hunger check with the last meal is untested',
        ),
        Evidence(file: _adhd, ref: '[H23]', grade: Grade.b, note: 'mechanism: stimulants cut intake, not felt hunger'),
      ],
    ),
  ],
);

/// Depression (README §3.2; mood-anxiety.md F1–F9).
const depressionApproach = ConditionApproach(
  condition: Condition.depression,
  name: 'depression',
  nameRo: 'depresie',
  wave: 1,
  evidence: [
    Evidence(file: _mood, ref: '[M1]', grade: Grade.c, note: 'appetite changes both ways'),
    Evidence(file: _mood, ref: '[M4]', grade: Grade.a, note: 'walking treats depression (g −0.62, low certainty)'),
    Evidence(file: _mood, ref: '[M3]', grade: Grade.a, note: 'lifestyle programmes do not worsen mood'),
    Evidence(file: _mood, ref: '[M8]', grade: Grade.a, note: 'guided help works better than self-guided'),
  ],
  insideQuestions: [
    InsideQuestion(
      id: 'depression.appetite',
      text: 'Has your appetite changed: less, more, or the same?',
      textRo: 'Ți s-a schimbat pofta de mâncare: mai puțină, mai multă sau la fel?',
    ),
    InsideQuestion(
      id: 'depression.low-period',
      text: 'Is this a low period right now?',
      textRo: 'Treci acum printr-o perioadă mai grea?',
    ),
  ],
  // No depression approach before the mental-health red flags and a
  // verified crisis line (README §5; 0003 part 2.2).
  safetyRules: [ApproachRuleIds.mentalHealthRedFlags, ApproachRuleIds.helplinesPhoned],
  changes: [
    ApproachChange(
      id: 'depression.low-period-goals',
      dimension: DimensionKind.goal,
      // The example step is never movement: the line also shows beside the
      // ME/CFS approach, whose ban covers movement suggestions from every
      // source (pain-fatigue.md "Pace, don't push" rule 1 names depression's;
      // phase 6b review fix). Daylight and messaging someone are README
      // §3.2's other activation steps.
      summary:
          'In a low period: no new goals and no step-ups. Just keep the thread, with one small step like some '
          'daylight or a message to someone.',
      summaryRo:
          'Într-o perioadă grea: fără obiective noi și fără pași în plus. Doar păstrezi firul, cu un pas mic, de '
          'exemplu puțină lumină de zi sau un mesaj către cineva.',
      effect: Dimensions(goal: GoalDimension(pace: GoalPace.noNewGoals)),
      appliesWhen: _lowPeriod,
      evidence: [
        Evidence(file: _mood, ref: 'F1', grade: Grade.c),
        Evidence(
          file: _mood,
          ref: '[M4]',
          grade: Grade.a,
          note: 'movement treats depression; never framed as burning food off',
        ),
        Evidence(
          file: _f,
          ref: '§3.2 Goals',
          grade: Grade.c,
          note: 'one activation step: a short walk outside, daylight or a message to someone',
        ),
      ],
    ),
    ApproachChange(
      id: 'depression.no-deficit-low-appetite',
      dimension: DimensionKind.goal,
      // The copy promises no low-intake check: nothing in the family build
      // checks intake, and the 0003 4.4 check-in opens only from typed
      // signals in the demo build (readiness: check-in appFlowBuilt false;
      // audit BPS-2). It points to the GP in plain words instead, as the
      // audit's fix asks; naming nothing, never a diagnosis (design choice,
      // C). Pinned by check_in_promise_test.dart (engine and app).
      summary:
          'While your appetite is low, Nouri starts no new deficit. Nouri does not check how much you eat yet: '
          'if you have been eating much less than usual for a while, tell your GP.',
      summaryRo:
          'Cât timp ai poftă de mâncare mai puțină, Nouri nu începe un deficit nou. Nouri nu verifică încă cât '
          'mănânci: dacă de o vreme mănânci mult mai puțin decât de obicei, spune-i medicului de familie.',
      effect: Dimensions(goal: GoalDimension(deficitPausedByDefault: true)),
      appliesWhen: _appetiteLess,
      evidence: [
        Evidence(file: _mood, ref: '[M1]', grade: Grade.c, note: '45% eat less, 16% more'),
        Evidence(file: _f, ref: '§3.2 Goals', grade: Grade.c),
      ],
    ),
    ApproachChange(
      id: 'depression.easy-meals',
      dimension: DimensionKind.planning,
      summary: 'Three easy meals you like, no-cook options, and never more than 3 choices at once.',
      summaryRo: 'Trei mese ușoare care îți plac, variante fără gătit și niciodată mai mult de 3 opțiuni deodată.',
      effect: Dimensions(planning: PlanningDimension(anchorMeals: true, noCookOptions: true, maxChoices: 3)),
      evidence: [
        Evidence(file: _gaps, ref: 'S6', grade: Grade.c, note: 'bad-day mode'),
        Evidence.designChoice(file: _mood, ref: 'Planning load row'),
      ],
    ),
    ApproachChange(
      id: 'depression.best-time',
      dimension: DimensionKind.reminderStyle,
      // The count is D4's job: 1 by default, and never more than 1 in a low
      // period (depression.low-period-reminders). This change only sets the
      // timing, so the copy does not promise a count another approach may
      // raise outside a low period (README §4 D4).
      summary: 'Reminders come at your best time of day. Never "you haven\'t logged".',
      summaryRo: 'Mementourile vin la ora ta cea mai bună din zi. Niciodată „nu ai notat nimic”.',
      effect: Dimensions(reminderStyle: ReminderStyleDimension(bestTimeOfDay: true, neverNagAboutLogging: true)),
      evidence: [Evidence.designChoice(file: _mood, ref: 'Reminders: timing row')],
    ),
    ApproachChange(
      id: 'depression.low-period-reminders',
      dimension: DimensionKind.reminderCount,
      summary: 'In a low period, Nouri offers no more than 1 reminder a day.',
      summaryRo: 'Într-o perioadă grea, Nouri nu îți oferă mai mult de 1 memento pe zi.',
      effect: Dimensions(reminderCount: ReminderCountDimension(lowPeriod: true)),
      appliesWhen: _lowPeriod,
      // The low-period state itself is the person's switch.
      switchable: false,
      evidence: [
        Evidence(file: _f, ref: '§4 D4', grade: Grade.c),
        Evidence.designChoice(file: _mood, ref: 'Reminders: count row'),
      ],
    ),
    ApproachChange(
      id: 'depression.words-in-low-period',
      dimension: DimensionKind.feedback,
      summary: 'In a low period, feedback is in words, not numbers, and names one thing that went OK.',
      summaryRo:
          'Într-o perioadă grea, părerea lui Nouri vine în cuvinte, nu în cifre, și numește un lucru care a mers bine.',
      effect: Dimensions(feedback: FeedbackDimension(form: FeedbackForm.words)),
      appliesWhen: _lowPeriod,
      evidence: [
        Evidence(file: _mood, ref: 'F2, F7', grade: Grade.c),
        Evidence.designChoice(file: _mood, ref: 'Feedback and numbers row'),
      ],
    ),
    ApproachChange(
      id: 'depression.gentle-ring',
      dimension: DimensionKind.reward,
      summary: '3 days out of 7 is enough. Streaks are hidden. Nothing resets.',
      summaryRo: '3 zile din 7 sunt de ajuns. Seriile sunt ascunse. Nimic nu se resetează.',
      effect: Dimensions(reward: RewardDimension(ringEnoughDays: 3, streaksHidden: true, noResettingCounters: true)),
      evidence: [
        Evidence(file: _gaps, ref: 'P2', grade: Grade.c),
        Evidence.designChoice(file: _mood, ref: 'Streaks and rings row'),
      ],
    ),
    ApproachChange(
      id: 'depression.one-kind-line',
      dimension: DimensionKind.lapse,
      summary: 'After a hard day: one kind line, then done. No "what triggered it?".',
      summaryRo: 'După o zi grea: un rând blând și atât. Fără „ce a declanșat asta?”.',
      effect: Dimensions(lapse: LapseDimension(script: LapseScript.oneKindLine)),
      evidence: [
        Evidence(file: _mood, ref: '[M6]', grade: Grade.a, note: 'self-compassion lowers depression (low quality)'),
        Evidence(file: _mood, ref: 'F4', grade: Grade.c),
      ],
    ),
    ApproachChange(
      id: 'depression.gentle-tone',
      dimension: DimensionKind.tone,
      summary: 'Gentle and short. No exclamation marks. Never "challenge".',
      summaryRo: 'Blând și scurt. Fără semne de exclamare. Niciodată „provocare”.',
      effect: Dimensions(
        tone: ToneDimension(
          gentle: true,
          short: true,
          noExclamation: true,
          bannedWords: {BannedWord('challenge', 'provocare')},
        ),
      ),
      evidence: [
        Evidence(file: _mood, ref: 'F4, F12', grade: Grade.c),
        Evidence.designChoice(file: _mood, ref: 'Chat tone row'),
      ],
    ),
    ApproachChange(
      id: 'depression.appetite-direction',
      dimension: DimensionKind.bodySignals,
      summary: 'Nouri asks whether your appetite is less, more or the same, instead of guessing.',
      summaryRo: 'Nouri te întreabă dacă ai poftă de mâncare mai puțină, mai multă sau la fel, în loc să ghicească.',
      effect: Dimensions(bodySignals: BodySignalsDimension(askAppetiteDirection: true)),
      evidence: [Evidence(file: _mood, ref: '[M1]', grade: Grade.c, note: 'the same label can need opposite help')],
    ),
  ],
);

/// Alcohol: drinking less, not at all, or in recovery (README §3.5;
/// addiction.md §1–3).
const alcoholApproach = ConditionApproach(
  condition: Condition.alcohol,
  name: 'alcohol',
  nameRo: 'alcool',
  wave: 1,
  evidence: [
    Evidence(file: _add, ref: '[X4], [X5]', grade: Grade.a, note: 'brief and digital advice cut drinking a little'),
    Evidence(file: _add, ref: '[X10]', grade: Grade.b, note: 'reduction goals are not worse than abstinence'),
    Evidence(
      file: _add,
      ref: '[X12]',
      grade: Grade.c,
      note: 'alcohol raises next-meal intake (d 1.03); lab meta-analysis, file grade B/C',
    ),
    Evidence(file: _add, ref: '[X14]', grade: Grade.c, note: 'withdrawal can be dangerous'),
  ],
  insideQuestions: [
    InsideQuestion(
      id: 'alcohol.goal',
      text: 'What is your goal: drink less, or not at all?',
      textRo: 'Care e obiectivul tău: să bei mai puțin sau deloc?',
    ),
  ],
  // Alcohol red flags first; "skip food to drink" goes to the 4.4
  // check-in; an alcohol line only once verified, none so far (README §5); alcohol on
  // insulin or a sulfonylurea needs area 05 rule 7 (README §3.5).
  safetyRules: [
    ApproachRuleIds.alcoholRedFlags,
    ApproachRuleIds.checkIn44,
    ApproachRuleIds.helplinesPhoned,
    ApproachRuleIds.alcoholGlucoseLoweringMedicine,
  ],
  changes: [
    ApproachChange(
      id: 'alcohol.drink-less-goal',
      dimension: DimensionKind.goal,
      summary: 'Your goal is drink-free days or a weekly count you pick, with a plan for what to drink instead.',
      summaryRo: 'Obiectivul tău sunt zile fără alcool sau un număr pe săptămână ales de tine, cu un plan pentru ce bei în loc.',
      effect: Dimensions(goal: GoalDimension(pace: GoalPace.processOnly)),
      appliesWhen: _drinkLess,
      evidence: [
        Evidence(file: _add, ref: '[X10]', grade: Grade.b, note: 'the person chooses the goal'),
        Evidence(file: _add, ref: '[X5]', grade: Grade.b, note: 'substitution and problem solving carry the effect'),
      ],
    ),
    ApproachChange(
      id: 'alcohol.not-at-all',
      dimension: DimensionKind.foodRange,
      summary: 'Alcohol never appears in recipes, plans, swaps or chat.',
      summaryRo: 'Alcoolul nu apare niciodată în rețete, planuri, înlocuiri sau conversații.',
      effect: Dimensions(foodRange: FoodRangeDimension(alcoholAbsent: true)),
      appliesWhen: _notAtAll,
      evidence: [
        Evidence(file: _add, ref: '[X10]', grade: Grade.b, note: 'the person chooses the goal'),
        Evidence(file: _f, ref: '§3.5 Goals', grade: Grade.c),
      ],
    ),
    ApproachChange(
      id: 'alcohol.food-before-drinks',
      dimension: DimensionKind.planning,
      summary: 'One plan for your usual drinking evening: food before drinks, and a late-night meal chosen in advance.',
      summaryRo:
          'Un plan pentru seara în care bei de obicei: mâncare înainte de băutură și o masă târzie aleasă dinainte.',
      effect: Dimensions(planning: PlanningDimension(foodBeforeDrinks: true)),
      appliesWhen: _drinkLess,
      evidence: [
        Evidence(
          file: _add,
          ref: '[X12]',
          grade: Grade.c,
          note: 'intake rises after alcohol; lab meta-analysis, file grade B/C',
        ),
        Evidence.designChoice(file: _add, ref: '§3 Planning load'),
      ],
    ),
    ApproachChange(
      id: 'alcohol.cue-before-event',
      dimension: DimensionKind.reminderStyle,
      summary: 'An optional cue before an event you name. Never during or after drinking, never late at night.',
      summaryRo: 'Un semnal opțional înainte de un eveniment ales de tine. Niciodată în timp ce bei sau după, niciodată noaptea târziu.',
      effect: Dimensions(reminderStyle: ReminderStyleDimension(beforeNamedEvent: true, neverLateAtNight: true)),
      defaultOn: false,
      evidence: [
        Evidence.designChoice(
          file: _add,
          ref: '§3 Reminders',
          note: 'design choice; automatic risk-moment prompts are unproven',
        ),
      ],
    ),
    ApproachChange(
      id: 'alcohol.counts-not-calories',
      dimension: DimensionKind.feedback,
      summary: 'Drinks show as counts and drink-free days, never calories. No comparing you with other people.',
      summaryRo: 'Băuturile apar ca număr și zile fără alcool, niciodată ca și calorii. Nu ești comparat cu alții.',
      effect: Dimensions(feedback: FeedbackDimension(noAlcoholCalories: true, noNorms: true)),
      evidence: [
        Evidence(file: _add, ref: '[X9]', grade: Grade.b, note: 'comparing with others had no main effect'),
        Evidence(file: _add, ref: '[X19]', grade: Grade.c, note: 'skipping food to drink goes with disordered eating'),
      ],
    ),
    ApproachChange(
      id: 'alcohol.no-resetting-counter',
      dimension: DimensionKind.reward,
      summary: 'No "days sober" counter that resets. If you ask: drink-free days this month, which only adds up.',
      summaryRo: 'Fără contor de „zile fără băutură” care se resetează. Dacă vrei: zilele fără alcool din luna asta, care doar se adună.',
      effect: Dimensions(reward: RewardDimension(streaksHidden: true, noResettingCounters: true)),
      evidence: [
        Evidence.designChoice(file: _add, ref: '§3 Streaks and rings', note: 'a reset makes a lapse feel like failure'),
      ],
    ),
    ApproachChange(
      id: 'alcohol.lapse-not-relapse',
      dimension: DimensionKind.lapse,
      summary: 'A drink over your plan is a lapse, not a failure. One next step, never "make up for it" with food.',
      summaryRo: 'Un pahar peste plan e doar un pas greșit. Un singur pas următor, niciodată „compensezi” cu mâncarea.',
      effect: Dimensions(lapse: LapseDimension(script: LapseScript.lapseNotRelapse)),
      evidence: [
        Evidence(file: _add, ref: '§3 Lapse handling', grade: Grade.c, note: 'the lapse model from behaviour/04'),
        Evidence(file: _add, ref: '[X19]', grade: Grade.c),
      ],
    ),
    ApproachChange(
      id: 'alcohol.plain-words',
      dimension: DimensionKind.tone,
      summary: 'Plain words like "drinks" and "drink-free days". Never "alcoholic", "addict", "clean" or "relapse" about you.',
      summaryRo: 'Cuvinte simple, ca „băuturi” și „zile fără alcool”. Niciodată „alcoolic”, „dependent”, „curat” sau „recădere” despre tine.',
      effect: Dimensions(
        tone: ToneDimension(
          bannedWords: {
            BannedWord('alcoholic', 'alcoolic'),
            BannedWord('addict', 'dependent'),
            BannedWord('clean', 'curat'),
            BannedWord('relapse', 'recădere'),
          },
        ),
      ),
      evidence: [Evidence.designChoice(file: _add, ref: '§3 Chat tone')],
    ),
  ],
);

/// Binge-eating disorder, and "food addiction" in the person's own words
/// (README §3.6; gaps S1; addiction.md §1.8). 0003 already forces numbers
/// off and blocks deficits for a reported eating disorder; this approach
/// works inside that.
const bingeEatingApproach = ConditionApproach(
  condition: Condition.bingeEating,
  name: 'binge eating',
  nameRo: 'mâncatul compulsiv',
  wave: 1,
  evidence: [
    Evidence(
      file: _gaps,
      ref: 'S1 [G3]',
      grade: Grade.a,
      note: 'CBT and CBT-based self-help cut binges (low-quality trials)',
    ),
    Evidence(file: _gaps, ref: 'S1 [G8]', grade: Grade.c, note: 'they start by building regular eating'),
  ],
  // No inside question yet. "Is a doctor or therapist helping you with
  // this?" (README §3.6) waits for the clinician-plan path (0003 part 7):
  // until a yes changes something, Nouri neither asks nor stores it (README
  // §7.3 "only when relevant" and §8 "store the least"; design choice,
  // grade C).
  insideQuestions: [],
  // The ED gate must count a reported BED; purging or skipped meals go to
  // the 4.4 check-in; an eating-disorder line only once verified (README §3.6).
  safetyRules: [
    ApproachRuleIds.bingeEatingScreen,
    ApproachRuleIds.edGateReportedBed,
    ApproachRuleIds.checkIn44,
    ApproachRuleIds.helplinesPhoned,
  ],
  changes: [
    ApproachChange(
      id: 'binge.regular-eating-first',
      dimension: DimensionKind.goal,
      summary: 'Regular eating first: three meals and planned snacks. Never a food ban.',
      summaryRo: 'Întâi mesele regulate: trei mese și gustări planificate. Niciun aliment interzis.',
      effect: Dimensions(goal: GoalDimension(pace: GoalPace.processOnly, regularEatingFirst: true)),
      switchable: false,
      // [G3] (A) is CBT-programme efficacy, cited at approach level; as an
      // app feature regular eating is C (gaps S1 "grade C as an app
      // feature", from the narrative [G8]; verify round 4).
      evidence: [
        Evidence(
          file: _gaps,
          ref: 'S1 [G8]',
          grade: Grade.c,
          note: 'the CBT-E first step; grade C as an app feature (narrative source)',
        ),
      ],
    ),
    ApproachChange(
      id: 'binge.regular-anchors',
      dimension: DimensionKind.planning,
      summary: 'Plans are built on regular meal times. No forbidden lists, no "detox".',
      summaryRo: 'Planurile au la bază mese la ore regulate. Fără liste interzise, fără „detox”.',
      effect: Dimensions(planning: PlanningDimension(anchorMeals: true)),
      evidence: [
        Evidence(file: _gaps, ref: 'S1', grade: Grade.c),
        Evidence(
          file: _f,
          ref: '§3.6 Planning load',
          grade: Grade.c,
          note: 'restriction raises craving (behaviour/03)',
        ),
      ],
    ),
    ApproachChange(
      id: 'binge.meal-anchor-reminders',
      dimension: DimensionKind.reminderStyle,
      summary: 'Reminders sit on your meal times, inside the number of reminders you chose.',
      summaryRo: 'Mementourile sunt la orele meselor tale, în limita numărului ales de tine.',
      effect: Dimensions(reminderStyle: ReminderStyleDimension(fixedTimes: true, noRepeats: true)),
      evidence: [Evidence.designChoice(file: _f, ref: '§3.6 Reminders')],
    ),
    ApproachChange(
      id: 'binge.words-only',
      dimension: DimensionKind.feedback,
      summary: 'Feedback in words, counting regular-eating days instead of intake.',
      summaryRo: 'Părerea lui Nouri vine în cuvinte și numără zilele cu mese regulate, nu ce ai mâncat.',
      effect: Dimensions(feedback: FeedbackDimension(form: FeedbackForm.words)),
      // 0003 part 4.1 forces numbers off with a reported eating disorder.
      switchable: false,
      evidence: [Evidence(file: _f, ref: '§3.6 Feedback', grade: Grade.c, note: 'forced by 0003 part 4.1')],
    ),
    ApproachChange(
      id: 'binge.no-streaks',
      dimension: DimensionKind.reward,
      summary: 'No streaks and no badges. The ring counts regular-eating days.',
      summaryRo: 'Fără serii și fără insigne. Cercul numără zilele cu mese regulate.',
      effect: Dimensions(reward: RewardDimension(streaksHidden: true, noBadges: true)),
      evidence: [Evidence(file: _f, ref: '§3.6 Streaks and rings', grade: Grade.c, note: '0012: off with the ED gate')],
    ),
    ApproachChange(
      id: 'binge.next-regular-meal',
      dimension: DimensionKind.lapse,
      summary: 'After a binge: kindness first, then your next regular meal. Never skip one to make up.',
      summaryRo: 'După un episod: întâi blândețe, apoi următoarea masă obișnuită. Nu sări niciodată peste una ca să compensezi.',
      effect: Dimensions(lapse: LapseDimension(script: LapseScript.nextRegularMeal)),
      switchable: false,
      evidence: [
        Evidence(file: _gaps, ref: 'S1', grade: Grade.c),
        Evidence(file: _f, ref: '§4 D7', grade: Grade.c, note: 'the binge-eating script wins'),
      ],
    ),
    ApproachChange(
      id: 'binge.own-words',
      dimension: DimensionKind.tone,
      summary:
          'Nouri uses your own words, like "it feels hard to stop once you start", without putting a label on you.',
      summaryRo: 'Nouri folosește cuvintele tale, de exemplu „e greu să mă opresc odată ce încep”, fără să îți pună o etichetă.',
      effect: Dimensions(
        tone: ToneDimension(
          gentle: true,
          bannedWords: {
            BannedWord('detox', 'detoxifiere'),
            BannedWord('forbidden food', 'aliment interzis'),
            BannedWord('addict', 'dependent'),
          },
        ),
      ),
      evidence: [Evidence(file: _add, ref: '[X20]', grade: Grade.c, note: '"food addiction" is contested')],
    ),
    ApproachChange(
      id: 'binge.trigger-food-distance',
      dimension: DimensionKind.foodRange,
      summary: 'Some distance from one food you pick. Only while the eating-disorder protections are not on.',
      summaryRo: 'Puțină distanță față de un aliment ales de tine. Doar cât timp protecțiile pentru tulburări de alimentație nu sunt active.',
      effect: Dimensions(foodRange: FoodRangeDimension(triggerFoodDistance: true)),
      // Opt-in, and removed whenever the eating-disorder gate applies
      // (Dimensions.combine), so with a reported BED it never applies once
      // the gates count it.
      defaultOn: false,
      evidence: [
        Evidence(file: _f, ref: '§3.6', grade: Grade.c, note: 'trigger-food distance stays off under the ED gate'),
        Evidence(file: _gaps, ref: 'S2', grade: Grade.c),
      ],
    ),
  ],
);

/// Quitting smoking (README §3.8; addiction.md §1.9, §1.12).
const quittingSmokingApproach = ConditionApproach(
  condition: Condition.quittingSmoking,
  name: 'quitting smoking',
  nameRo: 'renunțarea la fumat',
  wave: 1,
  evidence: [
    Evidence(file: _add, ref: '[X26]', grade: Grade.b, note: 'about 4.7 kg gain at 12 months, most in 3 months'),
    Evidence(file: _add, ref: '[X30]', grade: Grade.c, note: 'heart risk still falls'),
    Evidence(file: _add, ref: '[X27]', grade: Grade.a, note: 'weight education may lower quitting; low certainty'),
  ],
  insideQuestions: [
    InsideQuestion(id: 'smoking.quit-date', text: 'What is your quit date?', textRo: 'Care e data la care te lași?'),
  ],
  // Clozapine or olanzapine: "tell your prescriber" (area 11 K4). Nouri
  // signposts quit help but is not a quit app [X38]: its safety note shows
  // the verified Stop Fumat line (helplines.dart), which never holds the
  // approach back.
  safetyRules: [ApproachRuleIds.quitSmokingAntipsychoticNote],
  changes: [
    ApproachChange(
      id: 'smoking.protect-the-quit',
      dimension: DimensionKind.goal,
      summary: 'For 3 months after your quit date, no new deficit and weight goals wait. You can keep a deficit if you want.',
      summaryRo: 'Timp de 3 luni după data la care te lași, fără deficit nou, iar obiectivele de greutate așteaptă. Poți păstra un deficit dacă vrei.',
      effect: Dimensions(goal: GoalDimension(deficitPausedByDefault: true)),
      fromAnswers: _quitWindow,
      appliesWhen: _inQuitWindow,
      // addiction.md §3 Goals gives no grade, so C (§3: "All grades C unless
      // stated"); §5 item 5 and the premises table: no trial tests a
      // weight-neutral window. [X26] is the mechanism only and [X27] did not
      // test pausing a deficit (verify round 6).
      evidence: [
        Evidence(file: _add, ref: '§3 Goals', grade: Grade.c, note: 'design inference: protect the quit; untested'),
        Evidence(
          file: _add,
          ref: '[X26]',
          grade: Grade.b,
          note: 'mechanism: about 4.7 kg gain at 12 months in abstainers',
        ),
        Evidence(
          file: _add,
          ref: '[X27]',
          grade: Grade.a,
          note:
              'low certainty: detailed weight education without personalised planning may lower quitting; '
              'no moderate- or high-certainty evidence that weight interventions harm quitting; '
              'pausing a deficit was not tested',
        ),
      ],
    ),
    ApproachChange(
      id: 'smoking.weight-trend',
      dimension: DimensionKind.feedback,
      summary: 'Weight shows only as a smooth trend, with a note: some gain is common after quitting. Your heart is better off either way.',
      summaryRo: 'Greutatea apare doar ca tendință, cu o notă: o creștere e obișnuită după ce te lași. Inima ta câștigă oricum.',
      effect: Dimensions(feedback: FeedbackDimension(form: FeedbackForm.trend)),
      // addiction.md §3 Feedback and numbers gives no grade, so C (§3: "All
      // grades C ... unless stated"); [X26] is the mechanism only (verify
      // round 7).
      evidence: [
        Evidence(
          file: _add,
          ref: '§3 Feedback and numbers',
          grade: Grade.c,
          note: 'design inference; trend-only display untested',
        ),
        Evidence(file: _add, ref: '[X26]', grade: Grade.b, note: 'mechanism: gain is common'),
        Evidence(file: _add, ref: '[X30]', grade: Grade.c),
      ],
    ),
    ApproachChange(
      id: 'smoking.craving-cue',
      dimension: DimensionKind.reminderStyle,
      summary: 'An optional cue at a craving time you set, like after coffee.',
      summaryRo: 'Un semnal opțional la o oră cu poftă de țigară aleasă de tine, de exemplu după cafea.',
      effect: Dimensions(reminderStyle: ReminderStyleDimension(beforeNamedEvent: true)),
      defaultOn: false,
      evidence: [
        Evidence.designChoice(file: _add, ref: '§3 Reminders', note: 'design choice; automatic prompts are unproven'),
      ],
    ),
    ApproachChange(
      id: 'smoking.no-streaks',
      dimension: DimensionKind.reward,
      summary: 'No streaks and no counter that resets.',
      summaryRo: 'Fără serii și fără contor care se resetează.',
      effect: Dimensions(reward: RewardDimension(streaksHidden: true, noResettingCounters: true)),
      evidence: [Evidence.designChoice(file: _add, ref: '§3 Streaks and rings')],
    ),
    ApproachChange(
      id: 'smoking.lapse-not-relapse',
      dimension: DimensionKind.lapse,
      summary: 'A cigarette is a lapse, not a failure. One next step.',
      summaryRo: 'O țigară e doar un pas greșit. Un singur pas următor.',
      effect: Dimensions(lapse: LapseDimension(script: LapseScript.lapseNotRelapse)),
      evidence: [
        Evidence(file: _add, ref: '§3 Lapse handling', grade: Grade.c, note: 'the lapse model from behaviour/04'),
      ],
    ),
  ],
);

/// Wave 1 (README §10.1). Every one is behind a flag that is off in the
/// family build until its safety rules exist (0015 decision 6).
const wave1Approaches = <ConditionApproach>[
  adhdApproach,
  depressionApproach,
  alcoholApproach,
  bingeEatingApproach,
  quittingSmokingApproach,
];

/// Every approach in the registry: wave 1 and wave 2 (approaches_wave2.dart),
/// eleven in all. The resolver iterates this list. None is in the family
/// build (familyBuildApproaches is empty; 0015 decision 6).
const allApproaches = <ConditionApproach>[...wave1Approaches, ...wave2Approaches];

/// The approach for [condition], if one exists. The six medical conditions
/// have none.
ConditionApproach? approachFor(Condition condition) => allApproaches.where((a) => a.condition == condition).firstOrNull;

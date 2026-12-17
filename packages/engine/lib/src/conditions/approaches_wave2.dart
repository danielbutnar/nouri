// The condition approaches of wave 2 (decision 0015 item 1 and item 9;
// docs/phases/phase-6b-conditions-design.md): anxiety; bipolar disorder;
// autism, ARFID and narrow eating; insomnia; memory problems; chronic pain or
// ME/CFS. As in wave 1, an approach exists only when the person reported the
// condition and opted in; nothing switches on by itself, nothing diagnoses,
// and safety keys on symptoms, answers, medicines and age, never on an
// approach (0003 part 2.3). Each approach only names the safety rules it
// depends on, so the readiness registry holds it back until they are ready
// (0015 decision 6). None is in the family build.
//
// Evidence cites the source file, not the README section, for anything the
// README has not yet absorbed (pain-fatigue.md, medicines-weight.md,
// wave2-evidence.md; spec ground rule 12). Every feature change is grade C
// unless the source grades it (README §3). The corrections in
// wave2-evidence.md Part 1 are binding (spec ground rule 13).
//
// The Romanian text here is a draft by the build slice and has not been
// reviewed by a native speaker ([wave2RomanianReviewed]).
import '../profile/profile.dart';
import 'approach_state.dart';
import 'approaches.dart';
import 'dimensions.dart';
import 'evidence.dart';

/// The wave-2 Romanian copy (names, changes, questions) is a draft that no
/// native speaker has reviewed yet.
const wave2RomanianReviewed = false;

const _f = EvidenceFiles.conditions;
const _mood = EvidenceFiles.mood;
const _gaps = EvidenceFiles.gaps;
const _om = EvidenceFiles.otherModel;
const _pain = EvidenceFiles.painFatigue;
const _w2 = EvidenceFiles.wave2;
const _who = 'areas/04-who-you-are.md';

// Predicates and answer-driven effects, top-level so the registry stays
// const.

// Words-only feedback only on the person's own "numbers make me more
// worried" (README §3.3, C).
bool _numbersWorry(InsideAnswers a, DateTime today) => a.numbersFeel == NumbersFeel.makeWorried;
// Holding is only on an explicit "only when I ask"; unanswered is straight
// away (0003 part 1 default).
bool _holdsCauses(InsideAnswers a, DateTime today) => a.holdsPossibleCauses;
bool _wantsFixedMealTimes(InsideAnswers a, DateTime today) => a.wantsFixedMealTimes == true;
// Unanswered is no (spec: autism.widening default no).
bool _wantsWidening(InsideAnswers a, DateTime today) => a.wantsWidening == true;
// Up to 3 only on an explicit yes, never to raise engagement (0003 part
// 2.3; behaviour/05 S8). Design choice, grade C.
bool _wantsThree(InsideAnswers a, DateTime today) => a.wantsUpToThree == true;
bool _meCfsRules(InsideAnswers a, DateTime today) => a.meCfsRulesApply;
bool _painRules(InsideAnswers a, DateTime today) => a.chronicPainRulesApply;
bool _lowEnergy(InsideAnswers a, DateTime today) => a.lowPeriodActive(today);
// Nothing to show until the person noted a level.
bool _hasOwnLevel(InsideAnswers a, DateTime today) => a.ownActivityLevel != null;

Dimensions _sensory(InsideAnswers a) =>
    Dimensions(foodRange: FoodRangeDimension(sensoryAvoid: a.sensoryAvoid ?? const {}));

Dimensions _sleepWindow(InsideAnswers a) =>
    Dimensions(reminderStyle: ReminderStyleDimension(quietWindows: {?a.sleepWindow}));

/// Anxiety (README §3.3; mood-anxiety.md F3, F4, F6; wave2-evidence §1.1,
/// §2.5).
const anxietyApproach = ConditionApproach(
  condition: Condition.anxiety,
  name: 'anxiety',
  nameRo: 'anxietate',
  wave: 2,
  evidence: [
    Evidence(
      file: _mood,
      ref: '[M5]',
      grade: Grade.a,
      note: 'movement helps anxiety (median −0.42 vs usual care; low-quality reviews)',
    ),
    Evidence(file: _mood, ref: '[M7]', grade: Grade.a, note: 'compassion-based work helps anxiety (d 0.49)'),
    Evidence(file: _f, ref: '[N18]', grade: Grade.c, note: 'health anxiety goes with distressing searching (r 0.62)'),
    Evidence(file: _w2, ref: '[Q20], [Q21]', grade: Grade.c, note: 'reassurance seeking keeps health anxiety going'),
    Evidence(file: _w2, ref: '[Q23]', grade: Grade.c, note: 'ambiguous information read as threat (g 0.67)'),
    Evidence(
      file: _w2,
      ref: '[Q22]',
      grade: Grade.a,
      note: 'CBT helps health anxiety: a pointer on the adapts screen, never a notification',
    ),
  ],
  insideQuestions: [
    InsideQuestion(
      id: 'anxiety.numbers',
      text: 'Do numbers help you feel in control, or make you more worried?',
      textRo: 'Te ajută cifrele să simți că ai controlul sau te îngrijorează mai mult?',
    ),
    InsideQuestion(
      id: 'anxiety.possible-causes',
      text:
          'When Nouri spots something worth checking with a doctor, should it tell you straight away, or only when '
          'you ask? Urgent things are always shown straight away.',
      textRo:
          'Când Nouri observă ceva ce merită verificat la medic, să îți spună imediat sau doar când întrebi? '
          'Lucrurile urgente apar mereu imediat.',
    ),
  ],
  // GAD-2 ≥ 3 → level 1 (existing); a crisis line only once verified (0003
  // part 2.2); the hold guard keeps level 2–3 and person-raised symptoms out
  // of the "worth checking" list.
  safetyRules: [
    ApproachRuleIds.mentalHealthRedFlags,
    ApproachRuleIds.helplinesPhoned,
    ApproachRuleIds.possibleCausesHoldGuard,
  ],
  changes: [
    ApproachChange(
      id: 'anxiety.process-goals',
      dimension: DimensionKind.goal,
      summary: 'Goals are about what you do, like vegetables at lunch. A weight goal you set yourself stays.',
      summaryRo:
          'Obiectivele sunt despre ce faci, de exemplu legume la prânz. Un obiectiv de greutate ales de tine rămâne.',
      effect: Dimensions(goal: GoalDimension(pace: GoalPace.processOnly)),
      evidence: [Evidence(file: _f, ref: '§3.3 Goals', grade: Grade.c)],
    ),
    ApproachChange(
      id: 'anxiety.predictable-week',
      dimension: DimensionKind.planning,
      summary: 'Plans keep the same shape every week, so there are fewer surprises.',
      summaryRo: 'Planurile au aceeași formă în fiecare săptămână, ca să ai mai puține surprize.',
      effect: Dimensions(planning: PlanningDimension(predictableWeek: true)),
      evidence: [Evidence(file: _f, ref: '§3.3 Planning load', grade: Grade.c)],
    ),
    ApproachChange(
      id: 'anxiety.calm-reminders',
      dimension: DimensionKind.reminderStyle,
      summary: 'Reminders use calm words, never come right after you weigh yourself, and are not sent again if missed.',
      summaryRo:
          'Mementourile folosesc cuvinte liniștite, nu vin niciodată imediat după ce te cântărești și nu se mai '
          'trimit dacă le-ai ratat.',
      effect: Dimensions(reminderStyle: ReminderStyleDimension(notAfterWeighing: true, noRepeats: true)),
      evidence: [
        Evidence(file: _f, ref: '§3.3 Reminders', grade: Grade.c),
        Evidence.designChoice(
          file: _f,
          ref: '§3.3 Reminders',
          note: 'design choice: no repeat of a missed reminder is not in the source',
        ),
      ],
    ),
    ApproachChange(
      id: 'anxiety.weight-trend',
      dimension: DimensionKind.feedback,
      // Kept off by settledBySafety under any numbers lock: the lock hides
      // more, and "weight shows as a trend" would be untrue.
      summary: 'Weight shows as a 4-week trend, with no daily dots.',
      summaryRo: 'Greutatea apare ca tendință pe 4 săptămâni, fără puncte zilnice.',
      effect: Dimensions(feedback: FeedbackDimension(form: FeedbackForm.trend, minTrendWeeks: 4)),
      evidence: [Evidence(file: _f, ref: '§3.3 Feedback and numbers', grade: Grade.c)],
    ),
    ApproachChange(
      id: 'anxiety.numbers-worry',
      dimension: DimensionKind.feedback,
      summary: 'If numbers do not help you: feedback comes in words, not numbers.',
      summaryRo: 'Dacă cifrele nu te ajută: părerea lui Nouri vine în cuvinte, nu în cifre.',
      effect: Dimensions(feedback: FeedbackDimension(form: FeedbackForm.words)),
      appliesWhen: _numbersWorry,
      evidence: [Evidence(file: _f, ref: '§3.3 Inside questions', grade: Grade.c, note: 'sets the hide-numbers mode')],
    ),
    ApproachChange(
      id: 'anxiety.worth-checking-list',
      dimension: DimensionKind.feedback,
      // Engine data only: no possible-causes path reads it yet (spec,
      // "Possible-causes path: engine data only"). The hold guard keeps
      // level 2–3 and anything the person raised out of the list.
      summary:
          'If you choose "only when I ask": things worth checking with a doctor that Nouri spots in your logs wait in a '
          'list you open. Its count is always shown. Urgent things are always shown straight away.',
      summaryRo:
          'Dacă alegi „doar când întreb”: lucrurile pe care Nouri le observă în notările tale și care merită verificate '
          'la medic așteaptă într-o listă pe care o deschizi tu. Numărul lor e mereu afișat. Lucrurile urgente apar '
          'mereu imediat.',
      effect: Dimensions(feedback: FeedbackDimension(possibleCausesOnRequest: true)),
      appliesWhen: _holdsCauses,
      evidence: [
        Evidence(file: _f, ref: '§3.3 Possible causes', grade: Grade.c),
        Evidence(file: _f, ref: '[N18], [N19]', grade: Grade.c, note: '[N19] is a proposed model, not a finding'),
        Evidence(
          file: _w2,
          ref: '[Q20], [Q21]',
          grade: Grade.c,
          note: 'reassurance seeking keeps health anxiety going; no study tested in-app list limits',
        ),
      ],
    ),
    ApproachChange(
      id: 'anxiety.validate-first',
      dimension: DimensionKind.tone,
      // Ordinary copy only: red-flag, level 2–3 and 112 messages are fixed
      // text (0003 part 2) and never pass through a tone filter.
      summary:
          'Nouri shows it understands first, gently, with no exclamation marks. Never "should", "worrying" or '
          '"alarming".',
      summaryRo:
          'Nouri arată întâi că înțelege, blând, fără semne de exclamare. Niciodată „ar trebui”, „îngrijorător” '
          'sau „alarmant”.',
      effect: Dimensions(
        tone: ToneDimension(
          gentle: true,
          noExclamation: true,
          bannedWords: {
            BannedWord('should', 'ar trebui'),
            BannedWord('worrying', 'îngrijorător'),
            BannedWord('alarming', 'alarmant'),
          },
        ),
      ),
      evidence: [
        Evidence(file: _f, ref: '§3.3 Tone', grade: Grade.c),
        Evidence(file: _w2, ref: '[Q23]', grade: Grade.c, note: 'ambiguous wording is read as threat'),
      ],
    ),
  ],
);

/// Bipolar disorder (README §3.4; mood-anxiety.md F9, F11; wave2-evidence
/// §1.2, §2.1, §2.2).
const bipolarApproach = ConditionApproach(
  condition: Condition.bipolarDisorder,
  name: 'bipolar disorder',
  nameRo: 'tulburarea bipolară',
  wave: 2,
  evidence: [
    Evidence(file: _w2, ref: '[Q1]', grade: Grade.a, note: 'structured therapies cut recurrence (OR 0.56)'),
    Evidence(
      file: _w2,
      ref: '[Q2]',
      grade: Grade.b,
      note: 'social rhythm therapy lengthened time to a new episode; later reviews mixed',
    ),
    Evidence(file: _mood, ref: '[M26]', grade: Grade.c, note: 'too much or too little exercise may tip mood'),
    Evidence(
      file: _mood,
      ref: '[M18]',
      grade: Grade.b,
      note: 'lithium raises weight (OR 1.89; file grade A/B); weight only, not salt and fluid (wave2-evidence §1.2)',
    ),
    Evidence(file: _mood, ref: '[M19]', grade: Grade.a, note: 'antipsychotic weight gain comes fast'),
    Evidence(file: _mood, ref: '[M23]–[M25]', grade: Grade.c, note: 'obesity and binge eating more common'),
  ],
  insideQuestions: [
    // Medicines are read from the profile's medicine list (0007), not asked
    // again.
    InsideQuestion(
      id: 'bipolar.meal-times',
      text: 'Would fixed meal times help?',
      textRo: 'Te-ar ajuta mesele la ore fixe?',
    ),
  ],
  // Signs of a high, lithium toxicity and fast antipsychotic gain are the
  // existing mental-health red flags; binge eating after a high goes to the
  // eating-disorder flow, so bipolar waits for the screen (README §3.4
  // Lapses, the more protective reading); the lithium plan block keys on
  // the medicine.
  safetyRules: [
    ApproachRuleIds.mentalHealthRedFlags,
    ApproachRuleIds.helplinesPhoned,
    ApproachRuleIds.bingeEatingScreen,
    ApproachRuleIds.lithiumDietPlans,
  ],
  changes: [
    ApproachChange(
      id: 'bipolar.steady-goals',
      dimension: DimensionKind.goal,
      summary: 'Steady goals only. No stretch goals.',
      summaryRo: 'Doar obiective constante. Fără obiective ambițioase.',
      effect: Dimensions(goal: GoalDimension(pace: GoalPace.steady)),
      evidence: [Evidence(file: _f, ref: '§3.4 Goals', grade: Grade.c)],
    ),
    ApproachChange(
      id: 'bipolar.no-more-is-better',
      dimension: DimensionKind.goal,
      summary: 'Activity is never shown as "more is better". No "do more" pushes.',
      summaryRo: 'Mișcarea nu e prezentată niciodată ca „mai mult e mai bine”. Fără îndemnuri să faci mai mult.',
      effect: Dimensions(goal: GoalDimension(activity: ActivityStance.noMoreIsBetter)),
      evidence: [Evidence(file: _mood, ref: '[M26]', grade: Grade.c, note: 'over- or under-exercising may tip mood')],
    ),
    ApproachChange(
      id: 'bipolar.fixed-meal-times',
      dimension: DimensionKind.planning,
      alsoSets: {DimensionKind.reminderStyle},
      // A routine aid, never "treatment" or "prevents …": no trial of meal
      // timing exists (wave2-evidence §2.1).
      summary: 'If fixed meal times would help: meals at the same times each day, as part of a steady day.',
      summaryRo:
          'Dacă mesele la ore fixe te-ar ajuta: mese la aceleași ore în fiecare zi, ca parte dintr-o zi '
          'echilibrată.',
      effect: Dimensions(
        planning: PlanningDimension(predictableWeek: true, anchorMeals: true),
        reminderStyle: ReminderStyleDimension(fixedTimes: true),
      ),
      appliesWhen: _wantsFixedMealTimes,
      evidence: [
        Evidence(
          file: _w2,
          ref: '[Q6], [Q7]',
          grade: Grade.c,
          note: 'no trial of meal timing; regular meals "may be considered" within social-rhythm monitoring',
        ),
        Evidence(file: _w2, ref: '[Q2]', grade: Grade.b, note: 'regular routines generally, not meal timing'),
      ],
    ),
    ApproachChange(
      id: 'bipolar.same-time-reminders',
      dimension: DimensionKind.reminderStyle,
      summary: 'Reminders come at the same time each day, never late at night.',
      summaryRo: 'Mementourile vin la aceeași oră în fiecare zi, niciodată noaptea târziu.',
      effect: Dimensions(reminderStyle: ReminderStyleDimension(fixedTimes: true, neverLateAtNight: true)),
      evidence: [
        Evidence(file: _f, ref: '§3.4 Reminders', grade: Grade.c),
        Evidence(file: _mood, ref: '[M26]', grade: Grade.c, note: 'balance, rhythm and routine helped'),
      ],
    ),
    ApproachChange(
      id: 'bipolar.no-fasting-plans',
      dimension: DimensionKind.planning,
      // Separate from lithium-diet-plans, which keys on the medicine and is
      // absolute (0003 part 2.3). Switchable: spec open question 3.
      summary: 'Nouri offers no fasting, time-restricted eating or meal-skipping plans.',
      summaryRo: 'Nouri nu îți oferă planuri de post, de mâncat doar într-un interval orar sau de sărit peste mese.',
      effect: Dimensions(planning: PlanningDimension(noFastingPlans: true)),
      evidence: [
        Evidence(file: _w2, ref: '[Q6]', grade: Grade.c, note: 'time-restricted eating is "investigational"'),
        Evidence(file: _w2, ref: '[Q10]', grade: Grade.c, note: '45% relapsed in one small Ramadan cohort'),
      ],
    ),
    ApproachChange(
      id: 'bipolar.calm-tone',
      dimension: DimensionKind.tone,
      summary: 'Calm, gentle messages with no exclamation marks.',
      summaryRo: 'Mesaje calme și blânde, fără semne de exclamare.',
      effect: Dimensions(tone: ToneDimension(gentle: true, noExclamation: true)),
      evidence: [Evidence(file: _f, ref: '§3.4 Feedback', grade: Grade.c)],
    ),
  ],
);

/// Autism, ARFID and narrow eating (README §3.7; other-and-model A1;
/// wave2-evidence §1.4, §2.3, §2.4).
const autismApproach = ConditionApproach(
  condition: Condition.autism,
  name: 'autism, ARFID or narrow eating',
  nameRo: 'autism, ARFID sau alimentație foarte restrânsă',
  wave: 2,
  evidence: [
    Evidence(
      file: _w2,
      ref: '[O1]',
      grade: Grade.c,
      note: 'ARFID in autistic groups about 11% from 3 small studies, very uncertain (corrected precision)',
    ),
    Evidence(file: _om, ref: '[O2]', grade: Grade.c, note: 'nutrient gaps 32% in children with ARFID; may be high'),
    Evidence(file: _om, ref: '[O4]', grade: Grade.c, note: 'autistic traits raised in anorexia'),
    Evidence(file: _w2, ref: '[Q12]', grade: Grade.c, note: 'treatment is clinician-led; uncontrolled evidence'),
    Evidence(file: _w2, ref: '[Q16]', grade: Grade.c, note: 'autistic adults liked minimal, non-pushy apps'),
    Evidence(file: _w2, ref: '[Q17]', grade: Grade.c, note: 'metaphors are harder (lab tasks)'),
  ],
  insideQuestions: [
    InsideQuestion(
      id: 'autism.safe-foods',
      text: 'Which foods are your safe foods?',
      textRo: 'Care sunt alimentele tale sigure?',
    ),
    InsideQuestion(
      id: 'autism.sensory',
      text: 'Any textures, smells, mixed foods or foods touching that you avoid?',
      textRo: 'Eviți anumite texturi, mirosuri, mâncăruri amestecate sau alimente care se ating?',
    ),
    InsideQuestion(
      id: 'autism.widening',
      text: 'Would you like help widening your foods? You choose each step and can stop any time.',
      textRo: 'Ai vrea ajutor să îți lărgești alimentele? Tu alegi fiecare pas și te poți opri oricând.',
    ),
  ],
  // Narrowing range with falling intake or weight → the 4.4 check-in first
  // (safe foods never mask it, MaskingLabel.safeFoods); the widening guard
  // stops widening on falling weight or intake.
  safetyRules: [ApproachRuleIds.checkIn44, ApproachRuleIds.arfidWideningGuard],
  changes: [
    ApproachChange(
      id: 'autism.safe-foods-first',
      dimension: DimensionKind.foodRange,
      summary: 'Plans and nutrient goals start from your safe foods.',
      summaryRo: 'Planurile și obiectivele de nutrienți pornesc de la alimentele tale sigure.',
      effect: Dimensions(foodRange: FoodRangeDimension(safeFoodsFirst: true)),
      evidence: [Evidence(file: _om, ref: 'A1', grade: Grade.c, note: 'the plan works from the safe foods')],
    ),
    ApproachChange(
      id: 'autism.sensory-needs',
      dimension: DimensionKind.foodRange,
      summary: 'The textures, smells, mixed foods or foods touching that you avoid are respected like an allergy.',
      summaryRo:
          'Texturile, mirosurile, mâncărurile amestecate sau alimentele care se ating, pe care le eviți, sunt '
          'respectate ca o alergie.',
      effect: Dimensions(),
      fromAnswers: _sensory,
      evidence: [Evidence(file: _f, ref: '§3.7 Planning load', grade: Grade.c)],
    ),
    ApproachChange(
      id: 'autism.repeat-safe-meals',
      dimension: DimensionKind.planning,
      summary: 'Meals you like repeat, and each week has the same shape.',
      summaryRo: 'Mesele care îți plac se repetă, iar fiecare săptămână are aceeași formă.',
      effect: Dimensions(planning: PlanningDimension(anchorMeals: true, predictableWeek: true)),
      evidence: [
        Evidence(file: _f, ref: '§3.7 Planning load', grade: Grade.c),
        Evidence(file: _om, ref: 'B5 Planning load', grade: Grade.c),
      ],
    ),
    ApproachChange(
      id: 'autism.same-time-plain-reminders',
      dimension: DimensionKind.reminderStyle,
      summary:
          'Reminders come at the same time each day, in plain words. Nothing piles up when you skip one, and Nouri '
          'never says "you haven\'t logged".',
      summaryRo:
          'Mementourile vin la aceeași oră în fiecare zi, în cuvinte simple. Nimic nu se adună dacă sari peste '
          'unul, iar Nouri nu spune niciodată „nu ai notat nimic”.',
      effect: Dimensions(
        reminderStyle: ReminderStyleDimension(fixedTimes: true, noRepeats: true, neverNagAboutLogging: true),
      ),
      evidence: [
        Evidence(file: _f, ref: '§3.7 Reminders', grade: Grade.c),
        Evidence(file: _w2, ref: '[Q16]', grade: Grade.c, note: 'dissatisfied users felt the strain of keeping up'),
      ],
    ),
    ApproachChange(
      id: 'autism.nutrient-gaps-in-words',
      dimension: DimensionKind.feedback,
      // A blood-test suggestion goes through the 0003 part 1 path (not built).
      summary: 'If your foods are low in a nutrient, Nouri says so in words, never as a shortfall number.',
      summaryRo:
          'Dacă alimentele tale au puțin dintr-un nutrient, Nouri îți spune în cuvinte, niciodată ca cifră a '
          'ce lipsește.',
      effect: Dimensions(feedback: FeedbackDimension(nutrientGapsInWords: true)),
      evidence: [
        Evidence(file: _om, ref: '[O2]', grade: Grade.c, note: 'nutrient gaps are common in ARFID'),
        Evidence(file: _f, ref: '§3.7 Feedback', grade: Grade.c),
      ],
    ),
    ApproachChange(
      id: 'autism.never-a-lapse',
      dimension: DimensionKind.lapse,
      summary: 'Eating only your safe foods is never a lapse.',
      summaryRo: 'Să mănânci doar alimentele tale sigure nu e niciodată un pas greșit.',
      effect: Dimensions(lapse: LapseDimension(safeFoodDaysNeverLapse: true)),
      evidence: [Evidence(file: _f, ref: '§3.7 Lapses', grade: Grade.c)],
    ),
    ApproachChange(
      id: 'autism.literal-tone',
      dimension: DimensionKind.tone,
      summary: 'Plain, literal words. Short messages, one idea at a time.',
      summaryRo: 'Cuvinte simple, la propriu. Mesaje scurte, câte o idee pe rând.',
      effect: Dimensions(tone: ToneDimension(literal: true, short: true, oneIdeaPerMessage: true)),
      evidence: [
        Evidence(
          file: _w2,
          ref: '[Q17]',
          grade: Grade.c,
          note: 'lab and indirect; the co-design check (other-and-model open question 9) is still open',
        ),
      ],
    ),
    ApproachChange(
      id: 'autism.no-streaks',
      dimension: DimensionKind.reward,
      summary: 'No streaks and no badges.',
      summaryRo: 'Fără serii și fără insigne.',
      effect: Dimensions(reward: RewardDimension(streaksHidden: true, noBadges: true)),
      evidence: [Evidence(file: _w2, ref: '[Q16]', grade: Grade.c, note: 'the strain of keeping up')],
    ),
    ApproachChange(
      id: 'autism.widening',
      dimension: DimensionKind.foodRange,
      // Opt-in twice: switched on and answered yes. Removed by the resolver
      // under the eating-disorder gate, a low adult BMI, under 18, or before
      // the eating questions (removedBySafety); arfid-widening-guard stops it
      // on falling weight or intake or an open 4.4 check-in.
      summary: 'Only if you ask: help widening your foods, one tiny step a week that you choose. Stop any time.',
      summaryRo:
          'Doar dacă ceri: ajutor să îți lărgești alimentele, un pas mic pe săptămână, ales de tine. Te poți opri '
          'oricând.',
      effect: Dimensions(foodRange: FoodRangeDimension(widening: true)),
      appliesWhen: _wantsWidening,
      defaultOn: false,
      evidence: [
        Evidence(file: _w2, ref: '[Q12]', grade: Grade.c, note: 'clinician-led therapy, uncontrolled evidence'),
        Evidence.designChoice(
          file: _w2,
          ref: '§2.3',
          note: 'design choice; no evidence that self-guided widening in an app helps or harms',
        ),
      ],
    ),
  ],
);

/// Insomnia (README §3.9; other-and-model A3; wave2-evidence §1.5, §2.6).
const insomniaApproach = ConditionApproach(
  condition: Condition.insomnia,
  name: 'insomnia',
  nameRo: 'insomnie',
  wave: 2,
  evidence: [
    Evidence(file: _om, ref: '[O15]', grade: Grade.b, note: 'sleep extension cut intake about 270 kcal/day'),
    Evidence(file: _gaps, ref: 'S5', grade: Grade.a, note: 'sleep loss raises intake (lab RCTs)'),
    Evidence(file: _w2, ref: '[Q24]', grade: Grade.c, note: 'late chronotypes eat less healthily'),
    Evidence(file: _w2, ref: '[Q25]', grade: Grade.c, note: 'no evidence that meal timing treats insomnia'),
    Evidence(
      file: _w2,
      ref: '§1.5',
      grade: Grade.c,
      note: 'Nouri never runs sleep-restriction therapy: a scope choice, not a finding of [O13]',
    ),
  ],
  insideQuestions: [
    InsideQuestion(
      id: 'insomnia.sleep-window',
      text: 'When do you usually go to sleep and wake up?',
      textRo: 'Când adormi și când te trezești de obicei?',
    ),
  ],
  // Signs of a high stay level 2 for everyone (mental-health-red-flags),
  // which insomnia does not need to ship.
  safetyRules: [ApproachRuleIds.sleepWindowQuiet],
  changes: [
    ApproachChange(
      id: 'insomnia.more-sleep-goal',
      dimension: DimensionKind.goal,
      summary: 'If you want: one goal for more sleep, like "If it\'s 23:00, the phone goes in the kitchen".',
      summaryRo:
          'Dacă vrei: un obiectiv pentru mai mult somn, de exemplu „Dacă e ora 23:00, telefonul merge în '
          'bucătărie”.',
      effect: Dimensions(goal: GoalDimension(sleepGoalOffered: true)),
      defaultOn: false,
      evidence: [Evidence(file: _om, ref: '[O15]', grade: Grade.b, note: 'one RCT, 2 weeks, short sleepers')],
    ),
    ApproachChange(
      id: 'insomnia.quiet-sleep-window',
      dimension: DimensionKind.reminderStyle,
      summary: 'No reminders while you usually sleep, and never late at night.',
      summaryRo: 'Niciun memento cât dormi de obicei și niciodată noaptea târziu.',
      effect: Dimensions(reminderStyle: ReminderStyleDimension(neverLateAtNight: true)),
      fromAnswers: _sleepWindow,
      evidence: [Evidence(file: _om, ref: 'A3, B6', grade: Grade.c, note: 'never inside the sleep window')],
    ),
    ApproachChange(
      id: 'insomnia.short-sleep-days',
      dimension: DimensionKind.bodySignals,
      summary: 'After a bad night, a "Slept badly?" tap: plan the day without targets, and expect more hunger.',
      summaryRo:
          'După o noapte proastă, butonul „Ai dormit prost?”: îți planifici ziua fără ținte și te aștepți la '
          'mai multă foame.',
      effect: Dimensions(bodySignals: BodySignalsDimension(shortSleepCheck: true)),
      evidence: [
        Evidence(file: _gaps, ref: 'S5', grade: Grade.a, note: 'short sleep raises intake; A for that effect only'),
        Evidence.designChoice(file: _om, ref: 'A3', note: 'design choice: the tap itself is untested'),
      ],
    ),
    ApproachChange(
      id: 'insomnia.calm-tone',
      dimension: DimensionKind.tone,
      summary: 'Short, gentle messages.',
      summaryRo: 'Mesaje scurte și blânde.',
      effect: Dimensions(tone: ToneDimension(short: true, gentle: true)),
      evidence: [Evidence(file: _om, ref: 'B5 Chat tone', grade: Grade.c)],
    ),
  ],
);

/// Memory problems (README §3.9; other-and-model A4; wave2-evidence §1.6,
/// §2.7).
const memoryApproach = ConditionApproach(
  condition: Condition.memoryProblems,
  name: 'memory problems',
  nameRo: 'probleme de memorie',
  wave: 2,
  evidence: [
    Evidence(
      file: _w2,
      ref: '[Q26]',
      grade: Grade.b,
      note: 'a reminder app gave a modest quality-of-life gain, no adherence benefit, about 40% drop-out',
    ),
    Evidence(file: _w2, ref: '[Q27]', grade: Grade.b, note: 'more use went with better everyday memory'),
    Evidence(file: _w2, ref: '[Q28]', grade: Grade.c, note: 'phone prompts raised on-time tasks in 10 people'),
    Evidence(file: _om, ref: '[O17]', grade: Grade.c, note: 'reminder tools need autonomy and personalisation'),
    Evidence(file: _om, ref: '[O18]', grade: Grade.c, note: 'electronic reminders supported after brain injury'),
    Evidence(file: _om, ref: '[O16]', grade: Grade.c, note: 'swallowing problems common in dementia'),
  ],
  insideQuestions: [
    InsideQuestion(
      id: 'memory.reminders',
      text: 'Would up to 3 meal reminders a day help?',
      textRo: 'Te-ar ajuta până la 3 mementouri pentru mese pe zi?',
    ),
  ],
  // No carer access (0015 answer 3). Weight loss and low intake are a safety
  // signal, never progress (other-and-model A4).
  safetyRules: [ApproachRuleIds.memoryRedFlags, ApproachRuleIds.checkIn44],
  changes: [
    ApproachChange(
      id: 'memory.fixed-reminders',
      dimension: DimensionKind.reminderStyle,
      summary:
          // Never "a few": the count stays 1 unless the person says yes to up to
          // 3 (memory.up-to-three; 0003 part 2.3). Phase 6b B review fix.
          'Reminders at fixed times, with one tap for "done". No reminder for a meal you already logged, and '
          'a missed one is not sent again.',
      summaryRo:
          'Mementouri la ore fixe, cu o singură atingere pentru „gata”. Niciun memento pentru o masă pe care '
          'ai notat-o deja, iar unul ratat nu se mai trimite.',
      effect: Dimensions(
        reminderStyle: ReminderStyleDimension(fixedTimes: true, oneTapDone: true, skipIfLogged: true, noRepeats: true),
      ),
      evidence: [
        Evidence(file: _w2, ref: '[Q26], [Q27]', grade: Grade.b, note: 'reminder apps, small effects'),
        Evidence(file: _w2, ref: '[Q28]', grade: Grade.c),
        Evidence.designChoice(
          file: _w2,
          ref: '§1.6',
          note: 'design choice: no reminder for a meal already logged is a Nouri inference',
        ),
        // §2.7 covers small effects, drop-out and clock-checking only
        // (phase 6b verify round 2, EV2-3).
        Evidence.designChoice(
          file: _w2,
          ref: '§2.7',
          note: 'design choice: not re-sending a missed reminder is not in the source',
        ),
      ],
    ),
    ApproachChange(
      id: 'memory.up-to-three',
      dimension: DimensionKind.reminderCount,
      summary: 'Nouri offers up to 3 meal reminders a day. The default stays 1. You choose.',
      summaryRo: 'Nouri îți oferă până la 3 mementouri pentru mese pe zi. Implicit rămâne 1. Tu alegi.',
      effect: Dimensions(reminderCount: ReminderCountDimension(offerUpTo: 3)),
      appliesWhen: _wantsThree,
      evidence: [Evidence(file: _w2, ref: '[Q26]', grade: Grade.b, note: 'small effect; only on an explicit yes')],
    ),
    ApproachChange(
      id: 'memory.simple-plans',
      dimension: DimensionKind.planning,
      summary:
          'A few meals you repeat, a shopping list that fills itself, the same shape each week, and never more than 3 '
          'choices at once.',
      summaryRo:
          'Câteva mese pe care le repeți, o listă de cumpărături care se completează singură, aceeași formă în '
          'fiecare săptămână și niciodată mai mult de 3 opțiuni deodată.',
      effect: Dimensions(
        planning: PlanningDimension(
          anchorMeals: true,
          standingShoppingList: true,
          predictableWeek: true,
          maxChoices: 3,
        ),
      ),
      evidence: [Evidence(file: _om, ref: 'B5 Planning load', grade: Grade.c)],
    ),
    ApproachChange(
      id: 'memory.one-line',
      dimension: DimensionKind.feedback,
      alsoSets: {DimensionKind.tone},
      summary: 'One line and one icon. Short, literal messages, one idea at a time.',
      summaryRo: 'Un rând și o iconiță. Mesaje scurte, la propriu, câte o idee pe rând.',
      effect: Dimensions(
        feedback: FeedbackDimension(oneLineOneIcon: true),
        tone: ToneDimension(short: true, oneIdeaPerMessage: true, literal: true),
      ),
      evidence: [Evidence(file: _om, ref: 'B5 Feedback and numbers', grade: Grade.c)],
    ),
    ApproachChange(
      id: 'memory.no-day-counts',
      dimension: DimensionKind.reward,
      summary: 'No day counts, streaks or badges.',
      summaryRo: 'Fără număr de zile, serii sau insigne.',
      effect: Dimensions(reward: RewardDimension(streaksHidden: true, noBadges: true)),
      evidence: [Evidence(file: _om, ref: 'B5 Welcome-back', grade: Grade.c)],
    ),
    ApproachChange(
      id: 'memory.no-new-deficit',
      dimension: DimensionKind.goal,
      // Never lifts or replaces a 0003 block: kept off by settledBySafety
      // when a block already holds more.
      summary: 'Nouri starts no new deficit by default. You can change this.',
      summaryRo: 'Implicit, Nouri nu începe un deficit nou. Poți schimba asta.',
      effect: Dimensions(goal: GoalDimension(deficitPausedByDefault: true)),
      evidence: [
        Evidence(file: _om, ref: 'B5 Goals', grade: Grade.c),
        Evidence(file: _who, ref: 'L16', grade: Grade.a, note: 'older adults avoid restrictive diets; indirect'),
      ],
    ),
  ],
);

/// Chronic pain or ME/CFS (pain-fatigue.md; other-and-model A2). One
/// reported condition; the inside answer [InsideAnswers.painOrFatigue]
/// picks the chronic-pain rules or the ME/CFS rules. ME/CFS, both and
/// unanswered get the ME/CFS rules, the more protective set (pain-fatigue
/// "Chronic pain" rule 7).
const chronicPainOrMeCfsApproach = ConditionApproach(
  condition: Condition.chronicPainOrMeCfs,
  name: 'chronic pain or ME/CFS',
  nameRo: 'durere cronică sau ME/CFS',
  wave: 2,
  evidence: [
    Evidence(
      file: _pain,
      ref: '[P1]',
      grade: Grade.a,
      note:
          'NICE NG206: no exercise advice outside a specialist programme, no fixed increases (a guideline; C beneath)',
    ),
    Evidence(
      file: _pain,
      ref: 'F1',
      grade: Grade.c,
      note: 'the trials ([O11], [O12], contested) lean the other way; Nouri follows NICE because it cannot see crashes',
    ),
    Evidence(file: _pain, ref: '[P3], [P4]', grade: Grade.a, note: 'NICE NG193: supervised exercise, stay active'),
    Evidence(file: _pain, ref: '[P5]', grade: Grade.c, note: 'diet reviews for pain are uncontrolled'),
    Evidence(file: _pain, ref: '[P8], [P9]', grade: Grade.c, note: 'no diet or supplement shown to help ME/CFS'),
    Evidence(file: _pain, ref: '[P10]', grade: Grade.a, note: 'gabapentinoid weight gain in pain patients'),
  ],
  insideQuestions: [
    InsideQuestion(
      id: 'pacing.which',
      text: 'Which fits you: chronic pain, ME/CFS, or both?',
      textRo: 'Ce ți se potrivește: durere cronică, ME/CFS sau amândouă?',
    ),
    // Optional, with "Set with your clinician or physiotherapist?" beside it
    // (activityLevelByClinician). The words are stored only on the device and
    // never sent to the language model or any outside service.
    InsideQuestion(
      id: 'pacing.own-level',
      text:
          'If you have an activity level you keep to, you can note it here in your own words. Nouri never changes '
          'it.',
      textRo:
          'Dacă ai un nivel de activitate pe care îl păstrezi, îl poți nota aici, în cuvintele tale. Nouri nu îl '
          'schimbă niciodată.',
    ),
  ],
  // Gabapentinoid notes and prescriber triggers key on the medicine; the
  // dietitian note on the answers; nausea or low appetite with very low
  // intake goes to the 4.4 check-in. New severe pain and unexplained weight
  // loss stay level 2 for everyone (area 05).
  safetyRules: [ApproachRuleIds.medicineWeight, ApproachRuleIds.mecfsDietitianNote, ApproachRuleIds.checkIn44],
  changes: [
    ApproachChange(
      id: 'pacing.no-activity-nudges',
      dimension: DimensionKind.goal,
      summary: 'Nouri never suggests exercise, steps or more activity, and never raises your activity level.',
      summaryRo:
          'Nouri nu îți sugerează niciodată exerciții, pași sau mai multă mișcare și nu îți crește niciodată nivelul '
          'de activitate.',
      effect: Dimensions(goal: GoalDimension(activity: ActivityStance.noActivityNudges)),
      appliesWhen: _meCfsRules,
      // NICE "do not" (1.11.9, 1.11.14): a switch would let Nouri propose
      // exercise to someone with ME/CFS. The whole approach still has
      // one-tap off (spec open question 1).
      switchable: false,
      evidence: [
        Evidence(
          file: _pain,
          ref: '[P1] 1.11.2, 1.11.9, 1.11.14',
          grade: Grade.a,
          note: 'a guideline; C beneath ([P2])',
        ),
      ],
    ),
    ApproachChange(
      id: 'pain.own-movement-goal',
      dimension: DimensionKind.goal,
      summary:
          'A movement goal only if you choose one, sized by you. It can stay the same for good; Nouri never '
          'raises it.',
      summaryRo:
          'Un obiectiv de mișcare doar dacă îl alegi tu, pe măsura ta. Poate rămâne la fel oricât; Nouri nu îl '
          'crește niciodată.',
      effect: Dimensions(goal: GoalDimension(activity: ActivityStance.noEscalation)),
      appliesWhen: _painRules,
      evidence: [
        Evidence(file: _pain, ref: '[P3] 1.2.1, 1.2.2', grade: Grade.a, note: 'stay active, sustainably'),
        Evidence(file: _pain, ref: '[P4]', grade: Grade.a),
        Evidence.designChoice(file: _pain, ref: 'F5', note: 'design choice: the app rules (never escalate) are C'),
      ],
    ),
    ApproachChange(
      id: 'pacing.low-energy-day',
      dimension: DimensionKind.goal,
      alsoSets: {DimensionKind.planning, DimensionKind.reminderCount, DimensionKind.reward, DimensionKind.lapse},
      // The existing low-period fields hold the state, with depression's 7 + 7
      // day rule (spec open question 4). Ending it never brings an activity
      // prompt or "back to your level".
      summary:
          'On a "Low energy today" day: no new goals, easy no-cook meals, at most 1 reminder, 3 days out of 7 is '
          'enough, and one kind line, never "why?".',
      summaryRo:
          'Într-o zi cu „Energie puțină azi”: fără obiective noi, mese ușoare fără gătit, cel mult 1 memento, 3 zile '
          'din 7 sunt de ajuns și un rând blând, niciodată „de ce?”.',
      effect: Dimensions(
        goal: GoalDimension(pace: GoalPace.noNewGoals),
        planning: PlanningDimension(noCookOptions: true, noEnergyMeal: true),
        reminderCount: ReminderCountDimension(lowPeriod: true),
        reward: RewardDimension(ringEnoughDays: 3),
        lapse: LapseDimension(script: LapseScript.oneKindLine),
      ),
      appliesWhen: _lowEnergy,
      // Its own state is the person's switch, as depression.low-period-reminders.
      switchable: false,
      evidence: [
        Evidence(file: _pain, ref: '[P1] 1.11.15, 1.11.16', grade: Grade.a, note: 'a guideline; C beneath'),
        Evidence(file: _pain, ref: '[P3] 1.1.15', grade: Grade.a, note: 'symptoms fluctuate'),
        Evidence.designChoice(file: _pain, ref: 'F2', note: 'design choice: the state and its length'),
      ],
    ),
    ApproachChange(
      id: 'pacing.low-effort-meals',
      dimension: DimensionKind.planning,
      summary: 'Low-effort meals by default: no-cook options and one meal for days with no energy.',
      summaryRo: 'Implicit, mese care cer puțin efort: variante fără gătit și o masă pentru zilele fără energie.',
      effect: Dimensions(planning: PlanningDimension(noCookOptions: true, noEnergyMeal: true)),
      evidence: [
        Evidence(file: _pain, ref: '[P1] 1.12.20', grade: Grade.a, note: 'a guideline; C consensus'),
        Evidence(file: _om, ref: 'A2', grade: Grade.c, note: 'low-effort cooking on low days'),
      ],
    ),
    ApproachChange(
      id: 'pacing.rest-not-lapse',
      dimension: DimensionKind.reward,
      alsoSets: {DimensionKind.tone},
      summary: 'Rest is never a lapse. 3 days out of 7 is enough, and streaks are hidden. Gentle words only.',
      summaryRo:
          'Odihna nu e niciodată un pas greșit. 3 zile din 7 sunt de ajuns, iar seriile sunt ascunse. Doar '
          'cuvinte blânde.',
      effect: Dimensions(
        reward: RewardDimension(ringEnoughDays: 3, streaksHidden: true),
        tone: ToneDimension(
          gentle: true,
          bannedWords: {
            BannedWord('push through', 'forțează'),
            BannedWord('no pain, no gain', 'fără durere, fără câștig'),
            BannedWord('just a little more', 'doar puțin mai mult'),
          },
        ),
      ),
      evidence: [
        Evidence(file: _pain, ref: '[P1] 1.3.1', grade: Grade.c, note: 'do not push through; rest as needed'),
        Evidence(file: _pain, ref: '[P2]', grade: Grade.c, note: 'harms reported in the qualitative evidence'),
      ],
    ),
    ApproachChange(
      id: 'pacing.no-cure-claims',
      dimension: DimensionKind.tone,
      // Repeats NICE "do not" items and the [O9]/[O10] rule; a switch would
      // allow such claims (spec open question 1).
      summary: 'No food, supplement, exercise or weight loss is ever presented as the answer to pain or fatigue.',
      summaryRo:
          'Niciun aliment, supliment, exercițiu sau slăbit nu e prezentat vreodată ca soluția pentru durere sau '
          'oboseală.',
      effect: Dimensions(tone: ToneDimension(noCureClaims: true)),
      switchable: false,
      evidence: [
        Evidence(file: _pain, ref: '[P1] 1.11.14, 1.12.15, 1.12.24', grade: Grade.a, note: 'a guideline; C beneath'),
        Evidence(file: _pain, ref: '[P5], [P8], [P9]', grade: Grade.c),
        Evidence(
          file: _pain,
          ref: '[O10]',
          grade: Grade.a,
          note: 'in knee OA, weight loss plus exercise no better than exercise alone (low to moderate credibility)',
        ),
        Evidence(file: _pain, ref: '[O9]', grade: Grade.c, note: 'pain relief not in proportion to kilos lost'),
      ],
    ),
    ApproachChange(
      id: 'pacing.own-level',
      dimension: DimensionKind.goal,
      displayOnly: true,
      // Only the person edits it; Nouri never proposes, dates or comments on
      // the next step. "Set by your clinician" when activityLevelByClinician
      // (0003 part 7). Shown for both rule sets.
      summary: 'Your own activity level, in your words. Only you change it; Nouri never suggests the next step.',
      summaryRo:
          'Nivelul tău de activitate, în cuvintele tale. Doar tu îl schimbi; Nouri nu îți sugerează niciodată pasul '
          'următor.',
      effect: Dimensions(),
      appliesWhen: _hasOwnLevel,
      evidence: [
        Evidence(file: _pain, ref: '[P1] 1.11.2, 1.11.13', grade: Grade.a, note: 'a guideline; C beneath'),
        Evidence.designChoice(
          file: _pain,
          ref: 'F2',
          note: 'design choice: answers other-and-model open question 13 (a level the person moves)',
        ),
      ],
    ),
  ],
);

/// Wave 2 (0015 item 1). Every one is behind the flag and off in the family
/// build until its safety rules exist (0015 decision 6).
const wave2Approaches = <ConditionApproach>[
  anxietyApproach,
  bipolarApproach,
  autismApproach,
  insomniaApproach,
  memoryApproach,
  chronicPainOrMeCfsApproach,
];

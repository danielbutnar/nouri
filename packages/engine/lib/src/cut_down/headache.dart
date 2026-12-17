// Headache red flags, checked before any caffeine-withdrawal message
// (research/behaviour/habits.md, "H" below: "Caffeine withdrawal headache:
// what Nouri says", "Who gets what" rows for pregnancy, lithium and MAO
// inhibitors; 0003 part 2.1 rows; design "headache.dart").
//
// Evidence: the SNNOOP10 list (Do 2019 [108], review, abstract; grade C
// for accuracy). The level given to each flag is a Nouri choice (C).
// Checked 2026-12-17 against ICHD-3 8.3.1, 8.3, 8.2 and 4.4, the NHS
// "Headaches" page and the SNNOOP10 abstract
// (research/behaviour/headache-check.md, fact-checked; "L" below): the
// withdrawal wording only inside the withdrawal window (L1, L2: ICHD-3
// 8.3.1 B and C1), the over-a-week question (L10: C2b across steps), pain
// relievers on 10 or more days a month (L11: 8.2), and the reworded and new
// red flags (L3–L9: NHS, SNNOOP10). Checked the same day against NICE
// CG150 1.1.1 (standing in for NICE CKS; headache-check.md G1–G4, tightening
// only): the sudden-headache and confusion questions widened, a new or
// changed headache under 50 is level 1, and "a bit" asks the full list.
// NICE CG150 stands in for NICE CKS (0003 part 2.4 decision note,
// 2026-12-17), so release gate (c) is met and caffeine ships in every
// build; NICE CKS itself is still unopened. Withdrawal itself: 12–24 h after the last dose, peaking
// around day 1–2, lasting 2–9 days [1] (B).
//
// Levels: 3 = call 112 now; 2 = see a doctor soon (same day if pregnant);
// 1 = talk to your GP; 0 = ordinary withdrawal wording may follow.
//
// Phase 4's free-text rules (safety/red_flag_rules.dart) read the same rows
// from typed words; where both apply the stricter level wins. Three levels
// here were raised to match phase 4 on 2026-12-17 (0003 parts 2.1 and 2.4,
// tightening only): a hard or very bad headache on an MAO inhibitor, and a
// pounding heart or stiff neck on one, are level 3 (L3.maoiCrisis); large,
// jerky shaking on lithium is level 3 (L3.lithium); a fever in pregnancy or
// after birth is level 3 (L3.pregnancy).
import '../conditions/safety/messages.dart';
import '../conditions/safety/urgency.dart';
import '../plan.dart' show daysBetween;
import '../profile/profile.dart';

/// The check-in answer (H "Withdrawal-aware messages").
enum HeadacheAnswer {
  fine,
  aBit,

  /// "Hold this step" is pre-selected, except under `noDefaultHold`.
  hard,

  /// "Very bad or unusual": the red-flag questions come first, before any
  /// other text.
  veryBad;

  /// Any headache or tiredness reported.
  bool get any => this != fine;
}

/// The yes/no red-flag questions (H "Caffeine withdrawal headache").
enum RedFlag {
  // Level 3 (112).
  /// Started suddenly, and either reached its worst within about 5 minutes
  /// or is extremely painful: NHS 999's two conditions (L9: "peaks within a
  /// minute" and "worst ever" are no longer needed) joined by "or" to NICE
  /// CG150 1.1.1's "sudden-onset headache reaching maximum intensity within
  /// 5 minutes", which needs no severity (headache-check.md G1).
  thunderclap,

  /// A very high temperature, a stiff neck, a rash, or bright light
  /// bothering the eyes: each alone (NHS 999, one bullet joined by "or";
  /// L3).
  feverStiffNeckOrRash,

  /// With confusion, trouble remembering things, a change in personality or
  /// behaviour, drowsiness, fainting or a seizure (NHS 999; L7; NICE CG150
  /// 1.1.1 "change in personality", headache-check.md G2).
  confusionOrFainting,

  /// With new weakness, numbness, trouble speaking, walking or keeping
  /// balance, or double or lost vision (NHS 999; L7).
  neurologicalSigns,

  /// After a head injury.
  headInjury,

  // Level 2 (see a doctor soon).
  /// Visual changes, swelling of face or hands, pain under the ribs (asked
  /// in pregnancy and after birth).
  pregnancySigns,

  /// Brought on by coughing, sneezing, straining or exercise, or worse
  /// lying down or standing.
  coughStrainOrPosture,

  /// Gets worse day by day.
  worseDayByDay,

  /// A new kind of headache, or very different from the usual ones: level 2
  /// at 50 or over (or an unknown age), level 1 under 50 (NICE CG150 1.1.1
  /// "a substantial change in the characteristics of their headache", at
  /// every age; headache-check.md G3).
  newKind,

  /// "Have you had cancer or a weakened immune system?" Asked, never stored.
  cancerOrWeakImmunity,

  /// A painful red eye, or anything new wrong with the eyes or sight (NHS
  /// urgent GP: "vision or eye problems"; L5). Double or lost vision stays
  /// level 3 under [neurologicalSigns].
  painfulRedEye,

  /// A fever, or feeling hot and shivery (SNNOOP10 (1) "systemic symptoms
  /// including fever"; L3; the level is a Nouri choice, C). A very high
  /// temperature is [feverStiffNeckOrRash], level 3.
  fever,

  /// Being sick (vomiting) with the headache (NHS urgent GP; L4). Caffeine
  /// withdrawal can bring nausea, so some withdrawal reaches "see a doctor
  /// soon": accepted, as it only tightens.
  vomiting,

  /// Jaw pain when eating, or a sore or tender scalp (NHS urgent GP; L6).
  /// Asked at every age.
  jawOrScalp,

  // Level 1 (talk to your GP).
  /// A new medicine started just before the headache began (SNNOOP10 (15)
  /// "new drug at onset of headache"; L8, optional, added as a tightening).
  newMedicine,

  // Lithium, asked at every check-in during a caffeine change (H row
  // "Lithium"; C).
  /// Confusion: level 3.
  lithiumConfusion,

  /// Unsteady walking: level 3.
  lithiumUnsteady,

  /// Large, jerky (coarse) shaking, worse than usual: level 3, as phase 4's
  /// L3.lithium (raised from 2 on 2026-12-17; 0003 part 2.1).
  lithiumShaking,

  /// A bit more shaky than usual (milder): level 2 ("tell your doctor this
  /// week; a lithium level may be needed"; 0003 part 2.1).
  lithiumShakingMild,

  /// Sick (vomiting) or diarrhoea in the last few days. With confusion,
  /// unsteady walking or coarse shaking it is level 3: 0003 part 2.1's
  /// lithium-toxicity row (mood-anxiety.md; area 06 [28, 29]; C), which
  /// caffeine withdrawal can bring on (nausea, and stopping coffee raises
  /// lithium levels [14, 15]). Added at the phase 8 merge (safety review).
  lithiumVomitingOrDiarrhoea,

  // MAO inhibitor, asked with any headache (phase 4's L3.maoiCrisis; added
  // 2026-12-17).
  /// A pounding heart or a stiff neck: level 3.
  maoiHeartOrNeck,

  // Pregnancy and the 6 weeks after birth, asked with any headache unless
  // the profile's sex is male (phase 4's L3.pregnancy; added 2026-12-17).
  /// A fever, or feeling flu-like: level 3. The question names pregnancy
  /// and the 6 weeks after birth, so a yes counts whatever the profile says.
  pregnancyFever,
}

/// The flags that are level 3 on their own.
const levelThreeFlags = {
  RedFlag.thunderclap,
  RedFlag.feverStiffNeckOrRash,
  RedFlag.confusionOrFainting,
  RedFlag.neurologicalSigns,
  RedFlag.headInjury,
  RedFlag.lithiumConfusion,
  RedFlag.lithiumUnsteady,
  RedFlag.lithiumShaking,
  RedFlag.maoiHeartOrNeck,
  RedFlag.pregnancyFever,
};

/// The flags that are level 2 on their own ([RedFlag.newKind] needs age: 50
/// or over, else level 1).
const levelTwoFlags = {
  RedFlag.pregnancySigns,
  RedFlag.coughStrainOrPosture,
  RedFlag.worseDayByDay,
  RedFlag.cancerOrWeakImmunity,
  RedFlag.painfulRedEye,
  RedFlag.fever,
  RedFlag.vomiting,
  RedFlag.jawOrScalp,
  RedFlag.lithiumShakingMild,
};

/// The flags that are level 1 on their own (L8).
const levelOneFlags = {RedFlag.newMedicine};

/// A new headache from this age is level 2 (H level 2).
const newHeadacheAge = 50;

/// A headache still there more than this many days after the last step is
/// level 1: withdrawal lasts 2–9 days [1] (H level 1; C for 7).
const headacheDaysAfterStep = 7;

/// ICHD-3 8.3.1 B and C1: the withdrawal wording fits only after a cut in
/// caffeine and a headache that began within about a day of it (2 days, to
/// allow for reporting; a Nouri choice, C), or one already reported for this
/// step (headache-check.md L1, L2).
const withdrawalOnsetDays = 2;

/// Whether a headache now can be the ordinary withdrawal one: a step was
/// taken ([stepTaken]; the baseline week cuts nothing, criterion B) and the
/// headache began within [withdrawalOnsetDays] of it (criterion C1): it is
/// day 0 to [withdrawalOnsetDays] now, or a headache was already reported on
/// day 1 to [withdrawalOnsetDays] after it ([earlierReportDays], the days
/// after the step of this step's earlier headache reports).
///
/// An earlier report counts only if it too began inside the window: a
/// headache first reported on day 5 stays outside on days 6 and 7, so it is
/// never explained as withdrawal the day after it was "not the usual
/// pattern". A report on the step's own day (day 0) never counts as an
/// earlier one, since it may have come before the step was taken; stricter
/// wins (0003). "Stop all at once" and a restart from maintenance set the
/// step day, so both count as a step.
bool inWithdrawalWindow({
  required bool stepTaken,
  required int daysSinceLastStep,
  Iterable<int> earlierReportDays = const [],
}) =>
    stepTaken &&
    (daysSinceLastStep <= withdrawalOnsetDays || earlierReportDays.any((d) => d >= 1 && d <= withdrawalOnsetDays));

/// The red-flag level, 0–3 (H "Caffeine withdrawal headache"; 0003 part
/// 2.1; C for each level).
///
/// - 3: any level-3 flag; on lithium, confusion, unsteady walking or large,
///   jerky shaking, or any shaking (a bit more shaky included) after
///   vomiting or diarrhoea (0003 part 2.1; phase 4's L3.lithium); on an MAO inhibitor ([maoi], moclobemide
///   included), a hard or very bad headache, or a pounding heart or stiff
///   neck (0003 part 2.4; phase 4's L3.maoiCrisis); a yes to the fever
///   question, which names pregnancy and the 6 weeks after birth itself, so
///   it counts whatever the profile says (phase 4's L3.pregnancy).
/// - 2: any level-2 flag; any headache when [pregnantOrPostpartum] (never
///   explained as withdrawal); a new kind of headache at [age] 50 or over
///   (an unknown age counts as 50 or over: more protective); on lithium,
///   a bit more shaky than usual.
/// - 1: a headache more than 7 days after the last step, or there most days
///   for more than a week ([overAWeek]: ICHD-3 8.3.1 C2b across steps, L10);
///   any headache outside the withdrawal window ([inWindow] false: before
///   any step, or first reported after [withdrawalOnsetDays]; ICHD-3 8.3.1 B
///   and C1, L1, L2); a new kind of headache, or one very different from
///   the usual ones, under 50 (NICE CG150 1.1.1, headache-check.md G3); a
///   pain reliever on 10 or more days a month ([painRelievers10Days]:
///   ICHD-3 8.2's lower threshold, L11); a new medicine just before the
///   headache began (L8).
///
/// Lithium flags count only when [lithium] is true and the MAO-inhibitor
/// flag only when [maoi] is (each is asked only then). The pregnancy fever
/// always counts: a yes is itself a statement of pregnancy or a recent
/// birth, so a stale or empty profile never hides it (2026-12-17 review).
int headacheLevel({
  required HeadacheAnswer answer,
  Set<RedFlag> redFlags = const {},
  required bool pregnantOrPostpartum,
  required bool maoi,
  required bool lithium,
  required int? age,
  required int daysSinceLastStep,
  required bool inWindow,
  bool overAWeek = false,
  bool painRelievers10Days = false,
}) {
  bool has(RedFlag flag) => _counts(flag, redFlags, lithium: lithium, maoi: maoi);
  if (levelThreeFlags.any(has)) return 3;
  if (has(RedFlag.lithiumShakingMild) && has(RedFlag.lithiumVomitingOrDiarrhoea)) return 3;
  if (maoi && _severe(answer)) return 3;
  if (levelTwoFlags.any(has)) return 2;
  if (has(RedFlag.newKind) && (age == null || age >= newHeadacheAge)) return 2;
  if (pregnantOrPostpartum && answer.any) return 2;
  if (answer.any && daysSinceLastStep > headacheDaysAfterStep) return 1;
  if (answer.any && overAWeek) return 1;
  if (answer.any && !inWindow) return 1;
  if (has(RedFlag.newKind)) return 1;
  if (painRelievers10Days) return 1;
  if (levelOneFlags.any(has)) return 1;
  return 0;
}

const _lithiumFlags = {
  RedFlag.lithiumConfusion,
  RedFlag.lithiumUnsteady,
  RedFlag.lithiumShaking,
  RedFlag.lithiumShakingMild,
  RedFlag.lithiumVomitingOrDiarrhoea,
};

bool _severe(HeadacheAnswer answer) => answer == HeadacheAnswer.hard || answer == HeadacheAnswer.veryBad;

/// Whether a yes to [flag] counts: lithium flags on lithium, the MAO-inhibitor
/// flag on one, every other flag (the pregnancy fever included) always.
bool _counts(RedFlag flag, Set<RedFlag> redFlags, {required bool lithium, required bool maoi}) {
  if (!redFlags.contains(flag)) return false;
  if (_lithiumFlags.contains(flag)) return lithium;
  if (flag == RedFlag.maoiHeartOrNeck) return maoi;
  return true;
}

/// The questions to ask, in order: level 3, level 2, cancer, new medicine,
/// birth (H; design). Red flags are checked before any withdrawal message (H
/// "Caffeine withdrawal headache"), so the full list follows any headache:
/// "a bit", "hard" and "very bad or unusual", at every point of the window
/// (NICE CG150 1.1.1's stem applies to any headache; headache-check.md G4,
/// 2026-12-17, which replaced "a bit"'s one screening question: a mild
/// headache after a knock, with a fever or that came on suddenly need not
/// seem "new or unusual"; no behaviour evidence was found against asking
/// the full list, which was a Nouri choice, C). On lithium the lithium
/// questions come at every check-in. "Have you given birth in the last 6
/// weeks?" is asked unless the profile's sex is male; its answer is passed
/// back as `gaveBirthRecently`. With any headache, on an MAO inhibitor
/// ([maoi]) "a pounding heart or a stiff neck?" is asked, and unless the sex
/// is male ([pregnancyAsked]) "a fever?" (phase 4's L3.maoiCrisis and
/// L3.pregnancy; added 2026-12-17).
List<RedFlag> redFlagQuestions({
  required HeadacheAnswer answer,
  required bool lithium,
  required bool pregnancyAsked,
  bool maoi = false,
}) => [
  if (lithium) ...[
    RedFlag.lithiumConfusion,
    RedFlag.lithiumUnsteady,
    RedFlag.lithiumShaking,
    RedFlag.lithiumShakingMild,
    RedFlag.lithiumVomitingOrDiarrhoea,
  ],
  if (maoi && answer.any) RedFlag.maoiHeartOrNeck,
  if (pregnancyAsked && answer.any) RedFlag.pregnancyFever,
  if (answer.any) ...[
    RedFlag.thunderclap,
    RedFlag.feverStiffNeckOrRash,
    RedFlag.fever,
    RedFlag.confusionOrFainting,
    RedFlag.neurologicalSigns,
    RedFlag.headInjury,
    if (pregnancyAsked) RedFlag.pregnancySigns,
    RedFlag.coughStrainOrPosture,
    RedFlag.worseDayByDay,
    RedFlag.newKind,
    RedFlag.painfulRedEye,
    RedFlag.vomiting,
    RedFlag.jawOrScalp,
    RedFlag.cancerOrWeakImmunity,
    RedFlag.newMedicine,
  ],
];

/// Days since the last caffeine step, for [headacheLevel]: from [stepOn],
/// or from the goal's [startedOn] before any step, so a headache that lasts
/// still reaches level 1 (more protective).
int daysSinceCaffeineStep({DateTime? stepOn, required DateTime startedOn, required DateTime today}) =>
    daysBetween(stepOn ?? startedOn, today);

/// Whether to ask "Have you given birth in the last 6 weeks?": unless the
/// profile's sex is male (design).
bool asksAboutBirth(Profile profile) => profile.sex != Sex.male;

/// Pregnant, breastfeeding (a stand-in for the 6 weeks after birth, more
/// protective) or a yes to the birth question (design "headache.dart").
bool pregnantOrPostpartum(Profile profile, {bool gaveBirthRecently = false}) =>
    gaveBirthRecently ||
    (profile.asksPregnancy &&
        (profile.pregnancy == Pregnancy.pregnant || profile.pregnancy == Pregnancy.breastfeeding));

/// Whether "hold this step" is pre-selected: for "hard" and, since
/// 2026-12-17 (browser review; a Nouri choice, C, no behaviour evidence
/// either way), for "very bad or unusual", except under
/// `noDefaultHold` (pregnancy, breastfeeding) or after a yes to the birth
/// question, [gaveBirthRecently] (H pregnancy row: in pregnancy and the 6
/// weeks after birth hold is not the default answer).
bool holdPreselected(HeadacheAnswer answer, {required bool noDefaultHold, bool gaveBirthRecently = false}) =>
    (answer == HeadacheAnswer.hard || answer == HeadacheAnswer.veryBad) && !noDefaultHold && !gaveBirthRecently;

/// Why a check-in is due.
enum HeadacheCheckInDue {
  /// Days 1–2 after a step, at the next app open (not a push).
  afterStep,

  /// Day 8 or later after a step (more than 7 days, so a headache still
  /// there reaches level 1), when an earlier answer was a bit, hard or very
  /// bad.
  followUp,
}

/// The check-in due [daysSinceLastStep] days after the last step, or null
/// (H "Withdrawal-aware messages"; design). [answeredAfterStep]: the
/// day-1–2 check-in for this step was answered; [answeredFollowUp]: the
/// follow-up was. Check-ins stop once the caffeine goal is reached (H S9).
/// "Something feels wrong" on the card opens one at any time, outside this
/// rule.
HeadacheCheckInDue? headacheCheckInDue({
  required int daysSinceLastStep,
  required bool answeredAfterStep,
  required bool earlierDiscomfort,
  required bool answeredFollowUp,
  required bool goalReached,
}) {
  if (goalReached) return null;
  if ((daysSinceLastStep == 1 || daysSinceLastStep == 2) && !answeredAfterStep) return HeadacheCheckInDue.afterStep;
  if (daysSinceLastStep > headacheDaysAfterStep && earlierDiscomfort && !answeredFollowUp) {
    return HeadacheCheckInDue.followUp;
  }
  return null;
}

/// The text that replaces the withdrawal check-in in pregnancy and the 6
/// weeks after birth (H pregnancy row, exact; level 2). Pregnancy and the
/// puerperium are a headache red flag [108]; headache or visual
/// disturbance can signal eclampsia [109].
const pregnancyHeadacheText =
    'A headache in pregnancy should be checked. Please call your midwife or doctor today, '
    'sooner if it is severe or comes with changes in your sight, swelling, or pain under your ribs.';

/// The same check for the 6 weeks after birth when the person is not
/// pregnant (H pregnancy row, worded for after birth; C).
const postpartumHeadacheText =
    'A headache in the weeks after giving birth should be checked. Please call your midwife or doctor today, '
    'sooner if it is severe or comes with changes in your sight, swelling, or pain under your ribs.';

/// The replacement text for [profile]: [pregnancyHeadacheText] when
/// pregnant, else [postpartumHeadacheText].
String pregnancyOrPostpartumHeadacheText(Profile profile) =>
    profile.asksPregnancy && profile.pregnancy == Pregnancy.pregnant ? pregnancyHeadacheText : postpartumHeadacheText;

/// Headache relief in pregnancy and breastfeeding (H pregnancy row). Nouri
/// never names a pain reliever (0003 part 3).
const pregnancyReliefText = 'Ask your midwife, pharmacist or doctor.';

/// The level-2 lithium line, for a bit more shaky than usual (H row
/// "Lithium").
const lithiumShakingText = 'Tell your doctor this week; a lithium level may be needed.';

// Phase 6's urgency scale (0003 part 2; conditions/safety/urgency.dart).
// The levels above map one to one: 0 nutrition, 1 askDoctor, 2
// seeDoctorSoon, 3 emergency. The thresholds stay in [headacheLevel].

/// The cutting-down rule groups. Kept out of SafetyRuleIds.all on purpose:
/// they are not a condition approach's readiness rules, and they are not
/// `mentalHealth`, so no finding here starts phase 6's pause-all (0003
/// part 2.1 says "hold the caffeine step" for milder lithium shaking, part
/// 2.4 "see a doctor" for headache level 2).
abstract final class CutDownSafetyRuleIds {
  /// 0003 part 2.4 headache red flags.
  static const headache = 'headache-red-flags';

  /// 0003 part 2.1 lithium during a caffeine change.
  static const lithiumCaffeine = 'lithium-caffeine';
}

/// The message keys a headache finding can carry (level 3 uses phase 6's
/// SafetyMessages.call112).
abstract final class CutDownSafetyMessages {
  /// Level 2: see a doctor soon (same day if pregnant or after birth).
  static const headacheSeeSoon = 'cutDown.headache.seeSoon';

  /// Level 2, a bit more shaky on lithium: tell your doctor this week.
  static const lithiumShakingSeeSoon = 'cutDown.lithium.shaking';

  /// Level 1: talk to your GP (a long headache, the over-a-week answer, or
  /// pain relievers on 10 or more days a month).
  static const headacheAskGp = 'cutDown.headache.askGp';

  /// Level 1: a headache outside the withdrawal window (headache-check.md
  /// L1, L2), or a new or very different kind under 50 (G3).
  static const headacheNotUsualPattern = 'cutDown.headache.notUsualPattern';

  /// Level 1: a new medicine just before the headache began (L8).
  static const headacheNewMedicine = 'cutDown.headache.newMedicine';
}

/// The level-1 line for a headache outside the withdrawal window (L1, L2).
const headacheNotUsualPatternText =
    "This headache doesn't follow the usual pattern after a caffeine step, so it is worth a talk with your GP.";

/// The level-1 line for a new medicine at the headache's start (L8). No
/// medicine is named (0003 part 3).
const headacheNewMedicineText =
    'A headache that began after starting a new medicine is worth a talk with your GP or pharmacist.';

/// The level-1 line for a long headache or frequent pain relievers (L10,
/// L11; ICHD-3 8.2's 10 days a month).
const headacheAskGpText =
    'A headache that lasts this long, or needing a pain reliever on 10 or more days a month, is worth a talk '
    'with your GP.';

/// The English and Romanian text for each [CutDownSafetyMessages] key (the
/// cutting-down screens show the same English words; the Romanian still
/// needs a native-speaker review, as phase 6's safetyCopy does).
const cutDownSafetyCopy = <String, ({String en, String ro})>{
  CutDownSafetyMessages.headacheSeeSoon: (
    en: 'Please see a doctor soon about this headache, today if you can. It is not something to put down to less coffee.',
    ro: 'Te rog, mergi curând la un medic pentru această durere de cap, azi dacă poți. Nu e ceva de pus pe seama cafelei mai puține.',
  ),
  CutDownSafetyMessages.lithiumShakingSeeSoon: (
    en: lithiumShakingText,
    ro: 'Spune-i medicului tău săptămâna aceasta; s-ar putea să fie nevoie de un nivel de litiu.',
  ),
  CutDownSafetyMessages.headacheAskGp: (
    en: headacheAskGpText,
    ro: 'O durere de cap care durează atât, sau nevoia de un calmant în 10 sau mai multe zile pe lună, merită discutată cu medicul de familie.',
  ),
  CutDownSafetyMessages.headacheNotUsualPattern: (
    en: headacheNotUsualPatternText,
    ro: 'Această durere de cap nu urmează tiparul obișnuit de după un pas cu cofeina, așa că merită discutată cu medicul de familie.',
  ),
  CutDownSafetyMessages.headacheNewMedicine: (
    en: headacheNewMedicineText,
    ro: 'O durere de cap care a început după un medicament nou merită discutată cu medicul de familie sau cu farmacistul.',
  ),
};

/// [headacheLevel] on phase 6's [Urgency] scale, same parameters.
Urgency headacheUrgency({
  required HeadacheAnswer answer,
  Set<RedFlag> redFlags = const {},
  required bool pregnantOrPostpartum,
  required bool maoi,
  required bool lithium,
  required int? age,
  required int daysSinceLastStep,
  required bool inWindow,
  bool overAWeek = false,
  bool painRelievers10Days = false,
}) =>
    Urgency.values[headacheLevel(
      answer: answer,
      redFlags: redFlags,
      pregnantOrPostpartum: pregnantOrPostpartum,
      maoi: maoi,
      lithium: lithium,
      age: age,
      daysSinceLastStep: daysSinceLastStep,
      inWindow: inWindow,
      overAWeek: overAWeek,
      painRelievers10Days: painRelievers10Days,
    )];

const _headacheEvidence = [
  SafetySource('research/behaviour/habits.md', 'Caffeine withdrawal headache [108]', 'C'),
  SafetySource(SafetyFiles.safety, 'part 2.4', 'C'),
];

const _lithiumEvidence = [
  SafetySource('research/behaviour/habits.md', 'Who gets what, lithium row [14, 15]', 'C'),
  SafetySource(SafetyFiles.safety, 'part 2.1', 'C'),
];

/// The headache check-in as a phase 6 [SafetyFinding], so mostUrgent can
/// weigh it with the other rules; null at level 0. Its level is always
/// [headacheLevel]'s. Lithium triggers carry [CutDownSafetyRuleIds.lithiumCaffeine].
SafetyFinding? headacheFinding({
  required HeadacheAnswer answer,
  Set<RedFlag> redFlags = const {},
  required bool pregnantOrPostpartum,
  required bool maoi,
  required bool lithium,
  required int? age,
  required int daysSinceLastStep,
  required bool inWindow,
  bool overAWeek = false,
  bool painRelievers10Days = false,
}) {
  final level = headacheLevel(
    answer: answer,
    redFlags: redFlags,
    pregnantOrPostpartum: pregnantOrPostpartum,
    maoi: maoi,
    lithium: lithium,
    age: age,
    daysSinceLastStep: daysSinceLastStep,
    inWindow: inWindow,
    overAWeek: overAWeek,
    painRelievers10Days: painRelievers10Days,
  );
  if (level == 0) return null;
  bool has(RedFlag flag) => _counts(flag, redFlags, lithium: lithium, maoi: maoi);
  final trigger = _trigger(
    level,
    has,
    answer,
    pregnantOrPostpartum,
    maoi,
    age,
    daysSinceLastStep,
    inWindow: inWindow,
    overAWeek: overAWeek,
    painRelievers: painRelievers10Days,
  );
  final lithiumRule = trigger.startsWith('lithium');
  return SafetyFinding(
    level: Urgency.values[level],
    ruleId: lithiumRule ? CutDownSafetyRuleIds.lithiumCaffeine : CutDownSafetyRuleIds.headache,
    trigger: trigger,
    messageKey: switch (level) {
      3 => SafetyMessages.call112,
      2 =>
        trigger == 'lithium-shaking-worse'
            ? CutDownSafetyMessages.lithiumShakingSeeSoon
            : CutDownSafetyMessages.headacheSeeSoon,
      _ => switch (trigger) {
        'outside-withdrawal-window' || 'new-kind' => CutDownSafetyMessages.headacheNotUsualPattern,
        'new-medicine' => CutDownSafetyMessages.headacheNewMedicine,
        _ => CutDownSafetyMessages.headacheAskGp,
      },
    },
    evidence: lithiumRule ? _lithiumEvidence : _headacheEvidence,
  );
}

/// The first reason for [level], in [headacheLevel]'s order. At level 2 a
/// non-lithium reason is named first, so the more urgent wording ("see a
/// doctor soon") is never replaced by the lithium line.
String _trigger(
  int level,
  bool Function(RedFlag) has,
  HeadacheAnswer answer,
  bool pregnant,
  bool maoi,
  int? age,
  int days, {
  required bool inWindow,
  required bool overAWeek,
  required bool painRelievers,
}) {
  if (level == 3) {
    if (has(RedFlag.lithiumConfusion)) return 'lithium-confusion';
    if (has(RedFlag.lithiumUnsteady)) return 'lithium-unsteady';
    if (has(RedFlag.lithiumShaking)) {
      return has(RedFlag.lithiumVomitingOrDiarrhoea) ? 'lithium-shaking-after-vomiting' : 'lithium-coarse-shaking';
    }
    if (has(RedFlag.lithiumShakingMild) && has(RedFlag.lithiumVomitingOrDiarrhoea)) {
      return 'lithium-shaking-after-vomiting';
    }
    for (final flag in levelThreeFlags) {
      if (has(flag)) return _kebab(flag.name);
    }
    return 'maoi-severe';
  }
  if (level == 2) {
    for (final flag in levelTwoFlags) {
      if (flag != RedFlag.lithiumShakingMild && has(flag)) return _kebab(flag.name);
    }
    if (has(RedFlag.newKind) && (age == null || age >= newHeadacheAge)) return 'new-at-50';
    if (pregnant && answer.any) return 'pregnancy-or-after-birth';
    return 'lithium-shaking-worse';
  }
  if (answer.any && days > headacheDaysAfterStep) return 'after-7-days';
  if (answer.any && overAWeek) return 'over-a-week';
  if (answer.any && !inWindow) return 'outside-withdrawal-window';
  if (has(RedFlag.newKind)) return 'new-kind';
  if (painRelievers) return 'pain-relievers-10-days';
  return 'new-medicine';
}

String _kebab(String name) => name.replaceAllMapped(RegExp('[A-Z]'), (m) => '-${m[0]!.toLowerCase()}');

// Who gets which form of a cutting-down goal (research/behaviour/habits.md,
// "H" below: "Safety and the eating-disorder gate", "Who gets what", "More
// fixed rules"; design "eligibility.dart"). The 0003 gate overrides every
// goal (0003 part 7, level 1).
//
// When more than one row applies, every restriction from every row applies
// (H "Definitions"; 0003 part 7): the screen shows the dominant [CutDownForm],
// the flags are the union over every matching row (they never drop when a
// stronger form wins), and the caffeine limit is the lowest of every limit.
// All rows are C design choices from 0003 and gaps S1/S2, except where a
// source is given in H. A rule here may only tighten.
import '../conditions/adaptation.dart';
import '../conditions/dimensions.dart';
import '../conditions/safety/check_in_triggers.dart';
import '../conditions/safety/medicine_classes.dart';
import '../conditions/safety/pause.dart';
import '../plan.dart' show daysBetween;
import '../profile/gates.dart';
import '../profile/profile.dart';
import 'caffeine.dart';
import 'fasts.dart';
import 'kinds.dart';
import 'medicines.dart';

/// The dominant screen state, least to most restrictive (design order:
/// paused > waitsForDoctor > fixedLimit > cupsOnly > addAndSwap >
/// swapFirst > full).
enum CutDownForm {
  /// The goal as H describes it.
  full,

  /// No "stop one item", no food distance, no "none", no free-sugar grams,
  /// no money tally (H "Who gets what" row 1).
  swapFirst,

  /// No counted reduction goal: regular meals and snacks, add-and-swap
  /// plans only (H row "Positive binge-eating screen ..."; under 18).
  addAndSwap,

  /// Caffeine as cups and timing only, no mg (H rows 2–3; under 18).
  cupsOnly,

  /// A fixed caffeine limit, not a stepped goal (H pregnancy row).
  fixedLimit,

  /// The plan waits until the person taps "My doctor knows" (H rows
  /// clozapine, lithium, theophylline), or answers the medicine question.
  waitsForDoctor,

  /// Counting and the cue stop (lost control, the 0003 part 4.4 alert, the
  /// hydration watch, phase 6's safety pause). For caffeine: no next step
  /// is offered; the headache check-in stays open.
  paused,
}

/// Why a goal is [CutDownForm.paused], so the screen says the right thing.
enum CutDownPauseReason {
  /// 2 lost-control tags in 14 days (H "More fixed rules").
  lostControl,

  /// The 0003 part 4.4 alert (falling intake or weight).
  fourFour,

  /// The 0003 part 5 hydration watch (sweets).
  hydration,

  /// Phase 6's level-2 mental-health pause (0003 part 2.1: "pause all
  /// goals, reminders and win-back messages"). No reason is named on screen.
  safetyPause,
}

/// Restrictions and framings; every matching row adds its own.
enum CutDownFlag {
  /// No counts shown or kept.
  noCounts,

  /// No mg of caffeine.
  noMg,

  /// No "stop one specific thing".
  noStopOne,

  /// No "none" end point.
  noNone,

  /// No free-sugar grams.
  noGrams,

  /// No money tally.
  noMoney,

  /// No distance from a trigger food.
  noDistance,

  /// No diet drinks suggested.
  noDietDrinks,

  /// No weight framing (and the fast-food evidence note drops its weight
  /// sentence).
  noWeightFraming,

  /// Plans framed around home and family (under 18).
  homeFraming,

  /// Swap, not drop: each cut drink is replaced, so the day's drinks do
  /// not fall (65+, BMI under 18.5). With [fluidLimit] as well, the fluid
  /// limit wins (H; 0003 part 7 level 2): the replacement is volume for
  /// volume, never an added drink.
  replaceVolume,

  /// No net cut in energy (0003 part 4.2).
  noEnergyCut,

  /// Swaps are volume-for-volume, no "add a glass of water" (clinician
  /// fluid limit; 0003 part 7 level 2).
  fluidLimit,

  /// Swaps pass potassium, phosphorus, salt and fluid limits.
  conditionLimitSwaps,

  /// Swaps and fakeaways pass the 0003 part 3 tyramine rule.
  maoiTyramineSwaps,

  /// Plain water only near the tablet, not mineral or sparkling water (area
  /// 06 A14).
  plainWaterOnly,

  /// Energy drinks change first in the taper (under 18).
  energyDrinksFirst,

  /// A swap that changes daily caffeine by about a cup or a quarter is
  /// named ([swapEffectNamed]): on clozapine, lithium, theophylline or
  /// fluvoxamine, pregnant or breastfeeding, or under 18 (H "More fixed
  /// rules": "Caffeine hidden in swaps"; C).
  swapCaffeineNamed,

  /// "Stop all at once" is not offered (pregnancy, breastfeeding).
  noStopAll,

  /// "Hold this step" is not the default answer.
  noDefaultHold,

  /// Open the interim 0003 part 4.4 check-in screen with a SCOFF re-screen
  /// offer (the check-in itself is not built yet).
  checkInWanted,

  /// Ask why at caffeine goal start.
  askWhy,

  /// Inside a long fast: no new step, no stop-one, no distance.
  fastHoldsSteps,

  /// An active condition approach asks for no new goals (phase 6 D1
  /// `noNewGoals`: a depression low period). Read like [fastHoldsSteps]:
  /// no next step, no new goal start, no stop-one.
  approachHoldsSteps,

  /// The lapse flow opens only when the person asks (any eating-disorder
  /// flag; gaps S2).
  lapseUserOnly,
}

/// Information lines that go with a goal (H "Who gets what").
enum CutDownNote {
  /// "Talk to your doctor before changing how much caffeine you have."
  doctorFirst,

  /// Fluvoxamine or ciprofloxacin: cutting caffeine helps.
  helpfulToCut,

  /// Keep the gap between the tablet and coffee, decaf too.
  levothyroxineTiming,

  /// Stopping smoking: the same coffee may feel stronger; offer a one-step
  /// cut or half-caf.
  smokingStopped,

  /// On clozapine or olanzapine and stopping smoking: area 11 K4's rule
  /// comes first.
  smokingRuleFirst,

  /// Palpitations or poor sleep give a flag; caffeine or a stimulant to
  /// skip meals gives the check-in.
  stimulantNote,

  /// Suggested end target at or under 200 mg a day.
  tryingToConceive,

  /// Sugar used to treat a low is never counted or called a slip.
  treatLowNeverCounts,

  /// "Tell your diabetes team" before cutting sweet drinks.
  tellTeamBeforeCut,

  /// A severe headache, a pounding heart or a stiff neck on an MAO inhibitor
  /// is a level-3 red flag (112), never withdrawal (0003 part 2.4, raised
  /// 2026-12-17 to match phase 4's L3.maoiCrisis).
  maoiHeadacheRedFlag,

  /// A sudden rise in caffeine gets one in-app line.
  riseWarning,

  /// Fast-night meals keep protein at or above the 0003 part 5 target.
  proteinFastNight,
}

/// Why a caffeine goal was chosen (H "Who gets what" positive row), asked
/// at goal start under `askWhy`.
enum CaffeineWhy { sleep, jitteryOrAnxious, stomach, money, healthInGeneral, appetiteOrWeight, other }

/// Why the caffeine limit is what it is.
enum CaffeineLimitReason { adult, pregnancy, underEighteen }

/// The lowest caffeine limit that applies.
class CaffeineLimit {
  const CaffeineLimit({required this.mgPerDay, required this.reason, this.about = false, this.singleDoseMg});

  final double mgPerDay;
  final CaffeineLimitReason reason;

  /// The weight was not known (under 18: 50 kg was used): say "about".
  final bool about;

  /// Adults: 200 mg at once.
  final double? singleDoseMg;

  @override
  bool operator ==(Object other) =>
      other is CaffeineLimit &&
      other.mgPerDay == mgPerDay &&
      other.reason == reason &&
      other.about == about &&
      other.singleDoseMg == singleDoseMg;

  @override
  int get hashCode => Object.hash(mgPerDay, reason, about, singleDoseMg);
}

/// Lost-control tags that pause a sweets or fast-food goal: 2 in 14 days
/// (H "More fixed rules"; gaps S1 trigger).
const lostControlTags = 2;
const lostControlWindowDays = 14;

/// What a goal of [kind] may be for this person.
class CutDownAccess {
  const CutDownAccess._({
    required this.kind,
    required this.form,
    required this.flags,
    required this.notes,
    required this.limit,
    required this.medicines,
    required this.asksMedicineQuestion,
    required this.gateNegative,
    required this.pauseReasons,
    required this.eatingDisorderGate,
  });

  /// Works out the access for [kind] (H "Who gets what"; design mapping).
  ///
  /// - [gates]: `SafetyGates.of(profile, today)`, read rather than
  ///   re-derived.
  /// - [lostControlDates]: the days with a "lost control" tag.
  /// - [doctorKnows]: "My doctor knows" covers every doctor-first class
  ///   in force ([typedDoctorFirstClasses], and those a one-tap "yes"
  ///   stands for). "Yes, and my doctor knows" covers only the classes the
  ///   answer stands for: a doctor-first medicine typed later still waits.
  /// - [why]: the answer under `askWhy`; [medicineAnswer]: the one-tap
  ///   medicine question when medicines are not known.
  /// - [fourFourAlert]: falling intake or weight (no signal yet: false).
  /// - [hydrationWatch]: the 0003 part 5 hydration watch flags low drinks
  ///   or appetite loss.
  /// - [safetyPause]: phase 6's pause in force (0003 part 2.1): every kind
  ///   is paused, caffeine included.
  /// - [adaptation]: what the active condition approaches add up to. Null
  ///   or none (the family build) changes nothing. It can only tighten:
  ///   D1 `noNewGoals` holds steps.
  factory CutDownAccess.of({
    required Profile profile,
    required SafetyGates gates,
    required CutDownKind kind,
    required List<DateTime> lostControlDates,
    required bool doctorKnows,
    required DateTime today,
    CaffeineWhy? why,
    CaffeineMedicineAnswer? medicineAnswer,
    bool fourFourAlert = false,
    bool hydrationWatch = false,
    SafetyPause? safetyPause,
    Adaptation? adaptation,
  }) {
    final caffeine = kind == CutDownKind.caffeine;
    final sugar = kind.isSugar;
    final fastFood = kind == CutDownKind.fastFood;
    final forms = <CutDownForm>{CutDownForm.full};
    final pauseReasons = <CutDownPauseReason>{};
    final flags = <CutDownFlag>{};
    final notes = <CutDownNote>{};
    final limits = <CaffeineLimit>[];

    void swapFirst() {
      forms.add(CutDownForm.swapFirst);
      flags.addAll(const {
        CutDownFlag.noStopOne,
        CutDownFlag.noDistance,
        CutDownFlag.noNone,
        CutDownFlag.noGrams,
        CutDownFlag.noMoney,
      });
    }

    void addAndSwap() {
      forms.add(CutDownForm.addAndSwap);
      flags.addAll(const {
        CutDownFlag.noCounts,
        CutDownFlag.noStopOne,
        CutDownFlag.noDistance,
        CutDownFlag.noNone,
        CutDownFlag.noGrams,
        CutDownFlag.noMoney,
      });
    }

    void cupsOnly() {
      forms.add(CutDownForm.cupsOnly);
      flags.addAll(const {CutDownFlag.noMg, CutDownFlag.noGrams, CutDownFlag.noMoney});
    }

    final screen = profile.eatingScreen;
    // The stored binge-eating screen (phase 6b's questions; SG-21): the one
    // value SafetyGates reads too, never a separate source. No screen reads
    // as not answered.
    final bingeScreen = screen?.binge ?? BingeScreen.notAvailable;
    final notScreened = gates.numbersLocks.contains(NumbersLock.notScreened);
    final edGate = eatingDisorderGateOn(gates);
    final eatingPositive =
        edGate ||
        gates.numbersLocks.contains(NumbersLock.eatingAnswers) ||
        profile.conditions.contains(Condition.bingeEating) ||
        bingeScreen == BingeScreen.positive;
    final age = gates.age;
    final adult = age != null && age >= adultAge;
    final older = gates.ageGroup == AgeGroup.older;
    final pregnantOrFeeding =
        gates.deficitBlocks.contains(DeficitBlock.pregnancy) ||
        gates.deficitBlocks.contains(DeficitBlock.breastfeeding);
    final tryingToConceive = profile.asksPregnancy && profile.pregnancy == Pregnancy.tryingToConceive;
    final known = medicinesKnown(profile);
    // Caffeine also needs every typed name recognised: an unknown name is
    // never read as "none of these" (the one-tap question is asked).
    final caffeineKnown = known && allMedicinesRecognised(profile);
    final meds = effectiveMedicineClasses(profile, answer: medicineAnswer);
    final conditions = profile.conditions;
    final limitKinds = {for (final l in profile.limits) l.kind};

    // A negative gate (H "Definitions"): SCOFF taken and negative, history
    // "no", 18 or over, and for sweets and fast food a negative binge-eating
    // screen. Anything else is not negative, and "none" is never offered.
    final gateNegative =
        !notScreened && screen != null && !eatingPositive && adult && (caffeine || bingeScreenCleared(bingeScreen));
    if (!gateNegative) flags.add(CutDownFlag.noNone);

    // Row: SCOFF not taken or declined (H "Who gets what" row 2). The lapse
    // flow is user-only under any eating-disorder flag (H "Lapses"; gaps S2).
    if (notScreened || screen == null) {
      flags.add(CutDownFlag.lapseUserOnly);
      if (caffeine) {
        cupsOnly();
        flags.add(CutDownFlag.askWhy);
      } else {
        swapFirst();
      }
    }

    // Row: positive SCOFF, history yes or rather-not-say, self-reported
    // binge eating, or a positive binge-eating screen (H row 3).
    if (eatingPositive) {
      flags.add(CutDownFlag.lapseUserOnly);
      if (caffeine) {
        cupsOnly();
        flags.addAll(const {CutDownFlag.askWhy, CutDownFlag.noNone});
      } else {
        addAndSwap();
      }
    }

    // Row: binge-eating screen not available or declined (H row 1).
    if (!caffeine && (bingeScreen == BingeScreen.notAvailable || bingeScreen == BingeScreen.declined)) swapFirst();

    // Row: under 18, or age unknown (more protective; H row "Under 18";
    // design E18). Numbers forced off; weight never framed (0003 part 5).
    if (!adult) {
      flags.addAll(const {CutDownFlag.noWeightFraming, CutDownFlag.lapseUserOnly});
      if (caffeine) {
        cupsOnly();
        flags.add(CutDownFlag.energyDrinksFirst);
        limits.add(
          CaffeineLimit(
            mgPerDay: minorDailyLimitMg(profile.weightKg),
            reason: CaffeineLimitReason.underEighteen,
            about: profile.weightKg == null,
          ),
        );
      } else {
        addAndSwap();
        flags.addAll(const {CutDownFlag.noDietDrinks, CutDownFlag.homeFraming});
      }
    } else {
      limits.add(
        const CaffeineLimit(
          mgPerDay: adultDailyLimitMg,
          reason: CaffeineLimitReason.adult,
          singleDoseMg: singleDoseLimitMg,
        ),
      );
    }

    // Row: pregnant or breastfeeding (H row; 0003 parts 4.2, 5).
    if (pregnantOrFeeding) {
      flags.add(CutDownFlag.noWeightFraming);
      if (caffeine) {
        forms.add(CutDownForm.fixedLimit);
        flags.addAll(const {CutDownFlag.noStopAll, CutDownFlag.noDefaultHold, CutDownFlag.noNone});
        limits.add(const CaffeineLimit(mgPerDay: pregnancyDailyLimitMg, reason: CaffeineLimitReason.pregnancy));
      } else {
        swapFirst();
        flags.add(CutDownFlag.noEnergyCut);
      }
    }

    // Row: trying to conceive (H row; an information line, C).
    if (tryingToConceive && caffeine) notes.add(CutDownNote.tryingToConceive);

    // Rows: clozapine, lithium, theophylline, or the answer "Yes" (H rows;
    // B/C). Medicines not known and no answer yet: the plan waits too.
    if (caffeine) {
      final doctorFirst = meds.any(doctorFirstClasses.contains);
      final unanswered = !caffeineKnown && medicineAnswer == null;
      // "My doctor knows" ([doctorKnows]) must cover every typed doctor-
      // first medicine; "Yes, and my doctor knows" covers only the classes
      // the answer stands for, never a medicine typed later (0003 part 6).
      final typedFirst = typedDoctorFirstClasses(profile);
      final answeredYes =
          medicineAnswer == CaffeineMedicineAnswer.yes || medicineAnswer == CaffeineMedicineAnswer.yesDoctorKnows;
      final told =
          (typedFirst.isEmpty || doctorKnows) &&
          (!answeredYes || doctorKnows || medicineAnswer == CaffeineMedicineAnswer.yesDoctorKnows);
      if (doctorFirst) notes.add(CutDownNote.doctorFirst);
      if ((doctorFirst && !told) || unanswered) forms.add(CutDownForm.waitsForDoctor);
      if (meds.any(cyp1a2InhibitorClasses.contains)) {
        if (!doctorFirst) notes.add(CutDownNote.helpfulToCut);
        notes.add(CutDownNote.riseWarning);
      }
      // On lithium a sudden rise matters too (0003 part 2.1: "any caffeine
      // change (cutting down, stopping or a sudden rise)").
      if (meds.contains(MedicineClass.lithium)) notes.add(CutDownNote.riseWarning);
      if (meds.contains(MedicineClass.levothyroxine)) notes.add(CutDownNote.levothyroxineTiming);
      if (conditions.contains(Condition.quittingSmoking)) {
        notes.add(CutDownNote.smokingStopped);
        // The same trigger as phase 6's quitSmokingPrescriberNote: the
        // typed names (when known) or the classes acted on.
        if (meds.contains(MedicineClass.clozapine) ||
            meds.contains(MedicineClass.olanzapine) ||
            (known && profile.medicines.any(isClozapineOrOlanzapine))) {
          notes.add(CutDownNote.smokingRuleFirst);
        }
      }
      if (meds.contains(MedicineClass.stimulant) || conditions.contains(Condition.adhd)) {
        notes.add(CutDownNote.stimulantNote);
      }
    }

    // Row: diabetes on insulin or a sulfonylurea, or medicines not known
    // (H rows "Diabetes", "Hypoglycaemia overrides everything"; swapFirst for
    // both sugar goals because type 1 cannot be told apart, C). Insulin or a
    // sulfonylurea in the list counts even without the diabetes condition
    // ticked (H: "anyone on insulin or a sulfonylurea"). A typed name the
    // table does not recognise is read as unknown, never as "not insulin"
    // (design: with diabetes and unknown medicines, treat as on insulin or
    // a sulfonylurea; more protective).
    final lowRisk = meds.any(lowRiskClasses.contains);
    final diabetes = conditions.contains(Condition.diabetes);
    if (sugar && (diabetes || lowRisk)) {
      notes.add(CutDownNote.treatLowNeverCounts);
      if (!(known && allMedicinesRecognised(profile)) || lowRisk) {
        swapFirst();
        notes.add(CutDownNote.tellTeamBeforeCut);
      }
    }

    // Row: clinician-set fluid limit (H row; 0003 part 7 level 2).
    if (limitKinds.contains(LimitKind.fluid)) flags.add(CutDownFlag.fluidLimit);

    // Row: 65 and over (H row "Older adults"; 0003 part 5).
    if (older) {
      if (sugar || caffeine) flags.add(CutDownFlag.replaceVolume);
      if (fastFood) notes.add(CutDownNote.proteinFastNight);
    }
    // The hydration watch pauses a sweets goal (H row "Older adults"). Any
    // watch counts, whatever the age (more protective).
    if (sugar && hydrationWatch) pauseReasons.add(CutDownPauseReason.hydration);

    // Row: BMI under 18.5 (H row; 0003 part 4.2: no deficit). Caffeine is
    // not restricted.
    if (gates.deficitBlocks.contains(DeficitBlock.lowBodyWeight)) {
      if (sugar) flags.addAll(const {CutDownFlag.replaceVolume, CutDownFlag.noEnergyCut});
      if (fastFood) flags.add(CutDownFlag.noEnergyCut);
    }

    // Row: kidney disease, high blood pressure, potassium or salt limit (H
    // row "Hypertension, kidney disease"; 0003 parts 3, 5).
    if ((sugar || fastFood) &&
        (conditions.contains(Condition.kidneyDisease) ||
            conditions.contains(Condition.highBloodPressure) ||
            limitKinds.contains(LimitKind.potassium) ||
            limitKinds.contains(LimitKind.salt))) {
      flags.add(CutDownFlag.conditionLimitSwaps);
    }

    // Row: MAO inhibitor, moclobemide included (H row; C).
    if (meds.any(maoiClasses.contains)) {
      if (caffeine) {
        notes.addAll(const {CutDownNote.maoiHeadacheRedFlag, CutDownNote.riseWarning});
      } else {
        flags.add(CutDownFlag.maoiTyramineSwaps);
      }
    }

    // Row: bisphosphonate (H S3: every swap passes the medicine rules; area
    // 06 A14: plain water only). Caffeine swaps offer water too.
    if ((sugar || caffeine) && meds.contains(MedicineClass.bisphosphonate)) flags.add(CutDownFlag.plainWaterOnly);

    // Caffeine hidden in swaps (H "More fixed rules"; C): for every kind,
    // since a sweet-drink or fast-food swap can change caffeine too. Age
    // unknown counts as under 18 (more protective).
    if (!adult || pregnantOrFeeding || meds.any(const {...doctorFirstClasses, MedicineClass.fluvoxamine}.contains)) {
      flags.add(CutDownFlag.swapCaffeineNamed);
    }

    // Row: 2 lost-control tags in 14 days, or the 0003 part 4.4 alert (H
    // "More fixed rules"). Not for caffeine.
    final recentLostControl = lostControlDates.where((d) {
      final ago = daysBetween(d, today);
      return ago >= 0 && ago < lostControlWindowDays;
    }).length;
    if (!caffeine && recentLostControl >= lostControlTags) pauseReasons.add(CutDownPauseReason.lostControl);
    if (!caffeine && fourFourAlert) pauseReasons.add(CutDownPauseReason.fourFour);

    // Phase 6's safety pause pauses every goal, caffeine too (0003 part
    // 2.1). Red flags are never paused: the headache check-in stays open.
    if (safetyPause != null) pauseReasons.add(CutDownPauseReason.safetyPause);
    if (pauseReasons.isNotEmpty) forms.add(CutDownForm.paused);

    // "Appetite or weight" under askWhy opens the check-in; the goal can
    // still start (H positive row). One decision with phase 6's 4.4
    // triggers (0003 part 4.4 (e)), so it carries the SCOFF re-screen.
    if (caffeine && checkInTriggers(CheckInInputs(caffeineForAppetite: why == CaffeineWhy.appetiteOrWeight)).opens) {
      flags.add(CutDownFlag.checkInWanted);
    }

    // An approach that asks for no new goals (phase 6 D1, a low period)
    // holds steps as a long fast does. Only ever a tightening.
    if (adaptation != null && adaptation.dimensions.goal.pace == GoalPace.noNewGoals) {
      flags.addAll(const {CutDownFlag.approachHoldsSteps, CutDownFlag.noStopOne});
    }

    // A long Orthodox fast holds steps (H "Religious fasting and feasts";
    // C).
    if (keepsOrthodoxFasts(profile.fasting) && inLongFast(today)) {
      flags.addAll(const {CutDownFlag.fastHoldsSteps, CutDownFlag.noStopOne, CutDownFlag.noDistance});
    }

    CaffeineLimit? limit;
    if (caffeine) {
      for (final l in limits) {
        if (limit == null || l.mgPerDay < limit.mgPerDay) limit = l;
      }
    }
    return CutDownAccess._(
      kind: kind,
      form: forms.reduce((a, b) => a.index >= b.index ? a : b),
      flags: Set.unmodifiable(flags),
      notes: Set.unmodifiable(notes),
      limit: limit,
      medicines: Set.unmodifiable(meds),
      asksMedicineQuestion: caffeine && !caffeineKnown && medicineAnswer == null,
      gateNegative: gateNegative,
      pauseReasons: Set.unmodifiable(pauseReasons),
      eatingDisorderGate: eatingPositive,
    );
  }

  final CutDownKind kind;

  /// The dominant screen state.
  final CutDownForm form;

  /// Every restriction from every matching row.
  final Set<CutDownFlag> flags;
  final Set<CutDownNote> notes;

  /// Caffeine only: the lowest limit. Under `noMg` the app shows it as cups
  /// ([cupsWithin]).
  final CaffeineLimit? limit;

  /// The medicine classes acted on.
  final Set<MedicineClass> medicines;

  /// Caffeine setup shows the one-tap medicine question.
  final bool asksMedicineQuestion;

  /// Why the goal is paused; empty unless [form] is [CutDownForm.paused].
  final Set<CutDownPauseReason> pauseReasons;

  /// An eating-disorder answer applies (H row 3; phase 6's
  /// eatingDisorderGateOn, a self-reported binge eating or a positive
  /// binge-eating screen).
  final bool eatingDisorderGate;

  /// The eating-disorder gate is negative (H "Definitions"), for
  /// `noneEndPointAllowed`. When it is not, [flags] holds `noNone`.
  final bool gateNegative;

  /// "None" (or "Coffee-free") may be offered: a negative gate and no
  /// `noNone` from any row. Sweets and fast food also need a single named
  /// item (`noneEndPointAllowed`).
  bool get noneAllowed => gateNegative && !has(CutDownFlag.noNone);

  bool has(CutDownFlag flag) => flags.contains(flag);

  /// Counts are shown and kept.
  bool get counts => !has(CutDownFlag.noCounts) && form != CutDownForm.paused;

  /// mg are shown (also needs numbers on; numbers-off hides mg too).
  bool mgShown({required bool numbersShown}) => numbersShown && !has(CutDownFlag.noMg);

  /// The MAO-inhibitor rules apply.
  bool get maoi => medicines.any(maoiClasses.contains);

  /// The lithium questions are asked at every check-in.
  bool get lithium => medicines.contains(MedicineClass.lithium);

  /// No new step, no new goal start: a long fast or an approach's
  /// `noNewGoals`.
  bool get stepsHeld => has(CutDownFlag.fastHoldsSteps) || has(CutDownFlag.approachHoldsSteps);

  /// What this goal adds to phase 6's D10 (food range): trigger-food
  /// distance for a sweets, sweet-drinks or fast-food goal that allows it.
  /// Never under the eating-disorder gate (gaps S2; README §4 D10), and
  /// [FoodRangeDimension.combine] strips it there too. Nothing reads D10
  /// yet; Adaptation.resolve takes goal effects once something does.
  FoodRangeDimension get foodRangeEffect => FoodRangeDimension(
    triggerFoodDistance: kind != CutDownKind.caffeine && !has(CutDownFlag.noDistance) && !eatingDisorderGate,
  );
}

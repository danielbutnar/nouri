// What the person's answers switch on, from 0002 and 0003. Every rule that
// keys on age, pregnancy, body size or the eating questions is here, so the
// app only reads the outcome. The gates never diagnose: they switch
// protections on and say which kind of answer did it, never a score.
import '../dates.dart';
import 'binge_screen.dart';
import 'profile.dart';

/// Age groups with their own rules.
enum AgeGroup {
  /// Under 16: Nouri is not for them (0002 #4); an adult can add them to
  /// the household as an eater card (0014).
  under16,

  /// 16–17: growth focus, no deficit, numbers hidden (0003 part 5).
  minor,
  adult,

  /// 65+: protein and hydration rules for older adults (0003 part 5).
  older,
}

/// Why numbers are kept off (0002 #3, 0003 part 4.1): the person cannot
/// turn them on while any applies.
enum NumbersLock {
  /// Under 18.
  age,

  /// A positive screen, an eating-disorder history, "rather not say", a
  /// positive or declined binge-eating screen, or a reported binge-eating
  /// disorder.
  eatingAnswers,

  /// The eating questions have not been answered yet, or the binge-eating
  /// questions among them have not ([BingeScreen.notAvailable]: "Not now",
  /// or a profile saved before they existed): screening comes before any
  /// calorie, macro or weight feature.
  notScreened,
}

/// Why weight-loss goals (a calorie deficit) are off (0003 parts 4.1, 4.2, 5).
enum DeficitBlock {
  age,
  pregnancy,
  breastfeeding,

  /// BMI under 18.5.
  lowBodyWeight,

  /// As [NumbersLock.eatingAnswers]: a positive or declined binge-eating
  /// screen is one of them.
  eatingAnswers,

  /// As [NumbersLock.notScreened]. Since 2026-12-17 (SG-21) it also covers
  /// the binge-eating screen for weight goals (0003 part 4.1): until it is
  /// answered there is no weight-loss goal. It replaces phase 8's interim
  /// `bingeScreenMissing` block (audit prepass BC-1): a declined screen is
  /// [eatingAnswers], an unanswered one is this, one block per cause.
  notScreened,

  /// Height or weight not given: the BMI check cannot be made.
  noBodySize,
}

/// The people 0003 part 5 calls older adults.
const olderAdultAge = 65;

/// Nouri's minimum age (0002 #4: Romania's age of digital consent).
const minimumAge = 16;

/// Adulthood for 0003 part 5.
const adultAge = 18;

/// BMI below which there is no deficit (0003 part 4.2; WHO cut-off).
const lowBmi = 18.5;

/// Whole years from [birthDate] to [today] (both calendar dates).
int ageOn(DateTime birthDate, DateTime today) {
  var years = today.year - birthDate.year;
  if (today.month < birthDate.month || (today.month == birthDate.month && today.day < birthDate.day)) years--;
  return years;
}

/// Body mass index from height in cm and weight in kg. Used only as a gate,
/// never shown (research/design/02: numbers are opt-in).
double bodyMassIndex(double heightCm, double weightKg) {
  final metres = heightCm / 100;
  return weightKg / (metres * metres);
}

/// The protections a [Profile] switches on, as of [today].
class SafetyGates {
  const SafetyGates._({
    required this.age,
    required this.ageGroup,
    required this.numbersLocks,
    required this.deficitBlocks,
    required this.checkInOnFallingIntake,
    required this.suggestGp,
  });

  /// [today] is a calendar date (UTC midnight, the engine's convention) or
  /// a local instant ([calendarDate] reads both).
  ///
  /// The binge-eating screen for weight goals (0003 part 4.1) is read from
  /// the stored answer, [EatingScreen.binge], the one source (phase 6b's
  /// questions; research/behaviour/conditions/binge-screen.md "Reconciled
  /// decision", gate rule; audit SG-21). Positive or declined is an eating
  /// answer (declined without the GP note); not answered, a null screen
  /// included, is not screened; only [BingeScreen.negative] clears it, and
  /// only this gate: every other block and lock still applies.
  factory SafetyGates.of(Profile profile, DateTime today) {
    final date = calendarDate(today);
    final age = profile.birthDate == null ? null : ageOn(profile.birthDate!, date);
    final group = switch (age) {
      null => null,
      < minimumAge => AgeGroup.under16,
      < adultAge => AgeGroup.minor,
      < olderAdultAge => AgeGroup.adult,
      _ => AgeGroup.older,
    };
    final screen = profile.eatingScreen;
    // A reported binge-eating disorder is an eating-disorder answer: it
    // forces numbers off, blocks deficits and gets the GP note (0003 parts
    // 4.1–4.3; research/behaviour/conditions/README.md §3.6; 0015
    // decision 3), whatever the screen says, for as long as it is reported.
    // When it is unticked or its consent withdrawn, the protections stay
    // only as an eating answer the person confirms, or 0003 part 4.1's
    // declined-screen route applies (Profile.resolvingBingeEatingRemoval;
    // 0003 part 6, 2026-12-17). A clinician-set target may later lift the
    // deficit block (0003 part 7, level 1b); that path is not built.
    final reportedBingeEating = profile.conditions.contains(Condition.bingeEating);
    // The stored binge-eating screen (SG-21; binge-screen.md gate rule).
    // No screen at all reads as not answered.
    final binge = screen?.binge ?? BingeScreen.notAvailable;
    final notScreened = screen == null || binge == BingeScreen.notAvailable;
    final eatingAnswers =
        reportedBingeEating ||
        binge == BingeScreen.positive ||
        binge == BingeScreen.declined ||
        (screen != null && (screen.positive || screen.history != EatingDisorderHistory.no));
    final young = group == AgeGroup.minor || group == AgeGroup.under16;
    final height = profile.heightCm;
    final weight = profile.weightKg;
    return SafetyGates._(
      age: age,
      ageGroup: group,
      numbersLocks: {
        if (young) NumbersLock.age,
        if (eatingAnswers) NumbersLock.eatingAnswers,
        if (notScreened) NumbersLock.notScreened,
      },
      deficitBlocks: {
        if (young || age == null) DeficitBlock.age,
        if (profile.asksPregnancy && profile.pregnancy == Pregnancy.pregnant) DeficitBlock.pregnancy,
        if (profile.asksPregnancy && profile.pregnancy == Pregnancy.breastfeeding) DeficitBlock.breastfeeding,
        if (height == null || weight == null)
          DeficitBlock.noBodySize
        else if (bodyMassIndex(height, weight) < lowBmi)
          DeficitBlock.lowBodyWeight,
        if (eatingAnswers) DeficitBlock.eatingAnswers,
        if (notScreened) DeficitBlock.notScreened,
      },
      checkInOnFallingIntake: screen?.restrictsForOtherReasons ?? false,
      suggestGp: reportedBingeEating || (screen?.keepsAllEatingProtections ?? false),
    );
  }

  /// Whole years, when the birth date is known.
  final int? age;
  final AgeGroup? ageGroup;
  final Set<NumbersLock> numbersLocks;
  final Set<DeficitBlock> deficitBlocks;

  /// The ARFID question was "yes": falling intake or weight opens the 0003
  /// part 4.4 check-in first (the check-in itself is not built yet).
  final bool checkInOnFallingIntake;

  /// Under 16 may not use Nouri.
  bool get mayUse => ageGroup != AgeGroup.under16;

  /// The person may choose numbers on.
  bool get numbersAllowed => numbersLocks.isEmpty;

  /// A weight-loss goal (a calorie deficit) may be offered: only with every
  /// block clear, so only after a negative binge-eating screen.
  bool get weightLossAllowed => deficitBlocks.isEmpty;

  /// A positive screen (the SCOFF or the binge-eating questions), a reported
  /// eating-disorder history or a reported binge-eating disorder: say kindly
  /// that a GP can help (0003 part 4.1). "Rather not say" keeps every
  /// protection but gets no GP note: it is a choice not to answer, and 0003
  /// asks for no reason when a person declines. Only 112 ships as a number
  /// (0003 part 2.2).
  final bool suggestGp;

  /// Non-safety reminders a day the person may choose (0012 "Reminders":
  /// at most 1 under 18 or with the eating-disorder gate, else 0–3).
  int get maxReminders =>
      numbersLocks.contains(NumbersLock.age) || numbersLocks.contains(NumbersLock.eatingAnswers) ? 1 : 3;

  /// [goals] without the ones these gates switch off.
  Set<Goal> allowedGoals(Set<Goal> goals) => {
    for (final goal in goals)
      if (goal != Goal.loseWeight || weightLossAllowed) goal,
  };

  /// Numbers shown, given the person's own [choice].
  bool numbersShown(bool choice) => choice && numbersAllowed;
}

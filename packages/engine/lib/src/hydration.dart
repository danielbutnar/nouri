// How much to drink, from research/areas/08-hydration.md (its rules are
// cited by number below, "rule 3" = that file's "Rules Nouri could
// implement" list; R1-R30 are its recommendations). The engine owns every
// number; the screens only write them out.
//
// The shape of the answer follows the research, not a habit of fitness
// apps:
// - a range, not a hard number (conflict 1: the reference values are
//   adequate intakes from observed intakes, not proven optima);
// - drinks only: EFSA's values are for total water, 20-30% of which comes
//   from food (R1), so the drinks range is 70-80% of it;
// - no target at all where a clinician sets fluid (rules 1 and 2; 0003
//   part 7), and no target where the eating answers ask for neutral
//   logging (rule 22; 0003 part 4.1);
// - nothing ever nudges towards extremes: the log is capped and a very
//   large day gets a gentle safety note (rule 14), never praise.
import 'dart:math' as math;

import 'plan.dart' show addDays;
import 'profile/gates.dart';
import 'profile/profile.dart';

/// Why the fluid range is what it is (or why there is none). The screen
/// explains each one in words; none is ever a diagnosis.
enum FluidBasis {
  /// EFSA adequate intake for women, 2.0 L total water a day (R1).
  efsaWomen,

  /// EFSA adequate intake for men, 2.5 L total water a day (R1).
  efsaMen,

  /// Sex at birth not given: the range spans both EFSA values (R1).
  efsaEither,

  /// US user: the National Academies' values (R2, rule 3).
  namWomen,
  namMen,
  namEither,

  /// +0.3 L a day in pregnancy (R4, rule 4).
  pregnancy,

  /// +0.6-0.7 L a day while breastfeeding (R4, rule 4).
  breastfeeding,

  /// 65 and over: at least 1.6 L (women) or 2.0 L (men) of drinks, because
  /// thirst gets quieter with age (R5, rule 5; ESPEN grade B; 0003 part 5).
  olderAdult,

  /// A clinician set a fluid limit: that limit is the only target (rule 1).
  clinicianLimit,

  /// Heart failure, kidney disease or liver disease was reported and no
  /// clinician limit was entered: Nouri sets no target and asks the person
  /// to get one from their doctor (rule 2; R20-R24; KDIGO sets no CKD
  /// fluid target).
  askClinician,

  /// The eating answers switched on neutral logging: no target, no range
  /// on the week (rule 22; 0003 part 4.1).
  neutralLogging,
}

/// What a day's drinks are compared with. Either a range of millilitres of
/// drinks ([lowMl] to [highMl]; [highMl] null means "at least [lowMl]"),
/// or no number at all ([hasRange] false) with the reason in [basis].
class FluidTarget {
  const FluidTarget._({required this.basis, this.lowMl, this.highMl, this.clinicianNote});

  /// Why the range is what it is, in the order the screen explains it.
  final List<FluidBasis> basis;

  /// Lower end of the drinks range, in ml.
  final int? lowMl;

  /// Upper end of the drinks range, in ml; null for "at least" ranges.
  final int? highMl;

  /// The clinician's limit in their words ("1.5 litres a day"). Nouri does
  /// not read a number out of it (profile.dart, [ClinicianLimit]).
  final String? clinicianNote;

  /// A number range is shown. False under a clinician limit, while waiting
  /// for one, and with neutral logging.
  bool get hasRange => lowMl != null;

  /// Nouri may suggest drinking more (never under a clinician limit or
  /// with neutral logging; rules 1, 2, 22).
  bool get mayEncourage => hasRange;

  bool get isAtLeast => hasRange && highMl == null;
}

/// Drinks out of EFSA's total water: 70-80% (20-30% comes from food; R1,
/// Gandy 2015).
const _drinkShareLow = 0.7;
const _drinkShareHigh = 0.8;

/// EFSA adequate intakes for total water, ml a day (R1).
const efsaTotalWomenMl = 2000;
const efsaTotalMenMl = 2500;

/// NAM drinks, ml a day (R2, rule 3: 2.2 L women, 3.0 L men).
const namDrinksWomenMl = 2200;
const namDrinksMenMl = 3000;

/// ESPEN floors for drinks at 65 and over, ml a day (R5).
const olderDrinksWomenMl = 1600;
const olderDrinksMenMl = 2000;

/// Pregnancy and breastfeeding additions, ml a day (R4).
const pregnancyExtraMl = 300;
const breastfeedingExtraLowMl = 600;
const breastfeedingExtraHighMl = 700;

/// No daily suggestion above about 4 L for anyone sedentary (the research's
/// hard cap, matching EFSA's 95th percentile for men).
const maxSuggestedDayMl = 4000;

/// Above this a day's log shows a gentle overdrinking note, unless it was
/// a hot day or a long workout (rule 14).
const overdrinkingNoteMl = 5000;

/// The most one day's log can hold: about 11 L is the absolute ceiling in
/// use elsewhere (R15, US Army 12 qt/day). A sanity cap against slips of
/// the thumb, not a target.
const maxLoggedDayMl = 11000;

/// Conditions where a clinician, not Nouri, sets fluid (rule 2). Public so
/// setup can say so when one is reported.
const clinicianSetsFluid = {Condition.heartFailure, Condition.kidneyDisease, Condition.liverDisease};

int _roundTo50(double ml) => (ml / 50).round() * 50;

/// The drinks range for [profile] at the local clock time [now].
FluidTarget fluidTarget(Profile profile, DateTime now) {
  final gates = SafetyGates.of(profile, now);

  // Rule 1: a clinician's fluid limit outranks everything (0003 part 7).
  final limit = profile.limits.where((l) => l.kind == LimitKind.fluid).firstOrNull;
  if (limit != null) {
    return FluidTarget._(basis: const [FluidBasis.clinicianLimit], clinicianNote: limit.note.trim());
  }
  // Rule 2: conditions where fluid may need limiting, with no limit entered.
  if (profile.conditions.any(clinicianSetsFluid.contains)) {
    return const FluidTarget._(basis: [FluidBasis.askClinician]);
  }
  // Rule 22: neutral logging only.
  if (gates.numbersLocks.contains(NumbersLock.eatingAnswers) ||
      gates.numbersLocks.contains(NumbersLock.answersElsewhere)) {
    return const FluidTarget._(basis: [FluidBasis.neutralLogging]);
  }

  final sex = profile.referenceValuesSex;
  final us = profile.country?.toUpperCase() == 'US';
  final basis = <FluidBasis>[];
  int low;
  int high;
  if (us) {
    // NAM gives one drinks figure per sex; shown as "about".
    (low, high) = switch (sex) {
      Sex.female => (namDrinksWomenMl, namDrinksWomenMl),
      Sex.male => (namDrinksMenMl, namDrinksMenMl),
      _ => (namDrinksWomenMl, namDrinksMenMl),
    };
    basis.add(switch (sex) {
      Sex.female => FluidBasis.namWomen,
      Sex.male => FluidBasis.namMen,
      _ => FluidBasis.namEither,
    });
  } else {
    final (lowTotal, highTotal) = switch (sex) {
      Sex.female => (efsaTotalWomenMl, efsaTotalWomenMl),
      Sex.male => (efsaTotalMenMl, efsaTotalMenMl),
      _ => (efsaTotalWomenMl, efsaTotalMenMl),
    };
    low = _roundTo50(lowTotal * _drinkShareLow);
    high = _roundTo50(highTotal * _drinkShareHigh);
    basis.add(switch (sex) {
      Sex.female => FluidBasis.efsaWomen,
      Sex.male => FluidBasis.efsaMen,
      _ => FluidBasis.efsaEither,
    });
  }

  if (profile.asksPregnancy) {
    switch (profile.pregnancy) {
      case Pregnancy.pregnant:
        low += pregnancyExtraMl;
        high += pregnancyExtraMl;
        basis.add(FluidBasis.pregnancy);
      case Pregnancy.breastfeeding:
        low += breastfeedingExtraLowMl;
        high += breastfeedingExtraHighMl;
        basis.add(FluidBasis.breastfeeding);
      case Pregnancy.none || Pregnancy.tryingToConceive || null:
        break;
    }
  }

  int? highOrNull = high;
  if (gates.ageGroup == AgeGroup.older) {
    // Rule 5: a floor, "at least", unless the range already starts higher.
    final floor = sex == Sex.male ? olderDrinksMenMl : olderDrinksWomenMl;
    if (low < floor) {
      low = floor;
      highOrNull = high > floor ? high : null;
    }
    basis.add(FluidBasis.olderAdult);
  }

  return FluidTarget._(
    basis: basis,
    lowMl: math.min(low, maxSuggestedDayMl),
    highMl: highOrNull == null ? null : math.min(highOrNull, maxSuggestedDayMl),
  );
}

/// A drink size to log with one tap (research table "What Nouri should
/// track": cup 150 ml, glass 250 ml, bottle 500 ml).
enum DrinkSize {
  cup(150),
  glass(250),
  bottle(500);

  const DrinkSize(this.ml);

  final int ml;
}

/// [ml] in drinks of [size], rounded to a tenth ("4.6 glasses").
double drinksOf(int ml, DrinkSize size) => (ml * 10 / size.ml).round() / 10;

/// The range in whole drinks of [size], rounded to the nearest drink:
/// 1,750-2,000 ml is 7-8 glasses. Null without a range; for "at least"
/// ranges the second value is null.
(int, int?)? drinksRange(FluidTarget target, DrinkSize size) {
  if (!target.hasRange) return null;
  final low = math.max(1, (target.lowMl! / size.ml).round());
  final high = target.highMl == null ? null : math.max(low, (target.highMl! / size.ml).round());
  return (low, high);
}

/// [dayMl] after adding [deltaMl] (negative to take one off), kept between
/// 0 and [maxLoggedDayMl].
int addDrink(int dayMl, int deltaMl) => (dayMl + deltaMl).clamp(0, maxLoggedDayMl);

/// A day of drinks for the week view.
class FluidDay {
  const FluidDay(this.date, this.ml);

  final DateTime date;
  final int ml;
}

/// The seven days ending on the calendar date [today] (UTC midnight, as
/// dates.dart keeps dates), oldest first, from [log] (ml by calendar date).
/// Days with nothing logged read 0: the week shows them as empty, never as
/// missed (0012).
List<FluidDay> fluidWeek(Map<DateTime, int> log, DateTime today) {
  final end = today;
  return [for (var back = 6; back >= 0; back--) FluidDay(addDays(end, -back), log[addDays(end, -back)] ?? 0)];
}

/// A day over [overdrinkingNoteMl]: show the gentle safety note (rule 14).
bool showsOverdrinkingNote(int dayMl) => dayMl > overdrinkingNoteMl;

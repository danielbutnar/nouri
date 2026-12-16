// Caffeine: how much is in a drink, the limits, the taper schedule, swaps
// and the energy-drink lines (research/behaviour/habits.md, "H" below:
// "Coffee and caffeine", "Energy drinks", "More fixed rules"; design
// "caffeine.dart"). The engine owns every mg; the app always says "about"
// (EFSA notes all figures are approximate [9]).
//
// Evidence (grades as H gives them):
// - mg per drink: EFSA [9] (espresso, filter, tea, cola, energy drinks,
//   chocolate); decaf 3–16 mg a shot [11], counted as 10 (C); large café
//   coffee mean 188 mg, one drink 259–564 mg on different days [10].
// - Limits: adults 400 mg a day, 200 mg at once (B, area 01 R18);
//   pregnancy and breastfeeding 200 mg a day (A, area 01 R19; 0003 part 5);
//   under 18, 3 mg per kg a day (A as an official value [9]); sleep: coffee
//   at least 8.8 h before bed (B, area 01 R20), so the cut-off is bedtime
//   minus 9 h (C).
// - Tapering beats stopping at once (B [3, 4, 5]); withdrawal appeared only
//   once intake fell to 100 mg a day or less [2] (B), so the last steps are
//   halved (C). Every step size is a design choice (C).
// - Energy drinks and cola are never coffee swaps (H S3; B [9]).
import 'dart:math' as math;

import '../plan.dart' show addDays, daysBetween;

/// The drinks Nouri knows the caffeine of (H "Caffeine per drink").
enum CaffeineDrink {
  /// 60 mL, 80 mg (EFSA [9]).
  espresso,

  /// 200 mL, 90 mg (EFSA [9]).
  filterCoffee,

  /// About 473 mL: mean 188 mg; a range is shown [10].
  largeCafeCoffee,

  /// Not sourced: counted as cups only (H "Unverified").
  instantCoffee,

  /// 220 mL, 50 mg (EFSA [9]).
  blackTea,

  /// Not sourced: counted as cups only (H "Unverified").
  greenTea,

  /// 355 mL, 40 mg (EFSA [9]).
  cola,

  /// 320 mg/L (EFSA [9]); the label's mg per 100 mL wins when given [13].
  energyDrink,

  /// 50 g, 25 mg (EFSA [9]); counted only under "Less caffeine overall".
  plainChocolate,

  /// 50 g, 10 mg (EFSA [9]); as plain chocolate.
  milkChocolate,

  /// The label's mg; asked when missing (C).
  caffeineTablet;

  /// Coffee drinks, which step down through half-caf and decaf.
  bool get isCoffee => this == espresso || this == filterCoffee || this == largeCafeCoffee || this == instantCoffee;

  /// Chocolate, shown only under "Less caffeine overall" (design table).
  bool get isChocolate => this == plainChocolate || this == milkChocolate;
}

/// How a coffee is made: the taper's steps are cup → half-caf → decaf →
/// none (H "Goal structure" step 4). Other drinks are always [regular].
enum Brew { regular, halfCaf, decaf }

/// The person's cup-size chip, scaling the serving above (H "Caffeine per
/// drink"; factors C).
enum CupSize {
  small(0.75),
  usual(1),
  large(1.5);

  const CupSize(this.factor);

  final double factor;
}

/// Decaf counts as about 10 mg a cup, inside the measured 3–16 mg [11] (C).
const decafMg = 10.0;

/// Energy drinks: 320 mg per litre (EFSA [9]).
const energyDrinkMgPerLitre = 320.0;

/// The usual energy-drink can, 250 mL (EFSA [9]).
const energyDrinkDefaultMl = 250;

/// Large café brewed coffee, about 473 mL: mean 188 mg; one drink ranged
/// 259–564 mg on different days [10].
const largeCafeMeanMg = 188.0;
const largeCafeLowMg = 259.0;
const largeCafeHighMg = 564.0;

const _baseMg = {
  CaffeineDrink.espresso: 80.0,
  CaffeineDrink.filterCoffee: 90.0,
  CaffeineDrink.largeCafeCoffee: largeCafeMeanMg,
  CaffeineDrink.blackTea: 50.0,
  CaffeineDrink.cola: 40.0,
  CaffeineDrink.plainChocolate: 25.0,
  CaffeineDrink.milkChocolate: 10.0,
};

/// The times taken from the person's slot chips when the baseline is an
/// estimate (design "caffeine.dart"; C).
enum DaySlot {
  morning(8 * 60),
  midday(12 * 60 + 30),
  afternoon(15 * 60 + 30),
  evening(19 * 60);

  const DaySlot(this.minute);

  final int minute;
}

/// One drink at a time of day ([minute] after midnight).
class DrinkAt {
  const DrinkAt(
    this.drink, {
    required this.minute,
    this.size = CupSize.usual,
    this.brew = Brew.regular,
    this.volumeMl,
    this.labelMgPer100Ml,
    this.labelMg,
  });

  /// A drink from the baseline estimate, at its [slot]'s time.
  DrinkAt.atSlot(CaffeineDrink drink, DaySlot slot, {CupSize size = CupSize.usual})
    : this(drink, minute: slot.minute, size: size);

  final CaffeineDrink drink;
  final int minute;
  final CupSize size;
  final Brew brew;

  /// Energy drinks: the can or bottle (default 250 mL).
  final int? volumeMl;

  /// Energy drinks: the label's mg per 100 mL, which wins over 320 mg/L.
  final double? labelMgPer100Ml;

  /// Caffeine tablets and pre-workouts: the label's mg.
  final double? labelMg;

  /// About how much caffeine, or null when it is not sourced (instant
  /// coffee, green tea) or a tablet has no label: such a drink is counted
  /// as a cup and the day reads "at least".
  double? get mg {
    if (brew == Brew.decaf) return decafMg * size.factor;
    final double? regular = switch (drink) {
      CaffeineDrink.energyDrink =>
        (volumeMl ?? energyDrinkDefaultMl) *
            (labelMgPer100Ml == null ? energyDrinkMgPerLitre / 1000 : labelMgPer100Ml! / 100),
      CaffeineDrink.caffeineTablet => labelMg,
      CaffeineDrink.instantCoffee || CaffeineDrink.greenTea => null,
      _ => _baseMg[drink]! * size.factor,
    };
    if (regular == null) return null;
    // Half-caf: half the regular cup plus half a decaf (H step 4).
    return brew == Brew.halfCaf ? regular / 2 + decafMg / 2 * size.factor : regular;
  }

  /// Whether it has any caffeine to speak of: decaf does not (it is
  /// excluded from "No caffeine after lunch"; H "Decaf has a little
  /// caffeine, which is fine for most goals").
  bool get caffeinated => brew != Brew.decaf;

  DrinkAt withBrew(Brew brew) => DrinkAt(
    drink,
    minute: minute,
    size: size,
    brew: brew,
    volumeMl: volumeMl,
    labelMgPer100Ml: labelMgPer100Ml,
    labelMg: labelMg,
  );

  @override
  bool operator ==(Object other) =>
      other is DrinkAt &&
      other.drink == drink &&
      other.minute == minute &&
      other.size == size &&
      other.brew == brew &&
      other.volumeMl == volumeMl &&
      other.labelMgPer100Ml == labelMgPer100Ml &&
      other.labelMg == labelMg;

  @override
  int get hashCode => Object.hash(drink, minute, size, brew, volumeMl, labelMgPer100Ml, labelMg);

  @override
  String toString() => 'DrinkAt(${drink.name} ${brew.name} ${size.name} at $minute)';
}

/// [mg] as shown: rounded to the nearest 5 ("about 115" for 113.6).
int aboutMg(double mg) => (mg / 5).round() * 5;

/// A day's caffeine: the known mg, and whether a drink without a sourced
/// value makes it "at least" that.
({double mg, bool atLeast}) dayCaffeine(Iterable<DrinkAt> drinks) {
  var mg = 0.0;
  var atLeast = false;
  for (final drink in drinks) {
    final value = drink.mg;
    if (value == null) {
      atLeast = true;
    } else {
      mg += value;
    }
  }
  return (mg: mg, atLeast: atLeast);
}

/// Adults: up to 400 mg a day spread over the day (area 01 R18; B).
const adultDailyLimitMg = 400.0;

/// Adults: up to 200 mg at once (area 01 R18; EFSA [9]; B).
const singleDoseLimitMg = 200.0;

/// Pregnancy and breastfeeding: up to 200 mg a day, a fixed limit (0003
/// part 5; area 01 R19; A).
const pregnancyDailyLimitMg = 200.0;

/// Under 18: 3 mg per kg body weight a day (EFSA [9]; A as an official
/// value).
const minorMgPerKg = 3.0;

/// The weight used when an under-18's weight is unknown; Nouri then says
/// "about" (H "Who gets what": 50 kg, 150 mg a day; C).
const minorDefaultWeightKg = 50.0;

/// The under-18 daily limit for [weightKg].
double minorDailyLimitMg(double? weightKg) => minorMgPerKg * (weightKg ?? minorDefaultWeightKg);

/// Bedtime when the person does not give one (design: 23:00; C).
const defaultBedtimeMinute = 23 * 60;

/// Hours before bed with no caffeine: coffee at least 8.8 h before bed
/// (area 01 R20; B), rounded to 9 (C).
const hoursBeforeBed = 9;

/// The "No caffeine after lunch" cut-off: [bedtimeMinute] minus 9 h (14:00
/// for the default 23:00).
int cutOffMinute([int bedtimeMinute = defaultBedtimeMinute]) => (bedtimeMinute - hoursBeforeBed * 60) % (24 * 60);

/// Below this daily mg, withdrawal appeared [2]: a step that would reach
/// it is halved from then on (H step 4; B for the threshold, C for halving).
const halfStepBelowMg = 100.0;

/// The share of the start one step may take (H step 4; C).
const maxStepShare = 0.25;

/// Weeks a taper is expected to take, shown as a length, not a cap (H step
/// 3; B for the package [4, 5]).
const expectedTaperWeeks = 6;

/// One drink changed in a taper week: [to] is null when the drink goes.
class TaperChange {
  const TaperChange(this.from, this.to);

  final DrinkAt from;
  final DrinkAt? to;

  double get dropMg => (from.mg ?? 0) - (to?.mg ?? 0);

  @override
  bool operator ==(Object other) => other is TaperChange && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() => 'TaperChange($from -> $to)';
}

/// One week of a taper.
class TaperWeek {
  const TaperWeek({required this.plan, required this.mg, required this.halfSteps, required this.changes});

  /// The day's drinks this week, in time order.
  final List<DrinkAt> plan;

  /// About mg a day (known values only).
  final double mg;

  /// This week used half steps (sticky once started).
  final bool halfSteps;

  /// What changed from the week before.
  final List<TaperChange> changes;

  /// The cups view (numbers off, under 18): drinks that are not decaf.
  int get cups => plan.where((d) => d.brew != Brew.decaf).length;

  /// Half-caf cups among [cups].
  int get halfCafCups => plan.where((d) => d.brew == Brew.halfCaf).length;

  /// Decaf cups, shown apart from [cups].
  int get decafCups => plan.where((d) => d.brew == Brew.decaf).length;
}

/// The mg of the person's usual cup: the most frequent drink in [baseline]
/// with a known value (ties: the stronger one).
double? usualCupMg(List<DrinkAt> baseline) {
  final counts = <double, int>{};
  for (final drink in baseline) {
    final mg = drink.mg;
    if (mg != null && mg > 0) counts[mg] = (counts[mg] ?? 0) + 1;
  }
  if (counts.isEmpty) return null;
  return counts.entries.reduce((a, b) => b.value > a.value || (b.value == a.value && b.key > a.key) ? b : a).key;
}

/// The step in mg for [startMg] and [cupMg] (H "Goal structure" step 4):
/// `min(cup, 0.25 × start)`; under 200, `min(cup / 2, 0.25 × start)`; with
/// [quarterSteps] (only above 400), `0.25 × start`.
double taperStepMg(double startMg, double cupMg, {bool quarterSteps = false}) {
  final quarter = maxStepShare * startMg;
  if (quarterSteps && startMg > adultDailyLimitMg) return quarter;
  return math.min(startMg < 200 ? cupMg / 2 : cupMg, quarter);
}

/// The taper from [baseline] down to [endMg] (H "Goal structure" steps 4
/// and 5; all C, anchored on [2, 4, 5]). One week per entry, first week
/// first; empty when the baseline is already at or under [endMg].
///
/// - The step is [taperStepMg]. Once `current − step ≤ 100`, half steps
///   are used for that week and every later week.
/// - Each week is one drink change (cup → half-caf → decaf → none; other
///   drinks go), the change whose mg drop comes closest to the step without
///   going over; ties go to the later drink, so afternoon and evening
///   caffeine goes first and the morning cup last. When no change fits
///   under the step, the smallest one is taken.
/// - With [quarterSteps], changes add up to the step (each drink at most
///   once a week).
/// - With [energyDrinksFirst] (under 18), energy drinks go first, whatever
///   the step (H "Energy drinks").
/// - Drinks without a sourced value are never changed here; they stay as
///   cups.
List<TaperWeek> taperSchedule(
  List<DrinkAt> baseline, {
  required double endMg,
  bool quarterSteps = false,
  bool energyDrinksFirst = false,
}) {
  var plan = [...baseline]..sort((a, b) => a.minute.compareTo(b.minute));
  final start = dayCaffeine(plan).mg;
  final cup = usualCupMg(plan);
  if (cup == null) return const [];
  final step = taperStepMg(start, cup, quarterSteps: quarterSteps);
  final multiple = quarterSteps && start > adultDailyLimitMg;
  final weeks = <TaperWeek>[];
  var current = start;
  var half = false;
  while (current > endMg + 1e-9 && weeks.length < 52) {
    if (!half && current - step <= halfStepBelowMg) half = true;
    final weekStep = half ? step / 2 : step;
    final changed = <int>{};
    final changes = <TaperChange>[];
    var left = weekStep;
    while (true) {
      final pick = _pickChange(plan, changed, left, energyDrinksFirst: energyDrinksFirst, allowOver: changes.isEmpty);
      if (pick == null) break;
      final (index, change) = pick;
      changes.add(change);
      changed.add(index);
      left -= change.dropMg;
      plan = [
        for (var i = 0; i < plan.length; i++)
          if (i != index) plan[i] else if (change.to != null) change.to!,
      ];
      // Indices after a removed drink shift down by one.
      if (change.to == null) {
        final shifted = {
          for (final i in changed)
            if (i != index) i > index ? i - 1 : i,
        };
        changed
          ..clear()
          ..addAll(shifted);
      }
      if (!multiple || left <= 1e-9) break;
    }
    if (changes.isEmpty) break;
    current = dayCaffeine(plan).mg;
    weeks.add(TaperWeek(plan: List.unmodifiable(plan), mg: current, halfSteps: half, changes: changes));
  }
  return weeks;
}

/// The next stage of [drink]: cup → half-caf → decaf → none for coffee;
/// any other drink goes. Null means the drink goes.
DrinkAt? _nextStage(DrinkAt drink) {
  if (!drink.drink.isCoffee) return null;
  return switch (drink.brew) {
    Brew.regular => drink.withBrew(Brew.halfCaf),
    Brew.halfCaf => drink.withBrew(Brew.decaf),
    Brew.decaf => null,
  };
}

/// The changes a drink can make this week: to any later stage.
List<TaperChange> _changesFor(DrinkAt drink) {
  if (drink.mg == null) return const [];
  final out = <TaperChange>[];
  var stage = _nextStage(drink);
  while (true) {
    out.add(TaperChange(drink, stage));
    if (stage == null) break;
    // A regular cup may go straight to decaf, but a coffee keeps its moment:
    // it goes to none only from decaf (H S3 "swap, don't stop"; the worked
    // example keeps every cup).
    if (stage.brew == Brew.decaf) break;
    stage = _nextStage(stage);
  }
  return out;
}

(int, TaperChange)? _pickChange(
  List<DrinkAt> plan,
  Set<int> changed,
  double step, {
  required bool energyDrinksFirst,
  required bool allowOver,
}) {
  final energyLeft = energyDrinksFirst && plan.any((d) => d.drink == CaffeineDrink.energyDrink);
  (int, TaperChange)? under;
  (int, TaperChange)? smallest;
  for (var i = 0; i < plan.length; i++) {
    if (changed.contains(i)) continue;
    if (energyLeft && plan[i].drink != CaffeineDrink.energyDrink) continue;
    for (final change in _changesFor(plan[i])) {
      final drop = change.dropMg;
      if (drop <= 1e-9) continue;
      if (energyLeft) {
        // Energy drinks go first, the latest one first.
        if (under == null || plan[i].minute >= plan[under.$1].minute) under = (i, change);
        continue;
      }
      if (drop <= step + 1e-9) {
        // Closest to the step; ties to the later drink (afternoon first).
        if (under == null ||
            drop > under.$2.dropMg + 1e-9 ||
            ((drop - under.$2.dropMg).abs() <= 1e-9 && plan[i].minute >= plan[under.$1].minute)) {
          under = (i, change);
        }
      } else if (smallest == null ||
          drop < smallest.$2.dropMg - 1e-9 ||
          ((drop - smallest.$2.dropMg).abs() <= 1e-9 && plan[i].minute >= plan[smallest.$1].minute)) {
        smallest = (i, change);
      }
    }
  }
  return under ?? (allowOver ? smallest : null);
}

/// "Hold this step": the week index stays (H step 6; 04 S4). Week 0 is the
/// baseline, week n is `schedule[n - 1]`.
int holdStep(int week) => week;

/// "Go back one step" (H "Caffeine withdrawal headache": hold or go back
/// one step), never before the baseline.
int backOneStep(int week) => week > 0 ? week - 1 : 0;

/// The plan for [week] (0 = the baseline).
List<DrinkAt> planForWeek(List<DrinkAt> baseline, List<TaperWeek> schedule, int week) =>
    week <= 0 || schedule.isEmpty ? baseline : schedule[math.min(week, schedule.length) - 1].plan;

/// "Stop all at once", allowed for autonomy (03 S7), with H step 7's exact
/// words [1, 3]. Not offered under `noStopAll` (pregnancy).
const stopAllText =
    'Many people get a headache or feel tired for a few days, starting about a day after the last cup. '
    'For most people it passes within a few days to a week; sometimes it takes up to about 9 days.';

/// The suggested end target for "Less caffeine overall": the person's own
/// number at or under [limitMg] (H step 8; never pushed to zero).
double endTargetWithin(double wanted, double limitMg) => math.max(0, math.min(wanted, limitMg));

/// A limit as cups of [cupMg] ("about 2 filter coffees"), never over.
int cupsWithin(double limitMg, double cupMg) => cupMg <= 0 ? 0 : (limitMg / cupMg + 1e-9).floor();

/// What a coffee (or other caffeinated drink) can be swapped for, in order
/// (H "Coffee and caffeine", "Swaps"; S3). Energy drinks and cola are never
/// on this list (H S3; B).
enum CaffeineSwap {
  /// Same cup, same moment.
  halfCaf,
  decaf,

  /// Tea (about 50 mg) for coffee (about 90 mg).
  blackTea,
  herbalTea,
  water,

  /// A 5-minute walk, a glass of water outside.
  breakRitual,
}

/// About mg a [swap] for [from] would have (null: unchanged moment, no
/// drink).
double swapMg(DrinkAt from, CaffeineSwap swap) => switch (swap) {
  CaffeineSwap.halfCaf => from.withBrew(Brew.halfCaf).mg ?? 0,
  CaffeineSwap.decaf => from.withBrew(Brew.decaf).mg ?? 0,
  CaffeineSwap.blackTea => _baseMg[CaffeineDrink.blackTea]!,
  CaffeineSwap.herbalTea || CaffeineSwap.water || CaffeineSwap.breakRitual => 0,
};

/// The swaps offered for [from], on a day of [dayMg], under [limitMg]
/// (H "Swaps"; "More fixed rules": under a 200 mg limit a swap that would
/// take the total over it is not offered). Only swaps that lower the drink.
List<CaffeineSwap> caffeineSwapsFor(DrinkAt from, {required double dayMg, double? limitMg}) {
  final mg = from.mg;
  return [
    for (final swap in CaffeineSwap.values)
      if (_swapFits(from, swap) &&
          (mg == null || swapMg(from, swap) < mg) &&
          swapAllowed(dayMg: dayMg, fromMg: mg ?? 0, toMg: swapMg(from, swap), limitMg: limitMg))
        swap,
  ];
}

bool _swapFits(DrinkAt from, CaffeineSwap swap) => switch (swap) {
  CaffeineSwap.halfCaf => from.drink.isCoffee && from.brew == Brew.regular,
  CaffeineSwap.decaf => from.drink.isCoffee && from.brew != Brew.decaf,
  CaffeineSwap.blackTea => from.drink.isCoffee && from.brew == Brew.regular,
  _ => true,
};

/// A swap from [fromMg] to [toMg] on a day of [dayMg] is offered unless it
/// would take the day over [limitMg] (pregnancy, breastfeeding, under 18).
bool swapAllowed({required double dayMg, required double fromMg, required double toMg, double? limitMg}) =>
    limitMg == null || dayMg - fromMg + toMg <= limitMg + 1e-9 || toMg <= fromMg;

/// The change in daily caffeine Nouri names for the groups H lists
/// (clozapine, lithium, theophylline or fluvoxamine; pregnancy or
/// breastfeeding; under 18): at least 80 mg (about a cup) or 25% (H "More
/// fixed rules": "Caffeine hidden in swaps"; C).
bool swapEffectNamed({required double dayMgBefore, required double dayMgAfter}) {
  final change = (dayMgAfter - dayMgBefore).abs();
  return change >= 80 - 1e-9 || (dayMgBefore > 0 && change >= 0.25 * dayMgBefore - 1e-9);
}

/// Two hours: the window for "at once" and for energy drinks with alcohol
/// (H "Energy drinks"; C).
const energyWindowMinutes = 120;

/// Adults: the mg at once when 2 or more energy drinks are logged within 2
/// hours, for the line "That's about [n] mg of caffeine at once; EFSA's
/// single-dose level for adults is 200 mg." (H "Energy drinks"; EFSA [9]).
/// Null when the rule does not fire. In-app, never a push.
double? energyDrinksAtOnceMg(List<DrinkAt> day) {
  final energy = [...day.where((d) => d.drink == CaffeineDrink.energyDrink)]
    ..sort((a, b) => a.minute.compareTo(b.minute));
  double? best;
  for (var i = 0; i < energy.length; i++) {
    var mg = 0.0;
    var n = 0;
    for (var j = i; j < energy.length && energy[j].minute - energy[i].minute <= energyWindowMinutes; j++) {
      mg += energy[j].mg ?? 0;
      n++;
    }
    if (n >= 2 && (best == null || mg > best)) best = mg;
  }
  return best;
}

/// Days between two energy-drink-with-alcohol lines: at most once a month
/// (H "Energy drinks"; C).
const energyAlcoholLineEveryDays = 30;

/// Whether to show the energy-drinks-with-alcohol line (H "Energy drinks";
/// C): an energy drink and an alcoholic drink logged within 2 hours of
/// each other (or the person says they mix them), at most once a month. The
/// line never mentions amounts.
bool energyAlcoholLineDue({
  required List<DateTime> energyDrinks,
  required List<DateTime> alcoholicDrinks,
  bool saysMixes = false,
  DateTime? lastShown,
  required DateTime today,
}) {
  if (lastShown != null && daysBetween(lastShown, today) < energyAlcoholLineEveryDays) return false;
  if (saysMixes) return true;
  for (final e in energyDrinks) {
    for (final a in alcoholicDrinks) {
      if (e.difference(a).inMinutes.abs() <= energyWindowMinutes) return true;
    }
  }
  return false;
}

/// The line under 18 when an energy drink is logged (H "Energy drinks").
const minorEnergyDrinkLine = "Energy drinks aren't recommended for under-18s. Want help swapping them?";

/// A sudden rise: at least this many mg a day above the 7-day average
/// (design "Rise warning"; C).
const suddenRiseMg = 100.0;

/// Whether [today]'s caffeine is a sudden rise over the average of the 7
/// days before it that have a record (design "Rise warning"; C). On an MAO
/// inhibitor it gets the headache and blood-pressure line; on fluvoxamine
/// or ciprofloxacin the area 06 A21 line.
bool suddenRise(Map<DateTime, double> dayMg, DateTime today) {
  final todayMg = dayMg[today];
  if (todayMg == null) return false;
  final before = [for (var k = 1; k <= 7; k++) ?dayMg[addDays(today, -k)]];
  if (before.isEmpty) return false;
  final average = before.reduce((a, b) => a + b) / before.length;
  return todayMg - average >= suddenRiseMg - 1e-9;
}

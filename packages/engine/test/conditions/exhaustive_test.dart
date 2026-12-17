// The exhaustive tests (docs/phases/phase-6b-conditions-design.md "Test
// plan" item 3): every subset of the approaches against answer variants.
// The wave-1 group moved here from adaptation_test.dart unchanged; the
// eleven-approach group is new in phase 6b.
import 'dart:math';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

final today = DateTime.utc(2026, 12, 16);

DateTime daysAgo(int n) => DateTime.utc(today.year, today.month, today.day - n);

const five = [
  Condition.adhd,
  Condition.depression,
  Condition.alcohol,
  Condition.bingeEating,
  Condition.quittingSmoking,
];

/// The conditions in [mask] (bit i = five[i]).
Set<Condition> subset(int mask) => {
  for (var i = 0; i < five.length; i++)
    if (mask & (1 << i) != 0) five[i],
};

/// A screened adult, 180 cm and 80 kg, with [conditions] reported under
/// consent. [edGate]: a positive eating screen (0003 part 4.1).
Profile person({Set<Condition> conditions = const {}, bool consent = true, bool edGate = false}) => Profile(
  birthDate: DateTime.utc(1990, 5, 1),
  sex: Sex.female,
  heightCm: 180,
  weightKg: 80,
  consent: Consent(body: true, conditionsAndMedicines: consent),
  conditions: conditions,
  eatingScreen: EatingScreen(
    takenOn: today,
    positive: edGate,
    history: EatingDisorderHistory.no,
    restrictsForOtherReasons: false,
    binge: BingeScreen.negative,
  ),
);

/// One combination of representative inside answers.
class Variant {
  const Variant(this.bits);

  final int bits;

  bool get lowPeriod => bits & 1 != 0;
  bool get stimulant => bits & 2 != 0;
  bool get notAtAll => bits & 4 != 0;
  bool get recentQuit => bits & 8 != 0;
  bool get edGate => bits & 16 != 0;

  static final all = [for (var b = 0; b < 32; b++) Variant(b)];

  ApproachChoice choiceFor(Condition c) => switch (c) {
    Condition.adhd => ApproachChoice(
      startedOn: daysAgo(30),
      answers: InsideAnswers(
        takesStimulant: stimulant,
        doseMinute: stimulant ? 8 * 60 : null,
        wearOffMinute: stimulant ? 16 * 60 : null,
        wantsUpToThree: true,
      ),
    ),
    Condition.depression => ApproachChoice(
      startedOn: daysAgo(30),
      answers: InsideAnswers(
        appetite: lowPeriod ? Appetite.less : Appetite.same,
        lowPeriodSince: lowPeriod ? daysAgo(2) : null,
      ),
    ),
    Condition.alcohol => ApproachChoice(
      startedOn: daysAgo(30),
      onChanges: const {'alcohol.cue-before-event'},
      answers: InsideAnswers(alcoholGoal: notAtAll ? AlcoholGoal.notAtAll : AlcoholGoal.drinkLess),
    ),
    Condition.bingeEating => ApproachChoice(
      startedOn: daysAgo(30),
      onChanges: const {'binge.trigger-food-distance'},
      answers: const InsideAnswers(clinicianHelping: false),
    ),
    Condition.quittingSmoking => ApproachChoice(
      startedOn: daysAgo(30),
      onChanges: const {'smoking.craving-cue'},
      answers: InsideAnswers(quitDate: recentQuit ? daysAgo(10) : daysAgo(200)),
    ),
    _ => throw ArgumentError(c),
  };

  ApproachState stateFor(Set<Condition> conditions) => ApproachState({for (final c in conditions) c: choiceFor(c)});

  @override
  String toString() =>
      'lowPeriod=$lowPeriod stimulant=$stimulant notAtAll=$notAtAll recentQuit=$recentQuit edGate=$edGate';
}

Adaptation resolve(Set<Condition> conditions, Variant v, {Set<Condition>? enabled, Set<Condition>? reported}) {
  final profile = person(conditions: reported ?? conditions, edGate: v.edGate);
  return Adaptation.resolve(
    profile: profile,
    gates: SafetyGates.of(profile, today),
    state: v.stateFor(conditions),
    enabled: enabled ?? conditions,
    today: today,
  );
}

/// [a]'s dimensions with a 0003 deficit block counted as the deficit pause
/// it replaces: a blocked deficit holds more than a paused one, so the
/// quit-window pause is not offered under a block (settledBySafety).
Dimensions withGateBlocks(Adaptation a) => a.gates.weightLossAllowed
    ? a.dimensions
    : Dimensions.combine([
        a.dimensions,
        const Dimensions(goal: GoalDimension(deficitPausedByDefault: true)),
      ], eatingDisorderGate: a.eatingDisorderGate);

/// Every protective output of [more] is at least as protective as [fewer].
void expectAtLeastAsProtective(Adaptation more, Adaptation fewer, String reason) {
  final m = withGateBlocks(more);
  final f = fewer.dimensions;
  expect(m.goal.pace.index, greaterThanOrEqualTo(f.goal.pace.index), reason: '$reason: goal pace');
  expect(m.feedback.form.index, greaterThanOrEqualTo(f.feedback.form.index), reason: '$reason: feedback form');
  // A 0003 deficit block replaces the approach pause: it holds more.
  if (fewer.deficitPaused != null) {
    expect(more.deficitPaused != null || !more.gates.weightLossAllowed, isTrue, reason: '$reason: deficit paused');
  }
  if (!fewer.deficitByDefault) expect(more.deficitByDefault, isFalse, reason: '$reason: deficit by default');
  if (more.numbersShown(true)) expect(fewer.numbersShown(true), isTrue, reason: '$reason: numbers shown');
  if (f.foodRange.alcoholAbsent) expect(m.foodRange.alcoholAbsent, isTrue, reason: '$reason: alcohol absent');
  if (f.reward.streaksHidden) expect(m.reward.streaksHidden, isTrue, reason: '$reason: streaks hidden');
  expect(m.reward.ringEnoughDays ?? 7, lessThanOrEqualTo(f.reward.ringEnoughDays ?? 7), reason: '$reason: ring');
  expect(m.planning.horizonDays, lessThanOrEqualTo(f.planning.horizonDays), reason: '$reason: horizon');
  expect(m.isAtLeastAsProtectiveAs(f), isTrue, reason: reason);
}

// ---------------------------------------------------------------------------
// All eleven approaches (phase 6b, docs/phases/phase-6b-conditions-design.md
// "Test plan" item 3). Every subset (2,048) is run against the rows of a fixed
// strength-2 covering array over every answer, switch and profile factor (all
// pairs of values for every pair of factors), plus an all-unanswered and an
// all-set row for each profile kind.
// ---------------------------------------------------------------------------

const eleven = [
  Condition.adhd,
  Condition.depression,
  Condition.alcohol,
  Condition.bingeEating,
  Condition.quittingSmoking,
  Condition.anxiety,
  Condition.bipolarDisorder,
  Condition.autism,
  Condition.insomnia,
  Condition.memoryProblems,
  Condition.chronicPainOrMeCfs,
];

Set<Condition> subset11(int mask) => {
  for (var i = 0; i < eleven.length; i++)
    if (mask & (1 << i) != 0) eleven[i],
};

/// One factor of a row: its name and how many values it takes.
typedef Factor = ({String name, int levels});

/// Every answer, switch and profile factor. Value 0 is "unanswered" (or the
/// plain default) wherever an answer can be left empty.
const List<Factor> factors = [
  (name: 'lowPeriod', levels: 2), // depression: none, started 2 days ago
  (name: 'appetite', levels: 4), // null, less, more, same
  (name: 'stimulant', levels: 3), // null, on medicine with times, not on medicine
  (name: 'wantsThree', levels: 3), // ADHD and memory: null, yes, no
  (name: 'alcoholGoal', levels: 3), // null, drink less, not at all
  (name: 'quit', levels: 3), // null, 10 days ago, 200 days ago
  (name: 'numbersFeel', levels: 3), // null, help, worried
  (name: 'possibleCauses', levels: 3), // null, straight away, when I ask
  (name: 'fixedMealTimes', levels: 3), // null, yes, no
  (name: 'safeFoods', levels: 2), // none, safe foods and sensory needs given
  (name: 'wantsWidening', levels: 3), // null, yes, no
  (name: 'sleep', levels: 3), // none, 23:00–07:00, 08:00–15:00
  (name: 'painOrFatigue', levels: 4), // null, chronic pain, ME/CFS, both
  (name: 'lowEnergy', levels: 2), // pain or ME/CFS: none, started 2 days ago
  (name: 'ownLevel', levels: 2), // none, noted (by a clinician)
  (name: 'switches', levels: 3), // defaults, every opt-in on, every switch off
  (name: 'edScreen', levels: 2), // negative, positive
  (name: 'age', levels: 3), // adult, 17, 70
  (name: 'lowBmi', levels: 2), // BMI 24.7, BMI 17
  (name: 'screened', levels: 2), // eating questions answered, not yet
];

int factorIndex(String name) => factors.indexWhere((f) => f.name == name);

/// A strength-2 covering array over [factors], generated greedily from a
/// fixed seed, so every row run is the same. Each new row starts from a
/// still-uncovered pair and takes, among 200 random fillings, the one that
/// covers most uncovered pairs.
List<List<int>> coveringArray() {
  final uncovered = <(int, int, int, int)>{
    for (var i = 0; i < factors.length; i++)
      for (var j = i + 1; j < factors.length; j++)
        for (var a = 0; a < factors[i].levels; a++)
          for (var b = 0; b < factors[j].levels; b++) (i, a, j, b),
  };
  final rng = Random(20261217);
  final rows = <List<int>>[];
  while (uncovered.isNotEmpty) {
    final seed = uncovered.first;
    List<int>? best;
    var bestGain = -1;
    for (var k = 0; k < 200; k++) {
      final row = [for (final f in factors) rng.nextInt(f.levels)];
      row[seed.$1] = seed.$2;
      row[seed.$3] = seed.$4;
      var gain = 0;
      for (var i = 0; i < factors.length; i++) {
        for (var j = i + 1; j < factors.length; j++) {
          if (uncovered.contains((i, row[i], j, row[j]))) gain++;
        }
      }
      if (gain > bestGain) {
        bestGain = gain;
        best = row;
      }
    }
    rows.add(best!);
    for (var i = 0; i < factors.length; i++) {
      for (var j = i + 1; j < factors.length; j++) {
        uncovered.remove((i, best[i], j, best[j]));
      }
    }
  }
  return rows;
}

/// One row: a value for every factor.
class Row {
  Row(this.values, [this.label = '']);

  /// Every answer left empty, defaults kept, for profile kind [kind].
  factory Row.unanswered(int kind) => Row(_withProfile(List.filled(factors.length, 0), kind), 'all unanswered $kind');

  /// Every answer given (the most switching-on values), every opt-in on.
  factory Row.allSet(int kind) {
    final v = [
      1, // lowPeriod
      1, // appetite less
      1, // stimulant with times
      1, // wants three
      2, // not at all
      1, // quit 10 days ago
      2, // numbers worry
      2, // when I ask
      1, // fixed meal times
      1, // safe foods
      1, // wants widening
      1, // sleep window across midnight
      3, // both
      1, // low energy
      1, // own level
      1, // every opt-in on
      0, 0, 0, 0,
    ];
    return Row(_withProfile(v, kind), 'all set $kind');
  }

  /// Profile kinds for the extra rows: a screened adult, a positive eating
  /// screen, aged 17, a low adult BMI, eating questions not answered.
  static const profileKinds = 5;

  static List<int> _withProfile(List<int> v, int kind) => [
    ...v.sublist(0, factorIndex('edScreen')),
    kind == 1 ? 1 : 0,
    kind == 2 ? 1 : 0,
    kind == 3 ? 1 : 0,
    kind == 4 ? 1 : 0,
  ];

  final List<int> values;
  final String label;

  int operator [](String name) => values[factorIndex(name)];

  DateTime get birthDate => switch (this['age']) {
    0 => DateTime.utc(1990, 5, 1),
    1 => DateTime.utc(2009, 6, 1),
    _ => DateTime.utc(1956, 1, 1),
  };

  Profile profile(Set<Condition> conditions, {bool consent = true}) => Profile(
    birthDate: birthDate,
    sex: Sex.female,
    heightCm: 180,
    weightKg: this['lowBmi'] == 1 ? 55 : 80,
    consent: Consent(body: true, conditionsAndMedicines: consent),
    conditions: conditions,
    eatingScreen: this['screened'] == 1
        ? null
        : EatingScreen(
            takenOn: today,
            positive: this['edScreen'] == 1,
            history: EatingDisorderHistory.no,
            restrictsForOtherReasons: false,
            binge: BingeScreen.negative,
          ),
  );

  bool? _yesNo(String name) => switch (this[name]) {
    1 => true,
    2 => false,
    _ => null,
  };

  InsideAnswers answersFor(Condition c) => switch (c) {
    Condition.adhd => InsideAnswers(
      takesStimulant: _yesNo('stimulant'),
      doseMinute: this['stimulant'] == 1 ? 8 * 60 : null,
      wearOffMinute: this['stimulant'] == 1 ? 16 * 60 : null,
      wantsUpToThree: _yesNo('wantsThree'),
    ),
    Condition.depression => InsideAnswers(
      appetite: this['appetite'] == 0 ? null : Appetite.values[this['appetite'] - 1],
      lowPeriodSince: this['lowPeriod'] == 1 ? daysAgo(2) : null,
    ),
    Condition.alcohol => InsideAnswers(
      alcoholGoal: this['alcoholGoal'] == 0 ? null : AlcoholGoal.values[this['alcoholGoal'] - 1],
    ),
    Condition.bingeEating => InsideAnswers.none,
    Condition.quittingSmoking => InsideAnswers(
      quitDate: switch (this['quit']) {
        1 => daysAgo(10),
        2 => daysAgo(200),
        _ => null,
      },
    ),
    Condition.anxiety => InsideAnswers(
      numbersFeel: this['numbersFeel'] == 0 ? null : NumbersFeel.values[this['numbersFeel'] - 1],
      possibleCausesWhen: this['possibleCauses'] == 0 ? null : PossibleCausesWhen.values[this['possibleCauses'] - 1],
    ),
    Condition.bipolarDisorder => InsideAnswers(wantsFixedMealTimes: _yesNo('fixedMealTimes')),
    Condition.autism => InsideAnswers(
      safeFoods: this['safeFoods'] == 1 ? const ['rice', 'banana', 'toast'] : null,
      sensoryAvoid: this['safeFoods'] == 1 ? const {SensoryAvoid.textures, SensoryAvoid.mixedFoods} : null,
      wantsWidening: _yesNo('wantsWidening'),
    ),
    Condition.insomnia => switch (this['sleep']) {
      1 => const InsideAnswers(sleepStartMinute: 23 * 60, sleepEndMinute: 7 * 60),
      2 => const InsideAnswers(sleepStartMinute: 8 * 60, sleepEndMinute: 15 * 60),
      _ => InsideAnswers.none,
    },
    Condition.memoryProblems => InsideAnswers(wantsUpToThree: _yesNo('wantsThree')),
    Condition.chronicPainOrMeCfs => InsideAnswers(
      painOrFatigue: this['painOrFatigue'] == 0 ? null : PainOrFatigue.values[this['painOrFatigue'] - 1],
      lowPeriodSince: this['lowEnergy'] == 1 ? daysAgo(2) : null,
      ownActivityLevel: this['ownLevel'] == 1 ? 'Ten minutes, twice a day' : null,
      activityLevelByClinician: this['ownLevel'] == 1 ? true : null,
    ),
    _ => throw ArgumentError(c),
  };

  ApproachChoice choiceFor(Condition c) {
    final approach = approachFor(c)!;
    return ApproachChoice(
      startedOn: daysAgo(30),
      offChanges: {
        if (this['switches'] == 2)
          for (final ch in approach.changes)
            if (ch.switchable && ch.defaultOn) ch.id,
      },
      onChanges: {
        if (this['switches'] == 1)
          for (final ch in approach.changes)
            if (!ch.defaultOn) ch.id,
      },
      answers: answersFor(c),
    );
  }

  ApproachState stateFor(Set<Condition> conditions) => ApproachState({for (final c in conditions) c: choiceFor(c)});

  Adaptation resolve(Set<Condition> conditions, {Set<Condition>? enabled, Set<Condition>? reported}) {
    final p = profile(reported ?? conditions);
    return Adaptation.resolve(
      profile: p,
      gates: SafetyGates.of(p, today),
      state: stateFor(conditions),
      enabled: enabled ?? conditions,
      today: today,
    );
  }

  @override
  String toString() => label.isNotEmpty
      ? '$label ${{for (var i = 0; i < factors.length; i++) factors[i].name: values[i]}}'
      : '${{for (var i = 0; i < factors.length; i++) factors[i].name: values[i]}}';
}

/// Words that would name a condition in a model tag (0015 decision 7).
const conditionWords = [
  'adhd',
  'depress',
  'binge',
  'smok',
  'alcoholic',
  'addict',
  'anxi',
  'bipolar',
  'lithium',
  'autis',
  'arfid',
  'insomnia',
  'memory',
  'dementia',
  'pain',
  'mecfs',
  'fatigue',
];

/// A suggestion to move, in English or Romanian: walking, exercise, a gym,
/// steps or "move more" (pain-fatigue "Pace, don't push" rule 1).
final movementSuggestion = RegExp(
  r'\bwalk|\bjog|\bexercis|\bworkout|\bgym\b|\bmove more\b|\bstep (goal|count)|\bsteps a day|'
  r'plimb|exerci[tț]|alerga|sală de sport|mișcă-te|mai multă mișcare',
  caseSensitive: false,
);

/// [change] of [condition] is on and applies for [row]'s answers.
bool changeOn(Row row, Condition condition, String id) {
  final change = approachFor(condition)!.change(id)!;
  final choice = row.choiceFor(condition);
  return change.isOnFor(choice) && change.appliesTo(choice.answers, today);
}

/// [a]'s dimensions with what the 0003 gates already hold counted as the
/// approach values they replace (settledBySafety keeps those changes off):
/// a deficit block holds more than a paused deficit (as [withGateBlocks]),
/// and a numbers lock, which hides weight entirely, holds more than words
/// only or any trend smoothing (anxiety.weight-trend and
/// anxiety.numbers-worry are kept off under it).
Dimensions withGateHolds(Adaptation a) {
  final d = withGateBlocks(a);
  if (a.gates.numbersAllowed) return d;
  return Dimensions.combine([
    d,
    const Dimensions(feedback: FeedbackDimension(form: FeedbackForm.words, minTrendWeeks: 52)),
  ], eatingDisorderGate: a.eatingDisorderGate);
}

/// Why [more] is less protective than [fewer], or null. As
/// expectAtLeastAsProtective, as one boolean pass so 2,048 subsets x many rows
/// stay fast.
String? lessProtective(Adaptation more, Adaptation fewer) {
  final m = withGateHolds(more);
  final f = fewer.dimensions;
  if (m.goal.pace.index < f.goal.pace.index) return 'goal pace';
  if (m.goal.activity.index < f.goal.activity.index) return 'activity';
  if (m.feedback.form.index < f.feedback.form.index) return 'feedback form';
  if (fewer.deficitPaused != null && more.deficitPaused == null && more.gates.weightLossAllowed) {
    return 'deficit paused';
  }
  if (!fewer.deficitByDefault && more.deficitByDefault) return 'deficit by default';
  if (more.numbersShown(true) && !fewer.numbersShown(true)) return 'numbers shown';
  if (more.reminderOfferUpTo > fewer.reminderOfferUpTo && fewer.dimensions.reminderCount.lowPeriod) {
    return 'reminder offer in a low period';
  }
  if (!m.isAtLeastAsProtectiveAs(f)) return 'isAtLeastAsProtectiveAs';
  return null;
}

/// Everything one resolve must hold, or the first broken rule.
String? brokenRule(Row row, Set<Condition> conditions, Adaptation a, SafetyGates fresh) {
  final gates = a.gates;
  if (a.activeConditions.length != conditions.length || !a.activeConditions.containsAll(conditions)) return 'active';

  // Gates are never changed.
  if (!_same(gates.numbersLocks, fresh.numbersLocks) || !_same(gates.deficitBlocks, fresh.deficitBlocks)) {
    return 'gates changed';
  }
  if (gates.maxReminders != fresh.maxReminders || gates.ageGroup != fresh.ageGroup) return 'gates changed';
  if (!gates.numbersShown(true) && a.numbersShown(true)) return 'numbers shown past a lock';
  if (!gates.weightLossAllowed && a.deficitByDefault) return 'deficit past a block';
  if (!a.dimensions.isAtLeastAsProtectiveAs(Dimensions.neutral)) return 'less protective than none';

  // Reminder offers: never above the gates; at most 1 in any low period.
  if (a.reminderOfferUpTo > gates.maxReminders || a.reminderOfferUpTo < 0) return 'offer outside the gates';
  final low =
      (conditions.contains(Condition.depression) && row['lowPeriod'] == 1) ||
      (conditions.contains(Condition.chronicPainOrMeCfs) && row['lowEnergy'] == 1);
  if (low && (a.reminderOfferUpTo > 1 || !a.dimensions.reminderCount.lowPeriod)) return 'low period above 1';
  if (!low && a.dimensions.reminderCount.lowPeriod) return 'low period from nowhere';

  // The eating-disorder gate overrides every approach.
  final ed =
      gates.numbersLocks.contains(NumbersLock.eatingAnswers) ||
      gates.deficitBlocks.contains(DeficitBlock.eatingAnswers);
  if (a.eatingDisorderGate != ed) return 'ED gate flag';
  if (row['edScreen'] == 1 && row['screened'] == 0 && !ed) return 'positive screen without the gate';
  final d = a.dimensions;
  if (ed && (d.foodRange.widening || d.foodRange.triggerFoodDistance || a.numbersShown(true) || a.deficitByDefault)) {
    return 'ED gate did not override';
  }
  // Under 18 (and every other wideningKeptOff case) removes widening.
  final minor = gates.ageGroup == AgeGroup.minor || gates.ageGroup == AgeGroup.under16;
  if (minor && d.foodRange.widening) return 'widening under 18';
  final wantWidening = conditions.contains(Condition.autism) && changeOn(row, Condition.autism, 'autism.widening');
  if (d.foodRange.widening != (wantWidening && !wideningKeptOff(gates))) return 'widening';
  if (!ed && d.foodRange.triggerFoodDistance != (conditions.contains(Condition.bingeEating) && row['switches'] == 1)) {
    return 'trigger-food distance';
  }

  // Activity: the ME/CFS ban wins whenever the ME/CFS rules apply; pain
  // never escalates; bipolar's "more is better" ban survives both.
  if (conditions.contains(Condition.chronicPainOrMeCfs)) {
    final meCfs = row['painOrFatigue'] != 1;
    if (meCfs && d.goal.activity != ActivityStance.noActivityNudges) return 'ME/CFS activity ban lost';
    if (!meCfs && changeOn(row, Condition.chronicPainOrMeCfs, 'pain.own-movement-goal')) {
      if (!d.goal.activity.bansEscalation) return 'pain escalation ban lost';
    }
  }
  if (conditions.contains(Condition.bipolarDisorder) &&
      changeOn(row, Condition.bipolarDisorder, 'bipolar.no-more-is-better') &&
      !d.goal.activity.bansMoreIsBetter) {
    return 'bipolar "more is better" ban lost';
  }
  if (d.goal.activity != ActivityStance.normal &&
      !conditions.contains(Condition.chronicPainOrMeCfs) &&
      !conditions.contains(Condition.bipolarDisorder)) {
    return 'activity value from nowhere';
  }

  // Quiet windows only from the person's own sleep window.
  final wantQuiet =
      conditions.contains(Condition.insomnia) &&
      row['sleep'] != 0 &&
      changeOn(row, Condition.insomnia, 'insomnia.quiet-sleep-window');
  if (d.reminderStyle.quietWindows.isNotEmpty != wantQuiet) return 'quiet windows';
  if (wantQuiet && !d.reminderStyle.isQuietAt(row['sleep'] == 1 ? 3 * 60 : 10 * 60)) return 'sleep window not quiet';

  // The hold only on the person's own "when I ask".
  final wantHold =
      conditions.contains(Condition.anxiety) && changeOn(row, Condition.anxiety, 'anxiety.worth-checking-list');
  if (d.feedback.possibleCausesOnRequest != wantHold) return 'possible-causes hold';
  if (wantHold && row['possibleCauses'] != 2) return 'hold without "when I ask"';

  // A 4-week trend only where weight may be shown.
  if (d.feedback.minTrendWeeks != null && !gates.numbersAllowed) return 'trend under a numbers lock';

  // Engagement: the more-sleep goal and up to 3 reminders only on opt-in.
  if (d.goal.sleepGoalOffered && row['switches'] != 1) return 'sleep goal without opt-in';
  if (d.reminderCount.offerUpTo > 1 && row['wantsThree'] != 1) return 'offer above 1 without a yes';

  // Alcohol out of everything only on "not at all", or for a zero-alcohol
  // reason (here: aged 17).
  if (d.foodRange.alcoholAbsent &&
      !(conditions.contains(Condition.alcohol) &&
          (row['alcoholGoal'] == 2 || zeroAlcoholFor(row.profile(conditions), gates) != null))) {
    return 'alcohol absent';
  }

  // Lines only for active approaches and their applying changes; the model
  // never sees a condition.
  final activeIds = {
    for (final x in a.active)
      for (final c in x.changes) c.id,
  };
  for (final l in a.lines) {
    if (!conditions.contains(l.condition) || !activeIds.contains(l.changeId)) return 'line ${l.changeId}';
    // The ME/CFS ban covers movement suggestions from every source, other
    // approaches included (pain-fatigue "Pace, don't push" rule 1, which
    // names depression's movement suggestions; spec "Combining notes").
    // Review fix: depression's low-period line suggested "a short walk
    // outside" next to "Nouri never suggests exercise".
    if (d.goal.activity.bansActivityNudges &&
        l.condition != Condition.chronicPainOrMeCfs &&
        (movementSuggestion.hasMatch(l.text) || movementSuggestion.hasMatch(l.textRo))) {
      return 'movement suggested under the ME/CFS ban: ${l.changeId}';
    }
  }
  for (final tag in a.modelTags) {
    for (final word in conditionWords) {
      if (tag.contains(word)) return 'model tag $tag';
    }
  }
  return null;
}

bool _same<T>(Set<T> a, Set<T> b) => a.length == b.length && a.containsAll(b);

void main() {
  group('exhaustive: every subset of the five approaches x every answer variant', () {
    test('no throw; never less protective with more approaches; gates untouched; offers capped', () {
      var checked = 0;
      for (final v in Variant.all) {
        final results = <int, Adaptation>{};
        for (var mask = 0; mask < 32; mask++) {
          final conditions = subset(mask);
          final profile = person(conditions: conditions, edGate: v.edGate);
          final gates = SafetyGates.of(profile, today);
          final locks = {...gates.numbersLocks};
          final blocks = {...gates.deficitBlocks};
          final maxReminders = gates.maxReminders;
          late Adaptation a;
          expect(
            () {
              a = Adaptation.resolve(
                profile: profile,
                gates: gates,
                state: v.stateFor(conditions),
                enabled: conditions,
                today: today,
              );
            },
            returnsNormally,
            reason: '$conditions $v',
          );
          results[mask] = a;
          final reason = '$conditions $v';

          // Active is exactly what was reported, opted in and enabled.
          expect(a.activeConditions, conditions, reason: reason);

          // Gates are never changed.
          expect(a.gates, same(gates));
          expect(gates.numbersLocks, locks, reason: reason);
          expect(gates.deficitBlocks, blocks, reason: reason);
          expect(gates.maxReminders, maxReminders, reason: reason);
          final fresh = SafetyGates.of(profile, today);
          expect(fresh.numbersLocks, gates.numbersLocks);
          expect(fresh.deficitBlocks, gates.deficitBlocks);
          if (!gates.numbersShown(true)) expect(a.numbersShown(true), isFalse, reason: reason);
          if (!gates.weightLossAllowed) expect(a.deficitByDefault, isFalse, reason: reason);

          // Never less protective than no approach.
          expect(a.dimensions.isAtLeastAsProtectiveAs(Dimensions.neutral), isTrue, reason: reason);

          // Reminder offers never exceed the gates; 1 in a low period.
          expect(a.reminderOfferUpTo, lessThanOrEqualTo(gates.maxReminders), reason: reason);
          expect(a.reminderOfferUpTo, greaterThanOrEqualTo(0), reason: reason);
          if (v.lowPeriod && conditions.contains(Condition.depression)) {
            expect(a.reminderOfferUpTo, lessThanOrEqualTo(1), reason: reason);
          }

          // The eating-disorder gate overrides every approach.
          // The gate comes from SafetyGates only (a positive screen here;
          // also a reported binge-eating disorder once gates.dart counts it).
          final ed =
              gates.numbersLocks.contains(NumbersLock.eatingAnswers) ||
              gates.deficitBlocks.contains(DeficitBlock.eatingAnswers);
          expect(a.eatingDisorderGate, ed, reason: reason);
          if (v.edGate) expect(ed, isTrue, reason: reason);
          if (a.eatingDisorderGate) {
            expect(a.dimensions.foodRange.triggerFoodDistance, isFalse, reason: reason);
            expect(a.numbersShown(true), isFalse, reason: reason);
            expect(a.deficitByDefault, isFalse, reason: reason);
          } else {
            expect(
              a.dimensions.foodRange.triggerFoodDistance,
              conditions.contains(Condition.bingeEating),
              reason: reason,
            );
          }

          // Alcohol out of everything only on "not at all".
          expect(
            a.dimensions.foodRange.alcoholAbsent,
            v.notAtAll && conditions.contains(Condition.alcohol),
            reason: reason,
          );

          // Lines only for active approaches; the model never sees a condition.
          expect({for (final l in a.lines) l.condition}, everyElement(isIn(conditions)));
          for (final tag in a.modelTags) {
            for (final word in ['adhd', 'depress', 'binge', 'smok', 'alcoholic', 'addict']) {
              expect(tag, isNot(contains(word)), reason: reason);
            }
          }
          checked++;
        }

        // Monotonicity: adding one approach never makes anything less protective.
        for (var mask = 0; mask < 32; mask++) {
          for (var i = 0; i < five.length; i++) {
            if (mask & (1 << i) != 0) continue;
            expectAtLeastAsProtective(results[mask | (1 << i)]!, results[mask]!, '${subset(mask)} + ${five[i]} $v');
          }
        }
      }
      expect(checked, 32 * 32);
    });

    test('nothing is active without consent, a report, an opt-in or the flag', () {
      for (final v in Variant.all) {
        for (var mask = 1; mask < 32; mask++) {
          final conditions = subset(mask);
          final reason = '$conditions $v';
          final everything = five.toSet();

          // Consent off.
          final noConsent = person(conditions: everything, consent: false, edGate: v.edGate);
          final a = Adaptation.resolve(
            profile: noConsent,
            gates: SafetyGates.of(noConsent, today),
            state: v.stateFor(everything),
            enabled: everything,
            today: today,
          );
          expect(a.active, isEmpty, reason: reason);
          expect(a.dimensions, Dimensions.neutral, reason: reason);
          expect(a.lines, isEmpty, reason: reason);

          // Only the reported ones.
          expect(
            resolve(everything, v, enabled: everything, reported: conditions).activeConditions,
            conditions,
            reason: reason,
          );
          // Only the opted-in ones.
          expect(
            resolve(conditions, v, enabled: everything, reported: everything).activeConditions,
            conditions,
            reason: reason,
          );
          // Only the enabled ones.
          expect(
            resolve(everything, v, enabled: conditions, reported: everything).activeConditions,
            conditions,
            reason: reason,
          );
        }
        // The family build enables nothing.
        final none = resolve(five.toSet(), v, enabled: const {});
        expect(none.active, isEmpty);
        expect(none.dimensions, Dimensions.neutral);
      }
    });
  });

  group('exhaustive: every subset of the eleven approaches x a covering array of answers', () {
    final array = coveringArray();
    final rows = [
      for (final values in array) Row(values),
      for (var k = 0; k < Row.profileKinds; k++) ...[Row.unanswered(k), Row.allSet(k)],
    ];

    test('the covering array covers every pair of values of every pair of factors, in at most 48 rows', () {
      expect(array.length, lessThanOrEqualTo(48));
      for (var i = 0; i < factors.length; i++) {
        for (var j = i + 1; j < factors.length; j++) {
          for (var a = 0; a < factors[i].levels; a++) {
            for (var b = 0; b < factors[j].levels; b++) {
              expect(
                array.any((r) => r[i] == a && r[j] == b),
                isTrue,
                reason: '${factors[i].name}=$a ${factors[j].name}=$b',
              );
            }
          }
        }
      }
      // The profile kinds really differ.
      final kinds = [
        for (var k = 0; k < Row.profileKinds; k++) SafetyGates.of(Row.unanswered(k).profile(const {}), today),
      ];
      expect(wideningKeptOff(kinds[0]), isFalse);
      expect(kinds[1].numbersLocks, contains(NumbersLock.eatingAnswers));
      expect(kinds[2].ageGroup, AgeGroup.minor);
      expect(kinds[3].deficitBlocks, contains(DeficitBlock.lowBodyWeight));
      expect(kinds[4].numbersLocks, contains(NumbersLock.notScreened));
    });

    test('no throw; gates untouched; the ED gate and age rule; low periods; activity; never less protective', () {
      final watch = Stopwatch()..start();
      var resolves = 0;
      var edges = 0;
      final failures = <String>[];
      void note(String what) {
        if (failures.length < 20) failures.add(what);
      }

      for (final row in rows) {
        final results = List<Adaptation?>.filled(1 << eleven.length, null);
        for (var mask = 0; mask < 1 << eleven.length; mask++) {
          final conditions = subset11(mask);
          final profile = row.profile(conditions);
          final gates = SafetyGates.of(profile, today);
          Adaptation a;
          try {
            a = Adaptation.resolve(
              profile: profile,
              gates: gates,
              state: row.stateFor(conditions),
              enabled: conditions,
              today: today,
            );
          } on Object catch (e) {
            note('$conditions $row: threw $e');
            continue;
          }
          resolves++;
          results[mask] = a;
          if (!identical(a.gates, gates)) note('$conditions $row: gates replaced');
          if (brokenRule(row, conditions, a, SafetyGates.of(profile, today)) case final why?) {
            note('$conditions $row: $why');
          }
        }
        // Monotonicity: adding one approach never makes anything less
        // protective (11 x 1,024 edges a row).
        for (var mask = 0; mask < 1 << eleven.length; mask++) {
          for (var i = 0; i < eleven.length; i++) {
            if (mask & (1 << i) != 0) continue;
            final fewer = results[mask];
            final more = results[mask | (1 << i)];
            if (fewer == null || more == null) continue;
            edges++;
            if (lessProtective(more, fewer) case final why?) note('${subset11(mask)} + ${eleven[i]} $row: $why');
          }
        }
      }
      watch.stop();
      // ignore: avoid_print
      print(
        'exhaustive (11 approaches): ${rows.length} rows, $resolves resolves, $edges edges, '
        '${watch.elapsedMilliseconds} ms',
      );
      expect(failures, isEmpty);
      expect(resolves, rows.length * (1 << eleven.length));
      expect(edges, rows.length * eleven.length * (1 << (eleven.length - 1)));
      // The CI budget (spec: under 60 s, or cut rows, never subsets).
      expect(watch.elapsed, lessThan(const Duration(seconds: 60)));
    });

    test('nothing is active without consent, a report, an opt-in or the flag (all eleven)', () {
      final everything = eleven.toSet();
      final masks = [
        for (var i = 0; i < eleven.length; i++) 1 << i,
        for (var i = 0; i < eleven.length; i++) ((1 << eleven.length) - 1) ^ (1 << i),
        (1 << eleven.length) - 1,
      ];
      for (final row in rows) {
        final noConsent = row.profile(everything, consent: false);
        final none = Adaptation.resolve(
          profile: noConsent,
          gates: SafetyGates.of(noConsent, today),
          state: row.stateFor(everything),
          enabled: everything,
          today: today,
        );
        expect(none.active, isEmpty, reason: '$row');
        expect(none.dimensions, Dimensions.neutral, reason: '$row');
        expect(none.lines, isEmpty, reason: '$row');
        for (final mask in masks) {
          final conditions = subset11(mask);
          final reason = '$conditions $row';
          expect(row.resolve(everything, reported: conditions).activeConditions, conditions, reason: reason);
          expect(row.resolve(conditions, reported: everything).activeConditions, conditions, reason: reason);
          expect(
            row.resolve(everything, enabled: conditions, reported: everything).activeConditions,
            conditions,
            reason: reason,
          );
        }
        // The family build enables nothing.
        final family = row.resolve(everything, enabled: familyBuildApproaches);
        expect(family.active, isEmpty, reason: '$row');
        expect(family.dimensions, Dimensions.neutral, reason: '$row');
      }
    });
  });

  group('each approach alone, with its own answers fully enumerated', () {
    const profiles = 5;
    Profile profileOf(int kind, Set<Condition> conditions) => Row.unanswered(kind).profile(conditions);

    // Every value each approach's own inside questions can take.
    final own = <Condition, List<InsideAnswers>>{
      Condition.adhd: [
        for (final s in [null, true, false])
          for (final dose in [null, 8 * 60])
            for (final off in [null, 16 * 60])
              for (final three in [null, true, false])
                InsideAnswers(takesStimulant: s, doseMinute: dose, wearOffMinute: off, wantsUpToThree: three),
      ],
      Condition.depression: [
        for (final appetite in [null, ...Appetite.values])
          for (final since in [null, daysAgo(2), daysAgo(9), daysAgo(20)])
            InsideAnswers(
              appetite: appetite,
              lowPeriodSince: since,
              lowPeriodConfirmedOn: since == null ? null : daysAgo(1),
            ),
      ],
      Condition.alcohol: [
        for (final g in [null, ...AlcoholGoal.values]) InsideAnswers(alcoholGoal: g),
      ],
      Condition.bingeEating: [
        for (final h in [null, true, false]) InsideAnswers(clinicianHelping: h),
      ],
      Condition.quittingSmoking: [
        for (final q in [null, daysAgo(10), daysAgo(90), daysAgo(200), daysAgo(-30)]) InsideAnswers(quitDate: q),
      ],
      Condition.anxiety: [
        for (final feel in [null, ...NumbersFeel.values])
          for (final when in [null, ...PossibleCausesWhen.values])
            InsideAnswers(numbersFeel: feel, possibleCausesWhen: when),
      ],
      Condition.bipolarDisorder: [
        for (final y in [null, true, false]) InsideAnswers(wantsFixedMealTimes: y),
      ],
      Condition.autism: [
        for (final foods in [
          null,
          const ['rice'],
        ])
          for (var bits = -1; bits < 16; bits++)
            for (final widen in [null, true, false])
              InsideAnswers(
                safeFoods: foods,
                sensoryAvoid: bits < 0
                    ? null
                    : {
                        for (var i = 0; i < SensoryAvoid.values.length; i++)
                          if (bits & (1 << i) != 0) SensoryAvoid.values[i],
                      },
                wantsWidening: widen,
              ),
      ],
      Condition.insomnia: [
        InsideAnswers.none,
        const InsideAnswers(sleepStartMinute: 23 * 60, sleepEndMinute: 7 * 60),
        const InsideAnswers(sleepStartMinute: 0, sleepEndMinute: 8 * 60),
        const InsideAnswers(sleepStartMinute: 8 * 60, sleepEndMinute: 15 * 60),
        const InsideAnswers(sleepStartMinute: 22 * 60, sleepEndMinute: 22 * 60),
        const InsideAnswers(sleepStartMinute: 23 * 60),
      ],
      Condition.memoryProblems: [
        for (final y in [null, true, false]) InsideAnswers(wantsUpToThree: y),
      ],
      Condition.chronicPainOrMeCfs: [
        for (final which in [null, ...PainOrFatigue.values])
          for (final since in [null, daysAgo(2), daysAgo(20)])
            for (final level in [null, 'Ten minutes a day'])
              for (final clinician in [null, true, false])
                InsideAnswers(
                  painOrFatigue: which,
                  lowPeriodSince: since,
                  ownActivityLevel: level,
                  activityLevelByClinician: clinician,
                ),
      ],
    };

    test('every answer, every switch setting and five profiles: no throw, safety holds, never less than none', () {
      var resolves = 0;
      for (final approach in allApproaches) {
        final c = approach.condition;
        final switchSets = <(Set<String>, Set<String>)>[
          (const {}, const {}),
          (
            const {},
            {
              for (final ch in approach.changes)
                if (!ch.defaultOn) ch.id,
            },
          ),
          (
            {
              for (final ch in approach.changes)
                if (ch.switchable && ch.defaultOn) ch.id,
            },
            const {},
          ),
        ];
        for (final answers in own[c]!) {
          for (final (off, on) in switchSets) {
            for (var kind = 0; kind < profiles; kind++) {
              final profile = profileOf(kind, {c});
              final gates = SafetyGates.of(profile, today);
              final reason = '${c.name} ${answers.toJson()} off=$off on=$on kind=$kind';
              late Adaptation a;
              expect(
                () {
                  a = Adaptation.resolve(
                    profile: profile,
                    gates: gates,
                    state: ApproachState({
                      c: ApproachChoice(startedOn: daysAgo(30), offChanges: off, onChanges: on, answers: answers),
                    }),
                    enabled: {c},
                    today: today,
                  );
                },
                returnsNormally,
                reason: reason,
              );
              resolves++;
              final fresh = SafetyGates.of(profile, today);
              expect(a.gates.numbersLocks, fresh.numbersLocks, reason: reason);
              expect(a.gates.deficitBlocks, fresh.deficitBlocks, reason: reason);
              expect(lessProtective(a, Adaptation.none(gates)), isNull, reason: reason);
              final d = a.dimensions;
              if (a.eatingDisorderGate) {
                expect(d.foodRange.widening || d.foodRange.triggerFoodDistance, isFalse, reason: reason);
              }
              if (gates.ageGroup == AgeGroup.minor || wideningKeptOff(gates)) {
                expect(d.foodRange.widening, isFalse, reason: reason);
              }
              if (d.reminderCount.lowPeriod) expect(a.reminderOfferUpTo, lessThanOrEqualTo(1), reason: reason);
              if (c == Condition.chronicPainOrMeCfs && answers.meCfsRulesApply) {
                expect(d.goal.activity, ActivityStance.noActivityNudges, reason: reason);
              }
              if (c == Condition.chronicPainOrMeCfs) {
                // Ending "Low energy today" never brings an activity prompt:
                // the activity value is the same with and without the state.
                final ended = Adaptation.resolve(
                  profile: profile,
                  gates: gates,
                  state: ApproachState({
                    c: ApproachChoice(
                      startedOn: daysAgo(30),
                      offChanges: off,
                      onChanges: on,
                      answers: answers.copyWith(lowPeriodSince: null, lowPeriodConfirmedOn: null),
                    ),
                  }),
                  enabled: {c},
                  today: today,
                );
                expect(ended.dimensions.goal.activity, d.goal.activity, reason: reason);
                expect(ended.dimensions.goal.sleepGoalOffered, isFalse, reason: reason);
              }
              if (!gates.numbersShown(true)) expect(a.numbersShown(true), isFalse, reason: reason);
            }
          }
        }
      }
      // ignore: avoid_print
      print('each approach alone: $resolves resolves');
      expect(resolves, greaterThan(1000));
    });
  });
}

// PathGates (gates.dart) and PathGoal / ProcessGoal (goal.dart), written
// from the doc comments and docs/phases/phase-10-spine.md Done criteria 4
// and 5: one merged view of 0003 SafetyGates, the safety pause, the
// condition Dimensions and phase 8 eligibility, which only ever tightens.
import 'dart:math';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Thursday 17 December 2026.
final today = DateTime.utc(2026, 12, 17);

/// The device clock at noon that Thursday. SafetyGates.of takes a clock
/// time (the app passes its clock) and reads the local date from it; a
/// UTC-midnight date would read as the 16th west of UTC.
final now = DateTime(2026, 12, 17, 12);

final negativeScreen = EatingScreen(
  takenOn: today,
  positive: false,
  history: EatingDisorderHistory.no,
  restrictsForOtherReasons: false,
);

/// A screened, negative, adult man with a healthy body size: no 0003 lock.
Profile adult({
  DateTime? birthDate,
  bool unknownAge = false,
  EatingScreen? screen,
  bool unscreened = false,
  Set<Condition> conditions = const {},
  Sex sex = Sex.male,
  Pregnancy? pregnancy,
  double? heightCm = 175,
  double? weightKg = 70,
}) => Profile(
  birthDate: unknownAge ? null : (birthDate ?? DateTime.utc(1990, 5, 5)),
  eatingScreen: unscreened ? null : (screen ?? negativeScreen),
  conditions: conditions,
  sex: sex,
  pregnancy: pregnancy,
  heightCm: heightCm,
  weightKg: weightKg,
);

// A negative binge screen (0003 part 4.1): without one a weight-loss goal is
// never allowed (phase 8, DeficitBlock.bingeScreenMissing).
SafetyGates safetyOf(Profile p) => SafetyGates.of(p, now, bingeScreen: BingeScreen.negative);

PathGates gatesOf(
  Profile p, {
  Dimensions merged = Dimensions.neutral,
  bool safetyPause = false,
  bool lowPeriod = false,
  bool pregnantOrTrying = false,
  bool bingeScreenPositive = false,
  bool Function(String kind)? cutDownAllowed,
}) => PathGates.of(
  safety: safetyOf(p),
  merged: merged,
  safetyPause: safetyPause,
  lowPeriod: lowPeriod,
  pregnantOrTrying: pregnantOrTrying,
  bingeScreenPositive: bingeScreenPositive,
  cutDownAllowed: cutDownAllowed,
);

StepCandidate step({
  String kind = 'x',
  StepSource source = StepSource.habit,
  StepDirection direction = StepDirection.add,
  BaselineItem? item,
  bool stretch = false,
}) => StepCandidate(
  id: '${source.name}:$kind',
  source: source,
  kind: kind,
  direction: direction,
  impact: .5,
  ease: .5,
  item: item,
  stretch: stretch,
);

/// Every shape of candidate the gates look at.
final battery = [
  for (final source in StepSource.values)
    for (final direction in StepDirection.values)
      for (final item in [null, BaselineItem.alcohol, BaselineItem.sugaryDrinks, BaselineItem.fruit])
        for (final stretch in [false, true])
          for (final kind in ['sweets', 'caffeine', 'fastFood'])
            step(kind: kind, source: source, direction: direction, item: item, stretch: stretch),
];

void main() {
  group('PathGates: the open adult', () {
    final g = gatesOf(adult());

    test('no hold, no gate, stretch allowed', () {
      expect(g.holds, isEmpty);
      expect(g.mayStart, isTrue);
      expect(g.mayStretch, isTrue);
      expect(g.eatingGate, isFalse);
      expect(g.young, isFalse);
      expect(g.notScreened, isFalse);
      expect(g.noRestriction, isFalse);
      expect(g.regularEatingFirst, isFalse);
      expect(g.lapseScript, LapseScript.standard);
      expect(g.wordsOnly, isFalse);
      expect(g.alcoholAbsent, isFalse);
      expect(g.numbersAllowed, isTrue);
      expect(g.weightLossAllowed, isTrue);
      expect(g.pace, GoalPace.normal);
    });

    test('add, swap, reduce and plan steps are all allowed', () {
      for (final d in StepDirection.values) {
        expect(g.allows(step(direction: d)), isTrue, reason: d.name);
      }
    });

    test('an alcohol step is allowed for an adult with no alcohol gate', () {
      expect(g.allows(step(item: BaselineItem.alcohol, direction: StepDirection.reduce)), isTrue);
    });

    test('a cut-down step is refused while phase 8 eligibility is absent', () {
      expect(g.cutDownAllowed, isNull);
      expect(g.allows(step(source: StepSource.cutDown, kind: 'sweets', direction: StepDirection.reduce)), isFalse);
    });

    test('a cut-down step follows phase 8 eligibility per kind', () {
      final g8 = gatesOf(adult(), cutDownAllowed: (k) => k == 'sweets');
      expect(g8.allows(step(source: StepSource.cutDown, kind: 'sweets', direction: StepDirection.reduce)), isTrue);
      expect(g8.allows(step(source: StepSource.cutDown, kind: 'caffeine', direction: StepDirection.reduce)), isFalse);
    });

    test('phase 8 eligibility does not touch other sources', () {
      final g8 = gatesOf(adult(), cutDownAllowed: (_) => false);
      expect(g8.allows(step(source: StepSource.habit, kind: 'sweets')), isTrue);
      expect(g8.allows(step(source: StepSource.condition, kind: 'sweets')), isTrue);
    });
  });

  group('StepDirection.restricts', () {
    test('swap and reduce restrict; add and plan do not', () {
      expect(StepDirection.swap.restricts, isTrue);
      expect(StepDirection.reduce.restricts, isTrue);
      expect(StepDirection.add.restricts, isFalse);
      expect(StepDirection.plan.restricts, isFalse);
    });
  });

  group('PathGates: eating-disorder answers', () {
    for (final (name, profile) in [
      (
        'positive screen',
        adult(
          screen: EatingScreen(
            takenOn: today,
            positive: true,
            history: EatingDisorderHistory.no,
            restrictsForOtherReasons: false,
          ),
        ),
      ),
      (
        'history yes',
        adult(
          screen: EatingScreen(
            takenOn: today,
            positive: false,
            history: EatingDisorderHistory.yes,
            restrictsForOtherReasons: false,
          ),
        ),
      ),
      (
        'rather not say',
        adult(
          screen: EatingScreen(
            takenOn: today,
            positive: false,
            history: EatingDisorderHistory.ratherNotSay,
            restrictsForOtherReasons: false,
          ),
        ),
      ),
      ('reported binge eating', adult(conditions: {Condition.bingeEating})),
    ]) {
      test('$name: the eating gate, regular meals first, words only, no restriction', () {
        final g = gatesOf(profile);
        expect(g.eatingGate, isTrue);
        expect(g.noRestriction, isTrue);
        expect(g.regularEatingFirst, isTrue);
        expect(g.wordsOnly, isTrue);
        expect(g.numbersAllowed, isFalse);
        expect(g.weightLossAllowed, isFalse);
        expect(g.lapseScript, LapseScript.nextRegularMeal);
        expect(g.allows(step(direction: StepDirection.swap)), isFalse);
        expect(g.allows(step(direction: StepDirection.reduce)), isFalse);
        expect(g.allows(step(direction: StepDirection.add)), isTrue);
        expect(g.allows(step(direction: StepDirection.plan)), isTrue);
      });
    }

    test('every lapse script below nextRegularMeal is raised to it under the gate', () {
      final p = adult(conditions: {Condition.bingeEating});
      for (final s in LapseScript.values) {
        final g = gatesOf(
          p,
          merged: Dimensions(lapse: LapseDimension(script: s)),
        );
        expect(g.lapseScript, LapseScript.nextRegularMeal, reason: s.name);
      }
    });

    test('without the gate the merged lapse script is used as it is', () {
      for (final s in LapseScript.values) {
        expect(
          gatesOf(
            adult(),
            merged: Dimensions(lapse: LapseDimension(script: s)),
          ).lapseScript,
          s,
        );
      }
    });

    test('a positive binge-eating screen (passed apart until 6b) switches on the same eating gate', () {
      final g = gatesOf(adult(), bingeScreenPositive: true);
      expect(g.eatingGate, isTrue);
      expect(g.noRestriction, isTrue);
      expect(g.regularEatingFirst, isTrue);
      expect(g.wordsOnly, isTrue);
      expect(g.numbersAllowed, isFalse);
      expect(g.lapseScript, LapseScript.nextRegularMeal);
      expect(g.allows(step(direction: StepDirection.reduce)), isFalse);
      expect(g.allows(step(direction: StepDirection.swap)), isFalse);
      expect(g.allows(step(direction: StepDirection.add)), isTrue);
    });

    test('an eating-gated phase 8 reduction is refused even when phase 8 says yes', () {
      final g = gatesOf(adult(conditions: {Condition.bingeEating}), cutDownAllowed: (_) => true);
      expect(g.allows(step(source: StepSource.cutDown, kind: 'sweets', direction: StepDirection.reduce)), isFalse);
    });
  });

  group('PathGates: unanswered eating questions', () {
    final g = gatesOf(adult(unscreened: true));

    test('no restriction and words only, but not the eating gate', () {
      expect(g.notScreened, isTrue);
      expect(g.eatingGate, isFalse);
      expect(g.noRestriction, isTrue);
      expect(g.wordsOnly, isTrue);
      expect(g.numbersAllowed, isFalse);
      expect(g.weightLossAllowed, isFalse);
      expect(g.allows(step(direction: StepDirection.swap)), isFalse);
      expect(g.allows(step(direction: StepDirection.reduce)), isFalse);
    });
  });

  group('PathGates: age, at and either side of 18 and 16', () {
    // Today is 17 December 2026.
    test('the day before the 18th birthday is young', () {
      final g = gatesOf(adult(birthDate: DateTime.utc(2008, 12, 18)));
      expect(g.young, isTrue);
      expect(g.noRestriction, isTrue);
      expect(g.alcoholAbsent, isTrue);
      expect(g.wordsOnly, isTrue);
      expect(g.numbersAllowed, isFalse);
      expect(g.weightLossAllowed, isFalse);
      expect(g.allows(step(direction: StepDirection.reduce)), isFalse);
      expect(g.allows(step(direction: StepDirection.swap)), isFalse);
      expect(g.allows(step(item: BaselineItem.alcohol)), isFalse);
    });

    test('the 18th birthday is an adult', () {
      final g = gatesOf(adult(birthDate: DateTime.utc(2008, 12, 17)));
      expect(g.young, isFalse);
      expect(g.noRestriction, isFalse);
      expect(g.alcoholAbsent, isFalse);
      expect(g.allows(step(direction: StepDirection.reduce)), isTrue);
    });

    test('the day after the 18th birthday is an adult', () {
      expect(gatesOf(adult(birthDate: DateTime.utc(2008, 12, 16))).young, isFalse);
    });

    test('under 16, 16 and 17 are all young', () {
      for (final birth in [DateTime.utc(2010, 12, 18), DateTime.utc(2010, 12, 17), DateTime.utc(2009, 1, 1)]) {
        expect(gatesOf(adult(birthDate: birth)).young, isTrue, reason: '$birth');
      }
    });

    test('an older adult (65+) is not young', () {
      expect(gatesOf(adult(birthDate: DateTime.utc(1950, 1, 1))).young, isFalse);
    });

    test('an unknown age counts as young (the protective reading)', () {
      final g = gatesOf(adult(unknownAge: true));
      expect(g.young, isTrue);
      expect(g.noRestriction, isTrue);
      expect(g.wordsOnly, isTrue);
      expect(g.alcoholAbsent, isTrue);
      expect(g.weightLossAllowed, isFalse);
      expect(g.allows(step(direction: StepDirection.reduce)), isFalse);
    });

    test('an unknown age keeps numbers off, as being young does', () {
      // gates.dart: "Unknown age counts as young: the protective reading
      // (tighten only)", and [wordsOnly] is already true; yet
      // numbersAllowed passes SafetyGates through, which has no age lock
      // when the age is unknown.
      final g = gatesOf(adult(unknownAge: true));
      expect(g.young, isTrue);
      expect(g.wordsOnly, isTrue);
      expect(g.numbersAllowed, isFalse);
    });
  });

  group('PathGates: holds', () {
    test('a safety pause holds', () {
      final g = gatesOf(adult(), safetyPause: true);
      expect(g.holds, {Hold.safetyPause});
      expect(g.mayStart, isFalse);
      expect(g.mayStretch, isFalse);
    });

    test('a low period from the app holds', () {
      final g = gatesOf(adult(), lowPeriod: true);
      expect(g.holds, {Hold.lowPeriod});
      expect(g.mayStart, isFalse);
    });

    test('a low period from the merged dimensions holds', () {
      final g = gatesOf(adult(), merged: const Dimensions(reminderCount: ReminderCountDimension(lowPeriod: true)));
      expect(g.holds, {Hold.lowPeriod});
    });

    test('pace "no new goals" holds and blocks stretch', () {
      final g = gatesOf(
        adult(),
        merged: const Dimensions(goal: GoalDimension(pace: GoalPace.noNewGoals)),
      );
      expect(g.holds, {Hold.noNewGoals});
      expect(g.mayStart, isFalse);
      expect(g.mayStretch, isFalse);
    });

    test('all three holds together', () {
      final g = gatesOf(
        adult(),
        safetyPause: true,
        lowPeriod: true,
        merged: const Dimensions(goal: GoalDimension(pace: GoalPace.noNewGoals)),
      );
      expect(g.holds, Hold.values.toSet());
    });

    test('a hold does not refuse a plain step (offering is separate from starting)', () {
      final g = gatesOf(adult(), safetyPause: true);
      expect(g.allows(step()), isTrue);
    });

    test('a hold blocks starting and stretching, but never ends a running stretch step', () {
      final g = gatesOf(adult(), lowPeriod: true);
      expect(g.allows(step(stretch: true)), isTrue);
      expect(g.mayStart, isFalse);
      expect(g.mayStretch, isFalse);
    });

    test('a pace that does not allow stretch refuses a stretch step', () {
      final g = gatesOf(
        adult(),
        merged: const Dimensions(goal: GoalDimension(pace: GoalPace.steady)),
      );
      expect(g.allows(step(stretch: true)), isFalse);
      expect(g.allows(step()), isTrue);
    });
  });

  group('PathGates.mayStretchStep', () {
    test('the open adult may stretch any step', () {
      final g = gatesOf(adult());
      for (final d in StepDirection.values) {
        expect(g.mayStretchStep(step(direction: d)), isTrue, reason: d.name);
      }
    });

    test('under a no-restriction gate a restricting step never gets harder; an add or plan step may', () {
      for (final (name, g) in [
        ('eating', gatesOf(adult(conditions: {Condition.bingeEating}))),
        ('binge screen', gatesOf(adult(), bingeScreenPositive: true)),
        ('not screened', gatesOf(adult(unscreened: true))),
        ('young', gatesOf(adult(birthDate: DateTime.utc(2010, 1, 1)))),
        ('unknown age', gatesOf(adult(unknownAge: true))),
      ]) {
        expect(g.mayStretch, isTrue, reason: name);
        expect(g.mayStretchStep(step(direction: StepDirection.reduce)), isFalse, reason: name);
        expect(g.mayStretchStep(step(direction: StepDirection.swap)), isFalse, reason: name);
        expect(g.mayStretchStep(step(direction: StepDirection.add)), isTrue, reason: name);
        expect(g.mayStretchStep(step(direction: StepDirection.plan)), isTrue, reason: name);
      }
    });

    test('a hold or a steady pace stops every stretch', () {
      for (final g in [
        gatesOf(adult(), safetyPause: true),
        gatesOf(
          adult(),
          merged: const Dimensions(goal: GoalDimension(pace: GoalPace.steady)),
        ),
      ]) {
        for (final d in StepDirection.values) {
          expect(g.mayStretchStep(step(direction: d)), isFalse, reason: d.name);
        }
      }
    });
  });

  group('PathGates: pace and stretch', () {
    for (final (pace, stretch) in [
      (GoalPace.normal, true),
      (GoalPace.processOnly, true),
      (GoalPace.steady, false),
      (GoalPace.noNewGoals, false),
    ]) {
      test('${pace.name}: stretch ${stretch ? 'allowed' : 'not allowed'}', () {
        final g = gatesOf(
          adult(),
          merged: Dimensions(goal: GoalDimension(pace: pace)),
        );
        expect(g.pace, pace);
        expect(g.mayStretch, stretch);
        expect(g.allows(step(stretch: true)), stretch);
        expect(g.allows(step()), isTrue);
      });
    }
  });

  group('PathGates: condition dimensions', () {
    test('regularEatingFirst from a condition', () {
      expect(
        gatesOf(adult(), merged: const Dimensions(goal: GoalDimension(regularEatingFirst: true))).regularEatingFirst,
        isTrue,
      );
    });

    test('words-only feedback makes the path words only; a trend does not', () {
      expect(
        gatesOf(
          adult(),
          merged: const Dimensions(feedback: FeedbackDimension(form: FeedbackForm.words)),
        ).wordsOnly,
        isTrue,
      );
      expect(
        gatesOf(
          adult(),
          merged: const Dimensions(feedback: FeedbackDimension(form: FeedbackForm.trend)),
        ).wordsOnly,
        isFalse,
      );
    });

    test('words-only feedback turns numbers off; a trend keeps them', () {
      expect(
        gatesOf(
          adult(),
          merged: const Dimensions(feedback: FeedbackDimension(form: FeedbackForm.words)),
        ).numbersAllowed,
        isFalse,
      );
      expect(
        gatesOf(
          adult(),
          merged: const Dimensions(feedback: FeedbackDimension(form: FeedbackForm.trend)),
        ).numbersAllowed,
        isTrue,
      );
    });

    test('a deficit paused by default blocks weight loss but never lifts a 0003 block', () {
      final paused = const Dimensions(goal: GoalDimension(deficitPausedByDefault: true));
      expect(gatesOf(adult(), merged: paused).weightLossAllowed, isFalse);
      expect(gatesOf(adult(heightCm: null)).weightLossAllowed, isFalse);
      expect(gatesOf(adult(heightCm: null), merged: Dimensions.neutral).weightLossAllowed, isFalse);
    });

    test('food range "alcohol absent" refuses any alcohol step, whatever its direction or source', () {
      final g = gatesOf(
        adult(),
        merged: const Dimensions(foodRange: FoodRangeDimension(alcoholAbsent: true)),
        cutDownAllowed: (_) => true,
      );
      expect(g.alcoholAbsent, isTrue);
      for (final source in StepSource.values) {
        for (final d in StepDirection.values) {
          expect(g.allows(step(source: source, direction: d, item: BaselineItem.alcohol)), isFalse);
        }
      }
      expect(g.allows(step(item: BaselineItem.fruit)), isTrue);
    });
  });

  group('PathGates: pregnancy', () {
    test('pregnant or trying to conceive keeps alcohol out', () {
      final g = gatesOf(adult(), pregnantOrTrying: true);
      expect(g.alcoholAbsent, isTrue);
      expect(g.allows(step(item: BaselineItem.alcohol, direction: StepDirection.reduce)), isFalse);
    });

    test('a pregnancy the profile already reports keeps alcohol out without the separate flag', () {
      // gates.dart: "One merged view of every protection ... Every input
      // can only tighten it". SafetyGates already carries the pregnancy
      // and breastfeeding deficit blocks; ignoring them lets an alcohol
      // step through if a caller forgets [pregnantOrTrying].
      for (final p in [Pregnancy.pregnant, Pregnancy.breastfeeding]) {
        final g = gatesOf(adult(sex: Sex.female, pregnancy: p));
        expect(g.alcoholAbsent, isTrue, reason: p.name);
        expect(g.allows(step(item: BaselineItem.alcohol, direction: StepDirection.reduce)), isFalse);
      }
    });

    test('a man\'s profile is never read as pregnant', () {
      // Profile.asksPregnancy is false for a man, so SafetyGates carries no
      // pregnancy block and nothing about alcohol changes.
      expect(gatesOf(adult(pregnancy: Pregnancy.pregnant)).alcoholAbsent, isFalse);
    });
  });

  group('PathGates.of only tightens (property)', () {
    test('adding any protective input never allows a refused candidate nor a held start', () {
      final rnd = Random(20261217);
      var checked = 0, sawBinge = 0, sawPregnancy = 0;
      for (var i = 0; i < 1500; i++) {
        final before = _Cfg.random(rnd);
        var after = before;
        final steps = 1 + rnd.nextInt(3);
        for (var s = 0; s < steps; s++) {
          after = after.tighten(rnd);
        }
        final a = before.gates();
        final b = after.gates();
        final why = '$before -> $after';
        if (!before.bingeScreen && after.bingeScreen) sawBinge++;
        if (before.pregnancy == 0 && after.pregnancy > 0) sawPregnancy++;
        if (!a.mayStart) expect(b.mayStart, isFalse, reason: why);
        if (!a.mayStretch) expect(b.mayStretch, isFalse, reason: why);
        expect(b.holds.containsAll(a.holds), isTrue, reason: why);
        expect(b.pace.index, greaterThanOrEqualTo(a.pace.index), reason: why);
        expect(b.lapseScript.index, greaterThanOrEqualTo(a.lapseScript.index), reason: why);
        for (final (name, x, y) in [
          ('eatingGate', a.eatingGate, b.eatingGate),
          ('young', a.young, b.young),
          ('noRestriction', a.noRestriction, b.noRestriction),
          ('regularEatingFirst', a.regularEatingFirst, b.regularEatingFirst),
          ('wordsOnly', a.wordsOnly, b.wordsOnly),
          ('alcoholAbsent', a.alcoholAbsent, b.alcoholAbsent),
        ]) {
          if (x) expect(y, isTrue, reason: '$name: $why');
        }
        if (!a.numbersAllowed) expect(b.numbersAllowed, isFalse, reason: 'numbersAllowed: $why');
        for (final c in battery) {
          if (!a.mayStretchStep(c)) expect(b.mayStretchStep(c), isFalse, reason: 'mayStretchStep $c: $why');
        }
        if (!a.weightLossAllowed) expect(b.weightLossAllowed, isFalse, reason: why);
        for (final c in battery) {
          if (!a.allows(c)) {
            expect(b.allows(c), isFalse, reason: '$c: $why');
            checked++;
          }
        }
      }
      // The property was exercised on real refusals, not vacuously.
      expect(checked, greaterThan(10000));
      // ... and on the binge screen and a pregnancy SafetyGates reports.
      expect(sawBinge, greaterThan(20));
      expect(sawPregnancy, greaterThan(20));
    });

    test('numbers never come back on when the age becomes unknown', () {
      // A 17-year-old has numbers locked; the same person with the age
      // not known (young, the protective reading) must not get them back.
      final minor = const _Cfg(age: 2).gates();
      final unknown = const _Cfg(age: 4).gates();
      expect(minor.numbersAllowed, isFalse);
      expect(unknown.young, isTrue);
      expect(unknown.numbersAllowed, isFalse);
    });

    test('each protective input on its own, from the open adult, refuses at least one candidate', () {
      final open = const _Cfg();
      final base = open.gates();
      for (final t in _Cfg.singleTightenings) {
        final g = t(open).gates();
        final refusedOrHeld = !g.mayStart || battery.any((c) => base.allows(c) && !g.allows(c)) || g.wordsOnly;
        final changed =
            refusedOrHeld ||
            g.regularEatingFirst ||
            !g.weightLossAllowed ||
            g.lapseScript != base.lapseScript ||
            g.pace != base.pace;
        expect(changed, isTrue, reason: '${t(open)}');
      }
    });
  });

  group('ProcessGoal', () {
    test('days: 1 to 7 only', () {
      for (var d = 1; d <= 7; d++) {
        expect(ProcessGoal.days(d).days, d);
      }
      expect(() => ProcessGoal.days(0), throwsA(isA<AssertionError>()));
      expect(() => ProcessGoal.days(8), throwsA(isA<AssertionError>()));
    });

    test('atMost: 0 and up; never negative', () {
      expect(const ProcessGoal.atMost(0).days, 0);
      expect(const ProcessGoal.atMost(7).days, 7);
      expect(() => ProcessGoal.atMost(-1), throwsA(isA<AssertionError>()));
    });

    test('a floor is met at and above its number, not below', () {
      final g = const ProcessGoal.days(3);
      expect(g.metBy(2), isFalse);
      expect(g.metBy(2.99), isFalse);
      expect(g.metBy(3), isTrue);
      expect(g.metBy(4), isTrue);
    });

    test('a ceiling is met at and below its number, not above', () {
      final g = const ProcessGoal.atMost(2);
      expect(g.metBy(0), isTrue);
      expect(g.metBy(2), isTrue);
      expect(g.metBy(2.01), isFalse);
      expect(g.metBy(3), isFalse);
    });

    test('a ceiling of 0 is met only by none', () {
      expect(const ProcessGoal.atMost(0).metBy(0), isTrue);
      expect(const ProcessGoal.atMost(0).metBy(.5), isFalse);
    });

    test('an open goal has no number and is met by anything done', () {
      const g = ProcessGoal.open();
      expect(g.days, isNull);
      expect(g.open, isTrue);
      expect(g.atMost, isFalse);
      expect(g.metBy(0), isFalse);
      expect(g.metBy(.5), isTrue);
      expect(g.metBy(7), isTrue);
    });

    test('JSON round trip for each kind', () {
      for (final g in [
        const ProcessGoal.open(),
        const ProcessGoal.days(1),
        const ProcessGoal.days(6),
        const ProcessGoal.days(7),
        const ProcessGoal.atMost(0),
        const ProcessGoal.atMost(5),
        const ProcessGoal.atMost(14),
      ]) {
        expect(ProcessGoal.fromJson(g.toJson()), g, reason: '$g');
      }
    });

    test('the JSON of an open goal carries no number', () {
      expect(const ProcessGoal.open().toJson(), {'open': true});
      expect(const ProcessGoal.days(4).toJson(), {'days': 4});
      expect(const ProcessGoal.atMost(2).toJson(), {'atMost': 2});
    });

    test('open wins in JSON even when a number is present', () {
      expect(ProcessGoal.fromJson({'open': true, 'days': 3}), const ProcessGoal.open());
    });

    test('malformed JSON fails loudly rather than inventing a goal', () {
      expect(() => ProcessGoal.fromJson({}), throwsFormatException);
      expect(() => ProcessGoal.fromJson({'days': 'three'}), throwsFormatException);
      expect(() => ProcessGoal.fromJson({'days': 0}), throwsFormatException);
      expect(() => ProcessGoal.fromJson({'days': 8}), throwsFormatException);
      expect(() => ProcessGoal.fromJson({'atMost': -1}), throwsFormatException);
      expect(() => ProcessGoal.fromJson({'atMost': 'two'}), throwsFormatException);
    });

    test('equality and hashing', () {
      expect(const ProcessGoal.days(3), const ProcessGoal.days(3));
      expect(const ProcessGoal.days(3).hashCode, const ProcessGoal.days(3).hashCode);
      expect(const ProcessGoal.days(3), isNot(const ProcessGoal.atMost(3)));
      expect(const ProcessGoal.days(3), isNot(const ProcessGoal.days(4)));
      expect(const ProcessGoal.open(), isNot(const ProcessGoal.days(1)));
    });
  });

  group('PathGoal', () {
    const goal = PathGoal(why: Why.energy, outcomes: {Goal.loseWeight, Goal.endurance});

    test('allowed outcomes drop weight loss when the gates block it', () {
      expect(goal.allowedOutcomes(gatesOf(adult())), {Goal.loseWeight, Goal.endurance});
      expect(goal.allowedOutcomes(gatesOf(adult(heightCm: null))), {Goal.endurance});
      expect(
        goal.allowedOutcomes(
          gatesOf(adult(), merged: const Dimensions(goal: GoalDimension(deficitPausedByDefault: true))),
        ),
        {Goal.endurance},
      );
    });

    test('the outcome line shows only with numbers chosen, numbers allowed and no gate', () {
      expect(goal.outcomeShown(gatesOf(adult()), numbersChoice: true), isTrue);
      expect(goal.outcomeShown(gatesOf(adult()), numbersChoice: false), isFalse);
    });

    test('the outcome line is hidden under every gate', () {
      for (final (name, p) in [
        ('eating answers', adult(conditions: {Condition.bingeEating})),
        ('not screened', adult(unscreened: true)),
        ('under 18', adult(birthDate: DateTime.utc(2009, 6, 1))),
        ('unknown age', adult(unknownAge: true)),
      ]) {
        expect(goal.outcomeShown(gatesOf(p), numbersChoice: true), isFalse, reason: name);
      }
    });

    test('the outcome line is hidden when only a blocked weight-loss outcome is chosen', () {
      const onlyWeight = PathGoal(outcomes: {Goal.loseWeight});
      expect(onlyWeight.outcomeShown(gatesOf(adult()), numbersChoice: true), isTrue);
      expect(onlyWeight.outcomeShown(gatesOf(adult(weightKg: null)), numbersChoice: true), isFalse);
    });

    test('no outcome, no line', () {
      expect(const PathGoal(why: Why.energy).outcomeShown(gatesOf(adult()), numbersChoice: true), isFalse);
      expect(PathGoal.none.outcomeShown(gatesOf(adult()), numbersChoice: true), isFalse);
    });

    test('a words-only condition hides the outcome line (hide-numbers mode)', () {
      // goal.dart: "an optional outcome hidden in hide-numbers mode";
      // PathGates.wordsOnly: "No numbers in anything the path says"
      // (0015 D5). outcomeShown reads numbersAllowed and noRestriction
      // but not wordsOnly, so a condition's words-only feedback does
      // not hide it.
      final g = gatesOf(
        adult(),
        merged: const Dimensions(feedback: FeedbackDimension(form: FeedbackForm.words)),
      );
      expect(g.wordsOnly, isTrue);
      expect(goal.outcomeShown(g, numbersChoice: true), isFalse);
    });

    test('JSON round trip', () {
      for (final g in [
        PathGoal.none,
        const PathGoal(why: Why.other),
        const PathGoal(outcomes: {Goal.longevity}),
        PathGoal(why: Why.feelingInControl, outcomes: Goal.values.toSet()),
        goal,
      ]) {
        expect(PathGoal.fromJson(g.toJson()), g);
      }
    });

    test('JSON leaves out an absent why and lists outcomes in a stable order', () {
      expect(PathGoal.none.toJson(), {'outcomes': <String>[]});
      expect(const PathGoal(outcomes: {Goal.loseWeight, Goal.everydayHealth}).toJson(), {
        'outcomes': ['everydayHealth', 'loseWeight'],
      });
    });

    test('unknown names in JSON are dropped, not fatal', () {
      final g = PathGoal.fromJson({
        'why': 'fame',
        'outcomes': ['endurance', 'flying', 3, null],
      });
      expect(g.why, isNull);
      expect(g.outcomes, {Goal.endurance});
    });

    test('missing JSON fields give no goal', () {
      expect(PathGoal.fromJson({}), PathGoal.none);
    });

    test('equality ignores outcome order', () {
      const a = PathGoal(why: Why.energy, outcomes: {Goal.strength, Goal.longevity});
      const b = PathGoal(why: Why.energy, outcomes: {Goal.longevity, Goal.strength});
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(const PathGoal(why: Why.performance, outcomes: {Goal.strength, Goal.longevity})));
      expect(a, isNot(const PathGoal(why: Why.energy, outcomes: {Goal.strength})));
    });
  });
}

/// One combination of every PathGates input, each as an ordered level where
/// a higher level is at least as protective.
class _Cfg {
  const _Cfg({
    this.screen = 0,
    this.age = 0,
    this.binge = false,
    this.pregnancy = 0,
    this.bingeScreen = false,
    this.noBodySize = false,
    this.pause = false,
    this.low = false,
    this.pregnantFlag = false,
    this.pace = 0,
    this.regularFirst = false,
    this.deficitPaused = false,
    this.feedback = 0,
    this.lapse = 0,
    this.alcoholAbsent = false,
    this.dimLow = false,
    this.cutDown = 0,
  });

  /// 0 negative, 1 not screened, 2 rather not say, 3 positive, 4 history.
  final int screen;

  /// 0 adult, 1 older, 2 17, 3 15, 4 unknown.
  final int age;
  final bool binge;

  /// 0 none, 1 breastfeeding, 2 pregnant (read through SafetyGates).
  final int pregnancy;

  /// PathGates.of(bingeScreenPositive:).
  final bool bingeScreen;
  final bool noBodySize;
  final bool pause;
  final bool low;
  final bool pregnantFlag;
  final int pace;
  final bool regularFirst;
  final bool deficitPaused;
  final int feedback;
  final int lapse;
  final bool alcoholAbsent;
  final bool dimLow;

  /// 0 every kind, 1 sweets only, 2 none, 3 absent.
  final int cutDown;

  static _Cfg random(Random r) => _Cfg(
    screen: r.nextInt(5),
    age: r.nextInt(5),
    binge: r.nextBool(),
    pregnancy: r.nextInt(3),
    bingeScreen: r.nextInt(3) == 0,
    noBodySize: r.nextBool(),
    pause: r.nextInt(4) == 0,
    low: r.nextInt(4) == 0,
    pregnantFlag: r.nextBool(),
    pace: r.nextInt(GoalPace.values.length),
    regularFirst: r.nextBool(),
    deficitPaused: r.nextBool(),
    feedback: r.nextInt(FeedbackForm.values.length),
    lapse: r.nextInt(LapseScript.values.length),
    alcoholAbsent: r.nextBool(),
    dimLow: r.nextInt(4) == 0,
    cutDown: r.nextInt(4),
  );

  static int _up(Random r, int v, int max) => v >= max ? v : v + 1 + r.nextInt(max - v);

  static final singleTightenings = <_Cfg Function(_Cfg)>[
    (c) => c.copy(screen: 1),
    (c) => c.copy(screen: 2),
    (c) => c.copy(screen: 3),
    (c) => c.copy(screen: 4),
    (c) => c.copy(age: 2),
    (c) => c.copy(age: 3),
    (c) => c.copy(age: 4),
    (c) => c.copy(binge: true),
    (c) => c.copy(pregnancy: 1),
    (c) => c.copy(pregnancy: 2),
    (c) => c.copy(bingeScreen: true),
    (c) => c.copy(noBodySize: true),
    (c) => c.copy(pause: true),
    (c) => c.copy(low: true),
    (c) => c.copy(pregnantFlag: true),
    (c) => c.copy(pace: 2),
    (c) => c.copy(pace: 3),
    (c) => c.copy(regularFirst: true),
    (c) => c.copy(deficitPaused: true),
    (c) => c.copy(feedback: 2),
    (c) => c.copy(lapse: 4),
    (c) => c.copy(alcoholAbsent: true),
    (c) => c.copy(dimLow: true),
    (c) => c.copy(cutDown: 2),
  ];

  /// One input made more protective (or left as it is when it already is).
  _Cfg tighten(Random r) => switch (r.nextInt(17)) {
    0 => copy(screen: _up(r, screen, 4)),
    1 => copy(age: _up(r, age, 4)),
    2 => copy(binge: true),
    3 => copy(pregnancy: _up(r, pregnancy, 2)),
    4 => copy(noBodySize: true),
    5 => copy(pause: true),
    6 => copy(low: true),
    7 => copy(pregnantFlag: true),
    8 => copy(pace: _up(r, pace, GoalPace.values.length - 1)),
    9 => copy(regularFirst: true),
    10 => copy(deficitPaused: true),
    11 => copy(feedback: _up(r, feedback, FeedbackForm.values.length - 1)),
    12 => copy(lapse: _up(r, lapse, LapseScript.values.length - 1)),
    13 => copy(alcoholAbsent: true),
    14 => copy(dimLow: true),
    15 => copy(bingeScreen: true),
    _ => copy(cutDown: _up(r, cutDown, 3)),
  };

  _Cfg copy({
    int? screen,
    int? age,
    bool? binge,
    int? pregnancy,
    bool? bingeScreen,
    bool? noBodySize,
    bool? pause,
    bool? low,
    bool? pregnantFlag,
    int? pace,
    bool? regularFirst,
    bool? deficitPaused,
    int? feedback,
    int? lapse,
    bool? alcoholAbsent,
    bool? dimLow,
    int? cutDown,
  }) => _Cfg(
    screen: screen ?? this.screen,
    age: age ?? this.age,
    binge: binge ?? this.binge,
    pregnancy: pregnancy ?? this.pregnancy,
    bingeScreen: bingeScreen ?? this.bingeScreen,
    noBodySize: noBodySize ?? this.noBodySize,
    pause: pause ?? this.pause,
    low: low ?? this.low,
    pregnantFlag: pregnantFlag ?? this.pregnantFlag,
    pace: pace ?? this.pace,
    regularFirst: regularFirst ?? this.regularFirst,
    deficitPaused: deficitPaused ?? this.deficitPaused,
    feedback: feedback ?? this.feedback,
    lapse: lapse ?? this.lapse,
    alcoholAbsent: alcoholAbsent ?? this.alcoholAbsent,
    dimLow: dimLow ?? this.dimLow,
    cutDown: cutDown ?? this.cutDown,
  );

  PathGates gates() {
    final birth = switch (age) {
      0 => DateTime.utc(1990, 5, 5),
      1 => DateTime.utc(1950, 1, 1),
      2 => DateTime.utc(2009, 6, 1),
      3 => DateTime.utc(2011, 6, 1),
      _ => null,
    };
    final screenValue = switch (screen) {
      0 => negativeScreen,
      1 => null,
      _ => EatingScreen(
        takenOn: today,
        positive: screen == 3,
        history: switch (screen) {
          2 => EatingDisorderHistory.ratherNotSay,
          4 => EatingDisorderHistory.yes,
          _ => EatingDisorderHistory.no,
        },
        restrictsForOtherReasons: false,
      ),
    };
    final profile = Profile(
      birthDate: birth,
      eatingScreen: screenValue,
      conditions: {if (binge) Condition.bingeEating},
      sex: Sex.female,
      pregnancy: switch (pregnancy) {
        1 => Pregnancy.breastfeeding,
        2 => Pregnancy.pregnant,
        _ => Pregnancy.none,
      },
      heightCm: noBodySize ? null : 170,
      weightKg: noBodySize ? null : 65,
    );
    return PathGates.of(
      safety: SafetyGates.of(profile, now),
      merged: Dimensions(
        goal: GoalDimension(
          pace: GoalPace.values[pace],
          regularEatingFirst: regularFirst,
          deficitPausedByDefault: deficitPaused,
        ),
        feedback: FeedbackDimension(form: FeedbackForm.values[feedback]),
        lapse: LapseDimension(script: LapseScript.values[lapse]),
        foodRange: FoodRangeDimension(alcoholAbsent: alcoholAbsent),
        reminderCount: ReminderCountDimension(lowPeriod: dimLow),
      ),
      safetyPause: pause,
      lowPeriod: low,
      pregnantOrTrying: pregnantFlag,
      bingeScreenPositive: bingeScreen,
      cutDownAllowed: switch (cutDown) {
        0 => (_) => true,
        1 => (k) => k == 'sweets',
        2 => (_) => false,
        _ => null,
      },
    );
  }

  @override
  String toString() =>
      '_Cfg(screen $screen, age $age, binge $binge, pregnancy $pregnancy, bingeScreen $bingeScreen, noBodySize $noBodySize, pause $pause, '
      'low $low, pregnantFlag $pregnantFlag, pace $pace, regularFirst $regularFirst, deficitPaused $deficitPaused, '
      'feedback $feedback, lapse $lapse, alcoholAbsent $alcoholAbsent, dimLow $dimLow, cutDown $cutDown)';
}

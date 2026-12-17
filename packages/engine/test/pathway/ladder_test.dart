// The step ladder (ladder.dart), written from its doc comments and
// docs/phases/phase-10-spine.md Done criterion 6: 5 to 8 rungs from
// baseline, goal, gates and extra candidates, ranked impact × ease;
// regular meals first when a condition or the gate asks; no reduction or
// restriction rung under the eating-disorder gate or under 18; confidence
// below 7 gives a smaller step.
import 'dart:math' as math;

import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Thursday 17 December 2026.
final today = DateTime.utc(2026, 12, 17);

/// The device clock at noon that Thursday: SafetyGates.of takes a clock
/// time and reads the local date from it.
final now = DateTime(2026, 12, 17, 12);

PathGates gatesFor({
  bool eating = false,
  bool unscreened = false,
  DateTime? birthDate,
  Dimensions merged = Dimensions.neutral,
  bool safetyPause = false,
  bool Function(String kind)? cutDownAllowed,
  bool noBodySize = false,
}) => PathGates.of(
  safety: SafetyGates.of(
    Profile(
      birthDate: birthDate ?? DateTime.utc(1990, 5, 5),
      sex: Sex.male,
      heightCm: noBodySize ? null : 175,
      weightKg: noBodySize ? null : 70,
      conditions: {if (eating) Condition.bingeEating},
      eatingScreen: unscreened
          ? null
          : EatingScreen(
              takenOn: today,
              positive: false,
              history: EatingDisorderHistory.no,
              restrictsForOtherReasons: false,
            ),
    ),
    now,
    bingeScreen: BingeScreen.negative,
  ),
  merged: merged,
  safetyPause: safetyPause,
  cutDownAllowed: cutDownAllowed,
);

final open = gatesFor();

Baseline baselineOf(Map<BaselineItem, int> days, {MainMealAnswer? mainMeal}) => Baseline(
  items: {for (final e in days.entries) e.key: Estimate(Days.exactly(e.value), EstimateSource.asked)},
  loggedDays: 0,
  mainMeal: mainMeal,
);

/// A person with room to move on almost everything.
final typical = baselineOf({
  BaselineItem.breakfast: 1,
  BaselineItem.fruit: 2,
  BaselineItem.vegetables: 3,
  BaselineItem.sugaryDrinks: 4,
  BaselineItem.sweets: 4,
  BaselineItem.lateSnacks: 3,
  BaselineItem.homeCookedMains: 2,
}, mainMeal: MainMealAnswer.both);

List<StepCandidate> ladder(
  Baseline b, {
  PathGates? gates,
  Set<Goal> goals = const {Goal.everydayHealth},
  Iterable<StepCandidate> extra = const [],
  Set<String> done = const {},
  int stepsClimbed = 0,
  bool regularMealsClimbed = false,
}) => buildLadder(
  baseline: b,
  goals: goals,
  gates: gates ?? open,
  extra: extra,
  done: done,
  stepsClimbed: stepsClimbed,
  regularMealsClimbed: regularMealsClimbed,
);

Set<String> idsOf(Iterable<StepCandidate> l) => {for (final c in l) c.id};

/// All generic rungs, without the cap.
List<StepCandidate> uncapped(Baseline b, {PathGates? gates, int stepsClimbed = 0}) =>
    ladder(b, gates: gates, stepsClimbed: stepsClimbed, done: const {});

StepCandidate cand(
  String id, {
  StepDirection direction = StepDirection.add,
  double impact = .5,
  double ease = .5,
  int? baselineDays,
  int? targetDays,
  BaselineItem? item,
}) => StepCandidate(
  id: id,
  source: StepSource.condition,
  kind: id.split(':').last,
  direction: direction,
  impact: impact,
  ease: ease,
  baselineDays: baselineDays,
  targetDays: targetDays,
  item: item,
);

void main() {
  group('constants', () {
    test('at most 8 rungs, 3 offered at once', () {
      expect(ladderMaxRungs, 8);
      expect(offersAtOnce, 3);
    });
  });

  group('suggestedDays: one above, at least 1, never above 6', () {
    for (final (base, want) in [(0, 1), (1, 2), (4, 5), (5, 6), (6, 6), (7, 6)]) {
      test('$base -> $want', () => expect(suggestedDays(base), want));
    }

    test('never above 6 of 7 for any baseline', () {
      for (var b = 0; b <= 7; b++) {
        expect(suggestedDays(b), inInclusiveRange(1, 6));
      }
    });
  });

  group('firstReductionTarget: about a quarter less, at least 1 less, never below 1', () {
    for (final (usual, want) in [(4, 3), (6, 4), (7, 5), (8, 6), (21, 16), (28, 21)]) {
      test('$usual -> $want', () => expect(firstReductionTarget(usual), want));
    }

    test('the step is capped at 7 a week (one a day)', () {
      expect(firstReductionTarget(40), 33);
    });

    test('always at least 1 less than a usual of 2 or more', () {
      for (var u = 2; u <= 40; u++) {
        expect(firstReductionTarget(u), lessThanOrEqualTo(u - 1), reason: '$u');
        expect(firstReductionTarget(u), greaterThanOrEqualTo(1), reason: '$u');
      }
    });

    test('mirrors phase 8 firstWeeklyTarget at the bottom: a usual of 1 suggests 1, never 0', () {
      // ladder.dart says it "Mirrors phase 8's firstWeeklyTarget
      // (progress.dart) so a cut-down step reads the same before and
      // after the phase 8 merge". Phase 8 (origin/claude/phase-8-habits,
      // progress.dart:81) is max(1, usual - weeklyStep(usual)) and H S2
      // says "the lowest suggested goal is 1 a week".
      expect(firstReductionTarget(1), 1);
      expect(firstReductionTarget(0), 1);
    });

    test('matches phase 8 firstWeeklyTarget for every usual 0 to 30', () {
      // Phase 8 progress.dart: max(1, usual - weeklyStep(usual)), with
      // weeklyStep = clamp(round(usual / 4), 1, 7).
      int phase8(int usual) => math.max(1, usual - (usual / 4).round().clamp(1, 7));
      for (var u = 0; u <= 30; u++) {
        expect(firstReductionTarget(u), phase8(u), reason: 'usual $u');
      }
      // A few by hand, so the formula above is not only checked against itself.
      for (final (usual, want) in [(0, 1), (1, 1), (2, 1), (3, 2), (5, 4), (10, 7), (30, 23)]) {
        expect(firstReductionTarget(usual), want, reason: 'usual $usual');
      }
    });
  });

  group('swapDays: about a quarter, at least 1', () {
    for (final (usual, want) in [(0, 1), (1, 1), (2, 1), (4, 1), (6, 2), (7, 2)]) {
      test('$usual -> $want', () => expect(swapDays(usual), want));
    }
  });

  group('cookingSessionsFor (0013 Q3)', () {
    for (final (base, want) in [(0, 2), (1, 2), (2, 3), (4, 5), (5, 6), (6, 6), (7, 6)]) {
      test('$base evenings -> $want', () => expect(cookingSessionsFor(base), want));
    }

    test('unknown gives the default, which the caller may set', () {
      expect(cookingSessionsFor(null), 3);
      expect(cookingSessionsFor(null, defaultSessions: 4), 4);
    });
  });

  group('easeOf', () {
    test('one step is easiest; no change counts as easy too', () {
      expect(easeOf(baseline: 2, target: 3), closeTo(1, 1e-9));
      expect(easeOf(baseline: 2, target: 2), closeTo(1, 1e-9));
    });

    test('bigger jumps are harder, either way, never below .3', () {
      expect(easeOf(baseline: 1, target: 3), closeTo(.9, 1e-9));
      expect(easeOf(baseline: 1, target: 4), closeTo(.8, 1e-9));
      expect(easeOf(baseline: 4, target: 1), closeTo(.8, 1e-9));
      expect(easeOf(baseline: 0, target: 7), closeTo(.4, 1e-9));
      expect(easeOf(baseline: 0, target: 9), closeTo(.3, 1e-9));
      expect(easeOf(baseline: 0, target: 30), closeTo(.3, 1e-9));
    });

    test('unknown baseline or target gives a middle ease', () {
      expect(easeOf(baseline: null, target: 3), .6);
      expect(easeOf(baseline: 3, target: null), .6);
    });
  });

  group('impactOf', () {
    test('an unknown kind gets the middle impact', () {
      expect(impactOf('nope', {Goal.longevity}), .5);
    });

    test('no goal counts as everyday health', () {
      expect(impactOf('vegetablesAtMeals', {}), impactOf('vegetablesAtMeals', {Goal.everydayHealth}));
    });

    test('the highest over the goals', () {
      expect(impactOf('vegetablesAtMeals', {Goal.strength, Goal.longevity}), .9);
      expect(impactOf('regularMeals', {Goal.longevity, Goal.endurance}), .8);
    });

    test('every impact is within 0–1', () {
      for (final k in [...HabitStep.values.map((h) => h.name), ...PlanStep.values.map((p) => p.name)]) {
        for (final g in Goal.values) {
          expect(impactOf(k, {g}), inInclusiveRange(0, 1), reason: '$k ${g.name}');
        }
      }
    });
  });

  group('StepCandidate', () {
    test('score is impact × ease', () {
      expect(cand('c:a', impact: .8, ease: .5).score, closeTo(.4, 1e-9));
    });

    test('impact and ease must be within 0–1', () {
      expect(() => cand('c:a', impact: 1.1), throwsA(isA<AssertionError>()));
      expect(() => cand('c:a', impact: -.1), throwsA(isA<AssertionError>()));
      expect(() => cand('c:a', ease: 1.01), throwsA(isA<AssertionError>()));
      expect(() => cand('c:a', ease: -.01), throwsA(isA<AssertionError>()));
      expect(cand('c:a', impact: 0, ease: 1).score, 0);
      expect(cand('c:a', impact: 1, ease: 0).score, 0);
    });

    test('copyWith changes only what it is given; equality covers every field', () {
      final a = cand('c:a', targetDays: 3, baselineDays: 2, item: BaselineItem.fruit);
      expect(a.copyWith(), a);
      expect(a.copyWith().hashCode, a.hashCode);
      final b = a.copyWith(targetDays: 2);
      expect(b.targetDays, 2);
      expect(b.ease, a.ease);
      expect(b, isNot(a));
      expect(a.copyWith(ease: .9).ease, .9);
      expect(a.copyWith(ease: .9).targetDays, 3);
    });
  });

  group('buildLadder: which generic rungs, at and either side of each threshold', () {
    Set<String> rungs(Map<BaselineItem, int> days, {MainMealAnswer? mainMeal, int stepsClimbed = 0}) =>
        idsOf(uncapped(baselineOf(days, mainMeal: mainMeal), stepsClimbed: stepsClimbed));

    test('regular meals when breakfast is below 3 days', () {
      expect(rungs({BaselineItem.breakfast: 2}), contains('habit:regularMeals'));
      expect(rungs({BaselineItem.breakfast: 3}), isNot(contains('habit:regularMeals')));
      expect(rungs({BaselineItem.breakfast: 4}), isNot(contains('habit:regularMeals')));
    });

    test('a home breakfast below 5 days, one day above', () {
      final at4 = uncapped(baselineOf({BaselineItem.breakfast: 4}));
      expect(at4.singleWhere((c) => c.id == 'habit:homeBreakfast').targetDays, 5);
      expect(rungs({BaselineItem.breakfast: 5}), isNot(contains('habit:homeBreakfast')));
      expect(rungs({BaselineItem.breakfast: 6}), isNot(contains('habit:homeBreakfast')));
    });

    test('fruit and vegetables below 5 days, one day above', () {
      for (final (item, id) in [
        (BaselineItem.fruit, 'habit:fruitDaily'),
        (BaselineItem.vegetables, 'habit:vegetablesAtMeals'),
      ]) {
        final at4 = uncapped(baselineOf({item: 4})).singleWhere((c) => c.id == id);
        expect(at4.targetDays, 5);
        expect(at4.baselineDays, 4);
        expect(at4.item, item);
        expect(at4.direction, StepDirection.add);
        expect(rungs({item: 5}), isNot(contains(id)));
        expect(uncapped(baselineOf({item: 0})).singleWhere((c) => c.id == id).targetDays, 1);
      }
    });

    test('water for a sweet drink from 1 day a week', () {
      expect(rungs({BaselineItem.sugaryDrinks: 0}), isNot(contains('habit:waterForSweetDrink')));
      final at1 = uncapped(baselineOf({BaselineItem.sugaryDrinks: 1})).singleWhere((c) => c.id.contains('water'));
      expect(at1.direction, StepDirection.swap);
      expect(at1.targetDays, 1);
      final at7 = uncapped(baselineOf({BaselineItem.sugaryDrinks: 7})).singleWhere((c) => c.id.contains('water'));
      expect(at7.targetDays, swapDays(7));
    });

    test('fruit-first dessert and default snacks from 3 days of sweets', () {
      expect(rungs({BaselineItem.sweets: 2}), isNot(contains('habit:fruitFirstDessert')));
      expect(rungs({BaselineItem.sweets: 2}), isNot(contains('planLoad:defaultSnacks')));
      expect(rungs({BaselineItem.sweets: 3}), containsAll(['habit:fruitFirstDessert', 'planLoad:defaultSnacks']));
    });

    test('a planned evening snack from 3 late evenings', () {
      expect(rungs({BaselineItem.lateSnacks: 2}), isNot(contains('habit:plannedEveningSnack')));
      final at3 = uncapped(baselineOf({BaselineItem.lateSnacks: 3})).singleWhere((c) => c.id.contains('Evening'));
      expect(at3.direction, StepDirection.add);
    });

    test('one more cooking evening below 6, from the 0013 Q3 stepper', () {
      StepCandidate cooking(int? days) =>
          uncapped(baselineOf({BaselineItem.homeCookedMains: ?days})).singleWhere((c) => c.id == 'planLoad:cooking');
      expect(cooking(null).targetDays, 3);
      expect(cooking(0).targetDays, 2);
      expect(cooking(1).targetDays, 2);
      expect(cooking(2).targetDays, 3);
      expect(cooking(5).targetDays, 6);
      expect(cooking(5).direction, StepDirection.plan);
      expect(rungs({BaselineItem.homeCookedMains: 6}), isNot(contains('planLoad:cooking')));
      expect(rungs({BaselineItem.homeCookedMains: 7}), isNot(contains('planLoad:cooking')));
    });

    test('lunch too only when both main meals, as a stretch', () {
      expect(rungs({}, mainMeal: MainMealAnswer.dinner), isNot(contains('planLoad:lunchToo')));
      final both = uncapped(baselineOf({}, mainMeal: MainMealAnswer.both)).singleWhere((c) => c.id.contains('lunch'));
      expect(both.stretch, isTrue);
    });

    test('whole days only after a first step is climbed, as a stretch (0013 Q2)', () {
      expect(rungs({}, stepsClimbed: 0), isNot(contains('planLoad:wholeDays')));
      final after = uncapped(baselineOf({}), stepsClimbed: 1).singleWhere((c) => c.id.contains('whole'));
      expect(after.stretch, isTrue);
    });

    test('an unknown baseline offers the food-quality adds with an open goal, and one more cooking evening', () {
      final l = ladder(Baseline.unknown);
      expect(idsOf(l), {'planLoad:cooking', 'habit:homeBreakfast', 'habit:fruitDaily', 'habit:vegetablesAtMeals'});
      for (final c in l.where((c) => c.source == StepSource.habit)) {
        expect(c.baselineDays, isNull, reason: '$c');
        expect(c.targetDays, isNull, reason: '$c');
        expect(c.direction, StepDirection.add, reason: '$c');
      }
    });

    test('a known item at 5 or more leaves its add out; an unknown one keeps it open', () {
      final l = uncapped(baselineOf({BaselineItem.fruit: 5}));
      expect(idsOf(l), isNot(contains('habit:fruitDaily')));
      expect(l.singleWhere((c) => c.id == 'habit:vegetablesAtMeals').targetDays, isNull);
    });

    test('ids carry their source', () {
      for (final c in uncapped(typical, stepsClimbed: 1)) {
        expect(c.id, '${c.source.name}:${c.kind}');
      }
    });
  });

  group('buildLadder: ranking and size', () {
    test('a typical baseline gives 5 to 8 rungs', () {
      expect(ladder(typical).length, inInclusiveRange(5, ladderMaxRungs));
    });

    test('never more than 8 rungs however many candidates', () {
      final extra = [for (var i = 0; i < 20; i++) cand('condition:c$i', impact: .9, ease: .9)];
      expect(ladder(typical, extra: extra, stepsClimbed: 1), hasLength(ladderMaxRungs));
    });

    test('best impact × ease first; ties by id', () {
      final l = ladder(typical);
      for (var i = 1; i < l.length; i++) {
        final a = l[i - 1], b = l[i];
        expect(a.score >= b.score, isTrue, reason: '$a before $b');
        if (a.score == b.score) expect(a.id.compareTo(b.id) < 0, isTrue);
      }
      final tie = ladder(Baseline.unknown, extra: [cand('condition:b'), cand('condition:a')]);
      expect(tie.map((c) => c.id).where((id) => id.startsWith('condition')), ['condition:a', 'condition:b']);
    });

    test('the cap keeps the best: nothing left out scores above anything kept', () {
      final all = uncapped(typical, stepsClimbed: 1);
      final kept = ladder(typical, stepsClimbed: 1);
      final left = all.where((c) => !idsOf(kept).contains(c.id));
      final worstKept = kept.map((c) => c.score).reduce((a, b) => a < b ? a : b);
      for (final c in left) {
        expect(c.score, lessThanOrEqualTo(worstKept));
      }
    });

    test('done and active steps are left out', () {
      final l = ladder(typical, done: {'habit:fruitDaily', 'planLoad:cooking'});
      expect(idsOf(l), isNot(contains('habit:fruitDaily')));
      expect(idsOf(l), isNot(contains('planLoad:cooking')));
    });

    test('extra candidates are ranked with the generic ones', () {
      final top = cand('condition:veg', impact: 1, ease: 1);
      expect(ladder(typical, extra: [top]).first, top);
    });

    test('a weight-loss goal steers the order only when the gates allow it', () {
      double water(PathGates g) => ladder(
        typical,
        gates: g,
        goals: {Goal.loseWeight},
      ).singleWhere((c) => c.id == 'habit:waterForSweetDrink').impact;
      expect(water(open), .9);
      expect(water(gatesFor(noBodySize: true)), impactOf('waterForSweetDrink', {Goal.everydayHealth}));
      expect(
        water(gatesFor(merged: const Dimensions(goal: GoalDimension(deficitPausedByDefault: true)))),
        impactOf('waterForSweetDrink', {Goal.everydayHealth}),
      );
    });

    test('an unknown baseline (setup skipped) still gives the four food-quality and cooking rungs, open goals', () {
      // Done criterion 6: 5 to 8 rungs once a baseline is known; with
      // nothing known, no rung is invented beyond these four.
      final l = ladder(Baseline.unknown);
      expect(idsOf(l), {'planLoad:cooking', 'habit:homeBreakfast', 'habit:fruitDaily', 'habit:vegetablesAtMeals'});
    });
  });

  group('buildLadder: regular meals first (the only rung until it is active or climbed)', () {
    test('the id constant', () {
      expect(regularMealsId, 'habit:regularMeals');
    });

    test('under the eating-disorder gate regular meals is the only rung, even with an unknown baseline', () {
      final g = gatesFor(eating: true);
      final strong = cand('condition:top', impact: 1, ease: 1);
      for (final b in [
        typical,
        Baseline.unknown,
        baselineOf({BaselineItem.breakfast: 6}),
      ]) {
        expect(idsOf(ladder(b, gates: g, extra: [strong], stepsClimbed: 3)), {regularMealsId}, reason: '$b');
      }
    });

    test('when a condition asks for it, regular meals is the only rung', () {
      final g = gatesFor(merged: const Dimensions(goal: GoalDimension(regularEatingFirst: true)));
      final strong = cand('condition:top', impact: 1, ease: 1);
      final l = ladder(baselineOf({BaselineItem.breakfast: 6}), gates: g, extra: [strong]);
      expect(idsOf(l), {regularMealsId});
      expect(offers(l, g), hasLength(1));
    });

    test('while regular meals is active or paused (in done) the ladder is empty', () {
      final g = gatesFor(merged: const Dimensions(goal: GoalDimension(regularEatingFirst: true)));
      expect(ladder(typical, gates: g, done: {regularMealsId}), isEmpty);
    });

    test('once regular meals is climbed, the rest of the ladder opens', () {
      final g = gatesFor(merged: const Dimensions(goal: GoalDimension(regularEatingFirst: true)));
      final strong = cand('condition:top', impact: 1, ease: 1);
      final l = ladder(typical, gates: g, extra: [strong], done: {regularMealsId}, regularMealsClimbed: true);
      expect(l.first, strong);
      expect(l.length, greaterThan(1));
      expect(idsOf(l), isNot(contains(regularMealsId)));
    });

    test('under the gate, after regular meals, the ladder still holds no restricting rung', () {
      final g = gatesFor(eating: true, cutDownAllowed: (_) => true);
      final l = ladder(
        typical,
        gates: g,
        done: {regularMealsId},
        regularMealsClimbed: true,
        extra: [cutDownCandidate('sweets', usualPerWeek: 7, goals: const {})],
      );
      expect(l, isNotEmpty);
      expect(l.where((c) => c.direction.restricts), isEmpty);
    });

    test('regular meals carries no baseline; its goal is one step above breakfast, or open', () {
      final g = gatesFor(eating: true);
      for (var b = 0; b <= 7; b++) {
        final c = ladder(baselineOf({BaselineItem.breakfast: b}), gates: g).single;
        expect(c.baselineDays, isNull, reason: 'breakfast $b');
        expect(c.targetDays, suggestedDays(b), reason: 'breakfast $b');
      }
      final unknown = ladder(Baseline.unknown, gates: g).single;
      expect(unknown.baselineDays, isNull);
      expect(unknown.targetDays, isNull);
    });

    test('without either, regular meals takes its scored place', () {
      final strong = cand('condition:top', impact: 1, ease: 1);
      final l = ladder(typical, extra: [strong]);
      expect(l.first, strong);
    });

    test('regular meals already done is not brought back', () {
      final l = ladder(typical, gates: gatesFor(eating: true), done: {'habit:regularMeals'});
      expect(idsOf(l), isNot(contains('habit:regularMeals')));
    });
  });

  group('buildLadder: no restriction under the gates', () {
    final restrictive = [
      cand('condition:drinkLess', direction: StepDirection.reduce),
      cand('condition:swapIt', direction: StepDirection.swap),
      cutDownCandidate('sweets', usualPerWeek: 7, goals: const {}),
    ];

    for (final (name, g) in [
      ('eating-disorder gate', gatesFor(eating: true, cutDownAllowed: (_) => true)),
      ('not screened', gatesFor(unscreened: true, cutDownAllowed: (_) => true)),
      ('under 18', gatesFor(birthDate: DateTime.utc(2009, 6, 1), cutDownAllowed: (_) => true)),
    ]) {
      test('$name: no swap or reduction rung from any source', () {
        final l = ladder(
          typical,
          gates: g,
          extra: restrictive,
          stepsClimbed: 1,
          done: {regularMealsId},
          regularMealsClimbed: true,
        );
        expect(l, isNotEmpty);
        for (final c in l) {
          expect(c.direction.restricts, isFalse, reason: '$c');
        }
      });
    }

    test('the open adult does get swap and reduction rungs', () {
      final g = gatesFor(cutDownAllowed: (_) => true);
      final l = uncapped(typical, gates: g);
      expect(l.any((c) => c.direction == StepDirection.swap), isTrue);
      final withCut = ladder(Baseline.unknown, gates: g, extra: restrictive);
      expect(withCut.any((c) => c.direction == StepDirection.reduce), isTrue);
    });

    test('an alcohol rung is left out when alcohol must be absent', () {
      final drink = cand('condition:alcoholFreeDays', item: BaselineItem.alcohol);
      expect(idsOf(ladder(Baseline.unknown, extra: [drink])), contains(drink.id));
      expect(
        idsOf(
          ladder(
            Baseline.unknown,
            extra: [drink],
            gates: gatesFor(merged: const Dimensions(foodRange: FoodRangeDimension(alcoholAbsent: true))),
          ),
        ),
        isNot(contains(drink.id)),
      );
    });

    test('a cut-down rung only with phase 8 eligibility for its kind', () {
      final sweets = cutDownCandidate('sweets', usualPerWeek: 7, goals: const {});
      final caffeine = cutDownCandidate('caffeine', usualPerWeek: 7, goals: const {});
      final l = ladder(
        Baseline.unknown,
        extra: [sweets, caffeine],
        gates: gatesFor(cutDownAllowed: (k) => k == 'sweets'),
      );
      expect(idsOf(l), containsAll([sweets.id]));
      expect(idsOf(l), isNot(contains(caffeine.id)));
      expect(idsOf(ladder(Baseline.unknown, extra: [sweets, caffeine])), isNot(contains(sweets.id)));
    });

    test('stretch rungs are left out at a steady pace', () {
      final g = gatesFor(
        merged: const Dimensions(goal: GoalDimension(pace: GoalPace.steady)),
      );
      final l = uncapped(typical, gates: g, stepsClimbed: 1);
      expect(l.where((c) => c.stretch), isEmpty);
      expect(uncapped(typical, stepsClimbed: 1).where((c) => c.stretch), isNotEmpty);
    });
  });

  group('buildLadder: targets', () {
    test('no add or plan rung asks for more than 6 of 7', () {
      for (final b in [
        typical,
        baselineOf({BaselineItem.breakfast: 0, BaselineItem.fruit: 0, BaselineItem.vegetables: 0}),
        baselineOf({BaselineItem.breakfast: 4, BaselineItem.fruit: 4, BaselineItem.homeCookedMains: 5}),
      ]) {
        for (final c in [
          ...uncapped(b, gates: gatesFor(eating: true), stepsClimbed: 1),
          ...ladder(b, gates: gatesFor(eating: true), stepsClimbed: 1, done: {regularMealsId}),
          ...uncapped(b, stepsClimbed: 1),
        ]) {
          if (c.targetDays case final t?) expect(t, lessThanOrEqualTo(6), reason: '$c');
        }
      }
    });

    test('a habit add rung on a known item asks one day above the baseline', () {
      for (final c in uncapped(typical)) {
        if (c.source == StepSource.habit &&
            c.direction == StepDirection.add &&
            c.item != null &&
            c.baselineDays != null) {
          expect(c.targetDays, suggestedDays(c.baselineDays!), reason: '$c');
        }
      }
    });

    test('the regular-meals rung asks one step above the breakfast days, and carries no baseline of its own', () {
      // ladder.dart: "Goal setting one step above baseline, never above 6
      // of 7 (03 S9)". Its own baseline (days with regular meals) is not
      // asked, so baselineDays is null.
      for (final b in [0, 1, 2]) {
        final c = uncapped(baselineOf({BaselineItem.breakfast: b})).singleWhere((c) => c.id == regularMealsId);
        expect(c.baselineDays, isNull);
        expect(c.targetDays, suggestedDays(b));
        expect(c.item, isNull);
      }
    });
  });

  group('offers', () {
    test('the first 3 rungs', () {
      final l = ladder(typical);
      expect(offers(l, open), l.take(3).toList());
    });

    test('fewer when the ladder is shorter', () {
      final l = ladder(Baseline.unknown).take(2).toList();
      expect(offers(l, open), l);
      expect(offers(const [], open), isEmpty);
    });

    test('none while a hold is on', () {
      final l = ladder(typical);
      expect(offers(l, gatesFor(safetyPause: true)), isEmpty);
      expect(
        offers(
          l,
          gatesFor(
            merged: const Dimensions(goal: GoalDimension(pace: GoalPace.noNewGoals)),
          ),
        ),
        isEmpty,
      );
      expect(
        offers(l, gatesFor(merged: const Dimensions(reminderCount: ReminderCountDimension(lowPeriod: true)))),
        isEmpty,
      );
    });
  });

  group('sizedForConfidence (below 7 gives a smaller step)', () {
    final add = cand('c:add', baselineDays: 2, targetDays: 3);

    test('7 and above, or unknown, keep the step', () {
      expect(sizedForConfidence(add, 7), add);
      expect(sizedForConfidence(add, 8), add);
      expect(sizedForConfidence(add, 10), add);
      expect(sizedForConfidence(add, null), add);
    });

    test('6 asks one day fewer for add, swap and plan', () {
      for (final d in [StepDirection.add, StepDirection.swap, StepDirection.plan]) {
        final c = cand('c:x', direction: d, baselineDays: 2, targetDays: 4);
        expect(sizedForConfidence(c, 6).targetDays, 3, reason: d.name);
        expect(sizedForConfidence(c, 0).targetDays, 3, reason: d.name);
      }
    });

    test('never below 1 day', () {
      expect(sizedForConfidence(cand('c:x', targetDays: 1), 3).targetDays, 1);
    });

    test('a reduction keeps one more, never above the baseline', () {
      final r = cand('c:r', direction: StepDirection.reduce, baselineDays: 7, targetDays: 5);
      expect(sizedForConfidence(r, 6).targetDays, 6);
      final atBase = cand('c:r', direction: StepDirection.reduce, baselineDays: 6, targetDays: 6);
      expect(sizedForConfidence(atBase, 6).targetDays, 6);
    });

    test('a reduction with no known baseline stays as it is (the limit is unknown)', () {
      final noBase = cand('c:r', direction: StepDirection.reduce, targetDays: 2);
      expect(sizedForConfidence(noBase, 6), noBase);
      expect(sizedForConfidence(noBase, 0), noBase);
    });

    test('a step with no target stays as it is', () {
      final c = cand('c:x');
      expect(sizedForConfidence(c, 2), c);
    });

    test('only the target changes', () {
      final c = sizedForConfidence(add, 5);
      expect(c.id, add.id);
      expect(c.direction, add.direction);
      expect(c.impact, add.impact);
      expect(c.baselineDays, add.baselineDays);
    });
  });

  group('cutDownCandidate', () {
    test('a phase 8 kind becomes a reduction rung with the first weekly target', () {
      final c = cutDownCandidate('sweetDrinks', usualPerWeek: 7, goals: const {Goal.everydayHealth});
      expect(c.id, 'cutDown:sweetDrinks');
      expect(c.source, StepSource.cutDown);
      expect(c.kind, 'sweetDrinks');
      expect(c.direction, StepDirection.reduce);
      expect(c.item, BaselineItem.sugaryDrinks);
      expect(c.baselineDays, 7);
      expect(c.targetDays, firstReductionTarget(7));
      expect(c.impact, impactOf('waterForSweetDrink', {Goal.everydayHealth}));
    });

    test('each kind maps to its baseline item', () {
      expect(cutDownItems, {
        'sweetDrinks': BaselineItem.sugaryDrinks,
        'sweets': BaselineItem.sweets,
        'caffeine': BaselineItem.caffeine,
        'fastFood': BaselineItem.takeaway,
      });
      for (final e in cutDownItems.entries) {
        expect(cutDownCandidate(e.key, usualPerWeek: 4, goals: const {}).item, e.value);
      }
    });

    test('an unknown kind has no item and still a valid score', () {
      final c = cutDownCandidate('mystery', usualPerWeek: 3, goals: const {});
      expect(c.item, isNull);
      expect(c.score, inInclusiveRange(0, 1));
    });

    test('a weekly count above 7 keeps its count and a valid ease', () {
      final c = cutDownCandidate('sweets', usualPerWeek: 21, goals: const {});
      expect(c.baselineDays, 21);
      expect(c.targetDays, 16);
      expect(c.ease, inInclusiveRange(.3, 1));
    });

    test('ease comes from the share cut: about a quarter gives about .85', () {
      for (final usual in [4, 8, 12, 20, 28]) {
        final c = cutDownCandidate('sweets', usualPerWeek: usual, goals: const {});
        expect(c.ease, closeTo(1.1 - (usual - c.targetDays!) / usual, 1e-9), reason: 'usual $usual');
        expect(c.ease, inInclusiveRange(.8, .9), reason: 'usual $usual');
      }
    });

    test('a high weekly count is not judged harder than the same share of a low one', () {
      final low = cutDownCandidate('sweets', usualPerWeek: 4, goals: const {});
      final high = cutDownCandidate('sweets', usualPerWeek: 28, goals: const {});
      expect(high.ease, greaterThanOrEqualTo(low.ease - .05));
    });

    test('a usual of 0 gives the middle ease; every ease stays within .3–1', () {
      expect(cutDownCandidate('sweets', usualPerWeek: 0, goals: const {}).ease, .6);
      for (var u = 0; u <= 60; u++) {
        expect(cutDownCandidate('sweets', usualPerWeek: u, goals: const {}).ease, inInclusiveRange(.3, 1));
      }
    });
  });

  group('conditionCandidate', () {
    test('an add change by default', () {
      final c = conditionCandidate('fishTwice', impact: .7, targetDays: 2, item: null);
      expect(c.id, 'condition:fishTwice');
      expect(c.source, StepSource.condition);
      expect(c.kind, 'fishTwice');
      expect(c.direction, StepDirection.add);
      expect(c.targetDays, 2);
      expect(c.ease, .7);
      expect(c.item, isNull);
      expect(c.baselineDays, isNull);
    });

    test('carries the baseline it was given', () {
      final c = conditionCandidate('fishTwice', impact: .7, item: null, baselineDays: 1, targetDays: 2);
      expect(c.baselineDays, 1);
      expect(c.targetDays, 2);
    });

    test('an alcohol change named by its item is refused where alcohol must be absent', () {
      final c = conditionCandidate('alcoholFreeDays', impact: .6, item: BaselineItem.alcohol);
      expect(gatesFor().allows(c), isTrue);
      expect(gatesFor(merged: const Dimensions(foodRange: FoodRangeDimension(alcoholAbsent: true))).allows(c), isFalse);
      expect(gatesFor(birthDate: DateTime.utc(2010, 1, 1)).allows(c), isFalse);
    });

    test('a "less of" change is a reduction, removed under the gate', () {
      final c = conditionCandidate('drinkLess', impact: .6, restricts: true, item: BaselineItem.alcohol);
      expect(c.direction, StepDirection.reduce);
      expect(c.item, BaselineItem.alcohol);
      expect(gatesFor(eating: true).allows(c), isFalse);
      expect(gatesFor().allows(c), isTrue);
    });

    test('impact is clamped into 0–1', () {
      expect(conditionCandidate('a', impact: 1.5, item: null).impact, 1);
      expect(conditionCandidate('a', impact: -1, item: null).impact, 0);
    });
  });
}

// PlanHints (plan_hints.dart), written from its doc comments and
// docs/phases/phase-10-spine.md Done criterion 9: main slot(s), accepted
// meal times, cooking sessions (baseline ≤ 1 gives 2, else baseline + 1,
// never above 6, the person's own number wins), breakfasts, the fast-food
// replacement night, "eating out" copy dropped while a fast-food step is
// active, alcohol absent; and spine gaps SG-11, SG-23, SG-24, SG-25 (a soft
// goal tier, never under the eating-disorder gate).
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
  bool unknownAge = false,
  DateTime? birthDate,
  Dimensions merged = Dimensions.neutral,
  bool safetyPause = false,
  bool lowPeriod = false,
  bool pregnantOrTrying = false,
}) => PathGates.of(
  safety: SafetyGates.of(
    Profile(
      birthDate: unknownAge ? null : (birthDate ?? DateTime.utc(1990, 5, 5)),
      sex: Sex.male,
      heightCm: 175,
      weightKg: 70,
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
  ),
  merged: merged,
  safetyPause: safetyPause,
  lowPeriod: lowPeriod,
  pregnantOrTrying: pregnantOrTrying,
);

final open = gatesFor();

Baseline baselineOf(
  Map<BaselineItem, int> days, {
  MainMealAnswer? mainMeal,
  int? takeawayWeekday,
  Map<BaselineItem, Days>? bands,
}) => Baseline(
  items: {
    for (final e in days.entries) e.key: Estimate(Days.exactly(e.value), EstimateSource.asked),
    for (final e in (bands ?? const <BaselineItem, Days>{}).entries) e.key: Estimate(e.value, EstimateSource.asked),
  },
  loggedDays: 0,
  mainMeal: mainMeal,
  takeawayWeekday: takeawayWeekday,
);

StepCandidate candidate({
  required String kind,
  StepSource source = StepSource.habit,
  StepDirection direction = StepDirection.add,
  BaselineItem? item,
  int? baselineDays,
  int? targetDays,
}) => StepCandidate(
  id: '${source.name}:$kind',
  source: source,
  kind: kind,
  direction: direction,
  impact: .5,
  ease: .5,
  item: item,
  baselineDays: baselineDays,
  targetDays: targetDays,
);

Pathway withActive(StepCandidate step, {ProcessGoal goal = const ProcessGoal.days(3), int? cookingChosen}) => Pathway(
  observingSince: DateTime.utc(2026, 11, 1),
  active: ActiveStep(step: step, goal: goal, startedOn: DateTime.utc(2026, 12, 1)),
  cookingChosen: cookingChosen,
);

final cookingStep = candidate(
  kind: PlanStep.cooking.name,
  source: StepSource.planLoad,
  direction: StepDirection.plan,
  item: BaselineItem.homeCookedMains,
  baselineDays: 2,
  targetDays: 3,
);

final lunchTooStep = candidate(
  kind: PlanStep.lunchToo.name,
  source: StepSource.planLoad,
  direction: StepDirection.plan,
);

final fastFoodStep = candidate(
  kind: 'fastFood',
  source: StepSource.cutDown,
  direction: StepDirection.reduce,
  item: BaselineItem.takeaway,
  baselineDays: 3,
  targetDays: 2,
);

final breakfastStep = candidate(kind: HabitStep.homeBreakfast.name, item: BaselineItem.breakfast, baselineDays: 1);

void main() {
  group('main slots (0013 Q2)', () {
    test('dinner by default when the main meal is not known', () {
      final h = planHints(baseline: Baseline.unknown, pathway: Pathway.empty, gates: open);
      expect(h.meals, [MealSlot.dinner]);
      expect(h.why['meals'], HintReason.planDefault);
    });

    test('lunch when the person said lunch is the main meal', () {
      final h = planHints(
        baseline: baselineOf({}, mainMeal: MainMealAnswer.lunch),
        pathway: Pathway.empty,
        gates: open,
      );
      expect(h.meals, [MealSlot.lunch]);
      expect(h.why['meals'], HintReason.baseline);
    });

    for (final answer in [MainMealAnswer.dinner, MainMealAnswer.varies, MainMealAnswer.both]) {
      test('${answer.name} with no lunch step plans dinner only (whole days only as a step)', () {
        final h = planHints(
          baseline: baselineOf({}, mainMeal: answer),
          pathway: Pathway.empty,
          gates: open,
        );
        expect(h.meals, [MealSlot.dinner]);
        expect(h.why['meals'], HintReason.baseline);
      });
    }

    test('"both" with the active lunch step plans dinner (the main meal, first) and lunch, because of the step', () {
      // The planner reads the first slot as the main meal, so dinner leads
      // unless the person's main meal is lunch.
      final h = planHints(
        baseline: baselineOf({}, mainMeal: MainMealAnswer.both),
        pathway: withActive(lunchTooStep, goal: const ProcessGoal.open()),
        gates: open,
      );
      expect(h.meals, [MealSlot.dinner, MealSlot.lunch]);
      expect(h.why['meals'], HintReason.step);
    });

    test('a lunch-main person with the lunch step keeps lunch first', () {
      final h = planHints(
        baseline: baselineOf({}, mainMeal: MainMealAnswer.lunch),
        pathway: withActive(lunchTooStep, goal: const ProcessGoal.open()),
        gates: open,
      );
      expect(h.meals, [MealSlot.lunch, MealSlot.dinner]);
      expect(h.why['meals'], HintReason.step);
    });

    test('only the plan-load lunch step adds lunch; a step of another source with the same kind does not', () {
      final other = candidate(kind: PlanStep.lunchToo.name, source: StepSource.condition);
      final h = planHints(
        baseline: baselineOf({}, mainMeal: MainMealAnswer.both),
        pathway: withActive(other, goal: const ProcessGoal.open()),
        gates: open,
      );
      expect(h.meals, [MealSlot.dinner]);
    });

    test('a paused lunch step plans the main meal only', () {
      final p = withActive(lunchTooStep, goal: const ProcessGoal.open()).pause(today);
      final h = planHints(
        baseline: baselineOf({}, mainMeal: MainMealAnswer.both),
        pathway: p,
        gates: open,
      );
      expect(h.meals, [MealSlot.dinner]);
    });

    test('an active "plan lunch as well as dinner" step plans both whatever the main-meal answer', () {
      // PlanStep.lunchToo: "Plan lunch as well as dinner". The step is the
      // person's choice; an answer edited after it started should not
      // silently undo it.
      for (final answer in [null, MainMealAnswer.dinner, MainMealAnswer.varies]) {
        final h = planHints(
          baseline: baselineOf({}, mainMeal: answer),
          pathway: withActive(lunchTooStep, goal: const ProcessGoal.open()),
          gates: open,
        );
        expect(h.meals, [MealSlot.dinner, MealSlot.lunch], reason: '$answer');
        expect(h.why['meals'], HintReason.step, reason: '$answer');
      }
    });
  });

  group('meal times', () {
    test('the plan defaults when nothing was accepted', () {
      final h = planHints(baseline: Baseline.unknown, pathway: Pathway.empty, gates: open);
      expect(h.times, defaultMealTimes);
      expect(h.why['times'], HintReason.planDefault);
    });

    test('a time the person accepted replaces only its slot', () {
      final p = Pathway.empty.acceptTimes({MealSlot.dinner: '20:30'});
      final h = planHints(baseline: Baseline.unknown, pathway: p, gates: open);
      expect(h.times[MealSlot.dinner], '20:30');
      expect(h.times[MealSlot.breakfast], defaultMealTimes[MealSlot.breakfast]);
      expect(h.times[MealSlot.lunch], defaultMealTimes[MealSlot.lunch]);
      expect(h.why['times'], HintReason.person);
    });

    test('learned times are never applied silently: only accepted ones reach the plan', () {
      const learned = Baseline(items: {}, loggedDays: 10, slotMinutes: {MealSlot.dinner: 21 * 60});
      final h = planHints(baseline: learned, pathway: Pathway.empty, gates: open);
      expect(h.times[MealSlot.dinner], defaultMealTimes[MealSlot.dinner]);
    });
  });

  group('cooking sessions (0013 Q3; SG-23)', () {
    test('the planner default when the baseline is not known', () {
      final h = planHints(baseline: Baseline.unknown, pathway: Pathway.empty, gates: open);
      expect(h.cookingSessionsPerWeek, plannerDefaultCookingSessions);
      expect(plannerDefaultCookingSessions, 3);
      expect(h.why['cooking'], HintReason.planDefault);
    });

    // baseline ≤ 1 gives 2; else baseline + 1; never above 6.
    for (final (base, want) in [(0, 2), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 6), (7, 6)]) {
      test('a baseline of $base evenings suggests $want', () {
        final h = planHints(
          baseline: baselineOf({BaselineItem.homeCookedMains: base}),
          pathway: Pathway.empty,
          gates: open,
        );
        expect(h.cookingSessionsPerWeek, want);
        expect(h.why['cooking'], HintReason.baseline);
      });
    }

    test('a band baseline uses its typical value (1–2 → 1 → 2 sessions)', () {
      final h = planHints(
        baseline: baselineOf({}, bands: {BaselineItem.homeCookedMains: const Days(1, 2)}),
        pathway: Pathway.empty,
        gates: open,
      );
      expect(h.cookingSessionsPerWeek, 2);
    });

    test('the person\'s own number wins over the suggestion, even above 6 or at 0', () {
      for (final n in [0, 1, 4, 6, 7]) {
        final h = planHints(
          baseline: baselineOf({BaselineItem.homeCookedMains: 3}),
          pathway: Pathway.empty.chooseCooking(n),
          gates: open,
        );
        expect(h.cookingSessionsPerWeek, n);
        expect(h.why['cooking'], HintReason.person);
      }
    });

    test('an active cooking step\'s weekly goal sets the sessions', () {
      final h = planHints(
        baseline: baselineOf({BaselineItem.homeCookedMains: 2}),
        pathway: withActive(cookingStep, goal: const ProcessGoal.days(4)),
        gates: open,
      );
      expect(h.cookingSessionsPerWeek, 4);
      expect(h.why['cooking'], HintReason.step);
    });

    test('an open cooking goal falls back to the person\'s number, then the baseline', () {
      final open1 = planHints(
        baseline: baselineOf({BaselineItem.homeCookedMains: 2}),
        pathway: withActive(cookingStep, goal: const ProcessGoal.open(), cookingChosen: 5),
        gates: open,
      );
      expect(open1.cookingSessionsPerWeek, 5);
      final open2 = planHints(
        baseline: baselineOf({BaselineItem.homeCookedMains: 2}),
        pathway: withActive(cookingStep, goal: const ProcessGoal.open()),
        gates: open,
      );
      expect(open2.cookingSessionsPerWeek, 3);
    });

    test('the stepper moves an active cooking step\'s goal, so the plan follows the person\'s number', () {
      final p = withActive(cookingStep, goal: const ProcessGoal.days(4)).chooseCooking(2);
      expect(p.active!.goal, const ProcessGoal.days(2));
      final h = planHints(baseline: baselineOf({BaselineItem.homeCookedMains: 2}), pathway: p, gates: open);
      expect(h.cookingSessionsPerWeek, 2);
      expect(h.why['cooking'], HintReason.step);
    });

    test('a non-cooking active step leaves the cooking number alone', () {
      final h = planHints(
        baseline: baselineOf({BaselineItem.homeCookedMains: 2}),
        pathway: withActive(breakfastStep, goal: const ProcessGoal.days(5)),
        gates: open,
      );
      expect(h.cookingSessionsPerWeek, 3);
    });

    test('the review moving the cooking step moves the plan load', () {
      final p = withActive(cookingStep, goal: const ProcessGoal.days(4));
      final lighter = applyNextWeek(p, NextWeek.lighter, open);
      final stretch = applyNextWeek(p, NextWeek.stretch, open);
      final b = baselineOf({BaselineItem.homeCookedMains: 2});
      expect(planHints(baseline: b, pathway: lighter, gates: open).cookingSessionsPerWeek, 3);
      expect(planHints(baseline: b, pathway: stretch, gates: open).cookingSessionsPerWeek, 5);
    });
  });

  group('breakfasts', () {
    test('suggested while a breakfast step is active', () {
      final h = planHints(baseline: Baseline.unknown, pathway: withActive(breakfastStep), gates: open);
      expect(h.breakfastsSuggested, isTrue);
    });

    test('not suggested without a step or with another step', () {
      expect(planHints(baseline: Baseline.unknown, pathway: Pathway.empty, gates: open).breakfastsSuggested, isFalse);
      expect(
        planHints(baseline: Baseline.unknown, pathway: withActive(cookingStep), gates: open).breakfastsSuggested,
        isFalse,
      );
    });

    test('a paused breakfast step does not suggest breakfasts', () {
      final p = withActive(breakfastStep).pause(today);
      expect(planHints(baseline: Baseline.unknown, pathway: p, gates: open).breakfastsSuggested, isFalse);
    });
  });

  group('fast-food step (SG-24)', () {
    final b = baselineOf({BaselineItem.takeaway: 3}, takeawayWeekday: DateTime.friday);

    test('no fast-food step: "easy or eat out" and no replacement night', () {
      final h = planHints(baseline: b, pathway: Pathway.empty, gates: open);
      expect(h.freeSlots, FreeSlotWording.easyOrEatOut);
      expect(h.replacementNight, isNull);
      expect(h.why.containsKey('freeSlots'), isFalse);
    });

    test('a phase 8 fast-food step drops "eating out" and plans the usual takeaway night at home', () {
      final h = planHints(
        baseline: b,
        pathway: withActive(fastFoodStep, goal: const ProcessGoal.atMost(2)),
        gates: open,
      );
      expect(h.freeSlots, FreeSlotWording.easyOnly);
      expect(h.replacementNight, DateTime.friday);
      expect(h.why['freeSlots'], HintReason.step);
    });

    test('any step on the takeaway item counts as a fast-food step', () {
      final step = candidate(kind: 'eatOutLess', source: StepSource.condition, item: BaselineItem.takeaway);
      final h = planHints(baseline: b, pathway: withActive(step), gates: open);
      expect(h.freeSlots, FreeSlotWording.easyOnly);
      expect(h.replacementNight, DateTime.friday);
    });

    test('no usual takeaway night known: no replacement night, still no "eating out"', () {
      final h = planHints(
        baseline: baselineOf({BaselineItem.takeaway: 3}),
        pathway: withActive(fastFoodStep, goal: const ProcessGoal.atMost(2)),
        gates: open,
      );
      expect(h.freeSlots, FreeSlotWording.easyOnly);
      expect(h.replacementNight, isNull);
    });

    test('a paused fast-food step brings "eating out" back', () {
      final p = withActive(fastFoodStep, goal: const ProcessGoal.atMost(2)).pause(today);
      final h = planHints(baseline: b, pathway: p, gates: open);
      expect(h.freeSlots, FreeSlotWording.easyOrEatOut);
      expect(h.replacementNight, isNull);
    });

    test('a queued (not active) fast-food step changes nothing', () {
      final p = Pathway(queued: fastFoodStep);
      final h = planHints(baseline: b, pathway: p, gates: open);
      expect(h.freeSlots, FreeSlotWording.easyOrEatOut);
      expect(h.replacementNight, isNull);
    });
  });

  group('alcohol absent', () {
    test('an adult with no protection: alcohol not forced out', () {
      final h = planHints(baseline: Baseline.unknown, pathway: Pathway.empty, gates: open);
      expect(h.alcoholAbsent, isFalse);
      expect(h.why.containsKey('alcohol'), isFalse);
    });

    for (final (name, g) in [
      ('pregnant or trying', gatesFor(pregnantOrTrying: true)),
      ('under 18', gatesFor(birthDate: DateTime.utc(2010, 1, 1))),
      ('age unknown', gatesFor(unknownAge: true)),
      ('the alcohol approach', gatesFor(merged: const Dimensions(foodRange: FoodRangeDimension(alcoholAbsent: true)))),
    ]) {
      test('$name: alcohol absent, because of a gate', () {
        final h = planHints(baseline: Baseline.unknown, pathway: Pathway.empty, gates: g);
        expect(h.alcoholAbsent, isTrue);
        expect(h.why['alcohol'], HintReason.gate);
      });
    }
  });

  group('soft goal tier (SG-25): soft, never under the gate', () {
    for (final (item, tag) in [
      (BaselineItem.sweets, EatingTag.sweet),
      (BaselineItem.sugaryDrinks, EatingTag.sweetDrink),
      (BaselineItem.takeaway, EatingTag.takeaway),
      (BaselineItem.caffeine, EatingTag.caffeine),
      (BaselineItem.alcohol, EatingTag.alcohol),
    ]) {
      test('a reduction on ${item.name} leans away from ${tag.name}', () {
        final s = candidate(
          kind: item.name,
          source: StepSource.cutDown,
          direction: StepDirection.reduce,
          item: item,
          baselineDays: 4,
          targetDays: 3,
        );
        final h = planHints(
          baseline: Baseline.unknown,
          pathway: withActive(s, goal: const ProcessGoal.atMost(3)),
          gates: open,
        );
        expect(h.softGoalTags, {tag});
      });

      test('a swap on ${item.name} leans away from ${tag.name}', () {
        final s = candidate(kind: 'swap${item.name}', direction: StepDirection.swap, item: item, baselineDays: 4);
        final h = planHints(baseline: Baseline.unknown, pathway: withActive(s), gates: open);
        expect(h.softGoalTags, {tag});
      });
    }

    test('an add or plan step has no soft tier', () {
      for (final dir in [StepDirection.add, StepDirection.plan]) {
        final s = candidate(kind: 'x', direction: dir, item: BaselineItem.sweets);
        expect(planHints(baseline: Baseline.unknown, pathway: withActive(s), gates: open).softGoalTags, isEmpty);
      }
    });

    test('no step, no soft tier', () {
      expect(planHints(baseline: Baseline.unknown, pathway: Pathway.empty, gates: open).softGoalTags, isEmpty);
    });

    for (final (name, g) in [
      ('eating-disorder answers', gatesFor(eating: true)),
      ('eating questions not answered', gatesFor(unscreened: true)),
      ('under 18', gatesFor(birthDate: DateTime.utc(2010, 1, 1))),
      ('under 16', gatesFor(birthDate: DateTime.utc(2013, 1, 1))),
      ('age unknown', gatesFor(unknownAge: true)),
    ]) {
      test('$name: an active reduction (from before the gate) leaves no soft tier', () {
        final s = candidate(
          kind: 'sweets',
          source: StepSource.cutDown,
          direction: StepDirection.reduce,
          item: BaselineItem.sweets,
          baselineDays: 4,
        );
        final h = planHints(
          baseline: Baseline.unknown,
          pathway: withActive(s, goal: const ProcessGoal.atMost(3)),
          gates: g,
        );
        expect(h.softGoalTags, isEmpty);
      });
    }
  });

  group('why each default was chosen (SG-9)', () {
    test('every main hint names its reason', () {
      final h = planHints(baseline: Baseline.unknown, pathway: Pathway.empty, gates: open);
      expect(h.why.keys, containsAll(['meals', 'times', 'cooking']));
    });
  });

  group('PlanHints defaults', () {
    test('a bare PlanHints suggests nothing and restricts nothing', () {
      const h = PlanHints(
        meals: [MealSlot.dinner],
        times: defaultMealTimes,
        cookingSessionsPerWeek: 3,
        freeSlots: FreeSlotWording.easyOrEatOut,
      );
      expect(h.breakfastsSuggested, isFalse);
      expect(h.replacementNight, isNull);
      expect(h.alcoholAbsent, isFalse);
      expect(h.softGoalTags, isEmpty);
      expect(h.why, isEmpty);
    });
  });

  group('holds do not change what is already planned', () {
    test('a hold keeps the active step\'s hints (nothing new, nothing taken away)', () {
      final p = withActive(cookingStep, goal: const ProcessGoal.days(4));
      final b = baselineOf({BaselineItem.homeCookedMains: 2});
      for (final g in [gatesFor(safetyPause: true), gatesFor(lowPeriod: true)]) {
        expect(planHints(baseline: b, pathway: p, gates: g).cookingSessionsPerWeek, 4);
      }
    });
  });
}

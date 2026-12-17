// The weekly review on the path (review.dart), written from its doc
// comments and docs/phases/phase-10-spine.md Done criterion 10: step
// progress against baseline (positive only, no denominator under the
// gate), lighter / same / stretch moving the step target and the plan
// load, stretch hidden when gates hold; reminders a separate choice; and
// spine gap SG-13.
import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Thursday 17 December 2026.
final today = DateTime.utc(2026, 12, 17);

PathGates gatesFor({
  bool eating = false,
  bool unscreened = false,
  DateTime? birthDate,
  Dimensions merged = Dimensions.neutral,
  bool safetyPause = false,
  bool lowPeriod = false,
}) => PathGates.of(
  safety: SafetyGates.of(
    Profile(
      birthDate: birthDate ?? DateTime.utc(1990, 5, 5),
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
    today,
  ),
  merged: merged,
  safetyPause: safetyPause,
  lowPeriod: lowPeriod,
);

final open = gatesFor();

Dimensions pace(GoalPace p) => Dimensions(goal: GoalDimension(pace: p));

final holds = <String, PathGates>{
  'safety pause': gatesFor(safetyPause: true),
  'low period (app)': gatesFor(lowPeriod: true),
  'low period (condition)': gatesFor(merged: const Dimensions(reminderCount: ReminderCountDimension(lowPeriod: true))),
  'no new goals': gatesFor(merged: pace(GoalPace.noNewGoals)),
};

StepCandidate candidate({
  String kind = 'homeBreakfast',
  StepDirection direction = StepDirection.add,
  BaselineItem? item = BaselineItem.breakfast,
  int? baselineDays = 2,
}) => StepCandidate(
  id: 'habit:$kind',
  source: StepSource.habit,
  kind: kind,
  direction: direction,
  impact: .5,
  ease: .5,
  item: item,
  baselineDays: baselineDays,
);

Pathway active(ProcessGoal goal, {StepDirection direction = StepDirection.add, int? baselineDays = 2}) => Pathway(
  observingSince: DateTime.utc(2026, 11, 1),
  active: ActiveStep(
    step: candidate(direction: direction, baselineDays: baselineDays),
    goal: goal,
    startedOn: DateTime.utc(2026, 12, 3),
  ),
);

const logging = WeeklyReview(counted: 5, rest: 1, bestDay: null);
final week = WeekOutcome(start: DateTime.utc(2026, 12, 10), done: 4);

ProcessGoal? goalOf(Pathway p) => p.active?.goal;

void main() {
  group('constants', () {
    test('a step goal never asks above 6 of 7', () {
      expect(stepGoalCap, 6);
    });
  });

  group('spineReview: when it shows', () {
    test('nothing when no logging review is due', () {
      expect(spineReview(review: null, pathway: active(const ProcessGoal.days(3)), gates: open, week: week), isNull);
    });

    test('keeps the logging part as it is', () {
      final r = spineReview(review: logging, pathway: Pathway.empty, gates: open)!;
      expect(r.logging, logging);
    });

    test('no active step: no step part, only "same"', () {
      final r = spineReview(review: logging, pathway: Pathway.empty, gates: open, week: week)!;
      expect(r.step, isNull);
      expect(r.options, [NextWeek.same]);
    });

    test('an active step without a week outcome: no step part, but the choices still show', () {
      final r = spineReview(review: logging, pathway: active(const ProcessGoal.days(3)), gates: open)!;
      expect(r.step, isNull);
      expect(r.options, [NextWeek.lighter, NextWeek.same, NextWeek.stretch]);
    });

    test('a paused step is not active: no lighter, no stretch', () {
      final p = active(const ProcessGoal.days(3)).pause(today);
      final r = spineReview(review: logging, pathway: p, gates: open, week: week)!;
      expect(r.step, isNull);
      expect(r.options, [NextWeek.same]);
    });
  });

  group('spineReview: the step\'s week against baseline', () {
    test('carries the week, the goal and the baseline days', () {
      final r = spineReview(review: logging, pathway: active(const ProcessGoal.days(3)), gates: open, week: week)!;
      expect(r.step!.done, 4);
      expect(r.step!.goal, const ProcessGoal.days(3));
      expect(r.step!.baselineDays, 2);
      expect(r.step!.wordsOnly, isFalse);
    });

    test('wordsOnly under the eating gate, unanswered questions, under 18 and a words-only condition', () {
      for (final g in [
        gatesFor(eating: true),
        gatesFor(unscreened: true),
        gatesFor(birthDate: DateTime.utc(2010, 1, 1)),
        gatesFor(
          merged: const Dimensions(feedback: FeedbackDimension(form: FeedbackForm.words)),
        ),
      ]) {
        final r = spineReview(review: logging, pathway: active(const ProcessGoal.days(3)), gates: g, week: week)!;
        expect(r.step!.wordsOnly, isTrue);
      }
    });

    test('a trend-only condition is not words-only', () {
      final g = gatesFor(
        merged: const Dimensions(feedback: FeedbackDimension(form: FeedbackForm.trend)),
      );
      final r = spineReview(review: logging, pathway: active(const ProcessGoal.days(3)), gates: g, week: week)!;
      expect(r.step!.wordsOnly, isFalse);
    });
  });

  group('PathStepProgress.betterThanBaseline: positive only', () {
    PathStepProgress p(double done, ProcessGoal goal, int? base) => PathStepProgress(
      done: done,
      goal: goal,
      direction: goal.atMost ? StepDirection.reduce : StepDirection.add,
      baselineDays: base,
      wordsOnly: false,
    );

    test('a floor step: more days than the baseline, strictly', () {
      expect(p(2, const ProcessGoal.days(3), 2).betterThanBaseline, isFalse);
      expect(p(2.5, const ProcessGoal.days(3), 2).betterThanBaseline, isTrue);
      expect(p(3, const ProcessGoal.days(3), 2).betterThanBaseline, isTrue);
      expect(p(1, const ProcessGoal.days(3), 2).betterThanBaseline, isFalse);
    });

    test('a ceiling step: fewer than the baseline, strictly', () {
      expect(p(4, const ProcessGoal.atMost(3), 4).betterThanBaseline, isFalse);
      expect(p(3.5, const ProcessGoal.atMost(3), 4).betterThanBaseline, isTrue);
      expect(p(5, const ProcessGoal.atMost(3), 4).betterThanBaseline, isFalse);
      expect(p(0, const ProcessGoal.atMost(0), 4).betterThanBaseline, isTrue);
    });

    test('an open goal compares with the baseline as a floor', () {
      expect(p(3, const ProcessGoal.open(), 2).betterThanBaseline, isTrue);
      expect(p(2, const ProcessGoal.open(), 2).betterThanBaseline, isFalse);
    });

    test('an unknown baseline never claims better', () {
      expect(p(7, const ProcessGoal.days(3), null).betterThanBaseline, isFalse);
      expect(p(0, const ProcessGoal.atMost(3), null).betterThanBaseline, isFalse);
    });

    test('a swap: any swap at all is better (none were made before), whatever the baseline', () {
      PathStepProgress swap(double done, int? base) => PathStepProgress(
        done: done,
        goal: const ProcessGoal.days(2),
        direction: StepDirection.swap,
        baselineDays: base,
        wordsOnly: false,
      );
      expect(swap(0, 5).betterThanBaseline, isFalse);
      expect(swap(.5, 5).betterThanBaseline, isTrue);
      expect(swap(1, 5).betterThanBaseline, isTrue, reason: 'fewer swaps than the old habit days is still better');
      expect(swap(1, null).betterThanBaseline, isTrue);
    });

    test('a plan step compares as a floor', () {
      const plan = PathStepProgress(
        done: 3,
        goal: ProcessGoal.days(3),
        direction: StepDirection.plan,
        baselineDays: 2,
        wordsOnly: false,
      );
      expect(plan.betterThanBaseline, isTrue);
    });
  });

  group('PathStepProgress.goalMet', () {
    PathStepProgress p(double done, ProcessGoal goal) => PathStepProgress(
      done: done,
      goal: goal,
      direction: goal.atMost ? StepDirection.reduce : StepDirection.add,
      baselineDays: 2,
      wordsOnly: true,
    );

    test('a floor is met at and above its number', () {
      expect(p(2.5, const ProcessGoal.days(3)).goalMet, isFalse);
      expect(p(3, const ProcessGoal.days(3)).goalMet, isTrue);
      expect(p(4, const ProcessGoal.days(3)).goalMet, isTrue);
    });

    test('a ceiling is met at and below its number', () {
      expect(p(2, const ProcessGoal.atMost(3)).goalMet, isTrue);
      expect(p(3, const ProcessGoal.atMost(3)).goalMet, isTrue);
      expect(p(3.5, const ProcessGoal.atMost(3)).goalMet, isFalse);
      expect(p(0, const ProcessGoal.atMost(0)).goalMet, isTrue);
    });

    test('an open goal is met by any day done, even half', () {
      expect(p(0, const ProcessGoal.open()).goalMet, isFalse);
      expect(p(.5, const ProcessGoal.open()).goalMet, isTrue);
    });

    test('a special week is never judged: goalMet is null', () {
      const special = PathStepProgress(
        done: 9,
        goal: ProcessGoal.atMost(3),
        direction: StepDirection.reduce,
        baselineDays: 10,
        wordsOnly: false,
        special: true,
      );
      expect(special.goalMet, isNull);
    });
  });

  group('options: lighter when a smaller goal exists, stretch only when allowed', () {
    test('a floor below 6 with no hold: lighter, same, stretch in that order', () {
      final r = spineReview(review: logging, pathway: active(const ProcessGoal.days(5)), gates: open)!;
      expect(r.options, [NextWeek.lighter, NextWeek.same, NextWeek.stretch]);
    });

    test('a floor at 6 of 7: no stretch (never above 6)', () {
      final r = spineReview(review: logging, pathway: active(const ProcessGoal.days(6)), gates: open)!;
      expect(r.options, [NextWeek.lighter, NextWeek.same]);
    });

    test('a floor the person set at 7: no stretch', () {
      final r = spineReview(review: logging, pathway: active(const ProcessGoal.days(7)), gates: open)!;
      expect(r.options, isNot(contains(NextWeek.stretch)));
    });

    test('an open goal: no lighter, no stretch (an open goal stays open)', () {
      final r = spineReview(review: logging, pathway: active(const ProcessGoal.open()), gates: open)!;
      expect(r.options, [NextWeek.same]);
    });

    test('a floor at 1: no lighter (nothing smaller)', () {
      final r = spineReview(review: logging, pathway: active(const ProcessGoal.days(1)), gates: open)!;
      expect(r.options, [NextWeek.same, NextWeek.stretch]);
    });

    test('a ceiling at the baseline: no lighter', () {
      final r = spineReview(
        review: logging,
        pathway: active(const ProcessGoal.atMost(4), direction: StepDirection.reduce, baselineDays: 4),
        gates: open,
      )!;
      expect(r.options, [NextWeek.same, NextWeek.stretch]);
    });

    test('a ceiling above 1 can stretch; at 1 or 0 it cannot ("none" is phase 8\'s end point)', () {
      final two = spineReview(
        review: logging,
        pathway: active(const ProcessGoal.atMost(2), direction: StepDirection.reduce, baselineDays: 4),
        gates: open,
      )!;
      expect(two.options, contains(NextWeek.stretch));
      final one = spineReview(
        review: logging,
        pathway: active(const ProcessGoal.atMost(1), direction: StepDirection.reduce, baselineDays: 4),
        gates: open,
      )!;
      expect(one.options, [NextWeek.lighter, NextWeek.same]);
      final zero = spineReview(
        review: logging,
        pathway: active(const ProcessGoal.atMost(0), direction: StepDirection.reduce, baselineDays: 4),
        gates: open,
      )!;
      expect(zero.options, [NextWeek.lighter, NextWeek.same]);
    });

    test('a swap never stretches past the days the old habit had', () {
      Pathway swap(int days, int? base) =>
          active(ProcessGoal.days(days), direction: StepDirection.swap, baselineDays: base);
      expect(spineReview(review: logging, pathway: swap(2, 3), gates: open)!.options, contains(NextWeek.stretch));
      expect(
        spineReview(review: logging, pathway: swap(3, 3), gates: open)!.options,
        isNot(contains(NextWeek.stretch)),
      );
      // A habit of 7 days a week still stops at 6.
      expect(
        spineReview(review: logging, pathway: swap(6, 7), gates: open)!.options,
        isNot(contains(NextWeek.stretch)),
      );
      // Unknown old habit: up to 6.
      expect(spineReview(review: logging, pathway: swap(5, null), gates: open)!.options, contains(NextWeek.stretch));
      expect(
        spineReview(review: logging, pathway: swap(6, null), gates: open)!.options,
        isNot(contains(NextWeek.stretch)),
      );
    });

    for (final e in holds.entries) {
      test('${e.key}: stretch hidden, lighter still offered', () {
        final r = spineReview(review: logging, pathway: active(const ProcessGoal.days(3)), gates: e.value)!;
        expect(r.options, [NextWeek.lighter, NextWeek.same]);
      });
    }

    for (final (p, stretch) in [
      (GoalPace.normal, true),
      (GoalPace.processOnly, true),
      (GoalPace.steady, false),
      (GoalPace.noNewGoals, false),
    ]) {
      test('pace ${p.name}: stretch ${stretch ? 'offered' : 'hidden'}', () {
        final r = spineReview(
          review: logging,
          pathway: active(const ProcessGoal.days(3)),
          gates: gatesFor(merged: pace(p)),
        )!;
        expect(r.options.contains(NextWeek.stretch), stretch);
        expect(r.options.first, NextWeek.lighter);
      });
    }

    test('reminders are not among the choices (a separate choice)', () {
      final r = spineReview(review: logging, pathway: active(const ProcessGoal.days(3)), gates: open)!;
      expect(r.options.toSet(), {NextWeek.lighter, NextWeek.same, NextWeek.stretch});
    });
  });

  group('applyNextWeek: floor goals', () {
    test('same changes nothing', () {
      final p = active(const ProcessGoal.days(3));
      expect(applyNextWeek(p, NextWeek.same, open), same(p));
    });

    test('lighter asks one day fewer, never below 1', () {
      expect(
        goalOf(applyNextWeek(active(const ProcessGoal.days(3)), NextWeek.lighter, open)),
        const ProcessGoal.days(2),
      );
      expect(
        goalOf(applyNextWeek(active(const ProcessGoal.days(2)), NextWeek.lighter, open)),
        const ProcessGoal.days(1),
      );
      final one = active(const ProcessGoal.days(1));
      expect(applyNextWeek(one, NextWeek.lighter, open), one);
    });

    test('lighter from a goal of 7 the person typed gives 6', () {
      expect(
        goalOf(applyNextWeek(active(const ProcessGoal.days(7)), NextWeek.lighter, open)),
        const ProcessGoal.days(6),
      );
    });

    test('stretch asks one day more, never above 6', () {
      expect(
        goalOf(applyNextWeek(active(const ProcessGoal.days(3)), NextWeek.stretch, open)),
        const ProcessGoal.days(4),
      );
      expect(
        goalOf(applyNextWeek(active(const ProcessGoal.days(5)), NextWeek.stretch, open)),
        const ProcessGoal.days(6),
      );
      final six = active(const ProcessGoal.days(6));
      expect(applyNextWeek(six, NextWeek.stretch, open), six);
      final seven = active(const ProcessGoal.days(7));
      expect(goalOf(applyNextWeek(seven, NextWeek.stretch, open)), const ProcessGoal.days(7));
    });

    test('a swap stretches only up to the old habit\'s days', () {
      final p = active(const ProcessGoal.days(2), direction: StepDirection.swap, baselineDays: 3);
      final once = applyNextWeek(p, NextWeek.stretch, open);
      expect(goalOf(once), const ProcessGoal.days(3));
      expect(goalOf(applyNextWeek(once, NextWeek.stretch, open)), const ProcessGoal.days(3));
    });

    test('the step itself, its start and its plan stay; only the goal moves', () {
      final p = active(const ProcessGoal.days(3));
      final next = applyNextWeek(p, NextWeek.lighter, open);
      expect(next.active!.step, p.active!.step);
      expect(next.active!.startedOn, p.active!.startedOn);
      expect(next.history, p.history);
    });
  });

  group('applyNextWeek: ceiling goals (reductions)', () {
    Pathway ceiling(int days, int? base) =>
        active(ProcessGoal.atMost(days), direction: StepDirection.reduce, baselineDays: base);

    test('lighter allows one more, never above the baseline', () {
      expect(goalOf(applyNextWeek(ceiling(2, 4), NextWeek.lighter, open)), const ProcessGoal.atMost(3));
      expect(goalOf(applyNextWeek(ceiling(3, 4), NextWeek.lighter, open)), const ProcessGoal.atMost(4));
      final atBase = ceiling(4, 4);
      expect(applyNextWeek(atBase, NextWeek.lighter, open), atBase);
    });

    test('lighter never moves a ceiling already above the baseline further up', () {
      final p = ceiling(5, 4);
      expect(applyNextWeek(p, NextWeek.lighter, open), p);
    });

    test('lighter with an unknown baseline stops at 7', () {
      expect(goalOf(applyNextWeek(ceiling(6, null), NextWeek.lighter, open)), const ProcessGoal.atMost(7));
      final seven = ceiling(7, null);
      expect(applyNextWeek(seven, NextWeek.lighter, open), seven);
    });

    test('stretch allows one fewer, never below 1 ("none" is phase 8\'s end point)', () {
      expect(goalOf(applyNextWeek(ceiling(3, 4), NextWeek.stretch, open)), const ProcessGoal.atMost(2));
      expect(goalOf(applyNextWeek(ceiling(2, 4), NextWeek.stretch, open)), const ProcessGoal.atMost(1));
      final one = ceiling(1, 4);
      expect(applyNextWeek(one, NextWeek.stretch, open), one);
      final none = ceiling(0, 4);
      expect(applyNextWeek(none, NextWeek.stretch, open), none);
    });

    test('a ceiling stays a ceiling', () {
      expect(goalOf(applyNextWeek(ceiling(2, 4), NextWeek.lighter, open))!.atMost, isTrue);
      expect(goalOf(applyNextWeek(ceiling(2, 4), NextWeek.stretch, open))!.atMost, isTrue);
    });
  });

  group('applyNextWeek: what the gates do not allow leaves the path as it was', () {
    for (final e in holds.entries) {
      test('${e.key}: stretch does nothing, lighter still eases', () {
        final p = active(const ProcessGoal.days(3));
        expect(applyNextWeek(p, NextWeek.stretch, e.value), p);
        expect(goalOf(applyNextWeek(p, NextWeek.lighter, e.value)), const ProcessGoal.days(2));
      });
    }

    test('pace steady: stretch does nothing', () {
      final p = active(const ProcessGoal.days(3));
      expect(applyNextWeek(p, NextWeek.stretch, gatesFor(merged: pace(GoalPace.steady))), p);
    });

    test('an open goal stays open whatever the choice', () {
      final p = active(const ProcessGoal.open());
      for (final c in NextWeek.values) {
        expect(applyNextWeek(p, c, open), p);
      }
    });

    test('no active step: nothing changes', () {
      final p = const Pathway(cookingChosen: 4);
      for (final c in NextWeek.values) {
        expect(applyNextWeek(p, c, open), p);
      }
    });
  });

  group('the moved path survives a JSON round trip', () {
    test('lighter, then write and read', () {
      final p = applyNextWeek(
        active(const ProcessGoal.atMost(2), direction: StepDirection.reduce, baselineDays: 4),
        NextWeek.lighter,
        open,
      );
      expect(Pathway.fromJson(p.toJson()), p);
      expect(Pathway.fromJson(p.toJson()).active!.goal, const ProcessGoal.atMost(3));
    });

    test('stretch, then write and read', () {
      final p = applyNextWeek(active(const ProcessGoal.days(3)), NextWeek.stretch, open);
      expect(Pathway.fromJson(p.toJson()), p);
    });

    test('a malformed goal in stored JSON is refused, not guessed', () {
      final json = active(const ProcessGoal.days(3)).toJson();
      (json['active'] as Map)['goal'] = {'days': 'three'};
      expect(() => Pathway.fromJson(json), throwsFormatException);
    });
  });

  group('plan load (0013 Q3: the review moves cooking sessions)', () {
    test('with no active step and cooking sessions known: lighter, same, stretch, moving cooking', () {
      final p = Pathway.empty.chooseCooking(4);
      final r = spineReview(review: logging, pathway: p, gates: open, cookingNow: 4)!;
      expect(r.movesCooking, isTrue);
      expect(r.step, isNull);
      expect(r.options, [NextWeek.lighter, NextWeek.same, NextWeek.stretch]);
      expect(applyNextWeek(p, NextWeek.lighter, open, cookingNow: 4).cookingChosen, 3);
      expect(applyNextWeek(p, NextWeek.stretch, open, cookingNow: 4).cookingChosen, 5);
      expect(applyNextWeek(p, NextWeek.same, open, cookingNow: 4), same(p));
    });

    test('without cooking sessions: only "same", and nothing moves', () {
      final r = spineReview(review: logging, pathway: Pathway.empty, gates: open)!;
      expect(r.movesCooking, isFalse);
      expect(r.options, [NextWeek.same]);
      for (final c in NextWeek.values) {
        expect(applyNextWeek(Pathway.empty, c, open), Pathway.empty);
      }
    });

    test('at 1 session: no lighter; lighter does nothing', () {
      final r = spineReview(review: logging, pathway: Pathway.empty, gates: open, cookingNow: 1)!;
      expect(r.options, [NextWeek.same, NextWeek.stretch]);
      expect(applyNextWeek(Pathway.empty, NextWeek.lighter, open, cookingNow: 1), Pathway.empty);
      expect(applyNextWeek(Pathway.empty, NextWeek.stretch, open, cookingNow: 1).cookingChosen, 2);
    });

    test('at 6 sessions: no stretch (never above 6); stretch does nothing', () {
      final r = spineReview(review: logging, pathway: Pathway.empty, gates: open, cookingNow: 6)!;
      expect(r.options, [NextWeek.lighter, NextWeek.same]);
      expect(applyNextWeek(Pathway.empty, NextWeek.stretch, open, cookingNow: 6), Pathway.empty);
      expect(applyNextWeek(Pathway.empty, NextWeek.lighter, open, cookingNow: 6).cookingChosen, 5);
    });

    for (final e in holds.entries) {
      test('${e.key}: cooking stretch hidden and refused, lighter still eases', () {
        final r = spineReview(review: logging, pathway: Pathway.empty, gates: e.value, cookingNow: 3)!;
        expect(r.options, [NextWeek.lighter, NextWeek.same]);
        expect(applyNextWeek(Pathway.empty, NextWeek.stretch, e.value, cookingNow: 3), Pathway.empty);
        expect(applyNextWeek(Pathway.empty, NextWeek.lighter, e.value, cookingNow: 3).cookingChosen, 2);
      });
    }

    test('pace steady: no cooking stretch', () {
      final g = gatesFor(merged: pace(GoalPace.steady));
      expect(spineReview(review: logging, pathway: Pathway.empty, gates: g, cookingNow: 3)!.options, [
        NextWeek.lighter,
        NextWeek.same,
      ]);
    });

    test('with a step active the review moves the step, not cooking', () {
      final p = active(const ProcessGoal.days(3)).chooseCooking(4);
      final r = spineReview(review: logging, pathway: p, gates: open, cookingNow: 4)!;
      expect(r.movesCooking, isFalse);
      final next = applyNextWeek(p, NextWeek.lighter, open, cookingNow: 4);
      expect(next.cookingChosen, 4);
      expect(goalOf(next), const ProcessGoal.days(2));
    });
  });

  group('stretch never for a reduction the gates now protect, nor a phase 8 goal', () {
    StepCandidate cut() => const StepCandidate(
      id: 'cutDown:sweets',
      source: StepSource.cutDown,
      kind: 'sweets',
      direction: StepDirection.reduce,
      impact: .5,
      ease: .5,
      item: BaselineItem.sweets,
      baselineDays: 10,
      targetDays: 7,
    );

    test('a phase 8 cut-down goal: no stretch (phase 8 moves it), lighter still offered', () {
      final p = Pathway(
        active: ActiveStep(step: cut(), goal: const ProcessGoal.atMost(7), startedOn: DateTime.utc(2026, 12, 3)),
      );
      final r = spineReview(review: logging, pathway: p, gates: open, week: week)!;
      expect(r.options, [NextWeek.lighter, NextWeek.same]);
      expect(applyNextWeek(p, NextWeek.stretch, open), p);
    });

    test('a special phase 8 week is never judged', () {
      final p = Pathway(
        active: ActiveStep(step: cut(), goal: const ProcessGoal.atMost(7), startedOn: DateTime.utc(2026, 12, 3)),
      );
      final r = spineReview(
        review: logging,
        pathway: p,
        gates: open,
        week: WeekOutcome(start: DateTime.utc(2026, 12, 10), done: 12),
      )!;
      expect(r.step!.special, isTrue);
      expect(r.step!.goalMet, isNull);
      final judged = spineReview(
        review: logging,
        pathway: p,
        gates: open,
        week: WeekOutcome(start: DateTime.utc(2026, 12, 10), done: 12, met: false),
      )!;
      expect(judged.step!.special, isFalse);
      expect(judged.step!.goalMet, isFalse);
    });

    test('a habit step week with met null is still judged (only phase 8 weeks are special)', () {
      final r = spineReview(review: logging, pathway: active(const ProcessGoal.days(3)), gates: open, week: week)!;
      expect(r.step!.special, isFalse);
      expect(r.step!.goalMet, isTrue);
      expect(r.step!.direction, StepDirection.add);
    });

    for (final (name, g) in [
      ('eating gate', gatesFor(eating: true)),
      ('unanswered eating questions', gatesFor(unscreened: true)),
      ('under 18', gatesFor(birthDate: DateTime.utc(2010, 1, 1))),
    ]) {
      test('$name: a reduction or a swap never stretches; an add still may', () {
        final reduce = active(const ProcessGoal.atMost(3), direction: StepDirection.reduce, baselineDays: 5);
        final swap = active(const ProcessGoal.days(2), direction: StepDirection.swap, baselineDays: 5);
        for (final p in [reduce, swap]) {
          expect(
            spineReview(review: logging, pathway: p, gates: g)!.options,
            isNot(contains(NextWeek.stretch)),
            reason: p.active!.step.direction.name,
          );
          expect(applyNextWeek(p, NextWeek.stretch, g), p);
          expect(applyNextWeek(p, NextWeek.lighter, g), isNot(p), reason: 'easing is never held back');
        }
        final add = active(const ProcessGoal.days(3));
        expect(spineReview(review: logging, pathway: add, gates: g)!.options, contains(NextWeek.stretch));
      });
    }
  });
}

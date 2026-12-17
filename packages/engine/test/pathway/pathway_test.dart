// Pathway (pathway.dart), written from its doc comments, the evidence rules
// it cites (03 S3 one active change, S8 observe first, S12 history) and
// docs/phases/phase-10-spine.md Done criterion 7: one active step and at
// most one queued across every source; starting a second asks "replace or
// queue"; holds block any new step or stretch; history keeps each finished
// step.
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Thursday 17 December 2026.
final today = DateTime.utc(2026, 12, 17);

DateTime day(int offset) => addDays(today, offset);

final negativeScreen = EatingScreen(
  takenOn: today,
  positive: false,
  history: EatingDisorderHistory.no,
  restrictsForOtherReasons: false,
);

/// A screened, negative adult: no 0003 lock.
Profile adult({Set<Condition> conditions = const {}}) => Profile(
  birthDate: DateTime.utc(1990, 5, 5),
  eatingScreen: negativeScreen,
  conditions: conditions,
  sex: Sex.male,
  heightCm: 175,
  weightKg: 70,
);

PathGates gatesOf({
  Profile? profile,
  Dimensions merged = Dimensions.neutral,
  bool safetyPause = false,
  bool lowPeriod = false,
  bool pregnantOrTrying = false,
  bool bingeScreenPositive = false,
  bool Function(String kind)? cutDownAllowed,
}) => PathGates.of(
  safety: SafetyGates.of(profile ?? adult(), today),
  merged: merged,
  safetyPause: safetyPause,
  lowPeriod: lowPeriod,
  pregnantOrTrying: pregnantOrTrying,
  bingeScreenPositive: bingeScreenPositive,
  cutDownAllowed: cutDownAllowed,
);

final open = gatesOf();

/// The eating-disorder gate (a reported binge-eating disorder).
final eatingGated = gatesOf(profile: adult(conditions: {Condition.bingeEating}));

StepCandidate cand(
  String kind, {
  StepSource source = StepSource.habit,
  StepDirection direction = StepDirection.add,
  BaselineItem? item,
  int? baselineDays,
  int? targetDays,
  bool stretch = false,
  double impact = .6,
  double ease = .5,
}) => StepCandidate(
  id: '${source.name}:$kind',
  source: source,
  kind: kind,
  direction: direction,
  impact: impact,
  ease: ease,
  item: item,
  baselineDays: baselineDays,
  targetDays: targetDays,
  stretch: stretch,
);

final breakfast = cand('homeBreakfast', item: BaselineItem.breakfast, baselineDays: 2, targetDays: 3);
final fruit = cand('fruit', targetDays: 4);
final water = cand('waterAtLunch', direction: StepDirection.swap, targetDays: 3);
final cooking = cand('cooking', source: StepSource.planLoad, direction: StepDirection.plan, targetDays: 3);

/// The pathway in [o], failing the test when the start did not happen.
Pathway started(StartOutcome o) => switch (o) {
  Started(:final pathway) => pathway,
  _ => throw StateError('Expected Started, got $o'),
};

Pathway withActive(StepCandidate c, {Pathway from = Pathway.empty, DateTime? on, String? cue, String? action}) =>
    started(from.start(c, gates: open, today: on ?? today, cue: cue, action: action));

void main() {
  group('constants', () {
    test('observe for 2 weeks (03 S8) and keep 24 steps of history', () {
      expect(observeDays, 14);
      expect(historyMax, 24);
    });
  });

  group('daysObserved and stage', () {
    test('before setup: 0 days, observing', () {
      expect(Pathway.empty.daysObserved(today), 0);
      expect(Pathway.empty.stage(today, open), PathStage.observing);
    });

    test('the first day counts as day 1', () {
      final p = Pathway.empty.startObserving(today);
      expect(p.observingSince, today);
      expect(p.daysObserved(today), 1);
    });

    test('day 14 is still observing; day 15 offers the ladder (at and either side of observeDays)', () {
      final p = Pathway(observingSince: today);
      expect(p.stage(day(12), open), PathStage.observing, reason: 'day 13');
      expect(p.stage(day(13), open), PathStage.observing, reason: 'day 14');
      expect(p.stage(day(14), open), PathStage.choosing, reason: 'day 15');
      expect(p.stage(day(40), open), PathStage.choosing);
    });

    test('a step is active: stepping, even during observing and under a hold', () {
      final p = withActive(fruit, from: Pathway(observingSince: today));
      expect(p.stage(today, open), PathStage.stepping);
      expect(p.stage(today, gatesOf(lowPeriod: true)), PathStage.stepping);
    });

    test('a hold with no active step: held, also during observing', () {
      final p = Pathway(observingSince: today);
      expect(p.stage(today, gatesOf(safetyPause: true)), PathStage.held);
      expect(p.stage(day(30), gatesOf(lowPeriod: true)), PathStage.held);
      expect(
        p.stage(
          day(30),
          gatesOf(
            merged: const Dimensions(goal: GoalDimension(pace: GoalPace.noNewGoals)),
          ),
        ),
        PathStage.held,
      );
    });

    test('startObserving keeps the first day and drops the clock time', () {
      final p = Pathway.empty.startObserving(DateTime(2026, 12, 1, 15, 30));
      expect(p.observingSince, DateTime.utc(2026, 12, 1));
      expect(p.startObserving(today).observingSince, DateTime.utc(2026, 12, 1));
    });
  });

  group('start: the first step', () {
    test('starts with today as its start, the cue and the action', () {
      final o = Pathway.empty.start(
        fruit,
        gates: open,
        today: DateTime(2026, 12, 17, 18, 45),
        cue: 'I sit down for lunch',
        action: 'I eat a piece of fruit',
      );
      expect(o, isA<Started>());
      expect((o as Started).queued, isFalse);
      final a = o.pathway.active!;
      expect(a.step, fruit);
      expect(a.startedOn, today);
      expect(a.cue, 'I sit down for lunch');
      expect(a.action, 'I eat a piece of fruit');
    });

    test('an early if-then step is allowed while observing (01 line 210)', () {
      final p = Pathway(observingSince: today);
      expect(p.start(fruit, gates: open, today: today), isA<Started>());
    });

    test('the start never touches the original (immutable)', () {
      const p = Pathway.empty;
      p.start(fruit, gates: open, today: today);
      expect(p.active, isNull);
    });

    test('starting the queued step clears the queue', () {
      final p = Pathway(queued: fruit).start(fruit, gates: open, today: today);
      final path = started(p);
      expect(path.active!.step, fruit);
      expect(path.queued, isNull);
    });

    test('starting another step keeps a different queued one', () {
      final path = started(Pathway(queued: water).start(fruit, gates: open, today: today));
      expect(path.queued, water);
    });
  });

  group('start: the default weekly goal', () {
    test('no target: an open goal', () {
      expect(withActive(cand('x')).active!.goal, const ProcessGoal.open());
    });

    test('an add step: at least its target days', () {
      expect(withActive(cand('x', targetDays: 3)).active!.goal, const ProcessGoal.days(3));
    });

    test('a plan step: at least its target', () {
      expect(withActive(cooking).active!.goal, const ProcessGoal.days(3));
    });

    test('a swap step: at least its target (the days to make the swap)', () {
      expect(withActive(water).active!.goal, const ProcessGoal.days(3));
    });

    test('a reduce step: at most its target', () {
      final c = cand('sweets', direction: StepDirection.reduce, targetDays: 2);
      expect(withActive(c).active!.goal, const ProcessGoal.atMost(2));
    });

    test('a reduce step to zero stays at most 0', () {
      final c = cand('sweets', direction: StepDirection.reduce, targetDays: 0);
      expect(withActive(c).active!.goal, const ProcessGoal.atMost(0));
    });

    test('an add target of 0 is raised to at least 1 day', () {
      expect(withActive(cand('x', targetDays: 0)).active!.goal, const ProcessGoal.days(1));
    });

    test('an add target of 6 stays 6', () {
      expect(withActive(cand('x', targetDays: 6)).active!.goal, const ProcessGoal.days(6));
    });

    test('the suggested goal is never above 6 of 7 (Done criterion 4; 03 S9)', () {
      expect(stepGoalCap, 6);
      for (final c in [
        cand('x', targetDays: 7),
        cand('y', targetDays: 9),
        cand('w', direction: StepDirection.swap, targetDays: 7),
        cand('p', source: StepSource.planLoad, direction: StepDirection.plan, targetDays: 7),
      ]) {
        expect(withActive(c).active!.goal, const ProcessGoal.days(6), reason: c.id);
      }
    });

    test('a ceiling is not capped at 7: phase 8 counts per week', () {
      final c = cand('sweets', direction: StepDirection.reduce, targetDays: 12);
      expect(withActive(c).active!.goal, const ProcessGoal.atMost(12));
    });

    test('the person may still choose 7', () {
      final p = started(Pathway.empty.start(fruit, gates: open, today: today, goal: const ProcessGoal.days(7)));
      expect(p.active!.goal, const ProcessGoal.days(7));
    });

    test('under words-only the default goal is open (no number)', () {
      final words = gatesOf(
        merged: const Dimensions(feedback: FeedbackDimension(form: FeedbackForm.words)),
      );
      expect(words.wordsOnly, isTrue);
      expect(started(Pathway.empty.start(fruit, gates: words, today: today)).active!.goal, const ProcessGoal.open());
    });

    test('an explicit goal wins over the default', () {
      final p = started(Pathway.empty.start(fruit, gates: open, today: today, goal: const ProcessGoal.open()));
      expect(p.active!.goal, const ProcessGoal.open());
    });
  });

  group('start: one active step, replace or queue (SG-16)', () {
    final one = withActive(breakfast, on: day(-10), cue: 'cue A', action: 'act A');

    test('ask (the default): NeedsChoice with the active and the wanted step, nothing changed', () {
      final o = one.start(fruit, gates: open, today: today);
      expect(o, isA<NeedsChoice>());
      final c = o as NeedsChoice;
      expect(c.active, one.active);
      expect(c.wanted, fruit);
    });

    test('replace: the old step goes to history as replaced, the new one starts today', () {
      final p = started(one.start(fruit, gates: open, today: today, mode: StartMode.replace));
      expect(p.active!.step, fruit);
      expect(p.active!.startedOn, today);
      expect(p.history, [
        StepRecord(
          id: breakfast.id,
          source: breakfast.source,
          kind: breakfast.kind,
          startedOn: day(-10),
          endedOn: today,
          end: StepEnd.replaced,
        ),
      ]);
      expect(p.stepsClimbed, 0);
    });

    test('replace with the queued step clears the queue', () {
      final queued = started(one.start(fruit, gates: open, today: today, mode: StartMode.queue));
      final p = started(queued.start(fruit, gates: open, today: today, mode: StartMode.replace));
      expect(p.active!.step, fruit);
      expect(p.queued, isNull);
    });

    test('replace keeps a different queued step', () {
      final queued = started(one.start(water, gates: open, today: today, mode: StartMode.queue));
      final p = started(queued.start(fruit, gates: open, today: today, mode: StartMode.replace));
      expect(p.queued, water);
    });

    test('queue: the active step stays, the new one waits, Started.queued is true', () {
      final o = one.start(fruit, gates: open, today: today, mode: StartMode.queue);
      expect(o, isA<Started>());
      expect((o as Started).queued, isTrue);
      expect(o.pathway.active, one.active);
      expect(o.pathway.queued, fruit);
      expect(o.pathway.history, isEmpty);
    });

    test('at most one queued: a newer queue replaces the older', () {
      final a = started(one.start(fruit, gates: open, today: today, mode: StartMode.queue));
      final b = started(a.start(water, gates: open, today: today, mode: StartMode.queue));
      expect(b.queued, water);
      expect(b.active, one.active);
    });

    test('the same step again keeps its start and updates the plan, whatever the mode', () {
      for (final mode in StartMode.values) {
        final o = one.start(
          breakfast,
          gates: open,
          today: today,
          cue: 'cue B',
          goal: const ProcessGoal.days(4),
          mode: mode,
        );
        final p = started(o);
        expect(p.active!.startedOn, day(-10), reason: mode.name);
        expect(p.active!.cue, 'cue B', reason: mode.name);
        expect(p.active!.action, 'act A', reason: mode.name);
        expect(p.active!.goal, const ProcessGoal.days(4), reason: mode.name);
        expect(p.history, isEmpty, reason: mode.name);
        expect(p.queued, isNull, reason: mode.name);
      }
    });

    test('the same step again without a goal keeps the current goal', () {
      final withGoal = one.withGoal(const ProcessGoal.days(5));
      final p = started(withGoal.start(breakfast, gates: open, today: today));
      expect(p.active!.goal, const ProcessGoal.days(5));
    });

    test('never two active: across every source, starting another always asks', () {
      for (final c in [
        cand('a', source: StepSource.condition),
        cand('b', source: StepSource.planLoad, direction: StepDirection.plan),
        cand('c'),
      ]) {
        expect(
          one.start(c, gates: open, today: today),
          isA<NeedsChoice>(),
          reason: c.id,
        );
      }
    });
  });

  group('start: holds and gates (Done criterion 7)', () {
    for (final (name, g) in [
      ('safety pause', gatesOf(safetyPause: true)),
      ('low period', gatesOf(lowPeriod: true)),
      (
        'no new goals',
        gatesOf(
          merged: const Dimensions(goal: GoalDimension(pace: GoalPace.noNewGoals)),
        ),
      ),
    ]) {
      test('$name: HeldBack with the holds, in every mode, nothing changes', () {
        for (final mode in StartMode.values) {
          for (final from in [Pathway.empty, withActive(breakfast)]) {
            final o = from.start(fruit, gates: g, today: today, mode: mode);
            expect(o, isA<HeldBack>(), reason: '${mode.name}, active ${from.active != null}');
            expect((o as HeldBack).holds, g.holds);
            expect(from.active?.step, isNot(fruit));
          }
        }
      });
    }

    test('a refused step is NotAllowed even under a hold (allows() is checked first)', () {
      final g = gatesOf(profile: adult(conditions: {Condition.bingeEating}), safetyPause: true);
      expect(Pathway.empty.start(water, gates: g, today: today), isA<NotAllowed>());
      expect(Pathway.empty.start(fruit, gates: gatesOf(safetyPause: true), today: today), isA<HeldBack>());
    });

    test('a step the gates refuse: NotAllowed in every mode', () {
      for (final mode in StartMode.values) {
        expect(
          withActive(breakfast).start(water, gates: eatingGated, today: today, mode: mode),
          isA<NotAllowed>(),
          reason: mode.name,
        );
        expect(Pathway.empty.start(water, gates: eatingGated, today: today, mode: mode), isA<NotAllowed>());
      }
    });

    test('a stretch step is refused when the pace does not allow stretch', () {
      final steady = gatesOf(
        merged: const Dimensions(goal: GoalDimension(pace: GoalPace.steady)),
      );
      expect(steady.mayStart, isTrue);
      final s = cand('wholeDays', source: StepSource.planLoad, direction: StepDirection.plan, stretch: true);
      expect(Pathway.empty.start(s, gates: steady, today: today), isA<NotAllowed>());
      expect(Pathway.empty.start(s, gates: open, today: today), isA<Started>());
    });

    test('a cut-down step starts only with phase 8 eligibility for its kind', () {
      final c = cand('sweets', source: StepSource.cutDown, direction: StepDirection.reduce, targetDays: 3);
      expect(Pathway.empty.start(c, gates: open, today: today), isA<NotAllowed>());
      expect(
        Pathway.empty.start(
          c,
          gates: gatesOf(cutDownAllowed: (k) => k == 'sweets'),
          today: today,
        ),
        isA<Started>(),
      );
    });

    test('under the eating gate regular meals come first (gaps S1): another add step is NotAllowed until then', () {
      expect(eatingGated.regularEatingFirst, isTrue);
      expect(Pathway.empty.start(fruit, gates: eatingGated, today: today), isA<NotAllowed>());
      final regular = cand('regularMeals');
      expect(regular.id, regularMealsId);
      final p = started(Pathway.empty.start(regular, gates: eatingGated, today: today));
      expect(p.active!.step.id, regularMealsId);
      // Regular meals active: an add step may only queue behind it, never
      // ask to replace it or replace it.
      expect(p.start(fruit, gates: eatingGated, today: today), isA<NotAllowed>());
      expect(p.start(fruit, gates: eatingGated, today: today, mode: StartMode.replace), isA<NotAllowed>());
      expect(started(p.start(fruit, gates: eatingGated, today: today, mode: StartMode.queue)).queued, fruit);
      // Regular meals climbed: an add step starts.
      final climbed = p.end(day(30), StepEnd.climbed);
      expect(climbed.start(fruit, gates: eatingGated, today: day(30)), isA<Started>());
      // Stopped or replaced is not climbed: still regular meals first.
      expect(p.end(day(30), StepEnd.stopped).start(fruit, gates: eatingGated, today: day(30)), isA<NotAllowed>());
    });

    test('a condition asking for regular eating first does the same without the eating gate', () {
      final g = gatesOf(merged: const Dimensions(goal: GoalDimension(regularEatingFirst: true)));
      expect(g.regularEatingFirst, isTrue);
      expect(Pathway.empty.start(fruit, gates: g, today: today), isA<NotAllowed>());
      expect(Pathway.empty.start(cand('regularMeals'), gates: g, today: today), isA<Started>());
    });

    test('changing the cue of the active step is not a new step: a hold does not block it', () {
      // adherence.dart: "a hold ... removes every 'more' offer, never the
      // easier one", and the easier offer is "Make it easier, or change
      // the cue?". Holds block a new step or a stretch (criterion 7), not
      // a new if-then plan for the step already running.
      final p = withActive(breakfast, cue: 'cue A');
      final o = p.start(breakfast, gates: gatesOf(lowPeriod: true), today: today, cue: 'cue B');
      expect(o, isA<Started>());
      expect((o as Started).pathway.active!.cue, 'cue B');
    });
  });

  group('end', () {
    final one = withActive(breakfast, on: day(-21));

    for (final end in StepEnd.values) {
      test('${end.name}: the active step goes to history with today as its end', () {
        final p = one.end(DateTime(2026, 12, 17, 22, 10), end);
        expect(p.active, isNull);
        expect(p.history.single.id, breakfast.id);
        expect(p.history.single.source, StepSource.habit);
        expect(p.history.single.kind, breakfast.kind);
        expect(p.history.single.startedOn, day(-21));
        expect(p.history.single.endedOn, today);
        expect(p.history.single.end, end);
        expect(p.history.single.weeks, 3);
      });
    }

    test('nothing active: unchanged', () {
      final p = Pathway(observingSince: today);
      expect(identical(p.end(today, StepEnd.climbed), p), isTrue);
    });

    test('a queued step is not started on its own when the active one ends (0012: always asked)', () {
      final q = started(one.start(fruit, gates: open, today: today, mode: StartMode.queue));
      final p = q.end(today, StepEnd.climbed);
      expect(p.active, isNull);
      expect(p.queued, fruit);
    });

    test('stepsClimbed counts only climbed steps', () {
      var p = one.end(today, StepEnd.climbed);
      p = withActive(fruit, from: p).end(today, StepEnd.stopped);
      p = withActive(water, from: p).end(today, StepEnd.replaced);
      p = withActive(cooking, from: p).end(today, StepEnd.climbed);
      expect(p.stepsClimbed, 2);
      expect(p.history.map((r) => r.end), [StepEnd.climbed, StepEnd.stopped, StepEnd.replaced, StepEnd.climbed]);
    });
  });

  group('done: what the ladder leaves out', () {
    test('climbed, active, queued and paused ids; not stopped or replaced ones', () {
      var p = withActive(breakfast).end(today, StepEnd.climbed);
      p = withActive(fruit, from: p).end(today, StepEnd.stopped);
      p = withActive(water, from: p).end(today, StepEnd.replaced);
      p = withActive(cooking, from: p);
      p = started(p.start(cand('q'), gates: open, today: today, mode: StartMode.queue));
      expect(p.done, {breakfast.id, cooking.id, 'habit:q'});
      final paused = p.pause(today);
      expect(paused.done, {breakfast.id, cooking.id, 'habit:q'});
    });

    test('empty path: nothing done', () {
      expect(Pathway.empty.done, isEmpty);
      expect(Pathway.empty.stepsClimbed, 0);
    });
  });

  group('history cap', () {
    Pathway climbedTimes(int n) {
      var p = Pathway.empty;
      for (var i = 0; i < n; i++) {
        p = withActive(cand('s$i'), from: p, on: day(i)).end(day(i + 7), StepEnd.climbed);
      }
      return p;
    }

    test('23 and 24 steps are all kept', () {
      expect(climbedTimes(23).history, hasLength(23));
      final p = climbedTimes(historyMax);
      expect(p.history, hasLength(historyMax));
      expect(p.history.first.id, 'habit:s0');
    });

    test('the 25th drops the oldest, order oldest first', () {
      final p = climbedTimes(historyMax + 1);
      expect(p.history, hasLength(historyMax));
      expect(p.history.first.id, 'habit:s1');
      expect(p.history.last.id, 'habit:s24');
    });

    test('30 steps keep the last 24', () {
      final p = climbedTimes(30);
      expect(p.history.map((r) => r.id), [for (var i = 6; i < 30; i++) 'habit:s$i']);
    });

    test('a replace also respects the cap', () {
      var p = climbedTimes(historyMax);
      p = withActive(fruit, from: p);
      p = started(p.start(water, gates: open, today: today, mode: StartMode.replace));
      expect(p.history, hasLength(historyMax));
      expect(p.history.last.id, fruit.id);
      expect(p.history.last.end, StepEnd.replaced);
    });
  });

  group('StepRecord.weeks: whole weeks', () {
    StepRecord rec(int days) => StepRecord(
      id: 'habit:x',
      source: StepSource.habit,
      kind: 'x',
      startedOn: today,
      endedOn: day(days),
      end: StepEnd.climbed,
    );

    test('0, 6, 7, 8, 13, 14 days', () {
      expect(rec(0).weeks, 0);
      expect(rec(6).weeks, 0);
      expect(rec(7).weeks, 1);
      expect(rec(8).weeks, 1);
      expect(rec(13).weeks, 1);
      expect(rec(14).weeks, 2);
    });
  });

  group('pause and resume (03 S7; 0012 §3)', () {
    final one = withActive(breakfast, on: day(-5), cue: 'c', action: 'a').withGoal(const ProcessGoal.days(4));

    test('pause puts the step aside with nothing in history', () {
      final p = one.pause(DateTime(2026, 12, 17, 20, 15));
      expect(p.active, isNull);
      expect(p.pausedStep, one.active);
      expect(p.pausedOn, today);
      expect(p.history, isEmpty);
    });

    test('pause with nothing active: unchanged', () {
      expect(identical(Pathway.empty.pause(today), Pathway.empty), isTrue);
    });

    test('resume restores the same step, goal and plan, counting from the resume day', () {
      final p = one.pause(today).resume(open, day(3));
      expect(p.active!.step, one.active!.step);
      expect(p.active!.goal, one.active!.goal);
      expect(p.active!.cue, 'c');
      expect(p.active!.action, 'a');
      expect(p.active!.startedOn, day(3));
      expect(p.pausedStep, isNull);
    });

    test('resume under words-only brings the goal back open', () {
      final words = gatesOf(
        merged: const Dimensions(feedback: FeedbackDimension(form: FeedbackForm.words)),
      );
      expect(one.pause(today).resume(words, day(1)).active!.goal, const ProcessGoal.open());
    });

    test('resume is blocked by every hold', () {
      for (final g in [
        gatesOf(safetyPause: true),
        gatesOf(lowPeriod: true),
        gatesOf(
          merged: const Dimensions(goal: GoalDimension(pace: GoalPace.noNewGoals)),
        ),
      ]) {
        final p = one.pause(today);
        final r = p.resume(g, day(3));
        expect(r.active, isNull);
        expect(r.pausedStep, one.active);
      }
    });

    test('pausing is never held back by a hold', () {
      // pause takes no gates: putting a step aside is always possible.
      expect(one.pause(today).active, isNull);
    });

    test('resume with nothing paused: unchanged', () {
      expect(identical(one.resume(open, today), one), isTrue);
    });

    test('resume never restores a step the gates now refuse (0003: tighten, never loosen)', () {
      final reduce = cand('sweets', direction: StepDirection.reduce, targetDays: 3);
      final p = withActive(reduce).pause(today);
      // The eating-disorder answers arrive while the step is paused.
      final r = p.resume(eatingGated, today);
      expect(r.active, isNull, reason: 'a reduction under the eating gate');
      expect(r.pausedStep, p.pausedStep);
    });

    test('resume counts from the resume day, so paused days never count as days not done', () {
      final paused = one.pause(today);
      for (final away in [0, 1, 6, 10, 30]) {
        final r = paused.resume(open, day(away));
        expect(r.active!.startedOn, day(away), reason: 'away $away');
        expect(r.active!.goal, one.active!.goal);
        expect(r.active!.cue, 'c');
        expect(r.pausedOn, isNull);
        expect(r.pausedStep, isNull);
      }
    });

    test('resume with a clock time reads it as the calendar day', () {
      final r = one.pause(today).resume(open, DateTime(2026, 12, 27, 23, 50));
      expect(r.active!.startedOn, day(10));
    });

    test('a paused step that another start replaces is kept in history as replaced (criterion 7)', () {
      final p = started(one.pause(day(-2)).start(fruit, gates: open, today: today));
      expect(p.active!.step, fruit);
      expect(p.pausedStep, isNull);
      expect(p.pausedOn, isNull);
      expect(p.history.single.id, breakfast.id);
      expect(p.history.single.startedOn, day(-5));
      expect(p.history.single.endedOn, today);
      expect(p.history.single.end, StepEnd.replaced);
    });

    test('starting the paused step itself resumes it with no history row', () {
      final p = started(one.pause(today).start(breakfast, gates: open, today: day(2)));
      expect(p.active!.step, breakfast);
      expect(p.history, isEmpty);
      expect(p.pausedStep, isNull);
    });

    test('end with nothing active ends the paused step', () {
      for (final end in StepEnd.values) {
        final p = one.pause(day(-1)).end(today, end);
        expect(p.pausedStep, isNull);
        expect(p.pausedOn, isNull);
        expect(p.history.single.id, breakfast.id);
        expect(p.history.single.end, end);
        expect(p.history.single.endedOn, today);
      }
    });

    test('end with a step active leaves a paused one alone', () {
      final both = Pathway(
        active: ActiveStep(step: fruit, goal: const ProcessGoal.days(4), startedOn: day(-1)),
        pausedStep: one.active,
        pausedOn: day(-1),
      );
      final p = both.end(today, StepEnd.stopped);
      expect(p.active, isNull);
      expect(p.history.single.id, fruit.id);
      expect(p.pausedStep, one.active);
      expect(p.pausedOn, day(-1));
    });
  });

  group('the other changes', () {
    test('withGoal changes only the active goal; no active step: unchanged', () {
      final p = withActive(breakfast);
      expect(p.withGoal(const ProcessGoal.days(5)).active!.goal, const ProcessGoal.days(5));
      expect(p.withGoal(const ProcessGoal.days(5)).active!.startedOn, today);
      expect(identical(Pathway.empty.withGoal(const ProcessGoal.days(5)), Pathway.empty), isTrue);
    });

    test('withPathGoal sets the goal', () {
      const g = PathGoal(why: Why.energy, outcomes: {Goal.everydayHealth});
      expect(Pathway.empty.withPathGoal(g).goal, g);
    });

    test('acceptTimes merges, the newer time per slot wins', () {
      final p = Pathway.empty.acceptTimes({MealSlot.lunch: '13:30', MealSlot.dinner: '19:00'}).acceptTimes({
        MealSlot.dinner: '19:45',
      });
      expect(p.acceptedTimes, {MealSlot.lunch: '13:30', MealSlot.dinner: '19:45'});
    });

    test('chooseCooking accepts 0 to 7 and refuses -1 and 8', () {
      expect(Pathway.empty.chooseCooking(0).cookingChosen, 0);
      expect(Pathway.empty.chooseCooking(7).cookingChosen, 7);
      expect(Pathway.empty.chooseCooking(3).cookingChosen, 3);
      expect(() => Pathway.empty.chooseCooking(-1), throwsArgumentError);
      expect(() => Pathway.empty.chooseCooking(8), throwsArgumentError);
    });

    test('dropQueued drops only the queue', () {
      final p = started(withActive(breakfast).start(fruit, gates: open, today: today, mode: StartMode.queue));
      final d = p.dropQueued();
      expect(d.queued, isNull);
      expect(d.active, p.active);
    });
  });

  group('JSON', () {
    Pathway full() {
      var p = Pathway.empty
          .startObserving(day(-60))
          .withPathGoal(const PathGoal(why: Why.energy, outcomes: {Goal.everydayHealth}));
      p = withActive(fruit, from: p, on: day(-50)).end(day(-30), StepEnd.climbed);
      p = withActive(water, from: p, on: day(-30)).end(day(-20), StepEnd.stopped);
      p = withActive(
        cand(
          'sweets',
          source: StepSource.condition,
          direction: StepDirection.reduce,
          item: BaselineItem.sweets,
          baselineDays: 5,
          targetDays: 3,
          impact: .25,
          ease: 1,
        ),
        from: p,
        on: day(-10),
        cue: 'after dinner',
        action: 'I have tea',
      );
      p = started(
        p.start(
          cand('wholeDays', source: StepSource.planLoad, direction: StepDirection.plan, stretch: true, targetDays: 2),
          gates: open,
          today: today,
          mode: StartMode.queue,
        ),
      );
      return p.acceptTimes({MealSlot.breakfast: '07:30', MealSlot.dinner: '19:15'}).chooseCooking(4);
    }

    test('a full path round-trips through jsonEncode / jsonDecode', () {
      final p = full();
      final back = Pathway.fromJson((jsonDecode(jsonEncode(p.toJson())) as Map).cast());
      expect(back, p);
      expect(back.hashCode, p.hashCode);
      expect(back.active!.goal, const ProcessGoal.atMost(3));
      expect(back.queued!.stretch, isTrue);
      expect(back.history, hasLength(2));
    });

    test('a paused step round-trips', () {
      final p = full().pause(today);
      final back = Pathway.fromJson((jsonDecode(jsonEncode(p.toJson())) as Map).cast());
      expect(back, p);
      expect(back.pausedStep, isNotNull);
    });

    test('every goal form round-trips inside a step', () {
      for (final g in [const ProcessGoal.open(), const ProcessGoal.days(1), const ProcessGoal.atMost(0)]) {
        final p = withActive(breakfast).withGoal(g);
        expect(Pathway.fromJson((jsonDecode(jsonEncode(p.toJson())) as Map).cast()).active!.goal, g);
      }
    });

    test('the empty path round-trips and writes no empty optional keys', () {
      final j = Pathway.empty.toJson();
      expect(j.containsKey('observingSince'), isFalse);
      expect(j.containsKey('active'), isFalse);
      expect(j.containsKey('queued'), isFalse);
      expect(j.containsKey('pausedStep'), isFalse);
      expect(j.containsKey('cookingChosen'), isFalse);
      expect(Pathway.fromJson(j), Pathway.empty);
    });

    test('a minimal map reads as the empty path', () {
      expect(Pathway.fromJson(const {}), Pathway.empty);
    });

    test('history holds ids and dates only (0015 criterion 5)', () {
      final h = (full().toJson()['history'] as List).cast<Map<String, Object?>>();
      for (final r in h) {
        expect(r.keys.toSet(), {'id', 'source', 'kind', 'startedOn', 'endedOn', 'end'});
      }
    });

    test('dates are stored as yyyy-mm-dd', () {
      final j = full().toJson();
      expect(j['observingSince'], '2026-10-18');
      expect((j['active'] as Map)['startedOn'], '2026-12-07');
    });

    test('integer impact and ease read back as doubles', () {
      final j = withActive(breakfast).toJson();
      final step = ((j['active'] as Map)['step'] as Map).cast<String, Object?>();
      step['impact'] = 1;
      step['ease'] = 0;
      final back = Pathway.fromJson(j);
      expect(back.active!.step.impact, 1.0);
      expect(back.active!.step.ease, 0.0);
    });

    group('malformed input throws a FormatException', () {
      Map<String, Object?> good() => (jsonDecode(jsonEncode(full().toJson())) as Map).cast();

      final cases = <String, void Function(Map<String, Object?>)>{
        'observingSince is not a date': (j) => j['observingSince'] = '17/12/2026',
        'observingSince is no such date': (j) => j['observingSince'] = '2026-02-30',
        'observingSince is a number': (j) => j['observingSince'] = 20261217,
        'active is a string': (j) => j['active'] = 'fruit',
        'queued has an unknown source': (j) => (j['queued'] as Map)['source'] = 'magic',
        'queued has an unknown direction': (j) => (j['queued'] as Map)['direction'] = 'sideways',
        'queued has no id': (j) => (j['queued'] as Map).remove('id'),
        'queued impact is a string': (j) => (j['queued'] as Map)['impact'] = 'high',
        'active has an unknown item': (j) => ((j['active'] as Map)['step'] as Map)['item'] = 'caviar',
        'active goal has no number': (j) => (j['active'] as Map)['goal'] = <String, Object?>{},
        'history is a map': (j) => j['history'] = <String, Object?>{},
        'a history row is a string': (j) => j['history'] = ['x'],
        'a history row has an unknown end': (j) => ((j['history'] as List).first as Map)['end'] = 'failed',
        'acceptedTimes has an unknown slot': (j) => j['acceptedTimes'] = {'brunch': '10:00'},
        'acceptedTimes value is a number': (j) => j['acceptedTimes'] = {'lunch': 1300},
        'cookingChosen is a string': (j) => j['cookingChosen'] = 'four',
      };
      for (final MapEntry(key: name, value: mutate) in cases.entries) {
        test(name, () {
          final j = good();
          mutate(j);
          expect(() => Pathway.fromJson(j), throwsFormatException);
        });
      }

      for (final (name, mutate) in <(String, void Function(Map<String, Object?>))>[
        ('a weekly goal of 9 days', (j) => (j['active'] as Map)['goal'] = {'days': 9}),
        ('a weekly goal of 0 days', (j) => (j['active'] as Map)['goal'] = {'days': 0}),
        ('a ceiling below 0', (j) => (j['active'] as Map)['goal'] = {'atMost': -1}),
        ('a ceiling that is not a number', (j) => (j['active'] as Map)['goal'] = {'atMost': 'two'}),
        ('cooking evenings 12', (j) => j['cookingChosen'] = 12),
        ('cooking evenings -1', (j) => j['cookingChosen'] = -1),
        ('impact 3', (j) => (j['queued'] as Map)['impact'] = 3),
        ('ease -0.5', (j) => (j['queued'] as Map)['ease'] = -.5),
        ('pausedOn is not a date', (j) => j['pausedOn'] = 'yesterday'),
      ]) {
        test(name, () {
          final j = good();
          mutate(j);
          expect(() => Pathway.fromJson(j), throwsFormatException);
        });
      }

      test('the edges are accepted: 1 and 7 days, a ceiling of 0 or 12, cooking 0 and 7', () {
        for (final goal in [
          {'days': 1},
          {'days': 7},
          {'atMost': 0},
          {'atMost': 12},
        ]) {
          final j = good();
          (j['active'] as Map)['goal'] = goal;
          expect(() => Pathway.fromJson(j), returnsNormally, reason: '$goal');
        }
        for (final c in [0, 7]) {
          final j = good()..['cookingChosen'] = c;
          expect(Pathway.fromJson(j).cookingChosen, c);
        }
      });
    });
  });

  group('reconciled: the path after a protection switched on (0003: tighten, never loosen)', () {
    final reduce = cand('sweets', direction: StepDirection.reduce, item: BaselineItem.sweets, targetDays: 3);
    final swap = water;
    final alcohol = cand(
      'drinkLess',
      source: StepSource.condition,
      direction: StepDirection.reduce,
      item: BaselineItem.alcohol,
      targetDays: 2,
    );
    final alcoholAdd = cand('alcoholFreeDays', source: StepSource.condition, item: BaselineItem.alcohol, targetDays: 3);
    final cut = cand('sweets', source: StepSource.cutDown, direction: StepDirection.reduce, targetDays: 5);
    final wholeDays = cand('wholeDays', source: StepSource.planLoad, direction: StepDirection.plan, stretch: true);
    final cutOk = gatesOf(cutDownAllowed: (k) => k == 'sweets');

    Pathway activeWith(StepCandidate c, {PathGates? gates, ProcessGoal? goal}) =>
        started(Pathway.empty.start(c, gates: gates ?? open, today: day(-10), goal: goal));

    void expectStopped(Pathway before, Pathway after, StepCandidate c) {
      expect(after.active, isNull, reason: c.id);
      expect(after.history.last.id, c.id);
      expect(after.history.last.end, StepEnd.stopped);
      expect(after.history.last.endedOn, today);
      expect(after.stepsClimbed, before.stepsClimbed);
    }

    final gatesOn = <String, (PathGates, List<StepCandidate>)>{
      'eating gate (reported binge eating)': (eatingGated, [reduce, swap]),
      'eating gate (binge screen positive)': (gatesOf(bingeScreenPositive: true), [reduce, swap]),
      'eating questions not answered': (
        gatesOf(
          profile: Profile(birthDate: DateTime.utc(1990, 5, 5), sex: Sex.male, heightCm: 175, weightKg: 70),
        ),
        [reduce, swap],
      ),
      'under 18': (
        gatesOf(
          profile: Profile(
            birthDate: DateTime.utc(2009, 6, 1),
            eatingScreen: negativeScreen,
            sex: Sex.male,
            heightCm: 175,
            weightKg: 70,
          ),
        ),
        [reduce, swap, alcoholAdd],
      ),
      'age not known': (
        gatesOf(
          profile: Profile(eatingScreen: negativeScreen, sex: Sex.male, heightCm: 175, weightKg: 70),
        ),
        [reduce, swap],
      ),
      'trying to conceive': (gatesOf(pregnantOrTrying: true), [alcohol, alcoholAdd]),
      'pregnant (from the profile)': (
        gatesOf(
          profile: Profile(
            birthDate: DateTime.utc(1990, 5, 5),
            eatingScreen: negativeScreen,
            sex: Sex.female,
            pregnancy: Pregnancy.pregnant,
            heightCm: 165,
            weightKg: 60,
          ),
        ),
        [alcohol, alcoholAdd],
      ),
      'alcohol "not at all" (a condition)': (
        gatesOf(merged: const Dimensions(foodRange: FoodRangeDimension(alcoholAbsent: true))),
        [alcohol, alcoholAdd],
      ),
    };

    for (final MapEntry(key: name, value: (g, refused)) in gatesOn.entries) {
      test('$name: an active step it refuses ends as stopped; a paused one too; a queued one is dropped', () {
        for (final c in refused) {
          expect(g.allows(c), isFalse, reason: '$name ${c.id}');
          final a = activeWith(c);
          expectStopped(a, a.reconciled(g, today), c);

          final paused = a.pause(day(-2));
          final r = paused.reconciled(g, today);
          expect(r.pausedStep, isNull, reason: c.id);
          expect(r.pausedOn, isNull);
          expect(r.history.last.id, c.id);
          expect(r.history.last.end, StepEnd.stopped);

          final q = started(withActive(fruit).start(c, gates: open, today: today, mode: StartMode.queue));
          final rq = q.reconciled(g, today);
          expect(rq.queued, isNull, reason: c.id);
        }
      });

      test('$name: an allowed add step stays, its goal open when numbers are words-only', () {
        final a = activeWith(fruit, goal: const ProcessGoal.days(4));
        final r = a.reconciled(g, today);
        expect(r.active!.step, fruit);
        expect(r.active!.goal, g.wordsOnly ? const ProcessGoal.open() : const ProcessGoal.days(4));
        expect(r.history, isEmpty);
      });
    }

    test('phase 8 withdraws a kind: the cut-down step ends as stopped', () {
      final a = activeWith(cut, gates: cutOk);
      expect(a.reconciled(cutOk, today), a);
      expectStopped(a, a.reconciled(open, today), cut);
    });

    test('a words-only condition: the step stays, its numbered goal becomes open', () {
      final words = gatesOf(
        merged: const Dimensions(feedback: FeedbackDimension(form: FeedbackForm.words)),
      );
      for (final g in [const ProcessGoal.days(3), const ProcessGoal.atMost(2)]) {
        final a = activeWith(reduce, goal: g);
        final r = a.reconciled(words, today);
        expect(r.active!.step, reduce);
        expect(r.active!.goal, const ProcessGoal.open());
        expect(r.active!.startedOn, a.active!.startedOn);
      }
    });

    test('a pace that allows no stretch: an active stretch step ends as stopped', () {
      final steady = gatesOf(
        merged: const Dimensions(goal: GoalDimension(pace: GoalPace.steady)),
      );
      final a = activeWith(wholeDays);
      expectStopped(a, a.reconciled(steady, today), wholeDays);
    });

    test('a hold alone stops nothing that is not a stretch, and leaves the queue', () {
      final q = started(withActive(fruit).start(water, gates: open, today: today, mode: StartMode.queue));
      for (final g in [gatesOf(safetyPause: true), gatesOf(lowPeriod: true)]) {
        expect(q.reconciled(g, today), q);
      }
    });

    test('nothing switched on: the path is unchanged', () {
      for (final p in [Pathway.empty, withActive(reduce), withActive(water).pause(today)]) {
        expect(p.reconciled(open, today), p);
      }
    });

    test('reconciling twice changes nothing more', () {
      final a = activeWith(reduce);
      final once = a.reconciled(eatingGated, today);
      expect(once.reconciled(eatingGated, day(3)), once);
    });

    test('a clock time is read as the calendar day', () {
      final r = activeWith(reduce).reconciled(eatingGated, DateTime(2026, 12, 17, 23, 59));
      expect(r.history.last.endedOn, today);
    });
  });

  group('chooseCooking sets an active cooking step\'s goal (0013 Q3: one number)', () {
    final cookingStep = cand('cooking', source: StepSource.planLoad, direction: StepDirection.plan, targetDays: 3);

    test('the cooking step\'s goal follows the number', () {
      final p = withActive(cookingStep).chooseCooking(5);
      expect(p.cookingChosen, 5);
      expect(p.active!.goal, const ProcessGoal.days(5));
    });

    test('0 evenings keeps the goal at least 1; 7 is the person\'s to choose', () {
      expect(withActive(cookingStep).chooseCooking(0).active!.goal, const ProcessGoal.days(1));
      expect(withActive(cookingStep).chooseCooking(7).active!.goal, const ProcessGoal.days(7));
    });

    test('an open cooking goal stays open', () {
      final p = withActive(cookingStep).withGoal(const ProcessGoal.open()).chooseCooking(4);
      expect(p.active!.goal, const ProcessGoal.open());
      expect(p.cookingChosen, 4);
    });

    test('another step\'s goal is not touched', () {
      final p = withActive(breakfast).chooseCooking(5);
      expect(p.active!.goal, const ProcessGoal.days(3));
      final otherPlan = withActive(
        cand('lunchToo', source: StepSource.planLoad, direction: StepDirection.plan, targetDays: 2),
      );
      expect(otherPlan.chooseCooking(5).active!.goal, const ProcessGoal.days(2));
    });
  });

  group('equality', () {
    test('equal paths are equal with equal hashes; acceptedTimes order does not matter', () {
      final a = Pathway(observingSince: today, acceptedTimes: {MealSlot.lunch: '13:00', MealSlot.dinner: '19:00'});
      final b = Pathway(observingSince: today, acceptedTimes: {MealSlot.dinner: '19:00', MealSlot.lunch: '13:00'});
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('a different field makes them different', () {
      final a = withActive(breakfast);
      expect(a, isNot(a.withGoal(const ProcessGoal.days(6))));
      expect(a, isNot(a.chooseCooking(2)));
      expect(a, isNot(a.end(today, StepEnd.stopped)));
      expect(a, isNot(a.acceptTimes({MealSlot.lunch: '12:00'})));
    });
  });
}

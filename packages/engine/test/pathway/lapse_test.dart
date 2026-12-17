// Lapse and welcome-back on the step (lapse.dart), written from its doc
// comments and docs/phases/phase-10-spine.md Done criterion 11: lapse and
// welcome-back act on the step (keep, previous rung or lower target,
// pause), with the script from the merged lapse dimension; spine gap SG-15
// and 0012 §5 (day 14: simplify or pause).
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

PathGates scripted(LapseScript s) => gatesFor(
  merged: Dimensions(lapse: LapseDimension(script: s)),
);

final open = gatesFor();

Pathway active(ProcessGoal goal, {StepDirection direction = StepDirection.add, int? baselineDays = 2}) => Pathway(
  observingSince: DateTime.utc(2026, 11, 1),
  active: ActiveStep(
    step: StepCandidate(
      id: 'habit:homeBreakfast',
      source: StepSource.habit,
      kind: 'homeBreakfast',
      direction: direction,
      impact: .5,
      ease: .5,
      item: BaselineItem.breakfast,
      baselineDays: baselineDays,
    ),
    goal: goal,
    startedOn: DateTime.utc(2026, 12, 3),
    cue: 'When I put the kettle on',
    action: 'I will make porridge',
  ),
);

/// A floor that can get smaller.
final roomy = active(const ProcessGoal.days(4));

/// A floor at 1: it cannot get smaller.
final floorAtOne = active(const ProcessGoal.days(1));

void main() {
  group('constants', () {
    test('welcome-back offers a pause from day 14; nothing before the 3-day silence', () {
      expect(welcomeBackPauseDays, 14);
      expect(silenceDays, 3);
    });
  });

  group('lapseResponse: the script', () {
    test('comes from the merged lapse dimension', () {
      for (final s in LapseScript.values) {
        expect(lapseResponse(roomy, scripted(s)).script, s, reason: s.name);
      }
    });

    test('under the eating gate the next regular meal, whatever the dimension says', () {
      for (final s in LapseScript.values) {
        final g = gatesFor(
          eating: true,
          merged: Dimensions(lapse: LapseDimension(script: s)),
        );
        expect(lapseResponse(roomy, g).script, LapseScript.nextRegularMeal, reason: s.name);
      }
    });

    test('never "make up for it" with food, with or without a step', () {
      for (final s in LapseScript.values) {
        expect(lapseResponse(roomy, scripted(s)).noCompensation, isTrue);
        expect(lapseResponse(Pathway.empty, scripted(s)).noCompensation, isTrue);
      }
    });

    test('no active step: the script, and no actions', () {
      final r = lapseResponse(Pathway.empty, scripted(LapseScript.planDidNotFit));
      expect(r.script, LapseScript.planDidNotFit);
      expect(r.actions, isEmpty);
    });

    test('a paused step is not active: no actions', () {
      expect(lapseResponse(roomy.pause(today), open).actions, isEmpty);
    });
  });

  group('lapseResponse: the actions per script', () {
    for (final (s, want) in [
      (LapseScript.standard, [EaseAction.keep, EaseAction.smaller, EaseAction.pause]),
      (LapseScript.planDidNotFit, [EaseAction.keep, EaseAction.smaller]),
      (LapseScript.lapseNotRelapse, [EaseAction.keep, EaseAction.smaller]),
      (LapseScript.oneKindLine, [EaseAction.keep]),
      (LapseScript.nextRegularMeal, [EaseAction.keep, EaseAction.pause]),
    ]) {
      test('${s.name}: $want', () {
        expect(lapseResponse(roomy, scripted(s)).actions, want);
      });
    }

    test('keep is always first', () {
      for (final s in LapseScript.values) {
        for (final p in [roomy, floorAtOne, active(const ProcessGoal.open())]) {
          expect(lapseResponse(p, scripted(s)).actions.first, EaseAction.keep);
        }
      }
    });

    test('under the eating gate: never a smaller food target', () {
      final r = lapseResponse(roomy, gatesFor(eating: true));
      expect(r.actions, isNot(contains(EaseAction.smaller)));
      expect(r.actions, [EaseAction.keep, EaseAction.pause]);
    });

    test('"smaller" is dropped when the step cannot get smaller', () {
      expect(lapseResponse(floorAtOne, open).actions, [EaseAction.keep, EaseAction.pause]);
      expect(lapseResponse(active(const ProcessGoal.open()), open).actions, [EaseAction.keep, EaseAction.pause]);
      final atBase = active(const ProcessGoal.atMost(4), direction: StepDirection.reduce, baselineDays: 4);
      expect(lapseResponse(atBase, open).actions, [EaseAction.keep, EaseAction.pause]);
      expect(lapseResponse(floorAtOne, scripted(LapseScript.planDidNotFit)).actions, [EaseAction.keep]);
    });

    test('"smaller" stays at the edge where one more step down exists', () {
      expect(lapseResponse(active(const ProcessGoal.days(2)), open).actions, contains(EaseAction.smaller));
      final belowBase = active(const ProcessGoal.atMost(3), direction: StepDirection.reduce, baselineDays: 4);
      expect(lapseResponse(belowBase, open).actions, contains(EaseAction.smaller));
    });

    test('a hold does not hold back easing', () {
      for (final g in [gatesFor(safetyPause: true), gatesFor(lowPeriod: true)]) {
        expect(lapseResponse(roomy, g).actions, [EaseAction.keep, EaseAction.smaller, EaseAction.pause]);
      }
    });
  });

  group('welcomeBackActions: by days of silence', () {
    test('nothing before day 3', () {
      expect(welcomeBackActions(roomy, open, 0), isEmpty);
      expect(welcomeBackActions(roomy, open, 2), isEmpty);
    });

    test('keep or smaller from day 3 to day 13', () {
      expect(welcomeBackActions(roomy, open, 3), [EaseAction.keep, EaseAction.smaller]);
      expect(welcomeBackActions(roomy, open, 13), [EaseAction.keep, EaseAction.smaller]);
    });

    test('pause too from day 14', () {
      expect(welcomeBackActions(roomy, open, 14), [EaseAction.keep, EaseAction.smaller, EaseAction.pause]);
      expect(welcomeBackActions(roomy, open, 60), [EaseAction.keep, EaseAction.smaller, EaseAction.pause]);
    });

    test('no step: nothing, whatever the silence', () {
      for (final d in [0, 3, 14, 100]) {
        expect(welcomeBackActions(Pathway.empty, open, d), isEmpty);
      }
    });

    test('a negative silence (a clock change) offers nothing', () {
      expect(welcomeBackActions(roomy, open, -5), isEmpty);
    });

    test('"smaller" dropped when it cannot get smaller', () {
      expect(welcomeBackActions(floorAtOne, open, 3), [EaseAction.keep]);
      expect(welcomeBackActions(floorAtOne, open, 14), [EaseAction.keep, EaseAction.pause]);
    });

    test('welcome-back uses the merged lapse script too: no smaller food target under the eating gate', () {
      // Done criterion 11: "Lapse and welcome-back act on the step ... with
      // the script from the merged lapse dimension".
      final eating = gatesFor(eating: true);
      expect(eating.lapseScript, LapseScript.nextRegularMeal);
      expect(lapseResponse(roomy, eating).actions, isNot(contains(EaseAction.smaller)));
      expect(welcomeBackActions(roomy, eating, 3), [EaseAction.keep]);
      expect(welcomeBackActions(roomy, eating, 14), [EaseAction.keep, EaseAction.pause]);
    });

    group('per script, by days of silence', () {
      for (final (s, at3, at14) in [
        (
          LapseScript.standard,
          [EaseAction.keep, EaseAction.smaller],
          [EaseAction.keep, EaseAction.smaller, EaseAction.pause],
        ),
        (LapseScript.planDidNotFit, [EaseAction.keep, EaseAction.smaller], [EaseAction.keep, EaseAction.smaller]),
        (LapseScript.lapseNotRelapse, [EaseAction.keep, EaseAction.smaller], [EaseAction.keep, EaseAction.smaller]),
        (LapseScript.oneKindLine, [EaseAction.keep], [EaseAction.keep]),
        (LapseScript.nextRegularMeal, [EaseAction.keep], [EaseAction.keep, EaseAction.pause]),
      ]) {
        test('${s.name}: day 2 nothing, day 3 $at3, day 14 $at14', () {
          final g = scripted(s);
          expect(welcomeBackActions(roomy, g, 2), isEmpty);
          expect(welcomeBackActions(roomy, g, 3), at3);
          expect(welcomeBackActions(roomy, g, 13), at3);
          expect(welcomeBackActions(roomy, g, 14), at14);
        });
      }

      test('never more than lapseResponse offers for the same script', () {
        for (final s in LapseScript.values) {
          for (final d in [3, 14, 40]) {
            final allowed = lapseResponse(roomy, scripted(s)).actions;
            for (final a in welcomeBackActions(roomy, scripted(s), d)) {
              expect(allowed, contains(a), reason: '${s.name} day $d ${a.name}');
            }
          }
        }
      });

      test('no step: nothing under any script', () {
        for (final s in LapseScript.values) {
          expect(welcomeBackActions(Pathway.empty, scripted(s), 20), isEmpty);
        }
      });
    });
  });

  group('makeEasierActions', () {
    test('keep, smaller, pause', () {
      expect(makeEasierActions(roomy, open), [EaseAction.keep, EaseAction.smaller, EaseAction.pause]);
    });

    test('"smaller" dropped when it cannot get smaller', () {
      expect(makeEasierActions(floorAtOne, open), [EaseAction.keep, EaseAction.pause]);
    });

    test('no step: nothing to make easier', () {
      expect(makeEasierActions(Pathway.empty, open), isEmpty);
    });

    test('per script: the same table as lapseResponse', () {
      for (final s in LapseScript.values) {
        for (final p in [roomy, floorAtOne, active(const ProcessGoal.open())]) {
          expect(makeEasierActions(p, scripted(s)), lapseResponse(p, scripted(s)).actions, reason: s.name);
        }
      }
      expect(makeEasierActions(roomy, gatesFor(eating: true)), [EaseAction.keep, EaseAction.pause]);
      expect(makeEasierActions(roomy, scripted(LapseScript.oneKindLine)), [EaseAction.keep]);
    });
  });

  group('smallerGoal', () {
    test('one size smaller, or null', () {
      expect(smallerGoal(roomy.active!), const ProcessGoal.days(3));
      expect(smallerGoal(floorAtOne.active!), isNull);
      expect(smallerGoal(active(const ProcessGoal.open()).active!), isNull);
      expect(
        smallerGoal(active(const ProcessGoal.atMost(2), direction: StepDirection.reduce, baselineDays: 4).active!),
        const ProcessGoal.atMost(3),
      );
    });
  });

  group('applyEase', () {
    test('keep changes nothing', () {
      expect(applyEase(roomy, EaseAction.keep, today), same(roomy));
    });

    test('smaller: one day fewer for a floor, never below 1', () {
      expect(applyEase(roomy, EaseAction.smaller, today).active!.goal, const ProcessGoal.days(3));
      expect(
        applyEase(active(const ProcessGoal.days(2)), EaseAction.smaller, today).active!.goal,
        const ProcessGoal.days(1),
      );
      expect(applyEase(floorAtOne, EaseAction.smaller, today), floorAtOne);
    });

    test('smaller: one more under a ceiling, never above the baseline', () {
      Pathway ceiling(int days, int? base) =>
          active(ProcessGoal.atMost(days), direction: StepDirection.reduce, baselineDays: base);
      expect(applyEase(ceiling(2, 4), EaseAction.smaller, today).active!.goal, const ProcessGoal.atMost(3));
      expect(applyEase(ceiling(3, 4), EaseAction.smaller, today).active!.goal, const ProcessGoal.atMost(4));
      expect(applyEase(ceiling(4, 4), EaseAction.smaller, today), ceiling(4, 4));
      expect(applyEase(ceiling(5, 4), EaseAction.smaller, today), ceiling(5, 4));
      expect(applyEase(ceiling(6, null), EaseAction.smaller, today).active!.goal, const ProcessGoal.atMost(7));
      expect(applyEase(ceiling(7, null), EaseAction.smaller, today), ceiling(7, null));
    });

    test('smaller leaves an open goal open', () {
      final p = active(const ProcessGoal.open());
      expect(applyEase(p, EaseAction.smaller, today), p);
    });

    test('smaller keeps the step, its start and the if-then plan', () {
      final next = applyEase(roomy, EaseAction.smaller, today).active!;
      expect(next.step, roomy.active!.step);
      expect(next.startedOn, roomy.active!.startedOn);
      expect(next.cue, roomy.active!.cue);
      expect(next.action, roomy.active!.action);
    });

    test('pause puts the step aside, nothing marked against the person, and it can be resumed', () {
      final paused = applyEase(roomy, EaseAction.pause, today);
      expect(paused.active, isNull);
      expect(paused.pausedStep, roomy.active);
      expect(paused.history, isEmpty);
      final back = paused.resume(open, today).active!;
      expect(back.step, roomy.active!.step);
      expect(back.goal, roomy.active!.goal);
    });

    test('a pause is never held back by a hold; resuming waits for the hold to lift', () {
      final held = gatesFor(lowPeriod: true);
      final paused = applyEase(roomy, EaseAction.pause, today);
      expect(paused.active, isNull);
      expect(paused.resume(held, today), paused);
      expect(paused.resume(open, today).active!.step, roomy.active!.step);
    });

    test('pause records the day; resuming later counts from the resume day', () {
      final paused = applyEase(roomy, EaseAction.pause, DateTime(2026, 12, 17, 21, 30));
      expect(paused.pausedOn, today);
      final back = paused.resume(open, addDays(today, 10)).active!;
      expect(back.startedOn, addDays(today, 10));
      expect(back.goal, roomy.active!.goal);
    });

    test('with gates, an action the lapse script does not allow changes nothing', () {
      final smaller = applyEase(roomy, EaseAction.smaller, today, gates: scripted(LapseScript.nextRegularMeal));
      expect(smaller, roomy);
      expect(applyEase(roomy, EaseAction.pause, today, gates: scripted(LapseScript.oneKindLine)), roomy);
      expect(applyEase(roomy, EaseAction.smaller, today, gates: scripted(LapseScript.standard)), isNot(roomy));
    });

    test('no step: nothing changes', () {
      for (final a in EaseAction.values) {
        expect(applyEase(Pathway.empty, a, today), Pathway.empty);
      }
    });

    test('every offered action can be applied and keeps the path valid JSON', () {
      for (final s in LapseScript.values) {
        for (final a in lapseResponse(roomy, scripted(s)).actions) {
          final p = applyEase(roomy, a, today);
          expect(Pathway.fromJson(p.toJson()), p, reason: '${s.name} ${a.name}');
        }
      }
    });
  });
}

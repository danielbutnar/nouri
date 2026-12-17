import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// A Monday.
final _start = DateTime.utc(2026, 10, 5);

DateTime _day(int k) => addDays(_start, k);

/// Weeks of [counts], each spread as one number on the week's first day.
List<WeekResult> _weeks(List<int> counts, {required int goal, Map<int, int> celebrating = const {}}) => [
  for (var w = 0; w < counts.length; w++)
    weekResult(
      start: _day(7 * w),
      counts: {_day(7 * w + 6): counts[w]},
      celebrations: {for (var c = 0; c < (celebrating[w] ?? 0); c++) _day(7 * w + c)},
      goal: goal,
    ),
];

void main() {
  group('counting (H S1, "Hypoglycaemia overrides everything")', () {
    test('treatingLow events are left out of every count', () {
      final events = [
        CountedEvent(date: _day(0), minute: 600),
        CountedEvent(date: _day(0), minute: 700, count: 2),
        CountedEvent(date: _day(0), minute: 800, treatingLow: true),
        CountedEvent(date: _day(1), minute: 800, treatingLow: true),
      ];
      expect(dailyCounts(events), {_day(0): 3});
    });

    test('a logged low holds the step', () {
      final events = [CountedEvent(date: _day(10), minute: 600, treatingLow: true)];
      expect(lowLoggedSince(events, _day(7)), isTrue);
      expect(lowLoggedSince(events, _day(11)), isFalse);
      final weeks = _weeks([1, 1, 1, 1], goal: 5);
      expect(advanceOffered(weeks: weeks, currentGoal: 5, weeksOnStep: 4), isTrue);
      expect(advanceOffered(weeks: weeks, currentGoal: 5, weeksOnStep: 4, lowSinceStep: true), isFalse);
    });

    test('lost-control dates come from the chip', () {
      final events = [
        CountedEvent(date: _day(0), minute: 600, lostControl: true),
        CountedEvent(date: _day(2), minute: 600),
      ];
      expect(lostControlDates(events), [_day(0)]);
    });
  });

  group('first target and steps (H S2)', () {
    test('goldens: 21 → 16, 7 → 5', () {
      expect(firstWeeklyTarget(21), 16);
      expect(firstWeeklyTarget(7), 5);
    });

    test('the step is a quarter, 1 to 7; the goal never falls under 1', () {
      expect(weeklyStep(2), 1);
      expect(weeklyStep(40), 7);
      expect(firstWeeklyTarget(1), 1);
      expect(firstWeeklyTarget(2), 1);
      expect(firstWeeklyTarget(56), 49);
    });

    test('next targets stop at the end goal; zero only for "none"', () {
      expect(nextWeeklyTarget(current: 16, usualPerWeek: 21, end: const EndGoal.oneADay()), 11);
      expect(nextWeeklyTarget(current: 11, usualPerWeek: 21, end: const EndGoal.oneADay()), 7);
      expect(nextWeeklyTarget(current: 7, usualPerWeek: 21, end: const EndGoal.oneADay()), 7);
      expect(nextWeeklyTarget(current: 3, usualPerWeek: 7, end: const EndGoal.aFewAWeek()), 3);
      expect(nextWeeklyTarget(current: 2, usualPerWeek: 7, end: EndGoal.onlyWhenOut()), 2);
      expect(nextWeeklyTarget(current: 2, usualPerWeek: 21, end: const EndGoal.none()), 0);
      expect(nextWeeklyTarget(current: 1, usualPerWeek: 7, end: EndGoal.onlyWhenOut(3)), 1, reason: 'never raised');
    });

    test('the diabetes team line comes before a total cut of one a day or more from the usual', () {
      expect(tellTeamBeforeCut(usualPerWeek: 21, toWeekly: 16), isFalse);
      expect(tellTeamBeforeCut(usualPerWeek: 21, toWeekly: 13), isTrue);
    });

    test('the diabetes team line fires on the default steps: usual 28, first goal 21', () {
      expect(firstWeeklyTarget(28), 21);
      expect(tellTeamBeforeCut(usualPerWeek: 28, toWeekly: firstWeeklyTarget(28)), isTrue);
      // Two smaller steps that add up to a day's drink also fire.
      expect(tellTeamBeforeCut(usualPerWeek: 21, toWeekly: 14), isTrue);
    });
  });

  group('weeks, celebrations and offers (H S2, "Lapses")', () {
    test('a celebration day is marked in advance only: a later day, or today before its first tap', () {
      expect(celebrationMarkable(date: _day(3), today: _day(0), tappedOn: false), isTrue);
      expect(celebrationMarkable(date: _day(3), today: _day(0), tappedOn: true), isTrue);
      expect(celebrationMarkable(date: _day(0), today: _day(0), tappedOn: false), isTrue);
      expect(celebrationMarkable(date: _day(0), today: _day(0), tappedOn: true), isFalse);
      expect(celebrationMarkable(date: _day(0), today: _day(1), tappedOn: false), isFalse);
      expect(celebrationMarkable(date: _day(0), today: _day(1), tappedOn: true), isFalse);
    });

    test('celebration days are left out and the goal is not prorated', () {
      final w = weekResult(
        start: _start,
        counts: {_day(0): 5, _day(1): 2, _day(2): 2},
        celebrations: {_day(0)},
        goal: 4,
      );
      expect(w.count, 4);
      expect(w.goal, 4);
      expect(w.met, isTrue);
    });

    test('3 celebration days: a special week, not judged', () {
      final w = weekResult(start: _start, counts: {_day(3): 20}, celebrations: {_day(0), _day(1), _day(2)}, goal: 4);
      expect(w.special, isTrue);
      expect(w.met, isNull);
    });

    test('advance: at least 3 weeks on the step and 3 of the last 4 met', () {
      expect(advanceOffered(weeks: _weeks([4, 6, 4, 4], goal: 5), currentGoal: 5, weeksOnStep: 4), isTrue);
      expect(advanceOffered(weeks: _weeks([4, 4, 4], goal: 5), currentGoal: 5, weeksOnStep: 2), isFalse);
      expect(advanceOffered(weeks: _weeks([4, 6, 6, 4], goal: 5), currentGoal: 5, weeksOnStep: 4), isFalse);
      expect(advanceOffered(weeks: _weeks([6, 6, 4, 4, 4], goal: 5), currentGoal: 5, weeksOnStep: 5), isTrue);
    });

    test('a week on an earlier step counts only if it met the current goal', () {
      // Two weeks on the old goal of 8 (count 7 met it, not the current 5),
      // then three weeks on the current goal.
      final weeks = [
        ..._weeks([7], goal: 8),
        ..._weeks([4, 4, 4], goal: 5),
      ];
      expect(advanceOffered(weeks: weeks, currentGoal: 5, weeksOnStep: 3), isTrue);
      final weeks2 = [
        ..._weeks([7, 7], goal: 8),
        ..._weeks([4, 4], goal: 5),
      ];
      expect(advanceOffered(weeks: weeks2, currentGoal: 5, weeksOnStep: 3), isFalse);
      final weeks3 = [
        ..._weeks([5], goal: 8),
        ..._weeks([4, 6, 4], goal: 5),
      ];
      expect(advanceOffered(weeks: weeks3, currentGoal: 5, weeksOnStep: 3), isTrue);
    });

    test('a special week is never counted as met', () {
      final weeks = _weeks([4, 4, 4, 0], goal: 5, celebrating: {0: 3});
      expect(advanceOffered(weeks: weeks, currentGoal: 5, weeksOnStep: 4), isTrue);
      final weeks2 = _weeks([4, 4, 6, 0], goal: 5, celebrating: {0: 3});
      expect(advanceOffered(weeks: weeks2, currentGoal: 5, weeksOnStep: 4), isFalse);
    });

    test('a long fast holds the step', () {
      expect(
        advanceOffered(weeks: _weeks([4, 4, 4, 4], goal: 5), currentGoal: 5, weeksOnStep: 4, fastHoldsSteps: true),
        isFalse,
      );
    });

    test('ease: 2 weeks in a row above the goal', () {
      expect(easeOffered(weeks: _weeks([4, 6, 7], goal: 5), currentGoal: 5), isTrue);
      expect(easeOffered(weeks: _weeks([6, 4, 7], goal: 5), currentGoal: 5), isFalse);
      expect(easeOffered(weeks: _weeks([7], goal: 5), currentGoal: 5), isFalse);
      expect(easeOffered(weeks: _weeks([7, 7], goal: 5, celebrating: {1: 3}), currentGoal: 5), isFalse);
    });

    test('ease is not offered right after an advance: weeks on the earlier step do not count', () {
      final weeks = [
        ..._weeks([15, 15], goal: 16),
      ];
      expect(easeOffered(weeks: weeks, currentGoal: 12), isFalse);
      final oneOnNew = [
        ...weeks,
        ..._weeks([14], goal: 12),
      ];
      expect(easeOffered(weeks: oneOnNew, currentGoal: 12), isFalse);
      final twoOnNew = [
        ...weeks,
        ..._weeks([14, 13], goal: 12),
      ];
      expect(easeOffered(weeks: twoOnNew, currentGoal: 12), isTrue);
    });
  });

  group('days at or under the goal this month (H S1; 0012 row 6)', () {
    test('counts this month only, never resets mid-month, celebrations left out', () {
      final today = DateTime.utc(2026, 10, 20);
      final counts = {
        DateTime.utc(2026, 9, 30): 0,
        DateTime.utc(2026, 10, 1): 2,
        DateTime.utc(2026, 10, 2): 5,
        DateTime.utc(2026, 10, 3): 1,
        DateTime.utc(2026, 10, 10): 0,
        DateTime.utc(2026, 10, 15): 9,
        DateTime.utc(2026, 10, 19): 3,
        DateTime.utc(2026, 10, 21): 0,
      };
      final started = DateTime.utc(2026, 9, 20);
      // 1–20 October: 20 days, of which 2, 15 and 19 October are over 16 / 7.
      expect(daysAtOrUnderThisMonth(counts: counts, weeklyGoal: 16, startedOn: started, today: today), 17);
      expect(
        daysAtOrUnderThisMonth(
          counts: counts,
          weeklyGoal: 16,
          startedOn: started,
          today: today,
          celebrations: {DateTime.utc(2026, 10, 1)},
        ),
        16,
      );
      // A heavy day later in the month does not take earlier days away.
      expect(
        daysAtOrUnderThisMonth(
          counts: {...counts, DateTime.utc(2026, 10, 20): 30},
          weeklyGoal: 16,
          startedOn: started,
          today: today,
        ),
        16,
      );
      expect(
        daysAtOrUnderThisMonth(counts: counts, weeklyGoal: 16, startedOn: started, today: DateTime.utc(2026, 11, 1)),
        1,
        reason: 'a new month starts again from its first day',
      );
    });

    test('a day with no tap counts as 0, from the day the goal started', () {
      final events = [
        CountedEvent(date: DateTime.utc(2026, 10, 12), minute: 600, count: 5),
        CountedEvent(date: DateTime.utc(2026, 10, 13), minute: 600),
      ];
      final counts = dailyCounts(events);
      expect(
        daysAtOrUnderThisMonth(
          counts: counts,
          weeklyGoal: 16,
          startedOn: DateTime.utc(2026, 10, 10),
          today: DateTime.utc(2026, 10, 14),
        ),
        4,
        reason: '10, 11, 13 and 14 October; 12 October had 5',
      );
    });
  });

  group('reached, maintenance and drift (H S9)', () {
    test('reached when the current goal is the end goal and the advance rule holds', () {
      expect(endReached(currentGoal: 7, end: const EndGoal.oneADay(), advanceMet: true), isTrue);
      expect(endReached(currentGoal: 7, end: const EndGoal.oneADay(), advanceMet: false), isFalse);
      expect(endReached(currentGoal: 11, end: const EndGoal.oneADay(), advanceMet: true), isFalse);
    });

    test('caffeine: 4 judged weeks in a row at the end target', () {
      expect(caffeineReached([true, true, true, true]), isTrue);
      expect(caffeineReached([false, true, true, true, true]), isTrue);
      expect(caffeineReached([true, true, true]), isFalse);
      expect(caffeineReached([true, true, null, true, true]), isFalse);
      expect(caffeineReached([true, true, true, false]), isFalse);
    });

    test('maintenance defaults to a weekly estimate', () {
      expect(defaultMaintenance, MaintenanceMode.weeklyEstimate);
    });

    test('drift: 2 weekly estimates in a row above the end goal', () {
      expect(driftOffered(weeklyEstimates: [7, 9, 8], end: const EndGoal.oneADay()), isTrue);
      expect(driftOffered(weeklyEstimates: [9, 7, 8], end: const EndGoal.oneADay()), isFalse);
      expect(driftOffered(weeklyEstimates: [8], end: const EndGoal.oneADay()), isFalse);
      expect(
        driftOffered(weeklyEstimates: const [], end: const EndGoal.oneADay(), monthlyDrifting: [true, true]),
        isTrue,
      );
    });

    test('the restriction-risk count keeps any count or estimate, in maintenance too', () {
      expect(countsTowardRestrictionRisk(active: true), isTrue);
      expect(countsTowardRestrictionRisk(active: false, maintenance: MaintenanceMode.weeklyEstimate), isTrue);
      expect(countsTowardRestrictionRisk(active: false, maintenance: MaintenanceMode.keepCounting), isTrue);
      expect(countsTowardRestrictionRisk(active: false, maintenance: MaintenanceMode.stopTracking), isFalse);
      expect(countsTowardRestrictionRisk(active: false), isFalse);
    });
  });

  group('caffeine weeks (design "kinds.dart")', () {
    List<DrinkAt> filters(List<int> hours, {Brew brew = Brew.regular}) => [
      for (final h in hours) DrinkAt(CaffeineDrink.filterCoffee, minute: h * 60, brew: brew),
    ];

    Map<DateTime, List<DrinkAt>> week(List<DrinkAt> Function(int day) day) => {
      for (var k = 0; k < 7; k++) _day(k): day(k),
    };

    test('less caffeine overall: the weekly average', () {
      final days = week((k) => filters(k == 0 ? [8, 10, 12, 14, 16] : [8, 10]));
      expect(
        caffeineWeekMet(goal: CaffeineEndGoal.lessCaffeine(220), start: _start, days: days, celebrations: const {}),
        isTrue,
      );
      expect(
        caffeineWeekMet(goal: CaffeineEndGoal.lessCaffeine(200), start: _start, days: days, celebrations: const {}),
        isFalse,
      );
      expect(
        caffeineWeekMet(goal: CaffeineEndGoal.lessCaffeine(200), start: _start, days: days, celebrations: {_day(0)}),
        isTrue,
        reason: 'a celebration day is left out',
      );
    });

    test('less coffee: cups, decaf not counted', () {
      final days = week(
        (k) => [
          ...filters([8, 10]),
          ...filters([15], brew: Brew.decaf),
        ],
      );
      expect(
        caffeineWeekMet(goal: const CaffeineEndGoal.lessCoffee(2), start: _start, days: days, celebrations: const {}),
        isTrue,
      );
      expect(
        caffeineWeekMet(goal: const CaffeineEndGoal.lessCoffee(1), start: _start, days: days, celebrations: const {}),
        isFalse,
      );
    });

    test('no caffeine after lunch: decaf is fine, one late cup is not, celebrations are left out', () {
      const goal = CaffeineEndGoal.noneAfterLunch();
      final ok = week(
        (k) => [
          ...filters([8, 12]),
          ...filters([16], brew: Brew.decaf),
        ],
      );
      expect(caffeineWeekMet(goal: goal, start: _start, days: ok, celebrations: const {}), isTrue);
      final late = {
        ...ok,
        _day(3): filters([8, 15]),
      };
      expect(caffeineWeekMet(goal: goal, start: _start, days: late, celebrations: const {}), isFalse);
      expect(caffeineWeekMet(goal: goal, start: _start, days: late, celebrations: {_day(3)}), isTrue);
      expect(
        caffeineWeekMet(goal: goal, start: _start, days: late, celebrations: const {}, bedtimeMinute: 60),
        isTrue,
        reason: 'bedtime 01:00: the cut-off is 16:00',
      );
      final tea = {
        ...ok,
        _day(2): const [DrinkAt(CaffeineDrink.greenTea, minute: 17 * 60)],
      };
      expect(caffeineWeekMet(goal: goal, start: _start, days: tea, celebrations: const {}), isFalse);
    });

    test('a bedtime after midnight: a drink between midnight and bedtime is after the cut-off', () {
      const goal = CaffeineEndGoal.noneAfterLunch();
      final night = week(
        (k) => [
          ...filters([8]),
          if (k == 2) const DrinkAt(CaffeineDrink.cola, minute: 30),
        ],
      );
      expect(
        caffeineWeekMet(goal: goal, start: _start, days: night, celebrations: const {}, bedtimeMinute: 60),
        isFalse,
      );
      expect(afterCutOff(30, bedtimeMinute: 60), isTrue);
      expect(afterCutOff(15 * 60, bedtimeMinute: 60), isFalse);
      expect(afterCutOff(7 * 60), isFalse, reason: 'the morning cup with the default 23:00');
      expect(afterCutOff(14 * 60), isTrue);
      expect(afterCutOff(23 * 60 + 30), isTrue);
    });

    test('less caffeine overall: instant coffee (no sourced mg) is never judged as met', () {
      final instant = week((k) => const [DrinkAt(CaffeineDrink.instantCoffee, minute: 480)]);
      expect(
        caffeineWeekMet(goal: CaffeineEndGoal.lessCaffeine(50), start: _start, days: instant, celebrations: const {}),
        isNull,
      );
      final over = week(
        (k) => [
          ...filters([8, 10, 12]),
          const DrinkAt(CaffeineDrink.instantCoffee, minute: 900),
        ],
      );
      expect(
        caffeineWeekMet(goal: CaffeineEndGoal.lessCaffeine(200), start: _start, days: over, celebrations: const {}),
        isFalse,
        reason: 'the known mg alone is already over',
      );
      expect(caffeineReached([true, true, true, null]), isFalse);
    });

    test('coffee-free: no coffee on any day', () {
      const goal = CaffeineEndGoal.coffeeFree();
      final none = week((k) => const [DrinkAt(CaffeineDrink.blackTea, minute: 480)]);
      expect(caffeineWeekMet(goal: goal, start: _start, days: none, celebrations: const {}), isTrue);
      expect(
        caffeineWeekMet(
          goal: goal,
          start: _start,
          days: {
            ...none,
            _day(1): filters([8]),
          },
          celebrations: const {},
        ),
        isFalse,
      );
    });

    test('a special week is not judged', () {
      final days = week((k) => filters([8, 16]));
      expect(
        caffeineWeekMet(
          goal: const CaffeineEndGoal.noneAfterLunch(),
          start: _start,
          days: days,
          celebrations: {_day(0), _day(1), _day(2)},
        ),
        isNull,
      );
    });
  });

  group('regular-eating anchor (H "Sweets" step 3)', () {
    test('a sweet moment 4 h or more after eating: a planned snack first', () {
      expect(
        regularEatingAnchorFirst(
          sweetMoments: [DateTime(2026, 10, 5, 15)],
          eatingTimes: [DateTime(2026, 10, 5, 8), DateTime(2026, 10, 5, 11)],
        ),
        isTrue,
      );
      expect(
        regularEatingAnchorFirst(
          sweetMoments: [DateTime(2026, 10, 5, 15)],
          eatingTimes: [DateTime(2026, 10, 5, 8), DateTime(2026, 10, 5, 12, 30)],
        ),
        isFalse,
      );
    });

    test('nothing eaten earlier that day: the gap counts from 07:00', () {
      expect(
        regularEatingAnchorFirst(sweetMoments: [DateTime(2026, 10, 5, 9)], eatingTimes: [DateTime(2026, 10, 4, 20)]),
        isFalse,
      );
      expect(
        regularEatingAnchorFirst(sweetMoments: [DateTime(2026, 10, 5, 15)], eatingTimes: [DateTime(2026, 10, 4, 20)]),
        isTrue,
        reason: 'no breakfast or lunch, a sweet at 15:00',
      );
    });
  });

  group('fast food (H "Less fast food")', () {
    test('baseline buckets 0, 1, 2, 3, 4–6, 7+ map to 0, 1, 2, 3, 5, 7', () {
      expect([for (final b in FastFoodBucket.values) b.perWeek], [0, 1, 2, 3, 5, 7]);
    });

    test('one fewer a week; from a usual of 1, better order instead', () {
      expect(firstFastFoodTarget(3), (step: FastFoodStep.oneFewer, weeklyGoal: 2));
      expect(firstFastFoodTarget(2), (step: FastFoodStep.oneFewer, weeklyGoal: 1));
      expect(firstFastFoodTarget(1), (step: FastFoodStep.betterOrder, weeklyGoal: null));
      expect(firstFastFoodTarget(0), (step: FastFoodStep.betterOrder, weeklyGoal: null));
    });

    test('the ladder', () {
      expect(nextFastFoodStep(FastFoodStep.oneFewer), FastFoodStep.planReplacementNight);
      expect(nextFastFoodStep(FastFoodStep.planReplacementNight), FastFoodStep.betterOrder);
      expect(nextFastFoodStep(FastFoodStep.betterOrder), FastFoodStep.ownCeiling);
      expect(nextFastFoodStep(FastFoodStep.ownCeiling), isNull);
    });

    test('week-4 review: "one fewer" not met by the advance rule offers better order', () {
      expect(betterOrderAtReview(_weeks([3, 3, 3, 3], goal: 2)), isTrue);
      expect(betterOrderAtReview(_weeks([3, 2, 3, 3], goal: 2)), isTrue, reason: 'met in 1 of 4');
      expect(betterOrderAtReview(_weeks([2, 2, 3, 3], goal: 2)), isTrue, reason: 'met in 2 of 4');
      expect(betterOrderAtReview(_weeks([2, 2, 2, 3], goal: 2)), isFalse, reason: 'the advance offer comes instead');
      expect(betterOrderAtReview(_weeks([3, 3, 3], goal: 2)), isFalse);
    });

    test('at week 4 every person gets the advance offer or the better-order offer', () {
      for (final counts in [
        [3, 3, 3, 3],
        [2, 3, 3, 3],
        [2, 2, 3, 3],
        [2, 2, 2, 3],
        [2, 2, 2, 2],
      ]) {
        final weeks = _weeks(counts, goal: 2);
        final advance = advanceOffered(weeks: weeks, currentGoal: 2, weeksOnStep: 4);
        expect(advance != betterOrderAtReview(weeks), isTrue, reason: '$counts');
      }
    });
  });

  group('insight, over-precision and dedupe', () {
    test('after 2 weeks: the window with most events and its chip', () {
      final events = [
        for (var k = 0; k < 5; k++)
          CountedEvent(date: _day(k), minute: 14 * 60 + 30, cues: const {CueChip.atWork, CueChip.tired}),
        CountedEvent(date: _day(5), minute: 15 * 60, cues: const {CueChip.atWork}),
        CountedEvent(date: _day(6), minute: 20 * 60),
      ];
      expect(cueInsight(events: events, startedOn: _start, today: _day(13)), isNull);
      expect(
        cueInsight(events: events, startedOn: _start, today: _day(14)),
        const CueInsight(fromMinute: 14 * 60, toMinute: 16 * 60, cue: CueChip.atWork),
      );
    });

    test('events are weighted by their count, and only the last 14 days are read', () {
      final events = [
        CountedEvent(date: _day(15), minute: 9 * 60, count: 3),
        CountedEvent(date: _day(16), minute: 15 * 60),
        CountedEvent(date: _day(17), minute: 15 * 60),
        // Old events, more than 14 days before today, are not read.
        for (var k = 0; k < 5; k++) CountedEvent(date: _day(k), minute: 15 * 60),
      ];
      expect(
        cueInsight(events: events, startedOn: _start, today: _day(20)),
        const CueInsight(fromMinute: 8 * 60, toMinute: 10 * 60),
      );
    });

    test('no insight without a clear majority', () {
      final events = [
        CountedEvent(date: _day(0), minute: 8 * 60),
        CountedEvent(date: _day(1), minute: 12 * 60),
        CountedEvent(date: _day(2), minute: 18 * 60),
      ];
      expect(cueInsight(events: events, startedOn: _start, today: _day(20)), isNull);
    });

    test('over-precision: 3 edits of a day on 2 days within 14 days', () {
      final today = _day(20);
      expect(overPrecision({_day(19): 3, _day(10): 4}, today), isTrue);
      expect(overPrecision({_day(19): 3, _day(10): 2}, today), isFalse);
      expect(overPrecision({_day(19): 3, _day(6): 5}, today), isFalse);
    });

    test('a counter tap and a meal log within 30 minutes count once', () {
      final tap = DateTime(2026, 10, 5, 13);
      expect(dedupedCount(taps: [tap], mealLogs: [tap.add(const Duration(minutes: 20))]), 1);
      expect(dedupedCount(taps: [tap], mealLogs: [tap.add(const Duration(minutes: 31))]), 2);
      expect(
        dedupedCount(
          taps: [tap, tap.add(const Duration(minutes: 5))],
          mealLogs: [tap.add(const Duration(minutes: 10))],
        ),
        2,
      );
    });

    test('what counts: one container up to 500 mL; energy drinks count for both; tea sugar off', () {
      expect(containerCount(330), 1);
      expect(containerCount(500), 1);
      expect(containerCount(1000), isNull);
      expect(energyDrinkCounts(sugarFree: false), {CutDownKind.caffeine, CutDownKind.sweetDrinks});
      expect(energyDrinkCounts(sugarFree: true), {CutDownKind.caffeine});
      expect(countSugarInTeaByDefault, isFalse);
    });
  });

  group('offer pauses, goal weeks and "make it easier" (H S2, steps 3, 4 and 6)', () {
    test('an offer pauses a week after a choice', () {
      expect(offerPauseDays, 7);
      expect(nextOfferFrom(_day(3)), _day(10));
      expect(offerOpenOn(null, _day(0)), isTrue);
      expect(offerOpenOn(_day(10), _day(9)), isFalse);
      expect(offerOpenOn(_day(10), _day(10)), isTrue);
    });

    test('goal weeks run from the start; only finished weeks are judged', () {
      expect(goalWeekStart(startedOn: _day(0), today: _day(0)), _day(0));
      expect(goalWeekStart(startedOn: _day(0), today: _day(6)), _day(0));
      expect(goalWeekStart(startedOn: _day(0), today: _day(7)), _day(7));
      expect(goalWeekStart(startedOn: _day(0), today: _day(20)), _day(14));
      expect(fullWeekStarts(startedOn: _day(0), today: _day(6)), isEmpty);
      expect(fullWeekStarts(startedOn: _day(0), today: _day(7)), [_day(0)]);
      expect(fullWeekStarts(startedOn: _day(0), today: _day(14)), [_day(0), _day(7)]);
    });

    test('easier goes one step up, again on a second tap, never above the usual', () {
      // Usual 21, step 5: 16 → 21 at most.
      expect(easierWeeklyTarget(current: 11, usualPerWeek: 21), 16);
      expect(easierWeeklyTarget(current: 16, usualPerWeek: 21), 21);
      expect(easierWeeklyTarget(current: 21, usualPerWeek: 21), 21);
      // At the first step it still eases, toward the usual.
      expect(easierWeeklyTarget(current: firstWeeklyTarget(14), usualPerWeek: 14), 14);
      // Fast food: one a week.
      expect(easierWeeklyTarget(current: 2, usualPerWeek: 4, fastFood: true), 3);
    });

    test('caffeine keeps counting by default; the others a weekly estimate', () {
      expect(maintenanceModes(CutDownKind.caffeine), [MaintenanceMode.keepCounting, MaintenanceMode.stopTracking]);
      expect(maintenanceModes(CutDownKind.sweets).first, defaultMaintenance);
    });

    test('caffeine drift: two judged weeks in a row not met', () {
      expect(caffeineDriftOffered([true, false]), isFalse);
      expect(caffeineDriftOffered([false, false]), isTrue);
      expect(caffeineDriftOffered([false, null, false]), isTrue);
      expect(caffeineDriftOffered([false, true]), isFalse);
    });
  });
}

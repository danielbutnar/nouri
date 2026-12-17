// Adherence (adherence.dart), written from its doc comments, the rules it
// cites and docs/phases/phase-10-spine.md Done criterion 8: adherence from
// ticks or weekly results; SRBAI every 14 days; step-down (5 of 7 for 3
// weeks and SRBAI >= 5 twice), add-a-second-change (>= 70% for 2 weeks),
// make-easier (< 40% over 2 weeks, or 4 "Not today" in 14 days), step-up
// (below 3 of 7 for 2 weeks): always offers, never automatic; a hold or a
// slow pace removes every "more" offer, never the easier one.
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Thursday 17 December 2026.
final today = DateTime.utc(2026, 12, 17);

DateTime day(int offset) => addDays(today, offset);

const y = HabitTick.yes;
const p = HabitTick.partly;
const n = HabitTick.notToday;

/// Ticks from [start], one entry a day (null: no tick that day).
Map<DateTime, HabitTick> ticksFrom(DateTime start, List<HabitTick?> days) => {
  for (var k = 0; k < days.length; k++)
    if (days[k] != null) addDays(start, k): days[k]!,
};

/// [count] copies of [t].
List<HabitTick?> times(int count, HabitTick? t) => List.filled(count, t);

/// A week with [yes] yes ticks, then [partly] partly ticks, the rest empty.
List<HabitTick?> week({int yes = 0, int partly = 0, int not = 0}) => [
  ...times(yes, y),
  ...times(partly, p),
  ...times(not, n),
  ...times(7 - yes - partly - not, null),
];

SrbaiCheck check(int offset, List<int> answers) => SrbaiCheck(day(offset), answers);

/// Two checks of mean 5.0, 14 days apart, inside a step that started 21
/// days ago.
final formedChecks = [
  check(-14, [5, 5, 5, 5]),
  check(0, [4, 6, 5, 5]),
];

StepOffers offers({
  required Map<DateTime, HabitTick> ticks,
  required DateTime startedOn,
  List<SrbaiCheck> checks = const [],
  bool mayStretch = true,
  bool mayStart = true,
  bool lowPeriod = false,
  bool queuedOrSecond = false,
  DateTime? on,
}) => offersFromTicks(
  ticks: ticks,
  checks: checks,
  startedOn: startedOn,
  today: on ?? today,
  mayStretch: mayStretch,
  mayStart: mayStart,
  lowPeriod: lowPeriod,
  queuedOrSecond: queuedOrSecond,
);

void main() {
  group('the thresholds are the cited ones', () {
    test('SRBAI every 14 days, formed at 5.0 (03 S2)', () {
      expect(srbaiEveryDays, 14);
      expect(srbaiFormed, 5.0);
    });

    test('70% for a second change (03 S3), under 40% to make easier (03 Measures)', () {
      expect(secondChangeShare, .7);
      expect(makeEasierShare, .4);
    });

    test('4 "Not today" in a 14-day window (0012 §3)', () {
      expect(notTodayEaseCount, 4);
      expect(adherenceWindowDays, 14);
    });

    test('step-down 5 of 7 for 3 weeks, step-up below 3 of 7 for 2 weeks (0012 §3)', () {
      expect(stepDownDays, 5);
      expect(stepDownWeeks, 3);
      expect(stepUpBelowDays, 3);
      expect(stepUpWeeks, 2);
    });
  });

  group('SrbaiCheck', () {
    test('four answers from 1 to 7; the mean', () {
      expect(SrbaiCheck(today, [1, 1, 1, 1]).mean, 1);
      expect(SrbaiCheck(today, [7, 7, 7, 7]).mean, 7);
      expect(SrbaiCheck(today, [5, 5, 5, 4]).mean, 4.75);
      expect(SrbaiCheck(today, [5, 5, 5, 6]).mean, 5.25);
    });

    test('three or five answers are refused', () {
      expect(() => SrbaiCheck(today, [5, 5, 5]), throwsArgumentError);
      expect(() => SrbaiCheck(today, [5, 5, 5, 5, 5]), throwsArgumentError);
      expect(() => SrbaiCheck(today, []), throwsArgumentError);
    });

    test('an answer of 0 or 8 is refused', () {
      expect(() => SrbaiCheck(today, [0, 5, 5, 5]), throwsArgumentError);
      expect(() => SrbaiCheck(today, [5, 5, 5, 8]), throwsArgumentError);
      expect(() => SrbaiCheck(today, [5, -1, 5, 5]), throwsArgumentError);
    });

    test('the answers cannot be changed afterwards', () {
      final given = [5, 5, 5, 5];
      final c = SrbaiCheck(today, given);
      given[0] = 1;
      expect(c.answers, [5, 5, 5, 5]);
      expect(() => c.answers[0] = 1, throwsUnsupportedError);
    });

    test('JSON round trip through jsonEncode / jsonDecode', () {
      final c = SrbaiCheck(today, [3, 4, 6, 7]);
      final j = jsonDecode(jsonEncode(c.toJson())) as Map;
      expect(j['on'], '2026-12-17');
      final back = SrbaiCheck.fromJson(j.cast());
      expect(back, c);
      expect(back.hashCode, c.hashCode);
      expect(back.mean, 5);
    });

    test('equality looks at the day and every answer', () {
      expect(SrbaiCheck(today, [1, 2, 3, 4]), SrbaiCheck(today, [1, 2, 3, 4]));
      expect(SrbaiCheck(today, [1, 2, 3, 4]), isNot(SrbaiCheck(today, [4, 3, 2, 1])));
      expect(SrbaiCheck(today, [1, 2, 3, 4]), isNot(SrbaiCheck(day(1), [1, 2, 3, 4])));
    });

    test('malformed JSON throws', () {
      expect(
        () => SrbaiCheck.fromJson({
          'on': 'today',
          'answers': <int>[5, 5, 5, 5],
        }),
        throwsFormatException,
      );
      expect(() => SrbaiCheck.fromJson({'on': '2026-12-17'}), throwsA(isA<TypeError>()));
      expect(
        () => SrbaiCheck.fromJson({
          'on': '2026-12-17',
          'answers': <int>[9, 5, 5, 5],
        }),
        throwsArgumentError,
      );
    });
  });

  group('srbaiDue: every 14 days, never before the first 14', () {
    test('day 13 of a step: not due; day 14 and 15: due (no check yet)', () {
      expect(srbaiDue(startedOn: day(-13), checks: const [], today: today), isFalse);
      expect(srbaiDue(startedOn: day(-14), checks: const [], today: today), isTrue);
      expect(srbaiDue(startedOn: day(-15), checks: const [], today: today), isTrue);
    });

    test('the step starts today: not due', () {
      expect(srbaiDue(startedOn: today, checks: const [], today: today), isFalse);
    });

    test('13 days after the last check: not due; 14 and 15: due', () {
      final start = day(-40);
      expect(
        srbaiDue(
          startedOn: start,
          checks: [
            check(-13, [4, 4, 4, 4]),
          ],
          today: today,
        ),
        isFalse,
      );
      expect(
        srbaiDue(
          startedOn: start,
          checks: [
            check(-14, [4, 4, 4, 4]),
          ],
          today: today,
        ),
        isTrue,
      );
      expect(
        srbaiDue(
          startedOn: start,
          checks: [
            check(-15, [4, 4, 4, 4]),
          ],
          today: today,
        ),
        isTrue,
      );
    });

    test('a check today: not due', () {
      expect(
        srbaiDue(
          startedOn: day(-40),
          checks: [
            check(0, [4, 4, 4, 4]),
          ],
          today: today,
        ),
        isFalse,
      );
    });

    test('the latest check counts, whatever the list order', () {
      final checks = [
        check(-3, [4, 4, 4, 4]),
        check(-30, [4, 4, 4, 4]),
        check(-17, [4, 4, 4, 4]),
      ];
      expect(srbaiDue(startedOn: day(-40), checks: checks, today: today), isFalse);
    });

    test('a check from before this step started does not count', () {
      final checks = [
        check(-20, [6, 6, 6, 6]),
      ];
      expect(srbaiDue(startedOn: day(-14), checks: checks, today: today), isTrue);
    });

    test('a check on the start day counts', () {
      expect(
        srbaiDue(
          startedOn: day(-20),
          checks: [
            check(-20, [4, 4, 4, 4]),
          ],
          today: today,
        ),
        isTrue,
      );
      expect(
        srbaiDue(
          startedOn: day(-20),
          checks: [
            check(-20, [4, 4, 4, 4]),
          ],
          today: day(-7),
        ),
        isFalse,
      );
    });

    test('a clock time today is read as the calendar day', () {
      expect(srbaiDue(startedOn: day(-14), checks: const [], today: DateTime(2026, 12, 17, 9, 30)), isTrue);
    });
  });

  group('srbaiFormedTwice: the last two checks both at least 5', () {
    final start = day(-60);

    test('no check or one check: not formed', () {
      expect(srbaiFormedTwice(const [], start), isFalse);
      expect(
        srbaiFormedTwice([
          check(-1, [7, 7, 7, 7]),
        ], start),
        isFalse,
      );
    });

    test('two at exactly 5.0: formed (at the threshold)', () {
      expect(srbaiFormedTwice(formedChecks, start), isTrue);
    });

    test('two checks in a row means 14 days apart: 7 or 13 days apart is not formed, 14 is', () {
      for (final (gap, want) in [(1, false), (7, false), (13, false), (14, true), (20, true)]) {
        expect(
          srbaiFormedTwice([
            check(-gap, [6, 6, 6, 6]),
            check(0, [6, 6, 6, 6]),
          ], start),
          want,
          reason: 'gap $gap',
        );
      }
    });

    test('a second answer a day after a check does not make two in a row', () {
      expect(
        srbaiFormedTwice([
          check(-15, [6, 6, 6, 6]),
          check(-1, [6, 6, 6, 6]),
          check(0, [6, 6, 6, 6]),
        ], start),
        isFalse,
      );
    });

    test('two at 5.25: formed (above)', () {
      expect(
        srbaiFormedTwice([
          check(-14, [5, 5, 5, 6]),
          check(0, [5, 5, 5, 6]),
        ], start),
        isTrue,
      );
    });

    test('either at 4.75: not formed (below)', () {
      expect(
        srbaiFormedTwice([
          check(-14, [5, 5, 5, 4]),
          check(0, [5, 5, 5, 5]),
        ], start),
        isFalse,
      );
      expect(
        srbaiFormedTwice([
          check(-14, [5, 5, 5, 5]),
          check(0, [5, 5, 5, 4]),
        ], start),
        isFalse,
      );
    });

    test('an older low check does not matter; a newer low one does', () {
      expect(
        srbaiFormedTwice([
          check(-28, [2, 2, 2, 2]),
          check(-14, [5, 5, 5, 5]),
          check(0, [6, 6, 6, 6]),
        ], start),
        isTrue,
      );
      expect(
        srbaiFormedTwice([
          check(-28, [6, 6, 6, 6]),
          check(-14, [6, 6, 6, 6]),
          check(0, [4, 4, 4, 4]),
        ], start),
        isFalse,
      );
    });

    test('order of the list does not matter: the latest two by date', () {
      expect(
        srbaiFormedTwice([
          check(0, [6, 6, 6, 6]),
          check(-28, [2, 2, 2, 2]),
          check(-14, [5, 5, 5, 5]),
        ], start),
        isTrue,
      );
      expect(
        srbaiFormedTwice([
          check(0, [3, 3, 3, 3]),
          check(-28, [6, 6, 6, 6]),
          check(-14, [6, 6, 6, 6]),
        ], start),
        isFalse,
      );
    });

    test('checks from before the step started do not count', () {
      expect(
        srbaiFormedTwice([
          check(-30, [6, 6, 6, 6]),
          check(-16, [6, 6, 6, 6]),
        ], day(-15)),
        isFalse,
      );
      expect(
        srbaiFormedTwice([
          check(-30, [6, 6, 6, 6]),
          check(0, [6, 6, 6, 6]),
        ], day(-15)),
        isFalse,
      );
    });
  });

  group('tickValue', () {
    test('yes 1, partly half, not today 0', () {
      expect(tickValue(HabitTick.yes), 1);
      expect(tickValue(HabitTick.partly), .5);
      expect(tickValue(HabitTick.notToday), 0);
    });
  });

  group('weeksFromTicks: full weeks only', () {
    test('6 days in: no full week; 7 days: one; 13: one; 14: two', () {
      expect(weeksFromTicks(ticks: const {}, startedOn: day(-5), today: today), isEmpty);
      expect(weeksFromTicks(ticks: const {}, startedOn: day(-6), today: today), hasLength(1));
      expect(weeksFromTicks(ticks: const {}, startedOn: day(-12), today: today), hasLength(1));
      expect(weeksFromTicks(ticks: const {}, startedOn: day(-13), today: today), hasLength(2));
    });

    test('weeks start on the step start, every 7 days; target is carried', () {
      final w = weeksFromTicks(ticks: const {}, startedOn: day(-20), today: today, target: 4);
      expect(w.map((e) => e.start), [day(-20), day(-13), day(-6)]);
      expect(w.every((e) => e.target == 4 && e.met == null), isTrue);
    });

    test('done counts yes 1 and partly half; not today 0', () {
      final start = day(-13);
      final ticks = ticksFrom(start, [...week(yes: 3, partly: 2, not: 2), ...week(yes: 7)]);
      final w = weeksFromTicks(ticks: ticks, startedOn: start, today: today);
      expect(w.map((e) => e.done), [4.0, 7.0]);
    });

    test('ticks before the start and in the unfinished week are not in any week', () {
      final start = day(-9);
      final ticks = {...ticksFrom(day(-20), times(11, y)), ...ticksFrom(start, times(10, y))};
      final w = weeksFromTicks(ticks: ticks, startedOn: start, today: today);
      expect(w.single.done, 7);
    });

    test('WeekOutcome equality', () {
      expect(
        WeekOutcome(start: today, done: 3.5, target: 4, met: false),
        WeekOutcome(start: today, done: 3.5, target: 4, met: false),
      );
      expect(WeekOutcome(start: today, done: 3.5), isNot(WeekOutcome(start: today, done: 4)));
      expect(
        WeekOutcome(start: today, done: 3.5, met: true).hashCode,
        WeekOutcome(start: today, done: 3.5, met: true).hashCode,
      );
    });
  });

  group('Adherence.of: the last 14 days', () {
    test('a step started today: one day in the window', () {
      final a = Adherence.of(ticks: {today: y}, startedOn: today, today: today);
      expect(a.days, 1);
      expect(a.share, 1);
      expect(a.notToday, 0);
    });

    test('early in a step the window is the days since the start', () {
      final start = day(-5);
      final a = Adherence.of(ticks: ticksFrom(start, [y, p, n, null, y, y]), startedOn: start, today: today);
      expect(a.days, 6);
      expect(a.share, closeTo(3.5 / 6, 1e-9));
      expect(a.notToday, 1);
    });

    test('a long step: 14 days; day -14 is out, day -13 is in', () {
      final a = Adherence.of(ticks: {day(-14): y, day(-13): y, day(-20): n}, startedOn: day(-60), today: today);
      expect(a.days, 14);
      expect(a.share, closeTo(1 / 14, 1e-9));
      expect(a.notToday, 0);
    });

    test('ticks before the start are not in the window', () {
      final a = Adherence.of(ticks: {day(-6): n, day(-5): n, day(-3): y}, startedOn: day(-3), today: today);
      expect(a.days, 4);
      expect(a.notToday, 0);
      expect(a.share, .25);
    });

    test('a start after today: an empty window', () {
      final a = Adherence.of(ticks: {today: y}, startedOn: day(1), today: today);
      expect(a.days, 0);
      expect(a.share, 0);
      expect(a.notToday, 0);
    });
  });

  group('offers: make it easier (< 40% over 2 weeks; 4 "Not today" in 14 days)', () {
    final start = day(-13); // 14 days run, today included.

    test('5.5 of 14 (39%): offered', () {
      expect(offers(ticks: ticksFrom(start, [...times(5, y), p]), startedOn: start).makeEasier, isTrue);
    });

    test('6 of 14 (43%): not offered', () {
      expect(offers(ticks: ticksFrom(start, times(6, y)), startedOn: start).makeEasier, isFalse);
    });

    test('nothing ticked in 14 days: offered', () {
      expect(offers(ticks: const {}, startedOn: start).makeEasier, isTrue);
    });

    test('13 days in with nothing ticked: not yet (2 weeks not run)', () {
      expect(offers(ticks: const {}, startedOn: day(-12)).makeEasier, isFalse);
    });

    test('3 "Not today" with the rest done: not offered', () {
      expect(offers(ticks: ticksFrom(start, [...times(3, n), ...times(11, y)]), startedOn: start).makeEasier, isFalse);
    });

    test('4 "Not today" with the rest done (71%): offered', () {
      expect(offers(ticks: ticksFrom(start, [...times(4, n), ...times(10, y)]), startedOn: start).makeEasier, isTrue);
    });

    test('5 "Not today": offered', () {
      expect(offers(ticks: ticksFrom(start, [...times(5, n), ...times(9, y)]), startedOn: start).makeEasier, isTrue);
    });

    test('"Not today" outside the 14-day window does not count', () {
      final s = day(-30);
      final ticks = {
        ...ticksFrom(s, [...times(10, n), ...times(7, y)]),
        ...ticksFrom(start, times(14, y)),
      };
      expect(offers(ticks: ticks, startedOn: s).makeEasier, isFalse);
    });

    test('a hold, a slow pace or a low period never removes the easier offer', () {
      final o = offers(ticks: const {}, startedOn: start, mayStart: false, mayStretch: false, lowPeriod: true);
      expect(o.makeEasier, isTrue);
      expect(o.any, isTrue);
    });

    test(
      '4 "Not today" within the first 14 days of a step: offered at once (0012 §3: "4 or more times in 14 days")',
      () {
        final s = day(-9);
        expect(offers(ticks: ticksFrom(s, [...times(4, n), ...times(6, y)]), startedOn: s).makeEasier, isTrue);
        final early = day(-3);
        expect(offers(ticks: ticksFrom(early, times(4, n)), startedOn: early).makeEasier, isTrue);
        expect(offers(ticks: ticksFrom(early, [...times(3, n), y]), startedOn: early).makeEasier, isFalse);
      },
    );

    test('a low share alone still waits for the full 2 weeks', () {
      final s = day(-9);
      expect(offers(ticks: ticksFrom(s, [...times(3, n), ...times(7, null)]), startedOn: s).makeEasier, isFalse);
    });
  });

  group('offers: add a second change (>= 70% for 2 weeks; 03 S3)', () {
    final start = day(-13);

    test('10 of 14 (71%): offered', () {
      expect(offers(ticks: ticksFrom(start, times(10, y)), startedOn: start).secondChange, isTrue);
    });

    test('9.5 of 14 (68%): not offered', () {
      expect(offers(ticks: ticksFrom(start, [...times(9, y), p]), startedOn: start).secondChange, isFalse);
    });

    test('14 of 14: offered', () {
      expect(offers(ticks: ticksFrom(start, times(14, y)), startedOn: start).secondChange, isTrue);
    });

    test('13 days of 13 done: not yet (2 weeks not run)', () {
      final s = day(-12);
      expect(offers(ticks: ticksFrom(s, times(13, y)), startedOn: s).secondChange, isFalse);
    });

    test('a hold or a slow pace removes it', () {
      final ticks = ticksFrom(start, times(14, y));
      expect(offers(ticks: ticks, startedOn: start, mayStart: false).secondChange, isFalse);
      expect(offers(ticks: ticks, startedOn: start, mayStretch: false).secondChange, isFalse);
    });

    test('never together with "make it easier": 4 "Not today" at 71% offers only the easier step', () {
      final o = offers(ticks: ticksFrom(start, [...times(4, n), ...times(10, y)]), startedOn: start);
      expect(o.makeEasier, isTrue);
      expect(o.secondChange, isFalse);
    });

    test('a step already queued removes it (one active, at most one queued)', () {
      expect(
        offers(ticks: ticksFrom(start, times(14, y)), startedOn: start, queuedOrSecond: true).secondChange,
        isFalse,
      );
    });

    test('a habit that is formed offers the next rung instead', () {
      final s = day(-20);
      final o = offers(ticks: ticksFrom(s, times(21, y)), startedOn: s, checks: formedChecks);
      expect(o.nextRung, isTrue);
      expect(o.secondChange, isFalse);
    });
  });

  group('offers: next rung and fewer reminders (5 of 7 for 3 weeks and SRBAI >= 5 twice)', () {
    final start = day(-20); // three full weeks.
    final fiveEach = ticksFrom(start, [...week(yes: 5), ...week(yes: 5), ...week(yes: 5)]);

    test('5 of 7 in each of 3 weeks, SRBAI 5.0 twice: both offered (at the thresholds)', () {
      final o = offers(ticks: fiveEach, startedOn: start, checks: formedChecks);
      expect(o.nextRung, isTrue);
      expect(o.stepDownReminders, isTrue);
      expect(o.makeEasier, isFalse);
      expect(o.stepUpReminders, isFalse);
    });

    test('one week at 4.5: neither (below 5 of 7)', () {
      final ticks = ticksFrom(start, [...week(yes: 5), ...week(yes: 4, partly: 1), ...week(yes: 5)]);
      final o = offers(ticks: ticks, startedOn: start, checks: formedChecks);
      expect(o.nextRung, isFalse);
      expect(o.stepDownReminders, isFalse);
    });

    test('6 of 7 each week: offered (above)', () {
      final ticks = ticksFrom(start, [...week(yes: 6), ...week(yes: 6), ...week(yes: 6)]);
      expect(offers(ticks: ticks, startedOn: start, checks: formedChecks).nextRung, isTrue);
    });

    test('partly ticks count half: 4 yes + 2 partly is 5', () {
      final w = week(yes: 4, partly: 2);
      final ticks = ticksFrom(start, [...w, ...w, ...w]);
      expect(offers(ticks: ticks, startedOn: start, checks: formedChecks).nextRung, isTrue);
    });

    test('only 2 full weeks, every day done: not yet', () {
      final s = day(-19);
      expect(offers(ticks: ticksFrom(s, times(20, y)), startedOn: s, checks: formedChecks).nextRung, isFalse);
    });

    test('an early bad week does not matter once the last 3 are good', () {
      final s = day(-27);
      final ticks = ticksFrom(s, [...week(), ...week(yes: 5), ...week(yes: 5), ...week(yes: 5)]);
      expect(offers(ticks: ticks, startedOn: s, checks: formedChecks).nextRung, isTrue);
    });

    test('the last week below 5: not offered', () {
      final s = day(-27);
      final ticks = ticksFrom(s, [...week(yes: 7), ...week(yes: 7), ...week(yes: 7), ...week(yes: 4)]);
      expect(offers(ticks: ticks, startedOn: s, checks: formedChecks).nextRung, isFalse);
    });

    test('SRBAI below 5 on the last check, or only one check: not offered', () {
      expect(
        offers(
          ticks: fiveEach,
          startedOn: start,
          checks: [
            check(-14, [5, 5, 5, 5]),
            check(0, [5, 5, 5, 4]),
          ],
        ).nextRung,
        isFalse,
      );
      expect(
        offers(
          ticks: fiveEach,
          startedOn: start,
          checks: [
            check(0, [7, 7, 7, 7]),
          ],
        ).nextRung,
        isFalse,
      );
      expect(offers(ticks: fiveEach, startedOn: start).stepDownReminders, isFalse);
    });

    test('a slow pace or a hold removes the next rung, not the fewer-reminders question', () {
      final o = offers(ticks: fiveEach, startedOn: start, checks: formedChecks, mayStretch: false);
      expect(o.nextRung, isFalse);
      expect(o.stepDownReminders, isTrue);
    });

    test('no step-down of reminders during a low period (0012 §3)', () {
      final o = offers(ticks: fiveEach, startedOn: start, checks: formedChecks, lowPeriod: true);
      expect(o.stepDownReminders, isFalse);
    });
  });

  group('offers: reminders back on (below 3 of 7 for 2 weeks)', () {
    final start = day(-13);

    test('2.5 of 7 in both weeks: offered (below)', () {
      final w = week(yes: 2, partly: 1);
      expect(offers(ticks: ticksFrom(start, [...w, ...w]), startedOn: start).stepUpReminders, isTrue);
    });

    test('3 of 7 in one of the two weeks: not offered (at the threshold)', () {
      final ticks = ticksFrom(start, [...week(yes: 2), ...week(yes: 3)]);
      expect(offers(ticks: ticks, startedOn: start).stepUpReminders, isFalse);
      final ticks2 = ticksFrom(start, [...week(yes: 3), ...week(yes: 2)]);
      expect(offers(ticks: ticks2, startedOn: start).stepUpReminders, isFalse);
    });

    test('only one full week: not yet', () {
      final s = day(-12);
      expect(offers(ticks: const {}, startedOn: s).stepUpReminders, isFalse);
    });

    test('the last two weeks count, not the first', () {
      final s = day(-20);
      final low = ticksFrom(s, [...week(yes: 7), ...week(yes: 1), ...week(yes: 2)]);
      expect(offers(ticks: low, startedOn: s).stepUpReminders, isTrue);
      final recovered = ticksFrom(s, [...week(), ...week(yes: 1), ...week(yes: 4)]);
      expect(offers(ticks: recovered, startedOn: s).stepUpReminders, isFalse);
    });

    test('a hold does not remove it (it makes things easier, not harder)', () {
      expect(offers(ticks: const {}, startedOn: start, mayStart: false, mayStretch: false).stepUpReminders, isTrue);
    });
  });

  group('offersFromWeeks: a weekly step (phase 8 parity)', () {
    WeekOutcome w(int k, bool? met) => WeekOutcome(start: day(-7 * (10 - k)), done: 2, target: 3, met: met);
    StepOffers of(List<bool?> mets, {bool mayStretch = true}) =>
        offersFromWeeks(weeks: [for (var k = 0; k < mets.length; k++) w(k, mets[k])], mayStretch: mayStretch);

    test('the thresholds are phase 8\'s', () {
      expect(weeksAdvanceWindow, 4);
      expect(weeksAdvanceNeeded, 3);
      expect(weeksEaseAfter, 2);
    });

    test('no weeks: nothing', () {
      expect(of(const []), const StepOffers());
    });

    test('easier after 2 judged weeks in a row not met, not after 1', () {
      expect(of([false]).makeEasier, isFalse);
      expect(of([false, false]).makeEasier, isTrue);
      expect(of([true, false, false]).makeEasier, isTrue);
      expect(of([false, true]).makeEasier, isFalse);
      expect(of([false, false, true]).makeEasier, isFalse);
    });

    test('a special week (met null) is skipped, never counted against anyone', () {
      expect(of([false, null, false]).makeEasier, isTrue, reason: 'the two judged weeks are both not met');
      expect(of([false, null]).makeEasier, isFalse);
      expect(of([null, null, null, null]), const StepOffers());
      expect(of([true, null, true, null, true]).nextRung, isTrue);
    });

    test('next rung after 3 met of the last 4 judged, not 2 of 4', () {
      expect(of([true, true]).nextRung, isFalse);
      expect(of([true, true, true]).nextRung, isTrue);
      expect(of([true, false, true, true]).nextRung, isTrue);
      expect(of([true, false, true, false]).nextRung, isFalse);
      expect(of([true, true, true, false, false, true]).nextRung, isFalse, reason: 'last 4: t f f t');
      expect(of([false, false, true, true, true]).nextRung, isTrue, reason: 'last 4: f t t t');
    });

    test('a slow pace or a hold removes the next rung, never the easier step', () {
      expect(of([true, true, true, true], mayStretch: false).nextRung, isFalse);
      expect(of([true, false, false], mayStretch: false).makeEasier, isTrue);
    });

    test('never both, and no reminder or second-change offer from weeks', () {
      for (final mets in [
        [true, true, true, false, false],
        [true, true, true, true],
        [false, false],
      ]) {
        final o = of(mets);
        expect(o.makeEasier && o.nextRung, isFalse, reason: '$mets');
        expect(o.stepDownReminders || o.stepUpReminders || o.secondChange, isFalse);
      }
    });
  });

  group('offers: in general', () {
    test('a fresh step offers nothing', () {
      final o = offers(ticks: {today: y}, startedOn: today);
      expect(o, const StepOffers());
      expect(o.any, isFalse);
    });

    test('a step with ticks only before its start (an older step) offers nothing "more"', () {
      final o = offers(ticks: ticksFrom(day(-40), times(30, y)), startedOn: day(-5), checks: formedChecks);
      expect(o.nextRung, isFalse);
      expect(o.secondChange, isFalse);
    });

    test('the result is the same for a clock time today', () {
      final s = day(-13);
      final ticks = ticksFrom(s, times(10, y));
      expect(offers(ticks: ticks, startedOn: s, on: DateTime(2026, 12, 17, 21, 5)), offers(ticks: ticks, startedOn: s));
    });

    test('StepOffers equality, hash and any', () {
      for (final o in [
        const StepOffers(makeEasier: true),
        const StepOffers(nextRung: true),
        const StepOffers(stepDownReminders: true),
        const StepOffers(secondChange: true),
        const StepOffers(stepUpReminders: true),
      ]) {
        expect(o.any, isTrue);
        expect(o, isNot(const StepOffers()));
      }
      expect(const StepOffers(nextRung: true), const StepOffers(nextRung: true));
      expect(const StepOffers(nextRung: true).hashCode, const StepOffers(nextRung: true).hashCode);
      expect(const StepOffers().toString(), contains('StepOffers('));
    });
  });
}

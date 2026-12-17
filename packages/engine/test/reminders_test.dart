import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Wednesday 16 December 2026, the mockup's day.
final day0 = DateTime.utc(2026, 12, 16);

DateTime at(DateTime date, int hour, [int minute = 0]) => DateTime(date.year, date.month, date.day, hour, minute);

ReminderSchedule schedule({
  ReminderSettings settings = const ReminderSettings(),
  ReminderState state = const ReminderState(),
  DateTime? startedOn,
  bool gated = false,
  bool safetyPause = false,
  bool eatingFlagsRose = false,
  int? offerCap,
  List<(int, int)> extraQuiet = const [],
}) => ReminderSchedule(
  settings: settings,
  state: state,
  context: ReminderContext(
    startedOn: startedOn ?? day0,
    gated: gated,
    safetyPause: safetyPause,
    eatingFlagsRose: eatingFlagsRose,
    offerCap: offerCap,
    extraQuiet: extraQuiet,
  ),
);

/// A schedule past the start weeks (setup [startWeeksDays] days ago, a meal
/// logged yesterday), where the number chosen applies in full.
ReminderSchedule pastStart({ReminderSettings settings = const ReminderSettings()}) => schedule(
  settings: settings,
  state: ReminderState(occasions: {addDays(day0, -1): 1}),
  startedOn: addDays(day0, -startWeeksDays),
);

/// A state with [count] occasions logged on each of [dates].
ReminderState loggedOn(Iterable<DateTime> dates, {int count = 2}) =>
    ReminderState(occasions: {for (final d in dates) d: count});

void main() {
  group('how many a day', () {
    test('1 a day by default: the day-completer at dinner + 30 minutes', () {
      final planned = schedule().plannedFor(day0);
      expect(planned, [Reminder.capture(day0, 19 * 60 + 30, CaptureSlot.dinner)]);
      expect(clockText(planned.single.minute), '19:30');
    });

    test('the person chooses 0 to 3', () {
      for (final n in [0, 1, 2, 3]) {
        final settings = ReminderSettings(slots: ReminderSettings.slotsFor(n));
        expect(pastStart(settings: settings).plannedFor(day0), hasLength(n), reason: '$n a day');
      }
      expect(ReminderSettings.slotsFor(9), hasLength(maxRemindersPerDay));
      expect(ReminderSettings.slotsFor(2), {CaptureSlot.lunch, CaptureSlot.dinner});
    });

    test('3 a day follow the meal times, in order', () {
      final planned = pastStart(settings: ReminderSettings(slots: ReminderSettings.slotsFor(3))).plannedFor(day0);
      expect([for (final r in planned) clockText(r.minute)], ['08:30', '13:30', '19:30']);
    });

    test('nothing before setup is finished', () {
      const s = ReminderSchedule(
        settings: ReminderSettings(),
        state: ReminderState(),
        context: ReminderContext(startedOn: null),
      );
      expect(s.plannedFor(day0), isEmpty);
      expect(s.next(at(day0, 9)), isNull);
      expect(schedule().plannedFor(addDays(day0, -1)), isEmpty);
    });
  });

  group('start weeks (0012: 1 a day in weeks 1–2)', () {
    final three = ReminderSettings(slots: ReminderSettings.slotsFor(3));
    final two = ReminderSettings(slots: ReminderSettings.slotsFor(2));

    test('2 or 3 chosen: only the dinner prompt in the first 14 days', () {
      for (final settings in [two, three]) {
        final s = schedule(settings: settings);
        for (var k = 0; k < startWeeksDays; k++) {
          final date = addDays(day0, k);
          // A meal a day keeps the person out of silence, never counted.
          final logged = schedule(
            settings: settings,
            state: ReminderState(occasions: {addDays(date, -1): 1}),
          );
          expect(logged.plannedFor(date), [Reminder.capture(date, 19 * 60 + 30, CaptureSlot.dinner)], reason: 'day $k');
          expect(logged.startWeeksCap(date), isTrue);
        }
        expect(s.inStartWeeks(day0), isTrue);
        expect(s.inStartWeeks(addDays(day0, startWeeksDays - 1)), isTrue);
        expect(s.inStartWeeks(addDays(day0, startWeeksDays)), isFalse);
        expect(s.startWeeksEnd, addDays(day0, startWeeksDays));
      }
    });

    test('from day 15 the number chosen applies in full', () {
      final date = addDays(day0, startWeeksDays);
      final s = schedule(
        settings: three,
        state: ReminderState(occasions: {addDays(date, -1): 1}),
      );
      expect(
        [for (final r in s.plannedFor(date)) r.slot],
        [CaptureSlot.breakfast, CaptureSlot.lunch, CaptureSlot.dinner],
      );
      expect(s.startWeeksCap(date), isFalse);
    });

    test('next follows the cap: no breakfast or lunch prompt in the start weeks', () {
      final s = schedule(settings: three);
      expect(s.next(at(day0, 7))?.slot, CaptureSlot.dinner);
    });

    test('1 or 0 chosen are not changed, and nothing caps before setup', () {
      expect(schedule().plannedFor(day0), hasLength(1));
      expect(schedule().startWeeksCap(day0), isFalse);
      expect(schedule(settings: ReminderSettings(slots: ReminderSettings.slotsFor(0))).plannedFor(day0), isEmpty);
      const before = ReminderSchedule(
        settings: ReminderSettings(slots: {CaptureSlot.lunch, CaptureSlot.dinner}),
        state: ReminderState(),
        context: ReminderContext(startedOn: null),
      );
      expect(before.inStartWeeks(day0), isFalse);
      expect(before.startWeeksEnd, isNull);
    });
  });

  group('conditional sending (taper)', () {
    test('a counted day (2 eating occasions) gets no capture prompt', () {
      expect(schedule(state: loggedOn([day0], count: 1)).plannedFor(day0), hasLength(1));
      expect(schedule(state: loggedOn([day0], count: 2)).plannedFor(day0), isEmpty);
    });

    test('next reminder moves to tomorrow once today is counted', () {
      final next = schedule(state: loggedOn([day0])).next(at(day0, 14))!;
      expect(next.date, addDays(day0, 1));
      expect(next.minute, 19 * 60 + 30);
    });

    test('Nouri never raises the count itself: no offer goes up unless it restores a step-down', () {
      final s = schedule(state: const ReminderState(), startedOn: addDays(day0, -60));
      expect(s.offer(day0)?.kind, isNot(ReminderOfferKind.stepUp));
    });
  });

  group('quiet hours', () {
    test('22:00-07:00 by default', () {
      const settings = ReminderSettings();
      expect(settings.isQuiet(22 * 60), isTrue);
      expect(settings.isQuiet(3 * 60), isTrue);
      expect(settings.isQuiet(6 * 60 + 59), isTrue);
      expect(settings.isQuiet(7 * 60), isFalse);
      expect(settings.isQuiet(21 * 60 + 59), isFalse);
    });

    test('a prompt in quiet hours is dropped, not moved', () {
      final late = const ReminderSettings().withMealMinute(CaptureSlot.dinner, 21 * 60 + 45);
      expect(schedule(settings: late).plannedFor(day0), isEmpty);
    });

    test('a meal time stays early enough for its prompt to fall on the same day', () {
      final late = const ReminderSettings().withMealMinute(CaptureSlot.dinner, 23 * 60 + 45);
      expect(late.mealMinute(CaptureSlot.dinner), latestMealMinute);
      expect(late.promptMinute(CaptureSlot.dinner), 24 * 60 - 1);
      final stored = ReminderSettings.fromJson({
        ...const ReminderSettings().toJson(),
        'mealMinutes': {'dinner': 23 * 60 + 50},
      });
      expect(stored.promptMinute(CaptureSlot.dinner), lessThan(24 * 60));
    });

    test('the person can move them, also within the day', () {
      final settings = const ReminderSettings().copyWith(quietStart: 13 * 60, quietEnd: 15 * 60);
      expect(settings.isQuiet(14 * 60), isTrue);
      expect(settings.isQuiet(22 * 60), isFalse);
      final planned = pastStart(settings: settings.copyWith(slots: ReminderSettings.slotsFor(3))).plannedFor(day0);
      expect([for (final r in planned) r.slot], [CaptureSlot.breakfast, CaptureSlot.dinner]);
    });
  });

  group('due and next', () {
    test('due from its time for 2 hours, then gone', () {
      final s = schedule();
      expect(s.active(at(day0, 19, 29)), isNull);
      expect(s.active(at(day0, 19, 30))?.slot, CaptureSlot.dinner);
      expect(s.active(at(day0, 21, 29))?.slot, CaptureSlot.dinner);
      expect(s.active(at(day0, 21, 30)), isNull);
    });

    test('once shown it stays until answered or 2 hours pass, and is not due again', () {
      final s = schedule();
      final dinner = s.active(at(day0, 20))!;
      final shown = schedule(state: s.showed(dinner, at(day0, 20)));
      expect(shown.active(at(day0, 21, 59)), dinner);
      expect(shown.active(at(day0, 22)), isNull);
      final answered = schedule(state: shown.answered(at(day0, 20, 5)));
      expect(answered.active(at(day0, 20, 6)), isNull);
    });

    test('the latest due prompt is the one shown', () {
      final settings = const ReminderSettings(slots: {CaptureSlot.lunch, CaptureSlot.dinner})
          .withMealMinute(CaptureSlot.lunch, 18 * 60);
      expect(schedule(settings: settings).active(at(day0, 19, 45))?.slot, CaptureSlot.dinner);
    });

    test('next is the first one after now', () {
      final s = pastStart(settings: ReminderSettings(slots: ReminderSettings.slotsFor(3)));
      expect(s.next(at(day0, 7))?.slot, CaptureSlot.breakfast);
      expect(s.next(at(day0, 9))?.slot, CaptureSlot.lunch);
      expect(s.next(at(day0, 20))!.date, addDays(day0, 1));
    });
  });

  group('ignored prompts', () {
    /// Shows the dinner prompt on each of [days] days from [from] and lets
    /// each go unanswered.
    ReminderState ignoreDinners(ReminderState state, DateTime from, int days) {
      // One snack logged every day keeps the silence rule out of the way;
      // one occasion does not count the day.
      var s = state.copyWith(occasions: {for (var k = -1; k < 60; k++) addDays(day0, k): 1});
      for (var k = 0; k < days; k++) {
        final date = addDays(from, k);
        final schedule0 = schedule(state: s);
        final due = schedule0.active(at(date, 19, 30));
        if (due == null) continue;
        s = schedule(state: schedule0.showed(due, at(date, 19, 30))).settled(at(date, 21, 31));
      }
      return s;
    }

    test('4 ignored: still running', () {
      final s = ignoreDinners(const ReminderState(), day0, 4);
      expect(s.slot(CaptureSlot.dinner).ignoredInRow, 4);
      expect(schedule(state: s).plannedFor(addDays(day0, 4)), hasLength(1));
    });

    test('5 in a row pause the slot for 7 days, then it resumes', () {
      final s = ignoreDinners(const ReminderState(), day0, 5);
      final record = s.slot(CaptureSlot.dinner);
      expect(record.pausedUntil, addDays(day0, 4 + firstPauseDays));
      expect(record.offerChange, isFalse);
      for (var k = 5; k < 4 + firstPauseDays; k++) {
        expect(schedule(state: s).plannedFor(addDays(day0, k)), isEmpty, reason: 'day $k');
      }
      expect(schedule(state: s).plannedFor(addDays(day0, 4 + firstPauseDays)), hasLength(1));
    });

    test('the next 5 ignored pause it for 14 days and offer a change', () {
      var s = ignoreDinners(const ReminderState(), day0, 5);
      final resume = addDays(day0, 4 + firstPauseDays);
      s = ignoreDinners(s, resume, 5);
      final record = s.slot(CaptureSlot.dinner);
      expect(record.pauses, 2);
      expect(record.pausedUntil, addDays(resume, 4 + laterPauseDays));
      expect(record.offerChange, isTrue);
      expect(schedule(state: s).kept(CaptureSlot.dinner).slot(CaptureSlot.dinner).offerChange, isFalse);
      expect(schedule(state: s).resumed(CaptureSlot.dinner).slot(CaptureSlot.dinner).pausedUntil, isNull);
    });

    test('a log within 2 hours answers the prompt and clears the count', () {
      var s = ignoreDinners(const ReminderState(), day0, 3);
      final date = addDays(day0, 3);
      final due = schedule(state: s).active(at(date, 19, 30))!;
      s = schedule(state: s).showed(due, at(date, 19, 30));
      s = schedule(state: s).logged(date, 2, at(date, 21));
      expect(s.shown.last.outcome, PromptOutcome.answered);
      expect(s.slot(CaptureSlot.dinner).ignoredInRow, 0);
    });

    test('a log after the window does not answer it', () {
      var s = schedule().showed(schedule().active(at(day0, 19, 30))!, at(day0, 19, 30));
      s = schedule(state: s).logged(day0, 1, at(day0, 21, 45));
      expect(s.shown.last.outcome, PromptOutcome.pending);
      s = schedule(state: s).settled(at(day0, 21, 46));
      expect(s.shown.last.outcome, PromptOutcome.ignored);
      expect(s.slot(CaptureSlot.dinner).ignoredInRow, 1);
    });
  });

  group('Not today', () {
    test('pauses the rest of the day, and only that day', () {
      final s = schedule(state: schedule().notToday(day0, at(day0, 12)));
      expect(s.plannedFor(day0), isEmpty);
      expect(s.active(at(day0, 19, 30)), isNull);
      expect(s.plannedFor(addDays(day0, 1)), hasLength(1));
      expect(schedule(state: s.undoNotToday(day0)).plannedFor(day0), hasLength(1));
    });

    test('a waiting prompt counts as answered', () {
      final shown = schedule().showed(schedule().active(at(day0, 19, 30))!, at(day0, 19, 30));
      final s = schedule(state: shown).notToday(day0, at(day0, 19, 31));
      expect(s.shown.single.outcome, PromptOutcome.answered);
    });

    test('pressed on a notification heard late, that prompt still counts as answered', () {
      final dinner = schedule().active(at(day0, 19, 30))!;
      final settled = schedule(state: schedule().showed(dinner, at(day0, 19, 30))).settled(at(day0, 23));
      expect(settled.shown.single.outcome, PromptOutcome.ignored);
      expect(settled.slots[CaptureSlot.dinner]?.ignoredInRow, 1);
      final s = schedule(state: settled).notToday(day0, at(day0, 19, 40), reminder: dinner);
      expect(s.shown.single.outcome, PromptOutcome.answered);
      expect(s.slots[CaptureSlot.dinner]?.ignoredInRow ?? 0, 0);
      expect(s.notToday, contains(day0));
    });
  });

  group('answered from its own notification', () {
    test('counts even after its 2 hours or once settled as ignored', () {
      final dinner = schedule().active(at(day0, 19, 30))!;
      final shown = schedule(state: schedule().showed(dinner, at(day0, 19, 30)));
      // Read at 23:00 for a press at 22:00: past the window.
      expect(schedule(state: shown.answered(at(day0, 22))).state.shown.single.outcome, PromptOutcome.pending);
      expect(shown.answeredPrompt(dinner, at(day0, 22)).shown.single.outcome, PromptOutcome.answered);
      final settled = schedule(state: shown.settled(at(day0, 23)));
      final answered = settled.answeredPrompt(dinner, at(day0, 20));
      expect(answered.shown.single.outcome, PromptOutcome.answered);
      expect(answered.slots[CaptureSlot.dinner]?.ignoredInRow ?? 0, 0);
    });

    test('one not recorded as shown (Linux) is recorded at its time, answered, if it was due', () {
      final dinner = schedule().active(at(day0, 19, 30))!;
      final s = schedule().answeredPrompt(dinner, at(day0, 19, 35));
      expect(s.shown.single.reminder, dinner);
      expect(s.shown.single.shownAt, dinner.at);
      expect(s.shown.single.outcome, PromptOutcome.answered);
      expect(schedule(state: s).active(at(day0, 19, 50)), isNull);
      // Not before its time, and not one that was not due.
      expect(schedule().answeredPrompt(dinner, at(day0, 19)).shown, isEmpty);
      final notDue = Reminder.capture(day0, 8 * 60, CaptureSlot.breakfast);
      expect(schedule().answeredPrompt(notDue, at(day0, 9)).shown, isEmpty);
    });

    test('not before it was shown, and other prompts only within their window', () {
      final dinner = schedule().active(at(day0, 19, 30))!;
      final shown = schedule(state: schedule().showed(dinner, at(day0, 19, 30)));
      expect(shown.answeredPrompt(dinner, at(day0, 19)).shown.single.outcome, PromptOutcome.pending);
      final other = Reminder.capture(addDays(day0, 1), 19 * 60 + 30, CaptureSlot.dinner);
      expect(shown.answeredPrompt(other, at(day0, 22)).shown.single.outcome, PromptOutcome.pending);
    });

    test('4 times in 14 days offers an easier plan, not a step-down', () {
      final state = ReminderState(
        notToday: {
          for (final k in [1, 4, 8, 12]) addDays(day0, -k),
        },
      );
      final s = schedule(
        state: state,
        settings: ReminderSettings(slots: ReminderSettings.slotsFor(2)),
      );
      final offer = s.offer(day0)!;
      expect(offer.kind, ReminderOfferKind.easier);
      expect(offer.settings.perDay, 1);
      final three = ReminderState(
        notToday: {
          for (final k in [1, 4, 8]) addDays(day0, -k),
        },
      );
      expect(schedule(state: three).offer(day0), isNull);
      final old = ReminderState(
        notToday: {
          for (final k in [1, 4, 8, 14]) addDays(day0, -k),
        },
      );
      expect(schedule(state: old).offer(day0), isNull);
    });

    test('at the lowest level the easier offer keeps the settings (pause only)', () {
      final state = ReminderState(
        notToday: {
          for (final k in [1, 4, 8, 12]) addDays(day0, -k),
        },
      );
      const lowest = ReminderSettings(fewerDays: true);
      final offer = schedule(state: state, settings: lowest).offer(day0)!;
      expect(offer.kind, ReminderOfferKind.easier);
      expect(offer.settings, lowest);
      expect(
        schedule(
          state: state,
          settings: const ReminderSettings(slots: {}),
        ).offer(day0),
        isNull,
      );
    });
  });

  group('silence and win-back', () {
    test('days 1-2 keep the daily prompt; from day 3 only win-back', () {
      final s = schedule(state: loggedOn([day0]));
      expect(s.plannedFor(addDays(day0, 1)).single.isCapture, isTrue);
      expect(s.plannedFor(addDays(day0, 2)).single.isCapture, isTrue);
      expect(s.plannedFor(addDays(day0, 3)).single.winBack, WinBackStep.day3);
      expect(s.plannedFor(addDays(day0, 4)), isEmpty);
    });

    test('the ladder: day 3, the eve of the next Monday or 1st from day 7, day 14, day 30, then nothing', () {
      // Last log Wednesday 16 Dec: day 7 is Wed 23 Dec; the next landmark is
      // Monday 28 Dec, so its eve is Sunday 27 Dec (day 11).
      final s = schedule(state: loggedOn([day0]));
      final ladder = <int, WinBackStep>{};
      for (var k = 1; k <= 60; k++) {
        for (final r in s.plannedFor(addDays(day0, k))) {
          if (r.winBack case final step?) ladder[k] = step;
        }
      }
      expect(ladder, {3: WinBackStep.day3, 11: WinBackStep.landmark, 14: WinBackStep.day14, 30: WinBackStep.day30});
    });

    test('the 1st counts as a landmark', () {
      // Last log Mon 23 Nov 2026: day 7 is Mon 30 Nov, the eve of 1 Dec.
      final last = DateTime.utc(2026, 11, 23);
      final s = schedule(state: loggedOn([last]), startedOn: last);
      expect(s.winBackStepOn(addDays(last, 7)), WinBackStep.landmark);
    });

    test('silence counts from setup when nothing was ever logged', () {
      expect(schedule().winBackStepOn(addDays(day0, 3)), WinBackStep.day3);
    });

    test('win-back has its own off switch and sits in the budget', () {
      final s = schedule(state: loggedOn([day0]), settings: const ReminderSettings(winBack: false));
      expect(s.plannedFor(addDays(day0, 3)), isEmpty);
      final none = schedule(
        state: loggedOn([day0]),
        settings: const ReminderSettings(slots: {}),
      );
      expect(none.plannedFor(addDays(day0, 3)), isEmpty);
    });

    test('a log ends the silence and daily prompts come back', () {
      final s = schedule(state: loggedOn([day0, addDays(day0, 5)], count: 1));
      expect(s.plannedFor(addDays(day0, 6)).single.isCapture, isTrue);
    });
  });

  group('step-down and step-up', () {
    /// Counted days on [perWeek] days of each of the last [weeks] weeks before day0.
    ReminderState onTheirOwn(int perWeek, {int weeks = 3}) => loggedOn([
      for (var w = 0; w < weeks; w++)
        for (var k = 1; k <= perWeek; k++) addDays(day0, -7 * w - k),
    ]);

    test('5 of 7 unprompted counted days for 3 weeks offers a step-down', () {
      final s = schedule(state: onTheirOwn(5), startedOn: addDays(day0, -30));
      final offer = s.offer(day0)!;
      expect(offer.kind, ReminderOfferKind.stepDown);
      expect(offer.settings.fewerDays, isTrue);
    });

    test('not with only 4 a week, or only 2 weeks, or in the first 3 weeks', () {
      expect(schedule(state: onTheirOwn(4), startedOn: addDays(day0, -30)).offer(day0), isNull);
      expect(schedule(state: onTheirOwn(5, weeks: 2), startedOn: addDays(day0, -30)).offer(day0), isNull);
      expect(schedule(state: onTheirOwn(5), startedOn: addDays(day0, -20)).offer(day0), isNull);
    });

    test('prompted days do not count as on their own', () {
      final state = onTheirOwn(5);
      final prompted = ReminderState(
        occasions: state.occasions,
        shown: [
          ShownPrompt(reminder: Reminder.capture(addDays(day0, -1), 1170, CaptureSlot.dinner), shownAt: at(day0, 0)),
        ],
      );
      expect(schedule(state: prompted, startedOn: addDays(day0, -30)).offer(day0), isNull);
    });

    test('step-down levels: breakfast goes first, then lunch, then 4 days a week, then nothing', () {
      var settings = ReminderSettings(slots: ReminderSettings.slotsFor(3));
      settings = steppedDown(settings)!;
      expect(settings.slots, {CaptureSlot.lunch, CaptureSlot.dinner});
      settings = steppedDown(settings)!;
      expect(settings.slots, {CaptureSlot.dinner});
      settings = steppedDown(settings)!;
      expect(settings.fewerDays, isTrue);
      expect(steppedDown(settings), isNull);
      expect(steppedDown(const ReminderSettings(slots: {})), isNull);
    });

    test('4 days a week: Monday, Wednesday, Friday and Sunday', () {
      final s = schedule(settings: const ReminderSettings(fewerDays: true));
      final days = [
        for (var k = 0; k < 7; k++)
          if (s.plannedFor(addDays(day0, k)).isNotEmpty) addDays(day0, k).weekday,
      ];
      // A log each day keeps the silence rule out; none of these are counted.
      expect(days.length, lessThanOrEqualTo(4));
      final logged = schedule(
        settings: const ReminderSettings(fewerDays: true),
        state: loggedOn([for (var k = 0; k < 7; k++) addDays(day0, k)], count: 1),
      );
      expect({
        for (var k = 0; k < 7; k++)
          if (logged.plannedFor(addDays(day0, k)).isNotEmpty) addDays(day0, k).weekday,
      }, fewerDaysWeekdays);
    });

    test('step-up is offered only to restore what a step-down took', () {
      const before = ReminderSettings(slots: {CaptureSlot.lunch, CaptureSlot.dinner});
      final state = loggedOn([addDays(day0, -1), addDays(day0, -9)]).copyWith(beforeStepDown: () => before);
      final offer = schedule(state: state, startedOn: addDays(day0, -40)).offer(day0)!;
      expect(offer.kind, ReminderOfferKind.stepUp);
      expect(offer.settings, before);
      expect(schedule(state: schedule(state: state).steppedUp(day0)).state.beforeStepDown, isNull);
    });

    test('no step-up above an approach cap (a low period: 1 a day; verify round 1)', () {
      const before = ReminderSettings(slots: {CaptureSlot.lunch, CaptureSlot.dinner});
      final state = loggedOn([addDays(day0, -1), addDays(day0, -9)]).copyWith(beforeStepDown: () => before);
      expect(schedule(state: state, startedOn: addDays(day0, -40), offerCap: 1).offer(day0), isNull);
      // A cap at or above what it restores leaves 0012 as it was.
      expect(
        schedule(state: state, startedOn: addDays(day0, -40), offerCap: 2).offer(day0)?.kind,
        ReminderOfferKind.stepUp,
      );
    });

    test('no step-up from 1 a day on fewer days back to every day under a cap (verify round 2)', () {
      const before = ReminderSettings();
      const now = ReminderSettings(fewerDays: true);
      expect(before.perDay, 1);
      final state = loggedOn([addDays(day0, -1), addDays(day0, -9)]).copyWith(beforeStepDown: () => before);
      expect(schedule(settings: now, state: state, startedOn: addDays(day0, -40), offerCap: 1).offer(day0), isNull);
      // Without a cap, 0012 offers it back as before.
      expect(
        schedule(settings: now, state: state, startedOn: addDays(day0, -40)).offer(day0)?.kind,
        ReminderOfferKind.stepUp,
      );
    });

    test('a declined offer is quiet for 3 weeks', () {
      final s = schedule(state: onTheirOwn(5), startedOn: addDays(day0, -30));
      final declined = schedule(state: s.declined(day0), startedOn: addDays(day0, -30));
      expect(declined.offer(addDays(day0, 20)), isNull);
      final accepted = schedule(
        state: s.steppedDownFrom(const ReminderSettings(), day0),
        startedOn: addDays(day0, -30),
      );
      expect(accepted.offer(day0), isNull);
      expect(accepted.state.beforeStepDown, const ReminderSettings());
    });
  });

  group('safety cap (0003)', () {
    test('the gate allows at most 1 capture prompt a day, the evening one', () {
      final s = schedule(settings: ReminderSettings(slots: ReminderSettings.slotsFor(3)), gated: true);
      expect(s.plannedFor(day0).single.slot, CaptureSlot.dinner);
    });

    test('a rise in eating-disorder flags pauses capture prompts', () {
      expect(schedule(eatingFlagsRose: true).plannedFor(day0), isEmpty);
    });

    test('a safety pause stops every reminder, win-back and offer', () {
      final s = schedule(state: loggedOn([day0]), safetyPause: true);
      for (var k = 0; k < 40; k++) {
        expect(s.plannedFor(addDays(day0, k)), isEmpty);
      }
      expect(s.next(at(day0, 9)), isNull);
      expect(s.offer(day0), isNull);
    });

    test('a chosen pause stops everything until its end', () {
      final s = schedule(state: schedule(state: loggedOn([addDays(day0, 6)], count: 1)).pausedFor(day0, 7));
      expect(s.plannedFor(addDays(day0, 6)), isEmpty);
      expect(s.plannedFor(addDays(day0, 7)), isNotEmpty);
      expect(schedule(state: s.unpaused()).plannedFor(day0), isNotEmpty);
    });
  });

  group('cue reminder (phase 8: one shared budget)', () {
    /// A 15:00 cue every day of the week.
    const everyDay = CueReminder(minute: 15 * 60, weekdays: {1, 2, 3, 4, 5, 6, 7});
    ReminderSettings withCue(int perDay, [CueReminder cue = everyDay]) =>
        ReminderSettings(slots: ReminderSettings.slotsFor(perDay), cue: cue);
    List<String> kinds(ReminderSchedule s, [DateTime? date]) => [for (final r in s.plannedFor(date ?? day0)) r.kind];

    test('a cue answered from its notification after it was settled as ignored starts its record afresh', () {
      final s = pastStart(settings: withCue(1));
      final cue = s.plannedFor(day0).single;
      final shown = ReminderSchedule(settings: s.settings, state: s.showed(cue, cue.at), context: s.context);
      final settled = ReminderSchedule(
        settings: s.settings,
        state: shown.settled(cue.at.add(const Duration(hours: 3))),
        context: s.context,
      );
      expect(settled.state.cue.ignoredInRow, 1);
      final answered = settled.answeredPrompt(cue, cue.at.add(const Duration(minutes: 10)));
      expect(answered.shown.firstWhere((p) => p.reminder == cue).outcome, PromptOutcome.answered);
      expect(answered.cue.ignoredInRow, 0);
    });

    test('no cue unless the person sets one', () {
      expect(const ReminderSettings().cue, isNull);
      expect(kinds(pastStart()), ['dinner']);
    });

    test('user-scheduled outranks capture: the earliest slot gives way, the total stays within the day', () {
      expect(kinds(pastStart(settings: withCue(1))), ['cue']);
      expect(kinds(pastStart(settings: withCue(2))), ['cue', 'dinner']);
      expect(kinds(pastStart(settings: withCue(3))), ['lunch', 'cue', 'dinner']);
      expect(pastStart(settings: withCue(1)).plannedFor(day0).single, Reminder.cue(day0, 15 * 60));
    });

    test('perDay 0, 1, 2, 3 x gated x start weeks: never more than the cap', () {
      for (final n in [0, 1, 2, 3]) {
        for (final gated in [false, true]) {
          for (final start in [true, false]) {
            final s = schedule(
              settings: withCue(n),
              state: ReminderState(occasions: {addDays(day0, -1): 1}),
              startedOn: start ? day0 : addDays(day0, -startWeeksDays),
              gated: gated,
            );
            final cap = n == 0 ? 0 : (gated || start ? 1 : n);
            final planned = s.plannedFor(day0);
            expect(planned, hasLength(cap), reason: '$n a day, gated $gated, start weeks $start');
            if (n > 0) expect(planned.where((r) => r.isCue), hasLength(1));
            if (n > 0 && (gated || start)) expect(planned.single.isCue, isTrue, reason: 'the cue is the single one');
          }
        }
      }
    });

    test('phase 6 D4: at 1 a day (a capped offer) the cue counts inside it, never on top', () {
      for (final start in [true, false]) {
        final s = schedule(
          settings: withCue(1),
          state: ReminderState(occasions: {addDays(day0, -1): 1}),
          startedOn: start ? day0 : addDays(day0, -startWeeksDays),
          offerCap: 1,
        );
        expect(s.plannedFor(day0).single, Reminder.cue(day0, 15 * 60), reason: 'start weeks $start');
      }
    });

    test('phase 6 D4: the approach cap limits offers only; planning follows the person\'s own number', () {
      final state = ReminderState(occasions: {addDays(day0, -1): 1});
      final s = schedule(settings: withCue(3), state: state, startedOn: addDays(day0, -40), offerCap: 1);
      final planned = s.plannedFor(day0);
      expect(planned, hasLength(3), reason: 'the cap never removes what the person set');
      expect(planned.where((r) => r.isCue), hasLength(1), reason: 'the cue is one of the 3, not a 4th');
      expect(
        schedule(settings: withCue(3), state: state, startedOn: addDays(day0, -40)).plannedFor(day0),
        planned,
        reason: 'offerCap does not change planning',
      );
    });

    test('phase 6 D4: a step-up offer never counts the cue as an extra reminder', () {
      const before = ReminderSettings(slots: {CaptureSlot.lunch, CaptureSlot.dinner}, cue: everyDay);
      final now = withCue(1);
      final state = loggedOn([addDays(day0, -1), addDays(day0, -9)]).copyWith(beforeStepDown: () => before);
      final capped = schedule(settings: now, state: state, startedOn: addDays(day0, -40), offerCap: 1);
      expect(capped.offer(day0), isNull);
      final uncapped = schedule(settings: now, state: state, startedOn: addDays(day0, -40), offerCap: 2);
      final offer = uncapped.offer(day0)!;
      expect(offer.kind, ReminderOfferKind.stepUp);
      expect(offer.settings.perDay, 2, reason: 'the cue is not a slot');
      expect(
        schedule(settings: offer.settings, state: state, startedOn: addDays(day0, -40)).plannedFor(day0),
        hasLength(2),
      );
    });

    test('gated, start weeks or 0 a day: the gate and 0 hold whatever the approach cap (offers only)', () {
      for (final cap in [null, 1, 2, 3]) {
        expect(schedule(settings: withCue(0), offerCap: cap).plannedFor(day0), isEmpty);
        expect(
          schedule(settings: withCue(3), gated: true, offerCap: cap, startedOn: addDays(day0, -40)).plannedFor(day0),
          hasLength(lessThanOrEqualTo(1)),
        );
      }
    });

    test('only on the chosen weekdays; other days keep the capture slots', () {
      // day0 is a Wednesday.
      final s = pastStart(
        settings: withCue(1, const CueReminder(minute: 15 * 60, weekdays: {DateTime.thursday})),
      );
      expect(kinds(s), ['dinner']);
      expect(kinds(s, addDays(day0, 1)), ['cue']);
    });

    test('dropped, not moved, in quiet hours; the capture slot then stays', () {
      final s = pastStart(
        settings: withCue(1, const CueReminder(minute: 22 * 60 + 30, weekdays: {3})),
      );
      expect(kinds(s), ['dinner']);
    });

    test('still runs on counted days and on fewer-days days', () {
      final counted = schedule(
        settings: withCue(2),
        state: loggedOn([day0]),
        startedOn: addDays(day0, -startWeeksDays),
      );
      expect(kinds(counted), ['cue']);
      final fewer = pastStart(settings: withCue(1).copyWith(fewerDays: true));
      expect(fewerDaysWeekdays.contains(DateTime.thursday), isFalse);
      expect(kinds(fewer, addDays(day0, 1)), ['cue']);
    });

    test('Not today, a chosen pause, a safety pause and a rise in eating-disorder flags stop it', () {
      final s = pastStart(settings: withCue(2));
      expect(schedule(settings: withCue(2), state: s.notToday(day0, at(day0, 9))).plannedFor(day0), isEmpty);
      expect(schedule(settings: withCue(2), state: s.pausedFor(day0, 7)).plannedFor(day0), isEmpty);
      expect(schedule(settings: withCue(2), safetyPause: true).plannedFor(day0), isEmpty);
      expect(schedule(settings: withCue(2), eatingFlagsRose: true).plannedFor(day0), isEmpty);
    });

    test('silence: from day 3 only the win-back ladder runs', () {
      final s = schedule(settings: withCue(2), startedOn: addDays(day0, -30), state: loggedOn([addDays(day0, -3)]));
      expect(kinds(s), ['winBack.day3']);
      expect(kinds(s, addDays(day0, 1)), isEmpty);
    });

    test('due and next handle it', () {
      final s = pastStart(settings: withCue(2));
      expect(s.next(at(day0, 9)), Reminder.cue(day0, 15 * 60));
      expect(s.active(at(day0, 15, 10)), Reminder.cue(day0, 15 * 60));
      expect(s.active(at(day0, 17)), isNull);
      expect(s.next(at(day0, 16))?.slot, CaptureSlot.dinner);
    });

    test('5 ignored pause the cue for 7 days and never a capture slot', () {
      var state = ReminderState(occasions: {for (var k = -1; k < 60; k++) addDays(day0, k): 1});
      for (var k = 0; k < ignoredBeforePause; k++) {
        final date = addDays(day0, k);
        final s = schedule(settings: withCue(2), state: state, startedOn: addDays(day0, -startWeeksDays));
        final due = s.active(at(date, 15))!;
        expect(due.isCue, isTrue);
        state = schedule(state: s.showed(due, at(date, 15))).settled(at(date, 17, 1));
      }
      expect(state.cue.pausedUntil, addDays(day0, ignoredBeforePause - 1 + firstPauseDays));
      expect(state.slots, isEmpty);
      final s = schedule(settings: withCue(2), state: state, startedOn: addDays(day0, -startWeeksDays));
      expect(kinds(s, addDays(day0, 5)), ['lunch', 'dinner']);
      expect(kinds(s, addDays(day0, 4 + firstPauseDays)), ['cue', 'dinner']);
    });

    test('after the second pause: keep clears the offer; resume clears the pause', () {
      final state = ReminderState(cue: SlotRecord(pauses: 2, pausedUntil: addDays(day0, 14), offerChange: true));
      final kept = schedule(settings: withCue(1), state: state).keptCue();
      expect(kept.cue.offerChange, isFalse);
      expect(kept.cue.pausedUntil, addDays(day0, 14));
      expect(kept.cue.pauses, 2);
      final resumed = schedule(settings: withCue(1), state: state).resumedCue();
      expect(resumed.cue.pausedUntil, isNull);
      expect(resumed.cue.offerChange, isFalse);
      expect(resumed.slots, isEmpty);
    });

    test('a tap within 2 hours answers it and clears its count', () {
      final s = pastStart(settings: withCue(1));
      var state = s.showed(s.active(at(day0, 15))!, at(day0, 15));
      state = state.copyWith(cue: const SlotRecord(ignoredInRow: 3));
      state = schedule(settings: withCue(1), state: state).answered(at(day0, 15, 30));
      expect(state.shown.last.outcome, PromptOutcome.answered);
      expect(state.cue.ignoredInRow, 0);
    });

    test('a step-down and a copy keep it', () {
      expect(steppedDown(withCue(2))!.cue, everyDay);
      expect(withCue(1).copyWith(winBack: false).cue, everyDay);
      expect(withCue(1).copyWith(cue: () => null).cue, isNull);
      expect(withCue(1), isNot(const ReminderSettings()));
    });

    test('JSON: round-trips with and without the cue, and old records still load', () {
      for (final settings in [withCue(2), const ReminderSettings()]) {
        expect(ReminderSettings.fromJson(settings.toJson()), settings);
      }
      final old = const ReminderSettings().toJson()..remove('cue');
      expect(const ReminderSettings().toJson().containsKey('cue'), isFalse);
      expect(ReminderSettings.fromJson(old).cue, isNull);
      expect(Reminder.fromJson(Reminder.cue(day0, 900).toJson()), Reminder.cue(day0, 900));
      final state = ReminderState(cue: SlotRecord(pauses: 1, pausedUntil: addDays(day0, 3)));
      expect(ReminderState.fromJson(state.toJson()).toJson(), state.toJson());
      final oldState = const ReminderState().toJson()..remove('cue');
      expect(ReminderState.fromJson(oldState).cue.pausedUntil, isNull);
    });
  });

  group('storage', () {
    test('state and settings round-trip through JSON', () {
      var s = schedule(state: loggedOn([day0], count: 1));
      final state = s
          .showed(s.active(at(day0, 19, 30))!, at(day0, 19, 30))
          .copyWith(
            notToday: {addDays(day0, -2)},
            pausedUntil: () => addDays(day0, 3),
            offerAnsweredOn: () => addDays(day0, -1),
            beforeStepDown: () => ReminderSettings(slots: ReminderSettings.slotsFor(2)),
            slots: {CaptureSlot.lunch: SlotRecord(ignoredInRow: 2, pauses: 1, pausedUntil: addDays(day0, 4))},
          );
      s = schedule(state: state);
      final back = ReminderState.fromJson(state.toJson());
      expect(back.toJson(), state.toJson());
      expect(back.shown.single.reminder, state.shown.single.reminder);
      final settings = const ReminderSettings(
        winBack: false,
        quietStart: 23 * 60,
      ).withMealMinute(CaptureSlot.dinner, 18 * 60);
      expect(ReminderSettings.fromJson(settings.toJson()), settings);
    });

    test('history older than 60 days is dropped', () {
      final s = schedule(state: loggedOn([addDays(day0, -61), addDays(day0, -60)], count: 1));
      expect(s.logged(day0, 1, at(day0, 9)).occasions.keys, {addDays(day0, -60), day0});
    });
  });

  group('extra quiet windows (phase 6b sleep-window-quiet)', () {
    test('empty by default: nothing changes', () {
      expect(const ReminderContext(startedOn: null).extraQuiet, isEmpty);
      expect(schedule().plannedFor(day0), [Reminder.capture(day0, 19 * 60 + 30, CaptureSlot.dinner)]);
    });

    test('a prompt inside an extra window is dropped, not moved', () {
      final three = ReminderSettings(slots: ReminderSettings.slotsFor(3));
      final s = schedule(
        settings: three,
        state: ReminderState(occasions: {addDays(day0, -1): 1}),
        startedOn: addDays(day0, -startWeeksDays),
        // A sleep window from 19:00 to 09:00, across midnight.
        extraQuiet: const [(19 * 60, 9 * 60)],
      );
      expect([for (final r in s.plannedFor(day0)) clockText(r.minute)], ['13:30']);
    });

    test('the start is inside, the end is not; equal ends cover nothing; windows wrap', () {
      const c = ReminderContext(startedOn: null, extraQuiet: [(23 * 60, 7 * 60), (600, 600)]);
      expect(c.extraQuietCovers(23 * 60), isTrue);
      expect(c.extraQuietCovers(0), isTrue);
      expect(c.extraQuietCovers(7 * 60 - 1), isTrue);
      expect(c.extraQuietCovers(7 * 60), isFalse);
      expect(c.extraQuietCovers(600), isFalse);
      expect(c.extraQuietCovers(24 * 60 + 30), isTrue, reason: 'taken modulo a day');
      const day = ReminderContext(startedOn: null, extraQuiet: [(13 * 60, 14 * 60)]);
      expect(day.extraQuietCovers(13 * 60 + 30), isTrue);
      expect(day.extraQuietCovers(12 * 60), isFalse);
    });

    test('win-back messages respect the extra windows too', () {
      final silent = schedule(startedOn: addDays(day0, -3));
      expect(silent.plannedFor(day0), isNotEmpty);
      final quiet = schedule(startedOn: addDays(day0, -3), extraQuiet: const [(19 * 60, 20 * 60)]);
      expect(quiet.plannedFor(day0), isEmpty);
    });

    test('sleep windows from the adaptation reach the schedule as plain pairs', () {
      final pairs = extraQuietFrom(const {QuietWindow(23 * 60, 7 * 60)});
      final s = schedule(extraQuiet: pairs, settings: const ReminderSettings(quietStart: 0, quietEnd: 0));
      expect(s.context.extraQuietCovers(30), isTrue);
      expect(s.plannedFor(day0), hasLength(1));
    });
  });
}

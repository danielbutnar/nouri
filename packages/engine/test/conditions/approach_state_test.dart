import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

final day0 = DateTime.utc(2026, 12, 16);

DateTime day(int n) => DateTime.utc(2026, 12, 16 + n);

final full = InsideAnswers(
  takesStimulant: true,
  doseMinute: 480,
  wearOffMinute: 960,
  wantsUpToThree: false,
  appetite: Appetite.more,
  lowPeriodSince: day0,
  lowPeriodConfirmedOn: day(7),
  alcoholGoal: AlcoholGoal.notAtAll,
  clinicianHelping: true,
  quitDate: day(-30),
);

/// Through real JSON text, as storage does.
Map<String, Object?> roundTrip(Map<String, Object?> json) => jsonDecode(jsonEncode(json)) as Map<String, Object?>;

void main() {
  group('JSON', () {
    test('a full state round-trips', () {
      final state = ApproachState.empty
          .withChoice(
            Condition.adhd,
            ApproachChoice(
              startedOn: day0,
              offChanges: {'adhd.short-plans', 'adhd.gentle-ring'},
              onChanges: {'x.y'},
              answers: full,
              stillUsefulAskedOn: day(3),
            ),
          )
          .withChoice(Condition.alcohol, ApproachChoice(startedOn: day(1)));
      final back = ApproachState.fromJson(roundTrip(state.toJson()));
      expect(back, state);
      expect(back.choices[Condition.adhd]!.answers, full);
      expect(back.hashCode, state.hashCode);
    });

    test('empty answers and an empty state round-trip', () {
      expect(InsideAnswers.fromJson(roundTrip(InsideAnswers.none.toJson())), InsideAnswers.none);
      expect(InsideAnswers.none.toJson(), isEmpty);
      expect(ApproachState.fromJson(roundTrip(ApproachState.empty.toJson())), ApproachState.empty);
      expect(ApproachState.fromJson(const {}), ApproachState.empty);
    });

    test('dates are stored as calendar dates', () {
      final json = ApproachChoice(startedOn: day0, answers: full).toJson();
      expect(json['startedOn'], '2026-12-16');
      expect((json['answers'] as Map)['quitDate'], '2026-11-16');
    });

    test('an unknown condition is dropped; an unknown answer reads as unanswered', () {
      final json = {
        'choices': {
          'somethingNew': {'startedOn': '2026-12-16'},
          'depression': {
            'startedOn': '2026-12-16',
            'answers': {'appetite': 'sideways', 'alcoholGoal': 'later'},
          },
        },
      };
      final state = ApproachState.fromJson(json);
      expect(state.choices.keys, [Condition.depression]);
      expect(state.choices[Condition.depression]!.answers, InsideAnswers.none);
    });
  });

  group('consent', () {
    test('withoutAll() keeps nothing', () {
      final state = ApproachState.empty
          .withChoice(Condition.adhd, ApproachChoice(startedOn: day0, answers: full))
          .withChoice(Condition.depression, ApproachChoice(startedOn: day0));
      expect(state.withoutAll(), ApproachState.empty);
      expect(state.withoutAll().choices, isEmpty);
      expect(state.withoutAll().toJson(), {'choices': <String, Object?>{}});
    });

    test('without() turns off one approach and deletes its choices', () {
      final state = ApproachState.empty
          .withChoice(Condition.adhd, ApproachChoice(startedOn: day0))
          .withChoice(Condition.alcohol, ApproachChoice(startedOn: day0));
      expect(state.without(Condition.adhd).choices.keys, [Condition.alcohol]);
      expect(state.without(Condition.depression), state);
    });
  });

  group('low period (grade C periods)', () {
    final started = InsideAnswers(lowPeriodSince: day0);

    test('on from the day it starts; asks "still?" after 7 days; ends 7 days later without an answer', () {
      expect(started.lowPeriodActive(day(-1)), isFalse);
      expect(started.lowPeriodActive(day0), isTrue);
      expect(started.lowPeriodStillDue(day(6)), isFalse);
      expect(started.lowPeriodStillDue(day(7)), isTrue);
      expect(started.lowPeriodActive(day(13)), isTrue);
      expect(started.lowPeriodLapsed(day(13)), isFalse);
      expect(started.lowPeriodActive(day(14)), isFalse);
      expect(started.lowPeriodLapsed(day(14)), isTrue);
      expect(started.lowPeriodStillDue(day(14)), isFalse);
    });

    test('a "still" answer restarts the count', () {
      final confirmed = started.copyWith(lowPeriodConfirmedOn: day(8));
      expect(confirmed.lowPeriodActive(day(20)), isTrue);
      expect(confirmed.lowPeriodStillDue(day(14)), isFalse);
      expect(confirmed.lowPeriodStillDue(day(15)), isTrue);
      expect(confirmed.lowPeriodActive(day(22)), isFalse);
    });

    test('no low period: never active, never due, never lapsed', () {
      for (final n in [0, 7, 14, 100]) {
        expect(InsideAnswers.none.lowPeriodActive(day(n)), isFalse);
        expect(InsideAnswers.none.lowPeriodStillDue(day(n)), isFalse);
        expect(InsideAnswers.none.lowPeriodLapsed(day(n)), isFalse);
      }
      // A confirmation without a start is ignored.
      expect(InsideAnswers(lowPeriodConfirmedOn: day0).lowPeriodActive(day0), isFalse);
    });

    test('ending it clears it', () {
      expect(started.copyWith(lowPeriodSince: null).lowPeriodActive(day0), isFalse);
    });

    test('a local "today" counts by calendar date', () {
      expect(started.lowPeriodActive(DateTime(2026, 12, 29, 23, 30)), isTrue);
    });
  });

  group('quit window', () {
    test('3 months from the quit date, including before it', () {
      final quit = InsideAnswers(quitDate: day0);
      expect(quit.inQuitWindow(day(-10)), isTrue);
      expect(quit.inQuitWindow(day(quitWindowDays - 1)), isTrue);
      expect(quit.inQuitWindow(day(quitWindowDays)), isFalse);
      expect(quit.quitWindowLastDay, day(quitWindowDays - 1));
    });

    test('no date yet: the protective reading, inside', () {
      expect(InsideAnswers.none.inQuitWindow(day0), isTrue);
      expect(InsideAnswers.none.quitWindowLastDay, isNull);
    });
  });

  group('"Still useful?"', () {
    test('every 3 months from the start, then from the last time asked', () {
      final choice = ApproachChoice(startedOn: day0);
      expect(choice.stillUsefulDue(day(stillUsefulDays - 1)), isFalse);
      expect(choice.stillUsefulDue(day(stillUsefulDays)), isTrue);
      final asked = choice.copyWith(stillUsefulAskedOn: day(stillUsefulDays));
      expect(asked.stillUsefulDue(day(stillUsefulDays + 1)), isFalse);
      expect(asked.stillUsefulDue(day(2 * stillUsefulDays)), isTrue);
    });
  });

  group('copyWith', () {
    test('keeps what is not passed and clears what is passed as null', () {
      final changed = full.copyWith(appetite: Appetite.less, quitDate: null);
      expect(changed.appetite, Appetite.less);
      expect(changed.quitDate, isNull);
      expect(changed.doseMinute, 480);
      expect(full.copyWith(), full);
    });

    test('equality looks at every field', () {
      expect(full.copyWith(clinicianHelping: false), isNot(full));
      final a = ApproachChoice(startedOn: day0, offChanges: {'a', 'b'});
      expect(ApproachChoice(startedOn: day0, offChanges: {'b', 'a'}), a);
      expect(a.hashCode, ApproachChoice(startedOn: day0, offChanges: {'b', 'a'}).hashCode);
      expect(ApproachChoice(startedOn: day0, offChanges: {'a'}), isNot(a));
    });
  });
}

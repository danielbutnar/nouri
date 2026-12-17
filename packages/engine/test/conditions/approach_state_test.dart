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

/// Every wave-2 answer set (phase 6b).
final wave2 = InsideAnswers(
  numbersFeel: NumbersFeel.makeWorried,
  possibleCausesWhen: PossibleCausesWhen.whenIAsk,
  wantsFixedMealTimes: true,
  safeFoods: const ['rice', 'plain-pasta', 'banana'],
  sensoryAvoid: const {SensoryAvoid.textures, SensoryAvoid.foodsTouching},
  wantsWidening: false,
  sleepStartMinute: 23 * 60,
  sleepEndMinute: 7 * 60,
  painOrFatigue: PainOrFatigue.both,
  ownActivityLevel: 'Two short walks a day, rest after lunch',
  activityLevelByClinician: true,
  lowPeriodSince: day0,
  lowPeriodConfirmedOn: day(7),
  wantsUpToThree: true,
);

/// The stored keys of the wave-2 answers.
const wave2Keys = [
  'numbersFeel',
  'possibleCausesWhen',
  'wantsFixedMealTimes',
  'safeFoods',
  'sensoryAvoid',
  'wantsWidening',
  'sleepStartMinute',
  'sleepEndMinute',
  'painOrFatigue',
  'ownActivityLevel',
  'activityLevelByClinician',
];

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
  group('wave 2 answers (phase 6b)', () {
    test('every new field round-trips through JSON text, with the keys named in the spec', () {
      final json = wave2.toJson();
      expect(json.keys, containsAll(wave2Keys));
      expect(json['numbersFeel'], 'makeWorried');
      expect(json['possibleCausesWhen'], 'whenIAsk');
      expect(json['painOrFatigue'], 'both');
      expect(json['sensoryAvoid'], ['foodsTouching', 'textures']);
      expect(json['safeFoods'], ['rice', 'plain-pasta', 'banana']);
      final back = InsideAnswers.fromJson(roundTrip(json));
      expect(back, wave2);
      expect(back.hashCode, wave2.hashCode);
      final state = ApproachState({
        Condition.anxiety: ApproachChoice(startedOn: day0, answers: wave2),
        Condition.chronicPainOrMeCfs: ApproachChoice(startedOn: day0, answers: wave2),
      });
      expect(ApproachState.fromJson(roundTrip(state.toJson())), state);
    });

    test('each new field on its own round-trips, and unanswered stores nothing', () {
      final singles = <String, InsideAnswers>{
        'numbersFeel': const InsideAnswers(numbersFeel: NumbersFeel.helpInControl),
        'possibleCausesWhen': const InsideAnswers(possibleCausesWhen: PossibleCausesWhen.straightAway),
        'wantsFixedMealTimes': const InsideAnswers(wantsFixedMealTimes: false),
        'safeFoods': const InsideAnswers(safeFoods: ['rice']),
        'sensoryAvoid': const InsideAnswers(sensoryAvoid: {SensoryAvoid.strongSmells}),
        'wantsWidening': const InsideAnswers(wantsWidening: true),
        'painOrFatigue': const InsideAnswers(painOrFatigue: PainOrFatigue.chronicPain),
        'ownActivityLevel': const InsideAnswers(ownActivityLevel: 'gentle stretches'),
        'activityLevelByClinician': const InsideAnswers(activityLevelByClinician: false),
      };
      for (final MapEntry(key: key, value: answers) in singles.entries) {
        expect(answers.toJson().keys, [key]);
        expect(InsideAnswers.fromJson(roundTrip(answers.toJson())), answers, reason: key);
      }
      final sleep = const InsideAnswers(sleepStartMinute: 0, sleepEndMinute: 1439);
      expect(InsideAnswers.fromJson(roundTrip(sleep.toJson())), sleep);
    });

    test('an old wave-1 record still parses, with every wave-2 answer unanswered', () {
      final old = {
        'choices': {
          'adhd': {
            'startedOn': '2026-12-01',
            'offChanges': ['adhd.short-plans'],
            'onChanges': <String>[],
            'answers': {'takesStimulant': true, 'doseMinute': 480, 'wantsUpToThree': true},
          },
          'depression': {
            'startedOn': '2026-12-02',
            'answers': {'appetite': 'less', 'lowPeriodSince': '2026-12-10'},
          },
        },
      };
      final state = ApproachState.fromJson(roundTrip(old));
      final adhd = state.choices[Condition.adhd]!.answers;
      expect(adhd, const InsideAnswers(takesStimulant: true, doseMinute: 480, wantsUpToThree: true));
      expect(state.choices[Condition.depression]!.answers.lowPeriodSince, DateTime.utc(2026, 12, 10));
      for (final answers in [for (final c in state.choices.values) c.answers]) {
        expect(answers.toJson().keys.toSet().intersection(wave2Keys.toSet()), isEmpty);
      }
    });

    test('unknown names read as unanswered; an unknown sensory name is dropped', () {
      final answers = InsideAnswers.fromJson(const {
        'numbersFeel': 'loud',
        'possibleCausesWhen': 'never',
        'painOrFatigue': 'other',
        'sensoryAvoid': ['textures', 'colours'],
      });
      expect(answers.numbersFeel, isNull);
      expect(answers.possibleCausesWhen, isNull);
      expect(answers.painOrFatigue, isNull);
      expect(answers.sensoryAvoid, {SensoryAvoid.textures});
    });

    test('safe foods are capped at 40 distinct ids, in the person\'s order', () {
      final many = [for (var i = 0; i < 60; i++) 'food-$i'];
      final viaCopy = InsideAnswers.none.copyWith(safeFoods: many);
      expect(viaCopy.safeFoods, hasLength(maxSafeFoods));
      expect(maxSafeFoods, 40);
      expect(viaCopy.safeFoods!.first, 'food-0');
      expect(viaCopy.safeFoods!.last, 'food-39');
      final viaJson = InsideAnswers.fromJson({'safeFoods': many});
      expect(viaJson.safeFoods, viaCopy.safeFoods);
      final dupes = InsideAnswers.none.copyWith(safeFoods: ['rice', 'rice', ' ', 'bread', 'rice']);
      expect(dupes.safeFoods, ['rice', 'bread']);
      expect(InsideAnswers.none.copyWith(safeFoods: const <String>[]).safeFoods, isNull);
      expect(InsideAnswers.fromJson(const {'safeFoods': []}).toJson(), isEmpty);
      final round = InsideAnswers.fromJson(roundTrip(viaCopy.toJson()));
      expect(round.safeFoods, hasLength(maxSafeFoods));
    });

    test('the sleep window is both times or neither, each inside the day', () {
      final both = InsideAnswers.none.copyWith(sleepStartMinute: 23 * 60, sleepEndMinute: 7 * 60);
      expect(both.sleepWindow?.key, const QuietWindow(23 * 60, 7 * 60).key);
      expect(both.sleepWindow!.crossesMidnight, isTrue);
      final onlyStart = InsideAnswers.none.copyWith(sleepStartMinute: 23 * 60);
      expect(onlyStart.sleepStartMinute, isNull);
      expect(onlyStart.sleepEndMinute, isNull);
      expect(onlyStart.sleepWindow, isNull);
      expect(both.copyWith(sleepEndMinute: null).sleepStartMinute, isNull);
      expect(both.copyWith(sleepStartMinute: 1440).sleepEndMinute, isNull);
      expect(both.copyWith(sleepEndMinute: -1).sleepWindow, isNull);
      expect(InsideAnswers.fromJson(const {'sleepStartMinute': 1380}).toJson(), isEmpty);
      expect(InsideAnswers.fromJson(const {'sleepStartMinute': 1380, 'sleepEndMinute': 2000}).toJson(), isEmpty);
      // A constructed value with one time gives no window either.
      expect(const InsideAnswers(sleepStartMinute: 1380).sleepWindow, isNull);
    });

    test('the own activity level keeps at most 200 characters; blank is none', () {
      final long = 'a' * 300;
      expect(InsideAnswers.none.copyWith(ownActivityLevel: long).ownActivityLevel, hasLength(maxOwnActivityLevelChars));
      expect(maxOwnActivityLevelChars, 200);
      expect(InsideAnswers.fromJson({'ownActivityLevel': long}).ownActivityLevel, hasLength(200));
      expect(InsideAnswers.none.copyWith(ownActivityLevel: '   ').ownActivityLevel, isNull);
      expect(InsideAnswers.none.copyWith(ownActivityLevel: '  walk  ').ownActivityLevel, 'walk');
      // Review fix: the cut never splits a surrogate pair (an emoji at 200).
      final emoji = '${'a' * 199}\u{1F6B6}more';
      final cut = InsideAnswers.none.copyWith(ownActivityLevel: emoji).ownActivityLevel!;
      expect(cut, 'a' * 199);
      expect(utf8.decode(utf8.encode(jsonEncode(cut)), allowMalformed: false), isNot(contains('\uFFFD')));
    });

    test('the stored limits hold even for a value made with the plain constructor (review fix)', () {
      final raw = InsideAnswers(
        safeFoods: [for (var i = 0; i < 60; i++) 'food-$i', 'food-0', ' '],
        sleepStartMinute: 23 * 60,
        ownActivityLevel: 'a' * 300,
        sensoryAvoid: const {},
      );
      final stored = roundTrip(raw.toJson());
      expect(stored['safeFoods'], hasLength(maxSafeFoods));
      expect(stored.containsKey('sleepStartMinute'), isFalse);
      expect(stored.containsKey('sleepEndMinute'), isFalse);
      expect(stored['ownActivityLevel'], hasLength(maxOwnActivityLevelChars));
      expect(stored.containsKey('sensoryAvoid'), isFalse);
      expect(const InsideAnswers(sleepEndMinute: 2000, safeFoods: []).toJson(), isEmpty);
    });

    test('empty sensory answers store nothing', () {
      expect(InsideAnswers.none.copyWith(sensoryAvoid: <SensoryAvoid>{}).toJson(), isEmpty);
    });

    test('defaults: unanswered "which fits you" applies the ME/CFS rules; unanswered hold shows straight away', () {
      expect(InsideAnswers.none.meCfsRulesApply, isTrue);
      expect(InsideAnswers.none.chronicPainRulesApply, isFalse);
      expect(const InsideAnswers(painOrFatigue: PainOrFatigue.meCfs).meCfsRulesApply, isTrue);
      expect(const InsideAnswers(painOrFatigue: PainOrFatigue.both).meCfsRulesApply, isTrue);
      expect(const InsideAnswers(painOrFatigue: PainOrFatigue.both).chronicPainRulesApply, isFalse);
      expect(const InsideAnswers(painOrFatigue: PainOrFatigue.chronicPain).meCfsRulesApply, isFalse);
      expect(const InsideAnswers(painOrFatigue: PainOrFatigue.chronicPain).chronicPainRulesApply, isTrue);
      expect(InsideAnswers.none.holdsPossibleCauses, isFalse);
      expect(const InsideAnswers(possibleCausesWhen: PossibleCausesWhen.straightAway).holdsPossibleCauses, isFalse);
      expect(const InsideAnswers(possibleCausesWhen: PossibleCausesWhen.whenIAsk).holdsPossibleCauses, isTrue);
    });

    test('copyWith keeps and clears each new field; equality looks at each', () {
      expect(wave2.copyWith(), wave2);
      final changes = <InsideAnswers>[
        wave2.copyWith(numbersFeel: null),
        wave2.copyWith(possibleCausesWhen: PossibleCausesWhen.straightAway),
        wave2.copyWith(wantsFixedMealTimes: false),
        wave2.copyWith(safeFoods: ['rice']),
        wave2.copyWith(safeFoods: ['banana', 'rice', 'plain-pasta']),
        wave2.copyWith(sensoryAvoid: {SensoryAvoid.textures}),
        wave2.copyWith(wantsWidening: true),
        wave2.copyWith(sleepStartMinute: 22 * 60),
        wave2.copyWith(sleepEndMinute: 6 * 60),
        wave2.copyWith(painOrFatigue: PainOrFatigue.meCfs),
        wave2.copyWith(ownActivityLevel: 'other words'),
        wave2.copyWith(activityLevelByClinician: null),
      ];
      for (final (i, changed) in changes.indexed) {
        expect(changed, isNot(wave2), reason: '$i');
      }
      final cleared = wave2.copyWith(safeFoods: null, sensoryAvoid: null, ownActivityLevel: null);
      expect(cleared.safeFoods, isNull);
      expect(cleared.sensoryAvoid, isNull);
      expect(cleared.ownActivityLevel, isNull);
      expect(cleared.painOrFatigue, PainOrFatigue.both);
      expect(
        const InsideAnswers(sensoryAvoid: {SensoryAvoid.textures, SensoryAvoid.mixedFoods}),
        const InsideAnswers(sensoryAvoid: {SensoryAvoid.mixedFoods, SensoryAvoid.textures}),
      );
    });

    test('withdrawal, one-tap off and delete-all leave no wave-2 answer stored (storage scan)', () {
      final state = ApproachState({
        for (final c in [
          Condition.anxiety,
          Condition.bipolarDisorder,
          Condition.autism,
          Condition.insomnia,
          Condition.memoryProblems,
          Condition.chronicPainOrMeCfs,
        ])
          c: ApproachChoice(startedOn: day0, answers: wave2),
      });
      final everything = jsonEncode(state.toJson());
      for (final key in wave2Keys) {
        expect(everything, contains(key));
      }
      // Consent withdrawn or delete-all.
      final withdrawn = jsonEncode(state.withoutAll().toJson());
      // One-tap off (or the condition unticked), for every approach in turn.
      var off = state;
      for (final c in state.choices.keys) {
        off = off.without(c);
        final text = jsonEncode(off.toJson());
        expect(text, isNot(contains('"${c.name}"')), reason: c.name);
      }
      for (final text in [withdrawn, jsonEncode(off.toJson())]) {
        expect(text, '{"choices":{}}');
        for (final key in [...wave2Keys, 'lowPeriodSince', 'lowPeriodConfirmedOn', 'rice', 'Two short walks']) {
          expect(text, isNot(contains(key)));
        }
      }
    });
  });
}

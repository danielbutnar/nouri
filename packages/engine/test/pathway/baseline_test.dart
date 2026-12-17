import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Wednesday 16 December 2026.
final day0 = DateTime.utc(2026, 12, 16);

DateTime ago(int days) => addDays(day0, -days);

var _n = 0;

EatingEntry row({
  DateTime? date,
  int minute = 13 * 60,
  MealSlot slot = MealSlot.lunch,
  EntryKind kind = EntryKind.food,
  String? foodId,
  String? dishId,
  String? label,
  EntrySource source = EntrySource.quick,
  FoodOrigin? origin,
  DrinkKind? drink,
  Set<EatingCue> cues = const {},
  Set<EatingTag> tags = const {},
  String? id,
}) => EatingEntry(
  id: id ?? 'r${_n++}',
  date: date ?? day0,
  minute: minute,
  slot: slot,
  kind: kind,
  foodId: foodId,
  dishId: dishId,
  label: label,
  source: source,
  origin: origin,
  drink: drink,
  cues: cues,
  tags: tags,
);

/// A plain lunch on each of the [days] most recent days (today first back):
/// logging coverage with nothing else in it.
List<EatingEntry> covered(int days) => [for (var i = 0; i < days; i++) row(date: ago(i), label: 'meal $i')];

/// A sweet snack at 16:00 on each of the [days] most recent days.
List<EatingEntry> sweetsOn(int days) => [
  for (var i = 0; i < days; i++) row(date: ago(i), minute: 16 * 60, slot: MealSlot.snack, tags: {EatingTag.sweet}),
];

Baseline of(Iterable<EatingEntry> rows, {BaselineAnswers? answers, String? Function(String)? groupOf}) =>
    Baseline.of(answers: answers, log: EatingLog(rows), today: day0, groupOf: groupOf);

BaselineAnswers answer(BaselineItem item, Days days) => BaselineAnswers(answeredOn: day0, days: {item: days});

void main() {
  group('constants (the documented thresholds)', () {
    test('match the phase doc and the evidence notes', () {
      expect(baselineLookbackDays, 14);
      expect(observedCoverageDays, 10);
      expect(learnTimeMinLogs, 4);
      expect(timeOfferMinMinutes, 30);
      expect(usualMinDays, 3);
      expect(usualsPerSlot, 4);
      expect(cueMapAfterDays, 14);
      expect(cueMomentMinRows, 3);
      expect(lateFromMinute, 21 * 60 + 30);
    });
  });

  group('which items are asked (alcohol gate)', () {
    final allButAlcohol = BaselineItem.values.where((i) => i != BaselineItem.alcohol).toList();

    test('an adult with no alcohol condition is asked every item', () {
      expect(baselineItemsAsked(ageKnownAdult: true, alcoholConditionReported: false), BaselineItem.values);
      expect(askAlcohol(true, false), isTrue);
    });

    test('under 18 or unknown age: no alcohol tile', () {
      expect(baselineItemsAsked(ageKnownAdult: false, alcoholConditionReported: false), allButAlcohol);
      expect(askAlcohol(false, false), isFalse);
    });

    test('"Drinking less, or in recovery": no alcohol tile', () {
      expect(baselineItemsAsked(ageKnownAdult: true, alcoholConditionReported: true), allButAlcohol);
      expect(askAlcohol(true, true), isFalse);
    });

    test('both protective inputs: still no alcohol tile (tighten only)', () {
      expect(baselineItemsAsked(ageKnownAdult: false, alcoholConditionReported: true), allButAlcohol);
      expect(askAlcohol(false, true), isFalse);
    });

    test('under the eating-disorder gate or under 18 (noRestriction): no habit-goal tiles (caffeine too)', () {
      const goalTiles = {
        BaselineItem.sugaryDrinks,
        BaselineItem.sweets,
        BaselineItem.takeaway,
        BaselineItem.lateSnacks,
        BaselineItem.caffeine,
        BaselineItem.alcohol,
      };
      expect(restrictionTiles, goalTiles);
      for (final adult in [true, false]) {
        for (final condition in [true, false]) {
          final asked = baselineItemsAsked(
            ageKnownAdult: adult,
            alcoholConditionReported: condition,
            noRestriction: true,
          );
          expect(asked.toSet().intersection(goalTiles), isEmpty);
          expect(asked, containsAll([BaselineItem.breakfast, BaselineItem.fruit, BaselineItem.vegetables]));
          expect(asked, contains(BaselineItem.homeCookedMains));
        }
      }
    });

    test('tighten only: any extra protective input never adds a tile', () {
      Set<BaselineItem> asked(bool adult, bool condition, bool gate) =>
          baselineItemsAsked(ageKnownAdult: adult, alcoholConditionReported: condition, noRestriction: gate).toSet();
      for (final adult in [true, false]) {
        for (final condition in [true, false]) {
          for (final gate in [true, false]) {
            final base = asked(adult, condition, gate);
            expect(asked(false, condition, gate).difference(base), isEmpty);
            expect(asked(adult, true, gate).difference(base), isEmpty);
            expect(asked(adult, condition, true).difference(base), isEmpty);
          }
        }
      }
    });

    test('the eight 03 S8 tiles plus caffeine are always asked', () {
      for (final adult in [true, false]) {
        for (final condition in [true, false]) {
          final asked = baselineItemsAsked(ageKnownAdult: adult, alcoholConditionReported: condition);
          expect(asked, containsAll(allButAlcohol));
        }
      }
    });
  });

  group('Days', () {
    test('the picture-tile bands are 0, 1-2, 3-4, 5-6 and 7', () {
      expect(Days.bands, const [Days(0, 0), Days(1, 2), Days(3, 4), Days(5, 6), Days(7, 7)]);
    });

    test('typical is the middle of the band, rounded down', () {
      expect([for (final b in Days.bands) b.typical], [0, 1, 3, 5, 7]);
      expect(const Days.exactly(4).typical, 4);
      expect(const Days(2, 7).typical, 4);
    });

    test('exactly is a one-number band', () {
      expect(const Days.exactly(3), const Days(3, 3));
      expect(const Days.exactly(3).toString(), '3');
      expect(const Days(1, 2).toString(), '1–2');
    });

    test('refuses a band outside 0 to 7 or upside down', () {
      Days make(int low, int high) => Days(low, high);
      expect(make(0, 7), const Days(0, 7));
      expect(() => make(-1, 0), throwsA(isA<AssertionError>()));
      expect(() => make(0, 8), throwsA(isA<AssertionError>()));
      expect(() => make(3, 2), throwsA(isA<AssertionError>()));
    });

    test('equality and hash', () {
      Days make(int low, int high) => Days(low, high);
      expect(const Days(1, 2), make(1, 2));
      expect(const Days(1, 2).hashCode, make(1, 2).hashCode);
      expect(const Days(1, 2), isNot(const Days(1, 3)));
    });
  });

  group('dayPartOf', () {
    test('boundaries at and either side: 05:00, 11:00, 14:00, 17:30, 21:30', () {
      final expected = <int, DayPart>{
        0: DayPart.late,
        4 * 60 + 59: DayPart.late,
        5 * 60: DayPart.morning,
        5 * 60 + 1: DayPart.morning,
        10 * 60 + 59: DayPart.morning,
        11 * 60: DayPart.midday,
        11 * 60 + 1: DayPart.midday,
        13 * 60 + 59: DayPart.midday,
        14 * 60: DayPart.afternoon,
        14 * 60 + 1: DayPart.afternoon,
        17 * 60 + 29: DayPart.afternoon,
        17 * 60 + 30: DayPart.evening,
        17 * 60 + 31: DayPart.evening,
        21 * 60 + 29: DayPart.evening,
        21 * 60 + 30: DayPart.late,
        21 * 60 + 31: DayPart.late,
        23 * 60 + 59: DayPart.late,
      };
      for (final e in expected.entries) {
        expect(dayPartOf(e.key), e.value, reason: hhmmOf(e.key));
      }
    });
  });

  group('BaselineAnswers', () {
    final full = BaselineAnswers(
      answeredOn: ago(2),
      days: {
        BaselineItem.sweets: const Days(3, 4),
        BaselineItem.homeCookedMains: const Days.exactly(5),
        BaselineItem.alcohol: const Days(1, 2),
      },
      when: {
        BaselineItem.sweets: {DayPart.afternoon, DayPart.late},
        BaselineItem.alcohol: {DayPart.evening},
      },
      where: {
        BaselineItem.sweets: {EatingCue.atWork},
        BaselineItem.alcohol: {EatingCue.out},
      },
      mainMeal: MainMealAnswer.dinner,
    );

    String text(BaselineAnswers a) => jsonEncode(a.toJson());

    test('round trips, through text', () {
      final back = BaselineAnswers.fromJson((jsonDecode(text(full)) as Map).cast<String, Object?>());
      expect(back.answeredOn, ago(2));
      expect(back.days, full.days);
      expect(back.when, full.when);
      expect(back.where, full.where);
      expect(back.mainMeal, MainMealAnswer.dinner);
      expect(text(back), text(full));
    });

    test('an empty (all skipped) step round trips', () {
      final empty = BaselineAnswers(answeredOn: day0);
      final back = BaselineAnswers.fromJson(empty.toJson());
      expect(back.days, isEmpty);
      expect(back.when, isEmpty);
      expect(back.where, isEmpty);
      expect(back.mainMeal, isNull);
      expect(empty.toJson().containsKey('mainMeal'), isFalse);
    });

    test('stores days a week only, never amounts', () {
      final json = full.toJson();
      expect(json.keys.toSet(), {'answeredOn', 'days', 'when', 'where', 'mainMeal'});
      for (final pair in (json['days']! as Map).values) {
        expect(pair, hasLength(2));
        for (final n in pair as List) {
          expect(n, inInclusiveRange(0, 7));
        }
      }
    });

    test('unknown names (a newer version\'s) are dropped', () {
      final json = full.toJson()
        ..['days'] = {
          'sweets': [3, 4],
          'kale': [1, 2],
        }
        ..['when'] = {
          'sweets': ['afternoon', 'brunchtime'],
          'kale': ['morning'],
        }
        ..['where'] = {
          'sweets': ['atWork', 'onTheMoon'],
        }
        ..['mainMeal'] = 'elevenses';
      final back = BaselineAnswers.fromJson(json);
      expect(back.days, {BaselineItem.sweets: const Days(3, 4)});
      expect(back.when, {
        BaselineItem.sweets: {DayPart.afternoon},
      });
      expect(back.where, {
        BaselineItem.sweets: {EatingCue.atWork},
      });
      expect(back.mainMeal, isNull);
    });

    test('a "where" chip names only a place', () {
      final json = full.toJson()
        ..['where'] = {
          'sweets': ['atWork', 'stressed', 'alone'],
        };
      final back = BaselineAnswers.fromJson(json);
      expect(back.where[BaselineItem.sweets], {EatingCue.atWork});
      expect(back.where[BaselineItem.sweets]!.difference(BaselineAnswers.places), isEmpty);
    });

    group('malformed answers throw a FormatException', () {
      Map<String, Object?> good() => full.toJson();
      final cases = <String, Map<String, Object?> Function()>{
        'missing answeredOn': () => good()..remove('answeredOn'),
        'bad answeredOn': () => good()..['answeredOn'] = '2026-13-01',
        'days not a map': () => good()..['days'] = [1, 2],
        'days pair upside down': () => good()
          ..['days'] = {
            'sweets': [4, 3],
          },
        'days above 7': () => good()
          ..['days'] = {
            'sweets': [5, 8],
          },
        'days below 0': () => good()
          ..['days'] = {
            'sweets': [-1, 2],
          },
        'days one number': () => good()
          ..['days'] = {
            'sweets': [3],
          },
        'days three numbers': () => good()
          ..['days'] = {
            'sweets': [1, 2, 3],
          },
        'days not numbers': () => good()
          ..['days'] = {
            'sweets': ['a', 'b'],
          },
        'days not a list': () => good()..['days'] = {'sweets': 3},
        'when not a list': () => good()..['when'] = {'sweets': 'late'},
      };
      for (final c in cases.entries) {
        test(c.key, () {
          expect(() => BaselineAnswers.fromJson(c.value()), throwsFormatException);
        });
      }

      test('the edges 0 and 7 are fine', () {
        final json = good()
          ..['days'] = {
            'sweets': [0, 0],
            'fruit': [7, 7],
            'caffeine': [0, 7],
          };
        expect(BaselineAnswers.fromJson(json).days[BaselineItem.caffeine], const Days(0, 7));
      });
    });

    test('only() drops items no longer asked, everywhere (gate change)', () {
      final minor = full.only(baselineItemsAsked(ageKnownAdult: false, alcoholConditionReported: false));
      expect(minor.days.keys, isNot(contains(BaselineItem.alcohol)));
      expect(minor.when.keys, isNot(contains(BaselineItem.alcohol)));
      expect(minor.where.keys, isNot(contains(BaselineItem.alcohol)));
      expect(minor.days[BaselineItem.sweets], const Days(3, 4));
      expect(minor.mainMeal, MainMealAnswer.dinner);
      expect(minor.answeredOn, ago(2));
    });

    test('copyWith changes only what it is given', () {
      final edited = full.copyWith(answeredOn: day0, days: {BaselineItem.fruit: const Days(7, 7)});
      expect(edited.answeredOn, day0);
      expect(edited.days, {BaselineItem.fruit: const Days(7, 7)});
      expect(edited.when, full.when);
      expect(edited.mainMeal, MainMealAnswer.dinner);
    });

    test('where chips may name home, work or out', () {
      expect(BaselineAnswers.places, {EatingCue.atHome, EatingCue.atWork, EatingCue.out});
    });
  });

  group('Baseline.of: coverage and the log as a floor', () {
    test('no answers, no log: nothing known', () {
      final b = of(const []);
      expect(b.items, isEmpty);
      expect(b.loggedDays, 0);
      expect(b.observedEnough, isFalse);
      expect(b.slotMinutes, isEmpty);
      expect(b.usuals, isEmpty);
      expect(b.cueMoment, isNull);
      expect(b.outPerWeek, isNull);
      expect(b.takeawayWeekday, isNull);
      expect(b.mainMeal, isNull);
    });

    test('Baseline.unknown knows nothing', () {
      expect(Baseline.unknown.items, isEmpty);
      expect(Baseline.unknown.loggedDays, 0);
      expect(Baseline.unknown.observedEnough, isFalse);
      expect(Baseline.unknown.typicalDays(BaselineItem.sweets), isNull);
    });

    test('loggedDays counts days with an occasion in the last 14 days only', () {
      expect(of([row(date: ago(13))]).loggedDays, 1);
      expect(of([row(date: ago(14))]).loggedDays, 0);
      expect(of([row(date: day0), row(date: day0, minute: 600)]).loggedDays, 1);
    });

    test('water and cravings do not count as logged days', () {
      final b = of([
        row(date: ago(1), kind: EntryKind.drink, drink: DrinkKind.water),
        row(date: ago(2), kind: EntryKind.craving),
      ]);
      expect(b.loggedDays, 0);
    });

    test('coverage threshold 10 of 14: 9 is not enough, 10 and 11 are', () {
      expect(of(covered(9)).observedEnough, isFalse);
      expect(of(covered(10)).observedEnough, isTrue);
      expect(of(covered(11)).observedEnough, isTrue);
    });

    test('no answer, 9 logged days: the log is only a floor (partialLog)', () {
      final e = of(sweetsOn(9)).items[BaselineItem.sweets]!;
      expect(e.source, EstimateSource.partialLog);
      expect(e.lowerBound, isTrue);
      expect(e.days.high, 7, reason: 'a floor leaves the top open');
    });

    test('no answer, 10 logged days: the log stands on its own (observed)', () {
      final e = of(sweetsOn(10)).items[BaselineItem.sweets]!;
      expect(e.source, EstimateSource.observed);
      expect(e.lowerBound, isFalse);
      expect(e.days, const Days.exactly(5), reason: '10 of 14 days is 5 a week');
    });

    test('no answer, 11 logged days: observed', () {
      expect(of(sweetsOn(11)).items[BaselineItem.sweets]!.source, EstimateSource.observed);
    });

    test('no answer, enough coverage, never seen: observed as 0', () {
      final e = of(covered(10)).items[BaselineItem.sweets]!;
      expect(e, const Estimate(Days.exactly(0), EstimateSource.observed));
    });

    test('no answer, too little coverage, never seen: unknown, not 0', () {
      expect(of(covered(9)).items.containsKey(BaselineItem.sweets), isFalse);
    });

    test('every day of 14 is 7 a week', () {
      expect(of(sweetsOn(14)).items[BaselineItem.sweets]!.days, const Days.exactly(7));
    });

    test('a short log scales per week over the days it covers (log began 7 days ago)', () {
      // Sweets on each of the 7 days since logging began: 7 a week, not 3.5.
      final e = of(sweetsOn(7)).items[BaselineItem.sweets]!;
      expect(e.source, EstimateSource.partialLog);
      expect(e.days.low, 7);
    });

    group('with an answer', () {
      // One plain row 13 days ago: the log covers the full 14-day window.
      final since13 = [row(date: ago(13), label: 'first')];

      test('a short log raises over the days it covers (log began 6 days ago)', () {
        // Sweets on each of 6 days since logging began: 7 a week, above 3-4.
        final e = of(sweetsOn(6), answers: answer(BaselineItem.sweets, const Days(3, 4))).items[BaselineItem.sweets]!;
        expect(e, const Estimate(Days(7, 7), EstimateSource.askedRaisedByLog));
      });

      test('the answer stands when the log shows the same (perWeek == low)', () {
        // 6 days of 14 is 3 a week, the low of 3-4 (the log covers 14 days).
        final e = of([
          ...since13,
          ...sweetsOn(6),
        ], answers: answer(BaselineItem.sweets, const Days(3, 4))).items[BaselineItem.sweets]!;
        expect(e, const Estimate(Days(3, 4), EstimateSource.asked));
      });

      test('the log raises the low end when it shows one more (perWeek == low + 1)', () {
        // 8 days of 14 is 4 a week.
        final e = of([
          ...since13,
          ...sweetsOn(8),
        ], answers: answer(BaselineItem.sweets, const Days(3, 4))).items[BaselineItem.sweets]!;
        expect(e, const Estimate(Days(4, 4), EstimateSource.askedRaisedByLog));
      });

      test('the log raises past the high end', () {
        final e = of(sweetsOn(12), answers: answer(BaselineItem.sweets, const Days(1, 2))).items[BaselineItem.sweets]!;
        expect(e, const Estimate(Days(6, 6), EstimateSource.askedRaisedByLog));
      });

      test('the log raises even before coverage is enough (a floor is a floor)', () {
        // 7 logged days (below 10), over a log that covers 14 days.
        final e = of([
          ...since13,
          ...sweetsOn(6),
        ], answers: answer(BaselineItem.sweets, const Days(0, 0))).items[BaselineItem.sweets]!;
        expect(e.source, EstimateSource.askedRaisedByLog);
        expect(e.days, const Days(3, 3));
      });

      test('the log never lowers the answer, even with full coverage', () {
        final rows = [...covered(14), ...sweetsOn(1)];
        final e = of(rows, answers: answer(BaselineItem.sweets, const Days(5, 6))).items[BaselineItem.sweets]!;
        expect(e.days, const Days(5, 6));
        expect(e.source, EstimateSource.asked);
      });

      test('logShowsFewer: only with enough coverage (9 days no, 10 yes)', () {
        final asked = answer(BaselineItem.sweets, const Days(5, 6));
        final nine = of([...covered(9), ...sweetsOn(1)], answers: asked).items[BaselineItem.sweets]!;
        final ten = of([...covered(10), ...sweetsOn(1)], answers: asked).items[BaselineItem.sweets]!;
        expect(nine.logShowsFewer, isFalse);
        expect(nine.days, const Days(5, 6));
        expect(ten.logShowsFewer, isTrue);
        expect(ten.days, const Days(5, 6), reason: 'asked which is closer, never overruled');
        expect(ten.source, EstimateSource.asked);
      });

      test('logShowsFewer: only when the log is below the low end', () {
        final asked = answer(BaselineItem.sweets, const Days(3, 4));
        // 6 sweet days of 14: 3 a week, equal to the low end.
        final same = of([...covered(14), ...sweetsOn(6)], answers: asked).items[BaselineItem.sweets]!;
        // 4 sweet days of 14: 2 a week, one below.
        final fewer = of([...covered(14), ...sweetsOn(4)], answers: asked).items[BaselineItem.sweets]!;
        expect(same.logShowsFewer, isFalse);
        expect(fewer.logShowsFewer, isTrue);
      });

      test('an answer for one item does not invent answers for others', () {
        final b = of(const [], answers: answer(BaselineItem.caffeine, const Days(7, 7)));
        expect(b.items.keys, [BaselineItem.caffeine]);
        expect(b.typicalDays(BaselineItem.caffeine), 7);
        expect(b.typicalDays(BaselineItem.sweets), isNull);
      });

      test('mainMeal comes from the answers', () {
        final answers = BaselineAnswers(answeredOn: day0, mainMeal: MainMealAnswer.both);
        expect(of(const [], answers: answers).mainMeal, MainMealAnswer.both);
      });
    });

    group('fruit and vegetables need a food group', () {
      String? groupOf(String id) => const {'apple': 'fruit', 'carrot': 'vegetables'}[id];
      final rows = [
        ...covered(14),
        for (var i = 0; i < 8; i++) row(date: ago(i), minute: 10 * 60, slot: MealSlot.snack, foodId: 'apple'),
      ];

      test('without groupOf, nothing is observed for them', () {
        final b = of(rows);
        expect(b.items.containsKey(BaselineItem.fruit), isFalse);
        expect(b.items.containsKey(BaselineItem.vegetables), isFalse);
      });

      test('without groupOf, an answer stands and is never flagged', () {
        final b = of(rows, answers: answer(BaselineItem.fruit, const Days(7, 7)));
        expect(b.items[BaselineItem.fruit], const Estimate(Days(7, 7), EstimateSource.asked));
      });

      test('with groupOf, the log counts them', () {
        final b = of(rows, groupOf: groupOf);
        expect(b.items[BaselineItem.fruit], const Estimate(Days.exactly(4), EstimateSource.observed));
        expect(b.items[BaselineItem.vegetables], const Estimate(Days.exactly(0), EstimateSource.observed));
      });
    });

    group('what a row shows', () {
      Estimate? seen(BaselineItem item, List<EatingEntry> extra) => of([...covered(14), ...extra]).items[item];

      test('sugary drinks from the drink kind or the tag', () {
        final rows = [
          row(date: ago(1), kind: EntryKind.drink, drink: DrinkKind.sweetDrink),
          row(date: ago(2), tags: {EatingTag.sweetDrink}),
        ];
        expect(seen(BaselineItem.sugaryDrinks, rows)!.days, const Days.exactly(1));
      });

      test('caffeine from coffee and energy drinks; not tea or water', () {
        final rows = [
          row(date: ago(1), kind: EntryKind.drink, drink: DrinkKind.coffee),
          row(date: ago(2), kind: EntryKind.drink, drink: DrinkKind.energyDrink),
          row(date: ago(3), kind: EntryKind.drink, drink: DrinkKind.coffee),
          row(date: ago(4), kind: EntryKind.drink, drink: DrinkKind.coffee),
          row(date: ago(5), kind: EntryKind.drink, drink: DrinkKind.tea),
          row(date: ago(6), kind: EntryKind.drink, drink: DrinkKind.water),
        ];
        expect(seen(BaselineItem.caffeine, rows)!.days, const Days.exactly(2));
      });

      test('alcohol from the drink kind', () {
        final rows = [for (var i = 0; i < 4; i++) row(date: ago(i), kind: EntryKind.drink, drink: DrinkKind.alcohol)];
        expect(seen(BaselineItem.alcohol, rows)!.days, const Days.exactly(2));
      });

      test('takeaway from the tag', () {
        final rows = [
          for (var i = 0; i < 6; i++) row(date: ago(i), tags: {EatingTag.takeaway}),
        ];
        expect(seen(BaselineItem.takeaway, rows)!.days, const Days.exactly(3));
      });

      test('breakfast: a food row in the breakfast slot (not a coffee alone)', () {
        final rows = [
          for (var i = 0; i < 4; i++) row(date: ago(i), minute: 8 * 60, slot: MealSlot.breakfast),
          for (var i = 4; i < 8; i++)
            row(date: ago(i), minute: 8 * 60, slot: MealSlot.breakfast, kind: EntryKind.drink, drink: DrinkKind.coffee),
        ];
        expect(seen(BaselineItem.breakfast, rows)!.days, const Days.exactly(2));
      });

      test('a craving is data, never intake: it shows no item', () {
        final rows = [
          for (var i = 0; i < 14; i++)
            row(date: ago(i), minute: 22 * 60, slot: MealSlot.snack, kind: EntryKind.craving, tags: {EatingTag.sweet}),
        ];
        expect(seen(BaselineItem.sweets, rows)!.days, const Days.exactly(0));
        expect(seen(BaselineItem.lateSnacks, rows)!.days, const Days.exactly(0));
      });

      test('late eating: any food row from 21:30, or before 05:00, whatever the slot; not at 21:29', () {
        final rows = [
          row(date: ago(1), minute: 21 * 60 + 30, slot: MealSlot.snack),
          row(date: ago(2), minute: 23 * 60, slot: MealSlot.snack),
          row(date: ago(3), minute: 2 * 60, slot: MealSlot.snack),
          row(date: ago(4), minute: 4 * 60 + 59, slot: MealSlot.snack),
          row(date: ago(5), minute: 21 * 60 + 29, slot: MealSlot.snack),
          row(date: ago(6), minute: 5 * 60, slot: MealSlot.snack),
          // A late dinner is late eating too (DayPart.late, any slot).
          row(date: ago(7), minute: 22 * 60, slot: MealSlot.dinner),
          // A late drink or craving is not.
          row(date: ago(8), minute: 22 * 60, slot: MealSlot.snack, kind: EntryKind.drink, drink: DrinkKind.tea),
          row(date: ago(9), minute: 22 * 60, slot: MealSlot.snack, kind: EntryKind.craving),
        ];
        expect(seen(BaselineItem.lateSnacks, rows)!.days, const Days.exactly(3), reason: '5 days of 14');
      });

      test('home-cooked mains: told home, or "done cooking" with no place told; never out', () {
        final rows = [
          for (var i = 0; i < 14; i++)
            row(
              date: ago(i),
              minute: 19 * 60,
              slot: MealSlot.dinner,
              origin: i < 4 ? FoodOrigin.home : (i < 8 ? FoodOrigin.out : null),
              source: i >= 8 && i < 10 ? EntrySource.cooking : EntrySource.quick,
            ),
          // "Done cooking" but eaten out is not home-cooked.
          row(
            date: ago(11),
            minute: 19 * 60 + 1,
            slot: MealSlot.dinner,
            origin: FoodOrigin.out,
            source: EntrySource.cooking,
          ),
          // A breakfast at home is not a main meal.
          row(date: ago(12), minute: 8 * 60, slot: MealSlot.breakfast, origin: FoodOrigin.home),
        ];
        expect(seen(BaselineItem.homeCookedMains, rows)!.days, const Days.exactly(3), reason: '6 days of 14');
      });

      test('the same item twice on one day counts one day', () {
        final rows = [
          for (var m = 0; m < 6; m++) row(date: ago(1), minute: 600 + m, tags: {EatingTag.sweet}),
        ];
        expect(seen(BaselineItem.sweets, rows)!.days, const Days.exactly(1));
      });

      test('rows older than 14 days are not counted', () {
        final rows = [
          for (var i = 14; i < 28; i++) row(date: ago(i), tags: {EatingTag.sweet}),
        ];
        expect(seen(BaselineItem.sweets, rows)!.days, const Days.exactly(0));
      });
    });
  });

  group('learned meal times (4 or more logs, offered never applied)', () {
    List<EatingEntry> breakfastsAt(List<int> minutes) => [
      for (var i = 0; i < minutes.length; i++) row(date: ago(i), minute: minutes[i], slot: MealSlot.breakfast),
    ];

    test('3 logs: nothing learned', () {
      expect(of(breakfastsAt([420, 420, 420])).slotMinutes, isEmpty);
    });

    test('4 logs: the median, the mean of the middle two', () {
      expect(of(breakfastsAt([400, 420, 430, 600])).slotMinutes, {MealSlot.breakfast: 425});
    });

    test('5 logs: the median', () {
      expect(of(breakfastsAt([420, 600, 430, 410, 300])).slotMinutes, {MealSlot.breakfast: 420});
    });

    test('rounded to the nearest 5 minutes', () {
      expect(of(breakfastsAt([421, 422, 422, 423, 424])).slotMinutes[MealSlot.breakfast], 420);
      expect(of(breakfastsAt([423, 423, 423, 423, 423])).slotMinutes[MealSlot.breakfast], 425);
    });

    test('drinks and cravings are not meals', () {
      final rows = [
        ...breakfastsAt([420, 420, 420]),
        row(date: ago(5), minute: 420, slot: MealSlot.breakfast, kind: EntryKind.drink, drink: DrinkKind.coffee),
        row(date: ago(6), minute: 420, slot: MealSlot.breakfast, kind: EntryKind.craving),
      ];
      expect(of(rows).slotMinutes, isEmpty);
    });

    test('only logs in the last 14 days count', () {
      final rows = [
        ...breakfastsAt([420, 420, 420]),
        row(date: ago(14), minute: 420, slot: MealSlot.breakfast),
      ];
      expect(of(rows).slotMinutes, isEmpty);
      final inside = [
        ...breakfastsAt([420, 420, 420]),
        row(date: ago(13), minute: 420, slot: MealSlot.breakfast),
      ];
      expect(of(inside).slotMinutes, {MealSlot.breakfast: 420});
    });

    test('each main slot is learned on its own; snacks never', () {
      final rows = [
        for (var i = 0; i < 4; i++) row(date: ago(i), minute: 12 * 60 + 30, slot: MealSlot.lunch),
        for (var i = 0; i < 4; i++) row(date: ago(i), minute: 20 * 60, slot: MealSlot.dinner),
        for (var i = 0; i < 4; i++) row(date: ago(i), minute: 16 * 60, slot: MealSlot.snack),
        for (var i = 0; i < 3; i++) row(date: ago(i), minute: 7 * 60, slot: MealSlot.breakfast),
      ];
      expect(of(rows).slotMinutes, {MealSlot.lunch: 750, MealSlot.dinner: 1200});
    });

    group('timeOffers', () {
      Baseline learned(int minute) =>
          Baseline(items: const {}, loggedDays: 0, slotMinutes: {MealSlot.breakfast: minute});
      const current = {MealSlot.breakfast: '08:00', MealSlot.lunch: '13:00', MealSlot.dinner: '19:00'};

      test('29 minutes away: no offer; 30 and 31: offered', () {
        expect(learned(480 + 29).timeOffers(current), isEmpty);
        expect(learned(480 + 30).timeOffers(current), {MealSlot.breakfast: '08:30'});
        expect(learned(480 + 31).timeOffers(current), {MealSlot.breakfast: '08:31'});
      });

      test('earlier works the same way', () {
        expect(learned(480 - 29).timeOffers(current), isEmpty);
        expect(learned(480 - 30).timeOffers(current), {MealSlot.breakfast: '07:30'});
      });

      test('a slot missing from the current times is compared with its default', () {
        expect(learned(480 + 30).timeOffers(const {}), {MealSlot.breakfast: '08:30'});
        expect(learned(480).timeOffers(const {}), isEmpty);
      });

      test('the person\'s accepted time is the one compared', () {
        expect(learned(600).timeOffers(const {MealSlot.breakfast: '10:00'}), isEmpty);
      });

      test('the baseline itself never changes the times: offers are separate', () {
        final b = of([for (var i = 0; i < 6; i++) row(date: ago(i), minute: 6 * 60, slot: MealSlot.breakfast)]);
        expect(b.slotMinutes, {MealSlot.breakfast: 360});
        expect(b.timeOffers(current), {MealSlot.breakfast: '06:00'});
        expect(current[MealSlot.breakfast], '08:00');
      });
    });
  });

  group('usuals (3 of the last 14 days)', () {
    List<EatingEntry> soupOn(List<int> daysAgo, {String? dishId = 'ciorba', String? label = 'Ciorbă'}) => [
      for (final d in daysAgo) row(date: ago(d), dishId: dishId, label: label),
    ];

    test('2 days: not a usual; 3 days: a usual; 4 days: a usual', () {
      expect(of(soupOn([0, 1])).usuals, isEmpty);
      expect(of(soupOn([0, 1, 2])).usuals[MealSlot.lunch]!.single.days, 3);
      expect(of(soupOn([0, 1, 2, 3])).usuals[MealSlot.lunch]!.single.days, 4);
    });

    test('3 times on one day is one day', () {
      final rows = [for (var m = 0; m < 3; m++) row(date: ago(1), minute: 700 + m, dishId: 'ciorba')];
      expect(of(rows).usuals, isEmpty);
    });

    test('the 14-day window: day 13 counts, day 14 does not', () {
      expect(of(soupOn([0, 1, 13])).usuals, isNotEmpty);
      expect(of(soupOn([0, 1, 14])).usuals, isEmpty);
    });

    test('per slot: the same dish in two slots is counted in each', () {
      final rows = [
        ...soupOn([0, 1]),
        row(date: ago(2), minute: 19 * 60, slot: MealSlot.dinner, dishId: 'ciorba'),
      ];
      expect(of(rows).usuals, isEmpty);
    });

    test('identified by dish id, else food id, else the label (case and spaces ignored)', () {
      final byLabel = [
        row(date: ago(0), label: 'Ciorbă '),
        row(date: ago(1), label: 'ciorbă'),
        row(date: ago(2), label: ' CIORBĂ'),
      ];
      final u = of(byLabel).usuals[MealSlot.lunch]!.single;
      expect(u.key, 'ciorbă');
      expect(u.days, 3);

      final byFood = [for (var i = 0; i < 3; i++) row(date: ago(i), foodId: 'yogurt', label: 'label $i')];
      expect(of(byFood).usuals[MealSlot.lunch]!.single.key, 'yogurt');

      final byDish = [for (var i = 0; i < 3; i++) row(date: ago(i), dishId: 'd1', foodId: 'f$i')];
      expect(of(byDish).usuals[MealSlot.lunch]!.single.key, 'd1');
    });

    test('a row with nothing to name it is not a usual', () {
      final rows = [for (var i = 0; i < 5; i++) row(date: ago(i), label: '  ')];
      expect(of(rows).usuals, isEmpty);
      expect(of([for (var i = 0; i < 5; i++) row(date: ago(i))]).usuals, isEmpty);
    });

    test('drinks and cravings are not usual meals', () {
      final rows = [
        for (var i = 0; i < 5; i++) row(date: ago(i), kind: EntryKind.drink, drink: DrinkKind.coffee, label: 'Coffee'),
        for (var i = 0; i < 5; i++) row(date: ago(i), kind: EntryKind.craving, label: 'Chocolate'),
      ];
      expect(of(rows).usuals, isEmpty);
    });

    test('the latest row names it', () {
      final rows = [
        row(date: ago(2), dishId: 'ciorba', label: 'old name'),
        row(date: ago(1), dishId: 'ciorba', label: 'middle'),
        row(date: ago(0), dishId: 'ciorba', label: 'Ciorbă de perișoare'),
      ];
      final u = of(rows).usuals[MealSlot.lunch]!.single;
      expect(u.label, 'Ciorbă de perișoare');
      expect(u.dishId, 'ciorba');
    });

    test('at most 4 per slot, most frequent first, ties by key', () {
      final rows = [
        for (final (key, days) in [('a', 3), ('b', 7), ('c', 5), ('d', 3), ('e', 5), ('f', 3)])
          for (var i = 0; i < days; i++) row(date: ago(i), dishId: key),
      ];
      final list = of(rows).usuals[MealSlot.lunch]!;
      expect([for (final u in list) u.key], ['b', 'c', 'e', 'a']);
      expect([for (final u in list) u.days], [7, 5, 5, 3]);
    });

    test('a slot with no usuals is absent', () {
      final rows = [
        ...soupOn([0, 1, 2]),
        row(date: ago(0), minute: 8 * 60, slot: MealSlot.breakfast, dishId: 'x'),
      ];
      expect(of(rows).usuals.keys, [MealSlot.lunch]);
    });
  });

  group('cue map (from 14 days observed, at least 3 rows)', () {
    List<EatingEntry> sweetsAt(int minute, int n, {Set<EatingCue> Function(int i)? cues}) => [
      for (var i = 0; i < n; i++)
        row(
          date: ago(i),
          minute: minute,
          slot: MealSlot.snack,
          tags: {EatingTag.sweet},
          cues: cues?.call(i) ?? const {},
        ),
    ];

    test('13 days observed: silent; 14: speaks', () {
      final rows = sweetsAt(16 * 60, 5);
      expect(of([...rows, row(date: ago(12))]).cueMoment, isNull);
      expect(of([...rows, row(date: ago(13))]).cueMoment, const CueMoment(part: DayPart.afternoon, count: 5));
      expect(of([...rows, row(date: ago(14))]).cueMoment, isNotNull);
    });

    test('2 rows in the busiest part: no moment; 3: a moment', () {
      final start = row(date: ago(20));
      expect(of([start, ...sweetsAt(16 * 60, 2)]).cueMoment, isNull);
      expect(of([start, ...sweetsAt(16 * 60, 3)]).cueMoment, const CueMoment(part: DayPart.afternoon, count: 3));
    });

    test('the busiest part of the day wins; a tie goes to the earlier part', () {
      final start = row(date: ago(20));
      final busier = of([start, ...sweetsAt(10 * 60, 3), ...sweetsAt(22 * 60, 4)]).cueMoment!;
      expect(busier.part, DayPart.late);
      final tie = of([start, ...sweetsAt(10 * 60, 3), ...sweetsAt(22 * 60, 3)]).cueMoment!;
      expect(tie.part, DayPart.morning);
    });

    test('cravings, sweet drinks, takeaway and late snacks are cue rows; plain meals are not', () {
      final start = row(date: ago(20));
      final rows = [
        start,
        row(date: ago(1), minute: 15 * 60, kind: EntryKind.craving),
        row(date: ago(2), minute: 15 * 60, kind: EntryKind.drink, drink: DrinkKind.sweetDrink),
        row(date: ago(3), minute: 15 * 60, tags: {EatingTag.takeaway}),
        for (var i = 0; i < 6; i++) row(date: ago(i), minute: 12 * 60),
      ];
      expect(of(rows).cueMoment, const CueMoment(part: DayPart.afternoon, count: 3));
      final late = [start, for (var i = 0; i < 3; i++) row(date: ago(i), minute: 22 * 60, slot: MealSlot.snack)];
      expect(of(late).cueMoment, const CueMoment(part: DayPart.late, count: 3));
    });

    test('a cue names the moment when it is on at least half its rows', () {
      final start = row(date: ago(20));
      final half = of([
        start,
        ...sweetsAt(16 * 60, 4, cues: (i) => i < 2 ? {EatingCue.stressed} : {}),
      ]).cueMoment!;
      expect(half.cue, EatingCue.stressed);
      final under = of([
        start,
        ...sweetsAt(16 * 60, 5, cues: (i) => i < 2 ? {EatingCue.stressed} : {}),
      ]).cueMoment!;
      expect(under.cue, isNull);
      expect(under.count, 5);
    });

    test('the most frequent qualifying cue names it', () {
      final start = row(date: ago(20));
      final m = of([
        start,
        ...sweetsAt(16 * 60, 4, cues: (i) => {EatingCue.atWork, if (i < 2) EatingCue.tired}),
      ]).cueMoment!;
      expect(m.cue, EatingCue.atWork);
    });
  });

  group('eating out and the takeaway night', () {
    test('outPerWeek: null below 10 logged days, known from 10', () {
      List<EatingEntry> outDinners(int n) => [
        for (var i = 0; i < n; i++) row(date: ago(i), minute: 19 * 60, slot: MealSlot.dinner, origin: FoodOrigin.out),
      ];
      expect(of([...covered(9), ...outDinners(4)]).outPerWeek, isNull);
      expect(of([...covered(10), ...outDinners(4)]).outPerWeek, 2);
      expect(of([...covered(14)]).outPerWeek, 0);
    });

    test('outPerWeek: breakfasts and snacks out are not main meals', () {
      final rows = [
        ...covered(14),
        for (var i = 0; i < 4; i++) row(date: ago(i), minute: 8 * 60, slot: MealSlot.breakfast, origin: FoodOrigin.out),
        for (var i = 0; i < 4; i++) row(date: ago(i), minute: 16 * 60, slot: MealSlot.snack, origin: FoodOrigin.out),
      ];
      expect(of(rows).outPerWeek, 0);
    });

    test('outPerWeek counts main meals, so lunch and dinner out on one day are two', () {
      final rows = [
        ...covered(14),
        for (var i = 0; i < 2; i++) ...[
          row(date: ago(i), minute: 13 * 60 + 1, slot: MealSlot.lunch, origin: FoodOrigin.out),
          row(date: ago(i), minute: 19 * 60, slot: MealSlot.dinner, origin: FoodOrigin.out),
        ],
      ];
      // 4 main meals out in 14 days: 2 a week.
      expect(of(rows).outPerWeek, 2);
    });

    group('takeawayWeekday', () {
      // day0 is a Wednesday.
      test('one takeaway row: none stands out', () {
        expect(
          of([
            row(date: day0, tags: {EatingTag.takeaway}),
          ]).takeawayWeekday,
          isNull,
        );
      });

      test('2 rows on one weekday: that weekday', () {
        final rows = [
          row(date: day0, tags: {EatingTag.takeaway}),
          row(date: ago(7), tags: {EatingTag.takeaway}),
        ];
        expect(of(rows).takeawayWeekday, DateTime.wednesday);
      });

      test('2 rows on the same day count as 2 (rows, not days)', () {
        final rows = [
          row(date: day0, tags: {EatingTag.takeaway}),
          row(date: day0, minute: 19 * 60, slot: MealSlot.dinner, tags: {EatingTag.takeaway}),
        ];
        expect(of(rows).takeawayWeekday, DateTime.wednesday);
      });

      test('a tie at the top: none stands out', () {
        final rows = [
          row(date: day0, tags: {EatingTag.takeaway}),
          row(date: ago(7), tags: {EatingTag.takeaway}),
          row(date: ago(1), tags: {EatingTag.takeaway}),
          row(date: ago(8), tags: {EatingTag.takeaway}),
        ];
        expect(of(rows).takeawayWeekday, isNull);
      });

      test('a clear top beats a smaller second', () {
        final rows = [
          for (final d in [0, 7, 14]) row(date: ago(d), tags: {EatingTag.takeaway}),
          for (final d in [1, 8]) row(date: ago(d), tags: {EatingTag.takeaway}),
        ];
        expect(of(rows).takeawayWeekday, DateTime.wednesday);
      });

      test('only the 28-day window counts', () {
        final inside = [
          row(date: day0, tags: {EatingTag.takeaway}),
          row(date: ago(21), tags: {EatingTag.takeaway}),
        ];
        expect(of(inside).takeawayWeekday, DateTime.wednesday);
        final outside = [
          row(date: day0, tags: {EatingTag.takeaway}),
          row(date: ago(28), tags: {EatingTag.takeaway}),
        ];
        expect(of(outside).takeawayWeekday, isNull);
      });

      test('a takeaway craving is not a takeaway', () {
        final rows = [
          for (final d in [0, 7]) row(date: ago(d), kind: EntryKind.craving, tags: {EatingTag.takeaway}),
        ];
        expect(of(rows).takeawayWeekday, isNull);
      });
    });
  });

  group('Estimate', () {
    test('lowerBound only for partialLog', () {
      for (final s in EstimateSource.values) {
        expect(Estimate(const Days(1, 2), s).lowerBound, s == EstimateSource.partialLog, reason: s.name);
      }
    });

    test('equality includes logShowsFewer', () {
      const a = Estimate(Days(1, 2), EstimateSource.asked);
      expect(a, const Estimate(Days(1, 2), EstimateSource.asked));
      expect(a, isNot(const Estimate(Days(1, 2), EstimateSource.asked, logShowsFewer: true)));
      expect(a, isNot(const Estimate(Days(1, 2), EstimateSource.observed)));
    });
  });

  group('Baseline.of allowed and cueMap (only what this person may have)', () {
    final rows = [
      ...covered(14),
      ...sweetsOn(10),
      for (var i = 0; i < 6; i++) row(date: ago(i), kind: EntryKind.drink, drink: DrinkKind.coffee),
      for (var i = 0; i < 4; i++) row(date: ago(i), minute: 22 * 60, slot: MealSlot.snack, tags: {EatingTag.sweet}),
    ];
    final allAnswers = BaselineAnswers(
      answeredOn: day0,
      days: {
        BaselineItem.sweets: const Days(3, 4),
        BaselineItem.alcohol: const Days(1, 2),
        BaselineItem.breakfast: const Days(5, 6),
      },
    );

    test('by default every item may be estimated', () {
      final b = Baseline.of(answers: allAnswers, log: EatingLog(rows), today: day0);
      expect(b.items.keys, containsAll([BaselineItem.sweets, BaselineItem.alcohol, BaselineItem.caffeine]));
    });

    test('items not allowed are not estimated at all, from the log or the answers', () {
      final allowed = baselineItemsAsked(ageKnownAdult: true, alcoholConditionReported: false, noRestriction: true);
      final b = Baseline.of(answers: allAnswers, log: EatingLog(rows), today: day0, allowed: allowed);
      expect(b.items.keys.toSet().intersection(restrictionTiles), isEmpty);
      for (final item in restrictionTiles) {
        expect(b.typicalDays(item), isNull, reason: item.name);
      }
      expect(b.items[BaselineItem.breakfast], isNotNull, reason: 'an allowed item is still estimated');
      expect(b.items.keys.toSet().difference(allowed.toSet()), isEmpty);
    });

    test('an empty allowed set estimates nothing', () {
      final b = Baseline.of(answers: allAnswers, log: EatingLog(rows), today: day0, allowed: const []);
      expect(b.items, isEmpty);
      expect(b.loggedDays, 14, reason: 'coverage is not an item');
    });

    test('allowing only alcohol-free items drops alcohol (age unknown)', () {
      final allowed = baselineItemsAsked(ageKnownAdult: false, alcoholConditionReported: false);
      final b = Baseline.of(answers: allAnswers, log: EatingLog(rows), today: day0, allowed: allowed);
      expect(b.items.containsKey(BaselineItem.alcohol), isFalse);
      expect(b.items.containsKey(BaselineItem.sweets), isTrue);
    });

    test('cueMap false leaves the cue map out (SG-8, under the gate)', () {
      expect(Baseline.of(log: EatingLog(rows), today: day0).cueMoment, isNotNull);
      expect(Baseline.of(log: EatingLog(rows), today: day0, cueMap: false).cueMoment, isNull);
    });

    test('cueMap false changes nothing else', () {
      final on = Baseline.of(log: EatingLog(rows), today: day0);
      final off = Baseline.of(log: EatingLog(rows), today: day0, cueMap: false);
      expect(off.items, on.items);
      expect(off.loggedDays, on.loggedDays);
      expect(off.usuals, on.usuals);
      expect(off.slotMinutes, on.slotMinutes);
      expect(off.outPerWeek, on.outPerWeek);
    });
  });

  group('review fixes', () {
    test('a raised floor scales over the days observed, capped at 14', () {
      // Logging began 20 days ago: the floor divides by 14, not 20.
      final rows = [row(date: ago(20), label: 'old'), ...sweetsOn(6)];
      final e = of(rows, answers: answer(BaselineItem.sweets, const Days(0, 0))).items[BaselineItem.sweets]!;
      expect(e.days, const Days(3, 3));
    });

    test('a log that stands on its own divides by the full 14 days', () {
      // 10 logged days since logging began 9 days ago: observed, 5 a week.
      expect(of(sweetsOn(10)).items[BaselineItem.sweets], const Estimate(Days.exactly(5), EstimateSource.observed));
    });

    test('outPerWeek: one main meal out twice in one slot on one day counts once', () {
      final rows = [
        ...covered(14),
        row(date: ago(1), minute: 13 * 60 + 1, slot: MealSlot.lunch, origin: FoodOrigin.out),
        row(date: ago(1), minute: 13 * 60 + 2, slot: MealSlot.lunch, origin: FoodOrigin.out),
        for (var i = 2; i < 5; i++)
          row(date: ago(i), minute: 13 * 60 + 1, slot: MealSlot.lunch, origin: FoodOrigin.out),
      ];
      // 4 (date, slot) pairs in 14 days: 2 a week.
      expect(of(rows).outPerWeek, 2);
    });

    test('home-cooked mains: a lunch made at home counts as well as a dinner', () {
      final rows = [
        ...covered(14),
        for (var i = 0; i < 4; i++)
          row(date: ago(i), minute: 13 * 60 + 1, slot: MealSlot.lunch, origin: FoodOrigin.home),
        for (var i = 4; i < 8; i++) row(date: ago(i), minute: 19 * 60, slot: MealSlot.dinner, origin: FoodOrigin.home),
        // Lunch and dinner at home on one day is one day.
        row(date: ago(0), minute: 19 * 60, slot: MealSlot.dinner, origin: FoodOrigin.home),
      ];
      expect(of(rows).items[BaselineItem.homeCookedMains]!.days, const Days.exactly(4), reason: '8 days of 14');
    });

    test('a usual keeps every tag its rows carried and whether any was late', () {
      final rows = [
        for (var i = 0; i < 3; i++)
          row(
            date: ago(i),
            minute: i == 0 ? 22 * 60 : 16 * 60,
            slot: MealSlot.snack,
            label: 'cozonac',
            tags: i == 1 ? {EatingTag.sweet, EatingTag.takeaway} : {EatingTag.sweet},
          ),
        for (var i = 0; i < 3; i++) row(date: ago(i), minute: 13 * 60, label: 'ciorba'),
      ];
      final b = of(rows);
      final snack = b.usuals[MealSlot.snack]!.single;
      expect(snack.tags, {EatingTag.sweet, EatingTag.takeaway});
      expect(snack.late, isTrue);
      final lunch = b.usuals[MealSlot.lunch]!.single;
      expect(lunch.tags, isEmpty);
      expect(lunch.late, isFalse);
    });

    test('a usual defaults to no tags and not late', () {
      const u = Usual(slot: MealSlot.lunch, key: 'k', label: 'k', days: 3);
      expect(u.tags, isEmpty);
      expect(u.late, isFalse);
    });

    test('a late meal in any slot is a cue row', () {
      final rows = [
        row(date: ago(20)),
        for (var i = 0; i < 3; i++) row(date: ago(i), minute: 22 * 60, slot: MealSlot.dinner),
      ];
      expect(of(rows).cueMoment, const CueMoment(part: DayPart.late, count: 3));
    });

    test('a UTC today gives the same baseline in every time zone', () {
      // Run under TZ=America/New_York: calendarDate(day0) there would be the
      // 15th, dropping today's rows.
      final b = Baseline.of(log: EatingLog(sweetsOn(10)), today: day0);
      expect(b.loggedDays, 10);
      expect(b.items[BaselineItem.sweets], const Estimate(Days.exactly(5), EstimateSource.observed));
      final first = Baseline.of(
        log: EatingLog([row(date: day0)]),
        today: day0,
      );
      expect(first.loggedDays, 1);
    });
  });

  test('today may be a local clock time', () {
    final b = Baseline.of(log: EatingLog(sweetsOn(10)), today: DateTime(2026, 12, 16, 22, 15));
    expect(b.loggedDays, 10);
    expect(b.items[BaselineItem.sweets]!.source, EstimateSource.observed);
  });
}

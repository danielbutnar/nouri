import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Wednesday 16 December 2026, the mockup's day.
final day0 = DateTime.utc(2026, 12, 16);

DateTime ago(int days) => addDays(day0, -days);

LogObservation? observe({
  int before = 0,
  int after = 1,
  Map<DateTime, int> occasions = const {},
  Map<DateTime, Set<String>> groups = const {},
  Set<String> logged = const {},
  bool gated = false,
}) => logObservation(
  today: day0,
  occasionsBefore: before,
  occasionsAfter: after,
  occasions: occasions,
  groupsByDay: groups,
  loggedGroups: logged,
  gated: gated,
);

void main() {
  group('week ring', () {
    test('a day counts at 2 eating occasions, any mode', () {
      final marks = weekMarks(today: day0, occasions: {ago(6): 2, ago(5): 1, ago(1): 3}, restDays: const {});
      expect(marks, [
        DayMark.counted,
        DayMark.quiet,
        DayMark.quiet,
        DayMark.quiet,
        DayMark.quiet,
        DayMark.counted,
        DayMark.open,
      ]);
    });

    test('"Not today" is a rest day, today included', () {
      final marks = weekMarks(today: day0, occasions: const {}, restDays: {ago(2), day0});
      expect(marks[4], DayMark.rest);
      expect(marks[6], DayMark.rest);
    });

    test('a counted day stays counted even if "Not today" came later', () {
      final marks = weekMarks(today: day0, occasions: {day0: 2}, restDays: {day0});
      expect(marks.last, DayMark.counted);
    });

    test('today with 2 occasions counts; with fewer it is open, never quiet', () {
      expect(weekMarks(today: day0, occasions: {day0: 2}, restDays: const {}).last, DayMark.counted);
      expect(weekMarks(today: day0, occasions: {day0: 1}, restDays: const {}).last, DayMark.open);
    });
  });

  group('what comes back after a log', () {
    test('the second meal makes today count, with the week so far', () {
      expect(observe(before: 1, after: 2, occasions: {ago(1): 2, ago(3): 4, ago(8): 2}), const DayCounted(3));
    });

    test('under the gate there is no completeness wording', () {
      expect(observe(before: 1, after: 2, gated: true), isNull);
    });

    test('a third meal says nothing about counting again', () {
      expect(observe(before: 2, after: 3), isNull);
    });

    test('pulses on 2 or more days this week are named', () {
      final groups = {
        ago(2): {'legumes'},
        ago(9): {'legumes'},
      };
      expect(observe(before: 2, after: 3, groups: groups, logged: {'legumes'}), const GroupDays('legumes', 2));
      expect(observe(before: 2, after: 3, groups: const {}, logged: {'legumes'}), isNull);
    });

    test('pulses are named under the gate too: no counting of days logged', () {
      final groups = {
        ago(1): {'fish-seafood'},
      };
      expect(
        observe(before: 1, after: 2, groups: groups, logged: {'fish-seafood'}, gated: true),
        const GroupDays('fish-seafood', 2),
      );
    });

    test('the first log after 3 or more quiet days is a welcome back', () {
      expect(observe(occasions: {ago(4): 2}), const WelcomeBack(4));
      expect(observe(occasions: {ago(2): 2}), isNull);
    });

    test('no history: no welcome back, nothing invented', () {
      expect(observe(), isNull);
    });
  });

  test('observed groups come from the taxonomy', () {
    final taxonomy = FoodTaxonomy.standard;
    expect(observedGroupsIn(['white-beans', 'onion', 'smoked-sausage'], taxonomy), {'legumes'});
    expect(observedGroupsIn(['trout', 'no-such-food'], taxonomy), {'fish-seafood'});
  });

  test('recall: usual and something else count; skipped and "don\'t remember" add nothing', () {
    expect(recallOccasions([RecallAnswer.usual, RecallAnswer.somethingElse, RecallAnswer.skipped]), 2);
    expect(recallOccasions([RecallAnswer.dontRemember, RecallAnswer.skipped]), 0);
  });

  group('if-then plans', () {
    test('a plan that says what to do passes', () {
      expect(avoidanceIn('When I get home, I will have a glass of water and an apple'), isEmpty);
      expect(avoidanceIn('Când ajung acasă, beau un pahar cu apă'), isEmpty);
    });

    test('avoidance words are found, Romanian with or without diacritics', () {
      expect(avoidanceIn("When I'm stressed, I will not eat chips"), ['not']);
      expect(avoidanceIn('Seara nu mai mănânc dulciuri'), ['nu']);
      expect(avoidanceIn('Mănânc fără pâine'), ['fara']);
      expect(avoidanceIn('I will AVOID sweets'), ['avoid']);
    });

    test('words that only contain one are not caught', () {
      expect(avoidanceIn('I will have a nut snack and notice how I feel'), isEmpty);
    });
  });

  group('weekly review', () {
    // Sunday 20 December 2026.
    final sunday = DateTime(2026, 12, 20, 19);
    final sundayDate = DateTime.utc(2026, 12, 20);

    WeeklyReview? review({
      DateTime? now,
      Map<DateTime, int> occasions = const {},
      Set<DateTime> rest = const {},
      Map<DateTime, DayRating> ratings = const {},
      DateTime? startedOn,
      DateTime? answeredOn,
    }) => weeklyReview(
      now: now ?? sunday,
      occasions: occasions,
      restDays: rest,
      ratings: ratings,
      startedOn: startedOn ?? DateTime.utc(2026, 12, 1),
      answeredOn: answeredOn,
    );

    test('Sunday evening only, before 21:30', () {
      expect(review(), isNotNull);
      expect(review(now: DateTime(2026, 12, 20, 16, 59)), isNull);
      expect(review(now: DateTime(2026, 12, 20, 21, 30)), isNull);
      expect(review(now: DateTime(2026, 12, 19, 19)), isNull);
    });

    test('not in the first week, and not again once answered', () {
      expect(review(startedOn: DateTime.utc(2026, 12, 16)), isNull);
      expect(review(answeredOn: sundayDate), isNull);
    });

    test('counts the week and picks the latest good day, else the latest counted day', () {
      final occasions = {addDays(sundayDate, -1): 2, addDays(sundayDate, -4): 3};
      final r = review(occasions: occasions, rest: {addDays(sundayDate, -2)});
      expect(r, WeeklyReview(counted: 2, rest: 1, bestDay: addDays(sundayDate, -1)));
      final rated = review(occasions: occasions, ratings: {addDays(sundayDate, -5): DayRating.good});
      expect(rated!.bestDay, addDays(sundayDate, -5));
    });

    test('an empty week asks no "what made it easier" question', () {
      expect(review()!.bestDay, isNull);
    });
  });
}

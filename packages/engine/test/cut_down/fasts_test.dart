import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('orthodoxEaster', () {
    test('known dates', () {
      final known = {
        2000: DateTime.utc(2000, 4, 30),
        2010: DateTime.utc(2010, 4, 4),
        2017: DateTime.utc(2017, 4, 16),
        2023: DateTime.utc(2023, 4, 16),
        2024: DateTime.utc(2024, 5, 5),
        2025: DateTime.utc(2025, 4, 20),
        2026: DateTime.utc(2026, 4, 12),
        2027: DateTime.utc(2027, 5, 2),
        2028: DateTime.utc(2028, 4, 16),
        2029: DateTime.utc(2029, 4, 8),
        2030: DateTime.utc(2030, 4, 28),
      };
      for (final MapEntry(key: year, value: date) in known.entries) {
        expect(orthodoxEaster(year), date, reason: '$year');
      }
    });

    test('always a Sunday, valid 1900–2099 only', () {
      for (var year = 1900; year <= 2099; year++) {
        expect(orthodoxEaster(year).weekday, DateTime.sunday, reason: '$year');
      }
      expect(() => orthodoxEaster(1899), throwsArgumentError);
      expect(() => orthodoxEaster(2100), throwsArgumentError);
    });
  });

  group('long fasts', () {
    test('2026: Lent from Clean Monday to Holy Saturday', () {
      final lent = longFasts(2026).firstWhere((p) => p.fast == LongFast.greatLent);
      expect(lent.start, DateTime.utc(2026, 2, 23));
      expect(lent.start.weekday, DateTime.monday);
      expect(lent.end, DateTime.utc(2026, 4, 11));
    });

    test('a time of day on the first or last day is inside the fast', () {
      final nativity = longFasts(2026).firstWhere((p) => p.fast == LongFast.nativity);
      expect(nativity.contains(DateTime.utc(2026, 12, 24, 10)), isTrue);
      expect(nativity.contains(DateTime(2026, 12, 24, 23, 30)), isTrue);
      expect(nativity.contains(DateTime.utc(2026, 12, 25, 0, 1)), isFalse);
      expect(nativity.contains(addDays(nativity.start, -1)), isFalse);
    });

    test("Apostles' fast: the Monday after All Saints to 28 June", () {
      final apostles = longFasts(2026).firstWhere((p) => p.fast == LongFast.apostles);
      expect(apostles.start, DateTime.utc(2026, 6, 8));
      expect(apostles.end, DateTime.utc(2026, 6, 28));
    });

    test("Easter 2024 (5 May) leaves no Apostles' fast; the rule holds for every year", () {
      expect(longFasts(2024).map((p) => p.fast), isNot(contains(LongFast.apostles)));
      for (var year = 1900; year <= 2099; year++) {
        final easter = orthodoxEaster(year);
        final hasApostles = longFasts(year).any((p) => p.fast == LongFast.apostles);
        expect(hasApostles, !addDays(easter, 57).isAfter(DateTime.utc(year, 6, 28)), reason: '$year');
      }
    });

    test('inLongFast: Nativity, Lent, Apostles, Dormition; not Wednesdays and Fridays alone', () {
      expect(inLongFast(DateTime.utc(2026, 11, 15)), isTrue);
      expect(inLongFast(DateTime.utc(2026, 12, 24)), isTrue);
      expect(inLongFast(DateTime.utc(2026, 12, 25)), isFalse);
      expect(inLongFast(DateTime.utc(2026, 11, 14)), isFalse);
      expect(inLongFast(DateTime.utc(2026, 3, 15)), isTrue);
      expect(inLongFast(DateTime.utc(2026, 4, 12)), isFalse, reason: 'Easter');
      expect(inLongFast(DateTime.utc(2026, 6, 20)), isTrue);
      expect(inLongFast(DateTime.utc(2026, 8, 1)), isTrue);
      expect(inLongFast(DateTime.utc(2026, 8, 14)), isTrue);
      expect(inLongFast(DateTime.utc(2026, 8, 15)), isFalse);
      final wednesday = DateTime.utc(2026, 10, 7);
      expect(wednesday.weekday, DateTime.wednesday);
      expect(inLongFast(wednesday), isFalse);
      expect(longFastOn(DateTime.utc(2026, 12, 1))!.fast, LongFast.nativity);
    });

    test('the last week of a fast', () {
      expect(inLastWeekOfFast(DateTime.utc(2026, 12, 18)), isTrue);
      expect(inLastWeekOfFast(DateTime.utc(2026, 12, 17)), isFalse);
      expect(inLastWeekOfFast(DateTime.utc(2026, 12, 10)), isFalse);
      expect(inLastWeekOfFast(DateTime.utc(2026, 10, 7)), isFalse);
    });
  });

  group('celebration prefills', () {
    test('Christmas and Orthodox Easter', () {
      expect(celebrationPrefills(2027), {DateTime.utc(2027, 12, 25), DateTime.utc(2027, 5, 2)});
    });

    test("the person's name day when entered; 29 February falls on the 28th", () {
      expect(celebrationPrefills(2026, nameDay: DateTime.utc(2000, 6, 29)), contains(DateTime.utc(2026, 6, 29)));
      expect(celebrationPrefills(2026, nameDay: DateTime.utc(2024, 2, 29)), contains(DateTime.utc(2026, 2, 28)));
      expect(celebrationPrefills(2028, nameDay: DateTime.utc(2024, 2, 29)), contains(DateTime.utc(2028, 2, 29)));
    });
  });

  test('only the Orthodox patterns keep these fasts', () {
    expect(keepsOrthodoxFasts(Fasting.orthodoxGeneral), isTrue);
    expect(keepsOrthodoxFasts(Fasting.orthodoxStrict), isTrue);
    expect(keepsOrthodoxFasts(Fasting.orthodoxMonastic), isTrue);
    expect(keepsOrthodoxFasts(Fasting.ramadan), isFalse);
    expect(keepsOrthodoxFasts(Fasting.none), isFalse);
    expect(keepsOrthodoxFasts(null), isFalse);
  });
}

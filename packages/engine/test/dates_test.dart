import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  group('calendarDate', () {
    test('is the local date at UTC midnight', () {
      expect(calendarDate(DateTime(2026, 12, 16, 23, 59, 59)), DateTime.utc(2026, 12, 16));
      expect(calendarDate(DateTime(2026, 12, 17)), DateTime.utc(2026, 12, 17));
      expect(calendarDate(DateTime(2026, 12, 16, 0, 0, 1)).isUtc, isTrue);
    });

    test('keeps a calendar date (UTC midnight) as it is, in every time zone', () {
      // Phase 10's finding (2026-12-17): converting UTC midnight to local
      // time read the day before west of UTC.
      for (final date in [DateTime.utc(2026, 12, 17), DateTime.utc(2027, 1, 1), DateTime.utc(2028, 2, 29)]) {
        expect(calendarDate(date), date);
        expect(isCalendarDate(date), isTrue);
      }
      expect(isCalendarDate(DateTime.utc(2026, 12, 17, 0, 0, 0, 1)), isFalse);
      expect(isCalendarDate(DateTime(2026, 12, 17)), isFalse);
    });

    test('a local midnight is a local instant and keeps its local date', () {
      expect(calendarDate(DateTime(2026, 12, 17)), DateTime.utc(2026, 12, 17));
      expect(calendarDate(DateTime(2027, 1, 1, 0, 0)), DateTime.utc(2027, 1, 1));
    });

    test('reads a UTC time in local time', () {
      final utc = DateTime.utc(2026, 12, 16, 12);
      final local = utc.toLocal();
      expect(calendarDate(utc), DateTime.utc(local.year, local.month, local.day));
    });
  });

  group('isoDate and parseIsoDate', () {
    test('round-trip', () {
      for (final date in [DateTime.utc(2026, 12, 16), DateTime.utc(2027, 1, 1), DateTime.utc(2028, 2, 29)]) {
        expect(parseIsoDate(isoDate(date)), date);
      }
      expect(isoDate(DateTime.utc(2027, 3, 5)), '2027-03-05');
    });

    test('refuse anything else', () {
      for (final text in ['2026-12-1', '16.12.2026', '2026-02-30', '2026-13-01', '', '2026-12-16T00:00']) {
        expect(() => parseIsoDate(text), throwsFormatException, reason: text);
      }
    });
  });

  group('nextLocalMidnight', () {
    test('is the start of the next local day', () {
      expect(nextLocalMidnight(DateTime(2026, 12, 16, 9, 30)), DateTime(2026, 12, 17));
      expect(nextLocalMidnight(DateTime(2026, 12, 31, 23, 59)), DateTime(2027));
      expect(nextLocalMidnight(DateTime(2026, 12, 17)), DateTime(2026, 12, 18));
    });
  });
}

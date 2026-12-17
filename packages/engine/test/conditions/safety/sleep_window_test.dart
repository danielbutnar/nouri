import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  test('no reminder inside a window; windows across midnight handled', () {
    const night = {QuietWindow(23 * 60, 7 * 60)};
    expect(reminderAllowedAt(23 * 60, night), isFalse);
    expect(reminderAllowedAt(2 * 60, night), isFalse);
    expect(reminderAllowedAt(7 * 60 - 1, night), isFalse);
    expect(reminderAllowedAt(7 * 60, night), isTrue);
    expect(reminderAllowedAt(12 * 60, night), isTrue);
    expect(reminderAllowedAt(22 * 60 + 59, night), isTrue);
    expect(reminderAllowedAt(24 * 60 + 60, night), isFalse, reason: 'taken modulo a day');
    const day = {QuietWindow(13 * 60, 15 * 60)};
    expect(reminderAllowedAt(14 * 60, day), isFalse);
    expect(reminderAllowedAt(16 * 60, day), isTrue);
  });

  test('no windows: every minute allowed; an equal-ends window covers nothing', () {
    for (var m = 0; m < minutesPerDay; m += 7) {
      expect(reminderAllowedAt(m, const <QuietWindow>{}), isTrue);
      expect(reminderAllowedAt(m, const {QuietWindow(600, 600)}), isTrue);
    }
  });

  test('a union: any window covering a minute makes it quiet', () {
    const windows = {QuietWindow(23 * 60, 6 * 60), QuietWindow(5 * 60, 8 * 60)};
    for (var m = 0; m < minutesPerDay; m++) {
      final inside = m >= 23 * 60 || m < 8 * 60;
      expect(reminderAllowedAt(m, windows), !inside, reason: '$m');
    }
  });

  test('extraQuietFrom: plain pairs, valid only, no repeats, fixed order', () {
    expect(extraQuietFrom(const {}), isEmpty);
    expect(extraQuietFrom(const [QuietWindow(23 * 60, 7 * 60), QuietWindow(60, 120), QuietWindow(23 * 60, 7 * 60)]), [
      (60, 120),
      (23 * 60, 7 * 60),
    ]);
    expect(extraQuietFrom(const [QuietWindow(-1, 10), QuietWindow(10, 1440), QuietWindow(5, 5)]), isEmpty);
  });

  test('the pairs mean the same minutes to the reminder schedule', () {
    const windows = {QuietWindow(22 * 60 + 30, 6 * 60 + 15), QuietWindow(13 * 60, 13 * 60 + 45)};
    final context = ReminderContext(startedOn: null, extraQuiet: extraQuietFrom(windows));
    for (var m = 0; m < minutesPerDay; m++) {
      expect(context.extraQuietCovers(m), !reminderAllowedAt(m, windows), reason: '$m');
    }
  });
}

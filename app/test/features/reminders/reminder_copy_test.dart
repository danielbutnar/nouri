// The cue reminder's words (phase 8): generic on the lock screen and the
// banner, "Your 15:00 plan", never a food, drink, count or goal (0012
// section 5; 0003 part 6).
import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/features/reminders/reminder_copy.dart';

void main() {
  final day = DateTime.utc(2026, 12, 16);

  test('a cue reminder says only its time', () {
    expect(reminderMessage(Reminder.cue(day, 15 * 60)), 'Your 15:00 plan');
    expect(reminderMessage(Reminder.capture(day, 19 * 60 + 30, CaptureSlot.dinner)), '10-second check-in?');
  });

  test('its note uses none of the banned words', () {
    final note = nextReminderNote(Reminder.cue(day, 15 * 60), gated: true).toLowerCase();
    for (final word in ['should', 'must', 'missed', 'streak']) {
      expect(RegExp('\\b$word\\b').hasMatch(note), isFalse, reason: word);
    }
  });
}

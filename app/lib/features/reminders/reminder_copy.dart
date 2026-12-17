// What reminders say (0012 section 5): offers, not commands, always with a
// way out. One plain, steady wording per moment; no "should", "must",
// "missed", "we miss you", streaks or countdowns. A capture prompt never
// names an unlogged meal or counts missing logs, and under the safety gate
// nothing mentions completeness or counted days (0003 part 4).
import 'package:engine/engine.dart';

import '../../common/format.dart';
import '../../platform/notifications/reminder_notifications.dart';

String slotName(CaptureSlot slot) => switch (slot) {
  CaptureSlot.breakfast => 'Breakfast',
  CaptureSlot.lunch => 'Lunch',
  CaptureSlot.dinner => 'Dinner',
};

/// "today at 19:30", "tomorrow at 19:30", "Fri 18 Dec at 19:30".
String reminderWhen(Reminder reminder, DateTime today) {
  final days = reminder.date.difference(today).inDays;
  final day = switch (days) {
    0 => 'today',
    1 => 'tomorrow',
    _ => formatShortDate(reminder.date),
  };
  return '$day at ${clockText(reminder.minute)}';
}

/// "Monday" or "the 1st": the landmark after [eve].
String landmarkName(DateTime eve) {
  final next = addDays(eve, 1);
  return next.weekday == DateTime.monday ? 'Monday' : 'The 1st';
}

/// The banner's line for [reminder]. A cue reminder's line is generic: it
/// never names a food, drink, count or goal (0012 section 5; 0003 part 6).
String reminderMessage(Reminder reminder) => switch (reminder.winBack) {
  null when reminder.isCue => 'Your ${clockText(reminder.minute)} plan',
  null => '10-second check-in?',
  WinBackStep.day3 => "Here's a 10-second way to log today.",
  WinBackStep.landmark => '${landmarkName(reminder.date)} is a fresh start. Want to begin with one small log?',
  WinBackStep.day14 => 'Want Nouri to ask less, or to pause for a while?',
  WinBackStep.day30 => 'Nouri is here whenever you want it. This is the last check-in; after this it stays quiet.',
};

/// The "next reminder" line in Me and on the Reminders page.
String nextReminderLine({required ReminderSchedule schedule, required DateTime now, required int perDay}) {
  final today = calendarDate(now);
  if (perDay == 0) return 'Off';
  if (schedule.context.safetyPause) return 'Paused for now';
  if (schedule.state.pausedUntil case final until? when today.isBefore(until)) {
    return 'Paused until ${formatShortDate(until)}';
  }
  final next = schedule.next(now);
  if (next == null) return 'None planned';
  return 'Next: ${reminderWhen(next, today)}';
}

/// What the next reminder is for, in a sentence.
String nextReminderNote(Reminder reminder, {required bool gated}) {
  if (reminder.winBack != null) return 'A welcome-back message after a few quiet days.';
  if (reminder.isCue) return 'The reminder you set for your plan. On your plan days it takes the place of a check-in.';
  return gated
      ? 'A short check-in. Nouri may skip it on days you have already logged.'
      : 'A short check-in. It is skipped when you have logged two meals by then.';
}

/// The kind line on Reminders in the first two weeks, when the person chose
/// more than one a day (0012 taper: 1 a day in weeks 1–2).
String startWeeksNote(int chosen, DateTime from) =>
    'For your first two weeks Nouri sends just one a day, at dinner, so reminders stay light while you '
    'settle in. Your $chosen a day start on ${formatShortDate(from)}.';

/// How reminders reach the person on this device (Reminders page).
/// [allowed] is whether notifications are allowed for Nouri now
/// (DeliveryRecord.allowed): when they are off, it says so plainly, as a
/// fact and an offer, never as something the person did wrong (0012
/// section 5).
String deliveryNote(ReminderNotifications notifications, {bool? allowed}) {
  if (!notifications.delivers) {
    // Only the website (and Fuchsia) lands here; the signed Android app
    // and the desktop apps deliver local notifications with no server
    // (TimedNotifications), so the line names the website alone.
    return 'Reminders show inside Nouri: a short note on Today when you open it at or after the reminder time. '
        'This website cannot send notifications; the Nouri app for Android can.';
  }
  if (allowed == false) {
    return 'Notifications are off for Nouri in your system settings, so reminders show only inside the app, '
        'on Today when you open it. If you would like them as notifications too, you can turn them on there any '
        'time.';
  }
  if (!notifications.schedulesAhead) {
    return 'Reminders show inside Nouri, and as a notification at their time while Nouri is open.';
  }
  return 'Reminders come as a notification at their time, and show on Today when you open Nouri. '
      'If notifications are off for Nouri in your system settings, they show only inside the app.';
}

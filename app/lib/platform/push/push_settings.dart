// What the app tells the push Worker (docs/design/push-worker.md sections 7,
// 8 and 11.3–11.4): the reminder settings in the Worker's shape, and the skip
// signals for a day. Pure functions over the engine's schedule
// (packages/engine/lib/src/reminders.dart), so the rules that need health
// data (the safety gate, start weeks, ignored-slot pauses, the emergency
// hold) are applied here, on the phone, and the Worker only ever sees their
// outcome: a lower budget, fewer slots, a pause date. Never a reason, a food
// or a number about the person (0003 part 6, 0012 section 2).
import 'dart:convert';

import 'package:engine/engine.dart';

/// Whether [schedule] is under the emergency hold (0003 part 2) or a rise in eating-disorder flags: nothing may be
/// sent to this device. The device then takes its subscription off the Worker (`PushClient.refresh` with `held`), so
/// no other device's settings can bring reminders back to it (review round 1), and any settings it still sends say
/// only "0 a day", the same as a person who chose 0 (never a pause date the Worker could tell apart from a chosen
/// one: review round 1).
bool pushHeld(ReminderSchedule schedule) => schedule.context.safetyPause || schedule.context.eatingFlagsRose;

/// The skip slot sent when the day is counted (two eating occasions; 0012 section 2).
const skipCounted = 'capture';

/// The skip slot sent for "Not today" (0012 section 3).
const skipAll = 'all';

String _date(DateTime d) => isoDate(d);

/// The Worker's `settings` for [schedule] on [today] in [timeZone] (an IANA name, from the browser).
///
/// - `budget`: the capture slots in force today ([ReminderSchedule.slotsOn]: the gate's cap of 1 and the start weeks'
///   cap applied), 0 before setup is finished, when the person chose 0, or under a hold ([pushHeld]; exactly what a
///   person who chose 0 sends, so the Worker cannot tell a hold from a choice). Nouri never raises it by itself: if
///   the app is not opened when the start weeks end, the Worker stays at 1 (design section 8).
/// - `slots`: those slots with their prompt minute and, for a slot paused after ignored prompts, its pause date.
/// - `pausedUntil`: a pause the person chose (a hold never changes it).
/// - `lastLog`: the last day with a log, or the start day ([ReminderSchedule.lastLogOnOrBefore]), so the Worker counts
///   silence as the engine does.
/// - `scheduled`: empty; the app has no user-scheduled reminders (review, plan, shop, cue) yet.
Map<String, Object?> pushSettingsFor(ReminderSchedule schedule, {required DateTime today, required String timeZone}) {
  final day = calendarDate(today);
  final settings = schedule.settings;
  final started = schedule.context.startedOn != null && !day.isBefore(schedule.context.startedOn!);
  final slots = started && settings.perDay > 0 && !pushHeld(schedule) ? schedule.slotsOn(day) : const <CaptureSlot>[];
  final pausedUntil = schedule.state.pausedUntil;
  final lastLog = schedule.lastLogOnOrBefore(day);
  return {
    'timeZone': timeZone,
    'budget': slots.length,
    'slots': {
      for (final slot in slots)
        slot.name: {
          'minute': settings.promptMinute(slot) % (24 * 60),
          'pausedUntil': switch (schedule.state.slot(slot).pausedUntil) {
            final until? when until.isAfter(day) => _date(until),
            _ => null,
          },
        },
    },
    'scheduled': const <Object>[],
    'quiet': {'start': settings.quietStart % (24 * 60), 'end': settings.quietEnd % (24 * 60)},
    'pausedUntil': pausedUntil != null && pausedUntil.isAfter(day) ? _date(pausedUntil) : null,
    'winBack': settings.winBack,
    'fewerDays': settings.fewerDays,
    'lastLog': lastLog == null ? null : _date(lastLog),
  };
}

/// A stable text form of a settings map, to tell whether it changed since it was last sent.
String settingsFingerprint(Map<String, Object?> settings) => jsonEncode(settings);

/// The skip signals [date] carries (design section 11.4): `capture` once the day is counted, a meal slot once that
/// meal is logged, `all` on "Not today". "Later", or any answer without a log, sends nothing: a slot skip counts as a
/// log on the Worker and would hide a real silence (review of B2).
Set<String> pushSkipsFor({required bool counted, required Set<CaptureSlot> mealsLogged, required bool notToday}) => {
  if (counted) skipCounted,
  for (final slot in CaptureSlot.values)
    if (mealsLogged.contains(slot)) slot.name,
  if (notToday) skipAll,
};

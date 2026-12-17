// No reminders in the person's own sleep window (rule `sleep-window-quiet`,
// docs/phases/phase-6b-conditions-design.md; other-and-model.md A3, B6, C;
// 0012 quiet hours). The windows come from the resolved adaptation
// (ReminderStyleDimension.quietWindows) and reach the reminder schedule as
// plain time windows (ReminderContext.extraQuiet): the reminder code never
// sees a condition. Safety messages are not reminders (reminders.dart), so
// nothing that matters is ever held; only ordinary reminders are.
import '../dimensions.dart' show QuietWindow;

/// Whether an ordinary reminder may go out at [minute] (minutes after
/// local midnight, taken modulo a day): false inside any of [windows],
/// windows crossing midnight included. A window whose start equals its end
/// covers nothing; an out-of-day window is ignored here (the resolver
/// refuses to build one).
bool reminderAllowedAt(int minute, Iterable<QuietWindow> windows) => !windows.any((w) => w.isValid && w.covers(minute));

/// [windows] as the plain (start, end) minute pairs that
/// ReminderContext.extraQuiet takes: valid windows only, without repeats,
/// in a fixed order. Empty in the family build (no approach is on).
List<(int, int)> extraQuietFrom(Iterable<QuietWindow> windows) {
  final byKey = {
    for (final w in windows)
      if (w.isValid && w.startMinute != w.endMinute) w.key: w,
  };
  final keys = byKey.keys.toList()..sort();
  return [for (final k in keys) (byKey[k]!.startMinute, byKey[k]!.endMinute)];
}

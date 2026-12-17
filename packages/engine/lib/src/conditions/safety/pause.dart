// The level-2 mental-health pause (0003 part 2.1: "pause all goals,
// reminders and win-back messages"). It starts on any mental-health
// finding at level 2 or 3, and stays until the person clears it. Nouri
// asks once, after 7 days, whether they got support (mood-anxiety.md
// "Safety": "ask once, later"; the 7 days are a design choice, grade C).
//
// Silence is not a signal (0003 part 2.3): the pause starts only from a
// finding, never from missing logs, and it never ends by itself.
import '../../dates.dart';
import 'urgency.dart';

/// Days before Nouri asks once whether the person got support (grade C).
const supportAskDays = 7;

/// A pause in force.
class SafetyPause {
  const SafetyPause({required this.since, required this.trigger, this.supportAskedOn});

  /// The calendar day the pause started.
  final DateTime since;

  /// The trigger of the finding that started it (for logs, never shown).
  final String trigger;

  /// When Nouri asked whether they got support (asked once).
  final DateTime? supportAskedOn;

  SafetyPause askedOn(DateTime on) => SafetyPause(since: since, trigger: trigger, supportAskedOn: calendarDate(on));

  Map<String, Object?> toJson() => {
    'since': isoDate(since),
    'trigger': trigger,
    if (supportAskedOn != null) 'supportAskedOn': isoDate(supportAskedOn!),
  };

  static SafetyPause fromJson(Map<String, Object?> json) => SafetyPause(
    since: parseIsoDate(json['since']! as String),
    trigger: json['trigger']! as String,
    supportAskedOn: json['supportAskedOn'] == null ? null : parseIsoDate(json['supportAskedOn']! as String),
  );

  @override
  bool operator ==(Object other) =>
      other is SafetyPause &&
      other.since == since &&
      other.trigger == trigger &&
      other.supportAskedOn == supportAskedOn;

  @override
  int get hashCode => Object.hash(since, trigger, supportAskedOn);
}

/// Whether [finding] starts the pause: a mental-health finding at level 2
/// or 3 (0003 part 2.1).
bool pauses(SafetyFinding finding) =>
    finding.ruleId == SafetyRuleIds.mentalHealth && finding.level.index >= Urgency.seeDoctorSoon.index;

/// The pause after [findings] on [today]. An existing [current] pause is
/// kept as it is (a new finding does not restart or end it). Without a
/// pausing finding, [current] is returned unchanged: nothing ends a pause
/// but the person: when they clear it
/// ("I've got support" or "I'm OK now"), the caller stores null.
SafetyPause? updatePause(SafetyPause? current, Iterable<SafetyFinding> findings, DateTime today) {
  if (current != null) return current;
  for (final finding in findings) {
    if (pauses(finding)) return SafetyPause(since: calendarDate(today), trigger: finding.trigger);
  }
  return null;
}

/// Non-safety reminders may be sent (the reminder schedule consults this).
bool remindersAllowed(SafetyPause? pause, DateTime today) => pause == null;

/// Goals may be shown and pursued.
bool goalsAllowed(SafetyPause? pause, DateTime today) => pause == null;

/// Win-back messages may be sent.
bool winBackAllowed(SafetyPause? pause, DateTime today) => pause == null;

/// Nouri should ask, once, whether the person got support: 7 days after the
/// pause started and not yet asked.
bool supportQuestionDue(SafetyPause? pause, DateTime today) {
  if (pause == null || pause.supportAskedOn != null) return false;
  return calendarDate(today).difference(pause.since).inDays >= supportAskDays;
}

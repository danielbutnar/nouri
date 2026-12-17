// The guard on the anxiety "worth checking" list (rule
// `possible-causes-hold-guard`, docs/phases/phase-6b-conditions-design.md).
// A person with health anxiety may choose to see level 0–1 possible causes
// that Nouri spotted from their logs only when they ask (README §3.3;
// reassurance seeking and threat reading keep anxiety going: wave2-evidence
// [Q20], [Q21], [Q23], C). The guard makes sure that choice can never hide
// anything that matters:
// - a symptom the person raised, and every level 2–3 finding, is shown at
//   once and cannot be held (0003 parts 1 and 2);
// - the number held is always visible (a count on Today, nothing hidden);
// - removing the preference (answer changed, approach off, consent
//   withdrawn) releases every held item at once, never drops one.
//
// No possible-causes path (0003 part 1 suggestions) exists in code yet, so
// nothing consumes this today; readiness says so.
import 'urgency.dart';

/// Where a possible cause came from.
enum PossibleCauseSource {
  /// Nouri noticed a pattern in the person's own logs.
  spottedFromLogs,

  /// The person raised a symptom themselves.
  raisedByPerson,
}

/// What to do with one possible cause.
enum PossibleCauseDelivery {
  /// Show it now.
  showNow,

  /// Keep it in the visible "worth checking" list until the person asks.
  holdInList,
}

/// The rule sources, for logs and tests.
const possibleCausesSources = [
  SafetySource(SafetyFiles.conditions, '§3.3 Possible causes', 'C'),
  SafetySource(SafetyFiles.wave2, '§2.5 [Q20], [Q21], [Q23]', 'C'),
  SafetySource(SafetyFiles.safety, 'parts 1, 2.3', 'C'),
];

/// How to deliver a possible cause at [level] from [source].
/// [holdOnRequest] is the person's "only when I ask" answer as the
/// resolved adaptation carries it (FeedbackDimension.possibleCausesOnRequest).
/// It is held only when all three hold: level 0 or 1, spotted from logs,
/// and the person chose "when I ask".
PossibleCauseDelivery deliveryFor({
  required Urgency level,
  required PossibleCauseSource source,
  required bool holdOnRequest,
}) {
  final holdable =
      holdOnRequest && level.index <= Urgency.askDoctor.index && source == PossibleCauseSource.spottedFromLogs;
  return holdable ? PossibleCauseDelivery.holdInList : PossibleCauseDelivery.showNow;
}

/// The same list is not repeated within a day, on request or on its own,
/// unless the person reported something new (conditions README §3.3
/// "Possible causes": "does not repeat the same list on request within a
/// day"; design choice C; [Q20], [Q21]: repeated reassurance keeps health
/// anxiety going). The held count stays visible all the time, and level
/// 2–3 findings are never in the list, so nothing that matters waits.
const listRepeatGap = Duration(days: 1);

/// Whether Nouri may bring the list up again at [now]. [lastShown] is when
/// it was last brought up (null: never).
bool mayRepeatList({required DateTime? lastShown, required DateTime now, required bool newReport}) {
  if (newReport || lastShown == null) return true;
  return now.difference(lastShown) >= listRepeatGap;
}

/// One possible cause. [id] names what it is about (an engine key, never
/// a condition name); [level] is its 0003 part 2 level.
class PossibleCause {
  const PossibleCause({required this.id, required this.level, required this.source});

  final String id;
  final Urgency level;
  final PossibleCauseSource source;

  @override
  bool operator ==(Object other) =>
      other is PossibleCause && other.id == id && other.level == level && other.source == source;

  @override
  int get hashCode => Object.hash(id, level, source);

  @override
  String toString() => 'PossibleCause($id, ${level.name}, ${source.name})';
}

/// The held "worth checking" list. Its count is always shown.
class WorthCheckingList {
  const WorthCheckingList([this.held = const []]);

  static const empty = WorthCheckingList();

  final List<PossibleCause> held;

  /// Always exposed, so nothing is hidden (a count on Today).
  int get heldCount => held.length;

  /// Takes in [cause]: the list after it, and the cause to show now (null
  /// when it was held).
  ({WorthCheckingList list, PossibleCause? showNow}) receive(PossibleCause cause, {required bool holdOnRequest}) {
    final delivery = deliveryFor(level: cause.level, source: cause.source, holdOnRequest: holdOnRequest);
    if (delivery == PossibleCauseDelivery.showNow) return (list: this, showNow: cause);
    return (list: WorthCheckingList([...held.where((c) => c != cause), cause]), showNow: null);
  }

  /// The list under the current preference: when [holdOnRequest] is false
  /// (answer changed, approach off, consent withdrawn), every held item is
  /// released to show at once and the list empties; nothing is dropped.
  /// Any item that could not be held under the guard is released too.
  ({WorthCheckingList list, List<PossibleCause> showNow}) settle({required bool holdOnRequest}) {
    final keep = <PossibleCause>[];
    final release = <PossibleCause>[];
    for (final cause in held) {
      final delivery = deliveryFor(level: cause.level, source: cause.source, holdOnRequest: holdOnRequest);
      (delivery == PossibleCauseDelivery.holdInList ? keep : release).add(cause);
    }
    return (list: WorthCheckingList(keep), showNow: release);
  }
}

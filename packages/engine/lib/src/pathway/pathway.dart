// The person's path (spine gaps SG-10, SG-14, SG-16, SG-28): one active
// step across every source, at most one queued, and a compact history of
// the steps climbed. Today, the review, lapse, reminders, the planner and
// the AI context read only this.
//
// Evidence (grades as the research files give them):
// - One keystone change at a time, then stack (research/behaviour/03 line
//   15 and S3, B/C; habits.md H S1, one reduction goal at a time, C).
// - Observe first: about 2 weeks of light logging before steps are
//   proposed (03 S8, C); an early if-then plan stays allowed (01 line 210,
//   A for implementation intentions on diet behaviour, 03 S1).
// - The person picks and can change or pause any step (03 S7, A for
//   autonomy support on motivation).
// - A record of steps climbed lets identity emerge from action (03 S12, C).
import '../dates.dart';
import 'eating_log.dart' show dayOf;
import '../models/plan.dart';
import '../plan.dart' show daysBetween;
import 'baseline.dart';
import 'gates.dart';
import 'goal.dart';
import 'ladder.dart';

/// The most days a week a default goal asks (03 S9: never above 6 of 7, so
/// missed days are expected). The person may still choose 7.
const stepGoalCap = 6;

/// Days of observing before steps are proposed (03 S8: 2 weeks; C).
const observeDays = 14;

/// Where the person is on the path.
enum PathStage {
  /// The first [observeDays]: Nouri learns how they eat. An early if-then
  /// plan is still allowed.
  observing,

  /// Observing is done and no step is active: the ladder is offered.
  choosing,

  /// A step is active.
  stepping,

  /// A hold (safety pause, low period, "no new goals") is on and no step
  /// is active: nothing new is offered.
  held,
}

/// The active step: what the person is doing now.
class ActiveStep {
  const ActiveStep({required this.step, required this.goal, required this.startedOn, this.cue, this.action});

  final StepCandidate step;

  /// This week's process goal for it.
  final ProcessGoal goal;
  final DateTime startedOn;

  /// The if-then plan, "When I [cue], I will [action]" (03 S1), when the
  /// person wrote one.
  final String? cue;
  final String? action;

  ActiveStep copyWith({ProcessGoal? goal, String? cue, String? action, DateTime? startedOn}) => ActiveStep(
    step: step,
    goal: goal ?? this.goal,
    startedOn: startedOn ?? this.startedOn,
    cue: cue ?? this.cue,
    action: action ?? this.action,
  );

  Map<String, Object?> toJson() => {
    'step': _candidateJson(step),
    'goal': goal.toJson(),
    'startedOn': isoDate(startedOn),
    'cue': ?cue,
    'action': ?action,
  };

  static ActiveStep fromJson(Map<String, Object?> json) => ActiveStep(
    step: _candidateFromJson((json['step'] as Map).cast()),
    goal: ProcessGoal.fromJson((json['goal'] as Map).cast()),
    startedOn: parseIsoDate(json['startedOn'] as String),
    cue: json['cue'] as String?,
    action: json['action'] as String?,
  );

  @override
  bool operator ==(Object other) =>
      other is ActiveStep &&
      other.step == step &&
      other.goal == goal &&
      other.startedOn == startedOn &&
      other.cue == cue &&
      other.action == action;

  @override
  int get hashCode => Object.hash(step, goal, startedOn, cue, action);
}

/// How a step ended.
enum StepEnd {
  /// It became easy and the person moved on (03 S2 graduation).
  climbed,

  /// The person chose another step instead.
  replaced,

  /// The person stopped it. Never shown as a failure.
  stopped,
}

/// One finished step, kept so climbed steps can be shown (03 S12).
class StepRecord {
  const StepRecord({
    required this.id,
    required this.source,
    required this.kind,
    required this.startedOn,
    required this.endedOn,
    required this.end,
  });

  final String id;
  final StepSource source;
  final String kind;
  final DateTime startedOn;
  final DateTime endedOn;
  final StepEnd end;

  /// Whole weeks it ran.
  int get weeks => daysBetween(startedOn, endedOn) ~/ 7;

  Map<String, Object?> toJson() => {
    'id': id,
    'source': source.name,
    'kind': kind,
    'startedOn': isoDate(startedOn),
    'endedOn': isoDate(endedOn),
    'end': end.name,
  };

  static StepRecord fromJson(Map<String, Object?> json) => StepRecord(
    id: json['id'] as String,
    source: StepSource.values.byName(json['source'] as String),
    kind: json['kind'] as String,
    startedOn: parseIsoDate(json['startedOn'] as String),
    endedOn: parseIsoDate(json['endedOn'] as String),
    end: StepEnd.values.byName(json['end'] as String),
  );

  @override
  bool operator ==(Object other) =>
      other is StepRecord &&
      other.id == id &&
      other.source == source &&
      other.kind == kind &&
      other.startedOn == startedOn &&
      other.endedOn == endedOn &&
      other.end == end;

  @override
  int get hashCode => Object.hash(id, source, kind, startedOn, endedOn, end);
}

/// Steps kept in the history (oldest dropped first). Enough for a year of
/// monthly steps; the history holds ids and dates only (0015 criterion 5).
const historyMax = 24;

/// Whether [next] asks more than [current]: a higher floor, a lower
/// ceiling, or a number where the goal was open.
bool isHarder(ProcessGoal current, ProcessGoal next) {
  if (next.open) return false;
  if (current.open) return true;
  if (current.atMost != next.atMost) return true;
  return current.atMost ? next.days! < current.days! : next.days! > current.days!;
}

/// What [Pathway.start] did.
sealed class StartOutcome {
  const StartOutcome();
}

/// The step started (or was queued, per [queued]).
class Started extends StartOutcome {
  const Started(this.pathway, {this.queued = false});

  final Pathway pathway;
  final bool queued;
}

/// Another step is active: the person chooses to replace it or queue the
/// new one (SG-16: "replace or queue", never two at once).
class NeedsChoice extends StartOutcome {
  const NeedsChoice(this.active, this.wanted);

  final ActiveStep active;
  final StepCandidate wanted;
}

/// A hold is on: nothing new starts (the reason is never shown as a label).
class HeldBack extends StartOutcome {
  const HeldBack(this.holds);

  final Set<Hold> holds;
}

/// The gates do not allow this step.
class NotAllowed extends StartOutcome {
  const NotAllowed();
}

/// How to start a step when another is active.
enum StartMode {
  /// Ask: [NeedsChoice] when one is active.
  ask,

  /// End the active step as replaced and start this one.
  replace,

  /// Keep the active step and queue this one (at most one queued; a newer
  /// queue replaces the older).
  queue,
}

/// The person's path. Immutable: every change returns a new one.
class Pathway {
  const Pathway({
    this.observingSince,
    this.goal = PathGoal.none,
    this.active,
    this.queued,
    this.pausedStep,
    this.history = const [],
    this.acceptedTimes = const {},
    this.cookingChosen,
    this.pausedOn,
  });

  static const empty = Pathway();

  /// The first day Nouri started learning how they eat; null until setup
  /// is done.
  final DateTime? observingSince;
  final PathGoal goal;

  /// The one active step.
  final ActiveStep? active;

  /// At most one step waiting.
  final StepCandidate? queued;

  /// A step the person paused; resuming restores it.
  final ActiveStep? pausedStep;

  /// When [pausedStep] was paused (resuming counts from the resume day, so
  /// a pause never counts as days not done).
  final DateTime? pausedOn;

  /// Finished steps, oldest first.
  final List<StepRecord> history;

  /// Meal times the person accepted from an offer (never set silently).
  final Map<MealSlot, String> acceptedTimes;

  /// Cooking evenings the person set on the stepper; wins over the
  /// baseline suggestion.
  final int? cookingChosen;

  /// Days observed, today included; 0 before setup.
  int daysObserved(DateTime today) => observingSince == null ? 0 : daysBetween(observingSince!, dayOf(today)) + 1;

  PathStage stage(DateTime today, PathGates gates) {
    if (active != null) return PathStage.stepping;
    if (!gates.mayStart) return PathStage.held;
    if (daysObserved(today) <= observeDays) return PathStage.observing;
    return PathStage.choosing;
  }

  /// Ids of steps climbed, active or queued: the ladder leaves them out.
  Set<String> get done => {
    for (final r in history)
      if (r.end == StepEnd.climbed) r.id,
    ?active?.step.id,
    ?queued?.id,
    ?pausedStep?.step.id,
  };

  /// Steps climbed.
  int get stepsClimbed => history.where((r) => r.end == StepEnd.climbed).length;

  /// Starts [candidate] on [today]. [goal] defaults to the candidate's
  /// target, never above 6 of 7 for a floor, and open under words-only (03
  /// S9 open goal; 0012 §1). The same step again only updates its plan and
  /// goal, even under a hold (holds block new steps, not changing a cue).
  StartOutcome start(
    StepCandidate candidate, {
    required PathGates gates,
    required DateTime today,
    ProcessGoal? goal,
    String? cue,
    String? action,
    StartMode mode = StartMode.ask,
  }) {
    if (!gates.allows(candidate)) return const NotAllowed();
    final current = active;
    // Under words-only a goal is never a number, whoever asks for one.
    final wanted = gates.wordsOnly ? const ProcessGoal.open() : goal;
    if (current != null && current.step.id == candidate.id) {
      // Changing the plan of the running step: a harder goal only when the
      // gates allow stretch (holds and slow paces block step-ups).
      final keepGoal = wanted == null || (!gates.mayStretchStep(current.step) && isHarder(current.goal, wanted));
      return Started(
        _copy(
          active: current.copyWith(goal: keepGoal ? null : wanted, cue: cue, action: action),
        ),
      );
    }
    if (!gates.mayStart) return HeldBack(gates.holds);
    // Regular meals before any other step (gaps S1): nothing else starts,
    // or replaces it, until it is climbed; queuing behind it is fine.
    if (gates.regularEatingFirst && candidate.id != regularMealsId && !regularMealsClimbed) {
      final queueingBehind = current?.step.id == regularMealsId && mode == StartMode.queue;
      if (!queueingBehind) return const NotAllowed();
    }
    final day = dayOf(today);
    final step = ActiveStep(
      step: candidate,
      goal: wanted ?? _defaultGoal(candidate, gates),
      startedOn: day,
      cue: cue,
      action: action,
    );
    if (current == null) {
      // A paused step that is not resumed is kept in the history as
      // replaced, never lost.
      final paused = pausedStep;
      return Started(
        _copy(
          active: step,
          queued: queued?.id == candidate.id ? null : queued,
          pausedStep: null,
          pausedOn: null,
          history: paused == null || paused.step.id == candidate.id ? null : _ended(paused, day, StepEnd.replaced),
        ),
      );
    }
    return switch (mode) {
      StartMode.ask => NeedsChoice(current, candidate),
      StartMode.replace => Started(
        _copy(
          active: step,
          queued: queued?.id == candidate.id ? null : queued,
          history: _ended(current, day, StepEnd.replaced),
        ),
      ),
      StartMode.queue => Started(_copy(queued: candidate), queued: true),
    };
  }

  /// Regular meals was climbed (gaps S1: then other steps may follow).
  bool get regularMealsClimbed => history.any((r) => r.id == regularMealsId && r.end == StepEnd.climbed);

  /// The active step ends as [end] on [today]; with none active, a paused
  /// step does (03 S7: the person can stop any step). A queued step is not
  /// started on its own: it is offered first (0012: always asked).
  Pathway end(DateTime today, StepEnd end) {
    final current = active ?? pausedStep;
    if (current == null) return this;
    return _copy(
      active: null,
      pausedStep: active == null ? null : pausedStep,
      pausedOn: active == null ? null : pausedOn,
      history: _ended(current, dayOf(today), end),
    );
  }

  /// The active step is put aside on [today]; nothing is marked against
  /// the person (0012 §3; 04 S3).
  Pathway pause(DateTime today) =>
      active == null ? this : _copy(active: null, pausedStep: active, pausedOn: dayOf(today));

  /// Restores a paused step on [today], unless a hold is on, the gates no
  /// longer allow it, or regular meals must come first. It counts from
  /// [today] again, so paused days never count as days not done; under
  /// words-only its goal comes back open.
  Pathway resume(PathGates gates, DateTime today) {
    final paused = pausedStep;
    if (paused == null || active != null || !gates.mayStart || !gates.allows(paused.step)) return this;
    if (gates.regularEatingFirst && paused.step.id != regularMealsId && !regularMealsClimbed) return this;
    return _copy(
      active: ActiveStep(
        step: paused.step,
        goal: gates.wordsOnly ? const ProcessGoal.open() : paused.goal,
        startedOn: dayOf(today),
        cue: paused.cue,
        action: paused.action,
      ),
      pausedStep: null,
      pausedOn: null,
    );
  }

  /// The path after a protection changed (0003: tighten, never loosen): an
  /// active or paused step the gates no longer allow ends as stopped (never
  /// shown as a failure), a queued one is dropped, and a goal that is no
  /// longer allowed (a number under words-only) becomes open. The app calls
  /// this whenever the gates change.
  Pathway reconciled(PathGates gates, DateTime today) {
    var next = this;
    final day = dayOf(today);
    if (next.active case final a? when !gates.allows(a.step)) next = next.end(day, StepEnd.stopped);
    if (next.active == null && next.pausedStep != null && !gates.allows(next.pausedStep!.step)) {
      next = next.end(day, StepEnd.stopped);
    }
    if (next.queued case final q? when !gates.allows(q)) next = next._copy(queued: null);
    if (gates.wordsOnly && next.active != null && !next.active!.goal.open) {
      next = next.withGoal(const ProcessGoal.open());
    }
    if (gates.wordsOnly && next.pausedStep != null && !next.pausedStep!.goal.open) {
      next = next._copy(pausedStep: next.pausedStep!.copyWith(goal: const ProcessGoal.open()));
    }
    return next;
  }

  /// The if-then plan (03 S1) of the active step, or with none active of
  /// the paused one, set to [cue] and [action]; both null clears it.
  /// Allowed under a hold: a plan is not a new step.
  Pathway withPlan({required String? cue, required String? action}) {
    ActiveStep planned(ActiveStep s) =>
        ActiveStep(step: s.step, goal: s.goal, startedOn: s.startedOn, cue: cue, action: action);
    if (active != null) return _copy(active: planned(active!));
    if (pausedStep != null) return _copy(pausedStep: planned(pausedStep!));
    return this;
  }

  /// The active step with a new weekly goal.
  Pathway withGoal(ProcessGoal goal) => active == null ? this : _copy(active: active!.copyWith(goal: goal));

  Pathway withPathGoal(PathGoal goal) => _copy(goal: goal);

  Pathway startObserving(DateTime today) => observingSince != null ? this : _copy(observingSince: dayOf(today));

  /// [times] accepted from an offer.
  Pathway acceptTimes(Map<MealSlot, String> times) => _copy(acceptedTimes: {...acceptedTimes, ...times});

  /// The cooking evenings the person set (0–7). While a cooking step is
  /// active its goal follows (one number, the person's; 0013 Q3). With
  /// [gates] that hold step-ups (a hold, a slow pace), a raise is refused.
  Pathway chooseCooking(int evenings, {PathGates? gates}) {
    if (evenings < 0 || evenings > 7) throw ArgumentError.value(evenings, 'evenings', 'Outside 0–7');
    // The running cooking step's goal is the number in force; else the
    // person's own.
    final stepGoal = active?.step.source == StepSource.planLoad && active?.step.kind == PlanStep.cooking.name
        ? active?.goal.days
        : null;
    final now = stepGoal ?? cookingChosen;
    if (gates != null && !gates.mayStretch && now != null && evenings > now) return this;
    final next = _copy(cookingChosen: evenings);
    final a = next.active;
    if (a != null && a.step.source == StepSource.planLoad && a.step.kind == PlanStep.cooking.name && !a.goal.open) {
      return next.withGoal(ProcessGoal.days(evenings.clamp(1, 7)));
    }
    return next;
  }

  /// Drops the queued step.
  Pathway dropQueued() => _copy(queued: null);

  List<StepRecord> _ended(ActiveStep step, DateTime day, StepEnd end) {
    final all = [
      ...history,
      StepRecord(
        id: step.step.id,
        source: step.step.source,
        kind: step.step.kind,
        startedOn: step.startedOn,
        endedOn: day,
        end: end,
      ),
    ];
    return all.length <= historyMax ? all : all.sublist(all.length - historyMax);
  }

  static ProcessGoal _defaultGoal(StepCandidate c, PathGates gates) {
    final t = c.targetDays;
    if (t == null || gates.wordsOnly) return const ProcessGoal.open();
    // A ceiling counts per week (phase 8 counts can be above 7).
    if (c.direction == StepDirection.reduce) return ProcessGoal.atMost(t < 0 ? 0 : t);
    return ProcessGoal.days(t.clamp(1, stepGoalCap));
  }

  static const _keep = Object();

  Pathway _copy({
    Object? observingSince = _keep,
    PathGoal? goal,
    Object? active = _keep,
    Object? queued = _keep,
    Object? pausedStep = _keep,
    List<StepRecord>? history,
    Map<MealSlot, String>? acceptedTimes,
    Object? cookingChosen = _keep,
    Object? pausedOn = _keep,
  }) => Pathway(
    observingSince: identical(observingSince, _keep) ? this.observingSince : observingSince as DateTime?,
    goal: goal ?? this.goal,
    active: identical(active, _keep) ? this.active : active as ActiveStep?,
    queued: identical(queued, _keep) ? this.queued : queued as StepCandidate?,
    pausedStep: identical(pausedStep, _keep) ? this.pausedStep : pausedStep as ActiveStep?,
    history: history ?? this.history,
    acceptedTimes: acceptedTimes ?? this.acceptedTimes,
    cookingChosen: identical(cookingChosen, _keep) ? this.cookingChosen : cookingChosen as int?,
    pausedOn: identical(pausedOn, _keep) ? this.pausedOn : pausedOn as DateTime?,
  );

  Map<String, Object?> toJson() => {
    'observingSince': ?(observingSince == null ? null : isoDate(observingSince!)),
    'goal': goal.toJson(),
    'active': ?active?.toJson(),
    'queued': ?(queued == null ? null : _candidateJson(queued!)),
    'pausedStep': ?pausedStep?.toJson(),
    'history': [for (final r in history) r.toJson()],
    'acceptedTimes': {for (final e in acceptedTimes.entries) e.key.name: e.value},
    'cookingChosen': ?cookingChosen,
    'pausedOn': ?(pausedOn == null ? null : isoDate(pausedOn!)),
  };

  /// Reads a path written by [toJson]. Throws a [FormatException] when it
  /// is malformed.
  static Pathway fromJson(Map<String, Object?> json) {
    try {
      return Pathway(
        observingSince: json['observingSince'] == null ? null : parseIsoDate(json['observingSince'] as String),
        goal: json['goal'] == null ? PathGoal.none : PathGoal.fromJson((json['goal'] as Map).cast()),
        active: json['active'] == null ? null : ActiveStep.fromJson((json['active'] as Map).cast()),
        queued: json['queued'] == null ? null : _candidateFromJson((json['queued'] as Map).cast()),
        pausedStep: json['pausedStep'] == null ? null : ActiveStep.fromJson((json['pausedStep'] as Map).cast()),
        history: [for (final r in (json['history'] as List?) ?? const []) StepRecord.fromJson((r as Map).cast())],
        acceptedTimes: {
          for (final e in ((json['acceptedTimes'] as Map?) ?? const {}).entries)
            MealSlot.values.byName(e.key as String): e.value as String,
        },
        cookingChosen: _inRange(json['cookingChosen'] as int?, 0, 7, 'cookingChosen'),
        pausedOn: json['pausedOn'] == null ? null : parseIsoDate(json['pausedOn'] as String),
      );
    } on TypeError catch (e) {
      throw FormatException('Malformed path: $e');
    } on ArgumentError catch (e) {
      throw FormatException('Invalid path: ${e.message}');
    }
  }

  static int? _inRange(int? value, int min, int max, String name) {
    if (value != null && (value < min || value > max)) throw FormatException('$name outside $min–$max', value);
    return value;
  }

  @override
  bool operator ==(Object other) =>
      other is Pathway &&
      other.observingSince == observingSince &&
      other.goal == goal &&
      other.active == active &&
      other.queued == queued &&
      other.pausedStep == pausedStep &&
      _sameList(other.history, history) &&
      _sameMap(other.acceptedTimes, acceptedTimes) &&
      other.cookingChosen == cookingChosen &&
      other.pausedOn == pausedOn;

  @override
  int get hashCode => Object.hash(
    observingSince,
    goal,
    active,
    queued,
    pausedStep,
    Object.hashAll(history),
    Object.hashAllUnordered(acceptedTimes.entries.map((e) => Object.hash(e.key, e.value))),
    cookingChosen,
    pausedOn,
  );
}

bool _sameList<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _sameMap<K, V>(Map<K, V> a, Map<K, V> b) =>
    a.length == b.length && a.entries.every((e) => b.containsKey(e.key) && b[e.key] == e.value);

Map<String, Object?> _candidateJson(StepCandidate c) => {
  'id': c.id,
  'source': c.source.name,
  'kind': c.kind,
  'direction': c.direction.name,
  'impact': c.impact,
  'ease': c.ease,
  'item': ?c.item?.name,
  'baselineDays': ?c.baselineDays,
  'targetDays': ?c.targetDays,
  if (c.stretch) 'stretch': true,
};

StepCandidate _candidateFromJson(Map<String, Object?> json) {
  final impact = (json['impact'] as num).toDouble();
  final ease = (json['ease'] as num).toDouble();
  if (impact < 0 || impact > 1 || ease < 0 || ease > 1) throw const FormatException('Impact or ease outside 0–1');
  return _candidate(json, impact, ease);
}

StepCandidate _candidate(Map<String, Object?> json, double impact, double ease) => StepCandidate(
  id: json['id'] as String,
  source: StepSource.values.byName(json['source'] as String),
  kind: json['kind'] as String,
  direction: StepDirection.values.byName(json['direction'] as String),
  impact: impact,
  ease: ease,
  item: json['item'] == null ? null : BaselineItem.values.byName(json['item'] as String),
  baselineDays: json['baselineDays'] as int?,
  targetDays: json['targetDays'] as int?,
  stretch: json['stretch'] == true,
);

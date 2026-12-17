// The person's cutting-down goal ("Cutting down"; 0015; research/behaviour/
// habits.md, "H" below; docs/phases/phase-8-habits-design.md "App"). The
// engine (packages/engine/lib/src/cut_down/) owns every number and rule:
// who gets which form, the first target, the taper, the offers, the
// red-flag levels and maintenance. This file stores what the person chose
// and tapped, and feeds the engine what the app knows.
//
// Evidence (grades as H gives them):
// - One active reduction goal at a time, at most one queued (H S1; C).
// - A count, a self-set weekly goal and weekly feedback against the
//   person's own baseline (H S1; B, adjacent).
// - Nouri never changes a goal by itself: the engine says when to offer,
//   the person decides (H S2; C).
// - The goal's if-then plan is the person's one habit plan (habitProvider;
//   H S1 "One plan at a time"); a second plan waits here, queued.
// - The cue reminder lives only in the reminders record (design E17).
//
// Stored: the goal, the queued kind, the counted events and caffeine taps,
// celebration days and the name day, "My doctor knows" (for the medicine
// classes it was given for), the one-tap medicine answer (never a medicine
// name; 0003 part 6: both are covered by the conditions-and-medicines
// consent, never stored without it and deleted with it, and asked again
// for each new caffeine goal), bedtime, why, the queued
// plan, the check-in answers (never the red-flag answers: asked, never
// stored), maintenance and a short history. Delete all and Export cover it
// with every other `nouri.*` record.
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/storage/records.dart';
import '../chat_me/safety_state.dart';
import '../conditions/approaches_state.dart';
import '../onboarding/profile_state.dart';
import '../reminders/reminders_state.dart';
import 'cut_down_flags.dart';

/// One caffeinated drink tapped on the card, on [date].
@immutable
class CaffeineTap {
  const CaffeineTap({required this.date, required this.drink});

  final DateTime date;
  final DrinkAt drink;
}

/// A withdrawal check-in: only the first answer is kept (H "Withdrawal-aware
/// messages"); the red-flag answers are asked and never stored.
@immutable
class CheckInRecord {
  const CheckInRecord({required this.date, required this.answer});

  final DateTime date;
  final HeadacheAnswer answer;
}

/// A weekly goal in force from [from] (one step of a counted goal).
@immutable
class GoalStep {
  const GoalStep({required this.from, required this.weekly});

  final DateTime from;
  final int weekly;
}

/// The plan the person made for a goal while another plan was running: it
/// waits here until they swap it in (H S1 "One plan at a time").
@immutable
class QueuedPlan {
  const QueuedPlan({required this.cue, required this.action});

  final String cue;
  final String action;
}

/// The active goal.
@immutable
class CutDownGoal {
  const CutDownGoal({
    required this.kind,
    required this.startedOn,
    this.words = '',
    this.mode = CutDownMode.reduce,
    this.usualPerWeek,
    this.steps = const [],
    this.end,
    this.fastFoodStep,
    this.baseline = const [],
    this.caffeineEnd,
    this.week = 0,
    this.quarterSteps = false,
    this.stopAll = false,
    this.stepOn,
    this.offerFrom,
    this.swap,
    this.environment,
    this.planIsGoal = false,
  });

  final CutDownKind kind;
  final DateTime startedOn;

  /// The person's own words: what they want to change, or for fast food
  /// what counts ("delivery", "the kebab place"; H "Less fast food").
  final String words;
  final CutDownMode mode;

  /// The usual count a week (sweets, sweet drinks, fast food).
  final int? usualPerWeek;

  /// The weekly goals so far, oldest first. Empty for an add-and-swap goal
  /// (no counted goal; H "Who gets what") and for "better order".
  final List<GoalStep> steps;
  final EndGoal? end;

  /// Fast food's ladder step (H "Less fast food" step 4).
  final FastFoodStep? fastFoodStep;

  /// Caffeine: the usual day's drinks and the person's end target.
  final List<DrinkAt> baseline;
  final CaffeineEndGoal? caffeineEnd;

  /// Caffeine: the taper week the person is on (0 = the baseline).
  final int week;
  final bool quarterSteps;

  /// Caffeine: the person chose to stop all at once (H step 7).
  final bool stopAll;

  /// The day the latest step down began (for the check-ins).
  final DateTime? stepOn;

  /// No next-step offer before this day ("Hold this step", "Go back").
  final DateTime? offerFrom;

  /// The swap and the environment idea the person picked (H S3, S5).
  final String? swap;
  final String? environment;

  /// The habit plan on Today was made for this goal.
  final bool planIsGoal;

  /// The weekly goal in force, or null.
  int? get weeklyGoal => steps.isEmpty ? null : steps.last.weekly;

  /// The weekly goal in force on [date].
  int? goalOn(DateTime date) {
    int? goal;
    for (final step in steps) {
      if (!step.from.isAfter(date)) goal = step.weekly;
    }
    return goal ?? (steps.isEmpty ? null : steps.first.weekly);
  }

  CutDownGoal copyWith({
    List<GoalStep>? steps,
    FastFoodStep? fastFoodStep,
    int? week,
    DateTime? stepOn,
    DateTime? Function()? offerFrom,
    bool? planIsGoal,
  }) => CutDownGoal(
    kind: kind,
    startedOn: startedOn,
    words: words,
    mode: mode,
    usualPerWeek: usualPerWeek,
    steps: steps ?? this.steps,
    end: end,
    fastFoodStep: fastFoodStep ?? this.fastFoodStep,
    baseline: baseline,
    caffeineEnd: caffeineEnd,
    week: week ?? this.week,
    quarterSteps: quarterSteps,
    stopAll: stopAll,
    stepOn: stepOn ?? this.stepOn,
    offerFrom: offerFrom == null ? this.offerFrom : offerFrom(),
    swap: swap,
    environment: environment,
    planIsGoal: planIsGoal ?? this.planIsGoal,
  );
}

/// After the end goal is reached (H S9): light contact, the person's
/// choice of keep counting, a weekly estimate (default) or stop tracking.
@immutable
class CutDownMaintenance {
  const CutDownMaintenance({
    required this.kind,
    required this.mode,
    required this.since,
    this.end,
    this.lastStep,
    this.usualPerWeek,
    this.baseline = const [],
    this.caffeineEnd,
    this.lastWeek = 0,
    this.quarterSteps = false,
    this.estimates = const {},
  });

  final CutDownKind kind;
  final MaintenanceMode mode;
  final DateTime since;

  /// The end goal reached (counted goals).
  final EndGoal? end;

  /// The last step's weekly goal, to restart at on drift (never the
  /// baseline; H S9).
  final int? lastStep;

  /// The person's usual count a week, kept so a restart's later steps are
  /// sized from it, not from the last step (H S2).
  final int? usualPerWeek;

  /// Caffeine: the usual day, the end target and the taper week reached, so
  /// drift is judged and a restart rebuilds the same plan (H S9).
  final List<DrinkAt> baseline;
  final CaffeineEndGoal? caffeineEnd;
  final int lastWeek;
  final bool quarterSteps;

  /// Weekly estimates by review day.
  final Map<DateTime, int> estimates;

  CutDownMaintenance withEstimate(DateTime day, int count) => CutDownMaintenance(
    kind: kind,
    mode: mode,
    since: since,
    end: end,
    lastStep: lastStep,
    usualPerWeek: usualPerWeek,
    baseline: baseline,
    caffeineEnd: caffeineEnd,
    lastWeek: lastWeek,
    quarterSteps: quarterSteps,
    estimates: {...estimates, day: count},
  );
}

/// One finished goal: kept so Nouri can say what was reached, never as a
/// score.
@immutable
class CutDownHistory {
  const CutDownHistory({required this.kind, required this.from, required this.to, required this.reached});

  final CutDownKind kind;
  final DateTime from;
  final DateTime to;
  final bool reached;
}

@immutable
class CutDownRecord {
  const CutDownRecord({
    this.goal,
    this.queued,
    this.events = const [],
    this.taps = const [],
    this.lostControlDays = const [],
    this.edits = const {},
    this.celebrations = const {},
    this.nameDay,
    this.doctorKnowsFor = const {},
    this.medicineAnswer,
    this.bedtimeMinute,
    this.why,
    this.queuedPlan,
    this.checkIns = const [],
    this.maintenance,
    this.history = const [],
  });

  final CutDownGoal? goal;

  /// The next goal, waiting (H S1: one active, at most one queued).
  final CutDownKind? queued;

  /// The active goal's counted taps.
  final List<CountedEvent> events;

  /// Caffeine drinks tapped.
  final List<CaffeineTap> taps;

  /// The day of each "lost control" tag, one entry per tag (two on one day
  /// are two tags), kept across goals for the 14-day rule (H "More fixed
  /// rules": ≥2 tags in 14 days).
  final List<DateTime> lostControlDays;

  /// Edits of a day's count (taps taken back), for over-precision (H "More
  /// fixed rules"; gaps S2).
  final Map<DateTime, int> edits;

  /// Celebration days, left out of the weekly comparison (H "Lapses").
  final Set<DateTime> celebrations;

  /// Whether [date] has any tap: counted, taken back (an edit), or a
  /// caffeine drink. A celebration is marked before the first one
  /// (celebrationMarkable).
  bool tappedOn(DateTime date) =>
      events.any((e) => e.date == date) || taps.any((t) => t.date == date) || (edits[date] ?? 0) > 0;
  final DateTime? nameDay;

  /// "My doctor knows" (H rows clozapine, lithium, theophylline), for the
  /// doctor-first classes it was tapped for: a medicine added later is not
  /// covered, and the plan waits again (safety review, phase 8 merge).
  final Set<MedicineClass> doctorKnowsFor;
  final CaffeineMedicineAnswer? medicineAnswer;

  /// Usual bedtime, asked once, optional (design: default 23:00).
  final int? bedtimeMinute;
  final CaffeineWhy? why;
  final QueuedPlan? queuedPlan;
  final List<CheckInRecord> checkIns;
  final CutDownMaintenance? maintenance;
  final List<CutDownHistory> history;

  int get bedtime => bedtimeMinute ?? defaultBedtimeMinute;

  CutDownRecord copyWith({
    CutDownGoal? Function()? goal,
    CutDownKind? Function()? queued,
    List<CountedEvent>? events,
    List<CaffeineTap>? taps,
    List<DateTime>? lostControlDays,
    Map<DateTime, int>? edits,
    Set<DateTime>? celebrations,
    DateTime? Function()? nameDay,
    Set<MedicineClass>? doctorKnowsFor,
    CaffeineMedicineAnswer? Function()? medicineAnswer,
    int? Function()? bedtimeMinute,
    CaffeineWhy? Function()? why,
    QueuedPlan? Function()? queuedPlan,
    List<CheckInRecord>? checkIns,
    CutDownMaintenance? Function()? maintenance,
    List<CutDownHistory>? history,
  }) => CutDownRecord(
    goal: goal == null ? this.goal : goal(),
    queued: queued == null ? this.queued : queued(),
    events: events ?? this.events,
    taps: taps ?? this.taps,
    lostControlDays: lostControlDays ?? this.lostControlDays,
    edits: edits ?? this.edits,
    celebrations: celebrations ?? this.celebrations,
    nameDay: nameDay == null ? this.nameDay : nameDay(),
    doctorKnowsFor: doctorKnowsFor ?? this.doctorKnowsFor,
    medicineAnswer: medicineAnswer == null ? this.medicineAnswer : medicineAnswer(),
    bedtimeMinute: bedtimeMinute == null ? this.bedtimeMinute : bedtimeMinute(),
    why: why == null ? this.why : why(),
    queuedPlan: queuedPlan == null ? this.queuedPlan : queuedPlan(),
    checkIns: checkIns ?? this.checkIns,
    maintenance: maintenance == null ? this.maintenance : maintenance(),
    history: history ?? this.history,
  );
}

// JSON forms. Dates are ISO calendar dates (isoDate).

Json _drinkJson(DrinkAt d) => {
  'drink': d.drink.name,
  'minute': d.minute,
  'size': d.size.name,
  'brew': d.brew.name,
  'volumeMl': ?d.volumeMl,
  'labelMgPer100Ml': ?d.labelMgPer100Ml,
  'labelMg': ?d.labelMg,
};

DrinkAt _drink(Json j) => DrinkAt(
  CaffeineDrink.values.byName(j['drink'] as String),
  minute: j['minute'] as int,
  size: CupSize.values.byName(j['size'] as String),
  brew: Brew.values.byName(j['brew'] as String),
  volumeMl: j['volumeMl'] as int?,
  labelMgPer100Ml: (j['labelMgPer100Ml'] as num?)?.toDouble(),
  labelMg: (j['labelMg'] as num?)?.toDouble(),
);

Json _endJson(EndGoal e) => {'point': e.point.name, 'weekly': e.weekly};

EndGoal _end(Json j) => switch (EndPoint.values.byName(j['point'] as String)) {
  EndPoint.oneADay => const EndGoal.oneADay(),
  EndPoint.aFewAWeek => const EndGoal.aFewAWeek(),
  EndPoint.onlyWhenOut => EndGoal.onlyWhenOut(j['weekly'] as int),
  EndPoint.none => const EndGoal.none(),
};

Json _caffeineEndJson(CaffeineEndGoal e) => {'goal': e.goal.name, 'mg': ?e.mgPerDay, 'cups': ?e.cupsPerDay};

CaffeineEndGoal _caffeineEnd(Json j) => switch (CaffeineGoal.values.byName(j['goal'] as String)) {
  CaffeineGoal.lessCaffeine => CaffeineEndGoal.lessCaffeine((j['mg'] as num).toDouble()),
  CaffeineGoal.lessCoffee => CaffeineEndGoal.lessCoffee(j['cups'] as int),
  CaffeineGoal.noneAfterLunch => const CaffeineEndGoal.noneAfterLunch(),
  CaffeineGoal.coffeeFree => const CaffeineEndGoal.coffeeFree(),
};

Json _goalJson(CutDownGoal g) => {
  'kind': g.kind.name,
  'startedOn': isoDate(g.startedOn),
  'words': g.words,
  'mode': g.mode.name,
  'usualPerWeek': ?g.usualPerWeek,
  'steps': [
    for (final s in g.steps) {'from': isoDate(s.from), 'weekly': s.weekly},
  ],
  if (g.end case final end?) 'end': _endJson(end),
  'fastFoodStep': ?g.fastFoodStep?.name,
  'baseline': [for (final d in g.baseline) _drinkJson(d)],
  if (g.caffeineEnd case final end?) 'caffeineEnd': _caffeineEndJson(end),
  'week': g.week,
  'quarterSteps': g.quarterSteps,
  'stopAll': g.stopAll,
  if (g.stepOn case final d?) 'stepOn': isoDate(d),
  if (g.offerFrom case final d?) 'offerFrom': isoDate(d),
  'swap': ?g.swap,
  'environment': ?g.environment,
  'planIsGoal': g.planIsGoal,
};

CutDownGoal _goal(Json j) => CutDownGoal(
  kind: CutDownKind.values.byName(j['kind'] as String),
  startedOn: parseIsoDate(j['startedOn'] as String),
  words: j['words'] as String? ?? '',
  mode: CutDownMode.values.byName(j['mode'] as String),
  usualPerWeek: j['usualPerWeek'] as int?,
  steps: _each(
    j['steps'],
    (s) => GoalStep(from: parseIsoDate((s as Json)['from'] as String), weekly: s['weekly'] as int),
  ),
  end: switch (j['end']) {
    final Json e => _end(e),
    _ => null,
  },
  fastFoodStep: switch (j['fastFoodStep']) {
    final String s => FastFoodStep.values.byName(s),
    _ => null,
  },
  baseline: _each(j['baseline'], (d) => _drink(d as Json)),
  caffeineEnd: switch (j['caffeineEnd']) {
    final Json e => _caffeineEnd(e),
    _ => null,
  },
  week: j['week'] as int? ?? 0,
  quarterSteps: j['quarterSteps'] as bool? ?? false,
  stopAll: j['stopAll'] as bool? ?? false,
  stepOn: switch (j['stepOn']) {
    final String s => parseIsoDate(s),
    _ => null,
  },
  offerFrom: switch (j['offerFrom']) {
    final String s => parseIsoDate(s),
    _ => null,
  },
  swap: j['swap'] as String?,
  environment: j['environment'] as String?,
  planIsGoal: j['planIsGoal'] as bool? ?? false,
);

Json _eventJson(CountedEvent e) => {
  'date': isoDate(e.date),
  'minute': e.minute,
  'count': e.count,
  'cues': [for (final c in e.cues) c.name],
  'lostControl': e.lostControl,
  'treatingLow': e.treatingLow,
};

CountedEvent _event(Json j) => CountedEvent(
  date: parseIsoDate(j['date'] as String),
  minute: j['minute'] as int,
  count: j['count'] as int,
  cues: {for (final c in _list(j['cues'])) ?_byName(CueChip.values, c)},
  lostControl: j['lostControl'] as bool? ?? false,
  treatingLow: j['treatingLow'] as bool? ?? false,
);

Map<String, int> _dateMapJson(Map<DateTime, int> map) => {for (final e in map.entries) isoDate(e.key): e.value};

Map<DateTime, int> _dateMap(Object? json) => {
  if (json case final Json map)
    for (final e in map.entries)
      if ((_tryRead(() => parseIsoDate(e.key)), e.value) case (final DateTime date, final int n)) date: n,
};

T? _byName<T extends Enum>(List<T> values, Object? name) => name is String ? values.asNameMap()[name] : null;

/// A stored list, or empty when missing or not a list: one odd field never
/// drops the whole record.
List<Object?> _list(Object? json) => json is List<Object?> ? json : const [];

/// The items of [json] that [read] can read; the rest are skipped.
List<T> _each<T>(Object? json, T Function(Object? item) read) => [
  for (final item in _list(json))
    if (_tryRead(() => read(item)) case final T value) value,
];

T? _tryRead<T>(T Function() read) {
  try {
    return read();
  } on Object {
    return null;
  }
}

/// Cutting down, version 1: `{"goal": {...} | null, "queued": "sweets",
/// "events": [...], "taps": [...], "celebrations": ["2026-12-25"], ...}`.
final cutDownRecord = RecordType<CutDownRecord>(
  key: 'cutDown',
  version: 1,
  encode: (r) => {
    'goal': r.goal == null ? null : _goalJson(r.goal!),
    'queued': r.queued?.name,
    'events': [for (final e in r.events) _eventJson(e)],
    'taps': [
      for (final t in r.taps) {'date': isoDate(t.date), 'drink': _drinkJson(t.drink)},
    ],
    'lostControlDays': [for (final d in r.lostControlDays) isoDate(d)],
    'edits': _dateMapJson(r.edits),
    'celebrations': [for (final d in r.celebrations.toList()..sort()) isoDate(d)],
    'nameDay': r.nameDay == null ? null : isoDate(r.nameDay!),
    'doctorKnowsFor': [for (final c in r.doctorKnowsFor) c.name],
    'medicineAnswer': r.medicineAnswer?.name,
    'bedtimeMinute': r.bedtimeMinute,
    'why': r.why?.name,
    'queuedPlan': r.queuedPlan == null ? null : {'cue': r.queuedPlan!.cue, 'action': r.queuedPlan!.action},
    'checkIns': [
      for (final c in r.checkIns) {'date': isoDate(c.date), 'answer': c.answer.name},
    ],
    'maintenance': switch (r.maintenance) {
      null => null,
      final m => {
        'kind': m.kind.name,
        'mode': m.mode.name,
        'since': isoDate(m.since),
        if (m.end case final end?) 'end': _endJson(end),
        'lastStep': m.lastStep,
        'usualPerWeek': ?m.usualPerWeek,
        'baseline': [for (final d in m.baseline) _drinkJson(d)],
        if (m.caffeineEnd case final end?) 'caffeineEnd': _caffeineEndJson(end),
        'lastWeek': m.lastWeek,
        'quarterSteps': m.quarterSteps,
        'estimates': _dateMapJson(m.estimates),
      },
    },
    'history': [
      for (final h in r.history)
        {'kind': h.kind.name, 'from': isoDate(h.from), 'to': isoDate(h.to), 'reached': h.reached},
    ],
  },
  decode: (data) => CutDownRecord(
    goal: switch (data['goal']) {
      final Json g => _tryRead(() => _goal(g)),
      _ => null,
    },
    queued: _byName(CutDownKind.values, data['queued']),
    events: _each(data['events'], (e) => _event(e as Json)),
    taps: _each(
      data['taps'],
      (t) => CaffeineTap(date: parseIsoDate((t as Json)['date'] as String), drink: _drink(t['drink'] as Json)),
    ),
    lostControlDays: _each(data['lostControlDays'], (d) => parseIsoDate(d as String)),
    edits: _dateMap(data['edits']),
    celebrations: {..._each(data['celebrations'], (d) => parseIsoDate(d as String))},
    nameDay: switch (data['nameDay']) {
      final String s => parseIsoDate(s),
      _ => null,
    },
    // An old "doctorKnows": true named no medicine: it is not carried over,
    // so the plan asks again (more protective).
    doctorKnowsFor: {
      for (final name in _each(data['doctorKnowsFor'], (n) => n as String)) ?_byName(MedicineClass.values, name),
    },
    medicineAnswer: _byName(CaffeineMedicineAnswer.values, data['medicineAnswer']),
    bedtimeMinute: data['bedtimeMinute'] as int?,
    why: _byName(CaffeineWhy.values, data['why']),
    queuedPlan: switch (data['queuedPlan']) {
      final Json p => QueuedPlan(cue: p['cue'] as String, action: p['action'] as String),
      _ => null,
    },
    checkIns: _each(
      data['checkIns'],
      (c) => CheckInRecord(
        date: parseIsoDate((c as Json)['date'] as String),
        answer: HeadacheAnswer.values.byName(c['answer'] as String),
      ),
    ),
    maintenance: switch (data['maintenance']) {
      final Json m => _tryRead(
        () => CutDownMaintenance(
          kind: CutDownKind.values.byName(m['kind'] as String),
          mode: MaintenanceMode.values.byName(m['mode'] as String),
          since: parseIsoDate(m['since'] as String),
          end: switch (m['end']) {
            final Json e => _end(e),
            _ => null,
          },
          lastStep: m['lastStep'] as int?,
          usualPerWeek: m['usualPerWeek'] as int?,
          baseline: _each(m['baseline'], (d) => _drink(d as Json)),
          caffeineEnd: switch (m['caffeineEnd']) {
            final Json e => _caffeineEnd(e),
            _ => null,
          },
          lastWeek: m['lastWeek'] as int? ?? 0,
          quarterSteps: m['quarterSteps'] as bool? ?? false,
          estimates: _dateMap(m['estimates']),
        ),
      ),
      _ => null,
    },
    history: _each(
      data['history'],
      (h) => CutDownHistory(
        kind: CutDownKind.values.byName((h as Json)['kind'] as String),
        from: parseIsoDate(h['from'] as String),
        to: parseIsoDate(h['to'] as String),
        reached: h['reached'] as bool,
      ),
    ),
  ),
);

final cutDownProvider = NotifierProvider<CutDownController, CutDownRecord>(CutDownController.new);

class CutDownController extends Notifier<CutDownRecord> with PersistedNotifier<CutDownRecord> {
  @override
  RecordType<CutDownRecord> get record => cutDownRecord;

  @override
  CutDownRecord build() {
    final stored = loadStored() ?? const CutDownRecord();
    // Medicine answers are kept only under the consent (0003 part 6).
    if (ref.read(profileProvider).consent.conditionsAndMedicines) return stored;
    return stored.copyWith(medicineAnswer: () => null, doctorKnowsFor: const {});
  }

  DateTime get _today => ref.read(currentDateProvider);

  int get _minute => minuteOfDay(ref.read(clockProvider)());

  /// Starts [goal]. Events from an earlier goal are not carried over. For a
  /// person who keeps the Orthodox fasts, Christmas, Easter and their name
  /// day are pre-filled as celebration days, which they can untick (H
  /// "Lapses"; fasts.dart).
  void start(CutDownGoal goal) {
    final profile = ref.read(profileProvider);
    final year = _today.year;
    final prefills = keepsOrthodoxFasts(profile.fasting)
        ? {
            ...celebrationPrefills(year, nameDay: state.nameDay),
            ...celebrationPrefills(year + 1, nameDay: state.nameDay),
          }
        : const <DateTime>{};
    // A goal of a kind this build hides counts as no goal, so a shown one
    // can start; the hidden one is ended in the history, never silently.
    final replaced = state.goal;
    state = state.copyWith(
      goal: () => goal,
      queued: () => state.queued == goal.kind ? null : state.queued,
      history: [
        ...state.history,
        if (replaced != null) CutDownHistory(kind: replaced.kind, from: replaced.startedOn, to: _today, reached: false),
      ],
      events: const [],
      maintenance: () => null,
      celebrations: {...state.celebrations, ...prefills},
    );
  }

  /// Queues [kind] behind the active goal (one at a time; H S1).
  void queue(CutDownKind? kind) => state = state.copyWith(queued: () => kind);

  /// Stops the goal. Its cue reminder goes with it; the habit plan stays
  /// (it is the person's, and they may keep it).
  void stop() {
    final goal = state.goal;
    if (goal != null) {
      state = state.copyWith(
        goal: () => null,
        history: [
          ...state.history,
          CutDownHistory(kind: goal.kind, from: goal.startedOn, to: _today, reached: false),
        ],
      );
    }
    if (state.maintenance != null) state = state.copyWith(maintenance: () => null);
    if (goal?.kind == CutDownKind.caffeine) forgetMedicineAnswers();
    ref.read(reminderRecordProvider.notifier).setCue(null);
  }

  /// One more (or, with [delta] −1, one fewer: an edit) on today's counter.
  void count(int delta) {
    final today = _today;
    if (delta > 0) {
      state = state.copyWith(
        events: [
          ...state.events,
          CountedEvent(date: today, minute: _minute, count: delta),
        ],
      );
      return;
    }
    final index = state.events.lastIndexWhere((e) => e.date == today && !e.treatingLow && e.count > 0);
    if (index < 0) return;
    state = state.copyWith(
      events: [...state.events]..removeAt(index),
      edits: {...state.edits, today: (state.edits[today] ?? 0) + 1},
    );
  }

  /// Tags today's latest tap: cue chips, "lost control", "treating a low".
  void tagLatest({Set<CueChip>? cues, bool? lostControl, bool? treatingLow}) {
    final today = _today;
    final index = state.events.lastIndexWhere((e) => e.date == today);
    if (index < 0) return;
    final e = state.events[index];
    final wasLostControl = e.lostControl;
    final tagged = CountedEvent(
      date: e.date,
      minute: e.minute,
      count: e.count,
      cues: cues ?? e.cues,
      lostControl: lostControl ?? e.lostControl,
      treatingLow: treatingLow ?? e.treatingLow,
    );
    state = state.copyWith(events: [...state.events]..[index] = tagged);
    // The chip on a tap is that tap's one tag: on adds it, off takes it back.
    if (lostControl == true && !wasLostControl) markLostControl();
    if (lostControl == false && wasLostControl) {
      final at = state.lostControlDays.lastIndexOf(today);
      if (at >= 0) state = state.copyWith(lostControlDays: [...state.lostControlDays]..removeAt(at));
    }
  }

  /// One "lost control" tag for today, from the lapse sheet or the counter
  /// (H "More fixed rules"). Each report is a tag, also a second one on the
  /// same day: ≥2 tags in 14 days pause counting, and merging same-day
  /// reports would loosen that rule (0003: tighten, never loosen).
  void markLostControl() {
    state = state.copyWith(lostControlDays: [...state.lostControlDays, _today]);
  }

  void tapDrink(DrinkAt drink) => state = state.copyWith(
    taps: [
      ...state.taps,
      CaffeineTap(date: _today, drink: drink),
    ],
  );

  /// Takes back today's latest tap.
  void untapDrink() {
    final index = state.taps.lastIndexWhere((t) => t.date == _today);
    if (index >= 0) state = state.copyWith(taps: [...state.taps]..removeAt(index));
  }

  /// Marks or unmarks [date] (default today) as a celebration day. Marking
  /// is in advance only (H "Lapses": a later day, or today before its first
  /// tap; celebrationMarkable); unmarking is always allowed.
  void toggleCelebration([DateTime? date]) {
    final day = date ?? _today;
    final days = {...state.celebrations};
    if (days.contains(day)) {
      days.remove(day);
    } else if (celebrationMarkable(date: day, today: _today, tappedOn: state.tappedOn(day))) {
      days.add(day);
    } else {
      return;
    }
    state = state.copyWith(celebrations: days);
  }

  void setNameDay(DateTime? date) => state = state.copyWith(nameDay: () => date);

  /// "My doctor knows", for the doctor-first medicines in force now: each
  /// typed one is stored by class ([typedDoctorFirstClasses]), and a
  /// one-tap "Yes" becomes "Yes, and my doctor knows". Neither covers a
  /// doctor-first medicine typed later, which makes the plan wait again
  /// (0003 part 6).
  void setDoctorKnows() {
    final typed = typedDoctorFirstClasses(ref.read(profileProvider));
    state = state.copyWith(
      doctorKnowsFor: {...state.doctorKnowsFor, ...typed},
      medicineAnswer: state.medicineAnswer == CaffeineMedicineAnswer.yes
          ? () => CaffeineMedicineAnswer.yesDoctorKnows
          : null,
    );
  }

  /// The one-tap medicine answer. Kept only under the conditions-and-
  /// medicines consent (0003 part 6): without it nothing is stored, and
  /// the plan keeps waiting.
  void setMedicineAnswer(CaffeineMedicineAnswer answer) {
    if (!ref.read(profileProvider).consent.conditionsAndMedicines) return;
    state = state.copyWith(medicineAnswer: () => answer);
  }

  /// Forgets the medicine answer and "My doctor knows": when the consent
  /// is withdrawn (0003 part 6), when a caffeine goal ends, and at the
  /// start of each new caffeine setup, so each goal asks again.
  void forgetMedicineAnswers() {
    if (state.medicineAnswer == null && state.doctorKnowsFor.isEmpty) return;
    state = state.copyWith(medicineAnswer: () => null, doctorKnowsFor: const {});
  }

  void setWhy(CaffeineWhy why) => state = state.copyWith(why: () => why);

  void setBedtime(int minute) => state = state.copyWith(bedtimeMinute: () => minute % (24 * 60));

  void setQueuedPlan(QueuedPlan? plan) => state = state.copyWith(queuedPlan: () => plan);

  /// Keeps the check-in's first answer. "Hard" and "very bad" pause the
  /// next-step offer for a week, as "Hold this step" does (H "Withdrawal-
  /// aware messages": hard pre-selects hold), whatever the person picks
  /// after; the offer comes back after the pause, never blocked for good.
  void recordCheckIn(HeadacheAnswer answer) {
    final today = _today;
    state = state.copyWith(
      checkIns: [
        ...state.checkIns,
        CheckInRecord(date: today, answer: answer),
      ],
    );
    if (answer == HeadacheAnswer.hard || answer == HeadacheAnswer.veryBad) {
      final pause = nextOfferFrom(today);
      _updateGoal(
        (g) => g.copyWith(offerFrom: () => g.offerFrom != null && g.offerFrom!.isAfter(pause) ? g.offerFrom : pause),
      );
    }
  }

  void _updateGoal(CutDownGoal Function(CutDownGoal goal) change) {
    final goal = state.goal;
    if (goal != null) state = state.copyWith(goal: () => change(goal));
  }

  /// "Hold this step": stay as long as needed, no penalty (H step 6; 04
  /// S4). The next-step offer waits a week.
  void hold() => _updateGoal((g) => g.copyWith(offerFrom: () => nextOfferFrom(_today)));

  /// "Go back one step" (H "Caffeine withdrawal headache"; S2 "make it
  /// easier"), never framed as failure. A counted goal goes one step up
  /// toward the usual, never above it (the engine's easierWeeklyTarget).
  /// Returns whether the goal changed; when it could not ease further, the
  /// step holds instead.
  bool goBackOneStep() {
    final today = _today;
    final goal = state.goal;
    if (goal == null) return false;
    final pause = nextOfferFrom(today);
    if (goal.kind == CutDownKind.caffeine) {
      final week = backOneStep(goal.week);
      _updateGoal((g) => g.copyWith(week: week, offerFrom: () => pause));
      return week != goal.week;
    }
    final current = goal.weeklyGoal;
    final easier = current == null
        ? null
        : easierWeeklyTarget(
            current: current,
            usualPerWeek: goal.usualPerWeek ?? current,
            fastFood: goal.kind == CutDownKind.fastFood,
          );
    _updateGoal(
      (g) => g.copyWith(
        steps: easier == null || easier == current ? null : [...g.steps, GoalStep(from: today, weekly: easier)],
        offerFrom: () => pause,
      ),
    );
    return easier != null && easier != current;
  }

  /// The next step, taken because the person agreed (H S2).
  void nextStep() {
    final today = _today;
    _updateGoal((g) {
      if (g.kind == CutDownKind.caffeine) {
        return g.copyWith(week: g.week + 1, stepOn: today, offerFrom: () => nextOfferFrom(today));
      }
      if (g.kind == CutDownKind.fastFood) {
        final next = nextFastFoodStep(g.fastFoodStep ?? FastFoodStep.oneFewer);
        if (next == null) return g;
        final ceiling = next == FastFoodStep.ownCeiling ? g.end?.weekly : null;
        return g.copyWith(
          fastFoodStep: next,
          steps: ceiling == null ? null : [...g.steps, GoalStep(from: today, weekly: ceiling)],
          stepOn: today,
          offerFrom: () => nextOfferFrom(today),
        );
      }
      final current = g.weeklyGoal;
      if (current == null || g.end == null) return g;
      final next = nextWeeklyTarget(current: current, usualPerWeek: g.usualPerWeek ?? current, end: g.end!);
      return g.copyWith(
        steps: [
          ...g.steps,
          GoalStep(from: today, weekly: next),
        ],
        stepOn: today,
        offerFrom: () => nextOfferFrom(today),
      );
    });
  }

  /// Fast food at week 4 without "one fewer": "better order when you go"
  /// (H "Less fast food" step 6).
  void betterOrder() => _updateGoal(
    (g) => g.copyWith(fastFoodStep: FastFoodStep.betterOrder, stepOn: _today, offerFrom: () => nextOfferFrom(_today)),
  );

  /// Reached: the goal moves to maintenance in [mode] (H S9); the slot opens
  /// for a queued goal.
  /// "Stop tracking" also removes the cue reminder: nothing is counted or
  /// asked any more (H S9: it can be dropped in one tap).
  void reach(MaintenanceMode mode) {
    final goal = state.goal;
    if (goal == null) return;
    if (mode == MaintenanceMode.stopTracking) ref.read(reminderRecordProvider.notifier).setCue(null);
    state = state.copyWith(
      goal: () => null,
      maintenance: () => CutDownMaintenance(
        kind: goal.kind,
        mode: mode,
        since: _today,
        end: goal.end,
        lastStep: goal.weeklyGoal,
        usualPerWeek: goal.usualPerWeek,
        baseline: goal.baseline,
        caffeineEnd: goal.caffeineEnd,
        lastWeek: goal.week,
        quarterSteps: goal.quarterSteps,
      ),
      history: [
        ...state.history,
        CutDownHistory(kind: goal.kind, from: goal.startedOn, to: _today, reached: true),
      ],
    );
    if (goal.kind == CutDownKind.caffeine) forgetMedicineAnswers();
  }

  /// "About how many this week?" in maintenance.
  void estimate(int count) {
    final m = state.maintenance;
    if (m == null) return;
    state = state.copyWith(maintenance: () => m.withEstimate(_today, count));
  }

  /// Drift: "restart at your last step", never at the baseline (H S9). A
  /// counted goal keeps the person's usual count, so later steps are sized
  /// from it; caffeine restarts on the taper week it reached.
  void restartAtLastStep() {
    final m = state.maintenance;
    if (m == null) return;
    final today = _today;
    final caffeine = m.kind == CutDownKind.caffeine;
    if (caffeine && m.caffeineEnd == null) return;
    if (!caffeine && m.lastStep == null) return;
    state = state.copyWith(
      maintenance: () => null,
      goal: () => CutDownGoal(
        kind: m.kind,
        startedOn: today,
        steps: [if (m.lastStep case final weekly? when !caffeine) GoalStep(from: today, weekly: weekly)],
        end: m.end,
        usualPerWeek: m.usualPerWeek ?? m.lastStep,
        baseline: m.baseline,
        caffeineEnd: m.caffeineEnd,
        week: m.lastWeek,
        quarterSteps: m.quarterSteps,
        stepOn: today,
      ),
      events: const [],
    );
  }
}

/// The pause trigger the goal reads while only the emergency hold is on
/// (never stored, never shown).
const emergencyHoldTrigger = 'emergency-hold';

/// What a goal of [kind] may be for this person (the engine's eligibility,
/// fed from the profile, the gates and what this record holds). The binge-
/// eating screen does not exist yet (bingeScreenProvider reads
/// `BingeScreen.notAvailable`).
///
/// Phase 4 and phase 6 feed it too: the stored part 2.1 safety pause
/// (safetyPauseRecordProvider), which typed chat, the emergency screen and
/// this goal's own lithium check-in start for real, pauses every kind until
/// the person says they are OK (safetyProvider.notifier.endPause); the
/// emergency hold (0003 part 2) pauses it too while the emergency screen is
/// open, even for a rule that starts no stored pause (the headache stop), so
/// the goal never counts behind that screen. The approaches' adaptation
/// (adaptationProvider: none in the family build) can only tighten it. "My
/// doctor knows" counts only when it covers every typed doctor-first class
/// in force now; the classes a one-tap "yes" stands for are covered only by
/// "Yes, and my doctor knows" (the engine reads the answer).
final cutDownAccessProvider = Provider.family<CutDownAccess, CutDownKind>((ref, kind) {
  final record = ref.watch(cutDownProvider);
  final profile = ref.watch(profileProvider);
  final doctorFirst = typedDoctorFirstClasses(profile);
  return CutDownAccess.of(
    profile: profile,
    gates: ref.watch(gatesProvider),
    kind: kind,
    bingeScreen: ref.watch(bingeScreenProvider),
    lostControlDates: record.lostControlDays,
    doctorKnows: doctorFirst.isNotEmpty && record.doctorKnowsFor.containsAll(doctorFirst),
    today: ref.watch(currentDateProvider),
    why: record.why,
    medicineAnswer: record.medicineAnswer,
    safetyPause:
        ref.watch(safetyPauseRecordProvider) ??
        (ref.watch(emergencyHoldProvider)
            ? SafetyPause(since: ref.watch(currentDateProvider), trigger: emergencyHoldTrigger)
            : null),
    adaptation: ref.watch(adaptationProvider),
  );
});

/// Whether mg of caffeine show for [kind]: numbers on, and no `noMg` row
/// (H "Progress feedback": occasion counts always show; mg, grams, kcal,
/// money and percentages hide).
final cutDownNumbersProvider = Provider.family<bool, CutDownKind>(
  (ref, kind) => ref.watch(cutDownAccessProvider(kind)).mgShown(numbersShown: ref.watch(numbersShownProvider)),
);

/// A goal (or a kept maintenance) that Today shows a card for. Without one,
/// Today is unchanged.
/// A goal of a kind this build does not show (made in a flagged build) is
/// kept, but not shown.
final hasCutDownGoalProvider = Provider<bool>((ref) {
  final record = ref.watch(cutDownProvider);
  final visible = ref.watch(visibleCutDownKindsProvider);
  final goal = record.goal;
  final kept = record.maintenance;
  return (goal != null && visible.contains(goal.kind)) ||
      (kept != null && kept.mode != MaintenanceMode.stopTracking && visible.contains(kept.kind));
});

/// The active goal, when this build shows its kind. A goal of a hidden kind
/// (made in a flagged build) is kept in the record but counts as no goal on
/// every screen.
final shownCutDownGoalProvider = Provider<CutDownGoal?>((ref) {
  final goal = ref.watch(cutDownProvider.select((r) => r.goal));
  return goal != null && ref.watch(visibleCutDownKindsProvider).contains(goal.kind) ? goal : null;
});

/// Where a counted goal stands this week, worked out by the engine.
@immutable
class CountProgress {
  const CountProgress({
    required this.today,
    required this.thisWeek,
    required this.weeklyGoal,
    required this.weeks,
    required this.advance,
    required this.ease,
    required this.reached,
    required this.betterOrder,
    required this.daysAtOrUnder,
    required this.insight,
    required this.lowSinceStep,
    required this.overPrecision,
    required this.special,
  });

  /// Counted today (lows excluded).
  final int today;

  /// Counted in the goal's current week, celebration days left out.
  final int thisWeek;
  final int? weeklyGoal;

  /// Full weeks, oldest first.
  final List<WeekResult> weeks;
  final bool advance;
  final bool ease;
  final bool reached;
  final bool betterOrder;

  /// Per-day goals only.
  final int? daysAtOrUnder;
  final CueInsight? insight;
  final bool lowSinceStep;
  final bool overPrecision;

  /// This week has 3 or more celebration days: shown, not judged.
  final bool special;
}

/// The engine's view of [goal] on [today] (H S1, S2, S9; progress.dart).
CountProgress countProgress({
  required CutDownGoal goal,
  required CutDownRecord record,
  required CutDownAccess access,
  required DateTime today,
}) {
  final counts = dailyCounts(record.events);
  final weeklyGoal = goal.weeklyGoal;
  final current = weekResult(
    start: goalWeekStart(startedOn: goal.startedOn, today: today),
    counts: counts,
    celebrations: record.celebrations,
    goal: weeklyGoal ?? 0,
  );
  final weeks = [
    for (final start in fullWeekStarts(startedOn: goal.startedOn, today: today))
      weekResult(start: start, counts: counts, celebrations: record.celebrations, goal: goal.goalOn(start) ?? 0),
  ];
  // Fast food's ladder rungs without a count ("plan a replacement night",
  // "better order") move only stepOn: each rung needs its own 3 full weeks
  // too (H S2), so the later of the two counts.
  final countedFrom = goal.steps.isEmpty ? goal.startedOn : goal.steps.last.from;
  final stepFrom = goal.kind == CutDownKind.fastFood && goal.stepOn != null && goal.stepOn!.isAfter(countedFrom)
      ? goal.stepOn!
      : countedFrom;
  final weeksOnStep = weeks.where((w) => !w.start.isBefore(stepFrom)).length;
  final low = access.notes.contains(CutDownNote.treatLowNeverCounts) && lowLoggedSince(record.events, stepFrom);
  final offerOpen = offerOpenOn(goal.offerFrom, today);
  final fastHolds = access.stepsHeld;
  final advanceMet =
      weeklyGoal != null &&
      advanceOffered(
        weeks: weeks,
        currentGoal: weeklyGoal,
        weeksOnStep: weeksOnStep,
        lowSinceStep: low,
        fastHoldsSteps: fastHolds,
      );
  final atEnd = weeklyGoal != null && goal.end != null && weeklyGoal <= goal.end!.weekly;
  final reached =
      goal.end != null &&
      weeklyGoal != null &&
      endReached(currentGoal: weeklyGoal, end: goal.end!, advanceMet: advanceMet);
  final fastFood = goal.kind == CutDownKind.fastFood;
  final betterOrder =
      fastFood &&
      goal.fastFoodStep == FastFoodStep.oneFewer &&
      betterOrderAtReview(weeks.where((w) => !w.start.isBefore(stepFrom)).toList());
  final lastStep = fastFood && nextFastFoodStep(goal.fastFoodStep ?? FastFoodStep.oneFewer) == null;
  return CountProgress(
    today: counts[today] ?? 0,
    thisWeek: current.count,
    weeklyGoal: weeklyGoal,
    weeks: weeks,
    advance: offerOpen && advanceMet && !atEnd && !lastStep,
    ease: offerOpen && weeklyGoal != null && easeOffered(weeks: weeks, currentGoal: weeklyGoal),
    reached: reached,
    betterOrder: offerOpen && betterOrder,
    daysAtOrUnder: weeklyGoal == null || goal.kind.unit == CountUnit.perWeek
        ? null
        : daysAtOrUnderThisMonth(
            counts: counts,
            weeklyGoal: weeklyGoal,
            startedOn: goal.startedOn,
            today: today,
            celebrations: record.celebrations,
          ),
    insight: cueInsight(events: record.events, startedOn: goal.startedOn, today: today),
    lowSinceStep: low,
    overPrecision: overPrecision(record.edits, today),
    special: current.special,
  );
}

/// Where a caffeine goal stands, worked out by the engine.
@immutable
class CaffeineProgress {
  const CaffeineProgress({
    required this.schedule,
    required this.plan,
    required this.todayDrinks,
    required this.nextOffered,
    required this.nextOverStep,
    required this.checkInDue,
    required this.reached,
    required this.limit,
    required this.rise,
  });

  final List<TaperWeek> schedule;

  /// This week's plan.
  final List<DrinkAt> plan;
  final List<DrinkAt> todayDrinks;
  final bool nextOffered;

  /// The next change is bigger than a step: hold is the default.
  final bool nextOverStep;
  final HeadacheCheckInDue? checkInDue;
  final bool reached;
  final CaffeineLimit? limit;

  /// A sudden rise today (rise warning, on an MAO inhibitor or a CYP1A2
  /// inhibitor).
  final bool rise;
}

/// Whether each full week from [from] met the caffeine [end] (null for a
/// special week), oldest first (caffeineWeekMet; H S9).
List<bool?> caffeineWeeksMet({
  required CaffeineEndGoal end,
  required DateTime from,
  required CutDownRecord record,
  required DateTime today,
}) => [
  for (final start in fullWeekStarts(startedOn: from, today: today))
    caffeineWeekMet(
      goal: end,
      start: start,
      days: {
        for (var d = 0; d < 7; d++)
          if (drinksOn(record.taps, addDays(start, d)) case final drinks when drinks.isNotEmpty)
            addDays(start, d): drinks,
      },
      celebrations: record.celebrations,
      bedtimeMinute: record.bedtime,
    ),
];

/// Whether a kept maintenance has drifted (H S9): two weekly estimates in a
/// row above the end goal; when counting is kept, two full weeks counted
/// above it (counts) or two weeks not meeting the caffeine target. Never
/// when counts are not allowed for the kind now ([counts]: the eating-
/// disorder gate may have changed since).
bool maintenanceDrift({
  required CutDownMaintenance maintenance,
  required CutDownRecord record,
  required bool counts,
  required DateTime today,
}) {
  final m = maintenance;
  if (!counts) return false;
  if (m.kind == CutDownKind.caffeine) {
    final end = m.caffeineEnd;
    return m.mode == MaintenanceMode.keepCounting &&
        end != null &&
        caffeineDriftOffered(caffeineWeeksMet(end: end, from: m.since, record: record, today: today));
  }
  final end = m.end;
  if (end == null || m.lastStep == null) return false;
  final weekly = switch (m.mode) {
    MaintenanceMode.weeklyEstimate => [for (final k in m.estimates.keys.toList()..sort()) m.estimates[k]!],
    MaintenanceMode.keepCounting => [
      for (final start in fullWeekStarts(startedOn: m.since, today: today))
        if (weekResult(start: start, counts: dailyCounts(record.events), celebrations: record.celebrations, goal: 0)
            case final week when !week.special)
          week.count,
    ],
    MaintenanceMode.stopTracking => const <int>[],
  };
  return driftOffered(weeklyEstimates: weekly, end: end);
}

/// The day's drinks on [date] from [taps].
List<DrinkAt> drinksOn(List<CaffeineTap> taps, DateTime date) => [
  for (final t in taps)
    if (t.date == date) t.drink,
];

/// The taper for [goal] under [access] (H "Goal structure"; caffeine.dart).
List<TaperWeek> taperOf(CutDownGoal goal, CutDownAccess access, int bedtime) => goal.stopAll || goal.caffeineEnd == null
    ? const []
    : taperFor(
        goal.baseline,
        goal.caffeineEnd!,
        limitMg: access.limit?.mgPerDay ?? adultDailyLimitMg,
        bedtimeMinute: bedtime,
        quarterSteps: goal.quarterSteps,
        energyDrinksFirst: access.has(CutDownFlag.energyDrinksFirst),
      );

/// Whether a headache reported on [today] is inside the withdrawal window
/// (headache.dart `inWithdrawalWindow`; research/behaviour/headache-check.md
/// L1, L2): a step was taken (the baseline week cuts nothing), and it is
/// within 2 days of it, or a headache was already reported on day 1 or 2
/// after it. A report first made outside the window never carries the next
/// one into it. Read before the new check-in is recorded.
bool caffeineWithdrawalWindow({required CutDownGoal goal, required CutDownRecord record, required DateTime today}) {
  final stepOn = goal.stepOn;
  return inWithdrawalWindow(
    stepTaken: stepOn != null,
    daysSinceLastStep: stepOn == null ? 0 : daysBetween(stepOn, today),
    earlierReportDays: stepOn == null
        ? const []
        : [
            for (final c in record.checkIns)
              if (!c.date.isBefore(stepOn) && c.answer.any) daysBetween(stepOn, c.date),
          ],
  );
}

/// The engine's view of a caffeine [goal] on [today].
CaffeineProgress caffeineProgress({
  required CutDownGoal goal,
  required CutDownRecord record,
  required CutDownAccess access,
  required DateTime today,
}) {
  final schedule = taperOf(goal, access, record.bedtime);
  final stepOn = goal.stepOn;
  final since = stepOn == null ? null : daysBetween(stepOn, today);
  final stepCheckIns = stepOn == null
      ? const <CheckInRecord>[]
      : record.checkIns.where((c) => !c.date.isBefore(stepOn));
  bool answeredOn(bool Function(int day) when) => stepCheckIns.any((c) => when(daysBetween(stepOn!, c.date)));
  final discomfort = stepCheckIns.any((c) => c.answer.any);
  final weeksMet = goal.caffeineEnd == null
      ? const <bool?>[]
      : caffeineWeeksMet(end: goal.caffeineEnd!, from: goal.startedOn, record: record, today: today);
  final reached = goal.caffeineEnd != null && caffeineReached(weeksMet);
  // A week on each step (and on the baseline) before the next is offered
  // (H "Goal structure" steps 3, 4: one change a week).
  final weekOn = caffeineStepReady(since: goal.stepOn ?? goal.startedOn, today: today);
  final offerOpen = weekOn && offerOpenOn(goal.offerFrom, today);
  final fixed = access.form == CutDownForm.fixedLimit;
  final waiting = access.form == CutDownForm.waitsForDoctor;
  final next = goal.week < schedule.length ? schedule[goal.week] : null;
  // Inside a long fast, or while an approach asks for no new goals, no new
  // step starts (which covers a fast's last week).
  final fastHolds = access.stepsHeld;
  // A paused goal (phase 6's safety pause) offers no next step either.
  final paused = access.form == CutDownForm.paused;
  final dayMg = <DateTime, double>{
    for (final day in suddenRiseDays(today))
      if (drinksOn(record.taps, day) case final drinks when drinks.isNotEmpty) day: dayCaffeine(drinks).mg,
  };
  return CaffeineProgress(
    schedule: schedule,
    plan: planForWeek(goal.baseline, schedule, goal.week),
    todayDrinks: drinksOn(record.taps, today),
    // A hard or very bad check-in paused the offer for a week
    // (recordCheckIn), as a hold does.
    nextOffered: !fixed && !waiting && !paused && !fastHolds && offerOpen && next != null && !reached,
    nextOverStep: next?.overStep ?? false,
    // A fixed limit (pregnancy, breastfeeding) has no steps: a headache
    // there is never tied to one (H pregnancy row).
    checkInDue: since == null || fixed
        ? null
        : headacheCheckInDue(
            daysSinceLastStep: since,
            answeredAfterStep: answeredOn((d) => d >= 1 && d <= 2),
            earlierDiscomfort: discomfort,
            answeredFollowUp: answeredOn((d) => d > headacheDaysAfterStep),
            goalReached: reached,
          ),
    reached: reached,
    limit: access.limit,
    rise: access.notes.contains(CutDownNote.riseWarning) && suddenRise(dayMg, today),
  );
}

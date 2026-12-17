// The spine in the app (phase 10; docs/phases/phase-10-spine.md): the
// eating log kept over time, the "Where you are now" answers, the path, and
// what follows from them (baseline, gates, ladder, plan hints, the mirror).
// Every rule is in the engine (packages/engine/lib/src/pathway/); this file
// only stores and wires.
//
// The eating log fills from Today's card without touching Today's code:
// [mirrorTodayInto] turns the day on the card into log rows, and the app
// root listens to Today and writes them (app.dart). Rows from other writers
// (a future counter tap, a recall) keep their own ids and are never
// overwritten by the card.
//
// Behaviour evidence: see each engine file. Data kept: 28 days of rows
// (spineWindowDays), no amounts, no photos (0015 criterion 5). Export and
// "Delete all my data" cover these records like every other (0003 part 6).
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/storage/records.dart';
import '../chat_me/safety_state.dart';
import '../conditions/approaches_state.dart';
import '../cut_down/cut_down_flags.dart';
import '../cut_down/cut_down_state.dart';
import '../onboarding/profile_state.dart';
import '../today_log/log_demo.dart';
import '../today_log/today_log_state.dart';

/// The eating log, version 1: `{"rows": [EatingEntry.toJson(), ...]}`.
final eatingLogRecord = RecordType<EatingLog>(
  key: 'eatingLog',
  version: 1,
  encode: (log) => {'rows': log.toJson()},
  decode: (data) => EatingLog.fromJson(data['rows']),
);

final eatingLogProvider = NotifierProvider<EatingLogController, EatingLog>(EatingLogController.new);

class EatingLogController extends Notifier<EatingLog> with PersistedNotifier<EatingLog> {
  @override
  RecordType<EatingLog> get record => eatingLogRecord;

  @override
  EatingLog build() => (loadStored() ?? EatingLog.empty).pruned(ref.watch(currentDateProvider));

  /// Writes [day] from Today's card: its rows replace the card's earlier
  /// rows for that date; other writers' rows stay. Nothing is stored when
  /// nothing changed.
  void mirrorToday(TodayState day) {
    final next = mirrorTodayInto(state, day).pruned(ref.read(currentDateProvider));
    if (next != state) state = next;
  }

  /// Adds one row from another writer (recall, a counter tap, a craving).
  void add(EatingEntry entry) => state = state.add(entry).pruned(ref.read(currentDateProvider));
}

/// The id prefix of rows that Today's card owns.
const todayRowPrefix = 'today:';

/// [log] with [day]'s card rows replaced by what the card holds now.
EatingLog mirrorTodayInto(EatingLog log, TodayState day) {
  final date = day.date;
  final prefix = '$todayRowPrefix${isoDate(date)}:';
  final rows = <EatingEntry>[
    if (day.breakfast case final m?) _meal(date, prefix, MealSlot.breakfast, m, EntrySource.usual),
    if (day.lunch case final m?) _meal(date, prefix, MealSlot.lunch, m, EntrySource.photo),
    if (day.dinner case final m?) _meal(date, prefix, MealSlot.dinner, m, EntrySource.cooking, origin: FoodOrigin.home),
    for (final (i, item) in day.extras.indexed) ?_extra(date, prefix, i, item),
  ];
  return EatingLog([
    for (final e in log.entries)
      if (!e.id.startsWith(prefix)) e,
    ...rows,
  ]);
}

int? _minute(String hhmm) {
  try {
    return minuteOf(hhmm);
  } on FormatException {
    return null;
  }
}

EatingEntry _meal(
  DateTime date,
  String prefix,
  MealSlot slot,
  LoggedMeal meal,
  EntrySource source, {
  FoodOrigin? origin,
}) => EatingEntry(
  id: '$prefix${slot.name}',
  date: date,
  // A time that cannot be read lands at the slot's plan time.
  minute: _minute(meal.time) ?? minuteOf(defaultMealTimes[slot]!),
  slot: slot,
  dishId: meal.dishId,
  label: meal.name,
  source: source,
  origin: origin,
);

/// The drink a small item is, read from its name (Today's items carry no
/// kind yet; "Cafea cu lapte" from the chat is a coffee). A plain reading,
/// no behaviour evidence; an item not recognised stays food.
DrinkKind? drinkOf(String name) {
  final words = name.toLowerCase().split(RegExp(r'[^a-zăâîșşțţ]+'));
  if (words.any((w) => w == 'cafea' || w == 'coffee' || w == 'espresso' || w == 'cappuccino')) return DrinkKind.coffee;
  if (words.any((w) => w == 'ceai' || w == 'tea')) return DrinkKind.tea;
  return null;
}

EatingEntry? _extra(DateTime date, String prefix, int index, LoggedItem item) {
  final minute = _minute(item.time);
  if (minute == null) return null;
  final drink = drinkOf(item.name);
  return EatingEntry(
    id: '${prefix}extra$index',
    date: date,
    minute: minute,
    slot: MealSlot.snack,
    kind: drink == null ? EntryKind.food : EntryKind.drink,
    drink: drink,
    label: item.name,
    source: EntrySource.quick,
  );
}

/// The mirror milestone ("What Nouri has noticed") the person last saw,
/// version 1: `{"seen": 14}`.
final mirrorSeenRecord = RecordType<int?>(
  key: 'mirrorSeen',
  version: 1,
  encode: (seen) => {'seen': ?seen},
  decode: (data) => data['seen'] as int?,
);

final mirrorSeenProvider = NotifierProvider<MirrorSeenController, int?>(MirrorSeenController.new);

class MirrorSeenController extends Notifier<int?> with PersistedNotifier<int?> {
  @override
  RecordType<int?> get record => mirrorSeenRecord;

  @override
  int? build() => loadStored();

  void seen(int milestone) => state = milestone;
}

/// The mirror due today, or null.
final mirrorProvider = Provider<Mirror?>((ref) {
  final since = ref.watch(pathwayProvider.select((p) => p.observingSince));
  if (since == null) return null;
  return mirrorDue(
    observingSince: since,
    today: ref.watch(currentDateProvider),
    baseline: ref.watch(baselineProvider),
    log: ref.watch(eatingLogProvider),
    gates: ref.watch(pathGatesProvider),
    seenMilestone: ref.watch(mirrorSeenProvider),
  );
});

/// The "Where you are now" answers, version 1 (BaselineAnswers.toJson), or
/// none: `{}`.
final baselineAnswersRecord = RecordType<BaselineAnswers?>(
  key: 'baselineAnswers',
  version: 1,
  encode: (a) => a?.toJson() ?? const {},
  decode: (data) => data.isEmpty ? null : BaselineAnswers.fromJson(data),
);

final baselineAnswersProvider = NotifierProvider<BaselineAnswersController, BaselineAnswers?>(
  BaselineAnswersController.new,
);

class BaselineAnswersController extends Notifier<BaselineAnswers?> with PersistedNotifier<BaselineAnswers?> {
  @override
  RecordType<BaselineAnswers?> get record => baselineAnswersRecord;

  @override
  BaselineAnswers? build() => loadStored();

  /// Saves [answers], keeping only the items this person is asked.
  void save(BaselineAnswers answers) => state = answers.only(ref.read(baselineItemsAskedProvider));

  void clear() => state = null;
}

/// The items the setup step asks this person (alcohol only for adults who
/// did not report the alcohol condition).
final baselineItemsAskedProvider = Provider<List<BaselineItem>>((ref) {
  final profile = ref.watch(profileProvider);
  final age = ref.watch(gatesProvider).ageGroup;
  return baselineItemsAsked(
    ageKnownAdult: age == AgeGroup.adult || age == AgeGroup.older,
    alcoholConditionReported: profile.conditions.contains(Condition.alcohol),
    noRestriction: ref.watch(pathGatesProvider).noRestriction,
  );
});

/// The path, version 1 (Pathway.toJson).
final pathwayRecord = RecordType<Pathway>(
  key: 'pathway',
  version: 1,
  encode: (p) => p.toJson(),
  decode: Pathway.fromJson,
);

final pathwayProvider = NotifierProvider<PathwayController, Pathway>(PathwayController.new);

class PathwayController extends Notifier<Pathway> with PersistedNotifier<Pathway> {
  @override
  RecordType<Pathway> get record => pathwayRecord;

  /// The stored path; until one is stored, observing starts on the day
  /// setup was finished. Whenever a protection changes, the path is
  /// reconciled with it (0003: a step the gates no longer allow ends), and
  /// that is saved at once so its end date stays the day it happened.
  @override
  Pathway build() {
    final stored = loadStored() ?? Pathway.empty;
    final done = ref.watch(profileProvider.select((p) => p.completedOn));
    final started = stored.observingSince == null && done != null ? stored.startObserving(done) : stored;
    final reconciled = started.reconciled(ref.watch(pathGatesProvider), ref.watch(currentDateProvider));
    if (reconciled != started) unawaited(ref.read(userRecordsProvider).save(record, reconciled));
    return reconciled;
  }

  void set(Pathway next) {
    if (next != state) state = next;
  }
}

/// The merged protections for the path (engine PathGates): 0003, the
/// safety pause, the merged condition dimensions, the binge screen and
/// phase 8's cut-down eligibility. A cut-down kind counts as an allowed
/// reduction step only when this build shows it and phase 8 offers it as a
/// stepped goal (full, swap-first or cups-only); add-and-swap, a fixed
/// limit, waiting for a doctor or paused are not reductions the path may
/// step.
final pathGatesProvider = Provider<PathGates>((ref) {
  final profile = ref.watch(profileProvider);
  final visible = {for (final k in ref.watch(visibleCutDownKindsProvider)) k.name: k};
  return PathGates.of(
    safety: ref.watch(gatesProvider),
    merged: ref.watch(adaptationProvider).dimensions,
    safetyPause: ref.watch(safetyPauseProvider),
    pregnantOrTrying: profile.asksPregnancy && profile.pregnancy != null && profile.pregnancy != Pregnancy.none,
    bingeScreenPositive: ref.watch(bingeScreenProvider) == BingeScreen.positive,
    cutDownAllowed: (name) {
      final kind = visible[name];
      if (kind == null) return false;
      return const {
        CutDownForm.full,
        CutDownForm.swapFirst,
        CutDownForm.cupsOnly,
      }.contains(ref.read(cutDownAccessProvider(kind)).form);
    },
  );
});

/// A phase 8 cut-down goal is running: it is the person's one change for
/// now, so the spine offers no second step (SG-16, one active change
/// across sources) until phase 8 starts its goals through the path.
final changeElsewhereProvider = Provider<bool>((ref) => ref.watch(hasCutDownGoalProvider));

/// Where the person is now.
/// Only the items this person is asked are estimated, and the cue map is
/// off under the gate (SG-8).
final baselineProvider = Provider<Baseline>(
  (ref) => Baseline.of(
    answers: ref.watch(baselineAnswersProvider),
    log: ref.watch(eatingLogProvider),
    today: ref.watch(currentDateProvider),
    allowed: ref.watch(baselineItemsAskedProvider),
    cueMap: !ref.watch(pathGatesProvider.select((g) => g.noRestriction)),
  ),
);

/// The ladder: what the person could do next, best first.
final ladderProvider = Provider<List<StepCandidate>>((ref) {
  final path = ref.watch(pathwayProvider);
  final gates = ref.watch(pathGatesProvider);
  return buildLadder(
    baseline: ref.watch(baselineProvider),
    goals: ref.watch(profileProvider.select((p) => p.goals)),
    gates: gates,
    done: path.done,
    stepsClimbed: path.stepsClimbed,
    regularMealsClimbed: path.regularMealsClimbed,
  );
});

/// What the planner should follow.
final planHintsProvider = Provider<PlanHints>(
  (ref) => planHints(
    baseline: ref.watch(baselineProvider),
    pathway: ref.watch(pathwayProvider),
    gates: ref.watch(pathGatesProvider),
  ),
);

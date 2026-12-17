// What the person tells Nouri about their days, besides the food itself:
// how a day went (good, OK, hard, and optional reasons), yesterday's meals
// as remembered, the food groups Nouri noticed in logged meals (for the
// one personal line after a log), how the current habit went, and the
// weekly review. Kept on this phone only (0009), for the last
// [keptDays] days ("store the least", 0015 criterion 5 and decision 7). The rules that read it are
// in the engine (behaviour.dart).
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/storage/records.dart';
import '../onboarding/profile_state.dart';
import '../reminders/reminders_state.dart';

/// Optional reasons after a day rating (research/behaviour/02 S10). Shown
/// only to the person; never shared and never turned into advice.
const dayReasons = ['stress', 'tired', 'busy', 'social', 'travel', 'unwell', 'rather not say'];

/// Situations after "More than planned?" (research/behaviour/04 S3):
/// situational attribution, never a judgement of the person. Not stored.
const lapseSituations = ['tired', 'stressed', 'with friends', 'celebration', 'bored', "don't know"];

/// One day's notes.
@immutable
class DayNote {
  const DayNote({this.rating, this.reasons = const {}, this.groups = const {}, this.recall = const {}, this.habit});

  final DayRating? rating;
  final Set<String> reasons;

  /// [observedGroups] in the meals logged that day.
  final Set<String> groups;

  /// Yesterday's meals as remembered, by slot (logged the day after).
  final Map<CaptureSlot, RecallAnswer> recall;
  final HabitTick? habit;

  bool get isEmpty => rating == null && reasons.isEmpty && groups.isEmpty && recall.isEmpty && habit == null;

  DayNote copyWith({
    DayRating? Function()? rating,
    Set<String>? reasons,
    Set<String>? groups,
    Map<CaptureSlot, RecallAnswer>? recall,
    HabitTick? Function()? habit,
  }) => DayNote(
    rating: rating == null ? this.rating : rating(),
    reasons: reasons ?? this.reasons,
    groups: groups ?? this.groups,
    recall: recall ?? this.recall,
    habit: habit == null ? this.habit : habit(),
  );

  Json toJson() => {
    if (rating case final r?) 'rating': r.name,
    if (reasons.isNotEmpty) 'reasons': reasons.toList(),
    if (groups.isNotEmpty) 'groups': groups.toList(),
    if (recall.isNotEmpty) 'recall': {for (final e in recall.entries) e.key.name: e.value.name},
    if (habit case final h?) 'habit': h.name,
  };

  static DayNote fromJson(Json json) => DayNote(
    rating: switch (json['rating']) {
      final String name => DayRating.values.byName(name),
      _ => null,
    },
    reasons: {for (final r in json['reasons'] as List<Object?>? ?? const []) r as String},
    groups: {for (final g in json['groups'] as List<Object?>? ?? const []) g as String},
    recall: {
      for (final e in (json['recall'] as Json? ?? const {}).entries)
        CaptureSlot.values.byName(e.key): RecallAnswer.values.byName(e.value as String),
    },
    habit: switch (json['habit']) {
      final String name => HabitTick.values.byName(name),
      _ => null,
    },
  );
}

@immutable
class DayNotes {
  const DayNotes({this.days = const {}, this.reviewedOn, this.nextWeek, this.easier = '', this.welcomedOn});

  final Map<DateTime, DayNote> days;

  /// When the weekly review was last answered or put away.
  final DateTime? reviewedOn;

  /// The answer to "Next week:" in the last review.
  final NextWeek? nextWeek;

  /// The person's own words for "What made it easier?" in the last review.
  final String easier;

  /// When the welcome-back card was last answered.
  final DateTime? welcomedOn;

  static const keptDays = 60;

  DayNote on(DateTime date) => days[date] ?? const DayNote();

  Map<DateTime, DayRating> get ratings => {for (final e in days.entries) e.key: ?e.value.rating};

  Map<DateTime, Set<String>> get groups => {
    for (final e in days.entries)
      if (e.value.groups.isNotEmpty) e.key: e.value.groups,
  };

  DayNotes copyWith({
    Map<DateTime, DayNote>? days,
    DateTime? reviewedOn,
    NextWeek? Function()? nextWeek,
    String? easier,
    DateTime? welcomedOn,
  }) => DayNotes(
    days: days ?? this.days,
    reviewedOn: reviewedOn ?? this.reviewedOn,
    nextWeek: nextWeek == null ? this.nextWeek : nextWeek(),
    easier: easier ?? this.easier,
    welcomedOn: welcomedOn ?? this.welcomedOn,
  );

  /// [note] on [date]; history older than [keptDays] before [today] drops.
  DayNotes withDay(DateTime date, DayNote note, DateTime today) {
    final from = addDays(today, -keptDays);
    return copyWith(
      days: {
        for (final e in days.entries)
          if (!e.key.isBefore(from) && e.key != date) e.key: e.value,
        if (!note.isEmpty) date: note,
      },
    );
  }
}

/// Day notes, version 1: `{"days": {"2026-12-16": {...}}, "reviewedOn":
/// "2026-12-20"?, "nextWeek": "same"?, "easier": "..."}`.
final dayNotesRecord = RecordType<DayNotes>(
  key: 'days',
  version: 1,
  encode: (n) => {
    'days': {for (final e in n.days.entries) isoDate(e.key): e.value.toJson()},
    if (n.reviewedOn case final d?) 'reviewedOn': isoDate(d),
    if (n.nextWeek case final w?) 'nextWeek': w.name,
    if (n.easier.isNotEmpty) 'easier': n.easier,
    if (n.welcomedOn case final d?) 'welcomedOn': isoDate(d),
  },
  decode: (data) => DayNotes(
    days: {for (final e in (data['days'] as Json).entries) parseIsoDate(e.key): DayNote.fromJson(e.value as Json)},
    reviewedOn: switch (data['reviewedOn']) {
      final String d => parseIsoDate(d),
      _ => null,
    },
    nextWeek: switch (data['nextWeek']) {
      final String w => NextWeek.values.byName(w),
      _ => null,
    },
    easier: data['easier'] as String? ?? '',
    welcomedOn: switch (data['welcomedOn']) {
      final String d => parseIsoDate(d),
      _ => null,
    },
  ),
);

final dayNotesProvider = NotifierProvider<DayNotesController, DayNotes>(DayNotesController.new);

class DayNotesController extends Notifier<DayNotes> with PersistedNotifier<DayNotes> {
  @override
  RecordType<DayNotes> get record => dayNotesRecord;

  @override
  DayNotes build() => loadStored() ?? const DayNotes();

  DateTime get _today => ref.read(currentDateProvider);

  void _update(DateTime date, DayNote Function(DayNote note) change) =>
      state = state.withDay(date, change(state.on(date)), _today);

  /// "How did today go?" One tap; tapping the chosen one again clears it.
  void rate(DayRating rating) {
    _update(_today, (n) => n.copyWith(rating: () => n.rating == rating ? null : rating));
  }

  void toggleReason(String reason) => _update(
    _today,
    (n) => n.copyWith(reasons: n.reasons.contains(reason) ? ({...n.reasons}..remove(reason)) : {...n.reasons, reason}),
  );

  /// The [observedGroups] of a meal just logged today.
  void noteGroups(Set<String> groups) {
    if (groups.isEmpty) return;
    _update(_today, (n) => n.copyWith(groups: {...n.groups, ...groups}));
  }

  void tickHabit(HabitTick tick) => _update(_today, (n) => n.copyWith(habit: () => n.habit == tick ? null : tick));

  /// Yesterday's meals as remembered. Their eating occasions go to the
  /// reminder history, so the day can count (a recall is a log too, 02 S3).
  void recallYesterday(Map<CaptureSlot, RecallAnswer> answers) {
    final yesterday = addDays(_today, -1);
    _update(yesterday, (n) => n.copyWith(recall: answers));
    ref.read(reminderRecordProvider.notifier).recalled(yesterday, recallOccasions(answers.values));
  }

  /// The welcome-back card was answered today.
  void welcomed() => state = state.copyWith(welcomedOn: _today);

  void review({NextWeek? nextWeek, String easier = ''}) =>
      state = state.copyWith(reviewedOn: _today, nextWeek: () => nextWeek ?? state.nextWeek, easier: easier.trim());
}

/// The seven days ending today on the ring, from the reminder history (the
/// one store of eating occasions per day) and "Not today" rest days.
final weekMarksProvider = Provider<List<DayMark>>((ref) {
  final stored = ref.watch(reminderRecordProvider.select((r) => r.state));
  return weekMarks(today: ref.watch(currentDateProvider), occasions: stored.occasions, restDays: stored.notToday);
});

/// Whether today is a rest day the person chose ("Not today"), as opposed
/// to a pause after the emergency screen.
final restDayProvider = Provider<bool>((ref) {
  final today = ref.watch(currentDateProvider);
  return ref.watch(reminderRecordProvider.select((r) => r.state.notToday.contains(today)));
});

/// The weekly review due now, if any.
final weeklyReviewProvider = Provider<WeeklyReview?>((ref) {
  final stored = ref.watch(reminderRecordProvider.select((r) => r.state));
  final notes = ref.watch(dayNotesProvider);
  final completed = ref.watch(profileProvider.select((p) => p.completedOn));
  // A break or a safety pause quiets the review too.
  final today = ref.watch(currentDateProvider);
  if (stored.pausedUntil case final until? when today.isBefore(until)) return null;
  if (ref.watch(reminderContextProvider).safetyPause) return null;
  return weeklyReview(
    now: ref.read(clockProvider)(),
    occasions: stored.occasions,
    restDays: stored.notToday,
    ratings: notes.ratings,
    startedOn: completed == null ? null : calendarDate(completed),
    answeredOn: notes.reviewedOn,
  );
});

/// Days since the last log when Today opens after a gap of [silenceDays] or
/// more (research/behaviour/01 S5: reward the return; 0012 §3: a warm
/// welcome, never a list of missed days). Null otherwise, during a pause,
/// and once answered today.
final welcomeBackProvider = Provider<int?>((ref) {
  final schedule = ref.watch(reminderScheduleProvider);
  final today = ref.watch(currentDateProvider);
  if (schedule.context.safetyPause) return null;
  if (schedule.state.pausedUntil case final until? when today.isBefore(until)) return null;
  if (ref.watch(dayNotesProvider.select((n) => n.welcomedOn)) == today) return null;
  final silent = schedule.daysSilent(today);
  return silent != null && silent >= silenceDays ? silent : null;
});

/// The eating-disorder or under-18 gate: no completeness wording (0012 §1).
final completenessGateProvider = Provider<bool>((ref) => ref.watch(reminderContextProvider).gated);

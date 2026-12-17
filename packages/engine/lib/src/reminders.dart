// Reminders, as decided in 0012 "Reminders, decided from the evidence"
// (2026-12-16). Pure and deterministic: the app passes the settings, what
// it knows about the person (the safety gate, a safety pause) and the stored
// [ReminderState]; this file says which reminder is due, which comes next,
// and how the state changes when a reminder is shown, answered or ignored.
//
// Every threshold here is a grade C design choice (0012), to be tuned on
// Nouri's own data:
// - 1 capture prompt a day by default; the person chooses 0 to 3.
// - Taper: Nouri never raises the number itself. It sends conditionally
//   (no capture prompt once the day is counted), pauses slots that are
//   ignored, and offers a step-down; going up is only ever offered.
// - Start weeks: in the first 2 weeks after setup at most 1 capture prompt
//   a day, whatever the person chose (0012 "Taper: 1 a day in weeks 1–2").
//   The evening slot is the one kept; the chosen number starts on day 15.
// - The day-completer: dinner time + 30 minutes, only if the day is not
//   counted (fewer than 2 eating occasions logged). Breakfast and lunch
//   slots follow the same rule.
// - Quiet hours 22:00-07:00 by default; a prompt that falls inside them is
//   dropped, not moved.
// - 5 ignored in a row at one slot pause it for 7 days; the next 5 ignored
//   pause it for 14 days and offer "move the time / switch it off / keep
//   it". Ignored = no log and no tap within 2 hours.
// - "Not today" pauses every non-safety prompt for the rest of the
//   calendar day. Used 4 or more times in 14 days, it leads to an offer to
//   make things easier.
// - Silence: from day 3 without a log, capture prompts stop and only the
//   win-back ladder runs (day 3; the evening before the next Monday or 1st
//   on or after day 7; day 14; day 30), then everything stops.
// - Step-down: 5 of 7 unprompted counted days for 3 weeks running offers
//   fewer reminders; step-up is offered only to restore what a step-down
//   took away, after 2 weeks under 3 counted days.
// - Safety cap (0003 parts 4 and 5): with the eating-disorder, compulsive
//   use or under-18 gate, at most 1 capture prompt a day (0 offered), and a
//   rise in eating-disorder flags after prompts pauses capture prompts. A
//   level 2 or 3 safety event pauses everything (0003 part 2.1).
//
// - Cue reminder (phase 8, H "Reminders"; 0012 section 1): one optional
//   reminder the person schedules for a habit plan, at a time and on the
//   weekdays they choose. It shares the daily budget: user-scheduled
//   outranks capture, so on a cue day the earliest capture slot in force
//   gives way and the day's total never passes the cap (1 under the gate
//   and in the start weeks, none at 0 a day). It keeps every other rule:
//   quiet hours, "Not today", the chosen and safety pauses, silence
//   (win-back only), a rise in eating-disorder flags, and its own pause
//   after ignored prompts. It still runs on counted days and on
//   [ReminderSettings.fewerDays] days: it is about the plan, not logging.
//   Phase 6's approaches see it as user-scheduled: it counts inside the
//   day's number ([ReminderSettings.perDay], which D4's offers set; the
//   cap in [ReminderContext.offerCap] limits offers only, never what is
//   planned from the person's own settings), D3's timing styles
//   never move it, an ignored cue is never re-sent (D3 noRepeats) and
//   quiet hours cover D3 neverLateAtNight. A safety pause (phase 6's
//   pause, or the emergency hold) plans no cue.
//
// Safety messages are not reminders: they sit outside this budget and are
// never produced here.
import 'dates.dart';
import 'plan.dart' show addDays;

/// A meal a capture prompt can follow.
enum CaptureSlot { breakfast, lunch, dinner }

/// The welcome-back ladder after a silence (0012 "Welcome-back day").
enum WinBackStep {
  /// Day 3: "Here's a 10-second way to log today".
  day3,

  /// The evening before the next Monday or 1st, on or after day 7.
  landmark,

  /// Day 14: a choice to ask less or pause.
  day14,

  /// Day 30: the last one; after it, nothing.
  day30,
}

/// Minutes after a meal time that its capture prompt comes (0012: "usual
/// dinner time + 30 minutes").
const promptDelayMinutes = 30;

/// A shown prompt counts as answered if the person logs or taps within this
/// window; otherwise it is ignored. Also how long a due prompt stays valid
/// (the push time-to-live of 0012: a dinner prompt never arrives at
/// breakfast).
const responseWindow = Duration(hours: 2);

/// Eating occasions that make a day count (0012, Turner-McGrievy 2019).
const countedOccasions = 2;

/// Most capture prompts a day by choice, and under the safety gate.
const maxRemindersPerDay = 3;
const gatedRemindersPerDay = 1;

/// The start weeks (0012 section 1, "Taper: 1 a day in weeks 1–2"): for
/// this many days from the day setup finished, at most
/// [startRemindersPerDay] capture prompt a day, even if the person chose
/// 2 or 3.
const startWeeksDays = 14;
const startRemindersPerDay = 1;

/// Ignored prompts in a row at one slot before it pauses.
const ignoredBeforePause = 5;

/// How long a slot pauses the first time, and every time after.
const firstPauseDays = 7;
const laterPauseDays = 14;

/// Days without a log after which capture prompts stop and win-back starts.
const silenceDays = 3;

/// "Not today" this many times within [notTodayWindowDays] offers an easier
/// plan.
const notTodayOfferUses = 4;
const notTodayWindowDays = 14;

/// Step-down: at least [stepDownDays] unprompted counted days in each of
/// the last [stepDownWeeks] weeks.
const stepDownDays = 5;
const stepDownWeeks = 3;

/// Step-up: fewer than [stepUpBelowDays] counted days in each of the last
/// [stepUpWeeks] weeks.
const stepUpBelowDays = 3;
const stepUpWeeks = 2;

/// An offer the person declined is not made again for this long.
const offerQuietDays = 21;

/// Days a stepped-down single prompt still runs: 4 a week (0012 levels:
/// "daily → 3–4 a week").
const fewerDaysWeekdays = {DateTime.monday, DateTime.wednesday, DateTime.friday, DateTime.sunday};

/// Default meal times, minutes after midnight. Dinner's window is 19:00–20:00
/// (0012), so its prompt is at 19:30.
const defaultMealMinutes = {CaptureSlot.breakfast: 8 * 60, CaptureSlot.lunch: 13 * 60, CaptureSlot.dinner: 19 * 60};

/// The latest meal time: its prompt, [promptDelayMinutes] later, is still
/// on the same day (23:29, prompt at 23:59).
const latestMealMinute = 24 * 60 - 1 - promptDelayMinutes;

const defaultQuietStart = 22 * 60;
const defaultQuietEnd = 7 * 60;

/// Minutes after midnight of a local clock time.
int minuteOfDay(DateTime now) {
  final local = now.isUtc ? now.toLocal() : now;
  return local.hour * 60 + local.minute;
}

/// "19:30" for 1170.
String clockText(int minute) {
  final m = minute % (24 * 60);
  return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}

/// A reminder the person schedules for their habit plan: when, and on which
/// weekdays ([DateTime.monday] to [DateTime.sunday]).
class CueReminder {
  const CueReminder({required this.minute, required this.weekdays});

  /// Minutes after local midnight.
  final int minute;
  final Set<int> weekdays;

  bool runsOn(DateTime date) => weekdays.contains(date.weekday);

  Map<String, Object?> toJson() => {
    'minute': minute,
    'weekdays': [
      for (var d = DateTime.monday; d <= DateTime.sunday; d++)
        if (weekdays.contains(d)) d,
    ],
  };

  factory CueReminder.fromJson(Map<String, Object?> json) => CueReminder(
    minute: (json['minute'] as int).clamp(0, 24 * 60 - 1),
    weekdays: {
      for (final d in json['weekdays'] as List<Object?>)
        if (d is int && d >= DateTime.monday && d <= DateTime.sunday) d,
    },
  );

  @override
  bool operator ==(Object other) =>
      other is CueReminder && minute == other.minute && _sameSet(weekdays, other.weekdays);

  @override
  int get hashCode => Object.hash(minute, Object.hashAllUnordered(weekdays));
}

/// What the person chose about reminders.
class ReminderSettings {
  const ReminderSettings({
    this.slots = const {CaptureSlot.dinner},
    this.mealMinutes = defaultMealMinutes,
    this.quietStart = defaultQuietStart,
    this.quietEnd = defaultQuietEnd,
    this.winBack = true,
    this.fewerDays = false,
    this.cue,
  });

  /// The capture slots for [count] prompts a day: dinner first, then lunch,
  /// then breakfast.
  static Set<CaptureSlot> slotsFor(int count) => switch (count.clamp(0, maxRemindersPerDay)) {
    0 => const {},
    1 => const {CaptureSlot.dinner},
    2 => const {CaptureSlot.lunch, CaptureSlot.dinner},
    _ => const {CaptureSlot.breakfast, CaptureSlot.lunch, CaptureSlot.dinner},
  };

  /// Capture slots in use; their number is the daily budget.
  final Set<CaptureSlot> slots;

  /// The person's usual meal times, minutes after midnight.
  final Map<CaptureSlot, int> mealMinutes;

  /// Quiet hours, minutes after midnight; they may wrap past midnight.
  final int quietStart;
  final int quietEnd;

  /// Welcome-back messages after a silence (their own off switch, 0012).
  final bool winBack;

  /// A step-down from 1 a day: the prompt runs on [fewerDaysWeekdays] only.
  final bool fewerDays;

  /// The person's cue reminder, if they set one. It uses the same daily
  /// budget as the capture prompts.
  final CueReminder? cue;

  int get perDay => slots.length;

  int mealMinute(CaptureSlot slot) => mealMinutes[slot] ?? defaultMealMinutes[slot]!;

  /// When [slot]'s prompt comes.
  int promptMinute(CaptureSlot slot) => mealMinute(slot) + promptDelayMinutes;

  bool isQuiet(int minute) => quietStart == quietEnd
      ? false
      : quietStart < quietEnd
      ? minute >= quietStart && minute < quietEnd
      : minute >= quietStart || minute < quietEnd;

  ReminderSettings copyWith({
    Set<CaptureSlot>? slots,
    Map<CaptureSlot, int>? mealMinutes,
    int? quietStart,
    int? quietEnd,
    bool? winBack,
    bool? fewerDays,
    CueReminder? Function()? cue,
  }) => ReminderSettings(
    slots: slots ?? this.slots,
    mealMinutes: mealMinutes ?? this.mealMinutes,
    quietStart: quietStart ?? this.quietStart,
    quietEnd: quietEnd ?? this.quietEnd,
    winBack: winBack ?? this.winBack,
    fewerDays: fewerDays ?? this.fewerDays,
    cue: cue == null ? this.cue : cue(),
  );

  /// [slot]'s meal moved to [minute], kept so that its prompt still falls on
  /// the same day (a 23:45 dinner would put its prompt after midnight, where
  /// it could never be due).
  ReminderSettings withMealMinute(CaptureSlot slot, int minute) =>
      copyWith(mealMinutes: {...mealMinutes, slot: minute.clamp(0, latestMealMinute)});

  Map<String, Object?> toJson() => {
    'slots': [
      for (final slot in CaptureSlot.values)
        if (slots.contains(slot)) slot.name,
    ],
    'mealMinutes': {for (final e in mealMinutes.entries) e.key.name: e.value},
    'quietStart': quietStart,
    'quietEnd': quietEnd,
    'winBack': winBack,
    'fewerDays': fewerDays,
    if (cue case final cue?) 'cue': cue.toJson(),
  };

  factory ReminderSettings.fromJson(Map<String, Object?> json) {
    final byName = CaptureSlot.values.asNameMap();
    return ReminderSettings(
      slots: {for (final name in json['slots'] as List<Object?>) ?byName[name]},
      mealMinutes: {
        ...defaultMealMinutes,
        for (final e in (json['mealMinutes'] as Map<String, Object?>).entries)
          ?byName[e.key]: (e.value as int).clamp(0, latestMealMinute),
      },
      quietStart: json['quietStart'] as int,
      quietEnd: json['quietEnd'] as int,
      winBack: json['winBack'] as bool,
      fewerDays: json['fewerDays'] as bool,
      cue: switch (json['cue']) {
        final Map<String, Object?> cue => CueReminder.fromJson(cue),
        _ => null,
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ReminderSettings &&
      _sameSet(slots, other.slots) &&
      CaptureSlot.values.every((s) => mealMinute(s) == other.mealMinute(s)) &&
      quietStart == other.quietStart &&
      quietEnd == other.quietEnd &&
      winBack == other.winBack &&
      fewerDays == other.fewerDays &&
      cue == other.cue;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(slots),
    Object.hashAll([for (final s in CaptureSlot.values) mealMinute(s)]),
    quietStart,
    quietEnd,
    winBack,
    fewerDays,
    cue,
  );
}

bool _sameSet<T>(Set<T> a, Set<T> b) => a.length == b.length && a.containsAll(b);

/// What the app knows about the person that changes reminders.
class ReminderContext {
  const ReminderContext({
    required this.startedOn,
    this.gated = false,
    this.safetyPause = false,
    this.eatingFlagsRose = false,
    this.offerCap,
    this.extraQuiet = const [],
  });

  /// The day reminders start (setup finished). Null: no reminders yet.
  final DateTime? startedOn;

  /// The eating-disorder, compulsive-use or under-18 gate (0012 section 1;
  /// 0003 parts 4 and 5): at most [gatedRemindersPerDay].
  final bool gated;

  /// A level 2 or 3 safety event (0003 part 2.1): every reminder and
  /// win-back message pauses.
  final bool safetyPause;

  /// Eating-disorder flags rose after prompts: capture prompts pause and the
  /// 0003 check-in opens (0012 section 1).
  final bool eatingFlagsRose;

  /// The most reminders a day Nouri may offer while an approach the person
  /// chose holds offers down (a low period: README §4 D4, mood table, C;
  /// 0015). No step-up offer goes above it, nor back from fewer days to
  /// every day. Null: no approach limits offers, and 0012 decides alone.
  /// It limits offers only: planning reads the person's own
  /// [ReminderSettings.perDay]. The person's own cue reminder is
  /// user-scheduled and counts inside that day's number, never on top of
  /// it: 1 a day (as a capped offer leaves it) with a cue set plans the cue
  /// alone (phase 6 D4; phase 8 "Plug-in to phase 6").
  final int? offerCap;

  /// More quiet windows, as (start, end) minutes after midnight, consulted
  /// with the settings' quiet hours: a prompt inside one is dropped, not
  /// moved. The start is inside a window and the end is not; a window may
  /// wrap past midnight; one whose start equals its end covers nothing.
  /// Plain time windows only (the person's own sleep window, phase 6b
  /// `sleep-window-quiet`); empty in the family build.
  final List<(int, int)> extraQuiet;

  /// Whether [minute] (taken modulo a day) is inside an [extraQuiet] window.
  bool extraQuietCovers(int minute) {
    final m = minute % (24 * 60);
    for (final (start, end) in extraQuiet) {
      if (start == end) continue;
      if (start < end ? m >= start && m < end : m >= start || m < end) return true;
    }
    return false;
  }
}

/// One reminder: when, and what for. A capture prompt has a [slot], a
/// win-back message a [winBack] step, and the person's cue reminder
/// ([isCue]) neither.
class Reminder {
  const Reminder.capture(this.date, this.minute, CaptureSlot this.slot) : winBack = null, isCue = false;
  const Reminder.winBack(this.date, this.minute, WinBackStep this.winBack) : slot = null, isCue = false;
  const Reminder.cue(this.date, this.minute) : slot = null, winBack = null, isCue = true;

  /// Calendar date (UTC midnight, as everywhere in the engine).
  final DateTime date;

  /// Minutes after local midnight.
  final int minute;
  final CaptureSlot? slot;
  final WinBackStep? winBack;

  /// The reminder the person scheduled for their habit plan.
  final bool isCue;

  bool get isCapture => slot != null;

  /// Stable name of what it is for: `dinner`, `winBack.day3`, `cue`.
  String get kind => isCue ? cueKind : slot?.name ?? 'winBack.${winBack!.name}';

  static const cueKind = 'cue';

  /// The local clock time it is due.
  DateTime get at => DateTime(date.year, date.month, date.day, minute ~/ 60, minute % 60);

  bool sameAs(Reminder other) => date == other.date && kind == other.kind;

  Map<String, Object?> toJson() => {'date': isoDate(date), 'minute': minute, 'kind': kind};

  factory Reminder.fromJson(Map<String, Object?> json) {
    final date = parseIsoDate(json['date'] as String);
    final minute = json['minute'] as int;
    final kind = json['kind'] as String;
    if (kind == cueKind) return Reminder.cue(date, minute);
    if (kind.startsWith('winBack.')) {
      return Reminder.winBack(date, minute, WinBackStep.values.byName(kind.substring('winBack.'.length)));
    }
    return Reminder.capture(date, minute, CaptureSlot.values.byName(kind));
  }

  @override
  bool operator ==(Object other) => other is Reminder && sameAs(other) && minute == other.minute;

  @override
  int get hashCode => Object.hash(date, kind, minute);

  @override
  String toString() => 'Reminder($kind, ${isoDate(date)} ${clockText(minute)})';
}

enum PromptOutcome { pending, answered, ignored }

/// A reminder the person was shown.
class ShownPrompt {
  const ShownPrompt({required this.reminder, required this.shownAt, this.outcome = PromptOutcome.pending});

  final Reminder reminder;

  /// Local time it was shown.
  final DateTime shownAt;
  final PromptOutcome outcome;

  ShownPrompt withOutcome(PromptOutcome outcome) => ShownPrompt(reminder: reminder, shownAt: shownAt, outcome: outcome);

  Map<String, Object?> toJson() => {
    'reminder': reminder.toJson(),
    'shownAt': shownAt.toIso8601String(),
    'outcome': outcome.name,
  };

  factory ShownPrompt.fromJson(Map<String, Object?> json) => ShownPrompt(
    reminder: Reminder.fromJson(json['reminder'] as Map<String, Object?>),
    shownAt: DateTime.parse(json['shownAt'] as String),
    outcome: PromptOutcome.values.byName(json['outcome'] as String),
  );
}

/// How one capture slot is doing.
class SlotRecord {
  const SlotRecord({this.ignoredInRow = 0, this.pauses = 0, this.pausedUntil, this.offerChange = false});

  final int ignoredInRow;

  /// Pauses since the slot was last answered.
  final int pauses;

  /// First date the slot runs again; null when it is not paused.
  final DateTime? pausedUntil;

  /// After the second pause: offer "move the time / switch it off / keep it".
  final bool offerChange;

  bool pausedOn(DateTime date) => pausedUntil != null && date.isBefore(pausedUntil!);

  Map<String, Object?> toJson() => {
    'ignoredInRow': ignoredInRow,
    'pauses': pauses,
    if (pausedUntil case final date?) 'pausedUntil': isoDate(date),
    'offerChange': offerChange,
  };

  factory SlotRecord.fromJson(Map<String, Object?> json) => SlotRecord(
    ignoredInRow: json['ignoredInRow'] as int,
    pauses: json['pauses'] as int,
    pausedUntil: switch (json['pausedUntil']) {
      final String text => parseIsoDate(text),
      _ => null,
    },
    offerChange: json['offerChange'] as bool,
  );
}

/// What Nouri remembers to schedule reminders: eating occasions per day,
/// the prompts it showed and how they went, each slot's pauses, "Not today"
/// days, and the offers.
class ReminderState {
  const ReminderState({
    this.occasions = const {},
    this.shown = const [],
    this.slots = const {},
    this.notToday = const {},
    this.pausedUntil,
    this.offerAnsweredOn,
    this.beforeStepDown,
    this.cue = const SlotRecord(),
  });

  /// Eating occasions logged per date (only dates with at least one).
  final Map<DateTime, int> occasions;

  /// Shown prompts, oldest first, for the last [keptDays] days.
  final List<ShownPrompt> shown;
  final Map<CaptureSlot, SlotRecord> slots;

  /// Dates the person chose "Not today".
  final Set<DateTime> notToday;

  /// Every non-safety reminder pauses until this date (a chosen pause).
  final DateTime? pausedUntil;

  /// When the person last answered (accepted or declined) a step-down,
  /// step-up or easier offer.
  final DateTime? offerAnsweredOn;

  /// The settings before an accepted step-down, for a step-up offer.
  final ReminderSettings? beforeStepDown;

  /// How the cue reminder is doing: ignored in a row, and its pauses. Kept
  /// apart from the capture slots, so an ignored cue never pauses one.
  final SlotRecord cue;

  /// How much history is kept.
  static const keptDays = 60;

  SlotRecord slot(CaptureSlot slot) => slots[slot] ?? const SlotRecord();

  bool counted(DateTime date) => (occasions[date] ?? 0) >= countedOccasions;

  ReminderState copyWith({
    Map<DateTime, int>? occasions,
    List<ShownPrompt>? shown,
    Map<CaptureSlot, SlotRecord>? slots,
    Set<DateTime>? notToday,
    DateTime? Function()? pausedUntil,
    DateTime? Function()? offerAnsweredOn,
    ReminderSettings? Function()? beforeStepDown,
    SlotRecord? cue,
  }) => ReminderState(
    occasions: occasions ?? this.occasions,
    shown: shown ?? this.shown,
    slots: slots ?? this.slots,
    notToday: notToday ?? this.notToday,
    pausedUntil: pausedUntil == null ? this.pausedUntil : pausedUntil(),
    offerAnsweredOn: offerAnsweredOn == null ? this.offerAnsweredOn : offerAnsweredOn(),
    beforeStepDown: beforeStepDown == null ? this.beforeStepDown : beforeStepDown(),
    cue: cue ?? this.cue,
  );

  /// Drops history older than [keptDays] before [today].
  ReminderState pruned(DateTime today) {
    final from = addDays(today, -keptDays);
    return copyWith(
      occasions: {
        for (final e in occasions.entries)
          if (!e.key.isBefore(from)) e.key: e.value,
      },
      shown: [
        for (final p in shown)
          if (!p.reminder.date.isBefore(from)) p,
      ],
      notToday: {
        for (final d in notToday)
          if (!d.isBefore(from)) d,
      },
    );
  }

  Map<String, Object?> toJson() => {
    'occasions': {for (final e in occasions.entries) isoDate(e.key): e.value},
    'shown': [for (final p in shown) p.toJson()],
    'slots': {for (final e in slots.entries) e.key.name: e.value.toJson()},
    'notToday': [for (final d in notToday) isoDate(d)],
    if (pausedUntil case final date?) 'pausedUntil': isoDate(date),
    if (offerAnsweredOn case final date?) 'offerAnsweredOn': isoDate(date),
    if (beforeStepDown case final settings?) 'beforeStepDown': settings.toJson(),
    'cue': cue.toJson(),
  };

  factory ReminderState.fromJson(Map<String, Object?> json) => ReminderState(
    occasions: {
      for (final e in (json['occasions'] as Map<String, Object?>).entries) parseIsoDate(e.key): e.value as int,
    },
    shown: [for (final p in json['shown'] as List<Object?>) ShownPrompt.fromJson(p as Map<String, Object?>)],
    slots: {
      for (final e in (json['slots'] as Map<String, Object?>).entries)
        CaptureSlot.values.byName(e.key): SlotRecord.fromJson(e.value as Map<String, Object?>),
    },
    notToday: {for (final d in json['notToday'] as List<Object?>) parseIsoDate(d as String)},
    pausedUntil: switch (json['pausedUntil']) {
      final String text => parseIsoDate(text),
      _ => null,
    },
    offerAnsweredOn: switch (json['offerAnsweredOn']) {
      final String text => parseIsoDate(text),
      _ => null,
    },
    beforeStepDown: switch (json['beforeStepDown']) {
      final Map<String, Object?> settings => ReminderSettings.fromJson(settings),
      _ => null,
    },
    cue: switch (json['cue']) {
      final Map<String, Object?> record => SlotRecord.fromJson(record),
      _ => const SlotRecord(),
    },
  );
}

/// An offer Nouri makes in the app, never by itself (0012 section 3).
enum ReminderOfferKind {
  /// "Not today" 4 or more times in 14 days: make it easier, or pause for a
  /// week. With nothing easier left, its settings are the current ones and
  /// only the pause is offered.
  easier,

  /// Back to the reminders a step-down took away.
  stepUp,

  /// Fewer reminders: the person is logging on their own.
  stepDown,
}

class ReminderOffer {
  const ReminderOffer(this.kind, this.settings);

  final ReminderOfferKind kind;

  /// The settings accepting it gives.
  final ReminderSettings settings;
}

/// The step-down from [settings]: one slot fewer (breakfast goes first, then
/// lunch), and from 1 a day to 4 days a week. Null at the lowest level.
ReminderSettings? steppedDown(ReminderSettings settings) {
  if (settings.perDay > 1) {
    final drop = CaptureSlot.values.firstWhere(settings.slots.contains);
    return settings.copyWith(slots: {...settings.slots}..remove(drop));
  }
  if (settings.perDay == 1 && !settings.fewerDays) return settings.copyWith(fewerDays: true);
  return null;
}

/// The schedule for one person: pure reads of [settings], [state] and
/// [context], plus the state changes the app records.
class ReminderSchedule {
  const ReminderSchedule({required this.settings, required this.state, required this.context});

  final ReminderSettings settings;
  final ReminderState state;
  final ReminderContext context;

  /// The capture slots in force: the person's, capped by the gate. Under the
  /// gate the evening slot is the one kept (the day-completer).
  List<CaptureSlot> get activeSlots {
    final chosen = [
      for (final slot in CaptureSlot.values)
        if (settings.slots.contains(slot)) slot,
    ];
    return context.gated && chosen.length > gatedRemindersPerDay ? [chosen.last] : chosen;
  }

  /// Whether [date] falls in the start weeks: the first [startWeeksDays]
  /// days from the day reminders started.
  bool inStartWeeks(DateTime date) {
    final start = context.startedOn;
    return start != null && !date.isBefore(start) && _daysBetween(start, date) < startWeeksDays;
  }

  /// The first day after the start weeks, when the number chosen applies in
  /// full. Null before reminders start.
  DateTime? get startWeeksEnd => switch (context.startedOn) {
    final start? => addDays(start, startWeeksDays),
    null => null,
  };

  /// Whether the start weeks hold the person to fewer prompts on [date]
  /// than they chose (the safety gate aside).
  bool startWeeksCap(DateTime date) => inStartWeeks(date) && activeSlots.length > startRemindersPerDay;

  /// The capture slots in force on [date]: [activeSlots], capped to
  /// [startRemindersPerDay] in the start weeks. The evening slot (the
  /// day-completer) is the one kept.
  List<CaptureSlot> slotsOn(DateTime date) {
    final slots = activeSlots;
    return startWeeksCap(date) ? slots.sublist(slots.length - startRemindersPerDay) : slots;
  }

  /// The last date on or before [date] with a log, else the start day.
  DateTime? lastLogOnOrBefore(DateTime date) {
    DateTime? last;
    for (final e in state.occasions.entries) {
      if (e.value > 0 && !e.key.isAfter(date) && (last == null || e.key.isAfter(last))) last = e.key;
    }
    final start = context.startedOn;
    if (start != null && (last == null || start.isAfter(last))) last = start;
    return last;
  }

  /// Whole days since the last log (0 on a day with a log). Null before
  /// reminders start.
  int? daysSilent(DateTime date) {
    final last = lastLogOnOrBefore(date);
    return last == null ? null : _daysBetween(last, date);
  }

  /// The win-back step due on [date], if any.
  WinBackStep? winBackStepOn(DateTime date) {
    final silent = daysSilent(date);
    if (silent == null) return null;
    if (silent == 3) return WinBackStep.day3;
    if (silent == 14) return WinBackStep.day14;
    if (silent == 30) return WinBackStep.day30;
    if (silent >= 7 && silent < 14 && _isLandmarkEve(date)) {
      // Only the first landmark eve on or after day 7.
      for (var s = 7; s < silent; s++) {
        if (_isLandmarkEve(addDays(date, s - silent))) return null;
      }
      return WinBackStep.landmark;
    }
    return null;
  }

  /// The cue reminder on [date], if one is set for that weekday and is
  /// neither in quiet hours nor paused after ignored prompts. The other
  /// rules are [plannedFor]'s.
  Reminder? _cueOn(DateTime date) {
    final cue = settings.cue;
    if (cue == null || !cue.runsOn(date) || state.cue.pausedOn(date)) return null;
    if (_quiet(cue.minute)) return null;
    return Reminder.cue(date, cue.minute);
  }

  /// The reminders planned for [date], in time order, given what is logged
  /// so far. A day that is already counted has no capture prompt left. The
  /// cue reminder, when planned, takes the place of the earliest capture
  /// slot, so the day's total stays within [slotsOn].
  List<Reminder> plannedFor(DateTime date) {
    final start = context.startedOn;
    if (start == null || date.isBefore(start)) return const [];
    if (context.safetyPause) return const [];
    if (state.pausedUntil case final until? when date.isBefore(until)) return const [];
    if (state.notToday.contains(date)) return const [];
    if (settings.perDay == 0) return const [];
    final silent = daysSilent(date)!;
    if (silent >= silenceDays) {
      final step = winBackStepOn(date);
      final minute = settings.promptMinute(CaptureSlot.dinner);
      if (step == null || !settings.winBack || _quiet(minute)) return const [];
      return [Reminder.winBack(date, minute, step)];
    }
    if (context.eatingFlagsRose) return const [];
    final cue = slotsOn(date).isEmpty ? null : _cueOn(date);
    final captures = (settings.fewerDays && !fewerDaysWeekdays.contains(date.weekday)) || state.counted(date)
        ? const <Reminder>[]
        : [
            for (final slot in slotsOn(date).skip(cue == null ? 0 : 1))
              if (!state.slot(slot).pausedOn(date) && !_quiet(settings.promptMinute(slot)))
                Reminder.capture(date, settings.promptMinute(slot), slot),
          ];
    if (cue == null) return captures;
    return [...captures, cue]..sort((a, b) => a.minute.compareTo(b.minute));
  }

  /// The settings' quiet hours or a [ReminderContext.extraQuiet] window.
  bool _quiet(int minute) => settings.isQuiet(minute % (24 * 60)) || context.extraQuietCovers(minute);

  bool _wasShown(Reminder reminder) => state.shown.any((p) => p.reminder.sameAs(reminder));

  /// The reminder to show at [now]: one already shown and still waiting
  /// for an answer within [responseWindow], else the latest one due within
  /// the last [responseWindow] that was not shown yet. Null when nothing is.
  Reminder? active(DateTime now) {
    final today = calendarDate(now);
    final planned = plannedFor(today);
    for (final prompt in state.shown.reversed) {
      if (prompt.outcome != PromptOutcome.pending || prompt.reminder.date != today) continue;
      if (now.difference(prompt.shownAt) >= responseWindow) continue;
      if (planned.any(prompt.reminder.sameAs)) return prompt.reminder;
    }
    final minute = minuteOfDay(now);
    Reminder? due;
    for (final reminder in planned) {
      if (reminder.minute <= minute && minute < reminder.minute + responseWindow.inMinutes && !_wasShown(reminder)) {
        due = reminder;
      }
    }
    return due;
  }

  /// The next reminder after [now], assuming nothing more is logged: what
  /// Me shows as "next reminder". Null when none is planned in the next
  /// [ReminderState.keptDays] days.
  Reminder? next(DateTime now) {
    final today = calendarDate(now);
    final minute = minuteOfDay(now);
    for (var k = 0; k <= ReminderState.keptDays; k++) {
      final date = addDays(today, k);
      for (final reminder in plannedFor(date)) {
        if (k == 0 && reminder.minute <= minute) continue;
        if (_wasShown(reminder)) continue;
        return reminder;
      }
    }
    return null;
  }

  /// "Not today" uses within [notTodayWindowDays] up to [today].
  int notTodayUses(DateTime today) =>
      state.notToday.where((d) => !d.isAfter(today) && _daysBetween(d, today) < notTodayWindowDays).length;

  /// Counted days in the 7 days ending [end]; with [unprompted], only those
  /// with no capture prompt shown.
  int countedDays(DateTime end, {bool unprompted = false}) {
    var n = 0;
    for (var k = 0; k < 7; k++) {
      final date = addDays(end, -k);
      if (!state.counted(date)) continue;
      if (unprompted && state.shown.any((p) => p.reminder.isCapture && p.reminder.date == date)) continue;
      n++;
    }
    return n;
  }

  /// The offer to show on [today], if any. Nothing for [offerQuietDays]
  /// after one was answered, and nothing during a safety pause.
  ReminderOffer? offer(DateTime today) {
    final start = context.startedOn;
    if (start == null || context.safetyPause) return null;
    if (state.offerAnsweredOn case final declined? when _daysBetween(declined, today) < offerQuietDays) return null;
    final yesterday = addDays(today, -1);
    // 0012: "a gentle offer to make the plan easier or pause it". At the
    // lowest level there is nothing easier, so only the pause is offered
    // ([ReminderOffer.settings] then equals [settings]).
    if (notTodayUses(today) >= notTodayOfferUses && settings.perDay > 0) {
      return ReminderOffer(ReminderOfferKind.easier, steppedDown(settings) ?? settings);
    }
    if (state.beforeStepDown case final before?
        when (context.offerCap == null || _withinCap(before)) &&
            _daysBetween(start, today) >= 7 * stepUpWeeks &&
            List.generate(
              stepUpWeeks,
              (w) => countedDays(addDays(yesterday, -7 * w)),
            ).every((n) => n < stepUpBelowDays)) {
      return ReminderOffer(ReminderOfferKind.stepUp, before);
    }
    // No step-down during a low period ("Not today" often).
    if (notTodayUses(today) >= notTodayOfferUses) return null;
    if (_daysBetween(start, today) < 7 * stepDownWeeks) return null;
    final weeksOnTheirOwn = List.generate(
      stepDownWeeks,
      (w) => countedDays(addDays(yesterday, -7 * w), unprompted: true),
    ).every((n) => n >= stepDownDays);
    final fewer = steppedDown(settings);
    if (weeksOnTheirOwn && fewer != null) return ReminderOffer(ReminderOfferKind.stepDown, fewer);
    return null;
  }

  /// Whether stepping back up to [before] stays within [ReminderContext.offerCap]:
  /// no more than the cap a day, and no more days than now. 0012's lowest
  /// step-down is 1 a day on fewer days, so going back to every day is a
  /// step-up too, which a low period does not offer (README §4 D4, mood
  /// table, grade C).
  bool _withinCap(ReminderSettings before) =>
      before.perDay <= context.offerCap! && (before.fewerDays || !settings.fewerDays);

  // State changes. Each returns the new state; the app stores it.

  /// [reminder] was shown at [now].
  ReminderState showed(Reminder reminder, DateTime now) {
    if (_wasShown(reminder)) return state;
    return state
        .copyWith(
          shown: [
            ...state.shown,
            ShownPrompt(reminder: reminder, shownAt: now),
          ],
        )
        .pruned(calendarDate(now));
  }

  /// The person tapped a reminder or logged at [now]: every prompt still
  /// waiting within its window is answered, and its slot starts afresh.
  ReminderState answered(DateTime now) {
    final slots = {...state.slots};
    var cue = state.cue;
    final shown = <ShownPrompt>[];
    for (final p in state.shown) {
      final waiting = p.outcome == PromptOutcome.pending && !now.isBefore(p.shownAt);
      if (waiting && now.difference(p.shownAt) < responseWindow) {
        if (p.reminder.slot case final slot?) slots[slot] = const SlotRecord();
        if (p.reminder.isCue) cue = const SlotRecord();
        shown.add(p.withOutcome(PromptOutcome.answered));
      } else {
        shown.add(p);
      }
    }
    return state.copyWith(shown: shown, slots: slots, cue: cue);
  }

  /// The person answered [reminder] itself at [now] (a button on its
  /// notification): as [answered], and that prompt counts as answered even
  /// when its 2 hours passed before the app heard of it (the device can
  /// post late, and a press while Nouri is closed is read only when it
  /// opens), or when it was already settled as ignored meanwhile. One not
  /// yet recorded as shown (Linux shows it while Nouri runs, which records
  /// nothing until the banner does) is recorded as shown at its time and
  /// answered, if it was due. Its slot (or the cue's record) starts afresh.
  ReminderState answeredPrompt(Reminder reminder, DateTime now) {
    if (now.isBefore(reminder.at)) return answered(now);
    final after = answered(now);
    final slots = {...after.slots};
    var changed = false;
    var found = false;
    final shown = <ShownPrompt>[];
    for (final p in after.shown) {
      if (!p.reminder.sameAs(reminder)) {
        shown.add(p);
        continue;
      }
      found = true;
      if (p.outcome != PromptOutcome.answered && !now.isBefore(p.shownAt)) {
        shown.add(p.withOutcome(PromptOutcome.answered));
        changed = true;
      } else {
        shown.add(p);
      }
    }
    if (!found && plannedFor(reminder.date).any(reminder.sameAs)) {
      shown.add(ShownPrompt(reminder: reminder, shownAt: reminder.at, outcome: PromptOutcome.answered));
      changed = true;
    }
    if (!changed) return after;
    if (reminder.slot case final slot?) slots[slot] = const SlotRecord();
    return after
        .copyWith(shown: shown, slots: slots, cue: reminder.isCue ? const SlotRecord() : null)
        .pruned(calendarDate(now));
  }

  /// [count] eating occasions are logged on [date] (the date's total) at
  /// [now]. A new log answers waiting prompts.
  ReminderState logged(DateTime date, int count, DateTime now) {
    final before = state.occasions[date] ?? 0;
    final occasions = {...state.occasions};
    if (count > 0) {
      occasions[date] = count;
    } else {
      occasions.remove(date);
    }
    final next = ReminderSchedule(
      settings: settings,
      state: state.copyWith(occasions: occasions),
      context: context,
    );
    return (count > before ? next.answered(now) : next.state).pruned(calendarDate(now));
  }

  /// Marks prompts whose window passed at [now] as ignored, and pauses a
  /// slot (or the cue reminder) after [ignoredBeforePause] in a row:
  /// [firstPauseDays] the first time, [laterPauseDays] after that, with the
  /// offer to change it.
  ReminderState settled(DateTime now) {
    final slots = {...state.slots};
    var cue = state.cue;
    var changed = false;
    final shown = <ShownPrompt>[];
    for (final p in state.shown) {
      if (p.outcome != PromptOutcome.pending || now.difference(p.shownAt) < responseWindow) {
        shown.add(p);
        continue;
      }
      changed = true;
      shown.add(p.withOutcome(PromptOutcome.ignored));
      if (p.reminder.isCue) cue = _ignoredOnce(cue, now);
      final slot = p.reminder.slot;
      if (slot == null) continue;
      slots[slot] = _ignoredOnce(slots[slot] ?? const SlotRecord(), now);
    }
    return changed ? state.copyWith(shown: shown, slots: slots, cue: cue) : state;
  }

  /// [record] after one more ignored prompt at [now].
  static SlotRecord _ignoredOnce(SlotRecord record, DateTime now) {
    final ignored = record.ignoredInRow + 1;
    if (ignored < ignoredBeforePause) {
      return SlotRecord(
        ignoredInRow: ignored,
        pauses: record.pauses,
        pausedUntil: record.pausedUntil,
        offerChange: record.offerChange,
      );
    }
    final pauses = record.pauses + 1;
    return SlotRecord(
      pauses: pauses,
      pausedUntil: addDays(calendarDate(now), pauses == 1 ? firstPauseDays : laterPauseDays),
      offerChange: pauses > 1,
    );
  }

  /// "Not today" on [date]: the rest of the day is quiet. A waiting prompt
  /// counts as answered (it was a tap); pressed on [reminder]'s
  /// notification, that prompt does as in [answeredPrompt].
  ReminderState notToday(DateTime date, DateTime now, {Reminder? reminder}) =>
      (reminder == null ? answered(now) : answeredPrompt(reminder, now))
          .copyWith(notToday: {...state.notToday, date})
          .pruned(date);

  /// "Not today" undone.
  ReminderState undoNotToday(DateTime date) => state.copyWith(notToday: {...state.notToday}..remove(date));

  /// [slot] runs again now, its count cleared.
  ReminderState resumed(CaptureSlot slot) => state.copyWith(slots: {...state.slots, slot: const SlotRecord()});

  /// The person keeps [slot] as it is after the change offer.
  ReminderState kept(CaptureSlot slot) {
    final r = state.slot(slot);
    return state.copyWith(
      slots: {
        ...state.slots,
        slot: SlotRecord(ignoredInRow: r.ignoredInRow, pauses: r.pauses, pausedUntil: r.pausedUntil),
      },
    );
  }

  /// The cue reminder runs again now, its count cleared.
  ReminderState resumedCue() => state.copyWith(cue: const SlotRecord());

  /// The person keeps the cue reminder as it is after the change offer.
  ReminderState keptCue() {
    final r = state.cue;
    return state.copyWith(
      cue: SlotRecord(ignoredInRow: r.ignoredInRow, pauses: r.pauses, pausedUntil: r.pausedUntil),
    );
  }

  /// Every non-safety reminder pauses for [days] from [today].
  ReminderState pausedFor(DateTime today, int days) => state.copyWith(pausedUntil: () => addDays(today, days));

  /// Ends a chosen pause.
  ReminderState unpaused() => state.copyWith(pausedUntil: () => null);

  /// An offer was declined on [today].
  ReminderState declined(DateTime today) => state.copyWith(offerAnsweredOn: () => today);

  /// A step-down (or an easier plan) was accepted on [today]: remember what
  /// to step back up to.
  ReminderState steppedDownFrom(ReminderSettings before, DateTime today) =>
      state.copyWith(beforeStepDown: () => before, offerAnsweredOn: () => today);

  /// A step-up was accepted on [today].
  ReminderState steppedUp(DateTime today) => state.copyWith(beforeStepDown: () => null, offerAnsweredOn: () => today);
}

int _daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

bool _isLandmarkEve(DateTime date) {
  final next = addDays(date, 1);
  return next.weekday == DateTime.monday || next.day == 1;
}

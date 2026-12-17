// Where the person is now (spine gaps SG-2, SG-4, SG-7, SG-8): the optional
// "Where you are now" setup answers, then the values the eating log shows,
// which take over once logging covers enough days. The planner, the main
// meal slot, breakfasts and phase 8's cut-down baselines all read this, so
// nothing is asked twice.
//
// Evidence (grades as the research files give them):
// - Assess current habits before proposing changes: frequency questions with
//   picture tiles for the past 7 days, plus when and where chips, at most 3
//   minutes and skippable (research/behaviour/03 S8; C for COM-B matching,
//   B for tailoring in general). Then 2 weeks of light logging build the
//   cue map (03 S8; 03 S11 B qualified).
// - Days a week only, never amounts: the 0003 part 4.1 rule for the
//   eating-disorder gate, applied to everyone because days are all the
//   spine needs (0015 criterion 5, store the least).
// - Light logging misses things (02 S1, "enough, not everything"), so a
//   logged count is a floor: it can raise an answer, never lower it. With
//   no answer it stands on its own once logging covers most days; when it
//   shows fewer than an answer, the person is asked which is closer. The
//   coverage threshold (10 of 14 days) is a design choice, grade C.
// - Meal times are learned from 4 or more logs and offered, never applied
//   silently (0012 §2 timing; 0013 Q12; 02 S7, C-B). The 30-minute change
//   before an offer is a design choice, grade C.
// - Usuals are items logged on 3 of the last 14 days (SG-4; 02 S2, C-B;
//   the threshold is a design choice, grade C).
import '../dates.dart';
import '../models/plan.dart';
import '../plan.dart' show addDays, defaultMealTimes;
import 'eating_log.dart';

/// The habits the setup step asks about and the log can show. The first
/// eight are 03 S8's tiles; caffeine and alcohol are the phase 8 and 0015
/// habit goals, asked so a baseline exists for them (SG-18, SG-20).
enum BaselineItem {
  sugaryDrinks,
  sweets,

  /// Fast food or takeaway.
  takeaway,
  breakfast,
  fruit,
  vegetables,

  /// Days with a main meal (lunch or dinner, 0013 Q2) made at home. Its
  /// answer is an exact number, not a band: it starts 0013 Q3's cooking
  /// stepper.
  homeCookedMains,

  /// Eating late in the evening ([DayPart.late]), whatever the slot.
  lateSnacks,
  caffeine,

  /// Asked only when [askAlcohol] allows it.
  alcohol,
}

/// Which items the setup step asks. Alcohol is left out under 18, and when
/// the person reported "Drinking less, or in recovery": that approach asks
/// its own questions (0015), and a frequency tile is not how someone in
/// recovery should be met (SG-20). [ageKnownAdult] is false when the age is
/// unknown, which leaves it out too (tighten only). Under the eating-
/// disorder gate, unanswered eating questions or under 18 ([noRestriction])
/// the habit-goal tiles ([restrictionTiles]) are not asked at all: no question frames a food as one to cut
/// (gaps S2, C; 0003 part 4.1).
List<BaselineItem> baselineItemsAsked({
  required bool ageKnownAdult,
  required bool alcoholConditionReported,
  bool noRestriction = false,
}) => [
  for (final item in BaselineItem.values)
    if ((item != BaselineItem.alcohol || askAlcohol(ageKnownAdult, alcoholConditionReported)) &&
        !(noRestriction && restrictionTiles.contains(item)))
      item,
];

/// The habit-goal items (sugar, caffeine, fast food, late eating,
/// alcohol: phase 8 and 0015): not asked, not estimated and not mirrored
/// under the gate. One set, shared by setup, the baseline and the mirror.
const restrictionTiles = {
  BaselineItem.sugaryDrinks,
  BaselineItem.sweets,
  BaselineItem.takeaway,
  BaselineItem.lateSnacks,
  BaselineItem.caffeine,
  BaselineItem.alcohol,
};

/// Whether the alcohol tile is asked ([baselineItemsAsked]).
bool askAlcohol(bool ageKnownAdult, bool alcoholConditionReported) => ageKnownAdult && !alcoholConditionReported;

/// A days-a-week answer: one exact number or a band (picture tiles show
/// the bands 0, 1–2, 3–4, 5–6 and 7; [homeCookedMains] uses an exact
/// number).
class Days {
  const Days(this.low, this.high) : assert(low >= 0 && high <= 7 && low <= high);

  const Days.exactly(int days) : this(days, days);

  /// The picture-tile bands (03 S8 tiles; the bands are a design choice so a
  /// tap is enough, grade C).
  static const bands = [Days(0, 0), Days(1, 2), Days(3, 4), Days(5, 6), Days(7, 7)];

  final int low;
  final int high;

  /// The middle of the band, rounded down: the number a target steps from.
  int get typical => (low + high) ~/ 2;

  @override
  bool operator ==(Object other) => other is Days && other.low == low && other.high == high;

  @override
  int get hashCode => Object.hash(low, high);

  @override
  String toString() => low == high ? '$low' : '$low–$high';
}

/// Parts of the day for the "when" chips and the cue map.
enum DayPart { morning, midday, afternoon, evening, late }

/// The part of the day [minute] falls in: morning before 11:00, midday
/// before 14:00, afternoon before 17:30, evening before 21:30, late after
/// (and before 05:00). Boundaries are a design choice, grade C.
DayPart dayPartOf(int minute) {
  if (minute < 5 * 60) return DayPart.late;
  if (minute < 11 * 60) return DayPart.morning;
  if (minute < 14 * 60) return DayPart.midday;
  if (minute < 17 * 60 + 30) return DayPart.afternoon;
  if (minute < lateFromMinute) return DayPart.evening;
  return DayPart.late;
}

/// From when eating counts as late (21:30; grade C).
const lateFromMinute = 21 * 60 + 30;

/// Where the person usually eats their main meal.
enum MainMealAnswer { lunch, dinner, both, varies }

/// The answers from the optional "Where you are now" step (SG-2). Every
/// field is optional: a skipped tile is simply not known.
class BaselineAnswers {
  const BaselineAnswers({
    required this.answeredOn,
    this.days = const {},
    this.when = const {},
    this.where = const {},
    this.mainMeal,
  });

  /// When the step was answered (or last edited).
  final DateTime answeredOn;

  /// Days in the past 7 for each item answered.
  final Map<BaselineItem, Days> days;

  /// "When does this usually happen?" chips, per item.
  final Map<BaselineItem, Set<DayPart>> when;

  /// "Where?" chips, per item: [EatingCue.atHome], [EatingCue.atWork] or
  /// [EatingCue.out].
  final Map<BaselineItem, Set<EatingCue>> where;
  final MainMealAnswer? mainMeal;

  /// The places a "where" chip may name.
  static const places = {EatingCue.atHome, EatingCue.atWork, EatingCue.out};

  BaselineAnswers copyWith({
    DateTime? answeredOn,
    Map<BaselineItem, Days>? days,
    Map<BaselineItem, Set<DayPart>>? when,
    Map<BaselineItem, Set<EatingCue>>? where,
    MainMealAnswer? mainMeal,
  }) => BaselineAnswers(
    answeredOn: answeredOn ?? this.answeredOn,
    days: days ?? this.days,
    when: when ?? this.when,
    where: where ?? this.where,
    mainMeal: mainMeal ?? this.mainMeal,
  );

  /// Only the [allowed] items (for example after the person's age or
  /// conditions change, so alcohol answers are dropped, not kept).
  BaselineAnswers only(Iterable<BaselineItem> allowed) {
    final keep = allowed.toSet();
    return BaselineAnswers(
      answeredOn: answeredOn,
      days: {
        for (final e in days.entries)
          if (keep.contains(e.key)) e.key: e.value,
      },
      when: {
        for (final e in when.entries)
          if (keep.contains(e.key)) e.key: e.value,
      },
      where: {
        for (final e in where.entries)
          if (keep.contains(e.key)) e.key: e.value,
      },
      mainMeal: mainMeal,
    );
  }

  Map<String, Object?> toJson() => {
    'answeredOn': isoDate(answeredOn),
    'days': {
      for (final e in days.entries) e.key.name: [e.value.low, e.value.high],
    },
    'when': {
      for (final e in when.entries) e.key.name: [for (final p in e.value) p.name],
    },
    'where': {
      for (final e in where.entries) e.key.name: [for (final p in e.value) p.name],
    },
    'mainMeal': ?mainMeal?.name,
  };

  /// Reads answers written by [toJson]; unknown names (a newer version's)
  /// are dropped. Throws a [FormatException] when the shape is wrong.
  static BaselineAnswers fromJson(Map<String, Object?> json) {
    T? named<T extends Enum>(List<T> values, Object? name) {
      for (final v in values) {
        if (v.name == name) return v;
      }
      return null;
    }

    try {
      final days = <BaselineItem, Days>{};
      for (final e in ((json['days'] as Map?) ?? const {}).entries) {
        final item = named(BaselineItem.values, e.key);
        final pair = (e.value as List).cast<int>();
        if (item == null) continue;
        if (pair.length != 2 || pair[0] < 0 || pair[1] > 7 || pair[0] > pair[1]) {
          throw FormatException('Bad days for ${e.key}', pair);
        }
        days[item] = Days(pair[0], pair[1]);
      }
      Map<BaselineItem, Set<T>> chips<T extends Enum>(Object? raw, List<T> values) {
        final out = <BaselineItem, Set<T>>{};
        for (final e in ((raw as Map?) ?? const {}).entries) {
          final item = named(BaselineItem.values, e.key);
          if (item != null) out[item] = {for (final n in e.value as List) ?named(values, n)};
        }
        return out;
      }

      return BaselineAnswers(
        answeredOn: parseIsoDate(json['answeredOn'] as String),
        days: days,
        when: chips(json['when'], DayPart.values),
        where: {
          for (final e in chips(json['where'], EatingCue.values).entries)
            e.key: e.value.where(BaselineAnswers.places.contains).toSet(),
        },
        mainMeal: named(MainMealAnswer.values, json['mainMeal']),
      );
    } on TypeError catch (e) {
      throw FormatException('Malformed baseline answers: $e');
    }
  }
}

/// Where an estimate came from.
enum EstimateSource {
  /// The setup answer.
  asked,

  /// The log, which covers enough days to stand on its own (no answer
  /// was given).
  observed,

  /// The setup answer, raised to what the log already shows.
  askedRaisedByLog,

  /// Only the log, which does not cover enough days yet: a floor.
  partialLog,
}

/// Days a week for one item, with where the number came from.
class Estimate {
  const Estimate(this.days, this.source, {this.logShowsFewer = false});

  final Days days;
  final EstimateSource source;

  /// The log covers enough days and shows fewer than the answer: the
  /// person is asked which is closer, never overruled (0013 Q12).
  final bool logShowsFewer;

  /// A floor rather than a full picture ([EstimateSource.partialLog]).
  bool get lowerBound => source == EstimateSource.partialLog;

  @override
  bool operator ==(Object other) =>
      other is Estimate && other.days == days && other.source == source && other.logShowsFewer == logShowsFewer;

  @override
  int get hashCode => Object.hash(days, source, logShowsFewer);

  @override
  String toString() => 'Estimate($days, ${source.name})';
}

/// The days the log looks back over for the baseline (2 weeks of light
/// logging, 03 S8).
const baselineLookbackDays = 14;

/// Logged days in [baselineLookbackDays] from which the log replaces the
/// answers (grade C).
const observedCoverageDays = 10;

/// Logs in a slot before its usual time is learned (SG-7; grade C).
const learnTimeMinLogs = 4;

/// How far a learned time must be from the current one before it is
/// offered (grade C).
const timeOfferMinMinutes = 30;

/// Days in [baselineLookbackDays] an item needs to be a usual (SG-4).
const usualMinDays = 3;

/// Usuals kept per slot.
const usualsPerSlot = 4;

/// A usual meal for a slot (SG-4): one tap logs it.
class Usual {
  const Usual({
    required this.slot,
    required this.key,
    required this.label,
    required this.days,
    this.dishId,
    this.foodId,
    this.tags = const {},
    this.late = false,
  });

  final MealSlot slot;

  /// The dish id, else the food id, else the label: what identifies it.
  final String key;
  final String label;

  /// Days in the last [baselineLookbackDays] it was logged in this slot.
  final int days;
  final String? dishId;
  final String? foodId;

  /// Every 0006 tag its rows carried, so the mirror can leave habit-goal
  /// foods out under the gate.
  final Set<EatingTag> tags;

  /// Some of its rows were late in the evening.
  final bool late;

  @override
  bool operator ==(Object other) =>
      other is Usual &&
      other.slot == slot &&
      other.key == key &&
      other.label == label &&
      other.days == days &&
      other.late == late &&
      other.tags.length == tags.length &&
      other.tags.containsAll(tags);

  @override
  int get hashCode => Object.hash(slot, key, label, days, late, Object.hashAllUnordered(tags));

  @override
  String toString() => 'Usual(${slot.name} $key ×$days)';
}

/// The cue map's strongest moment for habit-goal foods and cravings
/// (03 S8; phase 8's `CueInsight` uses the same idea for one goal).
class CueMoment {
  const CueMoment({required this.part, required this.count, this.cue});

  final DayPart part;

  /// The cue chip most often with it, when one was given.
  final EatingCue? cue;

  /// How many rows were in that part of the day.
  final int count;

  @override
  bool operator ==(Object other) =>
      other is CueMoment && other.part == part && other.cue == cue && other.count == count;

  @override
  int get hashCode => Object.hash(part, cue, count);

  @override
  String toString() => 'CueMoment(${part.name}, ${cue?.name}, $count)';
}

/// Days observed before the cue map speaks (03 S8: 2 weeks; phase 8
/// `insightAfterDays` is the same 14).
const cueMapAfterDays = 14;

/// Rows in one part of the day before it is a "moment" (grade C).
const cueMomentMinRows = 3;

/// Where the person is now: the answers, overridden by the log where it
/// knows better.
class Baseline {
  const Baseline({
    required this.items,
    required this.loggedDays,
    this.mainMeal,
    this.slotMinutes = const {},
    this.usuals = const {},
    this.cueMoment,
    this.outPerWeek,
    this.takeawayWeekday,
  });

  /// No answers, no log.
  static const unknown = Baseline(items: {}, loggedDays: 0);

  /// Days a week for each item known.
  final Map<BaselineItem, Estimate> items;

  /// Days with an eating occasion logged in the last [baselineLookbackDays].
  final int loggedDays;
  final MainMealAnswer? mainMeal;

  /// The learned usual minute per main slot, where [learnTimeMinLogs] logs
  /// exist. Offered through [timeOffers], never applied silently.
  final Map<MealSlot, int> slotMinutes;

  /// Usual items per slot, most frequent first.
  final Map<MealSlot, List<Usual>> usuals;

  /// The strongest cue moment, once [cueMapAfterDays] are observed.
  final CueMoment? cueMoment;

  /// Main meals eaten out a week, from the log; null until logging covers
  /// enough days.
  final int? outPerWeek;

  /// The weekday (DateTime.monday = 1) with the most takeaway rows, when
  /// one stands out (at least 2 rows on it in the window); the fast-food
  /// replacement night defaults to it (SG-24).
  final int? takeawayWeekday;

  /// Logging covers enough days for the log to stand on its own.
  bool get observedEnough => loggedDays >= observedCoverageDays;

  /// The typical days a week for [item], when known.
  int? typicalDays(BaselineItem item) => items[item]?.days.typical;

  /// Builds the baseline from [answers] and [log] as of [today]. [groupOf]
  /// names a food id's top taxonomy group ('fruit', 'vegetables'); without
  /// it fruit and vegetables come from the answers only. [allowed] are the
  /// items this person may have a baseline for ([baselineItemsAsked]): the
  /// others are not estimated at all, so nothing downstream can read them.
  /// [cueMap] false (under the gate, SG-8) leaves the cue map out.
  static Baseline of({
    BaselineAnswers? answers,
    required EatingLog log,
    required DateTime today,
    String? Function(String foodId)? groupOf,
    Iterable<BaselineItem> allowed = BaselineItem.values,
    bool cueMap = true,
  }) {
    final allowedItems = allowed.toSet();
    final day = dayOf(today);
    final first = addDays(day, -(baselineLookbackDays - 1));
    final rows = log.between(first, day);
    final logged = EatingLog.loggedDates(rows);
    final enough = logged.length >= observedCoverageDays;
    // A floor (a partial log, or raising an answer) scales per week over
    // the days the log actually covers, so a log that began a week ago is
    // not halved; a log that stands on its own covers the full window.
    final covered = log.daysObserved(day).clamp(1, baselineLookbackDays);

    final items = <BaselineItem, Estimate>{};
    for (final item in BaselineItem.values) {
      if (!allowedItems.contains(item)) continue;
      final asked = answers?.days[item];
      final seenDays = {
        for (final e in rows)
          if (_shows(item, e, groupOf)) e.date,
      }.length;
      final canObserve = item != BaselineItem.fruit && item != BaselineItem.vegetables || groupOf != null;
      final perWeek = (seenDays * 7 / (enough ? baselineLookbackDays : covered)).round().clamp(0, 7);
      if (asked != null) {
        if (canObserve && perWeek > asked.low) {
          final high = perWeek > asked.high ? perWeek : asked.high;
          items[item] = Estimate(Days(perWeek, high), EstimateSource.askedRaisedByLog);
        } else {
          // The log never lowers what the person said on its own: light
          // logging misses things (02 S1). When it covers enough days and
          // shows fewer, the mirror asks which is closer.
          items[item] = Estimate(
            asked,
            EstimateSource.asked,
            logShowsFewer: canObserve && enough && perWeek < asked.low,
          );
        }
      } else if (canObserve && enough) {
        items[item] = Estimate(Days.exactly(perWeek), EstimateSource.observed);
      } else if (canObserve && seenDays > 0) {
        items[item] = Estimate(Days(perWeek, 7), EstimateSource.partialLog);
      }
    }

    return Baseline(
      items: items,
      loggedDays: logged.length,
      mainMeal: answers?.mainMeal,
      slotMinutes: _slotMinutes(rows),
      usuals: _usuals(rows),
      cueMoment: cueMap && log.daysObserved(day) >= cueMapAfterDays
          ? _cueMoment(log.lastDays(day, spineWindowDays))
          : null,
      // Main meals out: each (date, slot) once, so lunch and dinner out on
      // one day are two.
      outPerWeek: enough
          ? ({
                      for (final e in rows)
                        if (e.kind == EntryKind.food && _isMainSlot(e.slot) && e.origin == FoodOrigin.out)
                          (e.date, e.slot),
                    }.length *
                    7 /
                    baselineLookbackDays)
                .round()
          : null,
      takeawayWeekday: _takeawayWeekday(log.lastDays(day, spineWindowDays)),
    );
  }

  /// The learned times that differ by at least [timeOfferMinMinutes] from
  /// [current] (`HH:mm` per slot): what Nouri may offer to move, never
  /// apply on its own (0013 Q12).
  Map<MealSlot, String> timeOffers(Map<MealSlot, String> current) => {
    for (final e in slotMinutes.entries)
      if ((e.value - minuteOf(current[e.key] ?? defaultMealTimes[e.key]!)).abs() >= timeOfferMinMinutes)
        e.key: hhmmOf(e.value),
  };
}

bool _isMainSlot(MealSlot slot) => slot == MealSlot.lunch || slot == MealSlot.dinner;

/// Whether row [e] shows [item].
bool _shows(BaselineItem item, EatingEntry e, String? Function(String)? groupOf) {
  if (!e.isOccasion) return false;
  return switch (item) {
    BaselineItem.sugaryDrinks => e.tags.contains(EatingTag.sweetDrink),
    BaselineItem.sweets => e.tags.contains(EatingTag.sweet),
    BaselineItem.takeaway => e.tags.contains(EatingTag.takeaway),
    BaselineItem.breakfast => e.kind == EntryKind.food && e.slot == MealSlot.breakfast,
    BaselineItem.fruit => e.foodId != null && groupOf?.call(e.foodId!) == 'fruit',
    BaselineItem.vegetables => e.foodId != null && groupOf?.call(e.foodId!) == 'vegetables',
    BaselineItem.homeCookedMains =>
      e.kind == EntryKind.food &&
          _isMainSlot(e.slot) &&
          (e.origin == FoodOrigin.home || (e.origin == null && e.source == EntrySource.cooking)),
    BaselineItem.lateSnacks => e.kind == EntryKind.food && dayPartOf(e.minute) == DayPart.late,
    BaselineItem.caffeine => e.tags.contains(EatingTag.caffeine),
    BaselineItem.alcohol => e.tags.contains(EatingTag.alcohol),
  };
}

Map<MealSlot, int> _slotMinutes(List<EatingEntry> rows) {
  final out = <MealSlot, int>{};
  for (final slot in const [MealSlot.breakfast, MealSlot.lunch, MealSlot.dinner]) {
    final minutes = [
      for (final e in rows)
        if (e.kind == EntryKind.food && e.slot == slot) e.minute,
    ]..sort();
    if (minutes.length < learnTimeMinLogs) continue;
    final mid = minutes.length ~/ 2;
    // The median; with an even count, the mean of the middle two, rounded
    // to the nearest 5 minutes so an offer reads as a plain time.
    final median = minutes.length.isOdd ? minutes[mid] : (minutes[mid - 1] + minutes[mid]) / 2;
    out[slot] = ((median / 5).round() * 5).clamp(0, 24 * 60 - 5).toInt();
  }
  return out;
}

Map<MealSlot, List<Usual>> _usuals(List<EatingEntry> rows) {
  final days = <MealSlot, Map<String, Set<DateTime>>>{};
  final first = <MealSlot, Map<String, EatingEntry>>{};
  final tags = <MealSlot, Map<String, Set<EatingTag>>>{};
  final late = <MealSlot, Map<String, bool>>{};
  for (final e in rows) {
    if (e.kind != EntryKind.food) continue;
    final key = e.dishId ?? e.foodId ?? e.label?.trim().toLowerCase();
    if (key == null || key.isEmpty) continue;
    ((days[e.slot] ??= {})[key] ??= {}).add(e.date);
    (first[e.slot] ??= {})[key] = e; // the latest row names it
    ((tags[e.slot] ??= {})[key] ??= {}).addAll(e.tags);
    final wasLate = (late[e.slot] ??= {})[key] ?? false;
    late[e.slot]![key] = wasLate || dayPartOf(e.minute) == DayPart.late;
  }
  return {
    for (final slot in days.keys)
      if (_ranked(slot, days[slot]!, first[slot]!, tags[slot]!, late[slot]!) case final list when list.isNotEmpty)
        slot: list,
  };
}

List<Usual> _ranked(
  MealSlot slot,
  Map<String, Set<DateTime>> days,
  Map<String, EatingEntry> latest,
  Map<String, Set<EatingTag>> tags,
  Map<String, bool> late,
) {
  final list = [
    for (final e in days.entries)
      if (e.value.length >= usualMinDays)
        Usual(
          slot: slot,
          key: e.key,
          label: latest[e.key]!.label ?? e.key,
          days: e.value.length,
          dishId: latest[e.key]!.dishId,
          foodId: latest[e.key]!.foodId,
          tags: tags[e.key] ?? const {},
          late: late[e.key] ?? false,
        ),
  ]..sort((a, b) => b.days != a.days ? b.days.compareTo(a.days) : a.key.compareTo(b.key));
  return list.take(usualsPerSlot).toList();
}

/// Habit-goal rows and cravings: what the cue map is about.
bool _cueRow(EatingEntry e) =>
    e.kind == EntryKind.craving ||
    (e.isOccasion && e.tags.any((t) => t == EatingTag.sweet || t == EatingTag.sweetDrink || t == EatingTag.takeaway)) ||
    (e.kind == EntryKind.food && dayPartOf(e.minute) == DayPart.late);

CueMoment? _cueMoment(List<EatingEntry> rows) {
  final byPart = <DayPart, List<EatingEntry>>{};
  for (final e in rows.where(_cueRow)) {
    (byPart[dayPartOf(e.minute)] ??= []).add(e);
  }
  if (byPart.isEmpty) return null;
  // The busiest part of the day; ties go to the earlier part.
  final top = DayPart.values.where(byPart.containsKey).reduce((a, b) => byPart[b]!.length > byPart[a]!.length ? b : a);
  final topRows = byPart[top]!;
  if (topRows.length < cueMomentMinRows) return null;
  final cueCounts = <EatingCue, int>{};
  for (final e in topRows) {
    for (final c in e.cues) {
      cueCounts[c] = (cueCounts[c] ?? 0) + 1;
    }
  }
  EatingCue? cue;
  for (final c in EatingCue.values) {
    final n = cueCounts[c] ?? 0;
    // A cue names the moment only when it was with at least half its rows.
    if (n * 2 >= topRows.length && (cue == null || n > cueCounts[cue]!)) cue = c;
  }
  return CueMoment(part: top, cue: cue, count: topRows.length);
}

int? _takeawayWeekday(List<EatingEntry> rows) {
  final counts = <int, int>{};
  for (final e in rows) {
    if (e.isOccasion && e.tags.contains(EatingTag.takeaway)) {
      counts[e.date.weekday] = (counts[e.date.weekday] ?? 0) + 1;
    }
  }
  if (counts.isEmpty) return null;
  final best = counts.entries.reduce((a, b) => b.value > a.value || (b.value == a.value && b.key < a.key) ? b : a);
  final tied = counts.values.where((v) => v == best.value).length > 1;
  return best.value >= 2 && !tied ? best.key : null;
}

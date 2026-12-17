// The eating log: how one person really eats, kept over time (spine gap
// SG-1). One row per eating occasion. Today's card, the photo flow, recall,
// chat and the cut-down counter all write rows here; the baseline, the
// pattern mirror and the step's progress read them. Nothing else keeps a
// second history of meals.
//
// Evidence (grades as the research files give them):
// - Nouri learns real meals, times, cooking, drinks and cravings before it
//   proposes a change (Daniel 2026-12-17; 0012 "The spine"; research/
//   behaviour/03 S8: assess before proposing, C for COM-B matching, B for
//   tailoring).
// - Light, low-burden capture, any mode; coverage, not completeness
//   (02 S1-S3, C-B). So a row records what was logged, never what was
//   missed, and the log is never read as "everything eaten".
// - A 4-week window for a baseline (01:174, 03:438; C). Every store that
//   feeds the spine shares this one window ([spineWindowDays]); 0015
//   criterion 5 (store the least): no amounts, no photos, no free text
//   beyond the short name the person confirmed.
import '../dates.dart';
import '../models/plan.dart';
import '../plan.dart' show addDays, daysBetween, defaultMealTimes;

/// Days of eating history kept: today and the 27 days before it. One window
/// for the log, the cue map and the baseline (01:174; C, a design choice).
const spineWindowDays = 28;

/// Whether [date] is a calendar date as the engine keeps one: UTC midnight
/// ([calendarDate], `addDays`).
bool isCalendarDate(DateTime date) => date.isUtc && date == DateTime.utc(date.year, date.month, date.day);

/// The calendar date of [day]: a calendar date stays as it is; a local
/// clock time becomes its local date ([calendarDate]). Calling
/// [calendarDate] on a date that is already UTC midnight would move it a
/// day back west of UTC, so every day parameter in the spine goes through
/// this instead.
DateTime dayOf(DateTime day) => isCalendarDate(day) ? day : calendarDate(day);

/// How a row was logged. Covers phase 3's `MealSource` (usual, photo,
/// cooking) and the other capture modes.
enum EntrySource {
  /// One tap on a usual.
  usual,

  /// The photo flow.
  photo,

  /// "Done cooking": the cook's own portion.
  cooking,

  /// Typed or said, then confirmed.
  typed,

  /// Yesterday's short recall (02 S3).
  recall,

  /// A quick tap with no food named (a drink tap, a counter tap).
  quick,

  /// Added from the chat.
  chat,
}

/// Where the food came from. Null on a row means not told, never "home".
enum FoodOrigin {
  /// Cooked or put together at home.
  home,

  /// Eaten out: a restaurant, canteen, takeaway or delivery.
  out,

  /// Ready-made from a shop.
  readyMade,
}

/// What kind of drink a row is, when it is one.
enum DrinkKind { water, coffee, tea, sweetDrink, juice, energyDrink, alcohol, other }

/// What was around an occasion. Mirrors phase 8's `CueChip` name for name,
/// so the two convert by name (03 S8 cue map, C; 03 S11, B qualified).
enum EatingCue { atHome, atWork, out, alone, withOthers, tired, stressed, bored, treat }

/// The 0006 food tags the spine counts (SG-18). Phase 3's food tags map
/// into these; a drink's kind implies its own ([EatingEntry.tags]).
enum EatingTag { sweet, sweetDrink, caffeine, takeaway, alcohol }

/// What a row is.
enum EntryKind {
  /// A meal or a snack.
  food,

  /// A drink on its own.
  drink,

  /// A craving the person noted, eaten or not: data for the cue map, never
  /// a mark against them (03 S5, S8). Not an eating occasion.
  craving,
}

/// One eating occasion, or a craving, as logged.
class EatingEntry {
  EatingEntry({
    required this.id,
    required this.date,
    required this.minute,
    required this.slot,
    this.kind = EntryKind.food,
    this.foodId,
    this.dishId,
    this.label,
    this.source = EntrySource.quick,
    this.origin,
    this.drink,
    this.cues = const {},
    Set<EatingTag> tags = const {},
  }) : tags = {...tags, ...?_drinkTags[drink]} {
    if (minute < 0 || minute >= 24 * 60) throw ArgumentError.value(minute, 'minute', 'Outside the day');
    if (!isCalendarDate(date)) throw ArgumentError.value(date, 'date', 'Not a calendar date');
    if (kind == EntryKind.drink && drink == null) throw ArgumentError('A drink row names its drink kind');
  }

  /// Unique within the log; the writer chooses it (for example the slot and
  /// date, so writing a slot again replaces it).
  final String id;

  /// The calendar date (UTC midnight, [calendarDate]).
  final DateTime date;

  /// Local clock minute of the day, 0 to 1439.
  final int minute;

  /// The slot it belongs to ([slotForMinute] when the writer has no better
  /// one).
  final MealSlot slot;
  final EntryKind kind;

  /// A food taxonomy id, when one is known.
  final String? foodId;

  /// A dish or recipe id, when one is known.
  final String? dishId;

  /// The short name the person confirmed ("ciorbă de perișoare"). Never a
  /// free-text note.
  final String? label;
  final EntrySource source;
  final FoodOrigin? origin;
  final DrinkKind? drink;
  final Set<EatingCue> cues;

  /// The 0006 tags, including the ones the drink kind implies.
  final Set<EatingTag> tags;

  /// An eating occasion: food or a drink other than water. A craving is
  /// not one (it is data, not intake).
  bool get isOccasion => kind == EntryKind.food || (kind == EntryKind.drink && drink != DrinkKind.water);

  Map<String, Object?> toJson() => {
    'id': id,
    'date': isoDate(date),
    'minute': minute,
    'slot': slot.name,
    if (kind != EntryKind.food) 'kind': kind.name,
    'foodId': ?foodId,
    'dishId': ?dishId,
    'label': ?label,
    'source': source.name,
    'origin': ?origin?.name,
    'drink': ?drink?.name,
    if (cues.isNotEmpty)
      'cues': [
        for (final c in EatingCue.values)
          if (cues.contains(c)) c.name,
      ],
    if (_ownTags.isNotEmpty)
      'tags': [
        for (final t in EatingTag.values)
          if (_ownTags.contains(t)) t.name,
      ],
  };

  /// Tags beyond the ones the drink implies, so a round trip is exact.
  Set<EatingTag> get _ownTags => tags.difference(_drinkTags[drink] ?? const {});

  /// Reads a row written by [toJson]. Unknown cue or tag names (a newer
  /// version's) are dropped; anything else malformed throws a
  /// [FormatException].
  static EatingEntry fromJson(Map<String, Object?> json) {
    T byName<T extends Enum>(List<T> values, Object? name, String field) {
      for (final v in values) {
        if (v.name == name) return v;
      }
      throw FormatException('Unknown $field', name);
    }

    T? maybe<T extends Enum>(List<T> values, Object? name, String field) =>
        name == null ? null : byName(values, name, field);

    Set<T> known<T extends Enum>(List<T> values, Object? names) => {
      for (final n in (names as List?) ?? const [])
        for (final v in values)
          if (v.name == n) v,
    };

    try {
      return EatingEntry(
        id: json['id'] as String,
        date: parseIsoDate(json['date'] as String),
        minute: json['minute'] as int,
        slot: byName(MealSlot.values, json['slot'], 'slot'),
        kind: maybe(EntryKind.values, json['kind'], 'kind') ?? EntryKind.food,
        foodId: json['foodId'] as String?,
        dishId: json['dishId'] as String?,
        label: json['label'] as String?,
        source: byName(EntrySource.values, json['source'], 'source'),
        origin: maybe(FoodOrigin.values, json['origin'], 'origin'),
        drink: maybe(DrinkKind.values, json['drink'], 'drink'),
        cues: known(EatingCue.values, json['cues']),
        tags: known(EatingTag.values, json['tags']),
      );
    } on TypeError catch (e) {
      throw FormatException('Malformed eating entry: $e');
    } on ArgumentError catch (e) {
      throw FormatException('Invalid eating entry: ${e.message}');
    }
  }

  @override
  bool operator ==(Object other) =>
      other is EatingEntry &&
      other.id == id &&
      other.date == date &&
      other.minute == minute &&
      other.slot == slot &&
      other.kind == kind &&
      other.foodId == foodId &&
      other.dishId == dishId &&
      other.label == label &&
      other.source == source &&
      other.origin == origin &&
      other.drink == drink &&
      _sameSet(other.cues, cues) &&
      _sameSet(other.tags, tags);

  @override
  int get hashCode => Object.hash(
    id,
    date,
    minute,
    slot,
    kind,
    foodId,
    dishId,
    label,
    source,
    origin,
    drink,
    Object.hashAllUnordered(cues),
    Object.hashAllUnordered(tags),
  );

  @override
  String toString() => 'EatingEntry($id ${isoDate(date)} $minute ${slot.name})';
}

bool _sameSet<T>(Set<T> a, Set<T> b) => a.length == b.length && a.containsAll(b);

const _drinkTags = <DrinkKind, Set<EatingTag>>{
  DrinkKind.coffee: {EatingTag.caffeine},
  DrinkKind.sweetDrink: {EatingTag.sweetDrink},
  DrinkKind.energyDrink: {EatingTag.caffeine},
  DrinkKind.alcohol: {EatingTag.alcohol},
};

/// The slot a log at [minute] belongs to: the nearest of the main slot
/// times in [times] (`HH:mm`), split at the midpoints. With the plan's
/// defaults (08:00, 13:00, 19:00) that is breakfast before 10:30, lunch
/// before 16:00, dinner after: the same cut-offs as phase 3's `slotAt`.
/// Learned times ([Baseline.slotMinutes]) move the cut-offs with the person
/// once they accept them. Behaviour evidence: none; a plain reading of the
/// clock so a row lands where the person looks for it.
MealSlot slotForMinute(int minute, {Map<MealSlot, String> times = defaultMealTimes}) {
  final b = minuteOf(times[MealSlot.breakfast] ?? defaultMealTimes[MealSlot.breakfast]!);
  final l = minuteOf(times[MealSlot.lunch] ?? defaultMealTimes[MealSlot.lunch]!);
  final d = minuteOf(times[MealSlot.dinner] ?? defaultMealTimes[MealSlot.dinner]!);
  if (minute < (b + l) / 2) return MealSlot.breakfast;
  if (minute < (l + d) / 2) return MealSlot.lunch;
  return MealSlot.dinner;
}

/// Minutes after midnight of a `HH:mm` time.
int minuteOf(String hhmm) {
  final match = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(hhmm);
  if (match == null) throw FormatException('Not HH:mm', hhmm);
  final h = int.parse(match.group(1)!);
  final m = int.parse(match.group(2)!);
  if (h > 23 || m > 59) throw FormatException('No such time', hhmm);
  return h * 60 + m;
}

/// A minute of the day as `HH:mm`.
String hhmmOf(int minute) => '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';

/// The rows of the last [spineWindowDays] days. Immutable: every change
/// returns a new log. "Delete all" is [EatingLog.empty] (the app removes the
/// stored record, 0003 part 6).
class EatingLog {
  EatingLog([Iterable<EatingEntry> entries = const []]) : entries = List.unmodifiable(_sorted(entries));

  static final empty = EatingLog();

  /// Oldest first (by date, then minute, then id).
  final List<EatingEntry> entries;

  static List<EatingEntry> _sorted(Iterable<EatingEntry> entries) {
    final byId = <String, EatingEntry>{for (final e in entries) e.id: e};
    return byId.values.toList()..sort((a, b) {
      final d = a.date.compareTo(b.date);
      if (d != 0) return d;
      final m = a.minute.compareTo(b.minute);
      return m != 0 ? m : a.id.compareTo(b.id);
    });
  }

  bool get isEmpty => entries.isEmpty;

  /// [entry] added, replacing a row with the same id.
  EatingLog add(EatingEntry entry) => EatingLog([...entries.where((e) => e.id != entry.id), entry]);

  /// Without the row [id].
  EatingLog remove(String id) => EatingLog(entries.where((e) => e.id != id));

  /// [date]'s rows replaced by [rows] (each must be on [date]). This is how
  /// Today's card writes its day: the card is the truth for that day.
  /// Rows of [keepSources] on that day stay (for example cut-down counter
  /// taps that Today's card does not show).
  EatingLog replaceDay(DateTime date, Iterable<EatingEntry> rows, {Set<EntrySource> keepSources = const {}}) {
    final day = dayOf(date);
    final fresh = rows.toList();
    for (final r in fresh) {
      if (r.date != day) throw ArgumentError('Row ${r.id} is not on ${isoDate(day)}');
    }
    return EatingLog([...entries.where((e) => e.date != day || keepSources.contains(e.source)), ...fresh]);
  }

  /// Only the rows inside the window ending on [today] (today and the
  /// [spineWindowDays] − 1 days before). Rows dated after [today] (a clock
  /// change) are kept: they are not old.
  EatingLog pruned(DateTime today) {
    final first = addDays(dayOf(today), -(spineWindowDays - 1));
    final kept = entries.where((e) => !e.date.isBefore(first)).toList();
    return kept.length == entries.length ? this : EatingLog(kept);
  }

  /// The rows on [date].
  List<EatingEntry> onDay(DateTime date) {
    final day = dayOf(date);
    return [
      for (final e in entries)
        if (e.date == day) e,
    ];
  }

  /// The rows from [from] to [to], both included.
  List<EatingEntry> between(DateTime from, DateTime to) => [
    for (final e in entries)
      if (!e.date.isBefore(from) && !e.date.isAfter(to)) e,
  ];

  /// The rows of the [days] days ending on [today].
  List<EatingEntry> lastDays(DateTime today, int days) => between(addDays(dayOf(today), -(days - 1)), dayOf(today));

  /// Distinct dates with at least one eating occasion among [rows].
  static Set<DateTime> loggedDates(Iterable<EatingEntry> rows) => {
    for (final e in rows)
      if (e.isOccasion) e.date,
  };

  /// Eating occasions per date, counted by distinct minute (two items at
  /// the same minute are one occasion, as the reminder rules count them).
  Map<DateTime, int> occasionsByDate() {
    final minutes = <DateTime, Set<int>>{};
    for (final e in entries) {
      if (e.isOccasion) (minutes[e.date] ??= {}).add(e.minute);
    }
    return {for (final m in minutes.entries) m.key: m.value.length};
  }

  /// The first date with a row, or null.
  DateTime? get firstDate => entries.isEmpty ? null : entries.first.date;

  /// Days from the first row to [today], today included; 0 when empty.
  int daysObserved(DateTime today) => firstDate == null ? 0 : daysBetween(firstDate!, dayOf(today)) + 1;

  List<Map<String, Object?>> toJson() => [for (final e in entries) e.toJson()];

  /// Reads a log written by [toJson]. A malformed row is skipped rather
  /// than losing the whole history; [skipped] counts them when given.
  static EatingLog fromJson(Object? json, {void Function(int skipped)? skipped}) {
    if (json is! List) return empty;
    var bad = 0;
    final rows = <EatingEntry>[];
    for (final row in json) {
      try {
        rows.add(EatingEntry.fromJson((row as Map).cast<String, Object?>()));
      } on Object {
        bad++;
      }
    }
    skipped?.call(bad);
    return EatingLog(rows);
  }

  @override
  bool operator ==(Object other) =>
      other is EatingLog &&
      other.entries.length == entries.length &&
      [for (var i = 0; i < entries.length; i++) other.entries[i] == entries[i]].every((same) => same);

  @override
  int get hashCode => Object.hashAll(entries);
}

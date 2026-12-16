// State of Today and of the logging flow (Add sheet, photo, guess, portion).
// Other features log through these notifiers too (chat adds a coffee and
// water), so the providers are public.
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/demo_repository.dart';
import '../../data/storage/records.dart';
import '../food_prefs/food_prefs_state.dart';
import '../plan_recipe/plan_state.dart';
import 'log_demo.dart';

/// Tonight's dinner: today's day of the plan, swaps included. When the plan
/// starts later, the rotation still says what today's dinner is. Null when
/// food preferences rule out every dinner Nouri knows.
final tonightProvider = Provider<Meal?>((ref) {
  final repository = ref.watch(repositoryProvider);
  final today = ref.watch(currentDateProvider);
  final days = ref.watch(planProvider).where((day) => day.date == today);
  final day = days.isNotEmpty
      ? days.first
      : buildPlan(
          start: today,
          length: 1,
          rotation: repository.planRotation,
          rotationStart: repository.rotationStart,
          times: DemoRepository.mealTimes,
          allows: ref.watch(dishAllowedProvider),
          pools: planPools,
        ).single;
  return day.meal(MealSlot.dinner);
});

/// Which meal card on Today shows its ranges.
enum TodayMeal { breakfast, lunch }

/// A meal on Today's card: the dish card it is scored on, the name the user
/// confirmed, its bowl and when it was eaten.
class LoggedMeal {
  const LoggedMeal({required this.dishId, required this.name, required this.portion, required this.time});

  final String dishId;
  final String name;
  final Portion portion;

  /// Local clock time, "HH:mm".
  final String time;

  Json toJson() => {'dishId': dishId, 'name': name, 'portion': portion.id, 'time': time};

  /// Reads a meal; the bowl is looked up by id in [bowls].
  static LoggedMeal fromJson(Json json, List<Portion> bowls) {
    final portionId = json['portion'] as String;
    return LoggedMeal(
      dishId: json['dishId'] as String,
      name: json['name'] as String,
      portion: bowls.firstWhere((b) => b.id == portionId, orElse: () => throw FormatException('No bowl $portionId')),
      time: json['time'] as String,
    );
  }
}

/// One day on Today. A new day (by the device's local date) starts empty:
/// nothing logged, no water, prompts on.
class TodayState {
  const TodayState({
    required this.date,
    this.paused = false,
    this.water = 0,
    this.expanded,
    this.breakfast,
    this.lunch,
    this.extras = const [],
  });

  /// The local date this log belongs to.
  final DateTime date;

  /// "Not today": prompts are paused until tomorrow (0012). Also set by the
  /// emergency screen (0003).
  final bool paused;

  /// Glasses of water, 0 to [LogDemo.waterGoal].
  final int water;

  /// The meal card that is open, one at a time. Not stored.
  final TodayMeal? expanded;
  final LoggedMeal? breakfast;
  final LoggedMeal? lunch;

  /// Snacks and small items, in the order they were added.
  final List<LoggedItem> extras;

  TodayState copyWith({
    bool? paused,
    int? water,
    TodayMeal? Function()? expanded,
    LoggedMeal? lunch,
    List<LoggedItem>? extras,
  }) => TodayState(
    date: date,
    paused: paused ?? this.paused,
    water: water ?? this.water,
    expanded: expanded == null ? this.expanded : expanded(),
    breakfast: breakfast,
    lunch: lunch ?? this.lunch,
    extras: extras ?? this.extras,
  );
}

/// Today's log, version 1: `{"date": "2026-12-16", "paused": false,
/// "water": 3, "breakfast": {...}?, "lunch": {...}?, "extras": [...]}`.
RecordType<TodayState> todayRecord(List<Portion> bowls) => RecordType(
  key: 'today',
  version: 1,
  encode: (day) => {
    'date': isoDate(day.date),
    'paused': day.paused,
    'water': day.water,
    if (day.breakfast case final meal?) 'breakfast': meal.toJson(),
    if (day.lunch case final meal?) 'lunch': meal.toJson(),
    'extras': [for (final item in day.extras) item.toJson()],
  },
  decode: (data) => TodayState(
    date: parseIsoDate(data['date'] as String),
    paused: data['paused'] as bool,
    water: (data['water'] as int).clamp(0, LogDemo.waterGoal),
    breakfast: switch (data['breakfast']) {
      final Json meal => LoggedMeal.fromJson(meal, bowls),
      _ => null,
    },
    lunch: switch (data['lunch']) {
      final Json meal => LoggedMeal.fromJson(meal, bowls),
      _ => null,
    },
    extras: [for (final item in data['extras'] as List<Object?>) LoggedItem.fromJson(item as Json)],
  ),
);

final todayProvider = NotifierProvider<TodayController, TodayState>(TodayController.new);

/// Today's log, kept on the device. A log stored on an earlier date is left
/// behind: the new day starts empty.
class TodayController extends Notifier<TodayState> with PersistedNotifier<TodayState> {
  @override
  late final RecordType<TodayState> record = todayRecord(ref.read(repositoryProvider).bowls);

  @override
  TodayState build() {
    final date = ref.watch(currentDateProvider);
    final stored = loadStored();
    return stored != null && stored.date == date ? stored : TodayState(date: date);
  }

  void pause() => state = state.copyWith(paused: true);

  void unpause() => state = state.copyWith(paused: false);

  void addWater(int glasses) => state = state.copyWith(water: (state.water + glasses).clamp(0, LogDemo.waterGoal));

  void toggle(TodayMeal card) => state = state.copyWith(expanded: () => state.expanded == card ? null : card);

  void addItems(Iterable<LoggedItem> items) => state = state.copyWith(extras: [...state.extras, ...items]);

  void logLunch(LoggedMeal meal) => state = state.copyWith(lunch: meal, expanded: () => null);
}

/// The photo being logged: which guess the user picked, the sides on the
/// tray and the bowl.
class PhotoLog {
  const PhotoLog({required this.guess, required this.sides, required this.portion, required this.photoPortion});

  /// Index into [LogDemo.guesses]; 0 is Nouri's own guess.
  final int guess;

  /// Ids of the ticked sides.
  final Set<String> sides;

  /// The bowl the user confirms.
  final Portion portion;

  /// The bowl Nouri read from the photo.
  final Portion photoPortion;

  String get name => LogDemo.guesses[guess];

  bool get isNourisGuess => guess == 0;

  /// Names of the ticked sides, in tray order.
  List<String> get sideNames => [
    for (final side in LogDemo.sides)
      if (sides.contains(side.id)) side.name,
  ];

  PhotoLog copyWith({int? guess, Set<String>? sides, Portion? portion}) => PhotoLog(
    guess: guess ?? this.guess,
    sides: sides ?? this.sides,
    portion: portion ?? this.portion,
    photoPortion: photoPortion,
  );
}

final photoLogProvider = NotifierProvider<PhotoLogController, PhotoLog>(PhotoLogController.new);

class PhotoLogController extends Notifier<PhotoLog> {
  @override
  PhotoLog build() {
    final fromPhoto = closestPortion(ref.watch(repositoryProvider).bowls, LogDemo.photoVolumeMl);
    return PhotoLog(
      guess: 0,
      sides: {
        for (final side in LogDemo.sides)
          if (side.spotted) side.id,
      },
      portion: fromPhoto,
      photoPortion: fromPhoto,
    );
  }

  /// A new photo: start again from Nouri's reading of it.
  void reset() => ref.invalidateSelf();

  void pickGuess(int index) => state = state.copyWith(guess: index);

  void toggleSide(String id) =>
      state = state.copyWith(sides: state.sides.contains(id) ? ({...state.sides}..remove(id)) : {...state.sides, id});

  void pickPortion(Portion portion) => state = state.copyWith(portion: portion);

  /// The confirmed photo as a meal for today's card.
  LoggedMeal toMeal() =>
      LoggedMeal(dishId: LogDemo.photoDishId, name: state.name, portion: state.portion, time: LogDemo.lunchTime);
}

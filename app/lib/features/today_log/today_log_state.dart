// State of Today and of the logging flow (Add sheet, photo, guess, portion).
// Other features log through these notifiers too (chat adds a coffee), so
// the providers are public. Water has its own log (water_state.dart).
import 'package:engine/engine.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/demo_repository.dart';
import '../../data/storage/records.dart';
import '../../design/design.dart';
import '../food_prefs/food_prefs_state.dart';
import '../plan_recipe/plan_state.dart';
import '../chat_me/me_state.dart';
import 'log_demo.dart';
import 'log_feedback.dart';

/// The slot of today's main meal: dinner, or lunch when the person chose
/// "Main meal at lunch" on real data (0013 Q2). The demo plans dinner.
/// Behaviour evidence: none of its own; following the person's main-meal
/// slot is 0013 Q2's decision, and a free day is not a failure (0013 Q3,
/// research/planning/03).
final mainSlotProvider = Provider<MealSlot>((ref) {
  if (ref.watch(repositoryProvider).library == null) return MealSlot.dinner;
  return ref.watch(planMealsProvider.select((m) => m.mainAtLunch)) ? MealSlot.lunch : MealSlot.dinner;
});

/// Today's main meal ([mainSlotProvider]: dinner by default, lunch when the
/// person moved it): today's day of the plan, swaps included. In the demo,
/// when the plan starts later, the rotation still says what today's dinner
/// is. Null when nothing is planned: a free day, a plan that starts later,
/// or food preferences that rule out every main meal Nouri knows
/// ([tonightOpenProvider] tells these apart).
final tonightProvider = Provider<Meal?>((ref) {
  final repository = ref.watch(repositoryProvider);
  final today = ref.watch(currentDateProvider);
  final slot = ref.watch(mainSlotProvider);
  final days = ref.watch(planProvider).where((day) => day.date == today);
  if (repository is! DemoRepository) return days.isEmpty ? null : days.first.meal(slot);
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
  return day.meal(slot);
});

/// Why today has no main meal on the plan.
enum TonightOpen {
  /// A free day (0013 Q3: three cooking days a week, the rest easy or
  /// eaten out).
  free,

  /// The plan starts on a later day.
  laterPlan,

  /// Nothing Nouri knows fits the person's food preferences.
  nothingFits,
}

/// Why [tonightProvider] is null; null when there is a main meal. The reason
/// is read from the main meal's own slot.
final tonightOpenProvider = Provider<TonightOpen?>((ref) {
  if (ref.watch(tonightProvider) != null) return null;
  final today = ref.watch(currentDateProvider);
  final days = ref.watch(planProvider).where((day) => day.date == today);
  if (days.isEmpty) {
    return ref.watch(repositoryProvider) is DemoRepository ? TonightOpen.nothingFits : TonightOpen.laterPlan;
  }
  return days.first.free.contains(ref.watch(mainSlotProvider)) ? TonightOpen.free : TonightOpen.nothingFits;
});

/// Which meal card on Today shows its ranges.
enum TodayMeal { breakfast, lunch, dinner }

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
/// nothing logged, prompts on.
class TodayState {
  const TodayState({
    required this.date,
    this.paused = false,
    this.expanded,
    this.breakfast,
    this.lunch,
    this.dinner,
    this.extras = const [],
    this.lunchSkipped = false,
  });

  /// The local date this log belongs to.
  final DateTime date;

  /// "Not today": prompts are paused until tomorrow (0012). Also set by the
  /// emergency screen (0003).
  final bool paused;

  /// The meal card that is open, one at a time. Not stored.
  final TodayMeal? expanded;
  final LoggedMeal? breakfast;
  final LoggedMeal? lunch;

  /// Dinner, logged by "Done cooking" (the cook's own portion) or later.
  final LoggedMeal? dinner;

  /// Snacks and small items, in the order they were added.
  final List<LoggedItem> extras;

  /// "Skip" on the empty lunch card: the card goes for today, without
  /// comment (research/behaviour/02 S2). Not an eating occasion.
  final bool lunchSkipped;

  TodayState copyWith({
    bool? paused,
    TodayMeal? Function()? expanded,
    LoggedMeal? lunch,
    LoggedMeal? dinner,
    List<LoggedItem>? extras,
    bool? lunchSkipped,
  }) => TodayState(
    date: date,
    paused: paused ?? this.paused,
    expanded: expanded == null ? this.expanded : expanded(),
    breakfast: breakfast,
    lunch: lunch ?? this.lunch,
    dinner: dinner ?? this.dinner,
    extras: extras ?? this.extras,
    lunchSkipped: lunchSkipped ?? this.lunchSkipped,
  );
}

/// Today's log, version 2: `{"date": "2026-12-16", "paused": false,
/// "breakfast": {...}?, "lunch": {...}?, "dinner": {...}?, "extras": [...]}`
/// ("dinner" and "lunchSkipped" were added later and are optional, so the
/// format stays 2). Version 1 also
/// held `water` (glasses); water moved to its own log (water_state.dart),
/// which reads that count once, so the step from 1 drops it.
RecordType<TodayState> todayRecord(List<Portion> bowls) => RecordType(
  key: 'today',
  version: 2,
  migrate: (data, from) => {...data}..remove('water'),
  encode: (day) => {
    'date': isoDate(day.date),
    'paused': day.paused,
    if (day.breakfast case final meal?) 'breakfast': meal.toJson(),
    if (day.lunch case final meal?) 'lunch': meal.toJson(),
    if (day.dinner case final meal?) 'dinner': meal.toJson(),
    'extras': [for (final item in day.extras) item.toJson()],
    if (day.lunchSkipped) 'lunchSkipped': true,
  },
  decode: (data) => TodayState(
    date: parseIsoDate(data['date'] as String),
    paused: data['paused'] as bool,
    breakfast: switch (data['breakfast']) {
      final Json meal => LoggedMeal.fromJson(meal, bowls),
      _ => null,
    },
    lunch: switch (data['lunch']) {
      final Json meal => LoggedMeal.fromJson(meal, bowls),
      _ => null,
    },
    dinner: switch (data['dinner']) {
      final Json meal => LoggedMeal.fromJson(meal, bowls),
      _ => null,
    },
    extras: [for (final item in data['extras'] as List<Object?>) LoggedItem.fromJson(item as Json)],
    lunchSkipped: data['lunchSkipped'] as bool? ?? false,
  ),
);

final todayProvider = NotifierProvider<TodayController, TodayState>(TodayController.new);

/// Today's log, kept on the device. A log stored on an earlier date is left
/// behind: the new day starts empty.
class TodayController extends Notifier<TodayState> with PersistedNotifier<TodayState> {
  /// The bowls are the same in every build ([standardBowls]), so today's
  /// log reads without the recipe catalogue: the reminders read it at
  /// start, before the data files are in (phase 3 review finding 10).
  @override
  final RecordType<TodayState> record = todayRecord(standardBowls);

  @override
  TodayState build() {
    final date = ref.watch(currentDateProvider);
    final stored = loadStored();
    return stored != null && stored.date == date ? stored : TodayState(date: date);
  }

  void pause() => state = state.copyWith(paused: true);

  void unpause() => state = state.copyWith(paused: false);

  void toggle(TodayMeal card) => state = state.copyWith(expanded: () => state.expanded == card ? null : card);

  void addItems(Iterable<LoggedItem> items) => state = state.copyWith(extras: [...state.extras, ...items]);

  void logLunch(LoggedMeal meal) => state = state.copyWith(lunch: meal, expanded: () => null);

  void skipLunch() => state = state.copyWith(lunchSkipped: true);

  void logDinner(LoggedMeal meal) => state = state.copyWith(dinner: meal, expanded: () => null);

  /// "Done cooking": [dishId] goes on today's main meal ([mainSlotProvider]:
  /// dinner, or lunch when the person moved the main meal there) at the
  /// person's own bowl and the current time, with Nouri's line back.
  void logDinnerFromCooking(String dishId) {
    final repository = ref.read(repositoryProvider);
    final bowlId = ref.read(settingsProvider).usualBowl;
    final bowl = repository.bowls.firstWhere((b) => b.id == bowlId, orElse: () => repository.bowls[1]);
    final now = ref.read(clockProvider)();
    final time = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final meal = LoggedMeal(dishId: dishId, name: repository.dish(dishId).name, portion: bowl, time: time);
    final feedback = ref.read(logFeedbackProvider);
    final lunch = ref.read(mainSlotProvider) == MealSlot.lunch;
    feedback.log(
      log: () => lunch ? logLunch(meal) : logDinner(meal),
      added: "Enjoy. ${lunch ? 'Lunch' : 'Dinner'} is on today's card at your usual bowl",
      groups: feedback.dishGroups(dishId),
      bottom: ToastOffset.page,
    );
  }
}

/// The photo being logged: which guess the user picked, the sides on the
/// tray and the bowl.
class PhotoLog {
  const PhotoLog({
    required this.guess,
    required this.sides,
    required this.portion,
    required this.photoPortion,
    this.knownBowl = false,
  });

  /// Index into [LogDemo.guesses]; 0 is Nouri's own guess.
  final int guess;

  /// Ids of the ticked sides.
  final Set<String> sides;

  /// The bowl the user confirms.
  final Portion portion;

  /// The bowl Nouri read from the photo: the person's own bowl once it is
  /// known.
  final Portion photoPortion;

  /// The person's bowl is known (Me, or an earlier photo): the flow starts
  /// from it and can skip the size step.
  final bool knownBowl;

  /// Nouri's own guess on a known bowl: one confirm is enough (audit P1).
  bool get oneTap => knownBowl && isNourisGuess;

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
    knownBowl: knownBowl,
  );
}

final photoLogProvider = NotifierProvider<PhotoLogController, PhotoLog>(PhotoLogController.new);

class PhotoLogController extends Notifier<PhotoLog> {
  @override
  PhotoLog build() {
    final bowls = ref.watch(repositoryProvider).bowls;
    final fromPhoto = closestPortion(bowls, LogDemo.photoVolumeMl);
    // Read, not watched: learning the bowl at the end must not reset the
    // photo being confirmed.
    final settings = ref.read(settingsProvider);
    final known = settings.bowlLearned ? bowls.where((b) => b.id == settings.usualBowl).firstOrNull : null;
    final start = known ?? fromPhoto;
    return PhotoLog(
      guess: 0,
      sides: {
        for (final side in LogDemo.sides)
          if (side.spotted) side.id,
      },
      portion: start,
      photoPortion: start,
      knownBowl: known != null,
    );
  }

  /// Puts the confirmed photo on lunch, with Nouri's line back, and learns
  /// the bowl the first time (audit P2: the setting is really written).
  /// With [announce] false (the first bowl, before the Learned screen says
  /// "Saved") the meal is saved at once and its line waits for
  /// [announcePending], so the toast does not cover the Learned screen
  /// (audit pre-pass FSD-2).
  void confirm({bool announce = true}) {
    final meal = toMeal();
    final feedback = ref.read(logFeedbackProvider);
    final line = feedback.log(
      log: () => ref.read(todayProvider.notifier).logLunch(meal),
      added: 'Lunch added: ${meal.name}',
      groups: feedback.dishGroups(LogDemo.photoDishId),
      show: announce,
    );
    // A second confirm (after "Not right? Change the size") keeps the first
    // line: it was worked out against the day before this photo.
    if (!announce && !_pending) {
      _pending = true;
      _pendingLine = line;
    }
    ref.read(settingsProvider.notifier).learnBowl(state.portion.id);
  }

  bool _pending = false;
  String? _pendingLine;

  /// Shows the line a silent [confirm] held back, once.
  void announcePending() {
    if (!_pending) return;
    final added = 'Lunch added: ${state.name}';
    ref.read(toastProvider.notifier).show(_pendingLine == null ? added : '$added. $_pendingLine');
    _pending = false;
    _pendingLine = null;
  }

  /// A new photo: start again from Nouri's reading of it.
  void reset() {
    _pending = false;
    _pendingLine = null;
    ref.invalidateSelf();
  }

  void pickGuess(int index) => state = state.copyWith(guess: index);

  void toggleSide(String id) =>
      state = state.copyWith(sides: state.sides.contains(id) ? ({...state.sides}..remove(id)) : {...state.sides, id});

  void pickPortion(Portion portion) => state = state.copyWith(portion: portion);

  /// The confirmed photo as a meal for today's card.
  LoggedMeal toMeal() =>
      LoggedMeal(dishId: LogDemo.photoDishId, name: state.name, portion: state.portion, time: LogDemo.lunchTime);
}

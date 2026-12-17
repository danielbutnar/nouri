// The plan the Plan tab shows: its length, start day, selected day and the
// user's swaps. The days themselves come from the engine: on real data from
// the planner (planFromLibrary, 0013 Q14; in time slices on the web), kept
// the same from one opening to the next; in the demo from mockup A's
// weekly rotation (buildPlan).
import 'dart:async';
import 'dart:convert';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/demo_repository.dart';
import '../../data/private_data/private_data.dart';
import '../../data/storage/records.dart';
import '../chat_me/household_state.dart';
import '../chat_me/me_state.dart';
import '../food_prefs/food_prefs_state.dart';
import '../onboarding/profile_state.dart';
import 'food_detail_state.dart';
import 'swap_ideas.dart';

@immutable
class PlanSettings {
  const PlanSettings({
    required this.length,
    this.startOffset = 0,
    this.selectedDay = 0,
    this.swaps = const {},
    this.planned = const {},
    this.days,
    this.belowFloor = const {},
    this.floorNotModelled = const {},
  });

  /// Real data, whole days only: day indices whose planned meals stay under
  /// an eater's 0003 daily floor (engine `LibraryPlan.belowDailyFloor`) or
  /// with an eater whose need is not modelled (`floorNotModelled`). Such a
  /// day is never shown as complete.
  final Set<int> belowFloor;
  final Set<int> floorNotModelled;

  /// Days in the plan, one of [planLengths].
  final int length;

  /// First day, in days from today (one of [planStartOffsets]).
  final int startOffset;

  /// The day shown below the day strip, from the plan start.
  final int selectedDay;

  /// The user's swaps by day (from the plan start) and slot.
  final Map<int, Map<MealSlot, String>> swaps;

  /// Real data only: what the planner put in each slot last time (recipe
  /// id, or '' for a free evening), by day from the plan start. Kept, so the
  /// plan does not change each time it is opened.
  final Map<int, Map<MealSlot, String>> planned;

  /// Real data only: the planner's days. Null in the demo.
  final List<PlanDay>? days;

  PlanSettings copyWith({
    int? selectedDay,
    Map<int, Map<MealSlot, String>>? swaps,
    Map<int, Map<MealSlot, String>>? planned,
    List<PlanDay>? days,
    Set<int>? belowFloor,
    Set<int>? floorNotModelled,
  }) => PlanSettings(
    length: length,
    startOffset: startOffset,
    selectedDay: selectedDay ?? this.selectedDay,
    swaps: swaps ?? this.swaps,
    planned: planned ?? this.planned,
    days: days ?? this.days,
    belowFloor: belowFloor ?? this.belowFloor,
    floorNotModelled: floorNotModelled ?? this.floorNotModelled,
  );
}

/// The plan as stored: its first date, length, swaps and (real data) the
/// planner's last choice per slot. The selected day is not stored (the plan
/// opens on its first day).
typedef StoredPlan = ({
  DateTime start,
  int length,
  Map<int, Map<MealSlot, String>> swaps,
  Map<int, Map<MealSlot, String>> planned,
});

Json _encodeSlots(Map<int, Map<MealSlot, String>> byDay) => {
  for (final MapEntry(key: day, value: slots) in byDay.entries)
    '$day': {for (final MapEntry(key: slot, value: dish) in slots.entries) slot.name: dish},
};

Map<int, Map<MealSlot, String>> _decodeSlots(Json? data) => {
  for (final MapEntry(key: day, value: slots) in (data ?? const {}).entries)
    int.parse(day): {
      for (final MapEntry(key: slot, value: dish) in (slots as Json).entries)
        MealSlot.values.byName(slot): dish as String,
    },
};

/// Plan record, version 1: `{"start": "2026-12-16", "length": 7,
/// "swaps": {"1": {"dinner": "pui"}}, "planned": {"0": {"dinner": ""},
/// "1": {"dinner": "carbonara"}}}` (keys: days from the start; "planned"
/// was added with real data and is optional; '' is a free evening).
final planRecord = RecordType<StoredPlan>(
  key: 'plan',
  version: 1,
  encode: (plan) => {
    'start': isoDate(plan.start),
    'length': plan.length,
    'swaps': _encodeSlots(plan.swaps),
    if (plan.planned.isNotEmpty) 'planned': _encodeSlots(plan.planned),
  },
  decode: (data) {
    final length = data['length'] as int;
    if (!planLengths.contains(length)) throw FormatException('Unknown plan length $length');
    return (
      start: parseIsoDate(data['start'] as String),
      length: length,
      swaps: _decodeSlots(data['swaps'] as Json),
      planned: _decodeSlots(data['planned'] as Json?),
    );
  },
);

final planSettingsProvider = NotifierProvider<PlanController, PlanSettings>(PlanController.new);

/// Which meals Nouri plans (0013 Q2): one main meal a day, dinner by
/// default or lunch; the other main meal "with one tap" ([second]);
/// breakfasts only when the person adds them; whole days (all three) only
/// when asked, never pushed. Snacks are never planned, and nothing unplanned
/// is shown as a gap. One record per plan: the household's plan when a
/// household exists (0013 Q11, 0014: any adult can change it).
@immutable
class PlanMeals {
  const PlanMeals({this.breakfasts = false, this.mainAtLunch = false, this.second = false});

  /// "Add breakfasts": a breakfast is planned each day too.
  final bool breakfasts;

  /// "Main meal = lunch": the main meal is planned at lunch, not dinner.
  final bool mainAtLunch;

  /// "Add lunch" (main meal at dinner) or "Add dinner" (main meal at lunch):
  /// the other main meal is planned each day too.
  final bool second;

  /// The main meal's slot.
  MealSlot get main => mainAtLunch ? MealSlot.lunch : MealSlot.dinner;

  /// The other main meal's slot ([second]).
  MealSlot get other => mainAtLunch ? MealSlot.dinner : MealSlot.lunch;

  /// "Plan whole days": breakfast, lunch and dinner.
  bool get wholeDays => second && breakfasts;

  /// The planner's slots, the main meal first.
  List<MealSlot> get slots => [main, if (second) other, if (breakfasts) MealSlot.breakfast];

  PlanMeals copyWith({bool? breakfasts, bool? mainAtLunch, bool? second}) => PlanMeals(
    breakfasts: breakfasts ?? this.breakfasts,
    mainAtLunch: mainAtLunch ?? this.mainAtLunch,
    second: second ?? this.second,
  );

  /// "Plan whole days" switched [on] (both other meals on) or off (both off).
  PlanMeals withWholeDays(bool on) => copyWith(second: on, breakfasts: on);

  @override
  bool operator ==(Object other) =>
      other is PlanMeals &&
      other.breakfasts == breakfasts &&
      other.mainAtLunch == mainAtLunch &&
      other.second == second;

  @override
  int get hashCode => Object.hash(breakfasts, mainAtLunch, second);

  @override
  String toString() => 'PlanMeals(${slots.map((s) => s.name).join(', ')})';
}

/// Storage key `planMeals`, version 1: `{"breakfasts": true, "mainAtLunch":
/// false, "second": false}` ("second" added 2026-12-17 and optional, so a
/// record stored before it reads as the main meal alone). Absent until the
/// person changes the default.
final planMealsRecord = RecordType<PlanMeals>(
  key: 'planMeals',
  version: 1,
  encode: (meals) => {'breakfasts': meals.breakfasts, 'mainAtLunch': meals.mainAtLunch, 'second': meals.second},
  decode: (data) => PlanMeals(
    breakfasts: data['breakfasts'] as bool? ?? false,
    mainAtLunch: data['mainAtLunch'] as bool? ?? false,
    second: data['second'] as bool? ?? false,
  ),
);

final planMealsProvider = NotifierProvider<PlanMealsController, PlanMeals>(PlanMealsController.new);

class PlanMealsController extends Notifier<PlanMeals> with PersistedNotifier<PlanMeals> {
  @override
  RecordType<PlanMeals> get record => planMealsRecord;

  @override
  PlanMeals build() => loadStored() ?? const PlanMeals();

  /// Plans [meals] from now on. When the main meal moves (dinner to lunch or
  /// back), the plan forgets what it kept for both slots: the main meal's
  /// cooking days come from the kept main meals, so a lunch kept on every
  /// day as the other meal would otherwise make every day a cooking day.
  void set(PlanMeals meals) {
    if (meals == state) return;
    if (meals.main != state.main) _forget({state.main, meals.main});
    state = meals;
  }

  /// Removes what the stored plan kept in [slots] (swaps stay: the person
  /// chose them). Written before [state] changes, so the plan made next
  /// reads the record without them (reads come from memory, 0009).
  void _forget(Set<MealSlot> slots) {
    final records = ref.read(userRecordsProvider);
    final plan = records.load(planRecord);
    if (plan == null || plan.planned.isEmpty) return;
    unawaited(
      records
          .save(planRecord, (
            start: plan.start,
            length: plan.length,
            swaps: plan.swaps,
            planned: withoutSlots(plan.planned, slots),
          ))
          .catchError((Object error) => debugPrint('Nouri: could not save the plan ($error).')),
    );
  }
}

/// [byDay] without [slots] (a day left with nothing is dropped).
Map<int, Map<MealSlot, String>> withoutSlots(Map<int, Map<MealSlot, String>> byDay, Set<MealSlot> slots) => {
  for (final MapEntry(key: day, value: kept) in byDay.entries)
    if ({
          for (final MapEntry(key: slot, value: id) in kept.entries)
            if (!slots.contains(slot)) slot: id,
        }
        case final rest when rest.isNotEmpty)
      day: rest,
};

/// Whether the person (or the household) has chosen what to plan: the
/// What-to-plan card opens in full until then (0013 Q2, "pre-filled on the
/// first plan").
final planMealsChosenProvider = Provider<bool>((ref) {
  ref.watch(planMealsProvider);
  return ref.watch(userRecordsProvider).load(planMealsRecord) != null;
});

/// The planned meals besides the main one (the other main meal, breakfasts)
/// for which too few of Nouri's recipes fit the eaters' rules on the plan's
/// days (engine [SlotSupply]): the plan says so plainly ("Only 3 breakfasts
/// fit your settings, so some days repeat"), never pads them with another
/// meal's dishes and never shows them as a gap (0013 Q2). The main meal has
/// its own free days and "still open" card. Empty in the demo and while a
/// plan is being made in slices.
final slotSupplyProvider = Provider<List<SlotSupply>>((ref) {
  final library = ref.watch(repositoryProvider.select((r) => r.library));
  if (library == null) return const [];
  final meals = ref.watch(planMealsProvider);
  if (meals.slots.length < 2) return const [];
  final days = ref.watch(planProvider);
  // The few milliseconds while a plan is made in slices: nothing to judge.
  if (days.every((day) => day.meals.isEmpty && day.free.isEmpty)) return const [];
  final eaters = ref.watch(planEatersProvider);
  final overrides = ref.watch(foodOverridesProvider);
  return [
    for (final slot in meals.slots.skip(1))
      if (SlotSupply(
            slot: slot,
            fitting: recipesFittingSlot(
              library,
              start: days.first.date,
              length: days.length,
              slot: slot,
              eaters: eaters,
              overrides: overrides,
            ).length,
            days: days.length,
            emptyDays: days.where((day) => day.meal(slot) == null).length,
          )
          case final supply when supply.limited)
        supply,
  ];
});

/// Whether the planner runs in time slices, yielding to the screen between
/// them (0013 Q14): on the web, where the engine shares the screen's one
/// thread. The plan is the same either way (engine `LibraryPlanRun`); on the
/// other platforms it is made at once, as before.
final planInSlicesProvider = Provider<bool>((ref) => kIsWeb);

/// The person's own hard rules for planned dishes (0013 Q14 hard filters;
/// 0002 #9 Orthodox fasting): their eating pattern and fasting answer, their
/// conditions (kept only with consent; coeliac disease rules out gluten) and
/// the allergens they avoid. No medicine rule yet: the bundled medicine list
/// (0007) is not in, so the engine's medicine predicate stays empty.
final dietRulesProvider = Provider<DietRules>(
  (ref) => DietRules.of(
    ref.watch(profileProvider),
    allergens: ref.watch(foodPreferencesProvider.select((p) => p.allergens.keys.toSet())),
  ),
);

/// Everyone at the table, as the planner sees them (0013 Q14: "for
/// households, every eater's hard rules"; 0014 point 6): the person first,
/// with their own rules ([dietRulesProvider]), pregnancy, food preferences
/// and pot share; then each other household member with the food facts
/// recorded for them and their share (engine `householdEaters`). A dish is
/// planned only when it passes every eater's rules and every eater's 0003
/// daily upper limits (salt; caffeine in pregnancy and while
/// breastfeeding), an unknown amount never counting as under a limit. A
/// real household is the person alone until sync can invite others (0014),
/// so for now only the person's rules act; no screen records another
/// member's food facts yet. No medicine rule: a typed medicine name is
/// never turned into a rule (0007's list is not in; never diagnose).
final planEatersProvider = Provider<List<LibraryEater>>(
  (ref) => householdEaters(
    ref.watch(householdProvider),
    owner: LibraryEater(
      id: 'eater',
      rules: ref.watch(dietRulesProvider),
      pregnancy: ref.watch(profileProvider.select((p) => p.pregnancy)) ?? Pregnancy.none,
      allows: ref.watch(dishAllowedProvider),
      // The engine's age (the salt ceiling) and 0003 calorie floor for the
      // person (independent review of phase 3, findings 18 and 21).
      age: SafetyGates.of(ref.watch(profileProvider), ref.read(clockProvider)()).age,
      dailyEnergyFloor: dailyEnergyFloorOf(ref.watch(profileProvider), ref.read(clockProvider)()),
      // 0003 part 4.2 "no deficit at all": a day at the floor is not complete.
      noDeficit: noDeficitOf(ref.watch(profileProvider), ref.read(clockProvider)()),
    ),
  ),
);

/// The plan's settings, kept on the device. A plan saved on an earlier day
/// rolls forward to start today (engine `rollPlan`), keeping each swap (and
/// each planned dish) on its date.
///
/// On real data the controller also makes the plan (planFromLibrary): when
/// it opens, and again when the person swaps, changes the length, or
/// changes something the plan depends on (food preferences, pregnancy, eating
/// pattern, fasting, conditions, the household ([planEatersProvider]), the private recipes, a loaded price pack and
/// the chosen chain: the budget tier, 0013 Q14 T5). Each slot keeps its dish while that dish still exists
/// and is allowed; a stored id that has left the catalogue is dropped, never
/// an error. On the web ([planInSlicesProvider]) the planner runs in time
/// slices, yielding to the screen between them (0013 Q14): the dates show at
/// once and the same plan follows a few milliseconds later.
class PlanController extends Notifier<PlanSettings> {
  late DateTime _today;

  @override
  PlanSettings build() {
    _today = ref.watch(currentDateProvider);
    final stored = ref.watch(userRecordsProvider).load(planRecord);
    // The library, not the repository: the repository is rebuilt when the
    // person's own food values change, which do not change the library.
    final library = ref.watch(repositoryProvider.select((r) => r.library));
    PlanSettings settings;
    if (stored == null) {
      settings = PlanSettings(length: ref.read(repositoryProvider).planLength);
    } else {
      final rolled = rollPlan(start: stored.start, swaps: stored.swaps, today: _today);
      final planned = rollPlan(start: stored.start, swaps: stored.planned, today: _today).swaps;
      settings = PlanSettings(
        length: stored.length,
        startOffset: daysBetween(_today, rolled.start),
        swaps: rolled.swaps,
        planned: planned,
      );
    }
    if (library == null) return settings;
    final run = _start(
      settings,
      library,
      eaters: ref.watch(planEatersProvider),
      overrides: ref.watch(foodOverridesProvider),
      meals: ref.watch(planMealsProvider).slots,
      prices: ref.watch(privateDataProvider.select((p) => p.pricePack)),
      store: ref.watch(settingsProvider.select((s) => s.store)),
    );
    // Keep what the planner chose, so the next opening shows the same plan.
    // Nothing is stored before setup is finished (or right after "Delete all
    // my data"): the device then holds no record until the person answers.
    final setUp = ref.watch(profileProvider.select((p) => p.isComplete));
    bool changed(PlanSettings made) => setUp && (stored == null || _key(made.planned) != _key(stored.planned));
    if (ref.watch(planInSlicesProvider)) {
      _inSlices(run, save: changed);
      return settings.copyWith(days: _waiting(settings));
    }
    _job++;
    final made = _made(settings, run.complete());
    if (changed(made)) _save(made);
    return made;
  }

  /// The plan's runs: a sliced run applies its plan only while it is the latest.
  int _job = 0;

  LibraryPlanRun _start(
    PlanSettings settings,
    RecipeLibrary library, {
    required List<LibraryEater> eaters,
    required Map<int, Map<String, double>> overrides,
    required List<MealSlot> meals,
    required PricePack? prices,
    required Store store,
  }) => startLibraryPlan(
    library,
    start: addDays(_today, settings.startOffset),
    length: settings.length,
    swaps: settings.swaps,
    planned: settings.planned,
    eaters: eaters,
    overrides: overrides,
    meals: meals,
    prices: prices,
    store: store,
  );

  static PlanSettings _made(PlanSettings settings, LibraryPlan plan) => settings.copyWith(
    planned: plan.planned,
    days: plan.days,
    belowFloor: plan.belowDailyFloor,
    floorNotModelled: plan.floorNotModelled,
  );

  /// The days shown while the first plan is being made in slices: the dates,
  /// nothing planned yet (a few milliseconds).
  List<PlanDay> _waiting(PlanSettings settings) => [
    for (var d = 0; d < settings.length; d++)
      PlanDay(date: addDays(_today, settings.startOffset + d), meals: const [], fixed: d < fixedDays),
  ];

  /// Runs [run] in slices, yielding to the screen between them, then shows
  /// its plan (and saves it when [save] says so). A newer run, or a rebuild,
  /// cancels it.
  void _inSlices(LibraryPlanRun run, {required bool Function(PlanSettings made) save}) {
    final job = ++_job;
    bool stale() => job != _job || !ref.mounted;
    unawaited(
      run
          .inSlices(cancelled: stale)
          .then((plan) {
            if (plan == null || stale()) return;
            final made = _made(state, plan);
            super.state = made;
            if (save(made)) _save(made);
          })
          .catchError((Object error) => debugPrint('Nouri: could not make the plan ($error).')),
    );
  }

  /// The plan made again from [settings], on real data; unchanged in the
  /// demo. In slices, [settings] (with the last days) shows until the new
  /// plan is made.
  PlanSettings _remade(PlanSettings settings) {
    final library = ref.read(repositoryProvider).library;
    if (library == null) return settings;
    final run = _start(
      settings,
      library,
      eaters: ref.read(planEatersProvider),
      overrides: ref.read(foodOverridesProvider),
      meals: ref.read(planMealsProvider).slots,
      prices: ref.read(privateDataProvider).pricePack,
      store: ref.read(settingsProvider).store,
    );
    if (ref.read(planInSlicesProvider)) {
      _inSlices(run, save: (_) => true);
      return settings.days == null || settings.days!.length != settings.length
          ? settings.copyWith(days: _waiting(settings))
          : settings;
    }
    _job++;
    return _made(settings, run.complete());
  }

  static String _key(Map<int, Map<MealSlot, String>> byDay) => jsonEncode(_encodeSlots(byDay));

  @override
  set state(PlanSettings value) {
    super.state = value;
    // Every change is saved; the selected day is not part of the record.
    _save(value);
  }

  void _save(PlanSettings value) => unawaited(
    ref
        .read(userRecordsProvider)
        .save(planRecord, (
          start: addDays(_today, value.startOffset),
          length: value.length,
          swaps: value.swaps,
          planned: value.planned,
        ))
        .catchError((Object error) => debugPrint('Nouri: could not save the plan ($error).')),
  );

  void select(int day) => state = state.copyWith(selectedDay: day.clamp(0, state.length - 1));

  /// Rebuilds the plan: a new length and start, the first day selected and
  /// earlier swaps dropped (they belonged to other dates). On real data the
  /// planner makes a new plan.
  void apply({required int length, required int startOffset}) =>
      state = _remade(PlanSettings(length: length, startOffset: startOffset));

  void swap({required int day, required MealSlot slot, required String dishId}) => state = _remade(
    state.copyWith(
      swaps: withSwap(state.swaps, day: day, slot: slot, dishId: dishId),
    ),
  );
}

/// The first day of the plan.
final planStartProvider = Provider<DateTime>(
  (ref) => addDays(ref.watch(currentDateProvider), ref.watch(planSettingsProvider.select((s) => s.startOffset))),
);

/// The dishes that can fill each planned slot when food preferences rule
/// out the rotation's dish.
final planPools = {
  MealSlot.breakfast: swapPool(MealSlot.breakfast),
  MealSlot.lunch: swapPool(MealSlot.lunch),
  MealSlot.dinner: swapPool(MealSlot.dinner),
};

/// The plan's days, built by the engine. A dish with something the person
/// avoids or dislikes is never planned (food_prefs_state.dart).
final planProvider = Provider<List<PlanDay>>((ref) {
  final days = ref.watch(planSettingsProvider.select((s) => s.days));
  if (days != null) return days;
  final repository = ref.watch(repositoryProvider) as DemoRepository;
  final settings = ref.watch(planSettingsProvider);
  return buildPlan(
    start: ref.watch(planStartProvider),
    length: settings.length,
    rotation: repository.planRotation,
    swaps: settings.swaps,
    rotationStart: repository.rotationStart,
    times: DemoRepository.mealTimes,
    allows: ref.watch(dishAllowedProvider),
    pools: planPools,
  );
});

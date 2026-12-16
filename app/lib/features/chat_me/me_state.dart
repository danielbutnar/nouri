// The person's settings from Me. Other screens read them: the tab bar reads
// the language, Today and Recipe the numbers switch, Shop the store, the
// photo flow the usual bowl. Real storage (0009) replaces the defaults.
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_repository.dart';
import '../../data/storage/records.dart';
import '../food_prefs/food_prefs_state.dart';
import '../today_log/log_demo.dart';

/// App language. Dish names stay Romanian in both.
enum Language { romanian, english }

/// How Nouri addresses the person in Romanian.
enum Address { informal, formal }

/// Reminders a day the person can choose (0012: 0 to 3).
const maxReminders = 3;

/// The stores a new person starts with: mockup A's three. A starting point
/// with a change control (0013 rule 5), changed in Me › Stores.
const defaultStores = [Store.lidl, Store.kaufland, Store.auchan];

@immutable
class Settings {
  const Settings({
    this.numbers = true,
    this.language = Language.english,
    this.address = Address.informal,
    this.reminders = 1,
    this.store = Store.lidl,
    this.stores = defaultStores,
    required this.usualBowl,
    this.bowlLearned = false,
    this.garmin = false,
  });

  /// kcal and protein ranges on cards, one tap down.
  final bool numbers;
  final Language language;
  final Address address;

  /// Non-safety reminders a day, 0 to [maxReminders]. Default 1 (0012
  /// "Reminders, decided from the evidence").
  final int reminders;

  /// Store whose prices the shopping list shows: the default, kept until
  /// the person changes it, on Shop or in Me (0013 Q8). Always one of
  /// [stores].
  final Store store;

  /// The person's stores, in their order: the chains Shop offers. Never
  /// empty.
  final List<Store> stores;

  /// Id of the bowl Nouri learned from photos (`small`, `usual`, `large`).
  final String usualBowl;

  /// Whether [usualBowl] was confirmed: by the first photo's bowl, or in
  /// Me. Until then it is only Nouri's reading of a photo, and the photo
  /// flow asks the size; after it, the flow starts from this bowl and skips
  /// the size step when Nouri is fairly sure (audit P1, M5).
  final bool bowlLearned;

  /// Kept from earlier versions; no Garmin connection exists yet, so
  /// nothing reads it and Me says so (audit M4). Off.
  final bool garmin;

  Settings copyWith({
    bool? numbers,
    Language? language,
    Address? address,
    int? reminders,
    Store? store,
    List<Store>? stores,
    String? usualBowl,
    bool? bowlLearned,
    bool? garmin,
  }) => Settings(
    numbers: numbers ?? this.numbers,
    language: language ?? this.language,
    address: address ?? this.address,
    reminders: reminders ?? this.reminders,
    store: store ?? this.store,
    stores: stores ?? this.stores,
    usualBowl: usualBowl ?? this.usualBowl,
    bowlLearned: bowlLearned ?? this.bowlLearned,
    garmin: garmin ?? this.garmin,
  );
}

/// Settings, version 3: every field of [Settings], enums by name.
/// Version 1 also held `avoid`, the six dislikes of the first build; they
/// moved to the food preferences record (food_prefs_state.dart), which
/// carries them over, so the step from 1 drops nothing else. Version 3
/// added `stores`; versions 1 and 2 had the three fixed stores, which a
/// record from them keeps.
final settingsRecord = RecordType<Settings>(
  key: 'settings',
  version: 3,
  migrate: (data, from) => {
    ...data,
    'stores': [for (final store in defaultStores) store.name],
  },
  encode: (s) => {
    'numbers': s.numbers,
    'language': s.language.name,
    'address': s.address.name,
    'reminders': s.reminders,
    'store': s.store.name,
    'stores': [for (final store in s.stores) store.name],
    'usualBowl': s.usualBowl,
    'bowlLearned': s.bowlLearned,
    'garmin': s.garmin,
  },
  decode: (data) => Settings(
    numbers: data['numbers'] as bool,
    language: Language.values.byName(data['language'] as String),
    address: Address.values.byName(data['address'] as String),
    reminders: (data['reminders'] as int).clamp(0, maxReminders),
    store: Store.values.byName(data['store'] as String),
    stores: _readStores(data['stores'] as List<Object?>, Store.values.byName(data['store'] as String)),
    usualBowl: data['usualBowl'] as String,
    // Added later, optional: a record without it has not learned a bowl.
    bowlLearned: data['bowlLearned'] as bool? ?? false,
    garmin: data['garmin'] as bool,
  ),
);

/// Stored store names, unknown ones dropped and repeats removed; [store]
/// is added if missing, so the list is never empty and holds the default.
List<Store> _readStores(List<Object?> names, Store store) {
  final byName = Store.values.asNameMap();
  final stores = <Store>[for (final name in names) ?byName[name]];
  final unique = <Store>{...stores, store};
  return List.unmodifiable(unique);
}

final settingsProvider = NotifierProvider<SettingsController, Settings>(SettingsController.new);

class SettingsController extends Notifier<Settings> with PersistedNotifier<Settings> {
  @override
  RecordType<Settings> get record => settingsRecord;

  @override
  Settings build() {
    // Food preferences first: they carry over the dislikes an old settings
    // record held, before a changed setting is saved without them.
    ref.read(foodPreferencesProvider);
    final stored = loadStored();
    if (stored != null) return stored;
    // Until the person picks one, the usual bowl is the one learned from
    // their photos.
    final learned = closestPortion(ref.watch(repositoryProvider).bowls, LogDemo.photoVolumeMl);
    return Settings(usualBowl: learned.id);
  }

  void toggleNumbers() => state = state.copyWith(numbers: !state.numbers);

  void setLanguage(Language language) => state = state.copyWith(language: language);

  void setAddress(Address address) => state = state.copyWith(address: address);

  void setReminders(int count) => state = state.copyWith(reminders: count.clamp(0, maxReminders));

  void fewerReminders() => state = state.copyWith(reminders: (state.reminders - 1).clamp(0, maxReminders));

  void moreReminders() => state = state.copyWith(reminders: (state.reminders + 1).clamp(0, maxReminders));

  /// Makes [store] the default; a store not in the list yet joins it.
  void setStore(Store store) => state = state.copyWith(
    store: store,
    stores: state.stores.contains(store) ? null : List.unmodifiable([...state.stores, store]),
  );

  /// Adds [store] at the end of the list.
  void addStore(Store store) {
    if (state.stores.contains(store)) return;
    state = state.copyWith(stores: List.unmodifiable([...state.stores, store]));
  }

  /// Removes [store]. The last store stays (Shop needs one); removing the
  /// default makes the first remaining store the default.
  void removeStore(Store store) {
    if (state.stores.length < 2 || !state.stores.contains(store)) return;
    final rest = List<Store>.unmodifiable(state.stores.where((s) => s != store));
    state = state.copyWith(stores: rest, store: state.store == store ? rest.first : null);
  }

  /// Moves [store] [by] places (negative: up), within the list.
  void moveStore(Store store, int by) {
    final from = state.stores.indexOf(store);
    if (from < 0) return;
    final to = (from + by).clamp(0, state.stores.length - 1);
    if (to == from) return;
    final order = [...state.stores]..removeAt(from);
    order.insert(to, store);
    state = state.copyWith(stores: List.unmodifiable(order));
  }

  /// The person sets their bowl in Me: from now on it is known.
  void setUsualBowl(String id) => state = state.copyWith(usualBowl: id, bowlLearned: true);

  /// The first photo's confirmed bowl becomes the person's bowl. Later
  /// photos with another size change only that meal.
  void learnBowl(String id) {
    if (state.bowlLearned) return;
    state = state.copyWith(usualBowl: id, bowlLearned: true);
  }
}

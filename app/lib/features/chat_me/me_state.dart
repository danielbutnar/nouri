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

@immutable
class Settings {
  const Settings({
    this.numbers = true,
    this.language = Language.english,
    this.address = Address.informal,
    this.reminders = 1,
    this.store = Store.lidl,
    required this.usualBowl,
    this.garmin = true,
  });

  /// kcal and protein ranges on cards, one tap down.
  final bool numbers;
  final Language language;
  final Address address;

  /// Non-safety reminders a day, 0 to [maxReminders]. Default 1 (0012
  /// "Reminders, decided from the evidence").
  final int reminders;

  /// Store whose prices the shopping list shows.
  final Store store;

  /// Id of the bowl Nouri learned from photos (`small`, `usual`, `large`).
  final String usualBowl;

  /// Garmin steps and activity on Today.
  final bool garmin;

  Settings copyWith({
    bool? numbers,
    Language? language,
    Address? address,
    int? reminders,
    Store? store,
    String? usualBowl,
    bool? garmin,
  }) => Settings(
    numbers: numbers ?? this.numbers,
    language: language ?? this.language,
    address: address ?? this.address,
    reminders: reminders ?? this.reminders,
    store: store ?? this.store,
    usualBowl: usualBowl ?? this.usualBowl,
    garmin: garmin ?? this.garmin,
  );
}

/// Settings, version 2: every field of [Settings], enums by name.
/// Version 1 also held `avoid`, the six dislikes of the first build; they
/// moved to the food preferences record (food_prefs_state.dart), which
/// carries them over, so the step from 1 drops nothing else.
final settingsRecord = RecordType<Settings>(
  key: 'settings',
  version: 2,
  migrate: (data, from) => data,
  encode: (s) => {
    'numbers': s.numbers,
    'language': s.language.name,
    'address': s.address.name,
    'reminders': s.reminders,
    'store': s.store.name,
    'usualBowl': s.usualBowl,
    'garmin': s.garmin,
  },
  decode: (data) => Settings(
    numbers: data['numbers'] as bool,
    language: Language.values.byName(data['language'] as String),
    address: Address.values.byName(data['address'] as String),
    reminders: (data['reminders'] as int).clamp(0, maxReminders),
    store: Store.values.byName(data['store'] as String),
    usualBowl: data['usualBowl'] as String,
    garmin: data['garmin'] as bool,
  ),
);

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

  void setStore(Store store) => state = state.copyWith(store: store);

  void setUsualBowl(String id) => state = state.copyWith(usualBowl: id);

  void toggleGarmin() => state = state.copyWith(garmin: !state.garmin);
}

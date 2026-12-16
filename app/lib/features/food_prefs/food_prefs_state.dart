// The person's food preferences (likes, dislikes and the separate avoid
// list), kept on the device, and what they mean for each dish. The engine
// owns the food list and the rules (engine food/); this file stores the
// choices and hands the planner a yes or no per dish.
//
// Behaviour evidence: letting people choose, and building the plan from
// what they choose, raises adherence (research/behaviour/conditions/
// other-and-model.md finding 8: accommodating preferences, OR 1.79 for
// fewer drop-outs; "safe foods" and sensory needs are preferences the
// planner respects). Dislikes are picked from a list, never typed (0002).
// Avoided foods are a hard filter (0008, 0013 Q14); a dislike is never
// suggested either. Nouri never comments on how many foods someone avoids
// and never infers anything from it (0003 part 2.3, other-and-model B6).
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_repository.dart';
import '../../data/storage/records.dart';

/// The food list (several hundred foods; engine food/taxonomy_data.dart).
final foodTaxonomyProvider = Provider<FoodTaxonomy>((ref) => FoodTaxonomy.standard);

/// Food preferences, version 1:
/// `{"foods": {"tuna": {"choice": "avoid", "reason": "allergy"}}, "allergens": {"milk": "intolerance"}}`.
/// Ids no longer in the food list are dropped on reading.
final foodPreferencesRecord = RecordType<FoodPreferences>(
  key: 'foodPreferences',
  version: 1,
  encode: (p) => {
    'foods': {
      for (final MapEntry(key: id, value: mark) in p.foods.entries)
        id: {'choice': mark.choice.name, 'reason': ?mark.reason?.name},
    },
    'allergens': {for (final MapEntry(key: a, value: reason) in p.allergens.entries) a.name: reason.name},
  },
  decode: (data) {
    final taxonomy = FoodTaxonomy.standard;
    return FoodPreferences(
      foods: {
        for (final MapEntry(key: id, value: mark) in (data['foods'] as Json).entries)
          if (taxonomy.contains(id)) id: _decodeMark(mark as Json),
      },
      allergens: {
        for (final MapEntry(key: name, value: reason) in (data['allergens'] as Json).entries)
          Allergen.values.byName(name): AvoidReason.values.byName(reason as String),
      },
    );
  },
);

FoodMark _decodeMark(Json json) {
  final choice = FoodChoice.values.byName(json['choice'] as String);
  final reason = json['reason'] as String?;
  if (choice == FoodChoice.avoid) {
    return FoodMark.avoid(reason == null ? AvoidReason.allergy : AvoidReason.values.byName(reason));
  }
  return FoodMark(choice);
}

/// The six dislikes of the first build (Me, mockup A) and their place in
/// the food list. They were stored in the settings record as `avoid`.
const legacyDislikeFoods = {
  'ficat': 'liver',
  'ciuperci': 'mushrooms',
  'coriandru': 'coriander',
  'peste': 'bony-fish',
  'telemea': 'telemea',
  'ardei': 'chili-pepper',
};

/// Reads only the old `avoid` list of a settings record of any version.
final _legacyDislikesRecord = RecordType<List<String>>(
  key: 'settings',
  version: 1 << 20,
  migrate: (data, from) => data,
  encode: (ids) => {'avoid': ids},
  decode: (data) => [for (final id in (data['avoid'] as List<Object?>?) ?? const []) id as String],
);

/// One change, so it can be undone: the preferences before it, and what changed.
typedef FoodChange = ({FoodPreferences before, String label});

final foodPreferencesProvider = NotifierProvider<FoodPreferencesController, FoodPreferences>(
  FoodPreferencesController.new,
);

class FoodPreferencesController extends Notifier<FoodPreferences> with PersistedNotifier<FoodPreferences> {
  @override
  RecordType<FoodPreferences> get record => foodPreferencesRecord;

  @override
  FoodPreferences build() {
    final stored = loadStored();
    if (stored != null) return stored;
    // The first build kept six dislikes in the settings record; carry them
    // over once, as dislikes.
    final records = ref.watch(userRecordsProvider);
    final legacy = records.load(_legacyDislikesRecord) ?? const [];
    if (legacy.isEmpty) return FoodPreferences.none;
    var migrated = FoodPreferences.none;
    for (final old in legacy) {
      if (legacyDislikeFoods[old] case final id?) migrated = migrated.withFood(id, const FoodMark.dislike());
    }
    unawaited(
      records
          .save(record, migrated)
          .catchError((Object error) => debugPrint('Nouri: could not save "${record.key}" ($error).')),
    );
    return migrated;
  }

  /// Marks [id] (null clears it). [label] says what changed, for undo.
  void setFood(String id, FoodMark? mark, {required String label}) {
    if (state.foods[id] == mark) return;
    _remember(label);
    state = state.withFood(id, mark);
  }

  /// Avoids [allergen] for [reason] (null: no longer avoided).
  void setAllergen(Allergen allergen, AvoidReason? reason, {required String label}) {
    if (state.allergens[allergen] == reason) return;
    _remember(label);
    state = state.withAllergen(allergen, reason);
  }

  /// Puts back the preferences from before the last change.
  void undo() {
    final history = ref.read(foodHistoryProvider.notifier);
    final last = history.pop();
    if (last != null) state = last.before;
  }

  void _remember(String label) => ref.read(foodHistoryProvider.notifier).push((before: state, label: label));
}

/// Changes made since the app opened, newest last (not stored: undo is for
/// the moment, the choices themselves are stored).
final foodHistoryProvider = NotifierProvider<FoodHistory, List<FoodChange>>(FoodHistory.new);

class FoodHistory extends Notifier<List<FoodChange>> {
  @override
  List<FoodChange> build() {
    // A fresh store (after "Delete all my data") has nothing to undo.
    ref.watch(userRecordsProvider);
    return const [];
  }

  void push(FoodChange change) => state = [...state, change];

  FoodChange? pop() {
    if (state.isEmpty) return null;
    final last = state.last;
    state = state.sublist(0, state.length - 1);
    return last;
  }
}

/// How every dish fares against the person's food preferences, by dish id.
/// A dish without a recipe has no known foods and is taken as fine.
final dishFitProvider = Provider<Map<String, FoodCheck>>((ref) {
  final taxonomy = ref.watch(foodTaxonomyProvider);
  final preferences = ref.watch(foodPreferencesProvider);
  final repository = ref.watch(repositoryProvider);
  return {
    for (final id in repository.dishes.keys)
      id: repository.recipes[id] == null
          ? const FoodCheck(fit: Fit.ok)
          : taxonomy.check(repository.recipes[id]!.foods, preferences),
  };
});

/// Whether Nouri may suggest a dish: nothing in it is avoided or disliked.
final dishAllowedProvider = Provider<bool Function(String dishId)>((ref) {
  final fits = ref.watch(dishFitProvider);
  return (id) => fits[id]?.isOk ?? true;
});

/// How many liked foods a dish has (suggestions with more come first).
final dishLikesProvider = Provider<int Function(String dishId)>((ref) {
  final fits = ref.watch(dishFitProvider);
  return (id) => fits[id]?.liked ?? 0;
});

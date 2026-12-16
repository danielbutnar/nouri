// The shopping list's state: what is in the basket and what ran out at home.
// The shop prices come from is the person's setting (Me, settingsProvider),
// so switching it here or in Me is the same choice (0013 Q8: one shop, kept
// until the person changes it). The lines follow the plan's fixed days
// (linesForPlan), so a swap on Plan changes the list. Every number on the
// list comes from the engine (summarizeList); this file only holds the
// person's choices.
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_repository.dart';
import '../../data/storage/records.dart';
import '../chat_me/me_state.dart';
import '../plan_recipe/plan_state.dart';
import 'shared_list.dart';

@immutable
class ShopChoices {
  const ShopChoices({this.inBasket = const {}, this.ranOut = const {}, this.haveIt = const {}});

  /// Ids of the lines ticked off in the shop.
  final Set<String> inBasket;

  /// Ids of the lines whose home amount ran out.
  final Set<String> ranOut;

  /// Ids of the lines the person confirmed are at home. Lines Nouri only
  /// assumes are at home show under "Check at home" until then (0013 Q6: a
  /// false "have it" breaks the meal at cooking time).
  final Set<String> haveIt;

  ShopChoices copyWith({Set<String>? inBasket, Set<String>? ranOut, Set<String>? haveIt}) =>
      ShopChoices(inBasket: inBasket ?? this.inBasket, ranOut: ranOut ?? this.ranOut, haveIt: haveIt ?? this.haveIt);
}

/// Shopping ticks, version 1: `{"inBasket": ["rosii"], "ranOut": [],
/// "haveIt": []}` ("haveIt" was added later and is optional).
final shopRecord = RecordType<ShopChoices>(
  key: 'shop',
  version: 1,
  encode: (choices) => {
    'inBasket': [...choices.inBasket],
    'ranOut': [...choices.ranOut],
    if (choices.haveIt.isNotEmpty) 'haveIt': [...choices.haveIt],
  },
  decode: (data) => ShopChoices(
    inBasket: {for (final id in data['inBasket'] as List<Object?>) id as String},
    ranOut: {for (final id in data['ranOut'] as List<Object?>) id as String},
    haveIt: {for (final id in data['haveIt'] as List<Object?>? ?? const []) id as String},
  ),
);

final shopChoicesProvider = NotifierProvider<ShopController, ShopChoices>(ShopController.new);

class ShopController extends Notifier<ShopChoices> with PersistedNotifier<ShopChoices> {
  @override
  RecordType<ShopChoices> get record => shopRecord;

  @override
  ShopChoices build() => loadStored() ?? const ShopChoices();

  void toggleBasket(String lineId) => state = state.copyWith(inBasket: _toggled(state.inBasket, lineId));

  /// "Ran out" and "I have it" on a line with something at home. Either
  /// way the person has checked it.
  void toggleRanOut(String lineId) =>
      state = state.copyWith(ranOut: _toggled(state.ranOut, lineId), haveIt: {...state.haveIt, lineId});

  /// "Have it" under "Check at home".
  void confirmHave(String lineId) =>
      state = state.copyWith(haveIt: {...state.haveIt, lineId}, ranOut: {...state.ranOut}..remove(lineId));

  /// "Need it" under "Check at home": onto the list.
  void needIt(String lineId) =>
      state = state.copyWith(haveIt: {...state.haveIt, lineId}, ranOut: {...state.ranOut, lineId});

  static Set<String> _toggled(Set<String> ids, String id) => ids.contains(id) ? ({...ids}..remove(id)) : {...ids, id};
}

/// The list for the plan's fixed days, priced for the chosen shop, with
/// every count and sum.
final shoppingSummaryProvider = Provider<ShoppingSummary>((ref) {
  final choices = ref.watch(shopChoicesProvider);
  final repository = ref.watch(repositoryProvider);
  final lines = linesForPlan(
    repository.shoppingLines,
    recipes: repository.recipes,
    plannedDishIds: [
      for (final day in ref.watch(planProvider).take(fixedDays))
        for (final meal in day.meals) meal.dishId,
    ],
  );
  return summarizeList(
    lines,
    ref.watch(settingsProvider.select((s) => s.store)),
    ranOut: choices.ranOut,
    // In a household, a shared line's tick is the household's (anyone may
    // tick it, 0013 Q11); empty, so unchanged, everywhere else.
    inBasket: basketWithShared(choices.inBasket, ref.watch(sharedTicksProvider)),
  );
});

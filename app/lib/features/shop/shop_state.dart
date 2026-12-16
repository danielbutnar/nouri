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

@immutable
class ShopChoices {
  const ShopChoices({this.inBasket = const {}, this.ranOut = const {}});

  /// Ids of the lines ticked off in the shop.
  final Set<String> inBasket;

  /// Ids of the lines whose home amount ran out.
  final Set<String> ranOut;
}

/// Shopping ticks, version 1: `{"inBasket": ["rosii"], "ranOut": []}`.
final shopRecord = RecordType<ShopChoices>(
  key: 'shop',
  version: 1,
  encode: (choices) => {
    'inBasket': [...choices.inBasket],
    'ranOut': [...choices.ranOut],
  },
  decode: (data) => ShopChoices(
    inBasket: {for (final id in data['inBasket'] as List<Object?>) id as String},
    ranOut: {for (final id in data['ranOut'] as List<Object?>) id as String},
  ),
);

final shopChoicesProvider = NotifierProvider<ShopController, ShopChoices>(ShopController.new);

class ShopController extends Notifier<ShopChoices> with PersistedNotifier<ShopChoices> {
  @override
  RecordType<ShopChoices> get record => shopRecord;

  @override
  ShopChoices build() => loadStored() ?? const ShopChoices();

  void toggleBasket(String lineId) =>
      state = ShopChoices(inBasket: _toggled(state.inBasket, lineId), ranOut: state.ranOut);

  /// "Ran out" and "I have it" on a line with something at home.
  void toggleRanOut(String lineId) =>
      state = ShopChoices(inBasket: state.inBasket, ranOut: _toggled(state.ranOut, lineId));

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
    inBasket: choices.inBasket,
  );
});

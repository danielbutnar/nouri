// The shopping list's state: the shop prices come from, what is in the
// basket and what ran out at home. Every number on the list comes from the
// engine (summarizeList); this file only holds the user's choices.
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_repository.dart';

@immutable
class ShopChoices {
  const ShopChoices({this.store = Store.lidl, this.inBasket = const {}, this.ranOut = const {}});

  /// The shop the list is priced for (0013 Q8: one shop, kept until changed).
  final Store store;

  /// Ids of the lines ticked off in the shop.
  final Set<String> inBasket;

  /// Ids of the lines whose home amount ran out.
  final Set<String> ranOut;

  ShopChoices copyWith({Store? store, Set<String>? inBasket, Set<String>? ranOut}) => ShopChoices(
    store: store ?? this.store,
    inBasket: inBasket ?? this.inBasket,
    ranOut: ranOut ?? this.ranOut,
  );
}

final shopChoicesProvider = NotifierProvider<ShopController, ShopChoices>(ShopController.new);

class ShopController extends Notifier<ShopChoices> {
  @override
  ShopChoices build() => const ShopChoices();

  void pickStore(Store store) => state = state.copyWith(store: store);

  void toggleBasket(String lineId) => state = state.copyWith(inBasket: _toggled(state.inBasket, lineId));

  /// "Ran out" and "I have it" on a line with something at home.
  void toggleRanOut(String lineId) => state = state.copyWith(ranOut: _toggled(state.ranOut, lineId));

  static Set<String> _toggled(Set<String> ids, String id) =>
      ids.contains(id) ? ({...ids}..remove(id)) : {...ids, id};
}

/// The list priced for the chosen shop, with every count and sum.
final shoppingSummaryProvider = Provider<ShoppingSummary>((ref) {
  final choices = ref.watch(shopChoicesProvider);
  return summarizeList(
    ref.watch(repositoryProvider).shoppingLines,
    choices.store,
    ranOut: choices.ranOut,
    inBasket: choices.inBasket,
  );
});

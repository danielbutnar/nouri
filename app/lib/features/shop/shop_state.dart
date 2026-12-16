// The shopping list's state: what is in the basket and what ran out at home.
// The shop prices come from is the person's setting (Me, settingsProvider),
// so switching it here or in Me is the same choice (0013 Q8: one shop, kept
// until the person changes it). Every number on the list comes from the
// engine (summarizeList); this file only holds the person's choices.
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo_repository.dart';
import '../chat_me/me_state.dart';

@immutable
class ShopChoices {
  const ShopChoices({this.inBasket = const {}, this.ranOut = const {}});

  /// Ids of the lines ticked off in the shop.
  final Set<String> inBasket;

  /// Ids of the lines whose home amount ran out.
  final Set<String> ranOut;
}

final shopChoicesProvider = NotifierProvider<ShopController, ShopChoices>(ShopController.new);

class ShopController extends Notifier<ShopChoices> {
  @override
  ShopChoices build() => const ShopChoices();

  void toggleBasket(String lineId) =>
      state = ShopChoices(inBasket: _toggled(state.inBasket, lineId), ranOut: state.ranOut);

  /// "Ran out" and "I have it" on a line with something at home.
  void toggleRanOut(String lineId) =>
      state = ShopChoices(inBasket: state.inBasket, ranOut: _toggled(state.ranOut, lineId));

  static Set<String> _toggled(Set<String> ids, String id) => ids.contains(id) ? ({...ids}..remove(id)) : {...ids, id};
}

/// The list priced for the chosen shop, with every count and sum.
final shoppingSummaryProvider = Provider<ShoppingSummary>((ref) {
  final choices = ref.watch(shopChoicesProvider);
  return summarizeList(
    ref.watch(repositoryProvider).shoppingLines,
    ref.watch(settingsProvider.select((s) => s.store)),
    ranOut: choices.ranOut,
    inBasket: choices.inBasket,
  );
});

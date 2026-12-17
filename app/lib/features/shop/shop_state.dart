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
import '../../data/demo_shopping.dart';
import '../../data/private_data/private_data.dart';
import '../../data/storage/records.dart';
import '../chat_me/me_state.dart';
import '../plan_recipe/plan_state.dart';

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

/// The lines the plan's fixed days need. On real data: grams per shopping
/// class summed by the engine over the planned meals of days 1 to 3, for
/// the whole household pot at the portions the plan chose for each eater
/// (engine `fixedDayCookingsFor`: a main meal raised to 5/4 buys a quarter
/// more), offered in typical packs, with prices only
/// from a price pack the person loaded (never invented, 0013 Q8). In the
/// demo: mockup A's example list, filtered to the planned dishes.
final shoppingLinesProvider = Provider<List<ShoppingLine>>((ref) {
  final repository = ref.watch(repositoryProvider);
  final plan = ref.watch(planProvider);
  final library = repository.library;
  if (library == null) {
    return linesForPlan(
      repository.shoppingLines,
      recipes: repository.recipes,
      plannedDishIds: [
        for (final day in plan.take(fixedDays))
          for (final meal in day.meals) meal.dishId,
      ],
    );
  }
  final cookings = fixedDayCookingsFor(plan, library, ref.watch(planEatersProvider));
  return shoppingLinesFor(
    gramsByShopClass(cookings, library.shop),
    catalog: library.shop,
    prices: ref.watch(privateDataProvider.select((p) => p.pricePack)),
  ).lines;
});

/// The price pack the list is priced from, or null (then there are no
/// prices at all). Always null in the demo, whose example prices are part
/// of its list.
final listPricePackProvider = Provider<PricePack?>((ref) {
  if (ref.watch(repositoryProvider).library == null) return null;
  return ref.watch(privateDataProvider.select((p) => p.pricePack));
});

/// The aisles in shop order, with the name each is shown by.
final shopAislesProvider = Provider<List<({String id, String name})>>((ref) {
  final library = ref.watch(repositoryProvider).library;
  if (library == null) return [for (final a in aisles) (id: a, name: a)];
  final romanian = ref.watch(settingsProvider.select((s) => s.language)) == Language.romanian;
  return [
    for (final a in library.shop.aisles)
      (id: a, name: (romanian ? library.shop.aisleNames[a]?.ro : library.shop.aisleNames[a]?.en) ?? a),
  ];
});

/// The list for the plan's fixed days, priced for the chosen shop, with
/// every count and sum.
final shoppingSummaryProvider = Provider<ShoppingSummary>((ref) {
  final choices = ref.watch(shopChoicesProvider);
  return summarizeList(
    ref.watch(shoppingLinesProvider),
    ref.watch(settingsProvider.select((s) => s.store)),
    ranOut: choices.ranOut,
    inBasket: choices.inBasket,
  );
});

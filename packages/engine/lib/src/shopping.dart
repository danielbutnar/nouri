// OWNER: shop feature agent.
//
// The shopping list's arithmetic (0013 Q4, Q8, Q10): what is still missing
// after what is at home, the cheapest whole packs that cover it in one shop,
// and exact sums in bani.
import 'dart:math' as math;

import 'models/amount.dart';
import 'models/recipe.dart';
import 'models/shopping.dart';

/// Amounts closer than this count as equal, so float noise such as
/// 0.1 + 0.2 never buys an extra pack.
const _epsilon = 1e-9;

/// Whole packs to buy for one line, after subtracting what is at home.
class PackChoice {
  const PackChoice({required this.pack, required this.count}) : assert(count > 0);

  final Pack pack;
  final int count;

  /// What the packs hold together, for example 2 x 400 g = 800 g.
  Amount get amount => pack.size * count.toDouble();

  @override
  bool operator ==(Object other) => other is PackChoice && identical(other.pack, pack) && other.count == count;

  @override
  int get hashCode => Object.hash(identityHashCode(pack), count);

  @override
  String toString() => 'PackChoice($count x ${pack.label})';
}

/// The amount still missing: [need] minus [atHome], never below zero.
///
/// Throws an [ArgumentError] when the two are in different units: the engine
/// never guesses a conversion (0005).
Amount missingAmount(Amount need, Amount? atHome) {
  if (atHome == null) return need;
  _checkUnit(atHome, need.unit, 'atHome');
  return Amount(math.max(0, need.value - atHome.value), need.unit);
}

/// The cheapest whole packs in [store] that cover what [line] is missing,
/// or null when home already covers it (or nothing is needed). Set [useHome]
/// to false when the user says they ran out.
///
/// Each pack size is tried on its own; the lowest till price wins, and on a
/// tie the smaller amount (less left over). Packs without a price in [store]
/// are skipped. Throws a [StateError] when no pack has a price there, and an
/// [ArgumentError] for a pack in another unit or of size 0.
PackChoice? choosePacks(ShoppingLine line, Store store, {bool useHome = true}) {
  final missing = useHome ? missingAmount(line.need, line.atHome) : line.need;
  if (missing.value <= _epsilon) return null;

  PackChoice? best;
  var bestBani = 0;
  for (final pack in line.packs) {
    final price = pack.prices[store];
    if (price == null) continue;
    _checkUnit(pack.size, missing.unit, 'pack ${pack.label}');
    if (pack.size.value <= 0) throw ArgumentError.value(pack.size, 'pack ${pack.label}', 'Must hold more than 0');

    final count = math.max(1, (missing.value / pack.size.value - _epsilon).ceil());
    final bani = count * price.bani;
    final choice = PackChoice(pack: pack, count: count);
    if (best == null || bani < bestBani || (bani == bestBani && choice.amount.value < best.amount.value)) {
      best = choice;
      bestBani = bani;
    }
  }
  return best ?? (throw StateError('No pack of ${line.id} has a price at ${store.name}'));
}

/// Whether any pack of [line] has a price in [store].
bool hasPriceIn(ShoppingLine line, Store store) => line.packs.any((pack) => pack.prices.containsKey(store));

/// The chains with at least one price among [lines]: the others have no
/// data in Nouri yet, and the screens say so rather than guess.
Set<Store> storesWithPrices(Iterable<ShoppingLine> lines) => {
  for (final line in lines)
    for (final pack in line.packs) ...pack.prices.keys,
};

/// Whole packs that cover what [line] is missing when [store] has no price
/// for it: the pack size that leaves the least over, then the fewest packs.
/// No price is attached or invented; the list shows the line as unpriced.
/// Null when home already covers it.
PackChoice? coverWithoutPrices(ShoppingLine line, {bool useHome = true}) {
  final missing = useHome ? missingAmount(line.need, line.atHome) : line.need;
  if (missing.value <= _epsilon) return null;
  PackChoice? best;
  for (final pack in line.packs) {
    _checkUnit(pack.size, missing.unit, 'pack ${pack.label}');
    if (pack.size.value <= 0) throw ArgumentError.value(pack.size, 'pack ${pack.label}', 'Must hold more than 0');
    final count = math.max(1, (missing.value / pack.size.value - _epsilon).ceil());
    final choice = PackChoice(pack: pack, count: count);
    if (best == null ||
        choice.amount.value < best.amount.value - _epsilon ||
        ((choice.amount.value - best.amount.value).abs() <= _epsilon && count < best.count)) {
      best = choice;
    }
  }
  return best ?? (throw StateError('${line.id} has no packs'));
}

/// The till price of [choice] in [store], in bani.
///
/// Throws a [StateError] when the pack has no price in [store].
int linePriceBani(PackChoice choice, Store store) {
  final price = choice.pack.prices[store] ?? (throw StateError('${choice.pack.label} has no price at ${store.name}'));
  return choice.count * price.bani;
}

/// Sum of the line prices in bani: the total at the till, or, given only the
/// lines not yet in the basket, the amount left to buy.
int totalBani(Iterable<int> linePrices) => linePrices.fold(0, (sum, bani) => sum + bani);

/// What [line] would add to the bill at [store] if what is at home turned
/// out not to be there: the whole need bought. Null when [store] has no
/// price for it. For the "Check at home · up to +12 lei" line (0013 Q6).
int? ranOutPriceBani(ShoppingLine line, Store store) {
  if (!hasPriceIn(line, store)) return null;
  final choice = choosePacks(line, store, useHome: false);
  return choice == null ? 0 : linePriceBani(choice, store);
}

/// One line of a priced shopping list.
class ShoppingEntry {
  const ShoppingEntry({required this.line, required this.choice, required this.priceBani, required this.ranOut});

  final ShoppingLine line;

  /// The packs to buy, or null when home covers the line.
  final PackChoice? choice;

  /// Till price of [choice] in bani; 0 when covered at home; null when the
  /// shop has no price for this line in Nouri (never guessed).
  final int? priceBani;

  /// The shop has a price for this line (or nothing needs buying).
  bool get isPriced => priceBani != null;

  /// The user said what was at home ran out, so the full need is listed.
  final bool ranOut;
}

/// The whole list priced for one shop, with every count and sum the screen
/// shows.
class ShoppingSummary {
  const ShoppingSummary({
    required this.store,
    required this.toBuy,
    required this.covered,
    required this.inBasket,
    required this.totalBani,
    required this.leftBani,
    required this.pricesFrom,
  });

  /// Lines to buy that the shop has no price for in Nouri.
  int get unpricedCount => toBuy.where((e) => !e.isPriced).length;

  /// Lines to buy that have a price.
  int get pricedCount => itemCount - unpricedCount;

  /// Every line to buy has a price, so the total is the whole list's.
  bool get isFullyPriced => unpricedCount == 0;

  /// Not a single line to buy has a price: there is no total to show.
  bool get hasNoPrices => itemCount > 0 && pricedCount == 0;

  final Store store;

  /// Lines to buy, in list order.
  final List<ShoppingEntry> toBuy;

  /// Lines home covers completely, in list order.
  final List<ShoppingEntry> covered;

  /// Ids of the lines to buy that are in the basket.
  final Set<String> inBasket;

  /// Total at the till for every priced line to buy (all of them when
  /// [isFullyPriced]).
  final int totalBani;

  /// What the priced lines not yet in the basket cost.
  final int leftBani;

  /// The oldest shelf date among the prices used, or null when there is
  /// nothing to buy.
  final DateTime? pricesFrom;

  int get itemCount => toBuy.length;
  int get inBasketCount => inBasket.length;
  int get leftCount => itemCount - inBasketCount;
  int get coveredCount => covered.length;

  /// Share of the lines in the basket, in whole percent (0 for an empty list).
  int get progressPercent => itemCount == 0 ? 0 : (inBasketCount * 100 / itemCount).round();

  bool isInBasket(ShoppingEntry entry) => inBasket.contains(entry.line.id);

  /// Whole calendar days from the oldest shelf date used ([pricesFrom]) to
  /// [today], or null when no price is used. Never below 0.
  int? priceAgeDays(DateTime today) {
    final from = pricesFrom;
    if (from == null) return null;
    final days = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
    return days < 0 ? 0 : days;
  }

  /// The prices used are older than [staleAfterDays] on [today], so the
  /// list shows their date prominently (0013 Q8).
  bool pricesAreStale(DateTime today) => (priceAgeDays(today) ?? 0) > staleAfterDays;
}

/// Prices older than this many days get their date shown prominently on the
/// list (0013 Q8: "If the data are older than 7 days, the date is shown
/// prominently").
const staleAfterDays = 7;

/// The lines the planned dishes call for, in the order of [lines]: the list
/// follows the plan (0013 Q1: the fixed days are shopped now).
///
/// A line stays when an ingredient of a recipe in [plannedDishIds] maps to
/// it, or when no recipe in [recipes] uses it at all (a staple such as milk
/// or apples). The lines keep their own amounts; scaling them to the plan
/// comes with the recipe pipeline (0008).
List<ShoppingLine> linesForPlan(
  List<ShoppingLine> lines, {
  required Map<String, Recipe> recipes,
  required Iterable<String> plannedDishIds,
}) {
  Set<String> ingredientIds(Iterable<Recipe> from) => {
    for (final recipe in from)
      for (final ingredient in recipe.ingredients) ingredient.id,
  };
  final used = ingredientIds(recipes.values);
  final planned = ingredientIds([for (final id in plannedDishIds) ?recipes[id]]);
  return [
    for (final line in lines)
      if (planned.contains(line.id) || !used.contains(line.id)) line,
  ];
}

/// Prices [lines] for [store]. [ranOut] holds the ids whose home amount
/// is gone; [inBasket] the ids ticked off in the shop (ids of covered lines
/// are ignored). A line [store] has no price for keeps its packs (the
/// least left over) and gets no price; the totals cover the priced lines
/// only, and the summary says how many are left out.
ShoppingSummary summarizeList(
  List<ShoppingLine> lines,
  Store store, {
  Set<String> ranOut = const {},
  Set<String> inBasket = const {},
}) {
  final toBuy = <ShoppingEntry>[];
  final covered = <ShoppingEntry>[];
  DateTime? pricesFrom;
  for (final line in lines) {
    final out = ranOut.contains(line.id);
    final priced = hasPriceIn(line, store);
    final choice = priced ? choosePacks(line, store, useHome: !out) : coverWithoutPrices(line, useHome: !out);
    if (choice == null) {
      covered.add(ShoppingEntry(line: line, choice: null, priceBani: 0, ranOut: out));
      continue;
    }
    if (!priced) {
      toBuy.add(ShoppingEntry(line: line, choice: choice, priceBani: null, ranOut: out));
      continue;
    }
    toBuy.add(ShoppingEntry(line: line, choice: choice, priceBani: linePriceBani(choice, store), ranOut: out));
    final seen = choice.pack.prices[store]!.seenOn;
    if (pricesFrom == null || seen.isBefore(pricesFrom)) pricesFrom = seen;
  }
  final ticked = {
    for (final e in toBuy)
      if (inBasket.contains(e.line.id)) e.line.id,
  };
  return ShoppingSummary(
    store: store,
    toBuy: toBuy,
    covered: covered,
    inBasket: ticked,
    totalBani: totalBani([for (final e in toBuy) ?e.priceBani]),
    leftBani: totalBani([
      for (final e in toBuy)
        if (!ticked.contains(e.line.id)) ?e.priceBani,
    ]),
    pricesFrom: pricesFrom,
  );
}

void _checkUnit(Amount amount, Unit unit, String name) {
  if (amount.unit != unit) {
    throw ArgumentError.value(amount, name, 'Must be in ${unit.name}, like the need');
  }
}

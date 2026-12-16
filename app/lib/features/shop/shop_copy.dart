// Text for the shopping list. Numbers come from the engine and the demo
// data; these functions only write them out, in mockup A's words.
import 'dart:math' as math;

import 'package:engine/engine.dart';

import '../../common/format.dart';
import '../../data/demo_shopping.dart';

/// Words after the amount where the unit alone does not say what it is
/// ("4 onions", "400 g dry").
const _needNouns = {'ceapa': 'onions', 'oua': 'eggs', 'pastrav': 'fish', 'pui': 'pieces', 'fasole': 'dry'};

/// Lines planned as snacks rather than for a recipe.
const _snackLines = {'mere'};

/// An amount as the list shows it (prototype `qty()`): grams and millilitres
/// rounded to 10 (to 5 below 100), kilos and litres from 1000 up; pieces as
/// a bare number; other kitchen units with their name.
String formatAmount(Amount amount) {
  final value = amount.value;
  switch (amount.unit) {
    case Unit.g || Unit.ml:
      final rounded = value >= 100 ? (value / 10).round() * 10 : math.max(5, (value / 5).round() * 5);
      if (rounded >= 1000) {
        final big = formatDecimal(double.parse((rounded / 1000).toStringAsFixed(2)));
        return '$big ${amount.unit == Unit.g ? 'kg' : 'l'}';
      }
      return '$rounded ${amount.unit.name}';
    case Unit.piece:
      return formatDecimal(value);
    case Unit.tbsp || Unit.clove || Unit.slice || Unit.sprig || Unit.jar:
      final name = amount.unit.name;
      return '${formatDecimal(value)} ${value == 1 || amount.unit == Unit.tbsp ? name : '${name}s'}';
  }
}

String _needAmount(ShoppingLine line) {
  final noun = _needNouns[line.id];
  return noun == null ? formatAmount(line.need) : '${formatAmount(line.need)} $noun';
}

/// "Recipes need 750 g", "6 for snacks".
String needText(ShoppingLine line) =>
    _snackLines.contains(line.id) ? '${_needAmount(line)} for snacks' : 'Recipes need ${_needAmount(line)}';

/// The note under a line with something at home.
String homeNote(ShoppingEntry entry) => entry.ranOut
    ? 'Not at home, so the full amount is listed'
    : 'You have ${formatAmount(entry.line.atHome!)} at home, subtracted';

/// "You have 1 l; recipes need 300 ml".
String coveredNote(ShoppingLine line) => 'You have ${formatAmount(line.atHome!)}; recipes need ${_needAmount(line)}';

/// Loose produce bought by the piece: what one piece is called and about
/// how much it weighs. Several packs of it read as one count of pieces with
/// grams (0013 Q10), never "2 × 2 loose onions".
const _loosePieces = {'ceapa': (noun: 'loose onions', gramsEach: 150)};

/// "1 kg, loose", "2 × 400 g tub", "4 loose onions, about 600 g".
String packText(ShoppingEntry entry) {
  final choice = entry.choice!;
  if (choice.count == 1) return choice.pack.label;
  final loose = _loosePieces[entry.line.id];
  if (loose == null) return '${choice.count} × ${choice.pack.label}';
  final pieces = choice.amount.value;
  return '${formatDecimal(pieces)} ${loose.noun}, about ${formatAmount(Amount.grams(pieces * loose.gramsEach))}';
}

/// "4 items", "1 item".
String itemCount(int count) => count == 1 ? '1 item' : '$count items';

String storeName(Store store) => storeNames[store]!;

/// "14 Dec".
String dayAndMonth(DateTime date) => formatShortDate(date).split(' ').skip(1).join(' ');

/// "Wed 16".
String _weekdayAndDay(DateTime date) => formatShortDate(date).split(' ').take(2).join(' ');

/// "Days 1 to 3 · Wed 16 to Fri 18": the fixed days the list shops for.
String shopRange(DateTime planStart) =>
    'Days 1 to $fixedDays · ${_weekdayAndDay(planStart)} to ${_weekdayAndDay(addDays(planStart, fixedDays - 1))}';

/// The dated note under the store switch.
String priceNote(ShoppingSummary summary) => switch (summary.pricesFrom) {
  final date? =>
    'Prices from ${dayAndMonth(date)} at ${storeName(summary.store)}. Amounts rounded up to the packs on the shelf.',
  null => 'Nothing to buy: home covers the whole list.',
};

/// The toast after switching shops: "Prices from Kaufland, 14 Dec".
String storeToast(ShoppingSummary summary) => switch (summary.pricesFrom) {
  final date? => 'Prices from ${storeName(summary.store)}, ${dayAndMonth(date)}',
  null => 'Prices from ${storeName(summary.store)}',
};

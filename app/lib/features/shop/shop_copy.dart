// Text for the shopping list. Numbers come from the engine and the demo
// data; these functions only write them out, in mockup A's words.
import 'package:engine/engine.dart';

import '../../common/format.dart';
import '../plan_recipe/recipe_format.dart';

/// Words after the amount where the unit alone does not say what it is
/// ("4 onions", "400 g dry").
const _needNouns = {
  'ceapa': 'onions',
  'oua': 'eggs',
  'pastrav': 'fish',
  'pui': 'pieces',
  'fasole': 'dry',
  'mere': 'apples',
};

/// Lines planned as snacks rather than for a recipe.
const _snackLines = {'mere'};

/// An amount as the list shows it (prototype `qty()`), rounded by the engine
/// ([listAmount]: a pinch under 1 g, whole grams under 5, then to 5 and to
/// 10); kilos and litres from 1000 up; pieces and other kitchen units with
/// their name ("3 pieces", "2 tbsp").
String formatAmount(Amount amount) {
  final shown = listAmount(amount);
  switch (amount.unit) {
    case Unit.g || Unit.ml:
      if (shown.isPinch) return amount.unit == Unit.g ? 'a pinch' : 'a few drops';
      final rounded = shown.value.round();
      if (rounded >= 1000) {
        final big = formatDecimal(double.parse((rounded / 1000).toStringAsFixed(2)));
        return '$big ${amount.unit == Unit.g ? 'kg' : 'l'}';
      }
      return '$rounded ${amount.unit.name}';
    default:
      return '${formatDecimal(shown.value)} ${unitWord(amount.unit, shown.value)}';
  }
}

/// [amount] of [line] with the line's own noun where it has one: "4 onions",
/// not "4 pieces onions"; "400 g dry".
String _withNoun(ShoppingLine line, Amount amount) {
  final noun = _needNouns[line.id];
  if (noun == null) return formatAmount(amount);
  return '${amount.unit == Unit.piece ? formatDecimal(amount.value) : formatAmount(amount)} $noun';
}

String _needAmount(ShoppingLine line) => _withNoun(line, line.need);

/// "Recipes need 750 g", "6 apples for snacks".
String needText(ShoppingLine line) =>
    _snackLines.contains(line.id) ? '${_needAmount(line)} for snacks' : 'Recipes need ${_needAmount(line)}';

/// The note under a line with something at home.
String homeNote(ShoppingEntry entry) => entry.ranOut
    ? 'Not at home, so the full amount is listed'
    : 'You have ${_withNoun(entry.line, entry.line.atHome!)} at home, subtracted';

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

/// Display names of the Monitorul Prețurilor chains.
const storeNames = {
  Store.auchan: 'Auchan',
  Store.carrefour: 'Carrefour',
  Store.kaufland: 'Kaufland',
  Store.lidl: 'Lidl',
  Store.megaImage: 'Mega Image',
  Store.penny: 'Penny',
  Store.profi: 'Profi',
  Store.selgros: 'Selgros',
};

String storeName(Store store) => storeNames[store]!;

/// "Lidl, Kaufland and Auchan".
String storeList(List<Store> stores) {
  final names = [for (final s in stores) storeName(s)];
  return names.length < 2 ? names.join() : '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';
}

/// "1 store", "3 stores".
String storeCount(int count) => count == 1 ? '1 store' : '$count stores';

/// What the list says about a chain's prices in Nouri.
String storePriceStatus(Store store, Set<Store> withPrices) =>
    withPrices.contains(store) ? 'Has prices in Nouri' : 'No prices in Nouri yet';

/// "14 Dec".
String dayAndMonth(DateTime date) => formatShortDate(date).split(' ').skip(1).join(' ');

/// "Wed 16".
String _weekdayAndDay(DateTime date) => formatShortDate(date).split(' ').take(2).join(' ');

/// "Days 1 to 3 · Wed 16 to Fri 18": the fixed days the list shops for.
String shopRange(DateTime planStart) =>
    'Days 1 to $fixedDays · ${_weekdayAndDay(planStart)} to ${_weekdayAndDay(addDays(planStart, fixedDays - 1))}';

/// The dated note under the store switch. A chain without prices says so;
/// Nouri never borrows another chain's price (0013 Q8: prices come from the
/// Monitorul Prețurilor, which is not flowing yet).
String priceNote(ShoppingSummary summary) {
  final store = storeName(summary.store);
  if (summary.itemCount == 0) return 'Nothing to buy: home covers the whole list.';
  if (summary.hasNoPrices) {
    return 'No prices from $store in Nouri yet, so there is no total. '
        'The packs are shown; prices will come from the Monitorul Prețurilor.';
  }
  final dated = 'Example prices from ${dayAndMonth(summary.pricesFrom!)} at $store.';
  if (!summary.isFullyPriced) {
    final missing = summary.unpricedCount;
    return '$dated ${missing == 1 ? '1 item has' : '$missing items have'} no price there yet, '
        'so the total leaves ${missing == 1 ? 'it' : 'them'} out.';
  }
  return '$dated Amounts rounded up to the packs on the shelf.';
}

/// The toast after switching shops: "Example prices from Kaufland, 14
/// Dec", or that the chain has none yet.
String storeToast(ShoppingSummary summary) {
  final store = storeName(summary.store);
  if (summary.hasNoPrices) return 'No prices from $store yet';
  return switch (summary.pricesFrom) {
    final date? => 'Example prices from $store, ${dayAndMonth(date)}',
    null => 'Example prices from $store',
  };
}

/// The note at the top of Shop: the list is mockup A's example (0006, 0008
/// and the price monitor are not flowing yet), so nobody reads it as a real
/// list or real prices.
const exampleListNote =
    'Example list: the items, amounts and prices are examples until Nouri\'s recipes and the store prices are '
    'ready. Check prices in the store.';

/// A line's price, or that the shop has none for it.
String linePrice(ShoppingEntry entry) => switch (entry.priceBani) {
  final bani? => formatLei(bani),
  null => 'No price',
};

/// The note at the top of Shop on real data: where the list comes from,
/// and where its pack sizes come from. [lines] lines are to buy, [typical] of
/// them in typical sizes (no product for them in a loaded price pack); the
/// rest are the products of the price pack, read at a shop.
String realListNote(int cookings, {required int lines, required int typical}) {
  if (cookings == 0) {
    return 'No cooking evening falls on days 1 to $fixedDays of your plan, so there is nothing to buy yet.';
  }
  const summed = 'Summed by Nouri from the recipes planned for days 1 to $fixedDays, for your whole pot.';
  if (lines == 0) return summed;
  if (typical == 0) return '$summed Packs are the products in your price pack, as read at the shop.';
  if (typical == lines) return '$summed Pack sizes are typical sizes, not read at a shop.';
  return '$summed Packs are the products in your price pack; '
      '${typical == 1 ? '1 item has' : '$typical items have'} no product there and '
      '${typical == 1 ? 'shows a typical size' : 'show typical sizes'}, not read at a shop.';
}

/// The date under the estimated total (0013 Q8: date with the ≈ total).
String totalsDateNote(DateTime pricesFrom) => 'Prices of ${dayAndMonth(pricesFrom)}';

/// The prominent note when the prices are more than [staleAfterDays] days
/// old (0013 Q8: "If the data are older than 7 days, the date is shown
/// prominently").
String stalePriceNote(DateTime pricesFrom, int ageDays) =>
    'These prices are from ${dayAndMonth(pricesFrom)}, $ageDays days ago. Shelf prices may have changed since; '
    'a newer price pack can be loaded in Me › Private data.';

/// The dated note under the store switch on real data. Prices come only
/// from a price pack the person loaded (Me › Private data); the public app
/// has none and says so, with why (0013 Q8: a price is never invented).
String realPriceNote(ShoppingSummary summary, PricePack? pack) {
  final store = storeName(summary.store);
  if (summary.itemCount == 0) return 'Nothing to buy for these days.';
  if (pack == null) {
    return 'No prices: none are loaded on this phone. Nouri shows prices only from a price pack you load in '
        'Me › Private data (from the Monitorul Prețurilor), and never guesses one.';
  }
  final source = pack.source.split(' (').first;
  final collected = dayAndMonth(pack.collectedOn);
  if (summary.hasNoPrices) {
    return 'Your price pack ($source, collected $collected) has no prices from $store for this list, '
        'so there is no total.';
  }
  final dated =
      'Prices from $source, collected $collected, at $store'
      '${summary.pricesFrom == null ? '' : ' (seen ${dayAndMonth(summary.pricesFrom!)})'}.';
  if (!summary.isFullyPriced) {
    final missing = summary.unpricedCount;
    return '$dated ${missing == 1 ? '1 item has' : '$missing items have'} no price there, '
        'so the total leaves ${missing == 1 ? 'it' : 'them'} out. The total is an estimate, not what you pay.';
  }
  return '$dated Amounts rounded up to whole packs. The total is an estimate, not what you pay.';
}

/// The toast after switching shops on real data.
String realStoreToast(ShoppingSummary summary, PricePack? pack) {
  final store = storeName(summary.store);
  if (pack == null || summary.hasNoPrices) return 'No prices from $store';
  return 'Prices from $store, collected ${dayAndMonth(pack.collectedOn)}';
}

// ---------------------------------------------------------------------------
// Romanian (docs/directions.md 2026-12-15: both languages from day one). The
// phase-3 Shop on real data: the list note, the dated price notes, the stale
// note, the totals, the store toast, the lines' packs and amounts, and the
// screen's frame. Prices are written "8,99 lei" in both languages. The demo's
// example notes ([priceNote], [storeToast], [exampleListNote]) stay English:
// the demo build is for tests and screenshots only.
// ---------------------------------------------------------------------------

const _weekdaysRo = ['lun.', 'mar.', 'mie.', 'joi', 'vin.', 'sâm.', 'dum.'];

/// "mie. 16".
String _weekdayAndDayRo(DateTime date) => '${_weekdaysRo[date.weekday - 1]} ${date.day}';

/// [shopRange] in Romanian: "Zilele 1–3 · mie. 16 – vin. 18".
String shopRangeRo(DateTime planStart) =>
    'Zilele 1–$fixedDays · ${_weekdayAndDayRo(planStart)} – ${_weekdayAndDayRo(addDays(planStart, fixedDays - 1))}';

/// Romanian names of the kitchen units after a number (singular, plural).
const _unitWordsRo = {
  Unit.piece: ('bucată', 'bucăți'),
  Unit.tbsp: ('lingură', 'linguri'),
  Unit.tsp: ('linguriță', 'lingurițe'),
  Unit.clove: ('cățel', 'căței'),
  Unit.slice: ('felie', 'felii'),
  Unit.sprig: ('fir', 'fire'),
  Unit.jar: ('borcan', 'borcane'),
  Unit.cup: ('cană', 'căni'),
  Unit.pinch: ('praf', 'prafuri'),
  Unit.can: ('conservă', 'conserve'),
  Unit.leaf: ('frunză', 'frunze'),
  Unit.bunch: ('legătură', 'legături'),
};

/// "1 bucată", "3 bucăți", "21 de bucăți", "1,5 linguri": a count of a
/// kitchen unit in Romanian (the plural from more than 1, as in English;
/// "de" from 20 on, whole numbers only).
String romanianUnitCount(double value, Unit unit) {
  final (one, many) = _unitWordsRo[unit] ?? (unit.name, unit.name);
  if (value == 1) return '1 $one';
  if (value == value.roundToDouble()) return romanianCount(value.round(), many);
  return '${formatDecimal(value)} ${value > 1 ? many : one}';
}

/// [formatAmount] in Romanian: "un praf", "750 g", "1,5 kg", "3 bucăți",
/// "2 linguri".
String formatAmountRo(Amount amount) {
  final shown = listAmount(amount);
  switch (amount.unit) {
    case Unit.g || Unit.ml:
      if (shown.isPinch) return amount.unit == Unit.g ? 'un praf' : 'câteva picături';
      return formatAmount(amount);
    default:
      return romanianUnitCount(shown.value, amount.unit);
  }
}

/// [needText] in Romanian: "Rețetele cer 750 g".
String needTextRo(ShoppingLine line) => _snackLines.contains(line.id)
    ? '${formatAmountRo(line.need)} pentru gustări'
    : 'Rețetele cer ${formatAmountRo(line.need)}';

/// [homeNote] in Romanian.
String homeNoteRo(ShoppingEntry entry) => entry.ranOut
    ? 'Nu e acasă, așa că e trecută toată cantitatea'
    : 'Ai ${formatAmountRo(entry.line.atHome!)} acasă, scăzut din listă';

/// [coveredNote] in Romanian.
String coveredNoteRo(ShoppingLine line) =>
    'Ai ${formatAmountRo(line.atHome!)}; rețetele cer ${formatAmountRo(line.need)}';

/// The typical pack words of `knowledge/shop/classes.yaml` in Romanian. A
/// product name read at a shop is already Romanian and stays as it is.
const packWordsRo = {
  'bag': 'pungă',
  'bag 1 kg': 'pungă de 1 kg',
  'bag 2 kg': 'pungă de 2 kg',
  'ball': 'bilă',
  'bar': 'baton',
  'block': 'calup',
  'bottle': 'sticlă',
  'box of 10': 'cutie de 10',
  'box of 6': 'cutie de 6',
  'box of 6 cubes': 'cutie cu 6 cuburi',
  'bunch': 'legătură',
  'can': 'conservă',
  'can (240 g drained)': 'conservă (240 g scurs)',
  'carton': 'cutie de carton',
  'cube': 'cub',
  'dried bag': 'pungă, uscat',
  'frozen bag': 'pungă, congelat',
  'frozen block': 'calup congelat',
  'grated bag': 'pungă, ras',
  'grinder': 'râșniță',
  'head': 'căpățână',
  'jar': 'borcan',
  'loaf': 'pâine',
  'loose': 'vrac',
  'loose head': 'căpățână, vrac',
  'net': 'plasă',
  'net 1 kg': 'plasă de 1 kg',
  'net of 3 heads': 'plasă cu 3 căpățâni',
  'pack': 'pachet',
  'piece': 'bucată',
  'pot': 'ghiveci',
  'punnet': 'caserolă',
  'sachet': 'plic',
  'sliced': 'feliat',
  'sliced loaf': 'pâine feliată',
  'sliced pack': 'pachet feliat',
  'tin': 'cutie de conservă',
  'tray': 'tăviță',
  'tray 500 g': 'tăviță de 500 g',
  'tray of 2 fillets': 'tăviță cu 2 fileuri',
  'tray of 3': 'tăviță cu 3',
  'tub': 'cutie',
  'wedge': 'bucată',
  'whole': 'întreg',
  'whole fish': 'pește întreg',
};

final _looseStep = RegExp(r'^(.*) \(loose, per (.+) g\)$');
final _loosePiece = RegExp(r'^(.*) \(loose, per piece ≈ (.+) g\)$');
const _typicalSuffix = ' (typical size)';

/// A pack label as the engine writes it (`shoppingLinesFor`: a typical
/// size, or a product read at a shop, possibly sold loose), in Romanian.
String packLabelRo(String label) {
  if (label.endsWith(_typicalSuffix)) {
    final base = label.substring(0, label.length - _typicalSuffix.length);
    return '${packWordsRo[base] ?? base} (mărime obișnuită)';
  }
  // The engine writes the grams with a decimal point ("62.5"); Romanian
  // uses a comma.
  if (_loosePiece.firstMatch(label) case final m?) {
    return '${m[1]} (vrac, la bucată ≈ ${m[2]!.replaceAll('.', ',')} g)';
  }
  if (_looseStep.firstMatch(label) case final m?) return '${m[1]} (vrac, câte ${m[2]!.replaceAll('.', ',')} g)';
  return packWordsRo[label] ?? label;
}

/// [packText] in Romanian: "pungă de 1 kg (mărime obișnuită)", "2 × borcan".
String packTextRo(ShoppingEntry entry) {
  final choice = entry.choice!;
  final label = packLabelRo(choice.pack.label);
  if (choice.count == 1) return label;
  if (entry.line.id == 'ceapa') {
    final pieces = choice.amount.value;
    final count = pieces == pieces.roundToDouble()
        ? romanianCount(pieces.round(), 'cepe')
        : '${formatDecimal(pieces)} cepe';
    return '$count vrac, cam ${formatAmountRo(Amount.grams(pieces * 150))}';
  }
  return '${choice.count} × $label';
}

/// [itemCount] in Romanian: "1 produs", "4 produse".
String itemCountRo(int count) => count == 1 ? '1 produs' : romanianCount(count, 'produse');

/// "1 magazin", "3 magazine".
String storeCountRo(int count) => count == 1 ? '1 magazin' : romanianCount(count, 'magazine');

/// [linePrice] in Romanian.
String linePriceRo(ShoppingEntry entry) => switch (entry.priceBani) {
  final bani? => formatLei(bani),
  null => 'Fără preț',
};

/// [realListNote] in Romanian. A price pack is "fișierul de prețuri", so it
/// is never confused with a pack on the shelf ("pachet").
String realListNoteRo(int cookings, {required int lines, required int typical}) {
  if (cookings == 0) {
    return 'În zilele 1–$fixedDays ale planului tău nu e nicio masă de gătit, așa că deocamdată nu e nimic de '
        'cumpărat.';
  }
  const summed =
      'Lista e alcătuită de Nouri din rețetele planificate pentru zilele 1–$fixedDays, pentru fiecare persoană pentru '
      'care gătești.';
  if (lines == 0) return summed;
  if (typical == 0) {
    return '$summed Pachetele sunt produsele din fișierul tău de prețuri, așa cum au fost citite la magazin.';
  }
  if (typical == lines) return '$summed Mărimile pachetelor sunt mărimi obișnuite, necitite la magazin.';
  final which = typical == 1
      ? 'un produs de pe listă nu se găsește acolo, așa că arată o mărime obișnuită, necitită'
      : '${romanianCount(typical, 'produse')} de pe listă nu se găsesc acolo, așa că arată mărimi obișnuite, '
            'necitite';
  return '$summed Pachetele sunt produsele din fișierul tău de prețuri; $which la magazin.';
}

/// [totalsDateNote] in Romanian.
String totalsDateNoteRo(DateTime pricesFrom) => 'Prețuri din ${formatDayMonthRo(pricesFrom)}';

/// [stalePriceNote] in Romanian.
String stalePriceNoteRo(DateTime pricesFrom, int ageDays) =>
    'Aceste prețuri sunt din ${formatDayMonthRo(pricesFrom)}, de acum ${romanianCount(ageDays, 'zile')}. Prețurile de pe '
    'raft s-ar putea să se fi schimbat între timp; un fișier de prețuri mai nou se poate încărca în Eu › Date private.';

/// [realPriceNote] in Romanian.
String realPriceNoteRo(ShoppingSummary summary, PricePack? pack) {
  final store = storeName(summary.store);
  if (summary.itemCount == 0) return 'Nimic de cumpărat pentru aceste zile.';
  if (pack == null) {
    return 'Fără prețuri: pe acest telefon nu e încărcat niciun fișier de prețuri. Nouri arată prețuri doar dintr-un '
        'fișier de prețuri pe care îl încarci în Eu › Date private (de la Monitorul Prețurilor) și nu ghicește '
        'niciodată un preț.';
  }
  final source = pack.source.split(' (').first;
  final collected = formatDayMonthRo(pack.collectedOn);
  if (summary.hasNoPrices) {
    return 'Fișierul tău de prețuri ($source, prețuri culese pe $collected) nu are prețuri de la $store pentru această '
        'listă, așa că nu există un total.';
  }
  final dated =
      'Prețuri de la $source, culese pe $collected, la $store'
      '${summary.pricesFrom == null ? '' : ' (văzute pe ${formatDayMonthRo(summary.pricesFrom!)})'}.';
  if (!summary.isFullyPriced) {
    final missing = summary.unpricedCount;
    return '$dated ${missing == 1 ? 'Un produs nu are' : '${romanianCount(missing, 'produse')} nu au'} preț acolo, '
        'așa că totalul ${missing == 1 ? 'îl' : 'le'} lasă deoparte. Totalul e o estimare, nu ce plătești.';
  }
  return '$dated Cantitățile sunt rotunjite în sus la pachete întregi. Totalul e o estimare, nu ce plătești.';
}

/// [realStoreToast] in Romanian.
String realStoreToastRo(ShoppingSummary summary, PricePack? pack) {
  final store = storeName(summary.store);
  if (pack == null || summary.hasNoPrices) return 'Fără prețuri de la $store';
  return 'Prețuri de la $store, culese pe ${formatDayMonthRo(pack.collectedOn)}';
}

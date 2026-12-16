// OWNER: shop feature agent.
import 'package:engine/engine.dart';
import 'package:test/test.dart';

final _seen = DateTime.utc(2026, 12, 14);

Pack _pack(String label, Amount size, {int? lidl, int? kaufland, int? auchan, DateTime? seenOn}) => Pack(
  label: label,
  size: size,
  prices: {
    if (lidl != null) Store.lidl: Price(lidl, seenOn: seenOn ?? _seen),
    if (kaufland != null) Store.kaufland: Price(kaufland, seenOn: seenOn ?? _seen),
    if (auchan != null) Store.auchan: Price(auchan, seenOn: seenOn ?? _seen),
  },
);

ShoppingLine _line(String id, Amount need, List<Pack> packs, {Amount? atHome}) =>
    ShoppingLine(id: id, aisle: 'Pantry', name: id, nameEn: id, picture: id, need: need, atHome: atHome, packs: packs);

final _tomatoes = _line('rosii', const Amount.grams(750), [
  _pack('1 kg, loose', const Amount.grams(1000), lidl: 899, kaufland: 939, auchan: 849),
]);

final _rice = _line('orez', const Amount.grams(1200), [
  _pack('1 kg bag', const Amount.grams(1000), lidl: 699, kaufland: 739, auchan: 669),
], atHome: const Amount.grams(500));

final _onions = _line('ceapa', const Amount.pieces(4), [
  _pack('2 loose onions', const Amount.pieces(2), lidl: 149, kaufland: 159, auchan: 139),
  _pack('1 net, 1 kg', const Amount.pieces(7), lidl: 349, kaufland: 369, auchan: 339),
], atHome: const Amount.pieces(2));

final _milk = _line('lapte', const Amount.millilitres(300), [
  _pack('1 carton, 1 l', const Amount.millilitres(1000), lidl: 649, kaufland: 709, auchan: 639),
], atHome: const Amount.millilitres(1000));

final _yogurt = _line('iaurt', const Amount.grams(600), [
  _pack('400 g tub', const Amount.grams(400), lidl: 699, kaufland: 749, auchan: 679),
]);

void main() {
  group('missingAmount', () {
    test('is the need when nothing is at home', () {
      expect(missingAmount(const Amount.grams(750), null), const Amount.grams(750));
    });

    test('subtracts what is at home', () {
      expect(missingAmount(const Amount.grams(1200), const Amount.grams(500)), const Amount.grams(700));
    });

    test('never goes below zero', () {
      expect(missingAmount(const Amount.millilitres(300), const Amount.millilitres(1000)), const Amount.millilitres(0));
      expect(missingAmount(const Amount.pieces(2), const Amount.pieces(2)), const Amount.pieces(0));
    });

    test('refuses to mix units', () {
      expect(() => missingAmount(const Amount.grams(500), const Amount.pieces(2)), throwsArgumentError);
    });
  });

  group('choosePacks', () {
    test('rounds 750 g of tomatoes up to the 1 kg pack', () {
      final choice = choosePacks(_tomatoes, Store.lidl)!;
      expect(choice.pack.label, '1 kg, loose');
      expect(choice.count, 1);
      expect(choice.amount, const Amount.grams(1000));
    });

    test('rounds up to whole packs: 600 g of yogurt is two 400 g tubs', () {
      expect(choosePacks(_yogurt, Store.lidl)!.count, 2);
    });

    test('an exact fit buys no extra pack, despite float noise', () {
      final exact = _line('x', const Amount.grams(800), _yogurt.packs);
      expect(choosePacks(exact, Store.lidl)!.count, 2);
      final noisy = _line('y', const Amount.grams(0.1 + 0.2), [_pack('0,3 g', const Amount.grams(0.3), lidl: 1)]);
      expect(choosePacks(noisy, Store.lidl)!.count, 1);
    });

    test('just over a pack buys the next one', () {
      final over = _line('x', const Amount.grams(800.5), _yogurt.packs);
      expect(choosePacks(over, Store.lidl)!.count, 3);
    });

    test('subtracts what is at home: rice 1,2 kg minus 500 g is one 1 kg bag', () {
      final choice = choosePacks(_rice, Store.lidl)!;
      expect(choice.count, 1);
      expect(linePriceBani(choice, Store.lidl), 699);
    });

    test('home covering part of the need picks the pack for the rest', () {
      final choice = choosePacks(_onions, Store.lidl)!;
      expect(choice.pack.label, '2 loose onions');
      expect(choice.count, 1);
    });

    test('returns null when home covers the need', () {
      expect(choosePacks(_milk, Store.lidl), isNull);
    });

    test('returns null when home covers the need exactly', () {
      final exact = _line('x', const Amount.grams(500), _rice.packs, atHome: const Amount.grams(500));
      expect(choosePacks(exact, Store.lidl), isNull);
    });

    test('returns null when nothing is needed (0 servings planned)', () {
      final none = _line('x', const Amount.grams(0), _rice.packs);
      expect(choosePacks(none, Store.lidl), isNull);
    });

    test('ignores home when the user ran out', () {
      final rice = choosePacks(_rice, Store.lidl, useHome: false)!;
      expect(rice.count, 2);
      final milk = choosePacks(_milk, Store.lidl, useHome: false)!;
      expect(milk.count, 1);
      expect(linePriceBani(milk, Store.lidl), 649);
    });

    test('the cheapest till total wins across pack sizes', () {
      // 4 onions: two small packs (2,98) beat one net (3,49).
      final twoSmall = choosePacks(_onions, Store.lidl, useHome: false)!;
      expect(twoSmall.pack.label, '2 loose onions');
      expect(twoSmall.count, 2);
      // 6 onions: three small packs (4,47) lose to one net (3,49).
      final six = _line('x', const Amount.pieces(6), _onions.packs);
      expect(choosePacks(six, Store.lidl)!.pack.label, '1 net, 1 kg');
    });

    test('on a price tie, the smaller amount wins', () {
      final line = _line('x', const Amount.grams(300), [
        _pack('1 kg', const Amount.grams(1000), lidl: 500),
        _pack('500 g', const Amount.grams(500), lidl: 500),
      ]);
      expect(choosePacks(line, Store.lidl)!.pack.label, '500 g');
    });

    test('the choice depends on the store', () {
      final line = _line('x', const Amount.grams(900), [
        _pack('1 kg', const Amount.grams(1000), lidl: 1000, kaufland: 1000),
        _pack('300 g', const Amount.grams(300), lidl: 300, kaufland: 400),
      ]);
      expect(choosePacks(line, Store.lidl)!.pack.label, '300 g');
      expect(choosePacks(line, Store.kaufland)!.pack.label, '1 kg');
    });

    test('skips packs without a price in the store', () {
      final line = _line('x', const Amount.grams(300), [
        _pack('300 g', const Amount.grams(300), kaufland: 100),
        _pack('1 kg', const Amount.grams(1000), lidl: 900),
      ]);
      expect(choosePacks(line, Store.lidl)!.pack.label, '1 kg');
    });

    test('fails clearly when no pack has a price in the store', () {
      final line = _line('x', const Amount.grams(300), [_pack('300 g', const Amount.grams(300), kaufland: 100)]);
      expect(() => choosePacks(line, Store.auchan), throwsStateError);
    });

    test('refuses a pack in another unit or of size 0', () {
      final wrongUnit = _line('x', const Amount.grams(300), [_pack('1 jar', const Amount.pieces(1), lidl: 100)]);
      expect(() => choosePacks(wrongUnit, Store.lidl), throwsArgumentError);
      final empty = _line('x', const Amount.grams(300), [_pack('empty', const Amount.grams(0), lidl: 100)]);
      expect(() => choosePacks(empty, Store.lidl), throwsArgumentError);
    });
  });

  group('ranOutPriceBani', () {
    test('prices the whole need, ignoring what is at home', () {
      // 1200 g of rice without the 500 g at home: two 1 kg bags.
      expect(ranOutPriceBani(_rice, Store.lidl), 2 * 699);
    });

    test('null where the store has no price', () {
      expect(ranOutPriceBani(_rice, Store.carrefour), isNull);
    });
  });

  group('linePriceBani', () {
    test('is the pack price times the count, exact in bani', () {
      final choice = choosePacks(_yogurt, Store.lidl)!;
      expect(linePriceBani(choice, Store.lidl), 1398);
      expect(linePriceBani(choice, Store.auchan), 1358);
    });

    test('fails when the pack has no price in the store', () {
      final line = _line('x', const Amount.grams(300), [_pack('300 g', const Amount.grams(300), lidl: 100)]);
      final choice = choosePacks(line, Store.lidl)!;
      expect(() => linePriceBani(choice, Store.kaufland), throwsStateError);
    });
  });

  group('totals', () {
    test('total at the till and left to buy are exact sums in bani', () {
      expect(totalBani([899, 149, 1199]), 2247);
      expect(totalBani([]), 0);
      // Ten times 0,10 lei is exactly 1 leu, unlike 0.1 in doubles.
      expect(totalBani(List.filled(10, 10)), 100);
    });
  });

  group('summarizeList', () {
    final lines = [_tomatoes, _onions, _yogurt, _rice, _milk];

    test('splits lines to buy from lines covered at home', () {
      final s = summarizeList(lines, Store.lidl);
      expect(s.toBuy.map((e) => e.line.id), ['rosii', 'ceapa', 'iaurt', 'orez']);
      expect(s.covered.map((e) => e.line.id), ['lapte']);
      expect(s.itemCount, 4);
      expect(s.coveredCount, 1);
      expect(s.totalBani, 899 + 149 + 1398 + 699);
      expect(s.leftBani, s.totalBani);
      expect(s.inBasketCount, 0);
      expect(s.progressPercent, 0);
    });

    test('ticking a line moves its price from left to buy, not from the total', () {
      final s = summarizeList(lines, Store.lidl, inBasket: {'rosii'});
      expect(s.totalBani, 899 + 149 + 1398 + 699);
      expect(s.leftBani, 149 + 1398 + 699);
      expect(s.inBasketCount, 1);
      expect(s.leftCount, 3);
      expect(s.progressPercent, 25);
      expect(s.isInBasket(s.toBuy.first), isTrue);
    });

    test('progress is rounded to whole percent', () {
      final three = [_tomatoes, _yogurt, _rice];
      expect(summarizeList(three, Store.lidl, inBasket: {'rosii'}).progressPercent, 33);
      expect(summarizeList(three, Store.lidl, inBasket: {'rosii', 'iaurt'}).progressPercent, 67);
    });

    test('ran out moves a covered line onto the list at full need', () {
      final s = summarizeList(lines, Store.lidl, ranOut: {'lapte'});
      expect(s.covered, isEmpty);
      final milk = s.toBuy.last;
      expect(milk.line.id, 'lapte');
      expect(milk.ranOut, isTrue);
      expect(milk.choice!.count, 1);
      expect(milk.priceBani, 649);
    });

    test('ran out on a partly covered line buys the full need', () {
      final s = summarizeList(lines, Store.lidl, ranOut: {'orez'});
      expect(s.toBuy.firstWhere((e) => e.line.id == 'orez').priceBani, 1398);
    });

    test('ticks on covered or unknown lines are ignored', () {
      final s = summarizeList(lines, Store.lidl, inBasket: {'lapte', 'nothing'});
      expect(s.inBasketCount, 0);
      expect(s.leftBani, s.totalBani);
    });

    test('a ticked line that becomes covered leaves the basket count', () {
      final s = summarizeList([_tomatoes, _milk], Store.lidl, ranOut: {'lapte'}, inBasket: {'lapte'});
      expect(s.inBasketCount, 1);
      final back = summarizeList([_tomatoes, _milk], Store.lidl, inBasket: {'lapte'});
      expect(back.inBasketCount, 0);
    });

    test('prices change with the store', () {
      expect(summarizeList(lines, Store.auchan).totalBani, 849 + 139 + 1358 + 669);
    });

    test('dates the prices by the oldest shelf reading used', () {
      final older = DateTime.utc(2026, 12, 10);
      final mixed = [
        _tomatoes,
        _line('x', const Amount.grams(100), [_pack('100 g', const Amount.grams(100), lidl: 100, seenOn: older)]),
      ];
      expect(summarizeList(mixed, Store.lidl).pricesFrom, older);
      expect(summarizeList([_tomatoes], Store.lidl).pricesFrom, _seen);
    });

    test('an empty or fully covered list costs nothing and has no date', () {
      final empty = summarizeList([], Store.lidl);
      expect(empty.totalBani, 0);
      expect(empty.progressPercent, 0);
      expect(empty.pricesFrom, isNull);
      final covered = summarizeList([_milk], Store.lidl);
      expect(covered.itemCount, 0);
      expect(covered.coveredCount, 1);
      expect(covered.pricesFrom, isNull);
    });
  });

  group('chains without prices', () {
    final lines = [_tomatoes, _onions, _yogurt, _rice, _milk];

    test('the Monitor chains are listed, Cora and Metro are not', () {
      expect(Store.values.map((s) => s.name), [
        'auchan',
        'carrefour',
        'kaufland',
        'lidl',
        'megaImage',
        'penny',
        'profi',
        'selgros',
      ]);
    });

    test('storesWithPrices names only chains with at least one price', () {
      expect(storesWithPrices(lines), {Store.lidl, Store.kaufland, Store.auchan});
      expect(storesWithPrices(const []), isEmpty);
    });

    test('a chain with no prices keeps the packs and invents no price', () {
      final s = summarizeList(lines, Store.carrefour);
      expect(s.toBuy.map((e) => e.line.id), ['rosii', 'ceapa', 'iaurt', 'orez']);
      expect(s.toBuy.every((e) => e.priceBani == null && !e.isPriced), isTrue);
      expect(s.covered.map((e) => e.line.id), ['lapte']);
      expect(s.unpricedCount, 4);
      expect(s.hasNoPrices, isTrue);
      expect(s.isFullyPriced, isFalse);
      expect(s.totalBani, 0);
      expect(s.leftBani, 0);
      expect(s.pricesFrom, isNull);
    });

    test('unpriced packs cover the need with the least left over', () {
      final s = summarizeList(lines, Store.penny);
      // 600 g of yogurt: 2 x 400 g tubs; 2 onions missing: 1 pair, not a net.
      expect(s.toBuy.firstWhere((e) => e.line.id == 'iaurt').choice!.count, 2);
      expect(s.toBuy.firstWhere((e) => e.line.id == 'ceapa').choice!.pack.label, '2 loose onions');
      expect(coverWithoutPrices(_milk), isNull);
      expect(coverWithoutPrices(_milk, useHome: false)!.count, 1);
    });

    test('a partly priced list totals the priced lines and counts the rest', () {
      final odd = _line('x', const Amount.grams(100), [_pack('100 g', const Amount.grams(100), kaufland: 250)]);
      final s = summarizeList([_tomatoes, odd], Store.lidl, inBasket: {'x'});
      expect(s.pricedCount, 1);
      expect(s.unpricedCount, 1);
      expect(s.isFullyPriced, isFalse);
      expect(s.hasNoPrices, isFalse);
      expect(s.totalBani, 899);
      expect(s.leftBani, 899);
      expect(s.inBasketCount, 1);
      expect(s.pricesFrom, _seen);
    });

    test('a fully priced list says so', () {
      final s = summarizeList(lines, Store.lidl);
      expect(s.isFullyPriced, isTrue);
      expect(s.unpricedCount, 0);
      expect(s.toBuy.every((e) => e.isPriced), isTrue);
    });
  });

  group('linesForPlan', () {
    Recipe recipe(String dishId, List<String> ingredientIds) => Recipe(
      dishId: dishId,
      servings: 3,
      ingredients: [
        for (final id in ingredientIds)
          Ingredient(id: id, name: id, nameEn: id, amount: const Amount.grams(100), grams: 100),
      ],
      steps: const [],
    );
    final recipes = {
      'fasole': recipe('fasole', ['rosii', 'ceapa']),
      'pui': recipe('pui', ['orez', 'ceapa']),
    };
    final lines = [_tomatoes, _rice, _onions, _milk];
    List<String> ids(Iterable<String> planned) =>
        linesForPlan(lines, recipes: recipes, plannedDishIds: planned).map((l) => l.id).toList();

    test('keeps the lines the planned dishes use, and staples no recipe uses', () {
      expect(ids(['fasole']), ['rosii', 'ceapa', 'lapte']);
      expect(ids(['pui']), ['orez', 'ceapa', 'lapte']);
      expect(ids(['fasole', 'pui']), ['rosii', 'orez', 'ceapa', 'lapte']);
    });

    test('an empty plan or an unknown dish leaves only the staples', () {
      expect(ids([]), ['lapte']);
      expect(ids(['nothing']), ['lapte']);
    });
  });
}

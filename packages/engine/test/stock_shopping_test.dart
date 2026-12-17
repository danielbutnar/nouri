// Liquid stock is bought as cubes or powder (completeness critic,
// 2026-12-17; 0013 Q8, Q10). The `stock-cube` class holds both a recipe's
// reconstituted stock (CIQUAL "dehydrated and reconstituted", measured in ml)
// and dry stock (cubes, Vegeta). Before, 950 ml of chicken stock was summed
// and priced as 950 g of cubes (95 cubes). Now a liquid line is bought as the
// dry stock it is made from (`from_liquid` in knowledge/shop/classes.yaml).
// Prices here are made up.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

const _data = '../../app/assets/data';

Map<String, dynamic> _json(String name) => jsonDecode(File('$_data/$name').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final foods = FoodTable.fromJson(_json('foods.json'));
  final shop = ShopCatalog.fromJson(_json('shop.json'));
  final library = RecipeLibrary(foods: foods, shop: shop, public: RecipePack.fromJson(_json('recipes.json')));
  final stock = shop['stock-cube']!;

  // A box of 6 cubes, 60 g, at 6 lei (made up).
  final pack = PricePack.fromJson({
    'format': 'nouri-prices/1',
    'source': 'Monitorul Prețurilor (Consiliul Concurenței)',
    'sourceUrl': 'https://monitorulpreturilor.info/',
    'collectedOn': '2026-12-16',
    'robotsCheckedOn': '2026-12-16',
    'robotsAllowed': true,
    'stores': {
      'lidl': {
        'stock-cube': [
          {
            'product': 'Supă concentrată de pui 6 cuburi 60 g',
            'sizeValue': 60,
            'sizeUnit': 'g',
            'bani': 600,
            'seenOn': '2026-12-14',
          },
        ],
      },
    },
  });

  test('each ratio is CIQUAL\'s sodium in the reconstituted food over the dehydrated one, rounded up', () {
    const pairs = {25947: 11174, 25948: 11041, 25930: 11001};
    expect(stock.fromLiquid.keys.toSet(), pairs.keys.toSet());
    for (final MapEntry(key: liquid, value: dry) in pairs.entries) {
      final wet = foods.nutrientsFor(liquid, 100)['sodium_mg']!.amount!;
      final powder = foods.nutrientsFor(dry, 100)['sodium_mg']!.amount!;
      final ratio = wet / powder;
      expect(stock.fromLiquid[liquid], greaterThanOrEqualTo(ratio), reason: '$liquid');
      expect(stock.fromLiquid[liquid]! - ratio, lessThan(0.001), reason: '$liquid');
    }
    // A litre of stock is a cube or two (10-22 g), never a litre of cubes.
    for (final r in stock.fromLiquid.values) {
      expect(1000 * r, inInclusiveRange(10, 25));
    }
  });

  test('every stock line of the public recipes is dry stock or a liquid with a ratio', () {
    for (final r in library.recipes.values) {
      for (final i in r.ingredients.where((i) => i.shop == 'stock-cube')) {
        final dry = (foods.food(i.food)!.nameEn ?? '').contains('dehydrated') && !stock.fromLiquid.containsKey(i.food);
        expect(dry || stock.fromLiquid.containsKey(i.food), isTrue, reason: '${r.id}: ciqual:${i.food}');
        if (dry) expect(foods.food(i.food)!.nameEn, isNot(contains('reconstituted')), reason: r.id);
      }
    }
  });

  test('chicken soup: 950 ml of stock buys about 13 g of dry stock, one box of cubes, priced as such', () {
    final soup = library.recipes['chicken-soup']!;
    final line = soup.ingredients.singleWhere((i) => i.shop == 'stock-cube');
    expect(line.food, 25947);
    expect(line.grams, 950);
    final cooking = PlannedCooking(recipe: soup, portionQuarters: List.filled(soup.servings, 4));
    final grams = gramsByShopClass([cooking], shop);
    expect(grams['stock-cube'], closeTo(950 * 0.014, 1e-9));

    final lines = shoppingLinesFor(grams, catalog: shop, prices: pack).lines;
    final stockLine = lines.singleWhere((l) => l.id == 'stock-cube');
    final choice = choosePacks(stockLine, Store.lidl)!;
    expect(choice.count, 1, reason: 'one box of 6 cubes, not 16 boxes');
    expect(choice.pack.prices[Store.lidl]!.bani, 600);

    // Cost per serving: 13.3 g at 10 bani a gram over the soup's servings.
    final cost = library.costPerServing('chicken-soup', pack, store: Store.lidl)!;
    final stockShare = (950 * 0.014 * 600 / 60 / soup.servings).round();
    expect(cost.knownBani, stockShare);
    expect(cost.knownBani, lessThan(100), reason: 'under 1 leu of stock a serving');
  });

  test('without a price pack the list offers a box of cubes or a bag of powder, never a litre carton', () {
    final soup = library.recipes['chicken-soup']!;
    final grams = gramsByShopClass([
      PlannedCooking(recipe: soup, portionQuarters: List.filled(soup.servings, 4)),
    ], shop);
    final line = shoppingLinesFor(grams, catalog: shop).lines.singleWhere((l) => l.id == 'stock-cube');
    expect(line.need.value, closeTo(13.3, 1e-9));
    expect(line.packs.map((p) => p.label), isNot(contains('carton')));
  });

  test('dry stock (Vegeta) is still bought by its own grams', () {
    expect(stock.boughtGrams(11041, 25), 25);
    expect(stock.boughtGrams(25948, 1000), closeTo(13, 1e-9));
  });
}

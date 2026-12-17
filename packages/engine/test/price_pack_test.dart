// Private price packs (nouri-prices/1) and shopping lines from planned
// recipes (0006 prices override, 0013 Q1, Q8, Q10). Prices here are made up.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

import '../tool/src/recipe_build.dart';

Map<String, dynamic> _pack({Map<String, Object?>? stores, Map<String, Object?> extra = const {}}) => {
  'format': 'nouri-prices/1',
  'source': 'Monitorul Prețurilor (Consiliul Concurenței)',
  'sourceUrl': 'https://monitorulpreturilor.info/',
  'collectedOn': '2026-12-16',
  'robotsCheckedOn': '2026-12-16',
  'robotsAllowed': true,
  'area': 'TESTOPOLIS',
  'stores':
      stores ??
      {
        'kaufland': {
          'milk': [
            {'product': 'Lapte 1.5% 1L', 'sizeValue': 1000, 'sizeUnit': 'ml', 'bani': 659, 'seenOn': '2026-12-14'},
          ],
          'chicken-egg': [
            {'product': 'Ouă M 10 buc', 'sizeValue': 10, 'sizeUnit': 'piece', 'bani': 1599, 'seenOn': '2026-12-12'},
            {'product': 'Ouă L 6 buc', 'sizeValue': 6, 'sizeUnit': 'piece', 'bani': 1049, 'seenOn': '2026-12-14'},
          ],
          'wheat-flour': [
            {'product': 'Făină albă 1 kg', 'sizeValue': 1, 'sizeUnit': 'kg', 'bani': 489, 'seenOn': '2026-12-14'},
          ],
        },
        'lidl': {
          'chicken-egg': [
            {'product': 'Ouă M 10 buc', 'sizeValue': 10, 'sizeUnit': 'piece', 'bani': 1499, 'seenOn': '2026-12-14'},
          ],
          'onion': [
            {
              'product': 'Ceapă galbenă',
              'sizeValue': 1000,
              'sizeUnit': 'g',
              'loose': true,
              'bani': 299,
              'seenOn': '2026-12-14',
            },
          ],
        },
      },
  ...extra,
};

void main() {
  final repo = Directory.current.path.endsWith('engine') ? '../..' : '.';
  final catalog = ShopCatalog.fromJson(
    jsonDecode(encodeShop(buildShop(File('$repo/knowledge/shop/classes.yaml').readAsStringSync()).json))
        as Map<String, dynamic>,
  );

  group('PricePack.fromJson', () {
    test('reads chains, classes, sizes, prices and dates', () {
      final pack = PricePack.fromJson(_pack());
      expect(pack.source, 'Monitorul Prețurilor (Consiliul Concurenței)');
      expect(pack.collectedOn, DateTime.utc(2026, 12, 16));
      expect(pack.area, 'TESTOPOLIS');
      expect(pack.stores, {Store.kaufland, Store.lidl});
      expect(pack.classIds, {'milk', 'chicken-egg', 'wheat-flour', 'onion'});
      expect(pack.priceCount, 6);
      final flour = pack.productsAt(Store.kaufland, 'wheat-flour').single;
      expect(flour.size, const PackSize(1000, SizeUnit.g));
      expect(flour.bani, 489);
      expect(flour.seenOn, DateTime.utc(2026, 12, 14));
      expect(pack.productsAt(Store.lidl, 'onion').single.size.loose, isTrue);
      expect(pack.productsFor('chicken-egg').keys, {Store.kaufland, Store.lidl});
      expect(pack.productsAt(Store.penny, 'milk'), isEmpty);
    });

    final bad = <String, Map<String, dynamic>>{
      'another format': _pack(extra: {'format': 'nouri-recipes/1'}),
      'robots not recorded as allowing': _pack(extra: {'robotsAllowed': false}),
      'no robots record': _pack()..remove('robotsAllowed'),
      'robots checked after the collection': _pack(extra: {'robotsCheckedOn': '2026-12-17'}),
      'no source': _pack(extra: {'source': ''}),
      'not a real date': _pack(extra: {'collectedOn': '2026-02-30'}),
      'a fixture pack': _pack(extra: {'fixture': true}),
      'an unknown chain': _pack(
        stores: {
          'cora': {'milk': <Object?>[]},
        },
      ),
      'a price without a date': _pack(
        stores: {
          'lidl': {
            'milk': [
              {'product': 'Lapte', 'sizeValue': 1, 'sizeUnit': 'l', 'bani': 500},
            ],
          },
        },
      ),
      'a price in lei, not bani': _pack(
        stores: {
          'lidl': {
            'milk': [
              {'product': 'Lapte', 'sizeValue': 1, 'sizeUnit': 'l', 'bani': 6.49, 'seenOn': '2026-12-14'},
            ],
          },
        },
      ),
      'a shelf date after the collection': _pack(
        stores: {
          'lidl': {
            'milk': [
              {'product': 'Lapte', 'sizeValue': 1, 'sizeUnit': 'l', 'bani': 649, 'seenOn': '2026-12-20'},
            ],
          },
        },
      ),
      'an unknown size unit': _pack(
        stores: {
          'lidl': {
            'milk': [
              {'product': 'Lapte', 'sizeValue': 1, 'sizeUnit': 'gallon', 'bani': 649, 'seenOn': '2026-12-14'},
            ],
          },
        },
      ),
      'a size of 0': _pack(
        stores: {
          'lidl': {
            'milk': [
              {'product': 'Lapte', 'sizeValue': 0, 'sizeUnit': 'l', 'bani': 649, 'seenOn': '2026-12-14'},
            ],
          },
        },
      ),
    };
    for (final MapEntry(key: why, value: json) in bad.entries) {
      test('refuses $why', () => expect(() => PricePack.fromJson(json), throwsFormatException));
    }

    test('a fixture pack loads only when asked for (tests and dry runs)', () {
      final pack = PricePack.fromJson(_pack(extra: {'fixture': true}), allowFixture: true);
      expect(pack.isFixture, isTrue);
    });
  });

  group('gramsByShopClass and cookingsForFixedDays', () {
    CatalogRecipe recipe(String id, int servings, List<(String?, double, bool)> ingredients) => CatalogRecipe(
      id: id,
      name: RecipeText(id, id),
      subtitle: const RecipeText('', ''),
      source: const RecipeSource(
        name: 'test',
        url: 'https://example.org',
        licence: 'CC0-1.0',
        credit: 'test',
        changed: false,
        changes: [],
      ),
      quality: const RecipeQuality(signal: QualitySignal.rated, note: ''),
      servings: servings,
      minutes: 30,
      level: Level.values.first,
      meals: const [],
      fast: FastType.values.first,
      pregnancySafe: true,
      equipment: const [],
      ingredients: [
        for (final (shop, g, optional) in ingredients)
          CatalogIngredient(
            food: 1,
            taxon: null,
            shop: shop,
            grams: g,
            measure: Measure(g, 'g'),
            name: const RecipeText('x', 'x'),
            optional: optional,
          ),
      ],
      steps: const [],
      availableInRomania: true,
      romaniaNote: '',
    );

    final omelette = recipe('omelette', 2, [('chicken-egg', 200, false), ('milk', 100, false), (null, 50, false)]);
    final bread = recipe('bread', 4, [('wheat-flour', 500, false), ('onion', 40, true)]);

    test('sums grams over servings and each eater\'s portion step; skips water and optional items', () {
      final grams = gramsByShopClass([
        PlannedCooking(recipe: omelette, portionQuarters: const [4, 4]), // exactly the recipe
        PlannedCooking(recipe: omelette, portionQuarters: const [6, 3]), // 9/4 servings of 2
        PlannedCooking(recipe: bread, portionQuarters: const [4]), // 1 of 4 servings
      ], catalog);
      expect(grams['chicken-egg'], closeTo(200 + 200 * 9 / 8, 1e-9));
      expect(grams['milk'], closeTo(100 + 100 * 9 / 8, 1e-9));
      expect(grams['wheat-flour'], closeTo(125, 1e-9));
      expect(grams.containsKey('onion'), isFalse);
    });

    test('only fixed days are shopped now; a leftover counts on its cooking day', () {
      final recipes = {'omelette': omelette, 'bread': bread};
      final slots = [
        const PlannedSlot(day: 0, meal: MealSlot.dinner, kind: SlotKind.cook, recipeId: 'omelette', portions: {'a': 4}),
        const PlannedSlot(
          day: 1,
          meal: MealSlot.dinner,
          kind: SlotKind.leftover,
          recipeId: 'omelette',
          portions: {'a': 4},
          leftoverFromDay: 0,
        ),
        const PlannedSlot(day: 2, meal: MealSlot.dinner, kind: SlotKind.free),
        const PlannedSlot(day: 3, meal: MealSlot.dinner, kind: SlotKind.cook, recipeId: 'bread', portions: {'a': 4}),
        const PlannedSlot(day: 1, meal: MealSlot.lunch, kind: SlotKind.cook, recipeId: 'unknown', portions: {'a': 4}),
        const PlannedSlot(day: 2, meal: MealSlot.dinner, kind: SlotKind.empty),
      ];
      final cookings = cookingsForFixedDays(slots, recipes: recipes, fixedDays: 3);
      expect(cookings.map((c) => c.recipe.id), ['omelette', 'omelette']);
      expect(cookingsForFixedDays(slots, recipes: recipes, fixedDays: 4).map((c) => c.recipe.id), [
        'omelette',
        'omelette',
        'bread',
      ]);
    });
  });

  group('shoppingLinesFor', () {
    final need = {'chicken-egg': 600.0, 'milk': 1500.0, 'wheat-flour': 300.0, 'onion': 330.0, 'not-a-class': 5.0};

    test('without a price pack: typical packs, no price, the line shows as unpriced', () {
      final result = shoppingLinesFor(need, catalog: catalog);
      expect(result.unknownClasses, ['not-a-class']);
      final eggs = result.lines.firstWhere((l) => l.id == 'chicken-egg');
      expect(eggs.need, const Amount.grams(600));
      expect(eggs.packs.map((p) => p.size.value), [300, 500]); // 6 and 10 eggs of 50 g
      expect(eggs.packs.every((p) => p.prices.isEmpty && p.label.contains('typical')), isTrue);
      final summary = summarizeList(result.lines, Store.kaufland);
      expect(summary.hasNoPrices, isTrue);
      expect(summary.totalBani, 0);
      expect(summary.pricesFrom, isNull);
    });

    test('with a price pack: real packs, the lowest till total, one total with its date', () {
      final pack = PricePack.fromJson(_pack());
      final result = shoppingLinesFor(need, catalog: catalog, prices: pack, atHomeGrams: {'wheat-flour': 300});
      final eggs = result.lines.firstWhere((l) => l.id == 'chicken-egg');
      // Ouă M 10 buc is sold at both chains under the same name: one pack, two prices.
      final ten = eggs.packs.firstWhere((p) => p.label == 'Ouă M 10 buc');
      expect(ten.size, const Amount.grams(500));
      expect(ten.prices.keys, {Store.kaufland, Store.lidl});
      // 600 g of eggs at Kaufland: 10 + 6 is not a single size; the rule tries
      // each size: 2 x 6 (2098) vs 2 x 10 (3198): 2 x 6 wins.
      final kaufland = summarizeList(result.lines, Store.kaufland);
      final eggLine = kaufland.toBuy.firstWhere((e) => e.line.id == 'chicken-egg');
      expect(eggLine.choice!.pack.label, 'Ouă L 6 buc');
      expect(eggLine.choice!.count, 2);
      expect(eggLine.priceBani, 2098);
      // Milk: 1500 g = 1456.3 ml... at 1.03 g/ml one 1 L pack holds 1030 g: 2 packs.
      final milk = kaufland.toBuy.firstWhere((e) => e.line.id == 'milk');
      expect(milk.choice!.count, 2);
      expect(milk.priceBani, 1318);
      // Flour is at home; onion has no Kaufland price: unpriced, never guessed.
      expect(kaufland.covered.map((e) => e.line.id), ['wheat-flour']);
      final onion = kaufland.toBuy.firstWhere((e) => e.line.id == 'onion');
      expect(onion.isPriced, isFalse);
      expect(kaufland.totalBani, 2098 + 1318);
      expect(kaufland.pricesFrom, DateTime.utc(2026, 12, 14));
      // At Lidl the loose onion is priced per kg and bought by the piece
      // (0013 Q10): 330 g is 3 onions of 110 g at 2.99 lei/kg, 33 bani each,
      // never a whole kilogram.
      final lidl = summarizeList(result.lines, Store.lidl);
      final onionLidl = lidl.toBuy.firstWhere((e) => e.line.id == 'onion');
      expect(onionLidl.choice!.pack.size, const Amount.grams(110));
      expect(onionLidl.choice!.pack.label, contains('loose'));
      expect(onionLidl.choice!.count, 3);
      expect(onionLidl.priceBani, 99);
      expect(lidl.toBuy.firstWhere((e) => e.line.id == 'milk').isPriced, isFalse);
    });

    test('loose food without a piece weight is bought in 100 g steps at its share of the per-kg price', () {
      final loose = catalog.classes.firstWhere(
        (c) => c.gramsPerPiece == null && c.monitor?.loose == 'kg',
        orElse: () => throw StateError('no loose class without a piece weight'),
      );
      final pack = PricePack.fromJson(
        _pack(
          stores: {
            'lidl': {
              loose.id: [
                {
                  'product': 'Vrac',
                  'sizeValue': 1,
                  'sizeUnit': 'kg',
                  'loose': true,
                  'bani': 1999,
                  'seenOn': '2026-12-14',
                },
              ],
            },
          },
        ),
      );
      final result = shoppingLinesFor({loose.id: 250}, catalog: catalog, prices: pack);
      final entry = summarizeList(result.lines, Store.lidl).toBuy.single;
      expect(entry.choice!.pack.size, const Amount.grams(100));
      expect(entry.choice!.count, 3); // 300 g, the smallest step that covers 250 g
      expect(entry.priceBani, 3 * 200); // 19.99 lei/kg: 199.9 bani per 100 g, rounded to 200
    });

    test('a packed product (not loose) is still bought in whole packs', () {
      final pack = PricePack.fromJson(_pack());
      final result = shoppingLinesFor({'wheat-flour': 300}, catalog: catalog, prices: pack);
      final entry = summarizeList(result.lines, Store.kaufland).toBuy.single;
      expect(entry.choice!.pack.size, const Amount.grams(1000));
      expect(entry.priceBani, 489);
    });

    test('a class the pack lacks falls back to typical packs without a price', () {
      final pack = PricePack.fromJson(_pack());
      final result = shoppingLinesFor({'rice': 400}, catalog: catalog, prices: pack);
      expect(result.lines.single.packs.every((p) => p.prices.isEmpty), isTrue);
    });

    test('lines follow the aisle order of the catalogue', () {
      final result = shoppingLinesFor(need, catalog: catalog);
      final order = [for (final l in result.lines) catalog.aisles.indexOf(l.aisle)];
      expect(order, [...order]..sort());
    });
  });
}

// Shopping lines from mockup A's prototype (DCLogic `SHOP`): what the plan's
// first three days need, what is at home, and the packs on the shelf with
// prices for Lidl, Kaufland and Auchan read on 14 Dec 2026.
//
// Prices are per pack, in bani, from the prototype's price table. The
// prototype priced multi-pack lines as a whole (2 x 400 g yogurt = 13,99),
// so a till total here can differ from the mockup's by 1 ban per such line.
import 'package:engine/engine.dart';

final _seen = DateTime.utc(2026, 12, 14);

Pack _pack(String label, Amount size, int lidl, int kaufland, int auchan) => Pack(
  label: label,
  size: size,
  prices: {
    Store.lidl: Price(lidl, seenOn: _seen),
    Store.kaufland: Price(kaufland, seenOn: _seen),
    Store.auchan: Price(auchan, seenOn: _seen),
  },
);

/// Display names of the stores.
const storeNames = {Store.lidl: 'Lidl', Store.kaufland: 'Kaufland', Store.auchan: 'Auchan'};

/// The aisles in shop order.
const aisles = ['Fruit and vegetables', 'Bakery', 'Dairy and eggs', 'Pantry', 'Meat and fish'];

/// Shopping lines for days 1 to 3, in the mockup's order.
final List<ShoppingLine> demoShoppingLines = [
  ShoppingLine(
    id: 'rosii',
    aisle: aisles[0],
    name: 'Roșii',
    nameEn: 'Tomatoes',
    picture: 'rosii',
    need: const Amount.grams(750),
    packs: [_pack('1 kg, loose', const Amount.grams(1000), 899, 939, 849)],
  ),
  ShoppingLine(
    id: 'ceapa',
    aisle: aisles[0],
    name: 'Ceapă galbenă',
    nameEn: 'Yellow onions',
    picture: 'ceapa',
    need: const Amount.pieces(4),
    atHome: const Amount.pieces(2),
    packs: [
      _pack('2 loose onions, about 300 g', const Amount.pieces(2), 149, 159, 139),
      _pack('1 net, 1 kg', const Amount.pieces(7), 349, 369, 339),
    ],
  ),
  ShoppingLine(
    id: 'vinete',
    aisle: aisles[0],
    name: 'Vinete',
    nameEn: 'Aubergines',
    picture: 'salata-vinete',
    need: const Amount.grams(1000),
    packs: [_pack('3 aubergines, about 1 kg', const Amount.grams(1000), 1199, 1309, 1189)],
  ),
  ShoppingLine(
    id: 'mere',
    aisle: aisles[0],
    name: 'Mere',
    nameEn: 'Apples',
    picture: 'mere',
    need: const Amount.pieces(6),
    packs: [_pack('1 bag, 1,5 kg', const Amount.pieces(9), 749, 789, 719)],
  ),
  ShoppingLine(
    id: 'paine',
    aisle: aisles[1],
    name: 'Pâine de casă',
    nameEn: 'Country loaf',
    picture: 'paine',
    need: const Amount(8, Unit.slice),
    packs: [_pack('1 loaf, 500 g', const Amount(12, Unit.slice), 549, 589, 539)],
  ),
  ShoppingLine(
    id: 'oua',
    aisle: aisles[2],
    name: 'Ouă',
    nameEn: 'Eggs, size M',
    picture: 'oua',
    need: const Amount.pieces(6),
    packs: [_pack('1 pack of 10', const Amount.pieces(10), 1249, 1299, 1179)],
  ),
  ShoppingLine(
    id: 'iaurt',
    aisle: aisles[2],
    name: 'Iaurt grecesc',
    nameEn: 'Greek yogurt',
    picture: 'iaurt',
    need: const Amount.grams(600),
    packs: [_pack('400 g tub', const Amount.grams(400), 699, 749, 679)],
  ),
  ShoppingLine(
    id: 'branza',
    aisle: aisles[2],
    name: 'Telemea de vacă',
    nameEn: 'Brined cheese',
    picture: 'branza',
    need: const Amount.grams(200),
    packs: [_pack('1 pack, 400 g', const Amount.grams(400), 1589, 1739, 1579)],
  ),
  ShoppingLine(
    id: 'orez',
    aisle: aisles[3],
    name: 'Orez bob lung',
    nameEn: 'Long-grain rice',
    picture: 'orez',
    need: const Amount.grams(1200),
    atHome: const Amount.grams(500),
    packs: [_pack('1 kg bag', const Amount.grams(1000), 699, 739, 669)],
  ),
  ShoppingLine(
    id: 'zacusca',
    aisle: aisles[3],
    name: 'Zacuscă de legume',
    nameEn: 'Vegetable spread',
    picture: 'zacusca-paine',
    need: const Amount.millilitres(250),
    packs: [_pack('1 jar, 314 ml', const Amount.millilitres(314), 899, 969, 879)],
  ),
  ShoppingLine(
    id: 'pastrav',
    aisle: aisles[4],
    name: 'Păstrăv proaspăt',
    nameEn: 'Fresh trout',
    picture: 'pastrav-legume',
    need: const Amount.pieces(2),
    packs: [_pack('2 trout, about 700 g', const Amount.pieces(2), 3889, 4059, 3679)],
  ),
  ShoppingLine(
    id: 'pui',
    aisle: aisles[4],
    name: 'Pulpe inferioare de pui',
    nameEn: 'Chicken drumsticks',
    picture: 'pui-orez',
    need: const Amount.pieces(6),
    packs: [_pack('1 tray, 1 kg', const Amount.pieces(6), 1999, 2139, 1939)],
  ),
  ShoppingLine(
    id: 'lapte',
    aisle: aisles[3],
    name: 'Lapte 1,5%',
    nameEn: 'Milk',
    picture: 'lapte',
    need: const Amount.millilitres(300),
    atHome: const Amount.millilitres(1000),
    packs: [_pack('1 carton, 1 l', const Amount.millilitres(1000), 649, 709, 639)],
  ),
  ShoppingLine(
    id: 'fasole',
    aisle: aisles[3],
    name: 'Fasole albă',
    nameEn: 'White beans',
    picture: 'fasole-tocanita',
    need: const Amount.grams(400),
    atHome: const Amount.grams(1000),
    packs: [_pack('1 bag, 500 g', const Amount.grams(500), 799, 839, 769)],
  ),
  ShoppingLine(
    id: 'ulei',
    aisle: aisles[3],
    name: 'Ulei de floarea-soarelui',
    nameEn: 'Sunflower oil',
    picture: 'ulei',
    need: const Amount.millilitres(150),
    atHome: const Amount.millilitres(1000),
    packs: [_pack('1 bottle, 1 l', const Amount.millilitres(1000), 949, 1029, 929)],
  ),
];

/// How a dish picture is cropped to show one ingredient in a 56 px row
/// (prototype: `transform: scale(); transform-origin`). Groceries need none.
const shopPictureCrops = <String, ({double zoom, double x, double y})>{
  'vinete': (zoom: 3.2, x: 0.90, y: 0.10),
  'zacusca': (zoom: 3.4, x: 0.88, y: 0.18),
  'pastrav': (zoom: 1.9, x: 0.50, y: 0.42),
  'pui': (zoom: 2.3, x: 0.38, y: 0.48),
  'fasole': (zoom: 2.4, x: 0.47, y: 0.51),
};

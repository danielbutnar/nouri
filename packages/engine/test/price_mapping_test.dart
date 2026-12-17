// The reviewed mapping from Nouri's shopping classes to monitor products
// (knowledge/shop/classes.yaml `monitor`, 0013 Q10), checked on product names
// written by us in the style of Romanian shelf labels. Every class needs at
// least one example here: a class whose patterns or size parsing break
// fails CI (the Q10 revisit trigger "parsing fails the CI check for a
// class"). Not checked against the live monitor (TLS): a blind spot.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

import '../tool/prices/src/collector.dart';
import '../tool/src/recipe_build.dart';

const _l = 'LEGUME > PROASPETE > ALTELE';
const _cond = 'CONDIMENTE, CONSERVANTI';
const _ab = 'ALIMENTE DE BAZA > ALTELE';
const _sos = 'ALIMENTE DE BAZA > SOSURI/PROD TARTINABILE';
const _cons = 'CONSERVE > ALTELE';
const _fra = 'FRUCTE > ALTELE (FRUCTE CONG, FRUCTE/NUCI)';

/// (category path, product name, unit, expected class).
const _examples = <(String, String, String, String)>[
  (_l, 'Ceapă galbenă', 'KG', 'onion'),
  (_l, 'Ceapă roșie 1kg', 'BUC', 'onion'),
  (_l, 'Usturoi 3 buc', 'BUC', 'garlic'),
  (_cond, 'Usturoi granulat 20 g', 'BUC', 'garlic-powder'),
  (_l, 'Eșalotă 250g', 'BUC', 'shallot'),
  (_l, 'Ceapă verde legătură', 'BUC', 'spring-onion'),
  (_l, 'Arpagic legătură', 'BUC', 'chives'),
  (_l, 'Praz', 'BUC', 'leek'),
  (_l, 'Morcovi 1 kg', 'BUC', 'carrot'),
  (_l, 'Țelină apio', 'BUC', 'celery-stalk'),
  (_l, 'Țelină rădăcină', 'KG', 'celeriac'),
  (_l, 'Rădăcină de pătrunjel', 'KG', 'parsley-root'),
  ('LEGUME > PROASPETE > CARTOFI', 'Cartofi albi 2 kg', 'BUC', 'potato'),
  (_l, 'Cartofi dulci', 'KG', 'sweet-potato'),
  ('LEGUME > PROASPETE > ROSII', 'Roșii ciorchine', 'KG', 'tomato'),
  (_cons, 'Roșii decojite în suc de roșii 400 g', 'BUC', 'canned-tomatoes'),
  (_cons, 'Pasată de roșii 500 g', 'BUC', 'passata'),
  (_cons, 'Pastă de tomate 24% 140 g', 'BUC', 'tomato-paste'),
  (_cons, 'Bulion 0,5 L', 'BUC', 'tomato-paste'),
  (_ab, 'Borș natural 1 L', 'BUC', 'bors'),
  (_ab, 'Borș pentru ciorbă 1 L', 'BUC', 'bors'),
  (_ab, 'Borș de putină 2 L', 'BUC', 'bors'),
  (_l, 'Ardei gras roșu', 'KG', 'bell-pepper'),
  (_l, 'Ardei iute', 'KG', 'chili-pepper'),
  (_l, 'Dovlecei', 'KG', 'courgette'),
  (_l, 'Vinete', 'KG', 'aubergine'),
  (_l, 'Castraveți', 'KG', 'cucumber'),
  (_l, 'Salată verde', 'BUC', 'lettuce'),
  (_l, 'Mangold', 'BUC', 'chard'),
  ('LEGUME > CONGELATE', 'Spanac tocat congelat 450 g', 'BUC', 'spinach'),
  (_l, 'Varză albă', 'KG', 'white-cabbage'),
  (_l, 'Sfeclă roșie', 'KG', 'beetroot'),
  (_l, 'Ridichi legătură', 'BUC', 'radish'),
  (_l, 'Ciuperci champignon 500 g', 'BUC', 'button-mushroom'),
  ('LEGUME > CONGELATE', 'Fasole verde păstăi 450 g', 'BUC', 'green-beans'),
  ('LEGUME > CONGELATE', 'Mazăre verde 400 g', 'BUC', 'peas'),
  (_cons, 'Porumb dulce 340 g', 'BUC', 'sweetcorn'),
  ('CONSERVE > MURATURI', 'Castraveți murați 680 g', 'BUC', 'pickled-cucumber'),
  ('MASLINE', 'Măsline negre 350 g', 'BUC', 'black-olives'),
  (_cons, 'Capere 100 g', 'BUC', 'capers'),
  (_l, 'Pătrunjel verde legătură', 'BUC', 'parsley'),
  (_l, 'Mărar legătură', 'BUC', 'dill'),
  (_l, 'Leuștean legătură', 'BUC', 'lovage'),
  (_l, 'Coriandru verde', 'BUC', 'coriander'),
  (_l, 'Mentă', 'BUC', 'mint'),
  (_l, 'Busuioc', 'BUC', 'basil'),
  (_cond, 'Oregano 10 g', 'BUC', 'dried-herbs'),
  (_cond, 'Foi de dafin 5 g', 'BUC', 'bay-leaf'),
  (_cond, 'Sare iodată 1 kg', 'BUC', 'salt'),
  (_cond, 'Piper negru măcinat 20 g', 'BUC', 'black-pepper'),
  (_cond, 'Boia dulce 50 g', 'BUC', 'paprika'),
  (_cond, 'Boia iute 20 g', 'BUC', 'hot-paprika'),
  (_cond, 'Chimion măcinat 20 g', 'BUC', 'cumin'),
  (_cond, 'Chimen 20 g', 'BUC', 'caraway'),
  (_cond, 'Coriandru măcinat 20 g', 'BUC', 'coriander-seed'),
  (_cond, 'Turmeric 20 g', 'BUC', 'turmeric'),
  (_cond, 'Curry 20 g', 'BUC', 'curry-powder'),
  (_cond, 'Scorțișoară măcinată 15 g', 'BUC', 'cinnamon'),
  (_cond, 'Nucșoară 10 g', 'BUC', 'nutmeg'),
  (_l, 'Ghimbir', 'KG', 'ginger-root'),
  (_cond, 'Vegeta Natur condiment pentru mâncăruri 150 g', 'BUC', 'stock-cube'),
  (_cond, 'Supă concentrată de pui 6 cuburi 60 g', 'BUC', 'stock-cube'),
  (_ab, 'Linte roșie 500 g', 'BUC', 'red-lentils'),
  (_ab, 'Linte verde 500 g', 'BUC', 'green-lentils'),
  (_cons, 'Năut fiert 400 g', 'BUC', 'chickpeas'),
  (_cons, 'Fasole roșie 400 g', 'BUC', 'kidney-beans'),
  (_ab, 'Fasole albă boabe 500 g', 'BUC', 'white-beans'),
  (_ab, 'Mazăre uscată 500 g', 'BUC', 'split-peas'),
  ('ALIMENTE DE BAZA > OREZ', 'Orez bob lung 1 kg', 'BUC', 'rice'),
  (_ab, 'Bulgur 500 g', 'BUC', 'bulgur'),
  ('ALIMENTE DE BAZA > MALAI', 'Mălai extra 1 kg', 'BUC', 'cornmeal'),
  ('ALIMENTE DE BAZA > FAINA', 'Făină albă 000 1 kg', 'BUC', 'wheat-flour'),
  ('PANIFICATIE > PASTE', 'Spaghete nr. 5 500 g', 'BUC', 'dried-pasta'),
  ('CEREALE', 'Fulgi de ovăz 500 g', 'BUC', 'oats'),
  ('PANIFICATIE > ALTELE', 'Pesmet 200 g', 'BUC', 'breadcrumbs'),
  ('FRUCTE > CITRICE', 'Lămâi', 'KG', 'lemon'),
  ('FRUCTE > BANANE', 'Banane', 'KG', 'banana'),
  ('FRUCTE > MERE', 'Mere Golden', 'KG', 'apple'),
  (_fra, 'Stafide 100 g', 'BUC', 'raisins'),
  (_fra, 'Miez de nucă 100 g', 'BUC', 'walnuts'),
  (_sos, 'Unt de arahide 350 g', 'BUC', 'peanut-butter'),
  (_sos, 'Tahini 300 g', 'BUC', 'tahini'),
  ('ALIMENTE DE BAZA > ULEI > ALTELE', 'Ulei de măsline extravirgin 500 ml', 'BUC', 'olive-oil'),
  ('ALIMENTE DE BAZA > ULEI > FLOAREA SOARELUI', 'Ulei de floarea-soarelui 1L', 'BUC', 'sunflower-oil'),
  ('LACTATE > UNT', 'Unt 82% 200 g', 'BUC', 'butter'),
  ('LACTATE > LAPTE', 'Lapte 1.5% 1L', 'BUC', 'milk'),
  ('LACTATE > SMANTANA', 'Smântână 20% 400 g', 'BUC', 'sour-cream'),
  ('LACTATE > FRISCA', 'Smântână lichidă 32% 200 ml', 'BUC', 'whipping-cream'),
  ('LACTATE > SMANTANA', 'Smântână pentru gătit 20% 200 ml', 'BUC', 'whipping-cream'),
  ('LACTATE > IAURTURI', 'Iaurt natural 3,5% 140 g', 'BUC', 'plain-yogurt'),
  ('LACTATE > IAURTURI', 'Iaurt grecesc 10% 150 g', 'BUC', 'greek-yogurt'),
  ('LACTATE > BRANZETURI', 'Brânză de vaci 250 g', 'BUC', 'cottage-cheese'),
  ('LACTATE > BRANZETURI', 'Telemea de vacă 1 kg', 'BUC', 'feta'),
  ('LACTATE > BRANZETURI', 'Parmigiano Reggiano 200 g', 'BUC', 'parmesan'),
  ('LACTATE > BRANZETURI', 'Cașcaval 400 g', 'BUC', 'cascaval'),
  ('OUA > OUA DE GAINA', 'Ouă M 10 buc', 'BUC', 'chicken-egg'),
  ('OUA > OUA DE GAINA', 'Albuș lichid pasteurizat 500 g', 'BUC', 'egg-white'),
  ('LACTATE > BRANZETURI', 'Tofu natur 200 g', 'BUC', 'tofu'),
  ('CARNE > CARNE PROAPSPATA > PASARE', 'Pulpe de pui întregi', 'KG', 'chicken-legs'),
  ('CARNE > CARNE PROAPSPATA > PASARE', 'Piept de pui dezosat 500 g', 'BUC', 'chicken-breast'),
  ('CARNE > CARNE PROAPSPATA > VITA', 'Pulpă de vită', 'KG', 'beef-stew-meat'),
  ('CARNE > CARNE PROAPSPATA > VITA', 'Carne tocată de vită 500 g', 'BUC', 'beef-mince'),
  ('CARNE > CARNE PROAPSPATA > PORC', 'Carne tocată de porc 500 g', 'BUC', 'pork-mince'),
  ('CARNE > CARNE PROAPSPATA > PORC', 'Carne tocată mixtă porc și vită 500 g', 'BUC', 'mixed-mince'),
  ('CARNE > CARNE PROAPSPATA > VITA', 'Carne de vițel 500 g', 'BUC', 'veal'),
  ('CARNE > CARNE PROAPSPATA > ALTELE', 'Pulpă de miel', 'KG', 'lamb'),
  ('CARNE > CARNE PROAPSPATA > PORC', 'Ceafă de porc', 'KG', 'pork-neck'),
  ('CARNE > CARNE PROCESATA > PORC', 'Bacon afumat 150 g', 'BUC', 'bacon'),
  ('CARNE > CARNE PROAPSPATA > PORC', 'Cotlet de porc', 'KG', 'pork-loin'),
  ('MEZELURI > ALTELE', 'Șuncă presată 200 g', 'BUC', 'ham'),
  (_l, 'Broccoli', 'KG', 'broccoli'),
  ('LEGUME > CONGELATE', 'Conopidă congelată 450 g', 'BUC', 'cauliflower'),
  ('MEZELURI > CARNATI', 'Cârnați afumați de porc 400 g', 'BUC', 'smoked-sausage'),
  ('PESTE/FRUCTE DE MARE > PROASPETE > PESTE', 'File de somon 250 g', 'BUC', 'salmon'),
  ('PESTE/FRUCTE DE MARE > CONGELATE > PESTE', 'File de cod congelat 400 g', 'BUC', 'white-fish'),
  (_cons, 'File de anșoa în ulei 50 g', 'BUC', 'anchovies'),
  ('ALIMENTE DE BAZA > ZAHAR', 'Zahăr tos 1 kg', 'BUC', 'sugar'),
  (_cond, 'Zahăr vanilat 8 g', 'BUC', 'vanilla-sugar'),
  (_ab, 'Miere de salcâm 400 g', 'BUC', 'honey'),
  (_ab, 'Praf de copt 10 g', 'BUC', 'baking-powder'),
  (_ab, 'Oțet de vin 500 ml', 'BUC', 'vinegar'),
  (_sos, 'Sos de soia 150 ml', 'BUC', 'soy-sauce'),
  (_sos, 'Ketchup dulce 500 g', 'BUC', 'ketchup'),
  (_sos, 'Maioneză 250 g', 'BUC', 'mayonnaise'),
  (_sos, 'Hrean ras 200 g', 'BUC', 'horseradish'),
  (_sos, 'Muștar 300 g', 'BUC', 'mustard'),
  ('BAUTURI ALCOOLICE > BERE', 'Bere blondă 0.5 L doză', 'BUC', 'beer'),
  ('BAUTURI ALCOOLICE > VIN', 'Vin alb sec 0,75 l', 'BUC', 'cooking-wine'),
  ('CONSERVE > MURATURI', 'Varză murată 900 g', 'BUC', 'sauerkraut'),
  (_l, 'Varză roșie', 'KG', 'red-cabbage'),
  (_ab, 'Hribi uscați 30 g', 'BUC', 'wild-mushrooms'),
  (_cond, 'Ienibahar boabe 15 g', 'BUC', 'allspice'),
  (_cond, 'Cuișoare 10 g', 'BUC', 'cloves'),
  (_cond, 'Cardamom măcinat 10 g', 'BUC', 'cardamom'),
  (_ab, 'Sirop de arțar 250 ml', 'BUC', 'maple-syrup'),
  ('PESTE/FRUCTE DE MARE > PROASPETE > PESTE', 'Păstrăv curcubeu', 'KG', 'trout'),
  ('PESTE/FRUCTE DE MARE > PROASPETE > PESTE', 'Crap întreg', 'KG', 'carp'),
  ('LACTATE > LAPTE', 'Chefir 1,5% 330 g', 'BUC', 'kefir'),
  ('ALIMENTE DE BAZA > ULEI > ALTELE', 'Untură de porc 250 g', 'BUC', 'lard'),
  (_ab, 'Arpacaș 500 g', 'BUC', 'barley'),
  (_ab, 'Amidon din cartofi 400 g', 'BUC', 'potato-starch'),
  (_ab, 'Mei decorticat 500 g', 'BUC', 'millet'),
  (_cons, 'Fasole în sos tomat 400 g', 'BUC', 'baked-beans'),
  (_l, 'Varză chinezească', 'KG', 'chinese-cabbage'),
  ('LACTATE > BRANZETURI', 'Mozzarella 125 g', 'BUC', 'mozzarella'),
  ('BAUTURI NEALCOOLICE > SUCURI', 'Suc de roșii 100% 1 l', 'BUC', 'tomato-juice'),
  ('PANIFICATIE > PAINE > PAINE PROASPATA ALBA FRANZELA', 'Franzelă albă 500 g', 'BUC', 'white-bread'),
  ('PANIFICATIE > ALUATURI', 'Foi de plăcintă 500 g', 'BUC', 'filo'),
  ('CARNE > CARNE PROCESATA > PORC', 'Coaste de porc afumate', 'KG', 'pork-ribs'),
  // batch d
  (_l, 'Păstârnac', 'KG', 'parsnip'),
  (_l, 'Dovleac butternut', 'KG', 'pumpkin'),
  ('FRUCTE > CITRICE', 'Portocale', 'KG', 'orange'),
  (_sos, 'Gem de caise 340 g', 'BUC', 'jam'),
  (_ab, 'Cacao pudră neîndulcită 100 g', 'BUC', 'cocoa'),
  (_cons, 'Lapte de cocos 400 ml', 'BUC', 'coconut-milk'),
  (_ab, 'Fulgi de cocos 200 g', 'BUC', 'coconut'),
  (_fra, 'Semințe de dovleac decojite 100 g', 'BUC', 'pumpkin-seeds'),
  ('ALIMENTE DE BAZA > FAINA', 'Făină integrală de grâu 1 kg', 'BUC', 'wholemeal-flour'),
  ('SNACKS', 'Ciocolată amăruie 70% cacao 100 g', 'BUC', 'dark-chocolate'),
  ('PANIFICATIE > ALTELE', 'Pișcoturi 200 g', 'BUC', 'biscuits'),
  (_ab, 'Budincă cu aromă de vanilie 40 g', 'BUC', 'pudding-powder'),
  (_ab, 'Drojdie uscată de panificație 7 g', 'BUC', 'yeast'),
  (_cons, 'Ananas felii în suc propriu 565 g', 'BUC', 'pineapple'),
];

/// Names that must not land in any class.
const _outside = <(String, String)>[
  (_ab, 'Ciorbă de burtă cu borș 400 g'),
  // Not the liquid borș the classic soups use (independent review, 2026-12-17): souring powders, beet borș and
  // ready soups that Moldovans call borș.
  (_ab, 'Borș Magic 70 g'),
  (_ab, 'Borș praf 50 g'),
  (_ab, 'Borș instant 3 plicuri 60 g'),
  (_ab, 'Borș de sfeclă roșie 1 L'),
  (_ab, 'Borș de pui 400 g'),
  (_ab, 'Borș cu legume 400 g'),
  (_ab, 'Supă cu borș 400 g'),
  ('LACTATE > LAPTE', 'Lapte praf 400 g'),
  ('LACTATE > LAPTE', 'Lapte de soia 1 L'),
  ('OUA > OUA DE GAINA', 'Ouă de prepeliță 18 buc'),
  ('LACTATE > IAURTURI', 'Iaurt cu căpșuni 125 g'),
  ('ALIMENTE DE BAZA > FAINA', 'Făină de secară integrală 1 kg'),
  (_ab, 'Amidon de porumb 200 g'),
  ('LEGUME > PROASPETE > ROSII', 'Suc de roșii 1 L'),
  ('BAUTURI ALCOOLICE > BERE', 'Bere fără alcool 0,5 l'),
  ('LACTATE > UNT', 'Margarină 250 g'),
  (_l, 'Ceapă prăjită 100 g'),
  ('CARNE > CARNE PROAPSPATA > PASARE', 'Șnițel de pui pane 400 g'),
  ('PESTE/FRUCTE DE MARE > CONGELATE > PESTE', 'Batoane de pește pane 300 g'),
  (_cond, 'Sos curry 250 g'),
  (_cond, 'Vegeta Maestro condiment pentru pui 20 g'),
  ('LACTATE > LAPTE', 'Lapte cu ciocolată 250 ml'),
  (_cons, 'Fasole albă boabe în sos tomat cu cârnați 400 g'),
  ('LACTATE > BRANZETURI', 'Mozzarella sticks pane 250 g'),
  ('PANIFICATIE > PAINE > PAINE AMBALATA', 'Pâine albă feliată integrală 500 g'),
];

void main() {
  final repo = Directory.current.path.endsWith('engine') ? '../..' : '.';
  final catalog = ShopCatalog.fromJson(
    jsonDecode(encodeShop(buildShop(File('$repo/knowledge/shop/classes.yaml').readAsStringSync()).json))
        as Map<String, dynamic>,
  );
  // Every category path in the mapping gets a made-up id, as the collector
  // resolves them from the monitor's category list.
  final pathIds = <String, int>{};
  final classCategories = <String, Set<int>>{};
  for (final c in catalog.classes) {
    for (final p in c.monitor!.categories) {
      classCategories.putIfAbsent(c.id, () => {}).add(pathIds.putIfAbsent(p, () => pathIds.length + 1));
    }
  }

  test('every class has a monitor mapping and at least one example name here', () {
    expect(catalog.classes.where((c) => c.monitor == null).map((c) => c.id), isEmpty);
    expect({for (final e in _examples) e.$4}, catalog.ids);
  });

  test('every example category is one the mapping uses', () {
    for (final (path, name, _, _) in _examples) {
      expect(pathIds, contains(path), reason: name);
    }
  });

  group('each example lands in exactly its class, with a readable size', () {
    for (final (path, name, unit, expected) in _examples) {
      test('$name → $expected', () {
        final classes = classesForProduct(name, pathIds[path], catalog, classCategories);
        expect(classes.map((c) => c.id), [expected]);
        final size = parsePackSize(name, unit: unit, loosePiece: classes.single.monitor!.loose == 'piece');
        expect(size, isNotNull, reason: 'size of $name ($unit)');
      });
    }
  });

  group('look-alikes stay out of every class', () {
    for (final (path, name) in _outside) {
      test(name, () => expect(classesForProduct(name, pathIds[path], catalog, classCategories), isEmpty));
    }
  });

  test('a matching name in a category the class does not use is left out', () {
    expect(classesForProduct('Lapte 1.5% 1L', pathIds[_cond], catalog, classCategories), isEmpty);
    expect(classesForProduct('Lapte 1.5% 1L', null, catalog, classCategories), isEmpty);
  });

  test('a bad pattern or field in a monitor block is refused', () {
    expect(
      () => MonitorMapping.fromJson({
        'categories': ['X'],
        'include': ['('],
      }, 'x'),
      throwsFormatException,
    );
    expect(
      () => MonitorMapping.fromJson({
        'categories': <String>[],
        'include': ['a'],
      }, 'x'),
      throwsFormatException,
    );
    expect(
      () => MonitorMapping.fromJson({
        'categories': ['X'],
        'include': ['a'],
        'loose': 'tonne',
      }, 'x'),
      throwsFormatException,
    );
    expect(
      () => MonitorMapping.fromJson({
        'categories': ['X'],
        'include': ['a'],
        'price': 3,
      }, 'x'),
      throwsFormatException,
    );
    expect(MonitorMapping.fromJson(<String, Object?>{}, 'x'), isNull);
  });

  test('liquids convert to grams with the class density', () {
    expect(catalog['sunflower-oil']!.gramsPerMl, 0.92);
    expect(catalog['milk']!.gramsPerMl, 1.03);
    expect(catalog['tomato-paste']!.gramsPerMl, 1);
  });
}

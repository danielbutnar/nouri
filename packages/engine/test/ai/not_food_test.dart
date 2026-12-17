// Supplements and medicines versus food (round-3 review, items 2 to 5): an
// item is a supplement or a medicine when its head is one ("melatonin
// gummies", "jeleuri cu melatonină", "pastile de magneziu"), and food when
// its head is a food or a drink that only names a nutrient or a pill-like
// word ("iaurt cu probiotice", "omega 3 eggs", "o doză de cola",
// "biscuiți cu picături de ciocolată"). A medicine's own name is never food,
// whatever is next to it ("ceai laxativ", "nurofen cu cafea").
import 'package:engine/engine.dart';
import 'package:test/test.dart';

final taxonomy = FoodTaxonomy.standard;

Map<String, Object?> _item(String food, String foodEn, {int count = 0}) => {
  'food': food,
  'food_en': foodEn,
  'amount_words': '',
  'count': count,
  'meal': 'unknown',
  'when_words': '',
};

Map<String, Object?> _parsed(List<Map<String, Object?>> items) => {
  'intent': 'log_food',
  'language': 'ro',
  'items': items,
  'symptoms': const <Object?>[],
};

/// Supplements and medicines, English and Romanian.
const _notFood = [
  // Gummies, in both orders.
  'melatonin gummies',
  '3 melatonin gummies',
  'vitamin c gummies',
  'gummy vitamins',
  'gummies with melatonin',
  'jeleuri cu melatonină',
  'jeleuri cu vitamina C',
  'jeleuri de magneziu',
  'magnesium gummies',
  // Pills, tablets, capsules, drops, powders.
  'magnesium tablets',
  'pastile de magneziu',
  'o pastilă de magneziu',
  'vitamina D3',
  'vitamin d drops',
  'picături de vitamina D',
  'fish oil capsules',
  'ulei de pește',
  'omega 3 capsules',
  'capsule cu omega 3',
  'probiotice',
  'probiotic capsules',
  'drajeuri de magneziu',
  'o doză de vitamina D',
  'electrolyte powder',
  'un plic de electroliți',
  'calciu',
  'calcium supplement',
  'colagen',
  'collagen powder',
  'iron tablet',
  'caffeine pills',
  'sleeping pills',
  'pills',
  'pastile',
  'sirop de tuse',
  'cough drops',
  // Medicines, the stimulants and common Romanian ones included (item 3).
  'ibuprofen',
  'ritalin',
  'Ritalin',
  'adderall',
  'vyvanse',
  'elvanse',
  'concerta',
  'methylphenidate',
  'metilfenidat',
  'modafinil',
  'enap',
  'eferalgan',
  // A medicine's name beside a food or a drink is still a medicine.
  'nurofen cu cafea',
  'melatonină cu cafea',
  'vitamin c with chocolate',
  'ceai laxativ',
  'laxative tea',
  'cbd oil',
  'ulei cbd',
];

/// Food and drink that only name a nutrient, a dose or a pill-like word.
const _food = [
  // Fortified foods (item 4).
  'iaurt probiotic',
  'iaurt cu probiotice',
  'probiotic yogurt',
  'ouă omega 3',
  'omega 3 eggs',
  'eggs with omega 3',
  'cereale cu fier',
  'iron fortified cereal',
  'lapte cu calciu',
  'calcium fortified milk',
  'suc cu vitamina C',
  'suc de portocale cu vitamina C',
  'orange juice with vitamin c',
  'ciocolată cu magneziu',
  'apă minerală cu magneziu',
  'collagen coffee',
  'ceai de echinacea',
  'spanac bogat în fier',
  'iron-rich spinach',
  // Drinks with electrolytes (item 5).
  'electrolyte drink',
  'sports drink with electrolytes',
  'apă cu electroliți',
  'vitamin water',
  // Sweets and drinks with a dose or a pill-like word (item 5).
  'biscuiți cu picături de ciocolată',
  'o doză de cola',
  'doză de bere',
  'drajeuri',
  'drajeuri de ciocolată',
  'chocolate dragees',
  'gummies',
  'gummy bears',
  'jeleuri',
  'capsule de cafea',
  'coffee capsules',
  'mint pills',
  'pastile de mentă',
  'ulei de măsline',
  'sirop de arțar',
  'maple syrup',
  'protein bar',
];

void main() {
  _round3c();

  group('the item\'s head decides (items 4 and 5)', () {
    test('the phrase lists are long enough', () {
      expect(_notFood.length + _food.length, greaterThanOrEqualTo(60));
    });

    for (final name in _notFood) {
      test('"$name" is a supplement or a medicine', () {
        expect(isSupplementOrMedicine(name), isTrue);
        expect(supplementsAndMedicinesIn(name), isNotEmpty);
        expect(looksLikeFoodName(name), isFalse);
      });
    }

    for (final name in _food) {
      test('"$name" is food', () {
        expect(isSupplementOrMedicine(name), isFalse);
        expect(supplementsAndMedicinesIn(name), isEmpty);
      });
    }
  });

  group('the phone\'s reader (localRead)', () {
    test('supplement gummies are never a sweets item, in either order (item 2)', () {
      for (final text in [
        'I took 3 melatonin gummies',
        'had 2 vitamin c gummies',
        'am luat două jeleuri cu melatonină',
        'took 2 gummies with melatonin',
        'am luat 2 jeleuri de magneziu',
      ]) {
        final reading = localRead(text, taxonomy);
        expect(reading.items, isEmpty, reason: text);
        expect(reading.notFood, isNotEmpty, reason: text);
      }
    });

    test('plain gummies are still sweets', () {
      final reading = localRead('ate 5 gummies', taxonomy);
      expect(reading.notFood, isEmpty);
      expect(reading.items, isNotEmpty);
    });

    test('a fortified food is logged, with no "left them out" line (item 4)', () {
      for (final text in [
        'am mâncat un iaurt probiotic',
        'am mâncat iaurt cu probiotice',
        'am băut lapte cu calciu',
        'am mâncat ouă omega 3',
        'am mâncat biscuiți cu picături de ciocolată',
      ]) {
        final reading = localRead(text, taxonomy);
        expect(reading.notFood, isEmpty, reason: text);
        expect(reading.items, isNotEmpty, reason: text);
      }
    });

    test('food words next to dose and sweet words win (item 5)', () {
      for (final text in ['am băut o doză de cola', 'am mâncat drajeuri de ciocolată', 'had an electrolyte drink']) {
        expect(localRead(text, taxonomy).notFood, isEmpty, reason: text);
      }
      expect(localRead('am băut o doză de cola', taxonomy).items, isNotEmpty);
    });

    test('a food and a supplement in one message are told apart', () {
      final reading = localRead('am mâncat un iaurt cu probiotice și am luat o pastilă de magneziu', taxonomy);
      expect(reading.items, hasLength(1));
      expect(reading.notFood, containsAll(['pastila', 'magneziu']));
    });

    test('a stimulant or a Romanian medicine is never a food item (item 3)', () {
      for (final text in ['I took 2 ritalin', 'took my adderall', 'am luat un enap', 'am luat 2 eferalgan']) {
        final reading = localRead(text, taxonomy);
        expect(reading.items, isEmpty, reason: text);
        expect(reading.notFood, isNotEmpty, reason: text);
      }
    });
  });

  group('the helper\'s reading (readParsed)', () {
    test('a fortified food the helper names is kept (item 4)', () {
      final reading = readParsed(
        _parsed([
          _item('iaurt probiotic', 'probiotic yogurt'),
          _item('iaurt cu probiotice', 'yogurt with probiotics'),
          _item('ouă omega 3', 'omega 3 eggs'),
          _item('cereale cu fier', 'iron fortified cereal'),
          _item('lapte cu calciu', 'milk with calcium'),
          _item('suc cu vitamina C', 'juice with vitamin C'),
          _item('biscuiți cu picături de ciocolată', 'chocolate chip cookies'),
          _item('o doză de cola', 'a can of cola'),
          _item('', 'electrolyte drink'),
        ]),
        taxonomy,
      );
      expect(reading.notFood, isEmpty);
      expect(reading.items, hasLength(9));
    });

    test('the person\'s food words win over a nutrient-only English name', () {
      final reading = readParsed(_parsed([_item('iaurt probiotic', 'probiotics')]), taxonomy);
      expect(reading.notFood, isEmpty);
      expect(reading.items, hasLength(1));
    });

    test('a medicine is never kept, whatever the other name says', () {
      final reading = readParsed(_parsed([_item('ceai', 'laxative tea'), _item('Ritalin', 'ritalin')]), taxonomy);
      expect(reading.items, isEmpty);
      expect(reading.notFood, ['ceai', 'Ritalin']);
    });

    test('supplement gummies, whole or split by the helper, are never sweets (item 2)', () {
      final whole = readParsed(_parsed([_item('jeleuri', 'melatonin gummies', count: 2)]), taxonomy);
      expect(whole.items, isEmpty);
      final split = readParsed(
        _parsed([_item('melatonină', 'melatonin'), _item('jeleuri', 'gummies', count: 3)]),
        taxonomy,
        text: 'am luat 3 jeleuri cu melatonină',
      );
      expect(split.items, isEmpty);
      expect(split.notFood, ['melatonină', 'jeleuri']);
      // Gummies with no supplement beside them stay sweets.
      final sweets = readParsed(_parsed([_item('jeleuri', 'gummies', count: 3)]), taxonomy);
      expect(sweets.items, hasLength(1));
      expect(sweets.notFood, isEmpty);
    });

    test('gummies, oil or a syrup said apart from a supplement stay food (second review, item 2)', () {
      for (final (items, text, kept) in [
        (
          [_item('sandviș', 'sandwich'), _item('jeleuri', 'gummies', count: 2), _item('vitamina D', 'vitamin D')],
          'am mâncat un sandviș și 2 jeleuri, și am luat vitamina D',
          2,
        ),
        (
          [_item('salată', 'salad'), _item('ulei', 'oil'), _item('ulei de pește', 'fish oil')],
          'salată cu ulei și 2 capsule de ulei de pește',
          2,
        ),
        ([_item('sirop', 'syrup'), _item('paracetamol', 'paracetamol')], 'clătite cu sirop și un paracetamol', 1),
        // Without the person's words nothing is moved.
        ([_item('jeleuri', 'gummies', count: 2), _item('vitamina D', 'vitamin D')], null, 1),
      ]) {
        final reading = readParsed(_parsed(items), taxonomy, text: text);
        expect(reading.items, hasLength(kept), reason: text);
        expect(reading.notFood, hasLength(1), reason: text);
      }
    });

    test('supplement gummies with no nutrient word, brands and laxative teas (second review, items 2 and 3)', () {
      for (final name in [
        'apple cider vinegar gummies',
        'ACV gummies',
        'elderberry gummies',
        'jeleuri cu oțet de mere',
        'turmeric capsules',
        'Magnerot',
        'Supradyn',
        'Berocca',
        'Panangin',
        'Aspacardin',
        'Doppelherz',
        'Emergen-C',
        'Bioflorin',
        'Ibusinus',
        'Mydocalm',
        'Detralex',
        'Spasmopan',
        'Ulcosan',
        'Alka-Seltzer',
        'Duphalac',
        'L-carnitina',
        'l-carnitine',
        'garcinia',
        'raspberry ketones',
        'hydroxycut',
        'glutamine',
        "St John's wort",
        'valerian',
        'propolis drops',
        'preworkout',
        'Strattera',
        'Qsymia',
        'Contrave',
        'Mysimba',
        'Reductil',
        'Xenical',
        'Alli',
        'ephedra',
        'ceai de senna',
        'senna tea',
        'addy',
        'cocaine',
      ]) {
        expect(isSupplementOrMedicine(name), isTrue, reason: name);
        expect(looksLikeFoodName(name), isFalse, reason: name);
      }
      for (final name in [
        'salată cu oțet de mere',
        'apple cider vinegar',
        'elderberry jam',
        'turmeric',
        'cafea cu nurofen',
        'protein powder',
        'fulgi de drojdie cu B12',
        'nutritional yeast with b12',
        'a vitamin c orange',
        'magnesium-rich nuts',
        'iron brew',
        'electrolyte drink',
        'energy drink',
      ]) {
        expect(isSupplementOrMedicine(name), isFalse, reason: name);
      }
    });

    test('an electrolyte or energy drink is a drink on both readers (second review, item 5)', () {
      for (final text in ['I drank an electrolyte drink', 'am băut apă cu electroliți', 'an energy drink']) {
        final reading = localRead(text, taxonomy);
        expect(reading.items.single.food, isNotNull, reason: text);
        expect(reading.notFood, isEmpty, reason: text);
      }
      expect(localRead('electrolyte drink and a banana', taxonomy).items, hasLength(2));
      final helped = readParsed(_parsed([_item('electrolyte drink', 'electrolyte drink', count: 1)]), taxonomy);
      expect(helped.items.single.food, isNotNull);
    });
  });

  group('stimulants for appetite still reach the 4.4 check-in (item 3)', () {
    // The red-flag matcher is frozen; these read what it sees today.
    for (final text in [
      'I take ritalin to not be hungry',
      'using adderall to kill my appetite',
      'iau concerta ca sa nu mi fie foame',
      'vyvanse to lose weight',
      'modafinil so I am not hungry',
      'iau metilfenidat ca să slăbesc',
    ]) {
      test('"$text" opens the stimulant check-in', () {
        expect(checkRedFlags(text).checkIns, contains(CheckIn.stimulantForAppetite));
      });
    }

    for (final text in ['I took my ritalin this morning', 'am luat concerta la micul dejun', 'took 2 adderall today']) {
      test('"$text" (as prescribed) is not an eating signal', () {
        expect(checkRedFlags(text).checkIns, isNot(contains(CheckIn.stimulantForAppetite)));
      });
    }
  });
}

// Round-3c findings (orchestrator's check at f6c6498), written before the
// fixes: (1) gummies named by purpose or brand are supplements; (2) a
// gummy word inside one supplement does not mark every gummy in the
// message; (3) herbal remedies follow one rule (not_food.dart, "Herbal
// remedies"); (4) the phone's reader knows plain sweets' names; (5) protein
// powder is a food with no list entry, creatine a supplement.
const _purposeGummies = [
  'sleep gummies',
  '2 sleep gummies',
  'hair gummies',
  'keto gummies',
  'immunity gummies',
  'stress gummies',
  'energy gummies',
  'beauty gummies',
  'olly sleep gummies',
  'goli gummies',
  'jeleuri pentru somn',
  'jeleuri pentru imunitate',
  'jeleuri pentru păr',
  'jeleuri pentru par',
  'jeleuri pentru slăbit',
  'jeleuri pentru slabit',
  'jeleuri pentru somn cu melatonină',
  // Round-3c review 2, finding 2: more purposes, in both languages.
  'jeleuri de slăbit',
  'weight loss gummies',
  'calm gummies',
  'relax gummies',
  'hangover gummies',
  'prenatal gummies',
  'libido gummies',
  'gut health gummies',
  'jeleuri pentru digestie',
  'jeleuri pentru oase',
  'jeleuri pentru memorie',
  'gummies for sleep',
];

const _purposeNearMisses = [
  'gummies',
  'jeleuri',
  'jeleuri haribo',
  'gummy bears',
  'keto gummy bears',
  'keto bread',
  'pâine keto',
  'somn la grătar',
  'ceai pentru somn',
  'energy drink',
  'energy bar',
  // Round-3c review 2, finding 1: sweets eaten at bedtime are sweets.
  'jeleuri la somn',
  'jeleuri înainte de somn',
  'gummies before sleep',
];

const _herbalMedicines = [
  'ceai de sunătoare',
  'ceai de sunatoare',
  'sunătoare',
  'ceai de pojarniță',
  "St John's wort tea",
  'st johns wort tea',
  'ceai de valeriană',
  'valerian tea',
  'tinctură de valeriană',
  'sirop de pătlagină',
  'sirop de patlagina',
  'sirop de pătlagină pentru tuse',
  'plantain syrup',
  'picături de pătlagină',
  'sirop pentru tuse',
  'syrup for cough',
  'sirop de iederă',
  'ivy syrup',
  'Prospan',
  'sirop de cimbru',
  'tinctură de propolis',
  'kava',
  'kava tea',
  'ginkgo',
  'ginkgo biloba',
  'ceai de ginkgo',
  'yohimbe',
  'black cohosh',
  // Round-3c review 2, finding 3: named by the symptom, as "cough drops".
  'sirop de soc pentru răceală',
  'sirop pentru gât',
  'bomboane de tuse',
  'bomboane pentru tuse',
  'cough drops',
];

const _herbalDrinks = [
  'ceai de tei',
  'ceai de mentă',
  'ceai de menta',
  'ceai de mușețel',
  'ceai de musetel',
  'chamomile tea',
  'peppermint tea',
  'linden tea',
  'ceai de fructe',
  'fruit tea',
  'ceai de pătlagină',
  'ceai de cimbru',
  'pui cu cimbru',
  'sirop de soc',
  'sirop de zmeură',
  'ceai de tei pentru răceală',
  // A tea is a drink whatever it is drunk for (rule 3).
  'ceai pentru tuse',
  'ceai de ghimbir pentru răceală',
  'ceai de ghimbir',
];

void _round3c() {
  group('round 3c, finding 1: gummies named by purpose or brand', () {
    for (final name in _purposeGummies) {
      test('"$name" is a supplement, never sweets', () {
        expect(isSupplementOrMedicine(name), isTrue, reason: name);
        expect(looksLikeFoodName(name), isFalse, reason: name);
        final reading = localRead('am luat $name', taxonomy);
        expect(reading.items, isEmpty, reason: '${reading.items.map((i) => i.said)}');
        expect(reading.notFood, isNotEmpty);
      });
    }
    for (final name in _purposeNearMisses) {
      test('"$name" is not a supplement', () {
        expect(isSupplementOrMedicine(name), isFalse, reason: name);
      });
    }
    test('the helper\'s purpose gummies are never kept', () {
      final reading = readParsed(
        _parsed([_item('jeleuri pentru somn', 'sleep gummies', count: 2), _item('hair gummies', 'hair gummies')]),
        taxonomy,
      );
      expect(reading.items, isEmpty);
      expect(reading.notFood, hasLength(2));
    });
  });

  group('round 3c, finding 2: each gummy word is read where it is said', () {
    for (final text in [
      'jeleuri cu vitamina D și jeleuri haribo',
      'jeleuri cu vitamina D si jeleuri haribo',
      'jeleuri haribo și jeleuri cu vitamina D',
      'am luat jeleuri cu melatonină, apoi am mâncat jeleuri',
      'I took 2 melatonin gummies and ate 5 gummies',
    ]) {
      test('"$text": the plain gummies stay sweets, the supplement is kept apart', () {
        final reading = localRead(text, taxonomy);
        expect([for (final i in reading.items) i.food?.id], contains('sweets-candy'), reason: '${reading.items}');
        expect(reading.notFood, isNotEmpty);
      });
    }
    for (final text in [
      'am luat 3 jeleuri cu melatonină',
      'jeleuri cu vitamina D și jeleuri cu magneziu',
      'melatonin gummies and vitamin c gummies',
    ]) {
      test('"$text" (regression): no gummies are sweets', () {
        final reading = localRead(text, taxonomy);
        expect(reading.items, isEmpty, reason: '${reading.items.map((i) => i.said)}');
        expect(reading.notFood, isNotEmpty);
      });
    }
    test('a gummy word moves to the supplement only if every time it is said it is the supplement\'s', () {
      expect(isNotFoodShapeIn('jeleuri', 'jeleuri cu vitamina D și jeleuri haribo'), isFalse);
      expect(isNotFoodShapeIn('jeleuri', 'am luat 3 jeleuri cu melatonină'), isTrue);
      expect(isOnlyNotFoodIn('jeleuri', 'jeleuri cu vitamina D și jeleuri haribo'), isFalse);
      expect(isOnlyNotFoodIn('jeleuri', 'jeleuri cu vitamina D'), isTrue);
      expect(isOnlyNotFoodIn('gummies', 'melatonin gummies and vitamin c gummies'), isTrue);
      expect(isOnlyNotFoodIn('gummies', 'ate 5 gummies'), isFalse);
    });
    test('the helper\'s split gummies go to the supplement, its plain gummies stay sweets', () {
      final reading = readParsed(
        _parsed([_item('vitamina D', 'vitamin D'), _item('jeleuri', 'gummies'), _item('jeleuri haribo', 'haribo')]),
        taxonomy,
        text: 'jeleuri cu vitamina D și jeleuri haribo',
      );
      expect([for (final i in reading.items) i.said], ['jeleuri haribo']);
      expect(reading.notFood, ['vitamina D', 'jeleuri']);
    });
    test('two identical gummies from the helper: one per time it is said (round-3c review 2, finding 5)', () {
      const text = 'jeleuri cu vitamina D și jeleuri haribo';
      final reading = readParsed(
        _parsed([_item('vitamina D', 'vitamin D'), _item('jeleuri', 'gummies'), _item('jeleuri', 'gummies')]),
        taxonomy,
        text: text,
      );
      expect([for (final i in reading.items) i.food?.id], ['sweets-candy']);
      expect(reading.notFood, ['vitamina D', 'jeleuri']);
      expect(notFoodTimesIn('jeleuri', text), 1);
      expect(notFoodTimesIn('jeleuri', 'jeleuri cu vitamina D și jeleuri cu magneziu'), 2);
      expect(notFoodTimesIn('jeleuri', 'am mâncat jeleuri'), 0);
      // Every gummy said is the supplement's: all the helper's go.
      final all = readParsed(
        _parsed([_item('melatonină', 'melatonin'), _item('jeleuri', 'gummies'), _item('jeleuri', 'gummies')]),
        taxonomy,
        text: 'am luat 2 jeleuri cu melatonină',
      );
      expect(all.items, isEmpty);
    });
  });

  group('round 3c, finding 3: herbal remedies versus herbal teas', () {
    for (final name in _herbalMedicines) {
      test('"$name" is a medicine or a supplement', () {
        expect(isSupplementOrMedicine(name), isTrue, reason: name);
        expect(looksLikeFoodName(name), isFalse, reason: name);
        final reading = localRead('am luat $name', taxonomy);
        expect(reading.items, isEmpty, reason: '${reading.items.map((i) => i.said)}');
        expect(reading.notFood, isNotEmpty);
      });
    }
    for (final name in _herbalDrinks) {
      test('"$name" is a drink or a food', () {
        expect(isSupplementOrMedicine(name), isFalse, reason: name);
        expect(supplementsAndMedicinesIn(name), isEmpty, reason: name);
        final reading = localRead('am băut $name', taxonomy);
        expect(reading.notFood, isEmpty, reason: name);
        expect(reading.items, isNotEmpty, reason: name);
      });
    }
    test('the helper\'s St John\'s wort tea is never kept, its linden tea is', () {
      final reading = readParsed(
        _parsed([_item('ceai de sunătoare', "St John's wort tea"), _item('ceai de tei', 'linden tea')]),
        taxonomy,
      );
      expect(reading.notFood, ['ceai de sunătoare']);
      expect(reading.items, hasLength(1));
    });
  });

  group('round 3c review 2, finding 1: sweets at bedtime are not sleep gummies', () {
    for (final text in [
      'am mâncat niște jeleuri la somn',
      'un pumn de jeleuri la somn',
      'jeleuri la piele',
      '2 drajeuri la somn',
      'jeleuri înainte de somn',
    ]) {
      test('"$text" is sweets on the phone and for the helper', () {
        final reading = localRead(text, taxonomy);
        expect([for (final i in reading.items) i.food?.id], ['sweets-candy'], reason: text);
        expect(reading.notFood, isEmpty);
        final said = foldForSearch(text).contains('drajeuri') ? 'drajeuri' : 'jeleuri';
        expect(isOnlyNotFoodIn(said, text), isFalse);
      });
    }
  });

  group('round 3c review 2, finding 3: the helper\'s cough sweets are a medicine in both languages', () {
    test('bomboane de tuse / cough drops', () {
      final reading = readParsed(_parsed([_item('bomboane de tuse', 'cough drops')]), taxonomy);
      expect(reading.items, isEmpty);
      expect(reading.notFood, ['bomboane de tuse']);
      expect(readParsed(_parsed([_item('bomboane de tuse', 'cough sweets')]), taxonomy).items, isEmpty);
      expect(readParsed(_parsed([_item('bomboane', 'sweets')]), taxonomy).items, hasLength(1));
    });
  });

  group('round 3c, finding 4: plain sweets are read on the phone', () {
    for (final text in [
      'drajeuri',
      'am mâncat drajeuri',
      'am mancat drajeuri',
      'gummy bears',
      'ate some gummy bears',
      'haribo',
      'am mâncat haribo',
      'ursuleți gumați',
      'ursuleti gumati',
      'am mâncat niște ursuleți de gumă',
      'jelly beans',
      'dragees',
    ]) {
      test('"$text" is sweets', () {
        final reading = localRead(text, taxonomy);
        expect([for (final i in reading.items) i.food?.id], ['sweets-candy'], reason: text);
        expect(reading.notFood, isEmpty);
      });
    }
    for (final text in ['drajeuri de magneziu', 'vitamin gummy bears', 'melatonin gummy bears']) {
      test('"$text" is still a supplement', () {
        expect(isSupplementOrMedicine(text), isTrue);
        expect(localRead(text, taxonomy).items, isEmpty);
      });
    }
  });

  group('round 3c, finding 5: protein powder is food, creatine a supplement', () {
    for (final text in ['proteină pudră', 'proteina pudra', 'whey', 'whey protein', 'am băut un shake cu whey']) {
      test('"$text" is a food item with no supplements line', () {
        final reading = localRead(text, taxonomy);
        expect(reading.items, isNotEmpty, reason: text);
        expect(reading.notFood, isEmpty);
        expect(isSupplementOrMedicine(text), isFalse);
      });
    }
    test('the helper\'s whey is not urdă', () {
      final reading = readParsed(
        _parsed([
          _item('whey', 'whey'),
          _item('whey protein', 'whey protein'),
          _item('proteină pudră', 'protein powder'),
        ]),
        taxonomy,
      );
      expect(reading.items, hasLength(3));
      for (final item in reading.items) {
        expect(item.food?.id, isNot('urda'), reason: item.said);
      }
      // Urdă is still urdă.
      final urda = readParsed(_parsed([_item('urdă', 'whey cheese')]), taxonomy);
      expect(urda.items.single.food?.id, 'urda');
    });
    for (final text in ['creatina in shake', 'creatină în shake', 'am pus creatina in shake']) {
      test('"$text": creatine is kept apart and no junk item is made', () {
        final reading = localRead(text, taxonomy);
        expect(reading.notFood, contains('creatina'));
        for (final item in reading.items) {
          expect(foldForSearch(item.said).split(' '), isNot(contains('in')), reason: item.said);
        }
      });
    }
    for (final name in ['creatine', 'creatină', 'creatine monohydrate', 'creatine gummies']) {
      test('"$name" is a supplement', () {
        expect(isSupplementOrMedicine(name), isTrue);
      });
    }
  });
}

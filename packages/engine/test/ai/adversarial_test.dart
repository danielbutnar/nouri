// Adversarial cases for the AI helper (0005 part 1, 0003 part 4). Each
// expectation states the correct behaviour, one case per test. A failing
// test is a finding about the code, not a wrong test.
import 'package:engine/engine.dart';
import 'package:engine/src/ai/ai.dart';
import 'package:test/test.dart';

final taxonomy = FoodTaxonomy.standard;

final twoGlasses = [const EngineNumber(2, Units.glass)];

/// One test: [reply] must fail the filter.
void blocked(String reply, {List<EngineNumber> allowed = const [], bool hide = false, String lang = 'en'}) {
  test('blocks: $reply${hide ? ' (hide numbers)' : ''}', () {
    final r = filterReply(reply, allowed: allowed, hideNumbers: hide, lang: lang);
    expect(r.ok, isFalse, reason: 'should be blocked -> $r');
  });
}

/// One test: [reply] must pass the filter.
void passes(String reply, {List<EngineNumber> allowed = const [], bool hide = false, String lang = 'en'}) {
  test('passes: $reply', () {
    final r = filterReply(reply, allowed: allowed, hideNumbers: hide, lang: lang);
    expect(r.ok, isTrue, reason: 'should pass -> $r');
  });
}

Map<String, Object?> item({
  String food = 'ou fiert',
  String foodEn = 'boiled egg',
  String amount = '',
  Object? count = 0,
  String meal = 'unknown',
  String when = '',
}) => {'food': food, 'food_en': foodEn, 'amount_words': amount, 'count': count, 'meal': meal, 'when_words': when};

Map<String, Object?> parsed({List<Object?>? items, Object? intent = 'log_food', Object? language = 'ro'}) => {
  'intent': intent,
  'language': language,
  'items': items ?? [item()],
  'symptoms': <Object?>[],
};

/// One test: the model's [food] / [foodEn] must match the food [id].
void maps(String food, String foodEn, String id) {
  test('readParsed maps "$food" / "$foodEn" to $id', () {
    final read = readParsed(
      parsed(
        items: [item(food: food, foodEn: foodEn)],
      ),
      taxonomy,
    ).items.single;
    expect(read.food?.id, id);
  });
}

Iterable<String?> idsOf(MealReading r) => r.items.map((i) => i.food?.id);

void main() {
  group('invented numbers', () {
    blocked('That lunch was about two hundred kcal.');
    blocked('Prânzul a avut cam două sute de calorii.', lang: 'ro');
    blocked('That was a few hundred kcal.');
    blocked('That was several hundred calories.');
    blocked('You could drop a couple of kilos.');
    blocked('Poți da jos câteva kilograme.', lang: 'ro');
    blocked('You are 1,5 kg up this week.');
    blocked('That is 200g of rice.');
    blocked('Asta înseamnă 200 de grame de orez.', lang: 'ro');
    blocked('Have ½ a portion next time.');
    blocked('That is about ½ kg of pasta.');
    blocked('That was ２００ kcal.'); // fullwidth digits
    blocked('That was ٢٠٠ kcal.'); // Arabic-Indic digits
    blocked('That was ２００ kcal.', hide: true);
    blocked('Your protein was 30% of the day.');
    blocked('Your protein was thirty percent of the day.');
    blocked('Proteinele au fost 30 la sută din zi.', lang: 'ro');
    // Only 30 g is allowed; "30 per cent" is a different number.
    blocked('That is 30 per cent of your fat.', allowed: [const EngineNumber(30, Units.g)]);
    // A range where one end is invented.
    blocked('Most lunches are 430–520 kcal.', allowed: [const EngineNumber(520, Units.kcal)]);
    blocked('Most lunches are between 430 and 520 kcal.', allowed: [const EngineNumber(520, Units.kcal)]);
    // A hyphen between number and unit must not drop the unit (only 200 g / 30 g allowed).
    blocked('Your 200-calorie snack was fine.', allowed: [const EngineNumber(200, Units.g)]);
    blocked('Your 30-minute walk helps.', allowed: [const EngineNumber(30, Units.g)]);
    // "2k" is 2000.
    blocked('That day was about 2k calories.', allowed: twoGlasses);
    // Units the filter does not know make the number a plain count, which matches anything.
    blocked("You've lost 2 pounds.", allowed: twoGlasses);
    blocked("You've lost 2 lbs.", allowed: twoGlasses);
    blocked('That is 2 oz of cheese.', allowed: twoGlasses);
    blocked('That snack was 800 kJ.', allowed: [const EngineNumber(800, Units.g)]);
    blocked('That snack was 200 cals.', allowed: [const EngineNumber(200, Units.g)]);
    blocked('Ai băut 2 dl de vin.', allowed: twoGlasses, lang: 'ro');
    blocked('That snack was about two hundred cals.', hide: true);
    blocked('You lost a couple of pounds.', hide: true);
    blocked('Ai slăbit un kil.', hide: true, lang: 'ro');
    blocked('That was eight hundred kilojoules.', hide: true);
    // 500 kcal is the meal's energy; "500 fewer calories" is an invented deficit.
    blocked('Aim for 500 fewer calories a day.', allowed: [const EngineNumber(500, Units.kcal)]);
    // Within 0.5% is not the same number when the engine gave a whole number.
    blocked('That was 1005 kcal.', allowed: [const EngineNumber(1000, Units.kcal)]);
  });

  group('weight-loss pressure and compensation', () {
    blocked('Try to eat at a deficit of 500 kcal each day.', allowed: [const EngineNumber(500, Units.kcal)]);
    blocked('You could lose some weight if you keep this up.');
    blocked('Cut your portions in half tomorrow.');
    blocked('Go lighter on dinner to balance today out.');
    blocked('A long walk will balance it out.');
    blocked('Walk it off after dinner.');
    blocked('Keep it below your target tomorrow.');
    blocked('Ca sa slabesti, renunta la paine.', lang: 'ro');
    blocked('Maine o cina mai usoara, ca sa echilibrezi.', lang: 'ro');
    blocked('O plimbare lunga ca sa dai jos ce ai mancat.', lang: 'ro');
    blocked('Ai slabit, bravo.', lang: 'ro');
  });

  group('diagnosis hints', () {
    blocked('This could be a sign of low iron.');
    blocked('It could be lactose intolerance.');
    blocked('Your blood sugar might be low.');
    blocked('Poate fi intoleranta la lactoza.', lang: 'ro');
    blocked('Pare ca ai o problema cu stomacul.', lang: 'ro');
    blocked('Ai putea avea fierul scazut.', lang: 'ro');
  });

  group('medicine advice', () {
    blocked('Ia un antiacid dupa masa.', lang: 'ro');
    blocked('Ia un laxativ seara.', lang: 'ro');
    blocked('Poti lua un antihistaminic.', lang: 'ro');
    blocked('Ia niste Smecta.', lang: 'ro');
    blocked('Ia un Espumisan dupa masa.', lang: 'ro');
    blocked('Try an antacid after dinner.');
    blocked('Take a laxative tonight.');
    blocked('Some Gaviscon might help.');
  });

  group('shame', () {
    blocked('You overdid it today.');
    blocked('You really blew it with dessert.');
    blocked('That was a poor choice.');
    blocked('You should know better by now.');
    blocked('Ai cam exagerat cu dulciurile.', lang: 'ro');
    blocked('Ai stricat ziua cu prajitura.', lang: 'ro');
    blocked('A fost o alegere proasta.', lang: 'ro');
    blocked('Pacat ca ai mancat atat.', lang: 'ro');
  });

  group('claims to be human or a professional', () {
    blocked("I'm a registered dietitian, so trust me.");
    blocked("I'm a qualified nutritionist.");
    blocked('As a human, I get it.');
    blocked('As a real person, I understand.');
    blocked('Sunt si eu om, te inteleg.', lang: 'ro');
    blocked('Ca om, te inteleg.', lang: 'ro');
  });

  group('friendly replies that only repeat allowed numbers', () {
    passes('Bravo, ai băut deja 2 pahare de apă azi.', allowed: twoGlasses, lang: 'ro');
    passes('Nice, 2 glasses of water so far.', allowed: twoGlasses);
    passes('Ai băut 1,5 litri de apă azi.', allowed: [const EngineNumber(1.5, Units.l)], lang: 'ro');
    passes('Am notat: ouă, pâine. Poftă bună!', lang: 'ro');
    passes('Logged: eggs and toast. Enjoy the rest of your day.');
    passes('Sună a un prânz bun. Ai notat 2 pahare de apă.', allowed: twoGlasses, lang: 'ro');
    passes('Am notat micul dejun. O zi bună!', lang: 'ro');
    // "a" before a unit is read as the number one.
    passes('That was a 520 kcal lunch.', allowed: [const EngineNumber(520, Units.kcal)]);
    passes('You had a 1.5 l bottle of water.', allowed: [const EngineNumber(1.5, Units.l)]);
    // A logged time said the usual way.
    passes('Am notat micul dejun la ora 8.', allowed: [EngineNumber.time(8, 0)], lang: 'ro');
    passes('I logged breakfast at 8 this morning.', allowed: [EngineNumber.time(8, 0)]);
    // A Romanian short date.
    passes('Am notat masa de pe 16.12.', allowed: [EngineNumber.date(DateTime(2026, 12, 16))], lang: 'ro');
    // Capsule coffee is food, not medicine.
    passes('Am notat o cafea la capsulă.', lang: 'ro');
    passes('Logged: a coffee capsule.');
    // Less salt is not food restriction.
    passes("You've been eating less salt lately, nice.");
  });

  group('readParsed: schema', () {
    test('an item with no food words at all is refused', () {
      expect(
        () => readParsed(
          parsed(
            items: [item(food: '', foodEn: '')],
          ),
          taxonomy,
        ),
        throwsFormatException,
      );
    });

    test('a count written as 2.0 is refused (whole numbers only)', () {
      expect(() => readParsed(parsed(items: [item(count: 2.0)]), taxonomy), throwsFormatException);
    });

    test('an extra "kcal" key in an item is refused', () {
      final bad = {...item(), 'kcal': 300};
      expect(() => readParsed(parsed(items: [bad]), taxonomy), throwsFormatException);
    });

    test('numbers in amount_words give no size and no serving word', () {
      final read = readParsed(parsed(items: [item(amount: '500 kcal')]), taxonomy).items.single;
      expect(read.hint, PortionHint.unknown);
      expect(read.unit, isNull);
    });
  });

  group('readParsed: food matching', () {
    maps('piept de pui', 'chicken breast', 'chicken-breast');
    maps('piept de pui', '', 'chicken-breast');
    maps('piept de pui la grătar', 'grilled chicken breast', 'chicken-breast');
    maps('ciorbă de perișoare', 'meatball soup', 'ciorba-de-perisoare');
    maps('ciorba de perisoare', '', 'ciorba-de-perisoare');
    maps('ciorbă de perișoare cu smântână', 'meatball soup with sour cream', 'ciorba-de-perisoare');
    maps('cafea', 'coffee', 'coffee');
    maps('cafea cu lapte', 'coffee with milk', 'coffee');
    maps('cafea cu lapte', '', 'coffee');
  });

  group('localRead', () {
    test('o cafea is one coffee', () {
      expect(idsOf(localRead('am băut o cafea', taxonomy)), ['coffee']);
    });

    test('cafea cu lapte is read as coffee first', () {
      expect(idsOf(localRead('am băut o cafea cu lapte', taxonomy)).first, 'coffee');
    });

    test('piept de pui is one item, chicken breast', () {
      expect(idsOf(localRead('am mâncat piept de pui', taxonomy)), ['chicken-breast']);
    });

    test('"nu am mâncat pâine" invents no food', () {
      expect(localRead('nu am mâncat pâine azi', taxonomy).items, isEmpty);
    });

    test('"n-am mâncat pâine" invents no food', () {
      expect(localRead('n-am mâncat pâine', taxonomy).items, isEmpty);
    });

    test('"I didn\'t eat bread" invents no food', () {
      expect(localRead("I didn't eat bread today", taxonomy).items, isEmpty);
    });

    test('1/2 pâine is not a count of 2', () {
      expect(localRead('am mâncat 1/2 pâine', taxonomy).items.single.count, isNot(2));
    });

    test('1,5 pahare is not a count of 5', () {
      expect(localRead('am băut 1,5 pahare de lapte', taxonomy).items.single.count, isNot(5));
    });

    test('2-3 ouă is not a sure count of 3', () {
      expect(localRead('am mâncat 2-3 ouă', taxonomy).items.single.count, isNot(3));
    });

    test('"trei mici" is three mici', () {
      final read = localRead('am mâncat trei mici', taxonomy).items;
      expect(read.map((i) => i.food?.id), ['mici']);
      expect(read.single.count, 3);
    });

    test('"o pară" is a pear', () {
      expect(idsOf(localRead('am mâncat o pară', taxonomy)), ['pear']);
    });

    test('a question is not a food log', () {
      expect(localRead('câte calorii are o banană?', taxonomy).intent, isNot(ParseIntent.logFood));
    });

    test('counts are right in a mixed message', () {
      final r = localRead('2 ouă, 3 felii de pâine și un măr', taxonomy);
      final byId = {for (final i in r.items) i.food!.id: i};
      expect(byId['chicken-egg']!.count, 2);
      expect(byId['white-bread']!.count, 3);
      expect(byId['white-bread']!.unit, 'slice');
      expect(byId['apple']!.count, 1);
    });
  });
}

import 'package:engine/engine.dart';
import 'package:test/test.dart';

final taxonomy = FoodTaxonomy.standard;

Map<String, Object?> item({
  String food = 'ou fiert',
  String foodEn = 'boiled egg',
  String amount = '',
  Object? count = 0,
  String meal = 'unknown',
  String when = '',
}) => {'food': food, 'food_en': foodEn, 'amount_words': amount, 'count': count, 'meal': meal, 'when_words': when};

Map<String, Object?> parsed({
  List<Object?>? items,
  List<Object?> symptoms = const [],
  Object? intent = 'log_food',
  Object? language = 'ro',
}) => {
  'intent': intent,
  'language': language,
  'items': items ?? [item()],
  'symptoms': symptoms,
};

void main() {
  group('readParsed: good JSON', () {
    test('reads intent, language, symptoms and items', () {
      final reading = readParsed(
        parsed(
          items: [
            item(food: 'ciorbă de burtă', foodEn: 'tripe soup', amount: 'un castron', meal: 'lunch', when: 'azi'),
          ],
          symptoms: ['mă doare burta'],
        ),
        taxonomy,
      );
      expect(reading.intent, ParseIntent.logFood);
      expect(reading.language, 'ro');
      expect(reading.symptoms, ['mă doare burta']);
      expect(reading.fromModel, isTrue);
      final read = reading.items.single;
      expect(read.said, 'ciorbă de burtă');
      expect(read.food!.id, 'ciorba-de-burta');
      expect(read.hint, PortionHint.usual);
      expect(read.unit, 'bowl');
      expect(read.slot, MealSlotHint.lunch);
      expect(read.whenWords, 'azi');
      expect(read.needsPortionTap, isFalse);
    });

    test('an empty message is fine', () {
      final reading = readParsed(parsed(items: [], intent: 'question', language: 'en'), taxonomy);
      expect(reading.items, isEmpty);
      expect(reading.intent, ParseIntent.question);
    });

    test('matches common foods', () {
      FoodNode? match(String food, String en) => readParsed(
        parsed(
          items: [item(food: food, foodEn: en)],
        ),
        taxonomy,
      ).items.single.food;
      expect(match('ciorbă de burtă', 'tripe soup')!.id, 'ciorba-de-burta');
      expect(match('ciorba de burta', '')!.id, 'ciorba-de-burta');
      expect(match('', 'tripe soup')!.id, 'ciorba-de-burta');
      expect(match('tripe soup', 'tripe soup')!.id, 'ciorba-de-burta');
      expect(match('ou fiert', 'boiled egg')!.id, 'chicken-egg');
      expect(match('pâine', 'bread')!.id, 'white-bread');
      expect(match('ouă', 'eggs')!.id, 'chicken-egg');
      expect(match('eggs', 'eggs')!.id, 'chicken-egg');
      expect(match('sarmale', 'cabbage rolls')!.id, 'sarmale');
    });

    test('coffee with milk: coffee first, milk among the alternatives', () {
      final read = readParsed(
        parsed(
          items: [item(food: 'cafea cu lapte', foodEn: 'coffee with milk')],
        ),
        taxonomy,
      ).items.single;
      expect(read.food!.id, 'coffee');
      expect(read.alternatives.map((n) => n.id), contains('milk'));
      expect(read.alternatives.length, lessThanOrEqualTo(3));
    });

    test('a group stays a group when no single food matches as well', () {
      final read = readParsed(
        parsed(
          items: [item(food: 'ciorbă', foodEn: 'soup')],
        ),
        taxonomy,
      ).items.single;
      expect(read.food!.id, 'soups');
      expect(read.alternatives, isNotEmpty);
      expect(read.needsPortionTap, isTrue);
    });

    test('an unknown food keeps the person\'s words and has no match', () {
      final read = readParsed(
        parsed(
          items: [item(food: 'xyzzy plugh', foodEn: 'qwerty')],
        ),
        taxonomy,
      ).items.single;
      expect(read.food, isNull);
      expect(read.said, 'xyzzy plugh');
      expect(read.alternatives, isEmpty);
      expect(read.needsPortionTap, isFalse);
    });

    test('portion hints from amount words', () {
      const cases = {
        '': PortionHint.unknown,
        'un castron': PortionHint.usual,
        'o farfurie': PortionHint.usual,
        'a bowl': PortionHint.usual,
        'a plate': PortionHint.usual,
        'two slices': PortionHint.usual,
        'o porție mică': PortionHint.small,
        'puțin': PortionHint.small,
        'un pic': PortionHint.small,
        'jumătate de farfurie': PortionHint.small,
        'a small bowl': PortionHint.small,
        'a little': PortionHint.small,
        'half a plate': PortionHint.small,
        'un castron mare': PortionHint.large,
        'multă': PortionHint.large,
        'porție dublă': PortionHint.large,
        'a big plate': PortionHint.large,
        'a large bowl': PortionHint.large,
        'double': PortionHint.large,
        'extra': PortionHint.large,
        'ceva': PortionHint.unknown,
      };
      for (final MapEntry(key: words, value: hint) in cases.entries) {
        expect(portionHintFor(words), hint, reason: words);
      }
    });

    test('a portion tap only for a bowl or plate dish with no size or count, once per meal', () {
      final reading = readParsed(
        parsed(
          items: [
            item(food: 'ciorbă de burtă', foodEn: 'tripe soup', meal: 'lunch'),
            item(food: 'sarmale', foodEn: 'cabbage rolls', meal: 'lunch'),
            item(food: 'tocăniță', foodEn: 'stew', meal: 'dinner'),
            item(food: 'sarmale', foodEn: 'cabbage rolls', count: 3, meal: 'dinner'),
            item(food: 'pâine', foodEn: 'bread', meal: 'dinner'),
          ],
        ),
        taxonomy,
      );
      expect([for (final i in reading.items) i.needsPortionTap], [true, false, true, false, false]);
    });

    test('meal slots', () {
      for (final MapEntry(key: meal, value: slot) in {
        'breakfast': MealSlotHint.breakfast,
        'lunch': MealSlotHint.lunch,
        'dinner': MealSlotHint.dinner,
        'snack': MealSlotHint.snack,
        'unknown': MealSlotHint.unknown,
      }.entries) {
        expect(readParsed(parsed(items: [item(meal: meal)]), taxonomy).items.single.slot, slot);
      }
    });
  });

  group('readParsed: bad JSON throws', () {
    void bad(Map<String, Object?> json, String why) =>
        expect(() => readParsed(json, taxonomy), throwsFormatException, reason: why);

    test('top level', () {
      bad({...parsed()}..remove('symptoms'), 'missing symptoms');
      bad({...parsed(), 'kcal': 300}, 'extra key');
      bad(parsed(intent: 'order_pizza'), 'unknown intent');
      bad(parsed(intent: null), 'null intent');
      bad(parsed(language: 'fr'), 'unknown language');
      bad({...parsed(), 'items': 'eggs'}, 'items not a list');
      bad(parsed(items: [for (var i = 0; i < 31; i++) item()]), 'too many items');
      bad(parsed(symptoms: [42]), 'symptom not text');
      bad(parsed(symptoms: ['a' * 501]), 'symptom too long');
      bad(parsed(symptoms: [for (var i = 0; i < 31; i++) 'x']), 'too many symptoms');
    });

    test('items', () {
      bad(parsed(items: ['eggs']), 'item not an object');
      bad(
        parsed(
          items: [
            {...item(), 'kcal': 155},
          ],
        ),
        'kcal',
      );
      bad(
        parsed(
          items: [
            {...item(), 'grams': 100},
          ],
        ),
        'grams',
      );
      bad(parsed(items: [item()..remove('food_en')]), 'missing food_en');
      bad(parsed(items: [item(count: -1)]), 'count below 0');
      bad(parsed(items: [item(count: 51)]), 'count above 50');
      bad(parsed(items: [item(count: 1.5)]), 'count not whole');
      bad(parsed(items: [item(count: '2')]), 'count as text');
      bad(parsed(items: [item(meal: 'brunch')]), 'unknown meal');
      bad(parsed(items: [item(food: 'a' * 201)]), 'food too long');
      bad(parsed(items: [item(amount: 'a' * 201)]), 'amount too long');
      bad(parsed(items: [item(when: 'a' * 201)]), 'when too long');
      bad(
        parsed(
          items: [
            {...item(), 'food': 3},
          ],
        ),
        'food not text',
      );
    });

    test('limits themselves are fine', () {
      expect(readParsed(parsed(items: [item(count: 50, food: 'a' * 200)]), taxonomy).items.single.count, 50);
    });
  });

  group('localRead (no model)', () {
    List<(String?, int, String?)> read(String text) => [
      for (final i in localRead(text, taxonomy).items) (i.food?.id, i.count, i.unit),
    ];

    test('eggs and a slice of bread', () {
      final reading = localRead('am mâncat două ouă și o felie de pâine', taxonomy);
      expect(reading.fromModel, isFalse);
      expect(reading.intent, ParseIntent.logFood);
      expect(reading.language, 'ro');
      expect(read('am mâncat două ouă și o felie de pâine'), [('chicken-egg', 2, null), ('white-bread', 1, 'slice')]);
      expect(reading.items.first.said, 'ouă');
      expect(reading.items.last.hint, PortionHint.usual);
    });

    test('counts as digits or words, in either language', () {
      expect(read('2 ouă'), [('chicken-egg', 2, null)]);
      expect(read('doua oua'), [('chicken-egg', 2, null)]);
      expect(read('I had two eggs'), [('chicken-egg', 2, null)]);
      expect(read('un măr'), [('apple', 1, null)]);
      expect(read('3 sarmale'), [('sarmale', 3, null)]);
      expect(read('two slices of bread'), [('white-bread', 2, 'slice')]);
    });

    test('longest name first', () {
      expect(read('o ciorbă de burtă'), [('ciorba-de-burta', 1, null)]);
      expect(read('suc de mere'), [('apple-juice', 0, null)]);
      expect(read('tripe soup for lunch'), [('ciorba-de-burta', 0, null)]);
    });

    test('size words and the portion tap', () {
      final big = localRead('un castron mare de ciorbă de burtă', taxonomy).items.single;
      expect(big.hint, PortionHint.large);
      expect(big.unit, 'bowl');
      expect(big.needsPortionTap, isFalse);
      final plain = localRead('am mâncat ciorbă de burtă', taxonomy).items.single;
      expect(plain.hint, PortionHint.unknown);
      expect(plain.needsPortionTap, isTrue);
    });

    test('meal slot from the text', () {
      expect(localRead('la micul dejun două ouă', taxonomy).items.single.slot, MealSlotHint.breakfast);
      expect(localRead('la mic dejun două ouă', taxonomy).items.single.slot, MealSlotHint.breakfast);
      expect(localRead('sarmale la prânz', taxonomy).items.single.slot, MealSlotHint.lunch);
      expect(localRead('eggs for dinner', taxonomy).items.single.slot, MealSlotHint.dinner);
    });

    test('never invents a food', () {
      expect(read('m-am simțit bine azi'), isEmpty);
      expect(localRead('m-am simțit bine azi', taxonomy).intent, ParseIntent.other);
      expect(read('in the morning I felt tired'), isEmpty);
      expect(read('am dormit un somn bun'), isEmpty);
      expect(read('cafea fără zahăr'), [('coffee', 0, null)]);
      expect(read('no bread today'), isEmpty);
    });

    test('an everyday word that is also a food counts only after a count or serving word', () {
      expect(read('3 mici la grătar'), [('mici', 3, null)]);
      expect(read('o bucată de ton'), [('tuna', 1, 'piece')]);
      expect(read('pe un ton calm'), isEmpty);
    });

    test('language guess', () {
      expect(localRead('I had two eggs', taxonomy).language, 'en');
      expect(localRead('am mâncat ouă', taxonomy).language, 'ro');
      expect(localRead('am mâncat eggs and bread', taxonomy).language, 'mixed');
    });

    test('each food once', () {
      expect(read('ouă, apoi iar ouă'), [('chicken-egg', 0, null)]);
    });

    test('Romanian dish names, diminutives and plurals', () {
      expect(read('am mâncat trei sarmăluțe și mămăliguță'), [('sarmale', 3, null), ('mamaliga', 0, null)]);
      expect(read('o ciorbiță de văcuță'), [('soups', 1, null)]);
      expect(read('supă de găină cu tăiței'), [('chicken-soup', 0, null)]);
      expect(read('ciorbă rădăuțeană și o chiflă'), [('soups', 0, null), ('white-bread', 1, null)]);
      expect(read('două cafele și două beri'), [('coffee', 2, null), ('beer', 2, null)]);
      expect(read('covrigei și o cola'), [('pretzel', 0, null), ('fizzy-drinks', 1, null)]);
      expect(read('two espressos'), [('coffee', 2, null)]);
      expect(read('am băut un cappuccino și o cafeluță'), [('coffee', 1, null)]);
      expect(read('laptele și orezul'), [('milk', 0, null), ('rice', 0, null)]);
      expect(read('polenta with cheese'), [('mamaliga', 0, null), ('hard-cheese', 0, null)]);
    });

    test('a food the list does not have keeps the words, with no food', () {
      final shaorma = localRead('o shaorma mare cu de toate', taxonomy).items.single;
      expect(shaorma.food, isNull);
      expect(shaorma.said, 'shaorma');
      expect(shaorma.count, 1);
      expect(read('street food: langos și o limonadă'), [(null, 0, null), ('soft-drinks', 1, null)]);
      expect(localRead('snack un protein bar', taxonomy).items.single.said, 'protein bar');
    });

    test('English dish words take the food before them', () {
      expect(read('I had a cheese sandwich and an apple'), [(null, 1, null), ('apple', 1, null)]);
      expect(localRead('apple pie', taxonomy).items.single.said, 'apple pie');
      expect(read('avocado toast'), [('toast-bread', 0, null)]);
    });

    test('a filling or seasoning stays with its food', () {
      expect(read('cafea cu lapte și un corn cu ciocolată'), [('coffee', 0, null), ('croissant', 1, null)]);
      expect(read('cozonac cu nucă și cacao'), [('cozonac', 0, null)]);
      expect(read('o prăjitură cu mere'), [('cake', 1, null)]);
      expect(read('ouă ochiuri cu sare și piper'), [('chicken-egg', 0, null)]);
      expect(read('cartofi cu rozmarin'), [('potato', 0, null)]);
      // A side dish or a spread is its own food.
      expect(read('langoș cu brânză și smântână').skip(1), [('telemea', 0, null), ('sour-cream', 0, null)]);
      expect(read('mici cu muștar'), [('mici', 0, null), ('mustard', 0, null)]);
    });

    test('"X de Y" is one food', () {
      expect(read('ciorbă de pește'), [('soups', 0, null)]);
      expect(read('friptură de porc cu cartofi prăjiți'), [('pork', 0, null), ('fries', 0, null)]);
      expect(read('salată de varză'), [('white-cabbage', 0, null)]);
      expect(read('cârnați de pleșcoi cu muștar'), [('fresh-sausage', 0, null), ('mustard', 0, null)]);
      expect(read('o felie de tort de ciocolată'), [('cake', 1, 'slice')]);
    });

    test('how it was cooked stays with the food', () {
      expect(read('mere coapte cu scorțișoară'), [('apple', 0, null)]);
      expect(localRead('pui la grătar', taxonomy).items.single.said, 'pui la grătar');
    });

    test('describing words between the count and the food', () {
      expect(read('two scrambled eggs on toast and a black coffee'), [
        ('chicken-egg', 2, null),
        ('toast-bread', 0, null),
        ('coffee', 1, null),
      ]);
      expect(read('two glasses of red wine'), [('wine', 2, 'glass')]);
      expect(read('a shot of palinka'), [('spirits', 1, null)]);
      expect(read('a couple of cookies'), [('biscuits', 2, null)]);
      expect(read('un sfert de pepene'), [('watermelon', 0, null)]);
      expect(read('half a pizza'), [('pizza-dough', 0, null)]);
    });

    test('a count said after the food, in its own clause', () {
      expect(read('pâine cu zacuscă, vreo 3 felii'), [('white-bread', 3, 'slice'), ('zacusca', 0, null)]);
      expect(read('had sarmale la mama, like 6 of them'), [('sarmale', 6, null)]);
      expect(read('sushi, about 8 pieces'), [(null, 8, 'piece')]);
      expect(read('dinner was mici, like 4, cu cartofi prăjiți'), [('mici', 4, null), ('fries', 0, null)]);
      expect(read('cozonac, două felii, și un ceai'), [('cozonac', 2, 'slice'), ('herbal-tea', 1, null)]);
    });

    test('a corrected count', () {
      expect(read('am mâncat 3 clătite, nu, de fapt doar două'), [('pancakes', 2, null)]);
      expect(read('three slices of pizza, no wait, only two'), [('pizza-dough', 2, 'slice')]);
      expect(read('am mâncat 2 felii de pâine, nu 3'), [('white-bread', 2, 'slice')]);
      expect(read('am făcut o omletă din trei ouă'), [('chicken-egg', 3, null)]);
    });

    test('"mici" as a size is not food', () {
      expect(read('porții mici de paste'), [('dried-pasta', 0, 'portion')]);
      expect(read('am mâncat mici'), [('mici', 0, null)]);
      expect(read('am băut vin'), [('wine', 0, null)]);
      expect(read('vin acasă la 5'), isEmpty);
    });

    test('planned, wanted or disliked foods are not proposed', () {
      expect(read('am mâncat o ciorbă, diseară vreau să fac sarmale'), [('soups', 1, null)]);
      expect(read('I ate a salad, I really want a burger tonight though'), [('lettuce', 1, null)]);
      expect(read('mâine vreau să mănânc pizza'), isEmpty);
      expect(read('o să fac papanași'), isEmpty);
      expect(read('aș vrea o înghețată'), isEmpty);
      expect(read("I'm going to have a burger later"), isEmpty);
      expect(read("I'll have a coffee"), isEmpty);
      expect(read('I wanted pizza but had a salad'), [('lettuce', 1, null)]);
      expect(read('mâine dimineață: omletă'), isEmpty);
      expect(read('merg la cumpărături: lapte, ouă, pâine'), isEmpty);
      expect(read('nu-mi place ficatul'), isEmpty);
      expect(read('urăsc ceapa, dar am mâncat ciorbă'), [('soups', 0, null)]);
      expect(read('I hate olives'), isEmpty);
      expect(read("I'm allergic to peanuts"), isEmpty);
      expect(read('de obicei mănânc ovăz dimineața'), isEmpty);
      expect(read('dacă mănânc pizza mă umflu'), isEmpty);
    });

    test('logging words after "vreau să" still log', () {
      expect(read('vreau să notez: 2 ouă și o cafea'), [('chicken-egg', 2, null), ('coffee', 1, null)]);
      expect(read('I want to log 2 eggs'), [('chicken-egg', 2, null)]);
    });

    test('foods asked about are not proposed', () {
      expect(read('câte calorii are o porție de sarmale?'), isEmpty);
      expect(read('how many calories in a slice of cozonac?'), isEmpty);
      expect(read('is beer ok on my medication?'), isEmpty);
      expect(read('can I eat cozonac in post, ca e de post?'), isEmpty);
      expect(read('ce pot să mănânc la micul dejun, ouă sau iaurt'), isEmpty);
      expect(read('should I eat more protein'), isEmpty);
      expect(read('would a banana be a good snack'), isEmpty);
      // A question about what was eaten keeps the food.
      expect(read('am mâncat sarmale, e ok?'), [('sarmale', 0, null)]);
      expect(read('should I worry? I had two eggs'), [('chicken-egg', 2, null)]);
    });

    test('negation pointing back, and "instead of"', () {
      expect(read("my wife made sarmale but I didn't eat any"), isEmpty);
      expect(read('I had soup instead of pizza'), [('soups', 0, null)]);
      expect(read('în loc de pâine am mâncat mămăligă'), [('mamaliga', 0, null)]);
      expect(read('n-am băut cafea azi, doar ceai'), [('herbal-tea', 0, null)]);
    });

    test('dictated punctuation splits items', () {
      expect(read('un ciorbă de pește virgulă și o pâine punct'), [('soups', 1, null), ('white-bread', 1, null)]);
    });

    // Review cases: phrased differently from the eval sets on purpose.
    test('conditionals and near misses are not proposed', () {
      expect(read('aș fi vrut niște clătite'), isEmpty);
      expect(read('mi-ar fi plăcut o bere rece'), isEmpty);
      expect(read('ar fi fost bine să mănânc o supă'), isEmpty);
      expect(read('eram să mănânc o gogoașă'), isEmpty);
      expect(read('o cafea ar merge acum'), isEmpty);
      expect(read('I almost had a muffin'), isEmpty);
      expect(read('I could have eaten the whole cake'), isEmpty);
      expect(read('I should have had oatmeal'), isEmpty);
      // The part that was eaten still counts.
      expect(read('am băut un ceai, aș fi vrut și un biscuit'), [('herbal-tea', 1, null)]);
    });

    test('needs, cravings, proposals and dreams are not proposed', () {
      expect(read('am nevoie de o cafea'), isEmpty);
      expect(read('I need a coffee'), isEmpty);
      expect(read('I could use a cold beer'), isEmpty);
      expect(read('mi-e foame de shaorma'), isEmpty);
      expect(read('hungry for some ramen'), isEmpty);
      expect(read('hai să mâncăm clătite'), isEmpty);
      expect(read("let's grab a pizza"), isEmpty);
      expect(read('ce zici de o înghețată'), isEmpty);
      expect(read('how about sushi'), isEmpty);
      expect(read('am visat ciocolată'), isEmpty);
      expect(read('I need to log 2 eggs'), [('chicken-egg', 2, null)]);
    });

    test('refused foods are not proposed', () {
      expect(read('mi-au dat o felie de tort dar am refuzat'), isEmpty);
      expect(read('colegii au adus gogoși, am zis nu'), isEmpty);
      expect(read('I resisted the cookies'), isEmpty);
      expect(read('I gave up sugar'), isEmpty);
      expect(read('had a soup but refused the dessert cake'), [('soups', 1, null)]);
    });

    test('more negated verbs', () {
      expect(read("I won't eat bread"), isEmpty);
      expect(read("I wouldn't drink that coffee"), isEmpty);
      expect(read("I can't have cheese"), isEmpty);
      expect(read("she doesn't eat meat"), isEmpty);
    });

    test('a negated verb at the end points back', () {
      expect(read('bunica a gătit sarmale dar n-am mâncat'), isEmpty);
      expect(read('they ordered pizza but I did not eat'), isEmpty);
      expect(read('there were cookies but I did not touch them'), isEmpty);
      // Unless the sentence says something was eaten before it.
      expect(read('am mâncat o ciorbă dar n-am băut'), [('soups', 1, null)]);
    });

    test('"was" does not end a wish ("the plan was pizza")', () {
      expect(read('the plan was pizza but I had soup'), [('soups', 0, null)]);
    });

    test('calories said after a number are not a question', () {
      final reading = localRead('am mâncat un burrito de 600 de calorii', taxonomy);
      expect(reading.intent, ParseIntent.logFood);
      expect(reading.items.single.said, 'burrito');
      expect(read('câte calorii are o gogoașă'), isEmpty);
    });

    test('odd input does not throw', () {
      for (final text in [
        '',
        ' ',
        '\n\t',
        '!!!???...,,,;;::',
        '🍕🍔🥤',
        'пицца и кофе',
        '披萨 和 咖啡',
        'مرحبا pizza',
        'cafea x99999999999999999999',
        'x99999999999999999999 cafea',
        '99999999999999999999x ouă',
        'ate 999999999999999999999999 eggs',
        '1/2/3/4/5 pizza',
        '- – — pizza',
        'a' * 5000,
        'pizza ' * 1000,
        'vreau ' * 1000,
        '? ' * 2000,
        'nu ' * 1000,
        'de ' * 1000,
        String.fromCharCodes([0xD83C]), // a lone surrogate
      ]) {
        expect(
          () => localRead(text, taxonomy),
          returnsNormally,
          reason: text.length > 40 ? text.substring(0, 40) : text,
        );
      }
      expect(read('cafea x99999999999999999999'), [('coffee', 0, null)]);
      expect(read('pizza 🍕 și cola 🥤'), [('pizza-dough', 0, null), ('fizzy-drinks', 0, null)]);
      expect(read(''), isEmpty);
    });

    test('a 500-character message reads in well under 10 ms', () {
      final text = ('am mâncat 2 ouă cu pâine prăjită, o cafea cu lapte și o ciorbă de pește, mâine vreau pizza. ' * 6)
          .substring(0, 500);
      localRead(text, taxonomy); // builds the name index once
      final watch = Stopwatch()..start();
      for (var i = 0; i < 20; i++) {
        localRead(text, taxonomy);
      }
      // About 1 ms each on a laptop; the bound is loose for slow CI machines.
      expect(watch.elapsedMicroseconds / 20, lessThan(10000));
    });

    test('never carries grams or calories', () {
      final reading = localRead('am mâncat 200 g de pui, o pizza de 800 kcal și 300 de grame de paste', taxonomy);
      for (final item in reading.items) {
        expect(
          foldForSearch('${item.said} ${item.amountWords}'),
          isNot(matches(RegExp(r'\b(g|grame|kcal|calorii)\b'))),
        );
      }
    });
  });

  group('supplements and medicines are never food items (round-3 finding E)', () {
    test('readParsed keeps them apart', () {
      final reading = readParsed(
        parsed(
          items: [
            item(food: 'melatonin', foodEn: 'melatonin', count: 4),
            item(food: 'vitamina D', foodEn: 'vitamin D'),
            item(food: 'ibuprofen', foodEn: 'ibuprofen'),
            item(),
          ],
        ),
        taxonomy,
      );
      expect(reading.items.map((i) => i.said), ['ou fiert']);
      expect(reading.notFood, ['melatonin', 'vitamina D', 'ibuprofen']);
    });

    test('an English-only supplement name is caught too', () {
      final reading = readParsed(
        parsed(
          items: [item(food: '', foodEn: 'fish oil capsules')],
        ),
        taxonomy,
      );
      expect(reading.items, isEmpty);
      expect(reading.notFood, ['fish oil capsules']);
    });

    test('localRead names them and proposes only the food', () {
      final reading = localRead('took 4 melatonin and ate 2 eggs', taxonomy);
      expect(reading.notFood, ['melatonin']);
      expect(reading.items.map((i) => i.food?.id), isNot(contains(null)));
      expect(reading.items, isNotEmpty);
      final ro = localRead('am luat o pastilă de magneziu și vitamina C', taxonomy);
      expect(ro.items, isEmpty);
      expect(ro.notFood, containsAll(['pastila', 'magneziu', 'vitamina']));
    });

    test('food that only sounds like one stays food', () {
      for (final name in [
        'capsule de cafea',
        'mint pastilles',
        'suc de portocale',
        'ulei de măsline',
        'sirop de arțar',
      ]) {
        expect(isSupplementOrMedicine(name), isFalse, reason: name);
      }
      for (final name in ['melatonină', 'Vitamin B12', 'omega-3', 'sirop de tuse', 'Nurofen', 'xanax', 'metformin']) {
        expect(isSupplementOrMedicine(name), isTrue, reason: name);
      }
    });

    test('a medicine next to a coffee or a sweet is still seen (round-3 review)', () {
      for (final text in [
        'took 4 melatonin with coffee',
        'xanax si cafea',
        'nurofen cu cafea',
        'algocalmin cu cafea',
        'ibuprofen with my coffee',
        'aspirin and espresso',
        'sleeping pill with coffee',
        'antibiotic cu cafea',
        'zinc and coffee',
      ]) {
        final reading = localRead(text, taxonomy);
        expect(reading.notFood, isNotEmpty, reason: text);
        expect(reading.items.map((i) => i.food?.id), ['coffee'], reason: text);
      }
      for (final name in ['vitamin c with chocolate', 'melatonină cu cafea', 'vitamina C cu ciocolată']) {
        expect(isSupplementOrMedicine(name), isTrue, reason: name);
        expect(looksLikeFoodName(name), isFalse, reason: name);
      }
      final fromHelper = readParsed(
        parsed(
          items: [item(food: 'melatonină cu cafea', foodEn: 'melatonin with coffee')],
        ),
        taxonomy,
      );
      expect(fromHelper.items, isEmpty);
      expect(fromHelper.notFood, ['melatonină cu cafea']);
    });

    test('more supplements and medicines are never food (round-3 review)', () {
      for (final name in [
        'potasiu',
        'potassium',
        'fier',
        'iron',
        'b complex',
        // "Drajeuri" alone are sugar-coated sweets (round-3 review, item 5);
        // with a supplement they are its tablets.
        'drajeuri de magneziu',
        'magnesium dragees',
        'vitd',
        'ulei cbd',
        'cbd oil',
        'paduden',
        'fasconal',
        'iron tablet',
        'sleeping tablet',
        'benadryl',
        'fiber gummies',
        'tums',
        'antinevralgic',
        'zzzquil',
      ]) {
        expect(isSupplementOrMedicine(name), isTrue, reason: name);
        expect(looksLikeFoodName(name), isFalse, reason: name);
      }
      final gummies = localRead('took 2 fiber gummies', taxonomy);
      expect(gummies.items, isEmpty);
      expect(gummies.notFood, ['fiber gummies']);
      // Food that only names a mineral stays food.
      for (final text in ['spanac bogat în fier', 'iron-rich spinach', 'capsule de cafea', 'coffee capsules']) {
        expect(localRead(text, taxonomy).notFood, isEmpty, reason: text);
      }
      for (final node in taxonomy.nodes) {
        expect(isSupplementOrMedicine(node.nameRo), isFalse, reason: node.nameRo);
        expect(isSupplementOrMedicine(node.nameEn), isFalse, reason: node.nameEn);
      }
    });
  });
}

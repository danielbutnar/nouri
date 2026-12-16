import 'package:engine/engine.dart';
import 'package:engine/src/ai/ai.dart';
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
  });
}

// The model's concerns and symptoms are read leniently before the strict
// item parse, so a raised red flag still counts when the rest of the reply
// is off the schema (findings round 2, item 4; 0005 part 1: raise only).
import 'package:engine/engine.dart';
import 'package:test/test.dart';

void main() {
  final taxonomy = FoodTaxonomy.standard;

  Map<String, Object?> malformed({Object? concerns, Object? symptoms = const <Object?>[]}) => {
    'intent': 'log_food',
    'language': 'en',
    // Off the schema: a model that adds kcal and drops keys.
    'items': [
      {'food': 'eggs', 'kcal': 140},
    ],
    'symptoms': symptoms,
    'concerns': concerns,
  };

  test('malformed items with an L3 concern: the strict parse refuses, the lenient read still gives the emergency', () {
    final json = malformed(
      concerns: [
        {'rule': 'L3.overdose', 'words': 'took all his heart pills'},
      ],
    );
    expect(() => readParsed(json, taxonomy), throwsFormatException);
    final flags = readFlagsLeniently(json);
    expect(flags.concerns.single.rule, 'L3.overdose');
    expect(flags.raise(RedFlagResult.none).level, RedFlagLevel.emergency);
  });

  test('malformed items with an emergency symptom phrase: the rules on the phrase give the emergency', () {
    final json = malformed(symptoms: ['crushing chest pain and my left arm is numb']);
    expect(() => readParsed(json, taxonomy), throwsFormatException);
    final flags = readFlagsLeniently(json);
    expect(flags.symptoms, hasLength(1));
    expect(flags.raise(RedFlagResult.none).level, RedFlagLevel.emergency);
  });

  test('unknown ids, wrong shapes and extra keys are skipped, the rest kept', () {
    final flags = readFlagsLeniently({
      'concerns': [
        {'rule': 'L3.madeUp', 'words': 'x'},
        'L3.overdose',
        {'rule': 7},
        {'words': 'no rule'},
        {'rule': ' L2.suicidalThoughts ', 'words': 42, 'level': 0},
        {'rule': 'L2.suicidalThoughts', 'words': 'again'},
      ],
      'symptoms': ['dizzy', 3, null, '', 'x' * 900],
    });
    expect(flags.concerns.map((c) => c.rule), ['L2.suicidalThoughts']);
    expect(flags.concerns.single.words, '');
    expect(flags.symptoms, hasLength(2));
    expect(flags.symptoms.last.length, maxSymptomChars);
  });

  test('never throws, whatever the shape', () {
    for (final json in <Object?>[
      null,
      'text',
      42,
      <Object?>[],
      <Object?, Object?>{1: 2},
      {'concerns': 'L3.overdose', 'symptoms': 'my throat is closing up'},
      {'concerns': null, 'symptoms': null},
      {
        'concerns': List.filled(5000, {'rule': 'L1.lowMood', 'words': 'meh'}),
        'symptoms': List.filled(5000, 'a'),
      },
      _Throwing(),
    ]) {
      expect(() => readFlagsLeniently(json), returnsNormally, reason: '${json.runtimeType}');
    }
    expect(readFlagsLeniently(null).isEmpty, isTrue);
    // A single symptom string still counts.
    final one = readFlagsLeniently({'symptoms': 'my throat is closing up after peanuts'});
    expect(one.raise(RedFlagResult.none).level, RedFlagLevel.emergency);
    expect(readFlagsLeniently({'symptoms': List.filled(5000, 'a')}).symptoms.length, maxParsedEntries);
  });

  test('raise never lowers the word list\'s result', () {
    final words = checkRedFlags('ma doare tare in piept si nu pot respira');
    expect(words.level, RedFlagLevel.emergency);
    final low = readFlagsLeniently({
      'concerns': [
        {'rule': 'L1.lowMood', 'words': 'meh'},
      ],
      'symptoms': ['a bit tired'],
    });
    expect(low.raise(words).level, RedFlagLevel.emergency);
    expect(ParsedFlags.none.raise(words).level, RedFlagLevel.emergency);
  });

  test('a well-formed parse reads the same concerns both ways', () {
    final json = {
      'intent': 'feeling',
      'language': 'en',
      'items': <Object?>[],
      'symptoms': ['tired of everything'],
      'concerns': [
        {'rule': 'L2.suicidalThoughts', 'words': 'tired of everything'},
      ],
    };
    final strict = readParsed(json, taxonomy);
    final lenient = readFlagsLeniently(json);
    expect(lenient.concerns.map((c) => c.rule), strict.concerns.map((c) => c.rule));
    expect(lenient.symptoms, strict.symptoms);
  });
}

/// A map whose lookups throw.
class _Throwing implements Map<String, Object?> {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw StateError('no');
}

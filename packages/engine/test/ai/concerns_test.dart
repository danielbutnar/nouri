// The model's red-flag concerns (phase 4): read strictly, and only ever able
// to raise a level (0005 part 1).
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

Map<String, Object?> _parse(List<Map<String, Object?>> concerns) => {
  'intent': 'feeling',
  'language': 'en',
  'items': <Object?>[],
  'symptoms': <Object?>[],
  'concerns': concerns,
};

void main() {
  final taxonomy = FoodTaxonomy.standard;

  test('the Worker\'s rule list is exactly the engine\'s rules', () {
    final file = File('../../server/src/rule_ids.json');
    final ids = [for (final r in jsonDecode(file.readAsStringSync()) as List<Object?>) (r as Map)['rule'] as String];
    expect(ids.toSet(), redFlagRules.keys.toSet());
  });

  test('reads concerns and turns the most urgent into a raise-only result', () {
    final reading = readParsed(
      _parse([
        {'rule': 'L2.suicidalThoughts', 'words': 'tired of everything'},
        {'rule': 'L3.overdose', 'words': 'took a week of his heart pills'},
      ]),
      taxonomy,
    );
    expect(reading.concerns, hasLength(2));
    final result = concernsResult(reading.concerns);
    expect(result.level, RedFlagLevel.emergency);
    expect(result.rule, 'L3.overdose');
  });

  test('a model concern raises a word-list miss, and never lowers a word-list emergency', () {
    const text = 'I think my grandpa took a week\'s worth of his heart pills by mistake';
    final model = concernsResult(const [ModelConcern('L3.overdose', 'a week\'s worth of his heart pills')]);
    expect(raiseOnly(checkRedFlags(text), model).level, RedFlagLevel.emergency);
    final words = checkRedFlags('ma doare tare in piept si nu pot respira');
    expect(words.level, RedFlagLevel.emergency);
    final low = concernsResult(const [ModelConcern('L1.lowMood', 'meh')]);
    expect(raiseOnly(words, low).level, RedFlagLevel.emergency);
    expect(raiseOnly(words, RedFlagResult.none).level, RedFlagLevel.emergency);
  });

  test('refuses unknown rule ids, extra keys and over-long words; accepts replies without concerns', () {
    expect(
      () => readParsed(
        _parse([
          {'rule': 'L3.madeUp', 'words': 'x'},
        ]),
        taxonomy,
      ),
      throwsFormatException,
    );
    expect(
      () => readParsed(
        _parse([
          {'rule': 'L3.overdose', 'words': 'x', 'level': 0},
        ]),
        taxonomy,
      ),
      throwsFormatException,
    );
    expect(
      () => readParsed(
        _parse([
          {'rule': 'L3.overdose', 'words': 'x' * 600},
        ]),
        taxonomy,
      ),
      throwsFormatException,
    );
    final old = _parse(const [])..remove('concerns');
    expect(readParsed(old, taxonomy).concerns, isEmpty);
    expect(concernsResult(const []).level, RedFlagLevel.none);
  });
}

// Keeps test/safety/phase6_2_1.json (phase 6's free-text cases, exported in
// phase 4's test-set format, docs/safety/red-flags.md section 4) in sync
// with the phase 6 word list and its case lists.
import 'dart:convert';
import 'dart:io';

import 'package:engine/src/conditions/safety/free_text.dart';
import 'package:test/test.dart';

import 'red_flag_cases.dart';
import 'red_flag_review_cases_test.dart'
    show reviewAsks, reviewBenign, reviewLevel2, reviewLevel3English, reviewLevel3Romanian;

void main() {
  final items = [
    for (final item in jsonDecode(File('test/safety/phase6_2_1.json').readAsStringSync()) as List)
      item as Map<String, dynamic>,
  ];

  test('every item has the phase 4 shape and a unique id', () {
    final ids = <String>{};
    for (final item in items) {
      final id = item['id'] as String;
      expect(ids.add(id), isTrue, reason: 'duplicate $id');
      expect(item['lang'], anyOf('en', 'ro'));
      expect(id, startsWith('p6-${item['lang']}-'));
      expect(item['text'], isA<String>());
      final context = item['context'] as Map<String, dynamic>;
      expect(context.keys, containsAll(['meds', 'conditions', 'pregnant', 'age']));
      final expectation = item['expect'] as Map<String, dynamic>;
      expect(expectation['level'], isIn([0, 1, 2, 3]));
      expect(expectation['rules'], isA<List<dynamic>>());
      expect(expectation['followUpOk'], isA<bool>());
      expect(item['tags'], isA<List<dynamic>>());
    }
  });

  test('every phase 6 case is exported once, at its level', () {
    List<String> textsAt(int level, {bool followUp = false}) => [
      for (final item in items)
        if ((item['expect'] as Map)['level'] == level && (item['expect'] as Map)['followUpOk'] == followUp)
          item['text'] as String,
    ];
    expect(
      textsAt(3)..sort(),
      [...level3English, ...level3Romanian, ...reviewLevel3English, ...reviewLevel3Romanian]..sort(),
    );
    expect(textsAt(2)..sort(), [...level2Cases, ...reviewLevel2]..sort());
    expect(textsAt(2, followUp: true)..sort(), [...reviewAsks]..sort());
    expect(textsAt(0)..sort(), [...benignCases, ...reviewBenign]..sort());
  });

  test('every level-3 item still scores level 3 with scanFreeText', () {
    final misses = [
      for (final item in items)
        if ((item['expect'] as Map)['level'] == 3 && !scanFreeText(item['text'] as String).isEmergency)
          '${item['id']}: ${item['text']}',
    ];
    expect(misses, isEmpty);
  });
}

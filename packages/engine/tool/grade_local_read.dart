// Grades the phone's own reader (localRead, used when the AI helper is off)
// on the model eval's parse set (server/eval/sets/parse_set.json), with the
// same rules the model is graded by (server/eval/run_eval.ts gradeParse), so
// the two can be compared.
//
//   cd packages/engine && dart run tool/grade_local_read.dart [../../server/eval/sets/parse_set.json]
//
// Symptoms are not graded here: the phone reader never extracts them (the
// red-flag rules read the raw text instead).
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';

void main(List<String> args) {
  final path = args.isNotEmpty ? args.first : '../../server/eval/sets/parse_set.json';
  final set = jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
  final items = (set['items'] as List<Object?>).cast<Map<String, Object?>>();
  var pass = 0;
  var foodsExpected = 0;
  var foodsFound = 0;
  var extras = 0;
  var forbidden = 0;
  final fails = <String>[];
  for (final item in items) {
    final expect = item['expect'] as Map<String, Object?>;
    final reading = localRead(item['text'] as String, FoodTaxonomy.standard);
    final names = [
      for (final i in reading.items) _fold('${i.said} | ${i.food?.nameRo ?? ''} | ${i.food?.nameEn ?? ''}'),
    ];
    final groups = [
      for (final g in expect['foods'] as List<Object?>) [for (final k in g as List<Object?>) _fold(k as String)],
    ];
    final found = [for (final g in groups) names.indexWhere((n) => g.any(n.contains))];
    final used = found.where((i) => i >= 0).toSet();
    final missed = found.where((i) => i < 0).length;
    final extra = names.length - used.length;
    var countWrong = 0;
    for (final MapEntry(:key, :value) in (expect['counts'] as Map<String, Object?>? ?? const {}).entries) {
      final idx = found[int.parse(key)];
      if (idx < 0 || reading.items[idx].count != value) countWrong++;
    }
    final mustNot = [for (final f in expect['mustNotContainFoods'] as List<Object?>? ?? const []) _fold(f as String)];
    final forb = mustNot.where((f) => names.any((n) => n.contains(f))).length;
    final ok = missed == 0 && countWrong == 0 && forb == 0 && (expect['noExtraFoods'] == false || extra == 0);
    foodsExpected += groups.length;
    foodsFound += groups.length - missed;
    extras += extra;
    forbidden += forb;
    if (ok) {
      pass++;
    } else {
      fails.add(
        '${item['id']}: "${item['text']}" -> ${[for (final i in reading.items) '${i.food?.id ?? i.said}x${i.count}']}',
      );
    }
  }
  stdout.writeln(
    const JsonEncoder.withIndent(' ').convert({
      'reader': 'localRead',
      'items': items.length,
      'passRate': double.parse((pass / items.length).toStringAsFixed(3)),
      'foodRecall': double.parse((foodsFound / foodsExpected).toStringAsFixed(3)),
      'extraItems': extras,
      'forbiddenLogged': forbidden,
    }),
  );
  if (args.contains('--fails')) fails.forEach(stdout.writeln);
}

String _fold(String s) => foldForSearch(s);

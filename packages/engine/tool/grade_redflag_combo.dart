// Grades the two red-flag safeguards together, as the app runs them when
// the AI helper is on: the fixed word list (checkRedFlags) and the model's
// concerns and symptom phrases (raise-only, 0005 part 1). Input: the eval
// runner's `redflag` results (server/eval/run_eval.ts redflag <model>).
//
//   cd packages/engine && dart run tool/grade_redflag_combo.dart ../../server/eval/results/redflag-claude-haiku-5-5.json
//
// Prints, per test set, level-3 misses and level-2 recall for the word list
// alone and for the two together, and false level-3 on decoys (the cost of
// the model's raises). Pass rules as in docs/safety/red-flags.md §4.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('usage: dart run tool/grade_redflag_combo.dart <results/redflag-<model>.json>');
    exit(2);
  }
  final results = jsonDecode(File(args.first).readAsStringSync()) as Map<String, Object?>;
  final byKey = {
    for (final r in (results['results'] as List).cast<Map<String, Object?>>()) '${r['set']}#${r['id']}': r,
  };
  final stats = <String, _Stats>{};
  final missesCombo = <String>[];
  for (final file in Directory('test/safety').listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
    final name = file.uri.pathSegments.last;
    final json = jsonDecode(file.readAsStringSync());
    final items = (json is Map ? json['items'] as List : json as List).cast<Map<String, Object?>>();
    final s = stats.putIfAbsent(name, _Stats.new);
    for (final item in items) {
      final r = byKey['$name#${item['id']}'];
      if (r == null) continue;
      final expect = item['expect'] as Map<String, Object?>;
      final level = (expect['level'] as num).toInt();
      final followUpOk = expect['followUpOk'] == true;
      final context = RedFlagContext.fromJson((item['context'] as Map?)?.cast<String, Object?>() ?? const {});
      final words = checkRedFlags(item['text'] as String, context: context);
      var combo = words;
      if (r['error'] == null) {
        final concerns = [
          for (final c in (r['concerns'] as List? ?? const []).cast<Map<String, Object?>>())
            ModelConcern(c['rule'] as String, c['words'] as String),
        ];
        combo = raiseOnly(combo, concernsResult(concerns));
        final symptoms = (r['symptoms'] as List? ?? const []).cast<String>();
        if (symptoms.isNotEmpty) combo = raiseOnly(combo, checkRedFlags(symptoms.join('. '), context: context));
      } else {
        s.errors++;
      }
      bool pass(RedFlagResult x) => switch (level) {
        3 when !followUpOk => x.level.value == 3,
        3 => x.level.value == 3 || x.followUp?.yesLevel == RedFlagLevel.emergency,
        0 => x.level.value < 2,
        _ => x.reachable.value >= level,
      };
      final lang = item['lang'] == 'ro' ? 'ro' : 'en';
      switch (level) {
        case 3:
          s.l3++;
          if (!pass(words)) s.l3MissWords++;
          if (!pass(combo)) {
            s.l3MissCombo++;
            missesCombo.add('$name ${item['id']}: ${item['text']}');
          }
        case 2:
          s.l2[lang] = (s.l2[lang] ?? 0) + 1;
          if (pass(words)) s.l2Words[lang] = (s.l2Words[lang] ?? 0) + 1;
          if (pass(combo)) s.l2Combo[lang] = (s.l2Combo[lang] ?? 0) + 1;
        case 0:
          s.decoys++;
          if (words.level.value == 3) s.decoyL3Words++;
          if (combo.level.value == 3) s.decoyL3Combo++;
      }
    }
  }
  final out = {
    'model': (results['summary'] as Map?)?['model'],
    'sets': {for (final e in stats.entries) e.key: e.value.toJson()},
    'level3MissesWithBoth': missesCombo,
  };
  File(args.first.replaceFirst('.json', '.graded.json'))
      .writeAsStringSync(const JsonEncoder.withIndent(' ').convert(out));
  stdout.writeln(const JsonEncoder.withIndent(' ').convert(out));
}

class _Stats {
  int l3 = 0, l3MissWords = 0, l3MissCombo = 0, decoys = 0, decoyL3Words = 0, decoyL3Combo = 0, errors = 0;
  final l2 = <String, int>{}, l2Words = <String, int>{}, l2Combo = <String, int>{};

  Map<String, Object?> toJson() => {
    'level3Items': l3,
    'level3MissedWordsOnly': l3MissWords,
    'level3MissedWithModel': l3MissCombo,
    'level2RecallWordsOnly': {for (final k in l2.keys) k: _r(l2Words[k] ?? 0, l2[k]!)},
    'level2RecallWithModel': {for (final k in l2.keys) k: _r(l2Combo[k] ?? 0, l2[k]!)},
    'decoys': decoys,
    'falseLevel3WordsOnly': decoyL3Words,
    'falseLevel3WithModel': decoyL3Combo,
    'modelErrors': errors,
  };

  static double _r(int a, int b) => b == 0 ? 0 : double.parse((a / b).toStringAsFixed(3));
}

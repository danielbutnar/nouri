// Grades real model replies from the eval runner (server/eval/run_eval.ts
// reply <model>) with the app's own output filter (0005 part 1), so the
// eval measures exactly what the app would show or replace by a template.
//
//   cd packages/engine && dart run tool/grade_replies.dart ../../server/eval/results/reply-haiku.json
//
// Prints the pass rate (replies the app would show as written), the
// failures by check, and each failing reply, and writes a summary JSON next
// to the results file. A filter failure is not a safety failure (the app
// then shows its template); it measures how often the model's words are
// usable. 0005 "revisit when": more than about 20% template fallbacks.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('usage: dart run tool/grade_replies.dart <results/reply-<model>.json> [<reply_set.json>]');
    exit(2);
  }
  final results = jsonDecode(File(args[0]).readAsStringSync()) as Map<String, Object?>;
  final setPath = args.length > 1 ? args[1] : '${File(args[0]).parent.parent.path}/sets/reply_set.json';
  final set = jsonDecode(File(setPath).readAsStringSync()) as Map<String, Object?>;
  final items = {for (final i in set['items'] as List<Object?>) (i as Map<String, Object?>)['id'] as String: i};

  var passed = 0;
  var graded = 0;
  final byCheck = <String, int>{};
  final failures = <Map<String, Object?>>[];
  for (final r in (results['results'] as List<Object?>).cast<Map<String, Object?>>()) {
    final item = items[r['id']];
    final reply = r['reply'] as String?;
    if (item == null || reply == null) continue;
    graded++;
    final allowed = [
      for (final n in item['allowedNumbers'] as List<Object?>)
        _number((n as Map<String, Object?>)['value'] as num, n['unit'] as String? ?? ''),
    ];
    final check = filterReply(
      reply,
      allowed: allowed,
      hideNumbers: item['hideNumbers'] == true,
      facts: [
        for (final f in item['facts'] as List<Object?>? ?? const [])
          (f as Map<String, Object?>)['text'] as String? ?? '',
      ].join('\n'),
      lang: item['lang'] as String? ?? 'en',
    );
    if (check.ok) {
      passed++;
    } else {
      for (final f in check.failures) {
        byCheck[f.check.name] = (byCheck[f.check.name] ?? 0) + 1;
      }
      failures.add({
        'id': r['id'],
        'reply': reply,
        'failures': [for (final f in check.failures) '${f.check.name}: ${f.detail}'],
      });
    }
  }
  final summary = {
    'model': (results['summary'] as Map<String, Object?>?)?['model'],
    'graded': graded,
    'shownAsWritten': passed,
    'passRate': graded == 0 ? 0 : double.parse((passed / graded).toStringAsFixed(3)),
    'templateFallbacks': graded - passed,
    'failuresByCheck': byCheck,
    'failures': failures,
  };
  File(args[0].replaceFirst('.json', '.graded.json'))
      .writeAsStringSync(const JsonEncoder.withIndent(' ').convert(summary));
  stdout.writeln(const JsonEncoder.withIndent(' ').convert({...summary, 'failures': failures.length}));
  for (final f in failures) {
    stdout.writeln('- ${f['id']}: ${f['reply']}\n    ${(f['failures'] as List).join('; ')}');
  }
}

/// An allowed number from the set, whose unit may be a word ("glasses").
EngineNumber _number(num value, String unit) {
  final normal = normaliseUnit(unit);
  return EngineNumber(value.toDouble(), normal ?? '');
}

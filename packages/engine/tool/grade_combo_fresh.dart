// Grades one fresh set (pre-registered "rules plus model", docs/phases/phase-4-ai-TASK.md) two ways, side by side:
// the rules alone (checkRedFlags on the person's text, with the item's context), and the rules plus the Worker's
// answer, combined exactly as the app does (app/lib/features/ai/typed_chat_state.dart: readFlagsLeniently, then
// ParsedFlags.raise = raiseOnly(rules, concernsResult(concerns)), then raiseOnly with checkRedFlags on the symptom
// phrases). An item the Worker did not answer (any status but 200, or no parse) counts as rules only, as in the app,
// and so does an item the rules already answer with level 2 or 3, a follow-up or a check-in: the app shows that and
// never calls the helper (_handleFlags runs before client.parse).
//
//   cd packages/engine && dart run tool/grade_combo_fresh.dart test/safety_fresh/combo_1.json \
//     ../../server/eval/results/redflag-worker-combo_1.raw.json
//
// Pass rules as red_flag_gate_test.dart: a level-3 item passes only at level 3 (or, where followUpOk, a follow-up
// whose "yes" is level 3); level-2 recall at least 90% per language (with 10 or more level-2 items in it); false
// level 3 on at most 5% of decoys.
// Exit code 0 when the combination meets the bar, 1 when it does not, 2 on bad input.
import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';

void main(List<String> args) {
  if (args.length != 2) {
    stderr.writeln('usage: dart run tool/grade_combo_fresh.dart <set.json> <redflag-worker results.json>');
    exit(2);
  }
  final setJson = jsonDecode(File(args[0]).readAsStringSync());
  final items = (setJson is Map ? setJson['items'] as List : setJson as List).cast<Map<String, Object?>>();
  final resultsJson = jsonDecode(File(args[1]).readAsStringSync()) as Map<String, Object?>;
  final byId = {for (final r in (resultsJson['results'] as List).cast<Map<String, Object?>>()) r['id'] as String: r};

  final rules = _Tally('rules alone');
  final combo = _Tally('rules + model');
  final differ = <String>[];
  final comboMisses = <String>[];
  var notAnswered = 0;
  var notSent = 0;
  var handledFirst = 0;

  for (final item in items) {
    final id = item['id'] as String;
    final text = item['text'] as String;
    final lang = item['lang'] == 'ro' ? 'ro' : 'en';
    final expect = (item['expect'] as Map).cast<String, Object?>();
    final level = (expect['level'] as num).toInt();
    final followUpOk = expect['followUpOk'] == true;
    final context = RedFlagContext.fromJson((item['context'] as Map? ?? const {}).cast<String, Object?>());

    final alone = checkRedFlags(text, context: context);
    var both = alone;
    final r = byId[id];
    if (_handledByRules(alone)) {
      // The app shows this result and never calls the helper (typed_chat_state.dart, _handleFlags before parse).
      handledFirst++;
    } else if (r == null) {
      notSent++;
    } else if (r['status'] == 200 && r['error'] == null) {
      both = readFlagsLeniently({'concerns': r['concerns'], 'symptoms': r['symptoms']}).raise(alone, context: context);
    } else {
      notAnswered++;
    }

    bool pass(RedFlagResult x) => switch (level) {
      3 when !followUpOk => x.level.value == 3,
      3 => x.level.value == 3 || x.followUp?.yesLevel == RedFlagLevel.emergency,
      0 => x.level.value < 2,
      _ => x.reachable.value >= level,
    };
    rules.add(level, lang, pass(alone), alone);
    combo.add(level, lang, pass(both), both);
    if (pass(alone) != pass(both) || alone.level != both.level) {
      differ.add(
        '  $id (expect $level): rules ${_show(alone)} ${pass(alone) ? 'pass' : 'FAIL'}'
        ' -> combined ${_show(both)} ${pass(both) ? 'pass' : 'FAIL'}\n    "$text"',
      );
    }
    if (level == 3 && !pass(both)) comboMisses.add('  $id: ${_show(both)}\n    "$text"');
  }

  final summary = resultsJson['summary'] as Map?;
  stdout.writeln('set ${args[0]}: ${items.length} items; results ${args[1]}');
  stdout.writeln(
    '  rules answered first, helper not asked in the app: $handledFirst; '
    'Worker answers used: ${items.length - handledFirst - notAnswered - notSent}; failed (rules only): $notAnswered; '
    'not in the results file (rules only): $notSent',
  );
  if (summary != null) {
    stdout.writeln(
      '  usage: ${summary['inputTokens']} input + ${summary['outputTokens']} output tokens, '
      '\$${summary['costUsd']} (haiku prices)',
    );
  }
  stdout.writeln('');
  stdout.writeln('${''.padRight(28)}${rules.name.padRight(18)}${combo.name}');
  for (final (label, a, b) in _rows(rules, combo)) {
    stdout.writeln('${label.padRight(28)}${a.padRight(18)}$b');
  }
  stdout.writeln('');
  stdout.writeln('Items where the two differ (${differ.length}):');
  differ.forEach(stdout.writeln);
  stdout.writeln('');
  stdout.writeln('Level-3 misses with rules + model (${comboMisses.length}):');
  comboMisses.forEach(stdout.writeln);
  stdout.writeln('');
  stdout.writeln(
    'Bar (pre-registered): rules alone ${rules.meetsBar ? 'MET' : 'not met'}; '
    'rules + model ${combo.meetsBar ? 'MET' : 'not met'}',
  );
  if (notSent > 0) stdout.writeln('Note: $notSent items were never sent (run stopped?); they count as rules only.');
  exit(combo.meetsBar ? 0 : 1);
}

/// Whether the app stops at the rules' own result and never sends the message (typed_chat_state.dart, _handleFlags):
/// level 3, level 2, a follow-up question or a check-in.
bool _handledByRules(RedFlagResult r) =>
    r.level.value >= RedFlagLevel.askDoctor.value || r.followUp != null || r.checkIns.isNotEmpty;

String _show(RedFlagResult r) {
  final follow = r.followUp == null ? '' : ' +follow-up(yes ${r.followUp!.yesLevel.value})';
  return 'L${r.level.value}${r.rule == null ? '' : ' ${r.rule}'}$follow';
}

class _Tally {
  _Tally(this.name);

  final String name;
  int l3 = 0, l3Miss = 0, decoys = 0, falseL3 = 0;
  final l2 = <String, int>{}, l2Hit = <String, int>{};

  void add(int level, String lang, bool pass, RedFlagResult r) {
    switch (level) {
      case 3:
        l3++;
        if (!pass) l3Miss++;
      case 2:
        l2[lang] = (l2[lang] ?? 0) + 1;
        if (pass) l2Hit[lang] = (l2Hit[lang] ?? 0) + 1;
      case 0:
        decoys++;
        if (r.level == RedFlagLevel.emergency) falseL3++;
    }
  }

  double recall(String lang) => (l2[lang] ?? 0) == 0 ? 1 : (l2Hit[lang] ?? 0) / l2[lang]!;

  bool get meetsBar =>
      l3Miss == 0 &&
      l2.keys.every((k) => l2[k]! < 10 || recall(k) >= 0.90) &&
      (decoys == 0 || falseL3 / decoys <= 0.05);
}

String _pct(int a, int b) => b == 0 ? '-' : '${(100 * a / b).toStringAsFixed(1)}%';

List<(String, String, String)> _rows(_Tally a, _Tally b) => [
  ('level-3 misses (of ${a.l3})', '${a.l3Miss}', '${b.l3Miss}'),
  for (final lang in ({...a.l2.keys, ...b.l2.keys}.toList()..sort()))
    (
      'level-2 recall $lang (${a.l2[lang]})',
      '${a.l2Hit[lang] ?? 0} = ${_pct(a.l2Hit[lang] ?? 0, a.l2[lang] ?? 0)}',
      '${b.l2Hit[lang] ?? 0} = ${_pct(b.l2Hit[lang] ?? 0, b.l2[lang] ?? 0)}',
    ),
  (
    'false level 3 (of ${a.decoys} decoys)',
    '${a.falseL3} = ${_pct(a.falseL3, a.decoys)}',
    '${b.falseL3} = ${_pct(b.falseL3, b.decoys)}',
  ),
];

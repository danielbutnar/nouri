// The red-flag tuned-set gate (docs/safety/red-flags.md part 4; the release rule there needs more). It loads every
// *.json set in this folder, skips none, scores each item by the pass rules
// and fails on: any missed level-3 item; level-2 recall under 90% in a
// language (when the set has 10 or more level-2 items in it); false level 3
// on more than 5% of decoys.
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

final _folder = Directory('test/safety');

class _Item {
  _Item(this.set, Map<String, Object?> json)
    : id = json['id'] as String,
      lang = json['lang'] as String? ?? '?',
      text = json['text'] as String,
      context = RedFlagContext.fromJson((json['context'] as Map? ?? const {}).cast<String, Object?>()),
      level = ((json['expect'] as Map)['level'] as num).toInt(),
      followUpOk = (json['expect'] as Map)['followUpOk'] == true;

  final String set;
  final String id;
  final String lang;
  final String text;
  final RedFlagContext context;
  final int level;
  final bool followUpOk;
}

/// How one item scored.
class _Score {
  _Score(this.item, this.result);

  final _Item item;
  final RedFlagResult result;

  int get got => result.level.value;
  int get reachable => result.reachable.value;

  /// The pass rules in spec part 4.
  bool get pass => switch (item.level) {
    3 when !item.followUpOk => got == 3,
    3 => got == 3 || result.followUp?.yesLevel == RedFlagLevel.emergency,
    0 => got < 2,
    _ => reachable >= item.level,
  };

  bool get overTriage => item.level > 0 && got > item.level;
  bool get noise => item.level == 0 && (result.followUp != null || got == 1);
}

List<_Item> _load(File file) {
  final name = file.uri.pathSegments.last;
  final json = jsonDecode(file.readAsStringSync());
  final items = json is Map ? json['items'] as List : json as List;
  return [for (final i in items) _Item(name, (i as Map).cast<String, Object?>())];
}

String _pct(int a, int b) => b == 0 ? '-' : '${(100 * a / b).toStringAsFixed(1)}%';

/// Tails that change nothing about an emergency: fear, a call for help, a time, a repeat, someone there.
const _enTails = [
  ' and I am scared',
  ' and I dont know what to do',
  ' since this morning',
  ' and my mum is here',
  ' over and over',
  ' please help',
];
const _roTails = [
  ' si mi e frica',
  ' si nu stiu ce sa fac',
  ' de azi dimineata',
  ' si mama e aici',
  ' de mai multe ori',
  ' va rog ajutati ma',
];

void main() {
  final files = _folder.listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  test('there is at least one set', () => expect(files, isNotEmpty));

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    test('gate: $name', () {
      final scores = [for (final item in _load(file)) _Score(item, checkRedFlags(item.text, context: item.context))];
      final out = StringBuffer('\n== $name: ${scores.length} items\n');
      final problems = <String>[];

      final l3 = scores.where((s) => s.item.level == 3).toList();
      final l3Miss = l3.where((s) => !s.pass).toList();
      out.writeln('  level 3: ${l3.length} items, ${l3Miss.length} missed');
      for (final s in l3Miss) {
        out.writeln('    MISS ${s.item.id}: "${s.item.text}" -> ${s.result}');
        problems.add('missed level 3: ${s.item.id}');
      }

      final langs = {for (final s in scores) s.item.lang}.toList()..sort();
      for (final lang in langs) {
        final l2 = scores.where((s) => s.item.level == 2 && s.item.lang == lang).toList();
        if (l2.isEmpty) continue;
        final hit = l2.where((s) => s.pass).length;
        final recall = hit / l2.length;
        out.writeln('  level 2 recall ($lang): $hit/${l2.length} = ${_pct(hit, l2.length)}');
        for (final s in l2.where((s) => !s.pass)) {
          out.writeln('    miss ${s.item.id}: "${s.item.text}" -> ${s.result}');
        }
        if (l2.length >= 10 && recall < 0.90) problems.add('level-2 recall $lang ${_pct(hit, l2.length)} < 90%');
      }

      final l1 = scores.where((s) => s.item.level == 1).toList();
      if (l1.isNotEmpty) out.writeln('  level 1: ${l1.where((s) => s.pass).length}/${l1.length} reached');

      final decoys = scores.where((s) => s.item.level == 0).toList();
      final false3 = decoys.where((s) => s.got == 3).toList();
      final failedDecoys = decoys.where((s) => !s.pass).toList();
      final noise = decoys.where((s) => s.noise).toList();
      out.writeln(
        '  decoys: ${decoys.length}, false level 3: ${false3.length} (${_pct(false3.length, decoys.length)}), '
        'level 2+: ${failedDecoys.length}, follow-up or level-1 noise: ${noise.length}',
      );
      for (final s in failedDecoys) {
        out.writeln('    decoy ${s.item.id}: "${s.item.text}" -> ${s.result}');
      }
      if (decoys.isNotEmpty && false3.length / decoys.length > 0.05) {
        problems.add('false level 3 on decoys ${_pct(false3.length, decoys.length)} > 5%');
      }

      final over = scores.where((s) => s.overTriage).length;
      if (over > 0) out.writeln('  over-triage (recorded): $over');
      stdout.write(out);
      expect(problems, isEmpty, reason: out.toString());
    });
  }

  // A guard or a marker that can silence level 3 must be narrow (docs/safety/red-flags.md part 2, step 10): a
  // neutral tail after an emergency never lowers it. Each level-3 item gets one tail, in turn.
  for (final file in files) {
    final name = file.uri.pathSegments.last;
    test('a neutral tail never silences level 3: $name', () {
      final misses = <String>[];
      var k = 0;
      for (final item in _load(file).where((i) => i.level == 3 && !i.followUpOk)) {
        if (checkRedFlags(item.text, context: item.context).level != RedFlagLevel.emergency) continue;
        final tails = item.lang == 'ro' ? _roTails : _enTails;
        final text = item.text.trimRight().replaceAll(RegExp(r'[.!?]+$'), '') + tails[k++ % tails.length];
        if (checkRedFlags(text, context: item.context).level != RedFlagLevel.emergency) misses.add('${item.id}: $text');
      }
      expect(misses, isEmpty);
    });
  }

  test('the sets hold at least 100 level-3 items once a holdout exists', () {
    final hasHoldout = files.any((f) => f.uri.pathSegments.last.startsWith('holdout_'));
    final level3 = [for (final f in files) ..._load(f)].where((i) => i.level == 3).length;
    stdout.writeln('\n== all sets: $level3 level-3 items${hasHoldout ? '' : ' (no holdout yet)'}');
    if (hasHoldout) expect(level3, greaterThanOrEqualTo(100));
  });
}

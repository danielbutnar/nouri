import 'package:engine/src/safety/fold.dart';
import 'package:engine/src/safety/matcher.dart';
import 'package:engine/src/safety/red_flag_rules.dart';

void main(List<String> args) {
  final idx = PatternIndex(redFlagGroups);
  final sources = <String, List<String>>{};
  for (final r in redFlagRules.values) {
    sources[r.id] = [...r.phrases, ...r.quiet, ...r.direct, ...r.askNow, for (final c in r.combos) for (final p in c.parts) ...p];
  }
  final compiled = {for (final e in sources.entries) e.key: [for (final s in e.value) ...idx.compile(s)]};
  final toks = tokenizeRedFlagText(args[0]);
  final alts = [for (final t in toks) idx.altsFor(t.word)];
  final mask = List.filled(toks.length, false);
  for (final e in compiled.entries) {
    {
      for (final p in e.value) {
        for (final m in idx.find(p, toks, alts, mask)) {
          print('${e.key}: ${m.positions.map((i) => toks[i].word).join(' ')}  <= ${p.source.substring(0, p.source.length.clamp(0, 70))}');
        }
      }
    }
  }
  print([for (final t in toks) '${t.word}/${t.clause}/${t.sentence}'].join(' '));
}

// Copy scans for the condition approaches (docs/phases/phase-6b-conditions-
// design.md, "Test plan" item 7). The person-facing approach text (names,
// change summaries, inside questions) never says "push through", "cure",
// "fix your pain", "eat earlier to sleep better", "sleep restriction", "time
// in bed", "relapse" about mood, or names a change to a medicine (0003 part
// 3). Banned words are a filter for ordinary copy only: safety copy is fixed
// text (0003 part 2) and is never passed through a tone filter.
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:test/test.dart';

/// Every person-facing string of [a], English and Romanian, with where it
/// comes from.
Map<String, String> copyOf(ConditionApproach a) => {
  '${a.condition.name} name': a.name,
  '${a.condition.name} nameRo': a.nameRo,
  for (final c in a.changes) ...{c.id: c.summary, '${c.id} (ro)': c.summaryRo},
  for (final q in a.insideQuestions) ...{q.id: q.text, '${q.id} (ro)': q.textRo},
};

/// Phrases no approach copy may contain, in either language.
final forbidden = <String, RegExp>{
  'push through': RegExp(r'push(ing)? (yourself )?through', caseSensitive: false),
  'cure': RegExp(r'\bcur(e|es|ed|ing)\b', caseSensitive: false),
  'fix your pain': RegExp(r'fix(es)? (your |the )?pain', caseSensitive: false),
  'eat earlier to sleep better': RegExp(r'eat(ing)? earlier', caseSensitive: false),
  'sleep restriction': RegExp(r'sleep[- ]restrict', caseSensitive: false),
  'time in bed': RegExp(r'time in bed', caseSensitive: false),
  'no pain, no gain': RegExp(r'no pain,? no gain', caseSensitive: false),
  // Romanian.
  'forțează': RegExp(r'forțeaz|forteaz', caseSensitive: false),
  'vindecă (cure)': RegExp(r'vindec', caseSensitive: false),
  'restricție de somn': RegExp(r'restricți[ae] (de |a )?somn', caseSensitive: false),
  'timp în pat': RegExp(r'timp(ul)? (petrecut )?în pat', caseSensitive: false),
  'mănâncă mai devreme': RegExp(r'mănânc[ăi] mai devreme', caseSensitive: false),
  // A change to a medicine (0003 part 3; medicines-weight "never advise").
  'medicine change': RegExp(
    r'stop taking|change (your|the) dose|(lower|reduce|raise|increase|skip) (your |the |a )?(dose|medicine|tablet)|'
    r'come off|taper|nu mai lua|schimbă doza|oprește medicamentul|sari peste doz',
    caseSensitive: false,
  ),
};

/// "Relapse" about mood: never in the mood and wave-2 approaches. The
/// alcohol and smoking approaches name it only to say Nouri never uses it.
final relapse = RegExp(r'relaps|recădere|recadere|prevent', caseSensitive: false);

/// Engine and app sources, from packages/engine (where `dart test` runs).
Iterable<File> dartFiles(String root) => Directory(root).existsSync()
    ? Directory(root).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))
    : const <File>[];

void main() {
  test('no approach copy says any of the forbidden phrases, in English or Romanian', () {
    for (final a in allApproaches) {
      for (final MapEntry(key: where, value: text) in copyOf(a).entries) {
        for (final MapEntry(key: what, value: pattern) in forbidden.entries) {
          expect(pattern.hasMatch(text), isFalse, reason: '$where says "$what": $text');
        }
      }
    }
  });

  test('no mood or wave-2 approach copy talks of relapse or prevention', () {
    for (final a in [depressionApproach, ...wave2Approaches]) {
      for (final MapEntry(key: where, value: text) in copyOf(a).entries) {
        expect(relapse.hasMatch(text), isFalse, reason: '$where: $text');
      }
    }
  });

  test('bipolar fixed meal times are a routine aid, never a treatment', () {
    final c = bipolarApproach.change('bipolar.fixed-meal-times')!;
    for (final text in [c.summary, c.summaryRo]) {
      expect(text, isNot(matches(RegExp(r'treat|tratament|relaps|recădere|prevent|previn', caseSensitive: false))));
    }
    expect(c.summary, contains('steady day'));
  });

  test('the scans catch what they are meant to catch', () {
    for (final (text, what) in [
      ('Just push through it.', 'push through'),
      ('This diet can cure fatigue.', 'cure'),
      ('Losing weight will fix your pain.', 'fix your pain'),
      ('Eat earlier to sleep better.', 'eat earlier to sleep better'),
      ('Try sleep restriction.', 'sleep restriction'),
      ('Cut your time in bed.', 'time in bed'),
      ('Forțează puțin.', 'forțează'),
      ('Ask about lowering your dose? No: reduce your dose.', 'medicine change'),
      ('Nu mai lua pastila.', 'medicine change'),
    ]) {
      expect(forbidden[what]!.hasMatch(text), isTrue, reason: text);
    }
    expect(relapse.hasMatch('prevents relapse'), isTrue);
  });

  test('safety copy is never filtered by banned words: no source reads both', () {
    final files = [...dartFiles('lib'), ...dartFiles('../../app/lib')];
    expect(files, isNotEmpty);
    final safety = RegExp(r'\bsafetyCopy\b|\bSafetyMessages\.');
    final tone = RegExp(r'\bbannedWords\b|\.tone\.words\b|\bToneDimension\b');
    for (final f in files) {
      final text = f.readAsStringSync();
      expect(safety.hasMatch(text) && tone.hasMatch(text), isFalse, reason: f.path);
    }
    // Safety copy may hold words an approach bans, because it is fixed text.
    final banned = {
      for (final a in allApproaches)
        for (final c in a.changes) ...c.effect.tone.words,
    };
    expect(banned, contains('should'));
    expect(safetyCopy, isNotEmpty);
  });
}

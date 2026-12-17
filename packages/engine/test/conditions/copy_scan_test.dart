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

  test('no approach but chronic pain or ME/CFS suggests movement: the ME/CFS ban covers every source', () {
    // pain-fatigue.md "Pace, don't push" rule 1: the ban also switches off
    // movement nudges other approaches add (depression's, by name). Every
    // adapts line shows beside the ME/CFS approach when both are on, so no
    // other approach's copy may suggest moving (phase 6b B review fix:
    // depression's low-period line said "a short walk outside").
    final movement = RegExp(
      r'\bwalk|\bjog|\bexercis|\bworkout|\bgym\b|\bmove more\b|\bstep (goal|count)|\bsteps a day|'
      r'plimb|exerci[tț]|alerga|sală de sport|mișcă-te|mai multă mișcare',
      caseSensitive: false,
    );
    expect(movement.hasMatch('one small step like a short walk outside'), isTrue);
    expect(movement.hasMatch('o plimbare scurtă afară'), isTrue);
    expect(movement.hasMatch('respectate ca o alergie'), isFalse);
    for (final a in allApproaches.where((a) => a.condition != Condition.chronicPainOrMeCfs)) {
      for (final MapEntry(key: where, value: text) in copyOf(a).entries) {
        expect(movement.hasMatch(text), isFalse, reason: '$where: $text');
      }
    }
  });

  test('only an "up to 3" change, applied on the person\'s own yes, speaks of more than one reminder', () {
    // No approach raises engagement by default (0003 part 2.3): a line that
    // shows while the count is 1 never promises "a few" reminders (phase 6b
    // B review fix: memory.fixed-reminders said "A few reminders").
    final several = RegExp(
      r'\b(a few|several|some|multiple|more) (meal )?reminders|\bup to \d+ (meal )?reminders|'
      r'câteva mementouri|mai multe mementouri|până la \d+ mementouri',
      caseSensitive: false,
    );
    expect(several.hasMatch('A few reminders at fixed times'), isTrue);
    final allowed = {'adhd.up-to-three', 'memory.up-to-three'};
    for (final a in allApproaches) {
      for (final c in a.changes) {
        if (allowed.contains(c.id)) {
          // Applies only on an explicit yes.
          expect(c.appliesTo(InsideAnswers.none, DateTime.utc(2026, 12, 16)), isFalse, reason: c.id);
          continue;
        }
        for (final text in [c.summary, c.summaryRo]) {
          expect(several.hasMatch(text), isFalse, reason: '${c.id}: $text');
        }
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

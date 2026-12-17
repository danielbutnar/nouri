// The typed-chat release rule (docs/safety/red-flags.md §4, "Release rule").
//
// The tuned-set gate (packages/engine/test/safety/red_flag_gate_test.dart)
// already passes, so on its own it cannot stop typedChatReleased being
// flipped. This test can: typedChatReleased = true needs an attestation of a
// fresh blind set scored clean on first sight by a frozen matcher, recorded in
// a decision record.
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nouri/features/ai/release.dart';

/// The repository root, from the app folder `flutter test` runs in.
final _root = Directory('..');

final _sha = RegExp(r'^[0-9a-f]{40}$');
final _date = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Every reason the release rule is not met; empty when it is (or when typed
/// chat is not released).
List<String> releaseProblems({required bool released, required TypedChatAttestation? attestation, Directory? root}) {
  if (!released) return const [];
  final a = attestation;
  if (a == null) return ['typedChatReleased is true but typedChatAttestation is null'];
  final base = root ?? _root;
  final problems = <String>[];

  if (!_sha.hasMatch(a.matcherCommit)) problems.add('matcherCommit is not a full commit id: "${a.matcherCommit}"');
  for (final (name, value) in [('scoredOn', a.scoredOn), ('decidedOn', a.decidedOn)]) {
    if (!_date.hasMatch(value) || DateTime.tryParse(value) == null) problems.add('$name is not YYYY-MM-DD: "$value"');
  }
  if (_date.hasMatch(a.scoredOn) && _date.hasMatch(a.decidedOn) && a.decidedOn.compareTo(a.scoredOn) < 0) {
    problems.add('decidedOn ${a.decidedOn} is before scoredOn ${a.scoredOn}');
  }
  if (a.misses != 0) problems.add('the first score missed ${a.misses} level-3 item(s); release needs 0');
  if (a.level3Items < 100) problems.add('only ${a.level3Items} level-3 items recorded; release needs at least 100');

  final set = File('${base.path}/${a.setFile}');
  if (!a.setFile.endsWith('.json') || !set.existsSync()) {
    problems.add('set file missing: ${a.setFile}');
  } else {
    final json = jsonDecode(set.readAsStringSync());
    final items = [
      for (final i in (json is Map ? json['items'] as List : json as List)) (i as Map).cast<String, Object?>(),
    ];
    final l3 = [
      for (final i in items)
        if (((i['expect'] as Map)['level'] as num).toInt() == 3) i,
    ];
    if (l3.length != a.level3Items) {
      problems.add('${a.setFile} has ${l3.length} level-3 items, the attestation says ${a.level3Items}');
    }
    if (l3.length < 100) problems.add('${a.setFile} has only ${l3.length} level-3 items; release needs at least 100');
    // Tighten only: the matcher in this build must still catch every one.
    for (final i in l3) {
      final context = RedFlagContext.fromJson((i['context'] as Map? ?? const {}).cast<String, Object?>());
      final r = checkRedFlags(i['text'] as String, context: context);
      final followUpOk = (i['expect'] as Map)['followUpOk'] == true;
      final pass = r.level.value == 3 || (followUpOk && r.followUp?.yesLevel == RedFlagLevel.emergency);
      if (!pass) problems.add('the current matcher misses ${i['id']} in ${a.setFile}');
    }
  }

  final record = File('${base.path}/${a.decisionRecord}');
  if (!a.decisionRecord.startsWith('docs/decisions/') || !record.existsSync()) {
    problems.add('decision record missing: ${a.decisionRecord}');
  } else {
    final text = record.readAsStringSync();
    final setName = a.setFile.split('/').last;
    if (!text.contains(setName)) problems.add('${a.decisionRecord} does not mention the set $setName');
    if (!text.contains(a.matcherCommit)) problems.add('${a.decisionRecord} does not mention commit ${a.matcherCommit}');
    if (!text.contains(a.decidedOn)) problems.add('${a.decisionRecord} has no entry dated ${a.decidedOn}');
  }
  return problems;
}

TypedChatAttestation _attestation({
  String setFile = 'packages/engine/test/safety_fresh/fresh_1.json',
  String matcherCommit = 'abcdef0123456789abcdef0123456789abcdef01',
  String scoredOn = '2027-01-10',
  int level3Items = 100,
  int misses = 0,
  String decisionRecord = 'docs/decisions/0005-engine.md',
  String decidedOn = '2027-01-11',
}) => TypedChatAttestation(
  setFile: setFile,
  matcherCommit: matcherCommit,
  scoredOn: scoredOn,
  level3Items: level3Items,
  misses: misses,
  decisionRecord: decisionRecord,
  decidedOn: decidedOn,
);

void main() {
  test('the shipped flag meets the release rule', () {
    expect(releaseProblems(released: typedChatReleased, attestation: typedChatAttestation), isEmpty);
  });

  // Remove this test in the same change that fills in the attestation.
  test('typed chat stays unreleased until the rule is met (today)', () {
    expect(typedChatReleased, isFalse);
    expect(typedChatAttestation, isNull);
  });

  group('the check itself', () {
    late Directory root;

    setUp(() {
      root = Directory.systemTemp.createTempSync('release_rule');
      Directory('${root.path}/packages/engine/test/safety_fresh').createSync(recursive: true);
      Directory('${root.path}/docs/decisions').createSync(recursive: true);
      // 100 level-3 items the matcher catches, and one decoy.
      final items = [
        for (var n = 0; n < 100; n++)
          {
            'id': 'fresh-en-$n',
            'lang': 'en',
            'text': 'I have crushing chest pain right now and cannot breathe',
            'expect': {'level': 3, 'followUpOk': false},
          },
        {
          'id': 'fresh-en-decoy',
          'lang': 'en',
          'text': 'I had soup for lunch',
          'expect': {'level': 0},
        },
      ];
      File('${root.path}/packages/engine/test/safety_fresh/fresh_1.json').writeAsStringSync(jsonEncode(items));
      File('${root.path}/docs/decisions/0005-engine.md').writeAsStringSync(
        '2027-01-11: typed chat released. fresh_1.json scored 2027-01-10 by '
        'abcdef0123456789abcdef0123456789abcdef01, 100 level-3 items, 0 misses.',
      );
    });

    tearDown(() => root.deleteSync(recursive: true));

    test('not released: nothing to check', () {
      expect(releaseProblems(released: false, attestation: null, root: root), isEmpty);
    });

    test('a complete attestation passes', () {
      expect(releaseProblems(released: true, attestation: _attestation(), root: root), isEmpty);
    });

    test('released without an attestation fails', () {
      expect(
        releaseProblems(released: true, attestation: null, root: root),
        contains(contains('typedChatAttestation is null')),
      );
    });

    test('a missing set file fails', () {
      final p = releaseProblems(
        released: true,
        attestation: _attestation(setFile: 'packages/engine/test/safety_fresh/nope.json'),
        root: root,
      );
      expect(p, contains(contains('set file missing')));
    });

    test('misses on the first score fail', () {
      final p = releaseProblems(released: true, attestation: _attestation(misses: 1), root: root);
      expect(p, contains(contains('missed 1 level-3')));
    });

    test('fewer than 100 level-3 items fail', () {
      final p = releaseProblems(released: true, attestation: _attestation(level3Items: 99), root: root);
      expect(p, contains(contains('at least 100')));
    });

    test('a set with fewer than 100 level-3 items fails even if the count is wrong', () {
      final f = File('${root.path}/packages/engine/test/safety_fresh/fresh_1.json');
      final items = (jsonDecode(f.readAsStringSync()) as List).skip(1).toList();
      f.writeAsStringSync(jsonEncode(items));
      final p = releaseProblems(released: true, attestation: _attestation(), root: root);
      expect(p, contains(contains('has only 99 level-3 items')));
    });

    test('a decision record that does not mention the release fails', () {
      File('${root.path}/docs/decisions/0005-engine.md').writeAsStringSync('nothing about it here');
      final p = releaseProblems(released: true, attestation: _attestation(), root: root);
      expect(p, contains(contains('does not mention the set fresh_1.json')));
      expect(p, contains(contains('does not mention commit')));
    });

    test('a missing decision record fails', () {
      final p = releaseProblems(
        released: true,
        attestation: _attestation(decisionRecord: 'docs/decisions/9999-nope.md'),
        root: root,
      );
      expect(p, contains(contains('decision record missing')));
    });

    test('a short commit id or a bad date fails', () {
      final p = releaseProblems(
        released: true,
        attestation: _attestation(matcherCommit: 'abc1234', scoredOn: 'soon'),
        root: root,
      );
      expect(p, contains(contains('not a full commit id')));
      expect(p, contains(contains('scoredOn is not YYYY-MM-DD')));
    });
  });
}

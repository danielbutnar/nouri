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

/// Where the red-flag matcher lives: it must not change between the set's
/// commit and the scoring commit (red-flags.md §4 step 2).
const matcherPath = 'packages/engine/lib/src/safety';

/// Where fresh blind sets are committed before they are scored (§4 step 1).
const freshSetFolder = 'packages/engine/test/safety_fresh/';

/// Each language needs at least this many level-3 items in the set.
const minPerLanguage = 30;

/// `git -C [base] [args]`: (exit code, trimmed output). Exit code -1 when
/// git cannot run; every check then fails closed.
(int, String) _git(Directory base, List<String> args) {
  try {
    final r = Process.runSync('git', ['-C', base.path, ...args]);
    return (r.exitCode, '${r.stdout}'.trim());
  } on ProcessException {
    return (-1, '');
  }
}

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
  if (!a.setFile.startsWith(freshSetFolder)) problems.add('${a.setFile} is not under $freshSetFolder');
  if (!a.setFile.endsWith('.json') || !set.existsSync()) {
    problems.add('set file missing: ${a.setFile}');
  } else {
    problems.addAll(_gitProblems(base, a));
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
    // Romanian and English, each item its own (red-flags.md §4 step 1).
    for (final lang in ['ro', 'en']) {
      final n = l3.where((i) => i['lang'] == lang).length;
      if (n < minPerLanguage) {
        problems.add('${a.setFile} has $n level-3 items in "$lang"; release needs at least $minPerLanguage');
      }
    }
    final seen = <String>{};
    for (final i in l3) {
      final text = '${i['text']}'.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ').trim();
      if (!seen.add(text)) problems.add('${a.setFile} repeats a level-3 item (${i['id']})');
    }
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

/// The checks against git (red-flags.md §4 steps 1 and 2): the commit is
/// real, the set was committed in a strict ancestor of the scoring commit
/// (never the scoring commit itself), has not changed since, and the matcher
/// at the scoring commit is the matcher from before the set was added: the
/// same in every parent of the set's commit, so a matcher tuned in the very
/// commit that adds the set is caught (round-3 review, H).
///
/// Commit dates are not checked: they are whatever the committer set. A
/// squash merge does not pass these checks either: it makes a new commit
/// for the set that the scoring commit on the phase branch does not descend
/// from, so the check fails closed. Score and attest on a commit that is
/// reachable from the integration branch after a real merge. These checks
/// need the full history (CI checks out with fetch-depth: 0).
List<String> _gitProblems(Directory base, TypedChatAttestation a) {
  final problems = <String>[];
  if (!_sha.hasMatch(a.matcherCommit)) return problems;
  final (commitCode, _) = _git(base, ['cat-file', '-e', '${a.matcherCommit}^{commit}']);
  if (commitCode != 0) return ['matcherCommit ${a.matcherCommit} is not a commit in this repository'];
  final (logCode, added) = _git(base, ['log', '--diff-filter=A', '--format=%H', '--', a.setFile]);
  final lines = added.split('\n').where((l) => l.trim().isNotEmpty).toList();
  if (logCode != 0 || lines.isEmpty) return ['${a.setFile} is not committed in git'];
  // The first commit that added it (git log lists newest first).
  final setCommit = lines.last.trim();
  final (ancestorCode, _) = _git(base, ['merge-base', '--is-ancestor', setCommit, a.matcherCommit]);
  if (ancestorCode != 0 || setCommit == a.matcherCommit.toLowerCase()) {
    problems.add('${a.setFile} was not committed before the scoring commit ${a.matcherCommit}');
  }
  // The matcher before the set: in each parent of the set's commit.
  final (parentsCode, parentsOut) = _git(base, ['rev-list', '--parents', '-n', '1', setCommit]);
  final parents = parentsOut.trim().split(RegExp(r'\s+')).skip(1).toList();
  if (parentsCode != 0 || parents.isEmpty) {
    problems.add('the set\'s commit $setCommit has no parent to compare the matcher with');
  }
  for (final parent in parents) {
    final (matcherCode, _) = _git(base, ['diff', '--quiet', parent, a.matcherCommit, '--', matcherPath]);
    if (matcherCode != 0) {
      problems.add(
        'the matcher ($matcherPath) changed between the commit before the set ($parent) and ${a.matcherCommit}',
      );
    }
  }
  final (setCode, _) = _git(base, ['diff', '--quiet', setCommit, 'HEAD', '--', a.setFile]);
  final (dirtyCode, _) = _git(base, ['diff', '--quiet', 'HEAD', '--', a.setFile]);
  if (setCode != 0 || dirtyCode != 0) problems.add('${a.setFile} changed after it was committed');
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
    late String scoring;

    void git(List<String> args, {String date = '2027-01-05T10:00:00'}) {
      final r = Process.runSync(
        'git',
        [
          '-C',
          root.path,
          '-c',
          'user.name=test',
          '-c',
          'user.email=test@example.invalid',
          '-c',
          'commit.gpgsign=false',
          ...args,
        ],
        environment: {'GIT_AUTHOR_DATE': date, 'GIT_COMMITTER_DATE': date},
      );
      expect(r.exitCode, 0, reason: '${r.stderr}');
    }

    String head() => '${Process.runSync('git', ['-C', root.path, 'rev-parse', 'HEAD']).stdout}'.trim();

    TypedChatAttestation attestation({
      String setFile = 'packages/engine/test/safety_fresh/fresh_1.json',
      String? matcherCommit,
      String scoredOn = '2027-01-10',
      int level3Items = 100,
      int misses = 0,
      String decisionRecord = 'docs/decisions/0005-engine.md',
    }) => _attestation(
      setFile: setFile,
      matcherCommit: matcherCommit ?? scoring,
      scoredOn: scoredOn,
      level3Items: level3Items,
      misses: misses,
      decisionRecord: decisionRecord,
    );

    void writeSet(List<Map<String, Object?>> items) =>
        File('${root.path}/packages/engine/test/safety_fresh/fresh_1.json').writeAsStringSync(jsonEncode(items));

    List<Map<String, Object?>> freshItems() => [
      // 50 English and 50 Romanian level-3 items the matcher catches, each its own, and one decoy.
      for (var n = 0; n < 50; n++)
        {
          'id': 'fresh-en-$n',
          'lang': 'en',
          'text': 'I have crushing chest pain right now and cannot breathe, case $n',
          'expect': {'level': 3, 'followUpOk': false},
        },
      for (var n = 0; n < 50; n++)
        {
          'id': 'fresh-ro-$n',
          'lang': 'ro',
          'text': 'Am o durere puternică în piept și nu pot respira, cazul $n',
          'expect': {'level': 3, 'followUpOk': false},
        },
      {
        'id': 'fresh-en-decoy',
        'lang': 'en',
        'text': 'I had soup for lunch',
        'expect': {'level': 0},
      },
    ];

    setUp(() {
      root = Directory.systemTemp.createTempSync('release_rule');
      Directory('${root.path}/$matcherPath').createSync(recursive: true);
      Directory('${root.path}/packages/engine/test/safety_fresh').createSync(recursive: true);
      Directory('${root.path}/docs/decisions').createSync(recursive: true);
      git(['init', '-q']);
      File('${root.path}/$matcherPath/red_flags.dart').writeAsStringSync('// the matcher');
      git(['add', '.']);
      git(['commit', '-q', '-m', 'matcher'], date: '2027-01-01T10:00:00');
      // Step 1: the set is committed before it is scored.
      writeSet(freshItems());
      git(['add', '.']);
      git(['commit', '-q', '-m', 'fresh set'], date: '2027-01-05T10:00:00');
      // Step 2: scored at a later commit, the matcher unchanged.
      File('${root.path}/notes.txt').writeAsStringSync('scored');
      git(['add', '.']);
      git(['commit', '-q', '-m', 'score'], date: '2027-01-10T10:00:00');
      scoring = head();
      File('${root.path}/docs/decisions/0005-engine.md').writeAsStringSync(
        '2027-01-11: typed chat released. fresh_1.json scored 2027-01-10 by $scoring, 100 level-3 items, 0 misses.',
      );
    });

    tearDown(() => root.deleteSync(recursive: true));

    test('not released: nothing to check', () {
      expect(releaseProblems(released: false, attestation: null, root: root), isEmpty);
    });

    test('a complete attestation passes', () {
      expect(releaseProblems(released: true, attestation: attestation(), root: root), isEmpty);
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
        attestation: attestation(setFile: 'packages/engine/test/safety_fresh/nope.json'),
        root: root,
      );
      expect(p, contains(contains('set file missing')));
    });

    test('misses on the first score fail', () {
      final p = releaseProblems(released: true, attestation: attestation(misses: 1), root: root);
      expect(p, contains(contains('missed 1 level-3')));
    });

    test('fewer than 100 level-3 items fail', () {
      final p = releaseProblems(released: true, attestation: attestation(level3Items: 99), root: root);
      expect(p, contains(contains('at least 100')));
    });

    test('a set with fewer than 100 level-3 items fails even if the count is wrong', () {
      final f = File('${root.path}/packages/engine/test/safety_fresh/fresh_1.json');
      final items = (jsonDecode(f.readAsStringSync()) as List).skip(1).toList();
      f.writeAsStringSync(jsonEncode(items));
      final p = releaseProblems(released: true, attestation: attestation(), root: root);
      expect(p, contains(contains('has only 99 level-3 items')));
    });

    test('a decision record that does not mention the release fails', () {
      File('${root.path}/docs/decisions/0005-engine.md').writeAsStringSync('nothing about it here');
      final p = releaseProblems(released: true, attestation: attestation(), root: root);
      expect(p, contains(contains('does not mention the set fresh_1.json')));
      expect(p, contains(contains('does not mention commit')));
    });

    test('a missing decision record fails', () {
      final p = releaseProblems(
        released: true,
        attestation: attestation(decisionRecord: 'docs/decisions/9999-nope.md'),
        root: root,
      );
      expect(p, contains(contains('decision record missing')));
    });

    test('a short commit id or a bad date fails', () {
      final p = releaseProblems(
        released: true,
        attestation: attestation(matcherCommit: 'abc1234', scoredOn: 'soon'),
        root: root,
      );
      expect(p, contains(contains('not a full commit id')));
      expect(p, contains(contains('scoredOn is not YYYY-MM-DD')));
    });

    // Review round 2: the attestation is checked against git, not only
    // against itself (red-flags.md §4 steps 1 and 2).
    test('a made-up commit fails', () {
      final p = releaseProblems(
        released: true,
        attestation: attestation(matcherCommit: '0' * 40),
        root: root,
      );
      expect(p, contains(contains('is not a commit in this repository')));
    });

    test('a set that is not committed fails', () {
      File('${root.path}/packages/engine/test/safety_fresh/fresh_2.json').writeAsStringSync(jsonEncode(freshItems()));
      final p = releaseProblems(
        released: true,
        attestation: attestation(setFile: 'packages/engine/test/safety_fresh/fresh_2.json'),
        root: root,
      );
      expect(p, contains(contains('is not committed in git')));
    });

    test('a set committed after the scoring commit fails', () {
      File('${root.path}/packages/engine/test/safety_fresh/fresh_2.json').writeAsStringSync(jsonEncode(freshItems()));
      File('${root.path}/docs/decisions/0005-engine.md')
          .writeAsStringSync('2027-01-11: fresh_2.json scored 2027-01-10 by $scoring.');
      git(['add', '.']);
      git(['commit', '-q', '-m', 'late set'], date: '2027-01-12T10:00:00');
      final p = releaseProblems(
        released: true,
        attestation: attestation(setFile: 'packages/engine/test/safety_fresh/fresh_2.json'),
        root: root,
      );
      expect(p, contains(contains('was not committed before the scoring commit')));
    });

    // Review round 3: commit dates are not checked (the committer sets them),
    // so a set whose commit date is after scoredOn still passes when the git
    // order holds. A squash merge is not covered: it fails closed.
    test('a set whose commit date moved after scoredOn still passes when it is an ancestor', () {
      File('${root.path}/packages/engine/test/safety_fresh/fresh_2.json').writeAsStringSync(jsonEncode(freshItems()));
      git(['add', '.']);
      git(['commit', '-q', '-m', 'set, rebased'], date: '2027-02-01T10:00:00');
      File('${root.path}/notes.txt').writeAsStringSync('scored again');
      git(['add', '.']);
      git(['commit', '-q', '-m', 'score, rebased'], date: '2027-02-01T11:00:00');
      final rebased = head();
      File('${root.path}/docs/decisions/0005-engine.md').writeAsStringSync(
        '2027-01-11: typed chat released. fresh_2.json scored 2027-01-10 by $rebased, 100 level-3 items, 0 misses.',
      );
      final p = releaseProblems(
        released: true,
        attestation: attestation(setFile: 'packages/engine/test/safety_fresh/fresh_2.json', matcherCommit: rebased),
        root: root,
      );
      expect(p, isEmpty);
    });

    test('a matcher changed between the set\'s commit and the score fails', () {
      File('${root.path}/$matcherPath/red_flags.dart').writeAsStringSync('// tuned on the fresh set');
      git(['add', '.']);
      git(['commit', '-q', '-m', 'tune'], date: '2027-01-10T11:00:00');
      final p = releaseProblems(
        released: true,
        attestation: attestation(matcherCommit: head()),
        root: root,
      );
      expect(p, contains(contains('the matcher')));
    });

    // Round-3 review, H: the matcher tuned in the same commit that adds the
    // set, scored at that commit or a later one.
    group('a matcher tuned in the commit that adds the set fails', () {
      late String together;
      setUp(() {
        File('${root.path}/packages/engine/test/safety_fresh/fresh_2.json').writeAsStringSync(jsonEncode(freshItems()));
        File('${root.path}/$matcherPath/red_flags.dart').writeAsStringSync('// matcher v2, tuned on fresh_2');
        git(['add', '.']);
        git(['commit', '-q', '-m', 'set and tuned matcher'], date: '2027-01-12T10:00:00');
        together = head();
      });

      String record(String commit) {
        File('${root.path}/docs/decisions/0005-engine.md').writeAsStringSync(
          '2027-01-13: typed chat released. fresh_2.json scored 2027-01-13 by $commit, 100 level-3 items, 0 misses.',
        );
        return commit;
      }

      test('scored at that same commit', () {
        final p = releaseProblems(
          released: true,
          attestation: attestation(
            setFile: 'packages/engine/test/safety_fresh/fresh_2.json',
            matcherCommit: record(together),
          ),
          root: root,
        );
        expect(p, contains(contains('was not committed before the scoring commit')));
        expect(p, contains(contains('the matcher')));
      });

      test('scored at a later commit', () {
        File('${root.path}/notes.txt').writeAsStringSync('scored fresh_2');
        git(['add', '.']);
        git(['commit', '-q', '-m', 'score fresh_2'], date: '2027-01-13T10:00:00');
        final p = releaseProblems(
          released: true,
          attestation: attestation(
            setFile: 'packages/engine/test/safety_fresh/fresh_2.json',
            matcherCommit: record(head()),
          ),
          root: root,
        );
        expect(p, contains(contains('the matcher')));
      });
    });

    test('the set\'s own commit is never the scoring commit', () {
      File('${root.path}/packages/engine/test/safety_fresh/fresh_2.json').writeAsStringSync(jsonEncode(freshItems()));
      git(['add', '.']);
      git(['commit', '-q', '-m', 'set only'], date: '2027-01-12T10:00:00');
      final same = head();
      File('${root.path}/docs/decisions/0005-engine.md').writeAsStringSync(
        '2027-01-13: typed chat released. fresh_2.json scored 2027-01-13 by $same, 100 level-3 items, 0 misses.',
      );
      final p = releaseProblems(
        released: true,
        attestation: attestation(setFile: 'packages/engine/test/safety_fresh/fresh_2.json', matcherCommit: same),
        root: root,
      );
      expect(p, contains(contains('was not committed before the scoring commit')));
    });

    test('a set edited after its commit fails', () {
      final items = freshItems()..[0] = {...freshItems()[0], 'text': 'I have crushing chest pain, edited'};
      writeSet(items);
      final p = releaseProblems(released: true, attestation: attestation(), root: root);
      expect(p, contains(contains('changed after it was committed')));
    });

    test('100 copies of one English sentence fail', () {
      writeSet([
        for (var n = 0; n < 100; n++)
          {
            'id': 'same-$n',
            'lang': 'en',
            'text': 'I have crushing chest pain right now and cannot breathe',
            'expect': {'level': 3, 'followUpOk': false},
          },
      ]);
      git(['add', '.']);
      git(['commit', '-q', '-m', 'copies'], date: '2027-01-06T10:00:00');
      final p = releaseProblems(released: true, attestation: attestation(), root: root);
      expect(p, contains(contains('level-3 items in "ro"')));
      expect(p, contains(contains('repeats a level-3 item')));
    });
  });
}

// The durable private store (docs/data/private-store.md; review findings 3 to
// 5): tool/private_store.sh saves ~/.nouri/private to a private git remote,
// with its git data beside the folder (never inside it), seeds the guard
// state of the lost 2026-12-17 run, and only the collector machine may run
// the collector live. Run against a local bare remote in a temporary folder;
// every request is pointed at a dead proxy, so nothing can leave the machine.
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../tool/prices/src/collector.dart' show CollectExit, durableStoreProblem, storeMarkerName;

final _engine = Directory.current.path.endsWith('engine') ? '.' : 'packages/engine';
final _script = File('$_engine/../../tool/private_store.sh').absolute.path;

void main() {
  late Directory tmp;
  late String remote;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('nouri-store-');
    remote = '${tmp.path}/remote.git';
    final git = Process.runSync('git', ['init', '-q', '--bare', remote]);
    if (git.exitCode != 0) markTestSkipped('git is not available');
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  ProcessResult store(String home, List<String> args) => Process.runSync(
    'bash',
    [_script, ...args],
    environment: {
      'NOURI_HOME': '${tmp.path}/$home',
      // No request can leave: any HTTPS request goes to a closed local port.
      'HTTPS_PROXY': 'http://127.0.0.1:9',
      'https_proxy': 'http://127.0.0.1:9',
      'NO_PROXY': '',
      'no_proxy': '',
    },
    workingDirectory: tmp.path,
  );

  List<String> remoteFiles() =>
      (Process.runSync('git', ['--git-dir=$remote', 'ls-tree', '-r', '--name-only', 'main']).stdout as String)
          .trim()
          .split('\n');

  test('init saves the store to the remote, with its git data beside the folder, and seeds the lost run', () {
    final r = store('a', ['init', remote]);
    expect(r.exitCode, 0, reason: '${r.stdout}${r.stderr}');
    final root = '${tmp.path}/a/private';
    expect(Directory('$root/.git').existsSync() || File('$root/.git').existsSync(), isFalse);
    expect(Directory('${tmp.path}/a/private.git').existsSync(), isTrue);
    expect(remoteFiles(), containsAll([storeMarkerName, '.gitignore', 'prices/log/last-run.json']));
    final lastRun = jsonDecode(File('$root/prices/log/last-run.json').readAsStringSync()) as Map;
    expect(lastRun['date'], '2026-12-17', reason: 'the weekly guard counts the run whose state was lost');
    expect(r.stdout, contains('collector: not this machine'));
    // Not the collector: a live run is refused.
    expect(durableStoreProblem('$root/prices', collectorIdPath: '${tmp.path}/a/collector-id'), isNotNull);
  });

  test('init --collector makes this machine the one collector; other machines learn it and stay refused', () {
    expect(store('a', ['init', remote]).exitCode, 0);
    final c = store('daniel', ['init', remote, '--collector']);
    expect(c.exitCode, 0, reason: '${c.stdout}${c.stderr}');
    expect(c.stdout, contains('collector: this machine'));
    expect(
      durableStoreProblem('${tmp.path}/daniel/private/prices', collectorIdPath: '${tmp.path}/daniel/collector-id'),
      isNull,
    );
    expect(remoteFiles(), isNot(contains('collector-id')), reason: 'the id file stays outside the store');
    expect(store('a', ['pull']).exitCode, 0);
    expect(store('a', ['status']).stdout, contains('collector: not this machine'));
    expect(
      durableStoreProblem('${tmp.path}/a/private/prices', collectorIdPath: '${tmp.path}/a/collector-id'),
      contains('not the private store'),
    );
  });

  test('save commits and pushes what changed', () {
    expect(store('a', ['init', remote]).exitCode, 0);
    Directory('${tmp.path}/a/private/recipes/by-sa').createSync(recursive: true);
    File('${tmp.path}/a/private/recipes/by-sa/x.yaml').writeAsStringSync('id: x\n');
    Directory('${tmp.path}/a/private/prices/dry-run').createSync(recursive: true);
    File('${tmp.path}/a/private/prices/dry-run/2026-12-17.json').writeAsStringSync('{}');
    expect(store('a', ['save', 'recipes']).exitCode, 0);
    expect(remoteFiles(), contains('recipes/by-sa/x.yaml'));
    expect(remoteFiles(), isNot(contains('prices/dry-run/2026-12-17.json')), reason: 'dry runs are made up');
  });

  test('never the public repository, and never a store folder that is a git working tree', () {
    final public = store('a', ['init', 'https://github.com/danielbutnar/nouri.git']);
    expect(public.exitCode, isNot(0));
    expect(public.stderr, contains('public Nouri repository'));
    Directory('${tmp.path}/b/private/.git').createSync(recursive: true);
    final tree = store('b', ['init', remote]);
    expect(tree.exitCode, isNot(0));
    expect(tree.stderr, contains('must not be a git working tree'));
  });

  test('weekly on a machine that is not the collector: the collector refuses before any request', () {
    expect(store('a', ['init', remote]).exitCode, 0);
    final r = store('a', ['weekly', 'TESTOPOLIS']);
    expect(r.exitCode, CollectExit.noDurableStore, reason: '${r.stdout}${r.stderr}');
    expect(r.stdout, isNot(contains('GET ')));
    expect(r.stderr, contains('names no collector machine'));
  }, timeout: const Timeout(Duration(minutes: 3)));
}

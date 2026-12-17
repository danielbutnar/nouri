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

  ProcessResult store(String home, List<String> args, {Map<String, String> env = const {}}) => Process.runSync(
    'bash',
    [_script, ...args],
    environment: {
      ...env,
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

  test('the public repository under any letter case, and with a trailing slash, is refused before gh is asked', () {
    for (final url in [
      'https://github.com/DanielButnar/Nouri.git',
      'https://github.com/danielbutnar/NOURI',
      'https://github.com/danielbutnar/nouri.git/',
      'git@github.com:danielbutnar/nouri.git',
    ]) {
      final r = store('a', ['init', url]);
      expect(r.exitCode, isNot(0), reason: url);
      expect(r.stderr, contains('public Nouri repository'), reason: url);
    }
  });

  test('a local remote must be a bare repository without remotes (never a clone of Nouri)', () {
    // A working copy (for example a local clone of the public repository):
    // a push would land in a branch there, and its next push could publish it.
    final clone = '${tmp.path}/clone';
    Process.runSync('git', ['init', '-q', clone]);
    final working = store('a', ['init', clone]);
    expect(working.exitCode, isNot(0));
    expect(working.stderr, contains('must be a bare repository'));
    final mirror = '${tmp.path}/mirror.git';
    Process.runSync('git', ['init', '-q', '--bare', mirror]);
    Process.runSync('git', [
      '--git-dir=$mirror',
      'remote',
      'add',
      'origin',
      'https://github.com/danielbutnar/nouri.git',
    ]);
    final onward = store('b', ['init', 'file://$mirror']);
    expect(onward.exitCode, isNot(0));
    expect(onward.stderr, contains('no remotes of its own'));
    expect(Directory('${tmp.path}/b/private/prices').existsSync(), isFalse, reason: 'refused before anything');
  });

  test('a second machine cannot take the collector role silently', () {
    expect(store('daniel', ['init', remote, '--collector']).exitCode, 0);
    final danielId = File('${tmp.path}/daniel/collector-id').readAsStringSync();
    final session = store('session', ['init', remote, '--collector']);
    expect(session.exitCode, isNot(0));
    expect(session.stderr, contains('already has another collector machine'));
    expect(File('${tmp.path}/session/collector-id').existsSync(), isFalse);
    expect(store('daniel', ['pull']).exitCode, 0);
    expect(store('daniel', ['status']).stdout, contains('collector: this machine'));
    // The collector itself may run init again.
    expect(store('daniel', ['init', remote, '--collector']).exitCode, 0);
    expect(File('${tmp.path}/daniel/collector-id').readAsStringSync(), danielId);
    // Only an explicit take-over moves the role (the old machine is gone).
    final moved = store('newmac', ['init', remote, '--collector', '--take-over']);
    expect(moved.exitCode, 0, reason: '${moved.stdout}${moved.stderr}');
    expect(moved.stdout, contains('collector: this machine'));
    expect(store('daniel', ['pull']).exitCode, 0);
    expect(store('daniel', ['status']).stdout, contains('collector: not this machine'));
    expect(store('x', ['init', remote, '--take-over']).exitCode, isNot(0), reason: '--take-over needs --collector');
  });

  test('weekly on a machine that is not the collector: the collector refuses before any request', () {
    expect(store('a', ['init', remote]).exitCode, 0);
    final r = store('a', ['weekly', 'TESTOPOLIS']);
    expect(r.exitCode, CollectExit.noDurableStore, reason: '${r.stdout}${r.stderr}');
    expect(r.stdout, isNot(contains('GET ')));
    expect(r.stderr, contains('names no collector machine'));
  }, timeout: const Timeout(Duration(minutes: 3)));

  // Review finding 6: git pushes to remote.origin.pushurl and through
  // insteadOf/pushInsteadOf rewrites, so the fetch URL alone proved nothing.
  group('a push goes only to the checked remote', () {
    String gitdir(String home) => '${tmp.path}/$home/private.git';
    void config(String home, List<String> args) =>
        expect(Process.runSync('git', ['--git-dir=${gitdir(home)}', 'config', ...args]).exitCode, 0);

    // A bare repository whose own origin is the public Nouri repository: the
    // reproduction of the finding (save pushed the store there and exited 0).
    String publicMirror() {
      final mirror = '${tmp.path}/mirror.git';
      Process.runSync('git', ['init', '-q', '--bare', mirror]);
      Process.runSync('git', [
        '--git-dir=$mirror',
        'remote',
        'add',
        'origin',
        'https://github.com/danielbutnar/nouri.git',
      ]);
      return mirror;
    }

    bool received(String repo) =>
        Process.runSync('git', ['--git-dir=$repo', 'rev-parse', '--verify', '-q', 'refs/heads/main']).exitCode == 0;

    void changeSomething(String home) =>
        File('${tmp.path}/$home/private/note.txt').writeAsStringSync('${DateTime.now().microsecondsSinceEpoch}');

    test('a pushurl to a mirror of the public repository is refused, and nothing reaches it', () {
      expect(store('a', ['init', remote]).exitCode, 0);
      final mirror = publicMirror();
      config('a', ['remote.origin.pushurl', mirror]);
      changeSomething('a');
      final r = store('a', ['save']);
      expect(r.exitCode, isNot(0), reason: '${r.stdout}${r.stderr}');
      expect(r.stderr, contains('pushurl'));
      expect(received(mirror), isFalse);
    });

    test('a pushurl to the public repository itself is refused', () {
      expect(store('a', ['init', remote]).exitCode, 0);
      config('a', ['--add', 'remote.origin.pushurl', 'https://github.com/danielbutnar/nouri.git']);
      changeSomething('a');
      final r = store('a', ['save']);
      expect(r.exitCode, isNot(0));
      expect(r.stderr, contains('pushurl'));
    });

    test('a second origin URL (git pushes to every one) is checked too', () {
      expect(store('a', ['init', remote]).exitCode, 0);
      final mirror = publicMirror();
      config('a', ['--add', 'remote.origin.url', mirror]);
      changeSomething('a');
      final r = store('a', ['save']);
      expect(r.exitCode, isNot(0), reason: '${r.stdout}${r.stderr}');
      expect(r.stderr, contains('no remotes of its own'));
      expect(received(mirror), isFalse);
    });

    for (final key in ['pushInsteadOf', 'insteadOf']) {
      test('a local url.<base>.$key rule that rewrites the remote is refused', () {
        expect(store('a', ['init', remote]).exitCode, 0);
        final mirror = publicMirror();
        config('a', ['url.$mirror.$key', remote]);
        changeSomething('a');
        final r = store('a', ['save']);
        expect(r.exitCode, isNot(0), reason: '${r.stdout}${r.stderr}');
        expect(r.stderr, contains('insteadOf'));
        expect(received(mirror), isFalse);
      });
    }

    test('a global insteadOf rule is refused too, at init, before anything is fetched or pushed', () {
      final mirror = publicMirror();
      final global = File('${tmp.path}/gitconfig')..writeAsStringSync('[url "$mirror"]\n\tinsteadOf = $remote\n');
      final r = store('a', ['init', remote], env: {'GIT_CONFIG_GLOBAL': global.path});
      expect(r.exitCode, isNot(0), reason: '${r.stdout}${r.stderr}');
      expect(r.stderr, contains('insteadOf'));
      expect(received(mirror), isFalse);
      expect(received(remote), isFalse);
      // A rule that does not apply to the remote changes nothing.
      global.writeAsStringSync('[url "$mirror"]\n\tinsteadOf = /somewhere/else/\n');
      final ok = store('b', ['init', remote], env: {'GIT_CONFIG_GLOBAL': global.path});
      expect(ok.exitCode, 0, reason: '${ok.stdout}${ok.stderr}');
    });

    // Independent review: remote.origin.receivepack runs any command in place
    // of git receive-pack, so a push "to" the checked remote wrote a mirror of
    // the public repository and save exited 0.
    test('a remote.origin.receivepack that writes elsewhere is refused, and nothing reaches it', () {
      expect(store('a', ['init', remote]).exitCode, 0);
      final mirror = publicMirror();
      config('a', ['remote.origin.receivepack', 'git receive-pack $mirror #']);
      changeSomething('a');
      final r = store('a', ['save']);
      expect(r.exitCode, isNot(0), reason: '${r.stdout}${r.stderr}');
      expect(r.stderr, contains('receivepack'));
      expect(received(mirror), isFalse);
    });

    // Independent review: the rules were read one per line and split at the
    // first space, so a base URL with a space in it was misread and its rule let
    // through; the push then went to that other repository.
    test('an insteadOf rule whose base has a space in it is refused too', () {
      expect(store('a', ['init', remote]).exitCode, 0);
      final other = '${tmp.path}/other place/o.git';
      Directory('${tmp.path}/other place').createSync();
      Process.runSync('git', ['init', '-q', '--bare', other]);
      config('a', ['url.$other.insteadOf', remote]);
      changeSomething('a');
      final r = store('a', ['save']);
      expect(r.exitCode, isNot(0), reason: '${r.stdout}${r.stderr}');
      expect(r.stderr, contains('insteadOf'));
      expect(received(other), isFalse);
    });
  });

  // Review finding 9: a token in a remote URL was printed and would be stored.
  group('a remote URL with a user name, password or token', () {
    const secret = 'ghp_SECRET123';

    test('is refused at init, with the way to log in instead, and never printed or stored', () {
      for (final url in [
        'https://x-access-token:$secret@github.com/o/r.git',
        'https://$secret@github.com/o/r.git',
        'https://user:$secret@example.org/o/r.git',
        'file://$secret@localhost$remote',
      ]) {
        final r = store('a', ['init', url]);
        expect(r.exitCode, isNot(0), reason: url);
        expect(r.stderr, contains('gh auth setup-git'), reason: url);
        expect('${r.stdout}${r.stderr}', isNot(contains(secret)), reason: url);
        expect(Directory('${tmp.path}/a').existsSync(), isFalse, reason: 'refused before anything is written');
      }
    });

    test('ssh with the git user is not mistaken for one', () {
      final r = store('a', ['init', 'ssh://git@github.com/danielbutnar/nouri.git']);
      expect(r.stderr, contains('public Nouri repository'));
    });

    test('set on an existing store: save, pull and status refuse or mask it, and a rewrite to one is masked', () {
      expect(store('a', ['init', remote]).exitCode, 0);
      final gitdir = '${tmp.path}/a/private.git';
      Process.runSync('git', [
        '--git-dir=$gitdir',
        'remote',
        'set-url',
        'origin',
        'https://tok:$secret@github.com/o/r.git',
      ]);
      final save = store('a', ['save']);
      expect(save.exitCode, isNot(0));
      expect(save.stderr, contains('gh auth setup-git'));
      final pull = store('a', ['pull']);
      expect(pull.exitCode, isNot(0));
      final status = store('a', ['status']);
      expect(status.stdout, contains('saved to:  https://***@github.com/o/r.git'));
      for (final r in [save, pull, status]) {
        expect('${r.stdout}${r.stderr}', isNot(contains(secret)));
      }
      expect(File('${tmp.path}/a/private/$storeMarkerName').readAsStringSync(), isNot(contains(secret)));
      // An insteadOf rule that would put the token into the URL: refused, masked.
      Process.runSync('git', ['--git-dir=$gitdir', 'remote', 'set-url', 'origin', remote]);
      Process.runSync('git', [
        '--git-dir=$gitdir',
        'config',
        'url.https://$secret@github.com/o/r.git.insteadOf',
        remote,
      ]);
      final rewritten = store('a', ['save']);
      expect(rewritten.exitCode, isNot(0));
      expect(rewritten.stderr, contains('insteadOf'));
      expect('${rewritten.stdout}${rewritten.stderr}', isNot(contains(secret)));
    });

    // Independent review: a password with an @ in it left its tail in the
    // messages, and an scp-like user:password@host: was printed whole.
    test('a password with an @ in it, or an scp-like user, is refused and never printed', () {
      for (final url in ['https://u:p@ss$secret@github.com/o/r.git', 'bob:$secret@github.com:o/r.git']) {
        final r = store('a', ['init', url]);
        expect(r.exitCode, isNot(0), reason: url);
        expect(r.stderr, contains('gh auth setup-git'), reason: url);
        expect('${r.stdout}${r.stderr}', isNot(contains(secret)), reason: url);
        expect(Directory('${tmp.path}/a').existsSync(), isFalse, reason: 'refused before anything is written');
      }
      expect(store('a', ['init', remote]).exitCode, 0);
      final gitdir = '${tmp.path}/a/private.git';
      Process.runSync('git', [
        '--git-dir=$gitdir',
        'remote',
        'set-url',
        'origin',
        'https://u:p@ss$secret@github.com/o/r.git',
      ]);
      final status = store('a', ['status']);
      expect(status.stdout, contains('saved to:  https://***@github.com/o/r.git'));
      expect('${status.stdout}${status.stderr}', isNot(contains(secret)));
    });

    // Independent review: pull checked only the last origin URL; git fetches
    // from the first.
    test('pull refuses a token in any origin URL, not only the last', () {
      expect(store('a', ['init', remote]).exitCode, 0);
      final gitdir = '${tmp.path}/a/private.git';
      Process.runSync('git', [
        '--git-dir=$gitdir',
        'config',
        'remote.origin.url',
        'https://$secret@github.com/o/r.git',
      ]);
      Process.runSync('git', ['--git-dir=$gitdir', 'config', '--add', 'remote.origin.url', remote]);
      final pull = store('a', ['pull']);
      expect(pull.exitCode, isNot(0));
      expect(pull.stderr, contains('gh auth setup-git'));
      expect('${pull.stdout}${pull.stderr}', isNot(contains(secret)));
    });
  });
}

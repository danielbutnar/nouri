/// The privacy check (phase 3 done criterion 7): fails when collected
/// prices, private recipe packs, share-alike or private-use recipes,
/// Food.com data or private assets are in the git tree or the web build.
///
/// Run from `packages/engine`:
///
///     dart run tool/check_private.dart [--repo ../..] [--web ../../app/build/web]
///
/// Without `--web` only the git tree is checked. CI runs it after
/// `flutter build web` (.github/workflows/ci.yml and pages.yml); the git-tree
/// part also runs in `dart test` (test/privacy_check_test.dart).
library;

import 'dart:io';

import 'src/privacy_check.dart';

void main(List<String> args) {
  String? option(String name) {
    final i = args.indexOf('--$name');
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  final repo = option('repo') ?? '../..';
  final web = option('web');
  final problems = [...checkRepo(repo)];
  var scanned = 'the git tree';
  if (web != null) {
    if (!Directory(web).existsSync()) {
      stderr.writeln('No web build at $web');
      exit(2);
    }
    problems.addAll([for (final p in checkWebBuild(web)) (path: '$web/${p.path}', why: p.why)]);
    scanned += ' and $web';
  }
  if (problems.isEmpty) {
    stdout.writeln('Privacy check passed: nothing private in $scanned.');
    return;
  }
  for (final p in problems) {
    stderr.writeln('${p.path}: ${p.why}');
  }
  stderr.writeln('Privacy check FAILED: ${problems.length} problem(s) in $scanned.');
  exit(1);
}

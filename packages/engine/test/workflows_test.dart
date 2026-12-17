// The GitHub workflows run with the least they need (review finding 7): the
// food-sources job only reads the repository, every checkout keeps no
// credentials, and every action is pinned to a commit, not a movable tag.
import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

final _root = Directory.current.path.endsWith('engine') ? '../..' : '.';

Iterable<Map> _steps(YamlMap workflow) sync* {
  for (final job in ((workflow['jobs'] as YamlMap?) ?? YamlMap()).values) {
    for (final step in ((job as YamlMap)['steps'] as YamlList?) ?? YamlList()) {
      yield step as Map;
    }
  }
}

void main() {
  final files = Directory('$_root/.github/workflows')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.yml'));

  test(
    'the workflows are found',
    () => expect(files.map((f) => f.uri.pathSegments.last), contains('food-sources.yml')),
  );

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    final workflow = loadYaml(file.readAsStringSync()) as YamlMap;

    test('$name: every action is pinned to a full commit', () {
      for (final step in _steps(workflow)) {
        final uses = step['uses'] as String?;
        if (uses == null || uses.startsWith('./')) continue;
        expect(uses, matches(RegExp(r'@[0-9a-f]{40}$')), reason: '$name: $uses');
      }
    });

    test('$name: every checkout keeps no credentials', () {
      for (final step in _steps(workflow)) {
        if (!((step['uses'] as String?) ?? '').startsWith('actions/checkout@')) continue;
        expect((step['with'] as Map?)?['persist-credentials'], isFalse, reason: name);
      }
    });
  }

  test('food-sources only reads the repository and uses no download cache', () {
    final workflow = loadYaml(File('$_root/.github/workflows/food-sources.yml').readAsStringSync()) as YamlMap;
    expect(workflow['permissions'], {'contents': 'read'});
    for (final job in (workflow['jobs'] as YamlMap).values) {
      expect((job as YamlMap)['permissions'], isNull, reason: 'no job widens the read-only token');
    }
    expect(_steps(workflow).map((s) => s['uses'] ?? ''), everyElement(isNot(startsWith('actions/cache'))));
  });

  // The preview's flags (app/lib/data/preview_build.dart) switch on
  // approaches that do not ship to the family before their safety rules
  // (0003 part 2.3). Daniel's typed decision (2026-12-17, docs/directions.md)
  // allows them only in the marked, unlisted preview build at /nouri/preview/.
  const previewFlags = ['NOURI_PREVIEW', 'NOURI_CONDITIONS', 'NOURI_CUT_DOWN'];

  bool hasPreviewFlag(String text) => previewFlags.any(text.contains);

  test('no workflow but pages.yml passes a preview flag', () {
    for (final file in files) {
      final name = file.uri.pathSegments.last;
      if (name == 'pages.yml') continue;
      expect(hasPreviewFlag(file.readAsStringSync()), isFalse, reason: name);
    }
  });

  group('pages.yml', () {
    final workflow = loadYaml(File('$_root/.github/workflows/pages.yml').readAsStringSync()) as YamlMap;
    final runs = [for (final step in _steps(workflow)) (step['run'] as String?) ?? ''];
    final builds = [
      for (final run in runs)
        if (run.contains('flutter build web')) run,
    ];

    test('the family build passes no define at all and is built for /nouri/', () {
      final family = [
        for (final run in builds)
          if (run.contains('--base-href /nouri/ ') || run.trim().endsWith('--base-href /nouri/')) run,
      ];
      expect(family, hasLength(1));
      expect(family.single, isNot(contains('--dart-define')));
      expect(hasPreviewFlag(family.single), isFalse);
      expect(family.single, isNot(contains('--output')), reason: 'it builds into app/build/web, as always');
    });

    test('a preview flag appears only in the preview build, beside NOURI_PREVIEW=true, for /nouri/preview/', () {
      for (final run in runs) {
        if (!hasPreviewFlag(run)) continue;
        expect(run, contains('flutter build web'), reason: run);
        expect(run, contains('--dart-define=NOURI_PREVIEW=true'), reason: run);
        expect(run, contains('--base-href /nouri/preview/'), reason: run);
        expect(run, contains('--output'), reason: 'built apart from the family build: $run');
      }
      expect([
        for (final run in builds)
          if (hasPreviewFlag(run)) run,
      ], hasLength(1));
    });

    // Text checks alone can be dodged (review of the preview): an expression
    // or a variable can spell a define, a file can carry one, and a copy can
    // put the preview over the family app. So the family command is one
    // exact string, build steps take no expression, variable or define file,
    // and only the preview's copy step writes into the family output.
    test('the family build command is exactly the one it always was', () {
      expect(builds.where((b) => !b.contains('/nouri/preview/')), [
        'flutter build web --release --no-web-resources-cdn --base-href /nouri/',
      ]);
    });

    test('no build step takes a define from an expression, a variable, a file or its environment', () {
      for (final step in _steps(workflow)) {
        final run = (step['run'] as String?) ?? '';
        if (!run.contains('flutter build')) continue;
        expect(step['env'], isNull, reason: run);
        expect(run, isNot(contains(r'${{')), reason: run);
        expect(run, isNot(contains('define-from-file')), reason: run);
        expect(run.replaceAll(r'"$RUNNER_TEMP/preview"', ''), isNot(contains(r'$')), reason: run);
      }
      expect(workflow['env'], isNull, reason: 'no workflow-wide variables');
      for (final job in (workflow['jobs'] as YamlMap).values) {
        expect((job as YamlMap)['env'], isNull, reason: 'no job-wide variables');
      }
    });

    test('only the preview copy step writes into the family output', () {
      const allowed = {
        'flutter build web --release --no-web-resources-cdn --base-href /nouri/',
        'dart run tool/check_private.dart --web ../../app/build/web',
        'test ! -e app/build/web/preview\ncp -R "\$RUNNER_TEMP/preview" app/build/web/preview',
      };
      for (final run in runs) {
        if (!run.contains('build/web') && !run.contains('build\\web')) continue;
        expect(allowed, contains(run.trim()), reason: run);
      }
    });

    test('the mark script really sets noindex', () {
      final script = File('$_root/tool/ci/mark-preview-web.sh').readAsStringSync();
      expect(script, contains('<meta name="robots" content="noindex, nofollow">'));
    });

    test('the preview is marked (title, home-screen name, noindex) and checked for private data', () {
      expect(runs.any((r) => r.contains('tool/ci/mark-preview-web.sh')), isTrue);
      expect(runs.where((r) => r.contains('check_private.dart --web')), hasLength(2));
    });
  });
}

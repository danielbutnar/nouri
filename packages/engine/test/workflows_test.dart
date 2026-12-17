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
}

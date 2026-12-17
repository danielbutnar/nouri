// free_text.dart is a phase-6 word-list matcher kept only for its tests and
// the case export to phase 4, which owns free-text red flags. It must not be
// reachable from package:engine, and the app must never import it
// (docs/phases/phase-6-conditions.md, "Free text").
import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('free_text.dart is not exported from package:engine', () {
    for (final path in [
      'lib/engine.dart',
      'lib/src/conditions/conditions.dart',
      'lib/src/conditions/safety/safety.dart',
    ]) {
      final exports = File(path).readAsLinesSync().where((l) => l.trimLeft().startsWith('export '));
      expect(exports.where((l) => l.contains('free_text')), isEmpty, reason: path);
    }
  });

  test('no file in the app imports free_text.dart', () {
    final app = Directory('../../app/lib');
    if (!app.existsSync()) return markTestSkipped('app/lib not found next to the engine');
    final offenders = [
      for (final file in app.listSync(recursive: true).whereType<File>())
        if (file.path.endsWith('.dart') && file.readAsStringSync().contains('free_text')) file.path,
    ];
    expect(offenders, isEmpty);
  });
}

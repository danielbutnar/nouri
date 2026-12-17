// The per-recipe licence rule for the two large permissive collections
// (knowledge/recipes/README.md, "Per-recipe licence rule"; completeness
// critic, 2026-12-17): a recipe is kept only when its own file names no
// outside source. The per-file check of every HowToCook and based.cooking
// recipe is recorded in research/recipes/provenance.yaml; this test keeps
// that record and the public set in step.
import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

const _repo = '../..';

void main() {
  final record = loadYaml(File('$_repo/research/recipes/provenance.yaml').readAsStringSync()) as YamlMap;
  final kept = {for (final e in record['kept'] as YamlList) (e as YamlMap)['id'] as String: e};
  final removed = {for (final e in record['removed'] as YamlList) (e as YamlMap)['id'] as String: e};

  // id → source url of every recipe in open/.
  final urls = <String, String>{};
  for (final f in Directory('$_repo/knowledge/recipes/open').listSync().whereType<File>()) {
    if (!f.path.endsWith('.yaml')) continue;
    final y = loadYaml(f.readAsStringSync()) as YamlMap;
    urls[y['id'] as String] = (y['source'] as YamlMap)['url'] as String;
  }
  String? collection(String url) => url.contains('github.com/Anduin2017/HowToCook')
      ? 'HowToCook'
      : url.contains('based.cooking/')
      ? 'based.cooking'
      : null;

  test('every HowToCook and based.cooking recipe in open/ has a provenance entry naming no outside source', () {
    for (final MapEntry(key: id, value: url) in urls.entries) {
      final c = collection(url);
      if (c == null) continue;
      expect(kept, contains(id), reason: '$id has no per-file provenance check');
      expect(kept[id]!['collection'], c, reason: id);
      expect(kept[id]!['outside_source'], 'none', reason: id);
    }
  });

  test('every kept entry is a recipe in open/ from its collection (no stale entries)', () {
    for (final MapEntry(key: id, value: e) in kept.entries) {
      expect(urls, contains(id), reason: '$id is recorded but not in open/');
      expect(collection(urls[id]!), e['collection'], reason: id);
    }
    expect(kept.values.where((e) => e['collection'] == 'HowToCook'), hasLength(26));
    expect(kept.values.where((e) => e['collection'] == 'based.cooking'), hasLength(52));
  });

  test('the three HowToCook recipes that name an outside source stay out of the public set', () {
    expect(removed.keys.toSet(), {
      'teriyaki-chicken-rice',
      'pork-and-onion-stir-fry',
      'scallion-braised-chicken-thighs',
    });
    for (final MapEntry(key: id, value: e) in removed.entries) {
      expect(urls, isNot(contains(id)), reason: '$id names an outside source: ${e['outside_source']}');
      expect(e['outside_source'], isNot('none'), reason: id);
    }
  });
}

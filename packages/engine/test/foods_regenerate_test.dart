// Contract (phase 3): the committed food table must be exactly what the build
// gives from the knowledge files. The raw CIQUAL and USDA downloads are not in
// the repo, so this test runs only where they are present (default
// ~/.nouri/downloads, or NOURI_DOWNLOADS) and is skipped elsewhere, except
// with NOURI_REQUIRE_DOWNLOADS=1: the CI job food-sources fetches them
// (tool/fetch_food_sources.sh, checked against knowledge/food/downloads.md5)
// and then a missing download fails instead of skipping.

import 'dart:io';

import 'package:test/test.dart';

import '../tool/build_foods.dart';

void main() {
  final env = Platform.environment;
  final downloads = env['NOURI_DOWNLOADS'] ?? '${env['HOME'] ?? '.'}/.nouri/downloads';
  final present = downloadsPresent(downloads);
  final required = env['NOURI_REQUIRE_DOWNLOADS'] == '1';

  test('with NOURI_REQUIRE_DOWNLOADS=1 the downloads must be there (never a silent skip in CI)', () {
    expect(present, isTrue, reason: 'CIQUAL/USDA downloads not found in $downloads');
  }, skip: required ? false : 'only where NOURI_REQUIRE_DOWNLOADS=1');

  test('knowledge/food/downloads.md5 holds the CIQUAL checksums of the licence record (sources.yaml)', () {
    final md5 = {
      for (final line in File('../../knowledge/food/downloads.md5').readAsLinesSync())
        if (line.trim().isNotEmpty) line.split(RegExp(r'\s+'))[1]: line.split(RegExp(r'\s+'))[0],
    };
    final sources = File('../../knowledge/food/sources.yaml').readAsStringSync();
    for (final name in ['alim', 'alim_grp', 'compo', 'const']) {
      final file = '${name}_2025_11_03.xml';
      final hash = md5['ciqual-2025/$file'];
      expect(hash, isNotNull, reason: file);
      expect(sources, contains('$file: $hash'), reason: file);
    }
    expect(md5.keys.where((k) => k.startsWith('usda/')), hasLength(7));
  });

  test(
    'regenerating foods.json and food-gaps.md from knowledge/food gives the committed bytes',
    () {
      final result = buildFromDownloads(downloads: downloads, repo: '../..');
      expect(
        result.jsonText == File('../../app/assets/data/foods.json').readAsStringSync(),
        isTrue,
        reason: 'app/assets/data/foods.json is stale: run dart run tool/build_foods.dart',
      );
      expect(result.report, File('../../docs/data/food-gaps.md').readAsStringSync());
    },
    skip: present ? false : 'CIQUAL/USDA downloads not found in $downloads',
    timeout: const Timeout(Duration(minutes: 3)),
  );
}

// Contract (phase 3): the committed food table must be exactly what the build
// gives from the knowledge files. The raw CIQUAL and USDA downloads are not in
// the repo, so this test runs only where they are present (default
// ~/.nouri/downloads, or NOURI_DOWNLOADS) and is skipped elsewhere.

import 'dart:io';

import 'package:test/test.dart';

import '../tool/build_foods.dart';

void main() {
  final env = Platform.environment;
  final downloads = env['NOURI_DOWNLOADS'] ?? '${env['HOME'] ?? '.'}/.nouri/downloads';
  final present = downloadsPresent(downloads);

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

// Done criterion 7: nothing collected (monitor prices, Food.com) or
// privately licensed (share-alike recipes) is in git or the web build. This
// runs the check on the real git tree in every `dart test`, on
// app/build/web when a build is present, and on synthetic files to prove
// each rule fires.
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

import '../tool/src/privacy_check.dart';

final _engine = Directory.current.path.endsWith('engine') ? '.' : 'packages/engine';
final _repo = '$_engine/../..';

List<String> _why(String path, String text, {bool web = false}) => [
  for (final p in checkFile(path, utf8.encode(text), webBuild: web)) p.why,
];

void main() {
  test('the git tree holds nothing private', () {
    final problems = checkRepo(_repo);
    expect(problems.map((p) => '${p.path}: ${p.why}'), isEmpty);
  });

  test('the web build holds nothing private (when app/build/web exists)', () {
    final web = Directory('$_repo/app/build/web');
    if (!web.existsSync()) {
      markTestSkipped('no app/build/web here; CI runs tool/check_private.dart --web after the build');
      return;
    }
    expect(checkWebBuild(web.path).map((p) => '${p.path}: ${p.why}'), isEmpty);
  });

  group('each rule fires', () {
    test('a price pack, anywhere, under any name', () {
      expect(_why('notes/prices.json', '{"format": "nouri-prices/1", "stores": {}}'), isNotEmpty);
      expect(_why('assets/assets/data/x.json', '{"format":"nouri-prices/1"}', web: true), isNotEmpty);
      expect(_why('backup/2026-12-14.json', '{"robotsAllowed": true}'), isNotEmpty);
      expect(_why('backup/prices.json.bak', '{"format": "nouri-prices/1"}'), isNotEmpty);
      expect(_why('notes/week.md', '```\n{"format": "nouri-prices/1"}\n```'), isNotEmpty);
      expect(_why('assets/assets/private.bin', '{"format":"nouri-prices/1"}', web: true), isNotEmpty);
    });

    test('a private recipe pack', () {
      expect(_why('p.json', '{"format": "nouri-recipes/1", "private": true, "recipes": []}'), isNotEmpty);
    });

    test('a share-alike, private-use or unknown licence in a compiled recipe file', () {
      String pack(String licence) => jsonEncode({
        'format': 'nouri-recipes/1',
        'private': false,
        'recipes': [
          {
            'id': 'x',
            'source': {'licence': licence},
          },
        ],
      });
      expect(_why('app/assets/data/recipes.json', pack('Unlicense')), isEmpty);
      expect(_why('app/assets/data/recipes.json', pack('CC-BY-SA-4.0')), isNotEmpty);
      expect(_why('app/assets/data/recipes.json', pack('LicenseRef-none-private-use')), isNotEmpty);
      expect(_why('app/assets/data/recipes.json', pack('GPL-3.0')), isNotEmpty);
    });

    test('a share-alike recipe YAML anywhere in the tree', () {
      expect(_why('knowledge/recipes/open/x.yaml', 'id: x\nsource:\n  licence: CC-BY-SA-3.0\n'), isNotEmpty);
      expect(_why('elsewhere/x.yml', 'id: x\nsource: {licence: CC-BY-SA-4.0}\n'), isNotEmpty);
      expect(_why('knowledge/recipes/open/y.yaml', 'id: y\nsource:\n  licence: CC0-1.0\n'), isEmpty);
    });

    test('Food.com markers in data files and the dump file names', () {
      expect(_why('d/r.json', '{"url": "https://www.food.com/recipe/foo-123"}'), isNotEmpty);
      expect(_why('d/r.yaml', 'source:\n  name: Food.com\n'), isNotEmpty);
      expect(_why('data/RAW_recipes.csv', 'name,id\n'), isNotEmpty);
      // Code and prose may name the source.
      expect(_why('tool/foodcom_import.dart', '// Food.com importer, food.com/recipe/...'), isEmpty);
    });

    test('monitor answers and databases, except our own fixtures', () {
      const xml = '<RetailStores xmlns="http://schemas.datacontract.org/2004/07/pmonsvc.Models.Protos"/>';
      expect(_why('data/answer.xml', xml), isNotEmpty);
      expect(_why('packages/engine/test/fixtures/monitor/GetRetailNetworks.xml', xml), isEmpty);
      expect(_why('assets/packages/engine/test/fixtures/monitor/x.xml', xml, web: true), isNotEmpty);
      expect(_why('data/prices.db', ''), isNotEmpty);
    });

    test('collector logs, its User-Agent in a request log and price-answer fields, in any text file', () {
      // Review finding 13: these were found only by the pack's format marker.
      const get = 'GET https://monitorulpreturilor.info/pmonsvc/Retail/GetUATByName?uatname=X';
      expect(_why('notes/run.log', get), isNotEmpty);
      expect(_why('docs/run.md', 'Output:\n\n```\n$get\n```\n'), isNotEmpty);
      expect(_why('notes/run.txt', '2026-12-17T06:37 $get'), isNotEmpty);
      // Reviewer: a log prefix of more than one token, and the diagnosis summary.
      expect(_why('notes/collect.log', '2026-12-17 06:37:02 [INFO] $get'), isNotEmpty);
      expect(_why('notes/collect.log', '[2026-12-17 06:37:02] $get'), isNotEmpty);
      expect(
        _why('notes/collect.log', 'Wrote /x/log/diagnose-2026-12-17-GetUATByName.xml (diagnosis, 2 requests).'),
        isNotEmpty,
      );
      expect(
        _why('notes/run.txt', 'Wrote /x/2026-12-17.json: 0 prices from 11 requests. Private: never commit'),
        isNotEmpty,
      );
      expect(
        _why('logs/access.log', '1.2.3.4 "GET /x" 200 "NouriPriceCollector/1.0 (weekly basket of food)"'),
        isNotEmpty,
      );
      expect(
        _why('notes/answer.json', '{"Catprod": {"Id": 5001}, "Price": "3.49", "Pricedate": "14.12.2026"}'),
        isNotEmpty,
      );
      expect(_why('notes/a.html', '<Product><Pricedate>14.12.2026</Pricedate></Product>'), isNotEmpty);
      // Our own fixtures, Dart source and prose about the collector stay allowed.
      expect(
        _why(
          'packages/engine/test/fixtures/monitor/GetStoresForProductsByUat.xml',
          '<Product><Pricedate>x</Pricedate>',
        ),
        isEmpty,
      );
      expect(_why('tool/prices/src/collector.dart', "_log('GET \$uri'); // $get"), isEmpty);
      expect(
        _why(
          'docs/data/prices.md',
          'It reads `https://monitorulpreturilor.info/pmonsvc/Retail/...` with the token NouriPriceCollector.',
        ),
        isEmpty,
      );
    });

    test('a share-alike recipe licence in a fenced YAML block of a Markdown file', () {
      const sa = '# Notes\n\n```yaml\nid: x\nsource:\n  licence: CC-BY-SA-4.0\n```\n';
      expect(_why('docs/recipes.md', sa), isNotEmpty);
      expect(_why('docs/recipes.md', sa.replaceAll('CC-BY-SA-4.0', 'CC0-1.0')), isEmpty);
      expect(_why('docs/recipes.md', 'The licence is CC-BY-SA-4.0 in prose.\n'), isEmpty);
    });

    test('anything but the README in the private asset folder', () {
      expect(_why('app/assets/private/README.md', '# Private data'), isEmpty);
      expect(_why('app/assets/private/prices.json', '{}'), isNotEmpty);
      expect(_why('assets/assets/private/README.md', '#', web: true), isEmpty);
      expect(_why('assets/assets/private/any.bin', '', web: true), isNotEmpty);
    });
  });

  test('the repository scan sees untracked files too (before they are committed)', () {
    final tmp = Directory.systemTemp.createTempSync('nouri-privacy-');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final git = Process.runSync('git', ['init', '-q', tmp.path]);
    if (git.exitCode != 0) {
      markTestSkipped('git is not available');
      return;
    }
    File('${tmp.path}/.gitignore').writeAsStringSync('ignored/\n');
    Directory('${tmp.path}/ignored').createSync();
    File('${tmp.path}/ignored/2026-12-14.json').writeAsStringSync('{"format": "nouri-prices/1"}');
    File('${tmp.path}/new.json').writeAsStringSync('{"format": "nouri-prices/1"}');
    expect(checkRepo(tmp.path).map((p) => p.path), ['new.json']);
  });
}

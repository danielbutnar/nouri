// Independent review of recipes batches a and c (share-alike, private store).
// Two defects found in the shared map and shop classes, pinned here:
// - a bare "bulion" was mapped to tomato passata, but Polish "bulion" is stock,
//   so a Polish draft silently got tomato paste. Names that mean different
//   foods in different source languages are now refused (the line is unmapped
//   and a person decides).
// - potato starch was bought as "wheat flour" (shop class wheat-flour), so a
//   gluten-free dish such as Silesian dumplings put wheat flour on the shopping
//   list. Potato starch now has its own class, and only a wheat-flour food may
//   be bought as wheat flour.

import 'dart:io';

import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import '../tool/recipes/src/import_common.dart';

final _repo = Directory.current.path.endsWith('engine') ? '../..' : '.';

const _mapYaml = '''
units:
  mass: {g: 1, kg: 1000}
  volume_ml: {ml: 1, l: 1000, tbsp: 15, tsp: 5}
  count: {piece: piece}
descriptors: [hot, goracy]
ambiguous: [bulion]
foods:
  - {id: passata, names: [passata, pasata de rosii], ro: pasată, en: passata, ciqual: 20170, taxon: tomato, shop: passata, density: 1.03}
  - {id: vegetable-stock, names: [bulion warzywny, vegetable stock], ro: supă, en: stock, ciqual: 25948, taxon: stock-cube, shop: stock-cube, density: 1.0}
''';

void main() {
  group('ambiguous names are never mapped', () {
    final map = IngredientMap.parse(_mapYaml);

    test('a bare "bulion", with descriptors, a comma part or an alternative, is unmapped', () {
      for (final name in ['bulion', 'Bulion', 'bulion gorący', 'hot bulion', 'bulion, gorący', 'bulion lub passata']) {
        expect(map.find(name), isNull, reason: name);
      }
    });

    test('names that only contain the word still map', () {
      expect(map.find('bulion warzywny')?.id, 'vegetable-stock');
      expect(map.find('pasata de roșii')?.id, 'passata');
      expect(map.find('passata')?.id, 'passata');
    });

    test('the map refuses an ambiguous name that an entry also lists', () {
      final bad = _mapYaml.replaceFirst('names: [passata, pasata de rosii]', 'names: [passata, bulion]');
      expect(() => IngredientMap.parse(bad), throwsA(isA<ImportError>()));
    });

    test('the reviewed map lists "bulion" as ambiguous and maps the Polish stock names to stock', () {
      final real = IngredientMap.parse(File('$_repo/knowledge/recipes/ingredient_map.yaml').readAsStringSync());
      expect(real.ambiguous, contains('bulion'));
      expect(real.find('bulion'), isNull);
      expect(real.find('bulion warzywny')?.id, 'vegetable-stock');
      expect(real.find('bulion drobiowy')?.id, 'chicken-stock');
    });
  });

  test('the repository root is found in a linked worktree too (.git is a file there)', () {
    final tmp = Directory.systemTemp.createTempSync('nouri-worktree-');
    addTearDown(() => tmp.deleteSync(recursive: true));
    Directory('${tmp.path}/knowledge/recipes').createSync(recursive: true);
    Directory('${tmp.path}/packages/engine').createSync(recursive: true);
    File('${tmp.path}/.git').writeAsStringSync('gitdir: /elsewhere/.git/worktrees/x\n');
    expect(findRepoRoot('${tmp.path}/packages/engine'), Directory(tmp.path).absolute.path);
    expect(() => refuseRepoPath('${tmp.path}/out', repoRoot: findRepoRoot(tmp.path)), throwsA(isA<ImportError>()));
  });

  group('wheat flour is bought only for wheat flour foods', () {
    final mapDoc = loadYaml(File('$_repo/knowledge/recipes/ingredient_map.yaml').readAsStringSync()) as YamlMap;

    test('potato starch has its own shopping class', () {
      final entry = (mapDoc['foods'] as YamlList).cast<YamlMap>().singleWhere((m) => m['id'] == 'potato-starch');
      expect(entry['shop'], 'potato-starch');
      final classes = loadYaml(File('$_repo/knowledge/shop/classes.yaml').readAsStringSync()) as YamlMap;
      expect([for (final c in classes['classes'] as YamlList) (c as YamlMap)['id']], contains('potato-starch'));
    });

    test('every map entry and committed recipe line bought as wheat flour has the wheat-flour food-list id', () {
      final bad = <String>[];
      for (final m in (mapDoc['foods'] as YamlList).cast<YamlMap>()) {
        if (m['shop'] == 'wheat-flour' && m['taxon'] != 'wheat-flour') bad.add('map ${m['id']}');
      }
      final open = Directory('$_repo/knowledge/recipes/open');
      for (final f in open.listSync().whereType<File>().where((f) => f.path.endsWith('.yaml'))) {
        final doc = loadYaml(f.readAsStringSync()) as YamlMap;
        for (final i in (doc['ingredients'] as YamlList).cast<YamlMap>()) {
          if (i['shop'] == 'wheat-flour' && i['taxon'] != 'wheat-flour') bad.add('${doc['id']}: ${i['food']}');
        }
      }
      expect(bad, isEmpty);
    });
  });
}

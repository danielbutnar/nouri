/// Builds Nouri's food table from the CIQUAL 2025 and USDA FoodData Central
/// downloads and the rules in `knowledge/food/` (decision 0006).
///
/// Run from `packages/engine`:
///
///     dart run tool/build_foods.dart [--downloads ~/.nouri/downloads] [--repo ../..]
///
/// Writes `app/assets/data/foods.json` and `docs/data/food-gaps.md`. The raw
/// downloads are never committed; this script only reads them as data.
library;

import 'dart:io';

import 'src/food_build.dart';

const _ciqualDir = 'ciqual-2025';
const _srDir = 'usda/sr/FoodData_Central_sr_legacy_food_csv_2018-04';
const _foundationDir = 'usda/foundation/FoodData_Central_foundation_food_csv_2025-04-24';

void main(List<String> args) {
  String option(String name, String fallback) {
    final i = args.indexOf('--$name');
    return i >= 0 && i + 1 < args.length ? args[i + 1] : fallback;
  }

  final home = Platform.environment['HOME'] ?? '.';
  final downloads = option('downloads', '$home/.nouri/downloads');
  final repo = option('repo', '../..');

  final BuildResult result;
  try {
    result = buildFromDownloads(downloads: downloads, repo: repo, log: stdout.writeln);
  } on MissingInput catch (e) {
    stderr.writeln('Missing input: ${e.path}');
    exit(2);
  }

  final jsonFile = File('$repo/app/assets/data/foods.json')..createSync(recursive: true);
  jsonFile.writeAsStringSync(result.jsonText);
  final reportFile = File('$repo/docs/data/food-gaps.md')..createSync(recursive: true);
  reportFile.writeAsStringSync(result.report);

  for (final w in result.warnings) {
    stdout.writeln('Note: $w');
  }
  stdout.writeln('Wrote ${jsonFile.path} (${jsonFile.lengthSync()} bytes, ${result.foods.length} foods)');
  stdout.writeln('Wrote ${reportFile.path}');
}

/// An input file the build needs is not there.
class MissingInput implements Exception {
  MissingInput(this.path);
  final String path;
  @override
  String toString() => 'Missing input: $path';
}

/// Whether the raw downloads the build reads are present under [downloads].
bool downloadsPresent(String downloads) =>
    File('$downloads/$_ciqualDir/compo_2025_11_03.xml').existsSync() &&
    File('$downloads/$_srDir/food_nutrient.csv').existsSync() &&
    File('$downloads/$_foundationDir/food_nutrient.csv').existsSync();

/// Reads the knowledge in [repo] and the downloads in [downloads] and builds
/// the table, without writing anything. Throws [MissingInput] or
/// [FoodBuildError].
BuildResult buildFromDownloads({required String downloads, required String repo, void Function(String)? log}) {
  String read(String path) {
    final file = File(path);
    if (!file.existsSync()) throw MissingInput(path);
    return file.readAsStringSync();
  }

  final knowledge = parseKnowledge(
    nutrientsYaml: read('$repo/knowledge/food/nutrients.yaml'),
    fillYaml: read('$repo/knowledge/food/fill.yaml'),
    sourcesYaml: read('$repo/knowledge/food/sources.yaml'),
    commonFoodsYaml: read('$repo/knowledge/food/common-foods.yaml'),
  );
  log?.call('Reading CIQUAL from $downloads/$_ciqualDir ...');
  final ciqual = parseCiqual(
    alimXml: read('$downloads/$_ciqualDir/alim_2025_11_03.xml'),
    groupXml: read('$downloads/$_ciqualDir/alim_grp_2025_11_03.xml'),
    compoXml: read('$downloads/$_ciqualDir/compo_2025_11_03.xml'),
    constXml: read('$downloads/$_ciqualDir/const_2025_11_03.xml'),
  );
  UsdaData? usda;
  if (knowledge.order.contains('usda') && knowledge.sources['usda']!.usable) {
    log?.call('Reading USDA FDC from $downloads/usda ...');
    usda = parseUsda(
      [
        UsdaDataset(
          foodCsv: read('$downloads/$_srDir/food.csv'),
          foodNutrientCsv: read('$downloads/$_srDir/food_nutrient.csv'),
          nutrientCsv: read('$downloads/$_srDir/nutrient.csv'),
        ),
        UsdaDataset(
          foodCsv: read('$downloads/$_foundationDir/food.csv'),
          foodNutrientCsv: read('$downloads/$_foundationDir/food_nutrient.csv'),
          nutrientCsv: read('$downloads/$_foundationDir/nutrient.csv'),
          foundationFoodCsv: read('$downloads/$_foundationDir/foundation_food.csv'),
        ),
      ],
      wantedIds: {for (final p in knowledge.pairs) p.usda},
    );
  }
  return buildFoods(ciqual: ciqual, usda: usda, knowledge: knowledge);
}

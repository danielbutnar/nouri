/// The privacy check (phase 3 done criterion 7; 0006 prices override; 0002
/// audit answer C; 0008 Food.com): nothing collected or privately licensed
/// is in git or in the web build. Used by `tool/check_private.dart` (CI,
/// after `flutter build web`) and by `test/privacy_check_test.dart`.
///
/// It flags:
/// - a price pack (`nouri-prices/…` as a JSON format, or a dated pack file
///   with a robots record);
/// - a private recipe pack (`nouri-recipes/…` with `"private": true`);
/// - a recipe whose licence is share-alike, private-use or not on the
///   permissive allow-list, in a recipe file or a compiled recipe JSON;
/// - Food.com markers in data files (recipe URLs, the source name, the
///   Kaggle dump's file names);
/// - monitor answers or databases (`*.db`, `*.sqlite`, monitor XML) outside
///   our own hand-written test fixtures;
/// - any file under `app/assets/private/` (the web build: `assets/assets/
///   private/`) other than its README.md;
/// - in any text file but Dart source (review finding 13): the collector's
///   log lines (`GET https://monitorulpreturilor.info/…`, its "prices from
///   N requests" summary), its full User-Agent as a server log writes it,
///   field names only a monitor price answer has (`Pricedate`, `Catprod`,
///   `Retailcategid`, …), and, in Markdown, a share-alike or unknown recipe
///   licence inside a fenced YAML block.
library;

import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';
import 'package:yaml/yaml.dart';

final _priceFormat = RegExp(r'"format"\s*:\s*"nouri-prices/');
final _recipeFormat = RegExp(r'"format"\s*:\s*"nouri-recipes/');
final _privateTrue = RegExp(r'"private"\s*:\s*true');
final _datedPack = RegExp(r'(^|/)\d{4}-\d{2}-\d{2}\.json$');
final _foodCom = RegExp(r'food\.com/recipe|"Food\.com"|name:\s*"?Food\.com|\bfoodcom:', caseSensitive: false);
final _kaggleNames = RegExp(
  r'(^|/)(RAW_recipes|RAW_interactions|PP_recipes|PP_users|interactions_(train|test|validation))\.csv$',
);
final _monitorXml = RegExp(r'pmonsvc\.Models\.Protos');
final _collectorGet = RegExp(r'(^|[\s\]|"])GET\s+https?://(www\.)?monitorulpreturilor\.info/', multiLine: true);
final _collectorSummary = RegExp(r'prices from \d+ requests\.|\(diagnosis, \d+ requests\)');
final _collectorUserAgent = RegExp(r'NouriPriceCollector/\d+(\.\d+)*\s*\(');
final _priceAnswerFields = RegExp(r'\b(Pricedate|Catprod|Retailcategid|Retailcategname|Retailnetwork|Networkid)\b');
final _fencedYaml = RegExp(r'^```\s*(yaml|yml)\s*\n(.*?)^```', multiLine: true, dotAll: true);
const _dataExtensions = {'.json', '.yaml', '.yml', '.csv', '.tsv', '.txt', '.xml', '.ndjson'};
const _ownMonitorFixtures = 'packages/engine/test/fixtures/monitor/';

/// One finding: the file (relative to the scanned root) and why.
typedef PrivacyProblem = ({String path, String why});

String _ext(String path) {
  final i = path.lastIndexOf('.');
  return i < 0 ? '' : path.substring(i).toLowerCase();
}

/// Checks one file. [path] is relative to the scanned root, with `/`.
/// [webBuild] says the root is a `flutter build web` output.
List<PrivacyProblem> checkFile(String path, List<int> bytes, {required bool webBuild}) {
  final problems = <PrivacyProblem>[];
  void flag(String why) => problems.add((path: path, why: why));

  final privateDir = webBuild ? 'assets/assets/private/' : 'app/assets/private/';
  if (path.startsWith(privateDir) && path != '${privateDir}README.md') {
    flag('a file in the private asset folder (only README.md may be in git or the build)');
  }
  final ext = _ext(path);
  if (ext == '.db' || ext == '.sqlite' || ext == '.sqlite3') {
    flag('a database file (collected data is never committed)');
  }
  if (_kaggleNames.hasMatch(path)) flag('a Food.com dump file name');
  if (bytes.length > 64 * 1024 * 1024) return problems;

  final String text;
  try {
    text = utf8.decode(bytes);
  } on FormatException {
    return problems;
  }
  // A price pack is flagged under any name or extension ("prices.json.bak",
  // a pack pasted into a .txt or .md): its format id is the marker. Dart
  // source is exempt: tests build made-up packs in code.
  if (ext != '.dart' && _priceFormat.hasMatch(text)) flag('a price pack (nouri-prices): collected prices stay private');
  if (_datedPack.hasMatch(path) && text.contains('robotsAllowed')) flag('a dated price pack');
  if (ext != '.dart') {
    final ownFixture = path.startsWith(_ownMonitorFixtures) && !webBuild;
    if (_collectorGet.hasMatch(text) || _collectorSummary.hasMatch(text)) {
      flag('a price collector log (requests to the monitor stay in the private store)');
    }
    if (_collectorUserAgent.hasMatch(text)) flag('the collector\'s User-Agent as a log writes it (a request log)');
    if (!ownFixture && _priceAnswerFields.hasMatch(text)) {
      flag('field names of a monitor price answer (only our own hand-written fixtures may be in git)');
    }
    if (ext == '.md') {
      for (final m in _fencedYaml.allMatches(text)) {
        problems.addAll(_yamlLicences(path, m.group(2)!));
      }
    }
  }
  if (!_dataExtensions.contains(ext)) return problems;
  if (_recipeFormat.hasMatch(text)) {
    if (_privateTrue.hasMatch(text)) flag('a private recipe pack (nouri-recipes, private: true)');
    problems.addAll(_recipeJsonLicences(path, text));
  }
  if (ext == '.yaml' || ext == '.yml') problems.addAll(_yamlLicences(path, text));
  if (_foodCom.hasMatch(text)) flag('Food.com data (private use only, 0008)');
  if (_monitorXml.hasMatch(text) && !(path.startsWith(_ownMonitorFixtures) && !webBuild)) {
    flag('a monitor answer (only our own hand-written fixtures may be in git)');
  }
  return problems;
}

List<PrivacyProblem> _recipeJsonLicences(String path, String text) {
  try {
    final json = jsonDecode(text);
    if (json is! Map || json['recipes'] is! List) return const [];
    return [
      for (final r in json['recipes'] as List)
        if (r is Map && r['source'] is Map && !permissiveLicences.contains((r['source'] as Map)['licence']))
          (path: path, why: 'recipe ${r['id']} has licence ${(r['source'] as Map)['licence']}, not permissive'),
    ];
  } on FormatException {
    return [(path: path, why: 'a recipe file that is not valid JSON (cannot check its licences)')];
  }
}

List<PrivacyProblem> _yamlLicences(String path, String text) {
  if (!text.contains('licence')) return const [];
  Object? doc;
  try {
    doc = loadYaml(text);
  } on Object {
    return const [];
  }
  final out = <PrivacyProblem>[];
  void walk(Object? node) {
    if (node is Map) {
      final source = node['source'];
      if (source is Map && source['licence'] is String && !permissiveLicences.contains(source['licence'])) {
        out.add((path: path, why: 'a recipe with licence ${source['licence']}, not permissive'));
      }
      node.values.forEach(walk);
    } else if (node is List) {
      node.forEach(walk);
    }
  }

  walk(doc);
  return out;
}

/// Every file git would commit in [repo]: tracked plus untracked files
/// that are not ignored.
List<String> gitFiles(String repo) {
  final result = Process.runSync('git', [
    '-C',
    repo,
    'ls-files',
    '-z',
    '--cached',
    '--others',
    '--exclude-standard',
  ], stdoutEncoding: utf8);
  if (result.exitCode != 0) throw StateError('git ls-files failed: ${result.stderr}');
  return {
    for (final p in (result.stdout as String).split('\x00'))
      if (p.isNotEmpty) p,
  }.toList()..sort();
}

/// Checks the git tree of [repo].
List<PrivacyProblem> checkRepo(String repo) => [
  for (final path in gitFiles(repo))
    if (File('$repo/$path').existsSync()) ...checkFile(path, File('$repo/$path').readAsBytesSync(), webBuild: false),
];

/// Checks every file of a `flutter build web` output in [dir].
List<PrivacyProblem> checkWebBuild(String dir) {
  final root = Directory(dir).absolute.path;
  final problems = <PrivacyProblem>[];
  for (final f in Directory(root).listSync(recursive: true, followLinks: false).whereType<File>()) {
    final rel = f.path.substring(root.length).replaceAll('\\', '/').replaceFirst(RegExp('^/'), '');
    problems.addAll(checkFile(rel, f.readAsBytesSync(), webBuild: true));
  }
  return problems;
}

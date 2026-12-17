/// Drafts candidate recipes from a local clone of based.cooking
/// (github.com/LukeSmithxyz/based.cooking, Unlicense).
///
/// Run from `packages/engine`:
///
///     dart run tool/recipes/based_cooking_import.dart [--source DIR] [--out DIR] [--only a,b] [--repo ../..]
///
/// Default source `~/.nouri/downloads/recipes/based.cooking`; default output
/// `~/.nouri/private/recipes/candidates/based-cooking` (drafts are working
/// files, kept out of the repo). Every ingredient must be in
/// `knowledge/recipes/ingredient_map.yaml`; the quality filter's verdict is
/// written into each draft and `REPORT.md`. The clone is read as data only.
library;

import 'dart:io';

import 'src/based_cooking.dart';
import 'src/cli.dart';
import 'src/import_common.dart';

void main(List<String> args) {
  final home = Platform.environment['HOME'] ?? '.';
  final source = option(args, 'source', '$home/.nouri/downloads/recipes/based.cooking');
  final out = option(args, 'out', '${privateRoot()}/recipes/candidates/based-cooking');
  final repo = option(args, 'repo', '../..');
  final only = option(args, 'only', '').split(',').where((s) => s.isNotEmpty).toSet();
  final map = loadMap(repo);
  final dir = Directory('$source/content');
  if (!dir.existsSync()) {
    stderr.writeln('No based.cooking clone at $source');
    exit(2);
  }
  final files = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.md')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  final candidates = <Candidate>[];
  for (final f in files) {
    final stem = f.uri.pathSegments.last.replaceFirst(RegExp(r'\.md$'), '');
    if (stem.startsWith('_') || (only.isNotEmpty && !only.contains(stem))) continue;
    candidates.add(basedCookingCandidate(parseBasedCooking(stem, f.readAsStringSync()), map));
  }
  final results = filterAll(candidates);
  writeCandidates(out, results, private: false, title: 'based.cooking import');
  final passed = results.where((r) => r.$2.isEmpty).length;
  stdout.writeln('$passed of ${results.length} passed; drafts in $out');
}

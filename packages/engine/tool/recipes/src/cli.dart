/// Small helpers shared by the importer command lines.
library;

import 'dart:io';

import 'import_common.dart';

/// The value after `--name`, or [fallback].
String option(List<String> args, String name, String fallback) {
  final i = args.indexOf('--$name');
  return i >= 0 && i + 1 < args.length ? args[i + 1] : fallback;
}

/// Reads the ingredient map of the repo at [repo].
IngredientMap loadMap(String repo) {
  final file = File('$repo/knowledge/recipes/ingredient_map.yaml');
  if (!file.existsSync()) throw ImportError('No ingredient map at ${file.path}');
  return IngredientMap.parse(file.readAsStringSync());
}

/// Runs the quality filter over [candidates] in order, each checked for
/// near-duplicates against those already passed.
List<(Candidate, List<String>)> filterAll(List<Candidate> candidates) {
  final kept = <Candidate>[];
  final out = <(Candidate, List<String>)>[];
  for (final c in candidates) {
    final problems = qualityProblems(c, kept: kept);
    if (problems.isEmpty) kept.add(c);
    out.add((c, problems));
  }
  return out;
}

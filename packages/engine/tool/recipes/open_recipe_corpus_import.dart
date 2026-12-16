/// Drafts candidate recipes from open-recipe-corpus
/// (github.com/Rippy1911/open-recipe-corpus), Polish Wikibooks records only.
/// The data is CC BY-SA 4.0, so drafts go to the private store and never into
/// the repo (0002 audit answer C).
///
/// Run from `packages/engine`:
///
///     dart run tool/recipes/open_recipe_corpus_import.dart [--source DIR] [--out DIR] [--only plwb:1,plwb:2]
///
/// Default source `~/.nouri/downloads/recipes/open-recipe-corpus`; default
/// output `~/.nouri/private/recipes/candidates/open-recipe-corpus`. The tool
/// refuses an output path inside a git working tree.
library;

import 'dart:io';

import 'src/cli.dart';
import 'src/import_common.dart';
import 'src/open_recipe_corpus.dart';

void main(List<String> args) {
  final home = Platform.environment['HOME'] ?? '.';
  final source = option(args, 'source', '$home/.nouri/downloads/recipes/open-recipe-corpus');
  final out = option(args, 'out', '${privateRoot()}/recipes/candidates/open-recipe-corpus');
  final repo = option(args, 'repo', '../..');
  final only = option(args, 'only', '').split(',').where((s) => s.isNotEmpty).toSet();
  final map = loadMap(repo);
  final recipes = File('$source/data/recipes.jsonl');
  final text = File('$source/data/text/pl.jsonl');
  if (!recipes.existsSync() || !text.existsSync()) {
    stderr.writeln('No open-recipe-corpus clone at $source');
    exit(2);
  }
  try {
    refuseRepoPath(out, repoRoot: findRepoRoot());
  } on ImportError catch (e) {
    stderr.writeln(e.message);
    exit(3);
  }
  final records = parseCorpus(recipes.readAsStringSync(), text.readAsStringSync())
    ..sort((a, b) => a.id.compareTo(b.id));
  final candidates = [
    for (final r in records)
      if (only.isEmpty || only.contains(r.id)) corpusCandidate(r, map),
  ];
  final results = filterAll(candidates);
  writeCandidates(out, results, private: true, repoRoot: findRepoRoot(), title: 'open-recipe-corpus import');
  final passed = results.where((r) => r.$2.isEmpty).length;
  stdout.writeln('$passed of ${results.length} passed; drafts in $out');
}

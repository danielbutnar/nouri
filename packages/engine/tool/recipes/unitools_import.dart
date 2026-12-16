/// Drafts candidate recipes from UniTools World Recipes
/// (github.com/farcrak/unitools-recipes, CC BY-SA 4.0). Share-alike: drafts
/// go to the private store and never into the repo (0002 audit answer C).
/// Photos are never imported.
///
/// Run from `packages/engine`:
///
///     dart run tool/recipes/unitools_import.dart [--source DIR] [--out DIR] [--commit SHA] [--only ut-a,ut-b]
///
/// Default source `~/.nouri/downloads/recipes/unitools` (a clone holding
/// `unitools-recipes-v1.json`); default output
/// `~/.nouri/private/recipes/candidates/unitools`. The tool refuses an output
/// path inside a git working tree.
library;

import 'dart:io';

import 'src/cli.dart';
import 'src/import_common.dart';
import 'src/unitools.dart';

void main(List<String> args) {
  final home = Platform.environment['HOME'] ?? '.';
  final source = option(args, 'source', '$home/.nouri/downloads/recipes/unitools');
  final out = option(args, 'out', '${privateRoot()}/recipes/candidates/unitools');
  final repo = option(args, 'repo', '../..');
  final commit = option(args, 'commit', '');
  final only = option(args, 'only', '').split(',').where((s) => s.isNotEmpty).toSet();
  final file = File('$source/unitools-recipes-v1.json');
  if (!file.existsSync()) {
    stderr.writeln('No UniTools clone at $source');
    exit(2);
  }
  try {
    refuseRepoPath(out, repoRoot: findRepoRoot());
    final map = loadMap(repo);
    final data = parseUnitools(file.readAsStringSync());
    final recipes = [...data.recipes]..sort((a, b) => a.slug.compareTo(b.slug));
    final candidates = [
      for (final r in recipes)
        if (only.isEmpty || only.contains('ut-${r.slug}'))
          unitoolsCandidate(r, map, version: data.version, commit: commit.isEmpty ? null : commit),
    ];
    final results = filterAll(candidates);
    writeCandidates(out, results, private: true, repoRoot: findRepoRoot(), title: 'UniTools import');
    final passed = results.where((r) => r.$2.isEmpty).length;
    stdout.writeln('$passed of ${results.length} passed; drafts in $out');
  } on ImportError catch (e) {
    stderr.writeln(e.message);
    exit(3);
  }
}

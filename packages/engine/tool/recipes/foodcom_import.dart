/// Food.com private importer (decision 0008; phase 3 done criterion 3).
///
/// Run from `packages/engine`:
///
///     dart run tool/recipes/foodcom_import.dart --input DIR [--out DIR]
///         [--min-rating 4.5] [--min-ratings 25] [--repo ../..]
///
/// `--input` is a folder with `RAW_recipes.csv` and `RAW_interactions.csv`
/// (the Kaggle "Food.com Recipes and Interactions" layout); it is read as data
/// only. Keeps recipes with a mean rating of at least `--min-rating` from at
/// least `--min-ratings` star ratings (defaults and reasons in
/// `src/foodcom.dart`), every ingredient in the reviewed map and sold
/// everywhere in Romania. Writes one draft per kept recipe and `REPORT.md` to
/// `--out` (default `~/.nouri/private/foodcom/candidates`); refuses any output
/// path inside a git working tree or the repository.
///
/// The next step is manual (0008 conditions): convert each kept recipe's
/// quantities to grams, rewrite its steps in Nouri's own words, keep the
/// source field, store it in the private store, and remove it before any
/// publication.
library;

import 'dart:io';

import 'src/cli.dart';
import 'src/foodcom.dart';
import 'src/import_common.dart';

void main(List<String> args) {
  final input = option(args, 'input', '');
  final out = option(args, 'out', '${privateRoot()}/foodcom/candidates');
  final repo = option(args, 'repo', '../..');
  final minRating = double.parse(option(args, 'min-rating', '$defaultMinMeanRating'));
  final minRatings = int.parse(option(args, 'min-ratings', '$defaultMinRatings'));
  try {
    final kept = runFoodcomImport(
      input: input,
      out: out,
      map: loadMap(repo),
      repoRoot: findRepoRoot() ?? repo,
      minMeanRating: minRating,
      minRatings: minRatings,
    );
    stdout.writeln('$kept recipes kept; drafts in $out');
  } on ImportError catch (e) {
    stderr.writeln(e.message);
    exit(3);
  }
}

/// Runs the import; returns how many recipes were kept. Throws [ImportError]
/// for a missing input or an output path inside a git working tree.
int runFoodcomImport({
  required String input,
  required String out,
  required IngredientMap map,
  required String repoRoot,
  double minMeanRating = defaultMinMeanRating,
  int minRatings = defaultMinRatings,
}) {
  refuseRepoPath(out, repoRoot: repoRoot);
  final recipes = File('$input/RAW_recipes.csv');
  final interactions = File('$input/RAW_interactions.csv');
  if (!recipes.existsSync() || !interactions.existsSync()) {
    throw ImportError('--input must be a folder with RAW_recipes.csv and RAW_interactions.csv (got "$input")');
  }
  final results = filterFoodcom(
    parseFoodcom(recipes.readAsStringSync(), interactions.readAsStringSync()),
    map,
    minMeanRating: minMeanRating,
    minRatings: minRatings,
  );
  Directory(out).createSync(recursive: true);
  final report = StringBuffer('# Food.com import (private)\n\n')
    ..writeln('Thresholds: mean rating >= $minMeanRating from >= $minRatings star ratings; every ingredient mapped and')
    ..writeln('sold everywhere in Romania. Next step is manual: grams, own-words rewrite, source field kept (0008).\n');
  var kept = 0;
  for (final r in results) {
    if (r.kept) {
      kept++;
      File('$out/${r.candidate.id}.yaml').writeAsStringSync(candidateYaml(r.candidate));
    }
    report.writeln('- `${r.candidate.id}` ${r.kept ? 'kept' : 'dropped: ${r.reasons.join('; ')}'}');
  }
  File('$out/REPORT.md').writeAsStringSync(report.toString());
  return kept;
}

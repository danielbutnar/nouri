/// Food.com private import (decision 0008, "Daniel's choices on sources" 2;
/// phase 3 done criterion 3). Reads the Kaggle "Food.com Recipes and
/// Interactions" layout (`RAW_recipes.csv`, `RAW_interactions.csv`) and keeps
/// only well-rated recipes with many ratings whose ingredients are all in the
/// reviewed map and sold everywhere in Romania. The data has no licence:
/// candidates go to the private store only and are removed before any
/// publication.
library;

import '../../src/food_build.dart' show csvRecords;
import 'import_common.dart';

/// Default lowest mean rating kept. Food.com ratings are J-shaped (most
/// recipes have 4-5 stars, research/recipes/q2 §2.3), so only a high mean
/// separates recipes; 4.5 keeps the upper part. A judgement (grade C).
const defaultMinMeanRating = 4.5;

/// Default fewest ratings kept: with 25 ratings one cook's taste or one
/// failed attempt moves the mean by at most 0.2 stars. A judgement (grade C).
const defaultMinRatings = 25;

/// A rating of 0 in RAW_interactions.csv is a review without stars; it is
/// not counted in the mean or the number of ratings.
const _noStars = 0;

/// One Food.com recipe with its rating summary.
class FoodcomRecipe {
  const FoodcomRecipe({
    required this.id,
    required this.name,
    required this.minutes,
    required this.ingredients,
    required this.steps,
    required this.meanRating,
    required this.ratings,
  });

  final int id;
  final String name;
  final int? minutes;
  final List<String> ingredients;
  final List<String> steps;
  final double meanRating;
  final int ratings;
}

/// Parses a Python list literal of strings as Food.com stores them:
/// `['a', "b's", 'c']`. Throws [FormatException] on anything else.
List<String> parsePythonStringList(String text) {
  final s = text.trim();
  if (!s.startsWith('[') || !s.endsWith(']')) throw FormatException('Not a list: $text');
  final out = <String>[];
  var i = 1;
  while (i < s.length - 1) {
    final c = s[i];
    if (c == ' ' || c == ',' || c == '\n') {
      i++;
      continue;
    }
    if (c != "'" && c != '"') throw FormatException('Unexpected "$c" in $text');
    final quote = c;
    final buf = StringBuffer();
    i++;
    while (i < s.length - 1 && s[i] != quote) {
      if (s[i] == r'\' && i + 1 < s.length - 1) {
        i++;
        buf.write(switch (s[i]) {
          'n' => '\n',
          't' => '\t',
          final other => other,
        });
      } else {
        buf.write(s[i]);
      }
      i++;
    }
    if (i >= s.length - 1) throw FormatException('Unclosed string in $text');
    out.add(buf.toString());
    i++;
  }
  return out;
}

/// Mean rating and number of ratings per recipe id, stars 1-5 only.
Map<int, (double, int)> ratingSummary(String interactionsCsv) {
  final sums = <int, int>{};
  final counts = <int, int>{};
  for (final r in csvRecords(interactionsCsv)) {
    final id = int.tryParse(r['recipe_id'] ?? '');
    final rating = int.tryParse(r['rating'] ?? '');
    if (id == null || rating == null || rating == _noStars || rating < 1 || rating > 5) continue;
    sums[id] = (sums[id] ?? 0) + rating;
    counts[id] = (counts[id] ?? 0) + 1;
  }
  return {for (final id in counts.keys) id: (sums[id]! / counts[id]!, counts[id]!)};
}

/// Recipes of `RAW_recipes.csv` with their rating summary (recipes without
/// a star rating are left out).
List<FoodcomRecipe> parseFoodcom(String recipesCsv, String interactionsCsv) {
  final ratings = ratingSummary(interactionsCsv);
  final out = <FoodcomRecipe>[];
  for (final r in csvRecords(recipesCsv)) {
    final id = int.tryParse(r['id'] ?? '');
    if (id == null) continue;
    final summary = ratings[id];
    if (summary == null) continue;
    out.add(
      FoodcomRecipe(
        id: id,
        name: (r['name'] ?? '').trim(),
        minutes: int.tryParse(r['minutes'] ?? ''),
        ingredients: parsePythonStringList(r['ingredients'] ?? '[]'),
        steps: parsePythonStringList(r['steps'] ?? '[]'),
        meanRating: summary.$1,
        ratings: summary.$2,
      ),
    );
  }
  out.sort((a, b) => a.id.compareTo(b.id));
  return out;
}

/// The outcome for one recipe: its draft and why it is dropped (empty when kept).
class FoodcomResult {
  FoodcomResult(this.recipe, this.candidate, this.reasons);
  final FoodcomRecipe recipe;
  final Candidate candidate;
  final List<String> reasons;
  bool get kept => reasons.isEmpty;
}

/// Applies the filter of 0008 (well rated, many ratings, every ingredient
/// mapped and sold everywhere in Romania) plus the general quality filter
/// (at least 3 real steps, no near-duplicates). Food.com lists ingredient
/// names without amounts, so each line is mapped "to taste"-free: the
/// amount check is left to the manual conversion step and only the mapping
/// and availability are checked here.
List<FoodcomResult> filterFoodcom(
  List<FoodcomRecipe> recipes,
  IngredientMap map, {
  double minMeanRating = defaultMinMeanRating,
  int minRatings = defaultMinRatings,
}) {
  final kept = <Candidate>[];
  final out = <FoodcomResult>[];
  for (final r in recipes) {
    final lines = <MappedLine>[];
    for (final name in r.ingredients) {
      final entry = map.find(name);
      lines.add(
        MappedLine(
          parsed: ParsedLine(raw: name, name: name),
          entry: entry,
          grams: null,
          measureValue: null,
          measureUnit: null,
          problem: entry == null ? 'unmapped: "$name"' : null,
        ),
      );
    }
    final candidate = Candidate(
      id: 'foodcom-${r.id}',
      title: r.name,
      lang: 'en',
      sourceName: 'Food.com (Kaggle "Food.com Recipes and Interactions" layout)',
      url: 'https://www.food.com/recipe/${r.id}',
      licence: 'LicenseRef-none-private-use',
      credit: 'Food.com recipe ${r.id}; no licence: private use only (0008), remove before any publication',
      signal: 'rated',
      signalNote: 'Food.com: mean ${r.meanRating.toStringAsFixed(2)} stars from ${r.ratings} ratings.',
      servings: 4,
      minutes: r.minutes,
      lines: lines,
      steps: r.steps,
      extraNotes: [
        'NEXT MANUAL STEP (0008 conditions): give every ingredient its grams (Food.com lists no amounts here),',
        'rewrite the steps in Nouri\'s own words in RO and EN, set servings and tags, and keep this source field.',
      ],
    );
    final reasons = <String>[
      if (r.meanRating < minMeanRating) 'mean rating ${r.meanRating.toStringAsFixed(2)} < $minMeanRating',
      if (r.ratings < minRatings) '${r.ratings} ratings < $minRatings',
      for (final l in lines)
        if (l.problem != null) l.problem!,
      for (final l in lines)
        if (l.entry != null && l.entry!.availability != Availability.everywhere)
          'not sold everywhere in Romania: ${l.entry!.id}',
    ];
    if (reasons.isEmpty) {
      final realSteps = r.steps.where((s) => normaliseName(s).split(' ').length >= 4).length;
      if (realSteps < 3) reasons.add('fewer than 3 real steps ($realSteps)');
      for (final k in kept) {
        final sim = jaccard(candidate.foodIds, k.foodIds);
        if (normaliseName(k.title) == normaliseName(candidate.title) || sim >= 0.8) {
          reasons.add('near-duplicate of ${k.id} (ingredient overlap ${sim.toStringAsFixed(2)})');
          break;
        }
      }
    }
    if (reasons.isEmpty) kept.add(candidate);
    out.add(FoodcomResult(r, candidate, reasons));
  }
  return out;
}

/// based.cooking (github.com/LukeSmithxyz/based.cooking, Unlicense): one
/// Markdown file per recipe with a front matter, an Ingredients list and
/// numbered Directions. The file is read as data only.
library;

import 'import_common.dart';

/// The fields of one based.cooking file.
class BasedCookingRecipe {
  const BasedCookingRecipe({
    required this.stem,
    required this.title,
    required this.date,
    required this.author,
    required this.tags,
    required this.servings,
    required this.minutes,
    required this.ingredients,
    required this.steps,
  });

  final String stem;
  final String title;
  final String? date;
  final String? author;
  final List<String> tags;
  final int? servings;
  final int? minutes;
  final List<String> ingredients;
  final List<String> steps;
}

/// Minutes in "1 hr 25 min", "90 min", "1 hour 20 min", "≈ 30 min", "2 to 4 hours" (lower end).
int? parseMinutes(String text) {
  final t = text.toLowerCase();
  var total = 0;
  var found = false;
  final hours = RegExp(r'(\d+(?:[.,]\d+)?)\s*(?:-\s*\d+\s*|to\s+\d+\s*)?(?:h\b|hr|hour)').firstMatch(t);
  if (hours != null) {
    total += (double.parse(hours[1]!.replaceAll(',', '.')) * 60).round();
    found = true;
  }
  final mins = RegExp(r'(\d+)\s*(?:-\s*\d+\s*)?(?:m\b|min)').firstMatch(t);
  if (mins != null) {
    total += int.parse(mins[1]!);
    found = true;
  }
  return found ? total : null;
}

/// Parses one based.cooking Markdown file.
BasedCookingRecipe parseBasedCooking(String stem, String markdown) {
  final lines = markdown.replaceAll('\r\n', '\n').split('\n');
  String? title;
  String? date;
  String? author;
  var tags = <String>[];
  var i = 0;
  if (lines.isNotEmpty && lines.first.trim() == '---') {
    i = 1;
    while (i < lines.length && lines[i].trim() != '---') {
      final m = RegExp(r'^(\w+):\s*(.*)$').firstMatch(lines[i]);
      if (m != null) {
        final value = m[2]!.trim().replaceAll(RegExp(r'''^["']|["']$'''), '');
        switch (m[1]) {
          case 'title':
            title = value;
          case 'date':
            date = value;
          case 'author':
            author = value;
          case 'tags':
            tags = RegExp(r"'([^']*)'|\x22([^\x22]*)\x22").allMatches(value).map((x) => x[1] ?? x[2]!).toList();
        }
      }
      i++;
    }
    i++;
  }
  int? servings;
  var prep = 0;
  var cook = 0;
  var hasTime = false;
  final ingredients = <String>[];
  final steps = <String>[];
  String? section;
  for (; i < lines.length; i++) {
    final line = lines[i];
    final heading = RegExp(r'^##\s+(.*)$').firstMatch(line);
    if (heading != null) {
      final h = heading[1]!.toLowerCase();
      section = h.contains('ingredient')
          ? 'ingredients'
          : RegExp('direction|instruction|method|preparation|steps').hasMatch(h)
          ? 'steps'
          : 'other';
      continue;
    }
    final meta = line.replaceAll(RegExp(r'[^\x20-\x7E:]'), ' ').toLowerCase();
    if (RegExp(r'^\s*-\s+.*servings?\s*:').hasMatch(meta)) {
      final n = RegExp(r'servings?\s*:\s*(\d+)').firstMatch(meta);
      if (n != null) servings = int.parse(n[1]!);
      continue;
    }
    if (RegExp(r'^\s*-\s+.*prep time\s*:').hasMatch(meta)) {
      prep = parseMinutes(meta.split(':').last) ?? 0;
      hasTime = true;
      continue;
    }
    if (RegExp(r'^\s*-\s+.*cook time\s*:').hasMatch(meta)) {
      cook = parseMinutes(meta.split(':').last) ?? 0;
      hasTime = true;
      continue;
    }
    final bullet = RegExp(r'^\s*[-*+]\s+(.*)$').firstMatch(line);
    final numbered = RegExp(r'^\s*\d+[.)]\s+(.*)$').firstMatch(line);
    if (section == 'ingredients' && bullet != null) ingredients.add(bullet[1]!.trim());
    if (section == 'steps' && (numbered ?? bullet) != null) steps.add((numbered ?? bullet)![1]!.trim());
  }
  return BasedCookingRecipe(
    stem: stem,
    title: title ?? stem,
    date: date,
    author: author,
    tags: tags,
    servings: servings,
    minutes: hasTime && prep + cook > 0 ? prep + cook : null,
    ingredients: ingredients,
    steps: steps,
  );
}

/// The based.cooking file as a candidate. Recipes without a servings line
/// count as 4 servings, noted for the reviewer.
Candidate basedCookingCandidate(BasedCookingRecipe r, IngredientMap map) {
  final servings = r.servings ?? 4;
  final parsed = [
    for (final line in r.ingredients)
      for (final part in splitCombinedLine(line)) parseIngredientLine(part, map.units),
  ];
  final since = r.date == null ? '' : ' since ${r.date}';
  return Candidate(
    id: slugify(r.stem),
    title: r.title,
    lang: 'en',
    sourceName: 'based.cooking',
    url: 'https://based.cooking/${r.stem}/',
    licence: 'Unlicense',
    credit: 'based.cooking${r.author == null ? '' : ', recipe by ${r.author}'} (public domain, Unlicense)',
    signal: 'editor-curated',
    signalNote:
        'Accepted into based.cooking after review by its maintainer (rule: "good traditional and substantial '
        'food"); in the collection$since. No ratings.',
    servings: servings,
    minutes: r.minutes,
    lines: mapLines(parsed, map, servings),
    steps: r.steps,
    extraNotes: [if (r.servings == null) 'servings not given by the source: 4 assumed'],
  );
}

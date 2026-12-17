/// open-recipe-corpus (github.com/Rippy1911/open-recipe-corpus): structured
/// recipes from Polish Wikibooks, CC BY-SA 4.0. `data/recipes.jsonl` holds
/// the amounts, `data/text/pl.jsonl` the Polish names and steps. Only the
/// `pl-wikibooks` records are taken. Share-alike: candidates and recipes go
/// to the private store only (0002 audit answer C).
library;

import 'dart:convert';

import 'import_common.dart';

/// One record of the corpus joined with its Polish text.
class CorpusRecipe {
  const CorpusRecipe({
    required this.id,
    required this.title,
    required this.servings,
    required this.minutes,
    required this.source,
    required this.url,
    required this.historyUrl,
    required this.revision,
    required this.attribution,
    required this.licence,
    required this.lines,
    required this.steps,
  });

  final String id;
  final String title;
  final int servings;
  final int? minutes;

  /// `pl-wikibooks`, `pl-wikisource`, ...
  final String source;
  final String url;
  final String historyUrl;
  final int? revision;
  final String attribution;
  final String licence;
  final List<ParsedLine> lines;
  final List<String> steps;
}

/// Corpus unit ids -> unit words of the ingredient map.
const _corpusUnits = {'g': 'g', 'kg': 'kg', 'ml': 'ml', 'l': 'l', 'tbsp': 'tbsp', 'tsp': 'tsp', 'glass': 'glass'};

/// Joins `recipes.jsonl` and `text/pl.jsonl` (both as text) and returns the
/// records of [source] (default `pl-wikibooks`).
List<CorpusRecipe> parseCorpus(String recipesJsonl, String textJsonl, {String source = 'pl-wikibooks'}) {
  final texts = <String, Map<String, dynamic>>{};
  for (final line in const LineSplitter().convert(textJsonl)) {
    if (line.trim().isEmpty) continue;
    final t = jsonDecode(line) as Map<String, dynamic>;
    texts[t['id'] as String] = t;
  }
  final out = <CorpusRecipe>[];
  for (final line in const LineSplitter().convert(recipesJsonl)) {
    if (line.trim().isEmpty) continue;
    final r = jsonDecode(line) as Map<String, dynamic>;
    final prov = r['provenance'] as Map<String, dynamic>;
    if (prov['source'] != source) continue;
    final text = texts[r['id']];
    if (text == null) continue;
    final amounts = r['ingredients'] as List;
    final names = text['ingredients'] as List;
    if (amounts.length != names.length) continue;
    final lines = <ParsedLine>[];
    for (var i = 0; i < amounts.length; i++) {
      final a = amounts[i] as Map<String, dynamic>;
      final n = names[i] as Map<String, dynamic>;
      final unit = a['unit'] as String?;
      final qty = (a['qty'] as num?)?.toDouble();
      final note = n['note'] as String?;
      final optional = (note ?? '').contains(RegExp('opcjonaln|do wyboru|ewentualnie'));
      lines.add(
        ParsedLine(
          raw: '${qty ?? ''} ${unit ?? ''} ${n['name']}${note == null ? '' : ' ($note)'}'.trim(),
          name: n['name'] as String,
          quantity: unit == 'to_taste' ? null : qty,
          unit: unit == 'pcs' || unit == null || unit == 'to_taste' ? null : (_corpusUnits[unit] ?? unit),
          optional: optional,
        ),
      );
    }
    final time = r['time_min'] as Map<String, dynamic>?;
    final minutes = time == null ? null : ((time['prep'] as num? ?? 0) + (time['cook'] as num? ?? 0)).toInt();
    out.add(
      CorpusRecipe(
        id: r['id'] as String,
        title: text['name'] as String,
        servings: (r['servings'] as num?)?.toInt() ?? 4,
        minutes: minutes == 0 ? null : minutes,
        source: prov['source'] as String,
        url: prov['url'] as String,
        historyUrl: prov['history_url'] as String? ?? '',
        revision: prov['revision'] as int?,
        attribution: prov['attribution'] as String? ?? '',
        licence: prov['license'] as String? ?? '',
        lines: lines,
        steps: [for (final s in text['steps'] as List) s as String],
      ),
    );
  }
  return out;
}

/// The corpus record as a candidate. The link is the exact revision, as the
/// corpus's ATTRIBUTION.md asks.
Candidate corpusCandidate(CorpusRecipe r, IngredientMap map) {
  if (r.licence != 'CC-BY-SA-4.0') throw ImportError('${r.id}: unexpected licence ${r.licence}');
  final permalink = r.revision == null ? r.url : 'https://pl.wikibooks.org/w/index.php?oldid=${r.revision}';
  return Candidate(
    id: 'pl-${slugify(r.title)}',
    title: r.title,
    lang: 'pl',
    sourceName: 'Polish Wikibooks, Książka kucharska, via open-recipe-corpus',
    url: permalink,
    licence: 'CC-BY-SA-4.0',
    credit:
        '${r.attribution}, ${r.url} (authors: ${r.historyUrl}); structured by open-recipe-corpus '
        '(github.com/Rippy1911/open-recipe-corpus); CC BY-SA 4.0',
    signal: 'community-wiki',
    signalNote:
        'Polish Wikibooks cookbook page (revision ${r.revision}), edited by its community; passed the '
        "corpus's validation checks. No ratings.",
    servings: r.servings,
    minutes: r.minutes,
    lines: mapLines(r.lines, map, r.servings),
    steps: r.steps,
  );
}

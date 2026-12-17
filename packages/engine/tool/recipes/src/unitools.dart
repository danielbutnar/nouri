/// UniTools World Recipes (github.com/farcrak/unitools-recipes, also
/// theunitools.com/en/data): 501 home-cooking recipes in English and Russian,
/// amounts in grams or household units, minutes on each step. CC BY-SA 4.0,
/// so candidates and recipes go to the private store only (0002 audit answer
/// C). The dataset's photos carry their own licences and are never imported:
/// this parser does not read the `photo` field.
library;

import 'dart:convert';

import 'import_common.dart';

/// The address the dataset asks to credit (its README, "Stable addresses").
const unitoolsLanding = 'https://theunitools.com/en/data';

/// One UniTools recipe, English text only.
class UnitoolsRecipe {
  const UnitoolsRecipe({
    required this.slug,
    required this.country,
    required this.title,
    required this.nativeName,
    required this.category,
    required this.diets,
    required this.servings,
    required this.minutes,
    required this.lines,
    required this.steps,
    required this.stepMinutes,
  });

  final String slug;
  final String country;
  final String title;
  final String? nativeName;
  final String category;
  final List<String> diets;
  final int servings;
  final int? minutes;
  final List<ParsedLine> lines;
  final List<String> steps;
  final List<int> stepMinutes;
}

/// The dataset's header: version and licence, checked before anything is read.
class UnitoolsDataset {
  const UnitoolsDataset({required this.version, required this.licence, required this.recipes});

  final String version;
  final String licence;
  final List<UnitoolsRecipe> recipes;
}

/// UniTools unit ids -> unit words of the ingredient map; `piece` is a bare
/// count and `toTaste` has no amount.
const _units = {
  'g': 'g',
  'kg': 'kg',
  'ml': 'ml',
  'l': 'l',
  'tbsp': 'tbsp',
  'tsp': 'tsp',
  'clove': 'clove',
  'pinch': 'pinch',
  'sprig': 'sprig',
  'slice': 'slice',
};

/// Parses `unitools-recipes-v1.json` (as text). Throws [ImportError] when the
/// licence is not CC BY-SA 4.0 or a unit is unknown.
UnitoolsDataset parseUnitools(String json) {
  final doc = jsonDecode(json) as Map<String, dynamic>;
  final licence = doc['license'] as String? ?? '';
  if (licence != 'CC BY-SA 4.0') throw ImportError('UniTools: unexpected licence "$licence"');
  final out = <UnitoolsRecipe>[];
  for (final raw in doc['recipes'] as List) {
    final r = raw as Map<String, dynamic>;
    final slug = r['slug'] as String;
    final lines = <ParsedLine>[];
    for (final i in r['ingredients'] as List) {
      final m = i as Map<String, dynamic>;
      final name = (m['name'] as Map)['en'] as String;
      final note = ((m['note'] as Map?)?['en'] as String?) ?? '';
      final unit = m['unit'] as String;
      final qty = (m['quantity'] as num?)?.toDouble();
      final String? word;
      if (unit == 'piece' || unit == 'toTaste') {
        word = null;
      } else {
        word = _units[unit];
        if (word == null) throw ImportError('UniTools $slug: unknown unit "$unit"');
      }
      lines.add(
        ParsedLine(
          raw: '${qty ?? ''} $unit $name${note.isEmpty ? '' : ' ($note)'}'.trim(),
          name: name,
          quantity: unit == 'toTaste' ? null : qty,
          unit: word,
          optional: note.toLowerCase().contains('optional'),
        ),
      );
    }
    final steps = <String>[];
    final stepMinutes = <int>[];
    for (final s in r['steps'] as List) {
      final m = s as Map<String, dynamic>;
      steps.add((m['text'] as Map)['en'] as String);
      stepMinutes.add((m['minutes'] as num?)?.toInt() ?? 0);
    }
    final minutes = ((r['prepMinutes'] as num?) ?? 0) + ((r['cookMinutes'] as num?) ?? 0);
    out.add(
      UnitoolsRecipe(
        slug: slug,
        country: r['country'] as String? ?? '',
        title: (r['name'] as Map)['en'] as String,
        nativeName: r['nativeName'] as String?,
        category: r['category'] as String? ?? '',
        diets: [for (final d in (r['diets'] as List?) ?? const []) d as String],
        servings: (r['baseServings'] as num?)?.toInt() ?? 4,
        minutes: minutes == 0 ? null : minutes.toInt(),
        lines: lines,
        steps: steps,
        stepMinutes: stepMinutes,
      ),
    );
  }
  return UnitoolsDataset(version: doc['version'] as String? ?? '', licence: licence, recipes: out);
}

/// The UniTools recipe as a candidate. [commit] pins the GitHub copy read.
Candidate unitoolsCandidate(UnitoolsRecipe r, IngredientMap map, {required String version, String? commit}) {
  final url = commit == null
      ? unitoolsLanding
      : 'https://github.com/farcrak/unitools-recipes/blob/$commit/unitools-recipes-v1.json';
  return Candidate(
    id: 'ut-${r.slug}',
    title: r.title,
    lang: 'en',
    sourceName: 'UniTools World Recipes',
    url: url,
    licence: 'CC-BY-SA-4.0',
    credit:
        '"${r.title}" (${r.slug}), UniTools World Recipes $version, UniTools — theunitools.com '
        '($unitoolsLanding); CC BY-SA 4.0',
    signal: 'editor-curated',
    signalNote:
        'Traditional dish (${r.country}) chosen and written by the UniTools editor, who keeps the dataset and '
        'corrects it from reported mistakes. No ratings.',
    servings: r.servings,
    minutes: r.minutes,
    lines: mapLines(r.lines, map, r.servings),
    steps: r.steps,
    extraNotes: [
      'category: ${r.category}; diets: ${r.diets.join(', ')}; native name: ${r.nativeName ?? '-'}',
      'step minutes: ${r.stepMinutes.join(', ')}',
    ],
  );
}

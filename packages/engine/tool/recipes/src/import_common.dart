/// Shared parts of Nouri's recipe importers (decision 0008, phase 3 done
/// criteria 2 and 3): the reviewed ingredient map, ingredient-line parsing,
/// conversion to grams, the quality filter, candidate YAML drafts and the
/// guard that keeps private output out of any git repository.
///
/// Nothing here matches an ingredient by similarity: a line is mapped only
/// when its normalised name is listed in `knowledge/recipes/ingredient_map.yaml`
/// (reviewed by hand). An unmapped line makes the recipe fail; it is never
/// guessed.
library;

import 'dart:io';

import 'package:engine/engine.dart' show bonelessIngredient, foldForSearch, minEdibleFraction;
import 'package:yaml/yaml.dart';

/// Thrown when the map or an input breaks a rule.
class ImportError implements Exception {
  ImportError(this.message);
  final String message;
  @override
  String toString() => 'ImportError: $message';
}

// ---------------------------------------------------------------------------
// Private output guard

/// Throws [ImportError] when [path] is inside a git working tree (any
/// ancestor holds `.git`) or inside [repoRoot]. Private recipes (share-alike,
/// Food.com) must never land where `git add` could pick them up.
void refuseRepoPath(String path, {String? repoRoot}) {
  final real = _realPath(path);
  final logical = Uri.file(File(path).absolute.path).normalizePath().toFilePath();
  if (repoRoot != null) {
    for (final root in {
      _realPath(repoRoot),
      Uri.file(Directory(repoRoot).absolute.path).normalizePath().toFilePath(),
    }) {
      final rootSlash = root.endsWith('/') ? root : '$root/';
      for (final p in [real, logical]) {
        if (p == root || p == rootSlash || p.startsWith(rootSlash)) {
          throw ImportError('Refusing to write private data inside the repository: $path');
        }
      }
    }
  }
  // Walk up both the path as written and the path with every symbolic link
  // resolved: a link from the private store into a working tree is refused.
  for (final start in [logical, real]) {
    var dir = Directory(start);
    while (true) {
      if (Directory('${dir.path}/.git').existsSync() || File('${dir.path}/.git').existsSync()) {
        throw ImportError('Refusing to write private data inside a git working tree (${dir.path}): $path');
      }
      final parent = dir.parent;
      if (parent.path == dir.path) break;
      dir = parent;
    }
  }
}

/// [path] made absolute with every symbolic link in its existing part
/// resolved; the part that does not exist yet is appended as written.
String _realPath(String path) {
  final normal = Uri.file(File(path).absolute.path).normalizePath().toFilePath();
  var existing = normal;
  final rest = <String>[];
  while (!FileSystemEntity.isDirectorySync(existing) && !FileSystemEntity.isFileSync(existing)) {
    final parent = File(existing).parent.path;
    if (parent == existing) break;
    rest.insert(0, existing.substring(parent.length).replaceFirst(RegExp('^/'), ''));
    existing = parent;
  }
  final resolved = FileSystemEntity.isDirectorySync(existing)
      ? Directory(existing).resolveSymbolicLinksSync()
      : File(existing).resolveSymbolicLinksSync();
  final joined = [resolved, ...rest].join('/').replaceAll(RegExp('/+'), '/');
  return Uri.file(joined).normalizePath().toFilePath();
}

/// The Nouri repository root, found from [start] upwards by its
/// `knowledge/recipes` folder and `.git`; null when not inside it.
String? findRepoRoot([String? start]) {
  var dir = Directory(start ?? Directory.current.path).absolute;
  while (true) {
    // `.git` is a directory in a clone and a file in a linked worktree.
    final git = Directory('${dir.path}/.git').existsSync() || File('${dir.path}/.git').existsSync();
    if (Directory('${dir.path}/knowledge/recipes').existsSync() && git) {
      return dir.path;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) return null;
    dir = parent;
  }
}

/// `~/.nouri/private`, Nouri's private store (phase 3 contract).
String privateRoot() => '${Platform.environment['HOME'] ?? '.'}/.nouri/private';

// ---------------------------------------------------------------------------
// The ingredient map

/// Where a food can be bought in Romania (research/recipes/q4 §4 rule 3a).
enum Availability { everywhere, bigCities, specialty }

/// One reviewed entry of the ingredient map.
class MapEntry {
  MapEntry({
    required this.id,
    required this.names,
    required this.ro,
    required this.en,
    required this.ciqual,
    required this.taxon,
    required this.shop,
    required this.availability,
    required this.perUnit,
    required this.density,
    required this.tasteGramsPerServing,
    required this.expands,
    this.standInSearched = const [],
    this.saltFloor = false,
    this.edible,
  });

  final String id;

  /// Normalised names (EN, RO, PL) that map to this entry.
  final List<String> names;

  /// Romanian and English display names.
  final String ro;
  final String en;

  /// CIQUAL code; null only for an entry that [expands] into others.
  final int? ciqual;
  final String? taxon;

  /// Shopping class id; null only for water.
  final String? shop;
  final Availability availability;

  /// Grams per counted unit (piece, clove, bunch, slice, can, ...).
  final Map<String, double> perUnit;

  /// Grams per millilitre, for volume measures (cup, tbsp, ml).
  final double? density;

  /// Grams per serving when the source gives no amount ("to taste"); null
  /// when the food needs an amount.
  final double? tasteGramsPerServing;

  /// Entry ids a combined line stands for ("salt and pepper").
  final List<String> expands;

  /// For a stand-in (no exact CIQUAL food): the CIQUAL names searched for
  /// the exact food, lower case. Empty for an exact food.
  final List<String> standInSearched;

  /// The stand-in leaves out salt the real food has: recipe lines get
  /// `salt_floor: true`, so salt per serving is shown as a floor.
  final bool saltFloor;

  /// Edible fraction of the weight as bought, for a food sold with bone;
  /// null when it is all edible. Recipe lines get `edible:` unless the
  /// source line says the bone is gone ([bonelessIngredient]).
  final double? edible;

  bool get isStandIn => standInSearched.isNotEmpty;

  bool get toTasteAllowed => tasteGramsPerServing != null;
}

/// Unit words and their size.
class UnitTable {
  UnitTable({required this.mass, required this.volume, required this.count});

  /// Unit word -> grams.
  final Map<String, double> mass;

  /// Unit word -> millilitres.
  final Map<String, double> volume;

  /// Unit word -> canonical counted unit (`piece`, `clove`, ...).
  final Map<String, String> count;

  bool knows(String word) => mass.containsKey(word) || volume.containsKey(word) || count.containsKey(word);
}

/// The reviewed ingredient map (`knowledge/recipes/ingredient_map.yaml`).
class IngredientMap {
  IngredientMap._(this.entries, this.units, this.descriptors, this._byName, this.ambiguous);

  /// Parses the map. Throws [ImportError] on a repeated name or id, or an
  /// entry that cannot be converted to grams.
  factory IngredientMap.parse(String yamlText) {
    final doc = loadYaml(yamlText);
    if (doc is! YamlMap) throw ImportError('ingredient map: not a map');
    final u = doc['units'] as YamlMap;
    final units = UnitTable(
      mass: {for (final e in (u['mass'] as YamlMap).entries) e.key as String: (e.value as num).toDouble()},
      volume: {for (final e in (u['volume_ml'] as YamlMap).entries) e.key as String: (e.value as num).toDouble()},
      count: {for (final e in (u['count'] as YamlMap).entries) e.key as String: e.value as String},
    );
    final descriptors = {for (final d in doc['descriptors'] as YamlList) normaliseName(d as String)};
    final ambiguous = {for (final a in (doc['ambiguous'] as YamlList?) ?? YamlList()) normaliseName(a as String)};
    final entries = <String, MapEntry>{};
    final byName = <String, MapEntry>{};
    for (final raw in doc['foods'] as YamlList) {
      final m = raw as YamlMap;
      final id = m['id'] as String;
      if (entries.containsKey(id)) throw ImportError('ingredient map: duplicate id $id');
      final per = <String, double>{
        for (final e in ((m['per'] as YamlMap?) ?? YamlMap()).entries) e.key as String: (e.value as num).toDouble(),
      };
      final entry = MapEntry(
        id: id,
        names: [for (final n in m['names'] as YamlList) normaliseName(n as String)],
        ro: m['ro'] as String,
        en: m['en'] as String,
        ciqual: m['ciqual'] as int?,
        taxon: m['taxon'] as String?,
        shop: m['shop'] as String?,
        availability: switch (m['availability'] ?? 'everywhere') {
          'everywhere' => Availability.everywhere,
          'big-cities' => Availability.bigCities,
          'specialty' => Availability.specialty,
          final other => throw ImportError('ingredient map: $id has unknown availability $other'),
        },
        perUnit: per,
        density: (m['density'] as num?)?.toDouble(),
        tasteGramsPerServing: (m['taste_g'] as num?)?.toDouble(),
        expands: [for (final x in (m['expands'] as YamlList?) ?? YamlList()) x as String],
        standInSearched: [for (final x in (m['stand_in'] as YamlList?) ?? YamlList()) x as String],
        saltFloor: m['salt_floor'] == true,
        edible: (m['edible'] as num?)?.toDouble(),
      );
      if (entry.edible case final e? when e < minEdibleFraction || e >= 1) {
        throw ImportError('ingredient map: $id has edible $e, not a fraction from $minEdibleFraction to below 1');
      }
      if (entry.saltFloor && !entry.isStandIn) throw ImportError('ingredient map: $id has salt_floor but no stand_in');
      if (entry.ciqual == null && entry.expands.isEmpty) throw ImportError('ingredient map: $id has no ciqual code');
      for (final k in per.keys) {
        if (!units.count.values.contains(k)) throw ImportError('ingredient map: $id has unknown counted unit $k');
      }
      entries[id] = entry;
      for (final n in entry.names) {
        final other = byName[n];
        if (other != null && other.id != id) {
          throw ImportError('ingredient map: name "$n" is listed for ${other.id} and $id');
        }
        byName[n] = entry;
      }
    }
    for (final a in ambiguous) {
      final listed = byName[a];
      if (listed != null) throw ImportError('ingredient map: ambiguous name "$a" is listed for ${listed.id}');
    }
    for (final e in entries.values) {
      for (final x in e.expands) {
        if (!entries.containsKey(x)) throw ImportError('ingredient map: ${e.id} expands to unknown $x');
      }
    }
    return IngredientMap._(entries, units, descriptors, byName, ambiguous);
  }

  final Map<String, MapEntry> entries;
  final UnitTable units;
  final Set<String> descriptors;
  final Map<String, MapEntry> _byName;

  /// Names that mean different foods in different languages ("bulion": tomato
  /// paste in Romanian, stock in Polish). [find] never maps a line whose name,
  /// or any alternative or comma part of it, is one of these.
  final Set<String> ambiguous;

  /// The entry for a normalised name, by exact lookup only.
  MapEntry? lookup(String normalisedName) => _byName[normalisedName];

  /// The entry for an ingredient name as written: the whole name, then the
  /// part before the first comma, each also with descriptor words dropped.
  /// Exact lookups only, in this fixed order.
  MapEntry? find(String name) {
    final noParens = name.replaceAll(RegExp(r'\([^)]*\)'), ' ');
    final parts = noParens.split(',');
    final candidates = <String>[
      noParens,
      ...parts,
      // "Thyme or Oregano", "tomato paste/puree": each alternative, first one first.
      for (final part in parts) ...part.split(RegExp(r'\s+or\s+|\s+sau\s+|\s+lub\s+|/')),
    ];
    for (final c in candidates) {
      final n = normaliseName(c);
      if (n.isEmpty) continue;
      if (ambiguous.contains(n) || ambiguous.contains(_withoutDescriptors(n))) return null;
    }
    for (final c in candidates) {
      final n = normaliseName(c);
      if (n.isEmpty) continue;
      final direct = _byName[n];
      if (direct != null) return direct;
      final hit = _byName[_withoutDescriptors(n)];
      if (hit != null) return hit;
    }
    return null;
  }

  String _withoutDescriptors(String n) => n.split(' ').where((w) => !descriptors.contains(w)).join(' ');
}

/// Lower case, diacritics folded, punctuation as spaces (the food list's
/// search folding), so "Ceapă" and "ceapa" are the same name.
String normaliseName(String text) =>
    foldForSearch(text.toLowerCase().replaceAll('-', ' ').replaceAll('ą', 'a').replaceAll('ę', 'e'));

// ---------------------------------------------------------------------------
// Ingredient lines

/// An ingredient line split into amount, unit and name.
class ParsedLine {
  const ParsedLine({required this.raw, required this.name, this.quantity, this.unit, this.optional = false});

  final String raw;
  final double? quantity;

  /// The unit word as written, lower case; null for a bare count.
  final String? unit;
  final String name;
  final bool optional;
}

const _vulgar = {'¼': 0.25, '½': 0.5, '¾': 0.75, '⅓': 1 / 3, '⅔': 2 / 3, '⅛': 0.125, '⅕': 0.2};
const _numberWords = {
  'a': 1.0,
  'an': 1.0,
  'one': 1.0,
  'two': 2.0,
  'three': 3.0,
  'four': 4.0,
  'five': 5.0,
  'six': 6.0,
  'half': 0.5,
  'o': 1.0,
  'un': 1.0,
  'una': 1.0,
  'doua': 2.0,
  'doi': 2.0,
  'trei': 3.0,
  'patru': 4.0,
  'jumatate': 0.5,
};

/// One number: "1", "1.5", "1,5", "1/2", "1 1/2", "1-1/2", "½", "1½". A range
/// "4-6" or "4 to 6" gives its middle.
final _num = r'(?:\d+[\s-]+\d+/\d+|\d+/\d+|\d+[¼½¾⅓⅔⅛⅕]|\d+(?:[.,]\d+)?|[¼½¾⅓⅔⅛⅕])';
final _qtyRe = RegExp('^($_num)(?:\\s*(?:-|–|to|or|sau|ori)\\s*($_num))?');

double? parseNumber(String s) {
  final t = s.trim();
  if (_vulgar.containsKey(t)) return _vulgar[t];
  final mixedVulgar = RegExp(r'^(\d+)([¼½¾⅓⅔⅛⅕])$').firstMatch(t);
  if (mixedVulgar != null) return int.parse(mixedVulgar[1]!) + _vulgar[mixedVulgar[2]]!;
  final mixed = RegExp(r'^(\d+)[\s-]+(\d+)/(\d+)$').firstMatch(t);
  if (mixed != null) return int.parse(mixed[1]!) + int.parse(mixed[2]!) / int.parse(mixed[3]!);
  final frac = RegExp(r'^(\d+)/(\d+)$').firstMatch(t);
  if (frac != null) return int.parse(frac[1]!) / int.parse(frac[2]!);
  return double.tryParse(t.replaceAll(',', '.'));
}

/// Splits an ingredient line written as "amount unit name", "name, amount
/// unit" or "name *amount unit*". [units] says which words are units.
ParsedLine parseIngredientLine(String rawLine, UnitTable units) {
  var line = rawLine
      .replaceAllMapped(RegExp(r'\[([^\]]*)\]\([^)]*\)'), (m) => m[1]!) // markdown links
      .replaceAllMapped(RegExp(r'\[\[(?:[^|\]]*\|)?([^\]]*)\]\]'), (m) => m[1]!) // wiki links
      .replaceAll(RegExp(r"'{2,}"), '')
      .replaceAll('\u00a0', ' ')
      .trim();
  final optional = RegExp(r'\boptional\b|\bopțional\b|\bopcjonalnie\b', caseSensitive: false).hasMatch(line);
  // "(optional) ½ teaspoon nutmeg": a leading note in brackets is not part of the amount.
  line = line.replaceFirst(RegExp(r'^\([^)]*\)\s*'), '');
  // "juice of 1 lemon" is lemon juice by the lemon.
  final juice = RegExp(r'^juice of (\d+|one|half|a|an)\s+(lemons?|limes?)\b', caseSensitive: false).firstMatch(line);
  if (juice != null) {
    final n = parseNumber(juice[1]!) ?? _numberWords[juice[1]!.toLowerCase()] ?? 1;
    return ParsedLine(raw: rawLine, quantity: n, name: 'lemon juice', optional: optional);
  }
  // A metric amount in brackets or after a slash wins over a US one before it:
  // "1 pound (500g) spaghetti", "32 oz / 950ml chicken stock".
  final metric = RegExp(
    r'(?:\(\s*(?:about |~)?(\d+(?:[.,]\d+)?)\s*(g|grams|kg|ml|l|liters|litres)\s*\)|/\s*(\d+(?:[.,]\d+)?)\s*(g|grams|kg|ml|l|liters|litres)\b)',
    caseSensitive: false,
  ).firstMatch(line);
  if (metric != null) {
    final before = line.substring(0, metric.start).trim();
    final after = line.substring(metric.end).trim();
    final rest = _dropLeadingAmount(before, units);
    final name = [rest, after].where((s) => s.isNotEmpty).join(' ');
    return ParsedLine(
      raw: rawLine,
      quantity: parseNumber(metric[1] ?? metric[3]!),
      unit: normaliseName(metric[2] ?? metric[4]!),
      name: name,
      optional: optional,
    );
  }
  // "Water *3 dl*".
  final starred = RegExp(r'^(.*?)\s*\*([^*]+)\*\s*$').firstMatch(line);
  if (starred != null) {
    final inner = parseIngredientLine(starred[2]!, units);
    if (inner.quantity != null) {
      return ParsedLine(
        raw: rawLine,
        quantity: inner.quantity,
        unit: inner.unit,
        name: starred[1]!,
        optional: optional,
      );
    }
  }
  line = line.replaceFirst(RegExp(r'^(around|about|approx\.?|aprox\.?|circa|~|≈)\s*', caseSensitive: false), '');
  final lead = _leadingAmount(line, units);
  if (lead != null) {
    return ParsedLine(raw: rawLine, quantity: lead.$1, unit: lead.$2, name: lead.$3, optional: optional);
  }
  // "Lentils, 2 cups" or "Greek yogurt, 2 cups".
  final comma = line.lastIndexOf(',');
  if (comma > 0) {
    final tail = _leadingAmount(line.substring(comma + 1).trim(), units);
    if (tail != null && tail.$3.split(' ').length <= 2) {
      return ParsedLine(
        raw: rawLine,
        quantity: tail.$1,
        unit: tail.$2,
        name: line.substring(0, comma).trim(),
        optional: optional,
      );
    }
  }
  return ParsedLine(raw: rawLine, name: line, optional: optional);
}

/// Splits a line that joins two amounts with "+": "8 cups broth + 2 cups water".
List<String> splitCombinedLine(String line) => line.split(RegExp(r'\s\+\s(?=\d)'));

String _dropLeadingAmount(String text, UnitTable units) => _leadingAmount(text, units)?.$3 ?? text;

(double, String?, String)? _leadingAmount(String text, UnitTable units) {
  var t = text.trim();
  double? qty;
  final m = _qtyRe.firstMatch(t);
  if (m != null) {
    final a = parseNumber(m[1]!);
    final b = m[2] == null ? null : parseNumber(m[2]!);
    if (a == null) return null;
    qty = b == null ? a : (a + b) / 2;
    t = t.substring(m.end).trim();
  } else {
    final word = RegExp(r'^([A-Za-zăâîșțĂÂÎȘȚ]+)\s+').firstMatch(t);
    final value = word == null ? null : _numberWords[normaliseName(word[1]!)];
    if (value == null) return null;
    final rest = t.substring(word!.end).trim();
    // "a pinch", "a dash": a number word must be followed by a unit or a name.
    if (rest.isEmpty) return null;
    qty = value;
    t = rest;
  }
  // "2 x 400g tins", "1 15oz can": the size of each can or pack.
  final size = RegExp(
    r'^(?:x\s*)?(\d+(?:[.,]\d+)?)\s*(oz|g|ml)\b\s*(?:large\s+|small\s+)?(?:cans?\b|tinned\b|tins?\b|jars?\b|packs?\b)?\s*(?:of\s+)?',
    caseSensitive: false,
  ).firstMatch(t);
  if (size != null &&
      (t.toLowerCase().startsWith('x') || RegExp(r'cans?|tinned|tins?|jars?|packs?').hasMatch(size[0]!))) {
    final each = double.parse(size[1]!.replaceAll(',', '.'));
    final grams = switch (size[2]!.toLowerCase()) {
      'oz' => each * 28.35,
      _ => each,
    };
    return (qty * grams, size[2]!.toLowerCase() == 'ml' ? 'ml' : 'g', t.substring(size.end).trim());
  }
  // "500g", "2tbsp": a unit glued to the number.
  final glued = RegExp(r'^(\p{L}+)\.?(?:\s+|$)(?:of\s+|de\s+)?', unicode: true).firstMatch(t);
  if (glued != null) {
    // "T" is a tablespoon and "t" a teaspoon: decided before case folding.
    final word = switch (glued[1]!) {
      'T' => 'tbsp',
      't' => 'tsp',
      final w => normaliseName(w),
    };
    if (units.knows(word)) return (qty, word, t.substring(glued.end).trim());
  }
  return (qty, null, t.replaceFirst(RegExp(r'^(of|de)\s+'), '').trim());
}

/// A line resolved against the map: entry, grams and the household measure.
class MappedLine {
  MappedLine({
    required this.parsed,
    required this.entry,
    required this.grams,
    required this.measureValue,
    required this.measureUnit,
    required this.problem,
  });

  final ParsedLine parsed;
  final MapEntry? entry;

  /// Grams for the whole recipe; null when it cannot be worked out.
  final double? grams;
  final double? measureValue;
  final String? measureUnit;

  /// Why the line cannot be used as it is; null when it can.
  final String? problem;

  bool get toTaste => parsed.quantity == null;
}

/// The edible fraction a draft line gets: the map entry's, unless the
/// source line says the bone is gone ("boneless chicken thighs").
double? lineEdible(MappedLine line) {
  final e = line.entry?.edible;
  if (e == null || bonelessIngredient.hasMatch(line.parsed.raw)) return null;
  return e;
}

String edibleText(MappedLine line) => switch (lineEdible(line)) {
  final f? => ', edible: $f',
  null => '',
};

/// Schema measure units for the unit words of the map.
const _schemaUnit = {
  'g': 'g',
  'kg': 'kg',
  'ml': 'ml',
  'l': 'l',
  'cup': 'cup',
  'tbsp': 'tbsp',
  'tsp': 'tsp',
  'piece': 'piece',
  'clove': 'clove',
  'slice': 'slice',
  'bunch': 'bunch',
  'sprig': 'sprig',
  'pinch': 'pinch',
  'can': 'can',
  'leaf': 'leaf',
};

/// Resolves [lines] for a recipe of [servings] portions. Combined lines
/// ("salt and pepper") expand into their entries.
List<MappedLine> mapLines(List<ParsedLine> lines, IngredientMap map, int servings) {
  final out = <MappedLine>[];
  for (final p in lines) {
    final entry = map.find(p.name);
    if (entry == null) {
      out.add(
        MappedLine(
          parsed: p,
          entry: null,
          grams: null,
          measureValue: null,
          measureUnit: null,
          problem: p.optional ? 'optional, unmapped (left out): "${p.name}"' : 'unmapped: "${p.name}"',
        ),
      );
      continue;
    }
    if (entry.expands.isNotEmpty) {
      for (final id in entry.expands) {
        final part = map.entries[id]!;
        out.add(_resolve(ParsedLine(raw: p.raw, name: part.en, optional: p.optional), part, map, servings));
      }
      continue;
    }
    out.add(_resolve(p, entry, map, servings));
  }
  return out;
}

MappedLine _resolve(ParsedLine p, MapEntry e, IngredientMap map, int servings) {
  MappedLine line(double? g, double? v, String? u, String? problem) =>
      MappedLine(parsed: p, entry: e, grams: g, measureValue: v, measureUnit: u, problem: problem);
  final q = p.quantity;
  if (q == null) {
    if (e.toTasteAllowed) {
      final g = e.tasteGramsPerServing! * servings;
      return line(g, g, 'g', null);
    }
    if (p.optional) return line(null, null, null, 'optional, no amount (left out)');
    return line(null, null, null, 'no amount for "${p.name}"');
  }
  final unit = p.unit;
  if (unit == null) {
    final g = e.perUnit['piece'];
    if (g == null) return line(null, q, 'piece', 'no grams per piece for ${e.id}');
    return line(q * g, q, 'piece', null);
  }
  final mass = map.units.mass[unit];
  if (mass != null) {
    final g = q * mass;
    return mass == 1000 ? line(g, q, 'kg', null) : line(g, g, 'g', null);
  }
  final ml = map.units.volume[unit];
  if (ml != null) {
    final schema = switch (unit) {
      'cup' || 'cups' || 'cana' || 'cani' => 'cup',
      'tbsp' || 'tablespoon' || 'tablespoons' || 'lingura' || 'linguri' => 'tbsp',
      'tsp' || 'teaspoon' || 'teaspoons' || 'lingurita' || 'lingurite' => 'tsp',
      'l' || 'liter' || 'liters' || 'litre' || 'litres' || 'litru' || 'litri' => 'l',
      _ => 'ml',
    };
    final perUnit = e.perUnit[schema];
    if (perUnit != null) return line(q * perUnit, q, schema, null);
    if (e.density == null) return line(null, q, schema, 'no density for ${e.id} (measured by volume)');
    final g = q * ml * e.density!;
    return line(g, schema == 'ml' ? q * ml : q, schema == 'ml' ? 'ml' : schema, null);
  }
  final counted = map.units.count[unit];
  if (counted != null) {
    final g = e.perUnit[counted];
    if (g == null) return line(null, q, counted, 'no grams per $counted for ${e.id}');
    return line(q * g, q, _schemaUnit[counted] ?? 'piece', null);
  }
  return line(null, q, null, 'unknown unit "$unit"');
}

// ---------------------------------------------------------------------------
// Candidates and the quality filter

/// A recipe drafted by an importer, before Nouri's translation and rewrite.
class Candidate {
  Candidate({
    required this.id,
    required this.title,
    required this.lang,
    required this.sourceName,
    required this.url,
    required this.licence,
    required this.credit,
    required this.signal,
    required this.signalNote,
    required this.servings,
    required this.minutes,
    required this.lines,
    required this.steps,
    this.extraNotes = const [],
  });

  final String id;
  final String title;

  /// Language of [steps] and [title]: `en`, `ro` or `pl`.
  final String lang;
  final String sourceName;
  final String url;

  /// SPDX id.
  final String licence;
  final String credit;

  /// Quality signal id (schema), or null when the source gives none.
  final String? signal;
  final String signalNote;
  final int servings;
  final int? minutes;
  final List<MappedLine> lines;
  final List<String> steps;
  final List<String> extraNotes;

  /// Map entry ids of the used (non-optional, mapped) lines.
  Set<String> get foodIds => {
    for (final l in lines)
      if (l.entry != null && l.problem == null) l.entry!.id,
  };
}

/// Why a candidate fails the quality filter; empty when it passes.
///
/// The filter (task for done criterion 2; research/recipes/q5 §4, q4 §4):
/// complete amounts (only salt, pepper, spices, herbs and water may be "to
/// taste"; optional lines without an amount are left out), at least 3 real
/// steps, every ingredient mapped and sold everywhere in Romania, a real
/// quality signal, and no near-duplicate of a recipe already kept.
List<String> qualityProblems(Candidate c, {List<Candidate> kept = const [], double duplicateAt = 0.8}) {
  final out = <String>[];
  for (final l in c.lines) {
    final p = l.problem;
    if (p == null) continue;
    if (p.startsWith('optional,')) continue;
    out.add(p);
  }
  for (final l in c.lines) {
    final e = l.entry;
    if (e != null && e.availability != Availability.everywhere) {
      out.add('not sold everywhere in Romania: ${e.id} (${e.availability.name})');
    }
  }
  final realSteps = c.steps.where((s) => normaliseName(s).split(' ').length >= 4).length;
  if (realSteps < 3) out.add('fewer than 3 real steps ($realSteps)');
  if (c.signal == null || c.signalNote.trim().isEmpty) out.add('no quality signal');
  if (!c.lines.any((l) => l.problem == null && l.entry?.id != 'water')) out.add('no usable ingredient');
  for (final k in kept) {
    final sim = jaccard(c.foodIds, k.foodIds);
    if (normaliseName(k.title) == normaliseName(c.title) || sim >= duplicateAt) {
      out.add('near-duplicate of ${k.id} (ingredient overlap ${sim.toStringAsFixed(2)})');
      break;
    }
  }
  return out;
}

/// |a ∩ b| / |a ∪ b|; 0 for two empty sets.
double jaccard(Set<String> a, Set<String> b) {
  final union = a.union(b).length;
  return union == 0 ? 0 : a.intersection(b).length / union;
}

/// A kebab id from a title.
String slugify(String title) {
  final s = normaliseName(title).replaceAll(' ', '-');
  return s.isEmpty ? 'recipe' : s;
}

// ---------------------------------------------------------------------------
// Candidate YAML

String _q(String s) {
  final escaped = s.replaceAll(r'\', r'\\').replaceAll('"', r'\"').replaceAll('\n', ' ');
  return '"$escaped"';
}

String _n(double v) {
  final r = (v * 10).round() / 10;
  return r == r.roundToDouble() ? r.toInt().toString() : r.toString();
}

/// A draft in the recipe schema. Text in the source language goes where the
/// schema wants RO and EN; the reviewer (an LLM, then a person) writes the
/// translation and rewrite and records it in `source.changes`.
String candidateYaml(Candidate c, {List<String> problems = const []}) {
  final b = StringBuffer()
    ..writeln('# DRAFT from ${c.sourceName}. Not a Nouri recipe yet: translate and rewrite in Nouri\'s own words,')
    ..writeln('# check every amount, set fast/pregnancy/meals/level by hand, and record each change in source.changes.')
    ..writeln(problems.isEmpty ? '# Quality filter: passed.' : '# Quality filter: FAILED: ${problems.join('; ')}')
    ..writeln('id: ${c.id}')
    ..writeln('name: {ro: ${_q(c.lang == 'ro' ? c.title : 'TODO')}, en: ${_q(c.lang == 'en' ? c.title : 'TODO')}}')
    ..writeln('subtitle: {ro: "TODO", en: "TODO"}')
    ..writeln('source:')
    ..writeln('  name: ${_q(c.sourceName)}')
    ..writeln('  url: ${_q(c.url)}')
    ..writeln('  licence: ${c.licence}')
    ..writeln('  credit: ${_q(c.credit)}')
    ..writeln('  changed: true')
    ..writeln('  changes: ["TODO"]')
    ..writeln('quality: {signal: ${c.signal ?? 'TODO'}, note: ${_q(c.signalNote)}}')
    ..writeln('servings: ${c.servings}')
    ..writeln('minutes: ${c.minutes ?? 'TODO'}')
    ..writeln('level: TODO')
    ..writeln('meals: [TODO]')
    ..writeln('fast: TODO')
    ..writeln('pregnancy_safe: TODO')
    ..writeln('equipment: []')
    ..writeln('ingredients:');
  for (final l in c.lines) {
    final e = l.entry;
    if (e == null) {
      b.writeln('  # UNMAPPED: ${_q(l.parsed.raw)}');
      continue;
    }
    if (l.problem != null) b.writeln('  # ${l.problem}');
    b.writeln(
      '  - {food: ${e.ciqual == null ? 'TODO' : 'ciqual:${e.ciqual}'}, taxon: ${e.taxon ?? 'null'}, '
      'shop: ${e.shop ?? 'null'}, g: ${l.grams == null ? 'TODO' : _n(l.grams!)}, '
      'measure: {value: ${l.measureValue == null ? 'TODO' : _n(l.measureValue!)}, unit: ${l.measureUnit ?? 'TODO'}}, '
      'name: {ro: ${_q(e.ro)}, en: ${_q(e.en)}}, optional: ${l.parsed.optional}${e.saltFloor ? ', salt_floor: true' : ''}'
      '${edibleText(l)}}'
      '  # ${l.parsed.raw}',
    );
  }
  b.writeln('steps:');
  for (final s in c.steps) {
    final text = _q(s);
    b.writeln('  - {ro: ${c.lang == 'ro' ? text : '"TODO"'}, en: ${c.lang == 'en' ? text : '"TODO"'}, timer_min: 0}');
    if (c.lang == 'pl') b.writeln('    # pl: $text');
  }
  b.writeln('romania: {available: ${c.lines.every((l) => l.entry?.availability != Availability.specialty)}, note: ""}');
  for (final n in c.extraNotes) {
    b.writeln('# $n');
  }
  return b.toString();
}

/// Writes one draft per candidate into [dir] and a `REPORT.md` of who
/// passed. With [private], [dir] must be outside every git working tree.
void writeCandidates(
  String dir,
  List<(Candidate, List<String>)> results, {
  required bool private,
  String? repoRoot,
  String title = 'Import report',
}) {
  if (private) refuseRepoPath(dir, repoRoot: repoRoot);
  Directory(dir).createSync(recursive: true);
  final report = StringBuffer('# $title\n\n');
  final passed = results.where((r) => r.$2.isEmpty).length;
  report.writeln('$passed of ${results.length} candidates passed the quality filter.\n');
  for (final (c, problems) in results) {
    File('$dir/${c.id}.yaml').writeAsStringSync(candidateYaml(c, problems: problems));
    report.writeln('- `${c.id}` ${problems.isEmpty ? 'passed' : 'failed: ${problems.join('; ')}'}');
  }
  File('$dir/REPORT.md').writeAsStringSync(report.toString());
}

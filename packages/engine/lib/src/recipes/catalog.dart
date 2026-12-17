/// Nouri's recipe catalogue (decision 0008): established recipes from open
/// collections, kept as YAML in `knowledge/recipes/` and compiled to
/// `app/assets/data/recipes.json` (format `nouri-recipes/1`). Share-alike
/// recipes live outside the repo and reach the app as a private pack in the
/// same format.
///
/// This file holds the data model and the schema check. What the engine
/// computes from a recipe (nutrients per serving, allergens, the fast-day
/// and pregnancy checks) is in `facts.dart`.
library;

import '../models/dish.dart';

/// The format id of a compiled recipe file or private recipe pack.
const recipeFormat = 'nouri-recipes/1';

/// Licences whose recipes may be committed and deployed (Daniel, 0002 audit
/// answer C): public domain, CC0, Unlicense, MIT, CC BY. SPDX ids.
///
/// `LicenseRef-nouri-own`: Nouri's own text of a classic dish (Daniel,
/// 2026-12-17, the exception for classic Romanian staples with no permissive
/// source; 0008). The dish and method are traditional and free; the wording
/// is Nouri's, written as the consensus of several established versions that
/// were read, never copied. It may be committed and deployed.
const permissiveLicences = {
  'public-domain',
  'CC0-1.0',
  'Unlicense',
  'MIT',
  'CC-BY-3.0',
  'CC-BY-4.0',
  'LicenseRef-nouri-own',
};

/// Share-alike licences: their recipes go to the private store only and are
/// never committed or deployed.
const shareAlikeLicences = {'CC-BY-SA-3.0', 'CC-BY-SA-4.0'};

/// No licence: kept for private use only (Food.com, 0008 "Daniel's choices on
/// sources" 2). Such recipes live in the private store and reach the app only
/// in a private pack; they are removed before any publication.
const privateUseLicences = {'LicenseRef-none-private-use'};

/// Every licence the schema accepts.
const knownLicences = {...permissiveLicences, ...shareAlikeLicences, ...privateUseLicences};

/// The source's evidence of taste (0008, Daniel's direction).
enum QualitySignal {
  /// Rated by many people (ratings and reviews).
  rated,

  /// Developed and tested by a test kitchen or a public food body.
  testKitchen,

  /// A cook's own recipe, iterated and documented by them.
  authorIterated,

  /// Accepted into a curated collection after review by its editor.
  editorCurated,

  /// A long-lived community wiki page, edited by several people.
  communityWiki,

  /// A classic dish written by Nouri as the consensus of several well-rated
  /// established versions, listed as references (0008, the exception for
  /// classic Romanian staples, 2026-12-17): "classic recipe, Nouri's
  /// version". The taste evidence is the dish's long use and the ratings of
  /// those versions, not of Nouri's text.
  classicConsensus,
}

/// The fast-day types of the Romanian Orthodox calendar (0002), from the
/// strictest: [strict] (no animal food and no oil) ⊂ [oil] (oil and wine
/// allowed) ⊂ [fish] (fish allowed) ⊂ [none] (not a fast-day dish).
enum FastType {
  strict,
  oil,
  fish,
  none;

  /// Whether a dish of this type may be eaten on a day of type [day].
  bool fitsDay(FastType day) => index <= day.index;
}

/// Meal slots a recipe suits (0013 Q2: one main meal a day, dinner first).
/// [side]: a side dish or starter, never planned on its own as a meal.
enum MealType { dinner, lunch, breakfast, snack, side }

/// Kitchen equipment a recipe needs beyond hob, pot and pan.
const knownEquipment = {
  'hob',
  'pot',
  'pan',
  'oven',
  'baking-dish',
  'grater',
  'blender',
  'sieve',
  'whisk',
  'mixer',
  'rolling-pin',
  'steamer',
  'slow-cooker',
};

/// Units a household measure may be given in.
/// The smallest edible fraction an ingredient line may give (`edible`).
/// Lower would be a whole fish or a carcass, which no recipe line uses yet.
const minEdibleFraction = 0.4;

/// Names (EN, RO, PL) of a food bought with bone: such a line needs an
/// `edible` fraction, unless [bonelessIngredient] says the bone is gone.
final boneInIngredient = RegExp(
  r'\bbone-in\b|\bon the bone\b|\bwith bone\b|\bcu os\b|\bz kości\b|\bz koscia\b'
  r'|\bchicken (legs?|thighs?|drumsticks?|wings?)\b|\bpulp(e|ă)\s.*\bpui\b|\baripioare\b|\budk[aio]\b',
  caseSensitive: false,
);

/// Words that say the bone was taken out ("boned chicken leg meat").
final bonelessIngredient = RegExp(
  r'\bboned\b|\bboneless\b|\bdezosat|\bfără os\b|\bbez kości|\bfillets?\b|\bfileu\b',
  caseSensitive: false,
);

/// True when the line [name] is a food bought with bone that is not boned.
bool namesBoneIn(String name) => boneInIngredient.hasMatch(name) && !bonelessIngredient.hasMatch(name);

/// A step (EN or RO) that tells the cook to take the bone out at home
/// ("Bone the chicken legs", "Dezosează pulpele"): the meat is then bought
/// with bone, so a boned name on its line would buy too little.
final bonesAtHomeStep = RegExp(r'\bbone (the|them|it)\b|\bdezoseaz|\bdezosează', caseSensitive: false);

const knownMeasureUnits = {
  'g',
  'kg',
  'ml',
  'l',
  'piece',
  'clove',
  'slice',
  'bunch',
  'sprig',
  'tbsp',
  'tsp',
  'cup',
  'pinch',
  'can',
  'leaf',
};

/// A RO/EN pair of texts.
class RecipeText {
  const RecipeText(this.ro, this.en);

  final String ro;
  final String en;

  Map<String, Object?> toJson() => {'ro': ro, 'en': en};
}

/// Where a recipe comes from and under which licence (0008: credit, source,
/// licence and "changed" fields on every recipe).
class RecipeSource {
  const RecipeSource({
    required this.name,
    required this.url,
    required this.licence,
    required this.credit,
    required this.changed,
    required this.changes,
  });

  final String name;
  final String url;

  /// SPDX id, one of [knownLicences].
  final String licence;
  final String credit;
  final bool changed;

  /// What Nouri changed (translation, conversion to grams, small health changes).
  final List<String> changes;

  bool get isPermissive => permissiveLicences.contains(licence);
  bool get isShareAlike => shareAlikeLicences.contains(licence);
  bool get isPrivateUse => privateUseLicences.contains(licence);

  Map<String, Object?> toJson() => {
    'name': name,
    'url': url,
    'licence': licence,
    'credit': credit,
    'changed': changed,
    'changes': changes,
  };
}

/// A cook-test by a person (the README's quality ladder).
class CookTest {
  const CookTest({required this.by, required this.on, required this.verdict});

  final String by;

  /// ISO date.
  final String on;

  /// `again` (would make it again), `fix` (needs a change) or `drop`.
  final String verdict;

  Map<String, Object?> toJson() => {'by': by, 'on': on, 'verdict': verdict};
}

/// The source's taste evidence and Nouri's own cook-tests.
class RecipeQuality {
  const RecipeQuality({required this.signal, required this.note, this.cookTests = const []});

  final QualitySignal signal;
  final String note;
  final List<CookTest> cookTests;

  /// `cook-tested` once a person cooked it and would make it again,
  /// otherwise `checked-not-cooked` (knowledge/recipes/README.md).
  String get ladder => cookTests.any((t) => t.verdict == 'again') ? 'cook-tested' : 'checked-not-cooked';

  Map<String, Object?> toJson() => {
    'signal': _signalIds[signal],
    'note': note,
    if (cookTests.isNotEmpty) 'cook_tests': [for (final t in cookTests) t.toJson()],
  };
}

/// A household measure: 2 tbsp, 1 piece, 400 g.
class Measure {
  const Measure(this.value, this.unit);

  final double value;
  final String unit;

  Map<String, Object?> toJson() => {'value': _num(value), 'unit': unit};
}

/// One ingredient line.
class CatalogIngredient {
  const CatalogIngredient({
    required this.food,
    required this.taxon,
    required this.shop,
    required this.grams,
    required this.measure,
    required this.name,
    required this.optional,
    this.saltFloor = false,
    this.edible,
    this.discarded = false,
  });

  /// CIQUAL code (the food id everywhere, `ciqual:<code>` in YAML).
  final int food;

  /// Food-list id (taxonomy), or null where the list has no such food.
  final String? taxon;

  /// Shopping class id, or null for water.
  final String? shop;

  /// Grams as bought (raw unless the food says cooked): what the shopping
  /// list buys. For a food bought with bone, this includes the bone; see
  /// [edible].
  final double grams;
  final Measure measure;
  final RecipeText name;
  final bool optional;

  /// True when [food] is a stand-in that leaves out salt the real food has
  /// (sauerkraut's brine, a smoked cure; ingredient map `salt_floor`): the
  /// recipe's salt and sodium are then a floor, never an exact number.
  final bool saltFloor;

  /// The edible fraction of [grams] (0 < edible < 1) for a food bought with
  /// parts nobody eats (bone-in chicken legs), whose CIQUAL values are per
  /// 100 g edible part (0006). Null when the grams are all edible.
  final double? edible;

  /// True when the line is used in cooking and then thrown away (salt in
  /// soaking water that is drained): it is bought, never eaten. Its
  /// nutrients are not summed, and each nutrient it has becomes a floor per
  /// serving, as an unknown part may stay in the food.
  final bool discarded;

  /// The grams the nutrients are summed over: the edible part of [grams].
  double get edibleGrams => grams * (edible ?? 1);

  Map<String, Object?> toJson() => {
    'food': 'ciqual:$food',
    'taxon': taxon,
    'shop': shop,
    'g': _num(grams),
    'measure': measure.toJson(),
    'name': name.toJson(),
    'optional': optional,
    if (saltFloor) 'salt_floor': true,
    if (edible != null) 'edible': _num(edible!),
    if (discarded) 'discarded': true,
  };
}

/// One method step in both languages.
class CatalogStep {
  const CatalogStep({required this.ro, required this.en, required this.timerMinutes});

  final String ro;
  final String en;
  final int timerMinutes;

  Map<String, Object?> toJson() => {'ro': ro, 'en': en, 'timer_min': timerMinutes};
}

/// A recipe as the schema in `knowledge/recipes/README.md` describes it.
class CatalogRecipe {
  const CatalogRecipe({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.source,
    required this.quality,
    required this.servings,
    required this.minutes,
    required this.level,
    required this.meals,
    required this.fast,
    required this.pregnancySafe,
    required this.equipment,
    required this.ingredients,
    required this.steps,
    required this.availableInRomania,
    required this.romaniaNote,
  });

  /// Reads a recipe map (decoded YAML or JSON). Throws [RecipeFormatException]
  /// listing every schema error.
  factory CatalogRecipe.fromMap(Map<Object?, Object?> map) {
    final errors = recipeSchemaErrors(map);
    if (errors.isNotEmpty) throw RecipeFormatException(map['id']?.toString() ?? '?', errors);
    RecipeText bi(Object? v) => RecipeText((v as Map)['ro'] as String, v['en'] as String);
    final source = map['source'] as Map;
    final quality = map['quality'] as Map;
    final romania = map['romania'] as Map;
    return CatalogRecipe(
      id: map['id'] as String,
      name: bi(map['name']),
      subtitle: bi(map['subtitle']),
      source: RecipeSource(
        name: source['name'] as String,
        url: source['url'] as String,
        licence: source['licence'] as String,
        credit: source['credit'] as String,
        changed: source['changed'] as bool,
        changes: [for (final c in (source['changes'] as List? ?? const [])) c as String],
      ),
      quality: RecipeQuality(
        signal: _signalFromId[quality['signal']]!,
        note: quality['note'] as String,
        cookTests: [
          for (final t in (quality['cook_tests'] as List? ?? const []))
            CookTest(by: (t as Map)['by'] as String, on: t['on'] as String, verdict: t['verdict'] as String),
        ],
      ),
      servings: map['servings'] as int,
      minutes: map['minutes'] as int,
      level: Level.values.byName(map['level'] as String),
      meals: [for (final m in map['meals'] as List) MealType.values.byName(m as String)],
      fast: FastType.values.byName(map['fast'] as String),
      pregnancySafe: map['pregnancy_safe'] as bool,
      equipment: [for (final e in map['equipment'] as List) e as String],
      ingredients: [
        for (final raw in map['ingredients'] as List)
          CatalogIngredient(
            food: _foodCode((raw as Map)['food'])!,
            taxon: raw['taxon'] as String?,
            shop: raw['shop'] as String?,
            grams: (raw['g'] as num).toDouble(),
            measure: Measure(
              ((raw['measure'] as Map)['value'] as num).toDouble(),
              (raw['measure'] as Map)['unit'] as String,
            ),
            name: bi(raw['name']),
            optional: raw['optional'] as bool,
            saltFloor: raw['salt_floor'] as bool? ?? false,
            edible: (raw['edible'] as num?)?.toDouble(),
            discarded: raw['discarded'] as bool? ?? false,
          ),
      ],
      steps: [
        for (final raw in map['steps'] as List)
          CatalogStep(ro: (raw as Map)['ro'] as String, en: raw['en'] as String, timerMinutes: raw['timer_min'] as int),
      ],
      availableInRomania: romania['available'] as bool,
      romaniaNote: romania['note'] as String,
    );
  }

  final String id;
  final RecipeText name;
  final RecipeText subtitle;
  final RecipeSource source;
  final RecipeQuality quality;
  final int servings;
  final int minutes;
  final Level level;
  final List<MealType> meals;

  /// Hand-set fast-day type; `checkRecipe` checks it against the ingredients.
  final FastType fast;

  /// Hand-set; `checkRecipe` checks it against the known hazards.
  final bool pregnancySafe;
  final List<String> equipment;
  final List<CatalogIngredient> ingredients;
  final List<CatalogStep> steps;
  final bool availableInRomania;
  final String romaniaNote;

  /// The recipe as YAML/JSON fields, in schema order.
  Map<String, Object?> toJson() => {
    'id': id,
    'name': name.toJson(),
    'subtitle': subtitle.toJson(),
    'source': source.toJson(),
    'quality': quality.toJson(),
    'servings': servings,
    'minutes': minutes,
    'level': level.name,
    'meals': [for (final m in meals) m.name],
    'fast': fast.name,
    'pregnancy_safe': pregnancySafe,
    'equipment': equipment,
    'ingredients': [for (final i in ingredients) i.toJson()],
    'steps': [for (final s in steps) s.toJson()],
    'romania': {'available': availableInRomania, 'note': romaniaNote},
  };
}

/// A recipe map that breaks the schema.
class RecipeFormatException implements Exception {
  RecipeFormatException(this.id, this.errors);

  final String id;
  final List<String> errors;

  @override
  String toString() => 'Recipe $id: ${errors.join('; ')}';
}

const _signalIds = {
  QualitySignal.rated: 'rated',
  QualitySignal.testKitchen: 'test-kitchen',
  QualitySignal.authorIterated: 'author-iterated',
  QualitySignal.editorCurated: 'editor-curated',
  QualitySignal.communityWiki: 'community-wiki',
  QualitySignal.classicConsensus: 'classic-consensus',
};
final _signalFromId = {for (final e in _signalIds.entries) e.value: e.key};

final _kebab = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');
final _foodRef = RegExp(r'^ciqual:([1-9][0-9]*)$');
final _isoDate = RegExp(r'^\d{4}-\d{2}-\d{2}$');

int? _foodCode(Object? v) => v is String ? int.tryParse(_foodRef.firstMatch(v)?.group(1) ?? '') : null;

Object _num(double v) => v == v.roundToDouble() ? v.toInt() : v;

/// Every schema error of one recipe map; empty when it is valid. This is the
/// schema of `knowledge/recipes/README.md` (also as JSON Schema in
/// `knowledge/recipes/recipe.schema.json`); unknown keys are errors so a typo
/// never silently drops a field.
List<String> recipeSchemaErrors(Map<Object?, Object?> map) {
  final errors = <String>[];
  void keys(Map<Object?, Object?> m, String where, Set<String> required, [Set<String> optional = const {}]) {
    for (final k in required) {
      if (!m.containsKey(k)) errors.add('$where: missing "$k"');
    }
    for (final k in m.keys) {
      if (!required.contains(k) && !optional.contains(k)) errors.add('$where: unknown field "$k"');
    }
  }

  bool text(Object? v) => v is String && v.trim().isNotEmpty;
  void bilingual(Object? v, String where) {
    if (v is! Map) {
      errors.add('$where: must be {ro, en}');
      return;
    }
    keys(v, where, {'ro', 'en'});
    if (!text(v['ro'])) errors.add('$where.ro: empty');
    if (!text(v['en'])) errors.add('$where.en: empty');
  }

  keys(map, 'recipe', {
    'id',
    'name',
    'subtitle',
    'source',
    'quality',
    'servings',
    'minutes',
    'level',
    'meals',
    'fast',
    'pregnancy_safe',
    'equipment',
    'ingredients',
    'steps',
    'romania',
  });
  final id = map['id'];
  if (id is! String || !_kebab.hasMatch(id)) errors.add('id: must be kebab case, got "$id"');
  if (map.containsKey('name')) bilingual(map['name'], 'name');
  if (map.containsKey('subtitle')) bilingual(map['subtitle'], 'subtitle');

  final source = map['source'];
  if (source is Map) {
    keys(source, 'source', {'name', 'url', 'licence', 'credit', 'changed', 'changes'});
    for (final k in ['name', 'credit']) {
      if (!text(source[k])) errors.add('source.$k: empty');
    }
    final url = source['url'];
    if (url is! String || !(url.startsWith('https://') || url.startsWith('http://'))) {
      errors.add('source.url: must be a web link');
    }
    if (!knownLicences.contains(source['licence'])) {
      errors.add('source.licence: "${source['licence']}" is not one of ${knownLicences.join(', ')}');
    }
    final changes = source['changes'];
    if (source['changed'] is! bool) errors.add('source.changed: must be true or false');
    if (changes is! List || changes.any((c) => !text(c))) {
      errors.add('source.changes: must be a list of texts');
    } else if (source['changed'] == true && changes.isEmpty) {
      errors.add('source.changes: a changed recipe must say what changed');
    } else if (source['changed'] == false && changes.isNotEmpty) {
      errors.add('source.changed: false but changes are listed');
    }
  } else if (map.containsKey('source')) {
    errors.add('source: must be a map');
  }

  final quality = map['quality'];
  if (quality is Map) {
    keys(quality, 'quality', {'signal', 'note'}, {'cook_tests'});
    if (!_signalFromId.containsKey(quality['signal'])) {
      errors.add('quality.signal: must be one of ${_signalFromId.keys.join(', ')}');
    }
    if (!text(quality['note'])) errors.add('quality.note: empty');
    final tests = quality['cook_tests'];
    if (tests != null) {
      if (tests is! List) {
        errors.add('quality.cook_tests: must be a list');
      } else {
        for (final (i, t) in tests.indexed) {
          if (t is! Map) {
            errors.add('quality.cook_tests[$i]: must be a map');
            continue;
          }
          keys(t, 'quality.cook_tests[$i]', {'by', 'on', 'verdict'});
          if (!text(t['by'])) errors.add('quality.cook_tests[$i].by: empty');
          if (t['on'] is! String || !_isoDate.hasMatch(t['on'] as String)) {
            errors.add('quality.cook_tests[$i].on: must be an ISO date');
          }
          if (!const {'again', 'fix', 'drop'}.contains(t['verdict'])) {
            errors.add('quality.cook_tests[$i].verdict: must be again, fix or drop');
          }
        }
      }
    }
  } else if (map.containsKey('quality')) {
    errors.add('quality: must be a map');
  }

  final servings = map['servings'];
  if (servings is! int || servings < 1 || servings > 60) errors.add('servings: must be a whole number 1-60');
  final minutes = map['minutes'];
  if (minutes is! int || minutes < 1 || minutes > 24 * 60) errors.add('minutes: must be a whole number 1-1440');
  if (!Level.values.map((l) => l.name).contains(map['level'])) {
    errors.add('level: must be one of ${Level.values.map((l) => l.name).join(', ')}');
  }
  final meals = map['meals'];
  if (meals is! List || meals.isEmpty) {
    errors.add('meals: must be a non-empty list');
  } else {
    for (final m in meals) {
      if (!MealType.values.map((t) => t.name).contains(m)) errors.add('meals: unknown meal "$m"');
    }
    if (meals.toSet().length != meals.length) errors.add('meals: repeated meal');
  }
  if (!FastType.values.map((t) => t.name).contains(map['fast'])) {
    errors.add('fast: must be one of ${FastType.values.map((t) => t.name).join(', ')}');
  }
  if (map['pregnancy_safe'] is! bool) errors.add('pregnancy_safe: must be true or false');
  final equipment = map['equipment'];
  if (equipment is! List) {
    errors.add('equipment: must be a list');
  } else {
    for (final e in equipment) {
      if (!knownEquipment.contains(e)) errors.add('equipment: unknown "$e"');
    }
  }

  final ingredients = map['ingredients'];
  if (ingredients is! List || ingredients.isEmpty) {
    errors.add('ingredients: must be a non-empty list');
  } else {
    for (final (i, raw) in ingredients.indexed) {
      final where = 'ingredients[$i]';
      if (raw is! Map) {
        errors.add('$where: must be a map');
        continue;
      }
      keys(
        raw,
        where,
        {'food', 'taxon', 'shop', 'g', 'measure', 'name', 'optional'},
        {'salt_floor', 'edible', 'discarded'},
      );
      if (_foodCode(raw['food']) == null) errors.add('$where.food: must be ciqual:<code>, got "${raw['food']}"');
      for (final k in ['taxon', 'shop']) {
        final v = raw[k];
        if (v != null && (v is! String || !_kebab.hasMatch(v))) errors.add('$where.$k: must be a kebab id or null');
      }
      final g = raw['g'];
      if (g is! num || !g.isFinite || g <= 0) errors.add('$where.g: must be grams > 0');
      final measure = raw['measure'];
      if (measure is! Map) {
        errors.add('$where.measure: must be {value, unit}');
      } else {
        keys(measure, '$where.measure', {'value', 'unit'});
        final v = measure['value'];
        if (v is! num || !v.isFinite || v <= 0) errors.add('$where.measure.value: must be > 0');
        if (!knownMeasureUnits.contains(measure['unit'])) {
          errors.add('$where.measure.unit: unknown "${measure['unit']}"');
        }
      }
      bilingual(raw['name'], '$where.name');
      if (raw['optional'] is! bool) errors.add('$where.optional: must be true or false');
      if (raw.containsKey('salt_floor') && raw['salt_floor'] != true) {
        errors.add('$where.salt_floor: must be true when present');
      }
      if (raw.containsKey('discarded')) {
        if (raw['discarded'] != true) errors.add('$where.discarded: must be true when present');
        if (raw.containsKey('edible')) errors.add('$where: a discarded line has no edible fraction');
        if (raw['optional'] == true) errors.add('$where: a discarded line is used in cooking, so it is not optional');
      }
      final names = raw['name'];
      if (!raw.containsKey('edible') &&
          names is Map &&
          [names['en'], names['ro']].any((n) => n is String && namesBoneIn(n))) {
        errors.add('$where: a food bought with bone needs its edible fraction (edible), or a boned name');
      }
      if (raw.containsKey('edible')) {
        final e = raw['edible'];
        if (e is! num || !e.isFinite || e < minEdibleFraction || e >= 1) {
          errors.add('$where.edible: must be the edible fraction, $minEdibleFraction to below 1');
        }
      }
    }
  }

  final steps = map['steps'];
  if (steps is! List || steps.length < 3) {
    errors.add('steps: need at least 3 real steps');
  } else {
    final bonesAtHome = steps.any(
      (s) => s is Map && [s['en'], s['ro']].any((t) => t is String && bonesAtHomeStep.hasMatch(t)),
    );
    if (bonesAtHome && ingredients is List) {
      for (final (i, raw) in ingredients.indexed) {
        final names = raw is Map ? raw['name'] : null;
        if (raw is Map &&
            !raw.containsKey('edible') &&
            names is Map &&
            [names['en'], names['ro']].any((n) => n is String && bonelessIngredient.hasMatch(n))) {
          errors.add(
            'ingredients[$i]: a step bones the meat at home, so it is bought with bone: '
            'give the grams as bought and its edible fraction (edible)',
          );
        }
      }
    }
    for (final (i, raw) in steps.indexed) {
      final where = 'steps[$i]';
      if (raw is! Map) {
        errors.add('$where: must be a map');
        continue;
      }
      keys(raw, where, {'ro', 'en', 'timer_min'});
      if (!text(raw['ro'])) errors.add('$where.ro: empty');
      if (!text(raw['en'])) errors.add('$where.en: empty');
      final t = raw['timer_min'];
      if (t is! int || t < 0) errors.add('$where.timer_min: must be a whole number ≥ 0');
    }
  }

  final romania = map['romania'];
  if (romania is Map) {
    keys(romania, 'romania', {'available', 'note'});
    if (romania['available'] is! bool) errors.add('romania.available: must be true or false');
    if (romania['note'] is! String) errors.add('romania.note: must be text');
  } else if (map.containsKey('romania')) {
    errors.add('romania: must be a map');
  }
  return errors;
}

// Turns what a person typed into engine-owned items (0005 part 1). The model
// reads the message (server/src/tasks.ts, the parse task); the engine checks
// its JSON again, matches each food to the food list and keeps only hints
// about portions. Grams and calories come later, from the portion table,
// never from the model. Without the model, localRead does a simpler,
// careful reading on the phone.
import '../food/taxonomy.dart';
import '../safety/red_flags.dart';
import 'not_food.dart';

enum ParseIntent { logFood, question, feeling, other }

/// How big the person said the portion was. The engine turns this into
/// grams later, through the portion table.
enum PortionHint { small, usual, large, unknown }

enum MealSlotHint { breakfast, lunch, dinner, snack, unknown }

/// One food or drink the person said they had.
class ReadItem {
  const ReadItem({
    required this.said,
    required this.food,
    required this.alternatives,
    required this.count,
    required this.hint,
    required this.needsPortionTap,
    required this.slot,
    this.amountWords = '',
    this.unit,
    this.whenWords = '',
  });

  /// The person's own words for the food.
  final String said;

  /// The best match in the food list; null when nothing matched (the app
  /// keeps [said] and asks).
  final FoodNode? food;

  /// Other close matches, best first (at most 3).
  final List<FoodNode> alternatives;

  /// How many the person said; 0 when they said none.
  final int count;

  final PortionHint hint;

  /// True when the app should ask one picture tap for the portion: a bowl
  /// or plate dish with no size and no count. At most one per meal.
  final bool needsPortionTap;

  final MealSlotHint slot;

  /// The person's words for how much ("un castron", "two slices").
  final String amountWords;

  /// The serving word in [amountWords], normalised: slice, glass, cup,
  /// bowl, plate, piece, portion or spoon. Null when there is none.
  final String? unit;

  /// The person's words for when ("azi la prânz").
  final String whenWords;

  @override
  String toString() =>
      'ReadItem($said -> ${food?.id}, count $count, ${hint.name}${unit == null ? '' : ', $unit'}'
      '${needsPortionTap ? ', tap' : ''})';
}

/// One message, read into items.
class MealReading {
  const MealReading({
    required this.intent,
    required this.language,
    required this.items,
    required this.symptoms,
    required this.fromModel,
    this.concerns = const [],
    this.notFood = const [],
  });

  final ParseIntent intent;

  /// 'ro', 'en' or 'mixed'.
  final String language;

  final List<ReadItem> items;

  /// Symptom phrases, word for word, for the red-flag rules to score. The
  /// model only copies them; the engine decides what they mean.
  final List<String> symptoms;

  /// Read by the model (readParsed) or on the phone (localRead).
  final bool fromModel;

  /// Red-flag rules the model thinks apply, with the words that made it
  /// choose each. They may only raise a level, never lower or clear one the
  /// word list set (0005 part 1): see [concernsResult].
  final List<ModelConcern> concerns;

  /// Supplements and medicines the person named ("melatonin", "vitamina
  /// D"), in their words: never food items, so never in [items] and never
  /// logged (round-3 finding E). The red-flag rules read the message itself.
  final List<String> notFood;
}

/// One red-flag rule the model named for a message.
class ModelConcern {
  const ModelConcern(this.rule, this.words);

  /// An id from [redFlagRules].
  final String rule;
  final String words;

  @override
  String toString() => 'ModelConcern($rule, "$words")';
}

/// The model's concerns as a red-flag result, to be combined with the word
/// list's by [raiseOnly], so the model can only make Nouri more careful.
/// The most urgent rule named sets the level. Unknown ids are ignored (the
/// Worker and [readParsed] already refuse them).
RedFlagResult concernsResult(List<ModelConcern> concerns) {
  RedFlagRule? top;
  final hits = <RedFlagHit>[];
  for (final c in concerns) {
    final rule = redFlagRules[c.rule];
    if (rule == null) continue;
    hits.add(RedFlagHit(rule.id, c.words));
    if (top == null || rule.level.value > top.level.value) top = rule;
  }
  if (top == null) return RedFlagResult.none;
  return RedFlagResult(level: top.level, rule: top.id, hits: hits);
}

/// The red-flag parts of the Worker's parse JSON, read leniently: the
/// model's concerns and symptom phrases.
class ParsedFlags {
  const ParsedFlags({this.concerns = const [], this.symptoms = const []});

  static const none = ParsedFlags();

  final List<ModelConcern> concerns;
  final List<String> symptoms;

  bool get isEmpty => concerns.isEmpty && symptoms.isEmpty;

  /// [base] (the word list's result on the person's own text) raised by the
  /// concerns and by the red-flag rules run on the symptom phrases. Never
  /// lower than [base] (0005 part 1).
  RedFlagResult raise(RedFlagResult base, {RedFlagContext context = const RedFlagContext()}) {
    var raised = raiseOnly(base, concernsResult(concerns));
    if (symptoms.isNotEmpty) raised = raiseOnly(raised, checkRedFlags(symptoms.join('. '), context: context));
    return raised;
  }

  @override
  String toString() => 'ParsedFlags($concerns, $symptoms)';
}

/// Most entries [readFlagsLeniently] looks at in one list.
const _maxLenientEntries = 200;

/// Reads only the concerns and symptoms of the Worker's parse JSON, and
/// never throws, so a raised flag still counts when the rest of the reply is
/// off the schema and [readParsed] refuses it (findings round 2, item 4).
///
/// Anything it cannot read is skipped: a concern with an unknown rule id or
/// no rule, a symptom that is not text, a list that is not a list. Over-long
/// words are cut to [maxSymptomChars]; at most [maxParsedEntries] symptoms
/// are kept. Call it before [readParsed] and apply [ParsedFlags.raise]
/// before rejecting the items.
ParsedFlags readFlagsLeniently(Object? json) {
  try {
    if (json is! Map) return ParsedFlags.none;
    String cut(String s) => s.length > maxSymptomChars ? s.substring(0, maxSymptomChars) : s;

    final concerns = <ModelConcern>[];
    final rawConcerns = json['concerns'];
    if (rawConcerns is List) {
      for (final c in rawConcerns.take(_maxLenientEntries)) {
        if (c is! Map) continue;
        final rule = c['rule'];
        if (rule is! String || !redFlagRules.containsKey(rule.trim())) continue;
        final id = rule.trim();
        if (concerns.any((k) => k.rule == id)) continue;
        final words = c['words'];
        concerns.add(ModelConcern(id, words is String ? cut(words) : ''));
      }
    }

    final symptoms = <String>[];
    final rawSymptoms = json['symptoms'];
    final symptomList = rawSymptoms is List ? rawSymptoms : (rawSymptoms is String ? [rawSymptoms] : const []);
    for (final s in symptomList.take(_maxLenientEntries)) {
      if (symptoms.length >= maxParsedEntries) break;
      if (s is String && s.trim().isNotEmpty) symptoms.add(cut(s));
    }
    return ParsedFlags(concerns: concerns, symptoms: symptoms);
  } on Object {
    // A map whose lookups throw: nothing readable.
    return ParsedFlags.none;
  }
}

const _topKeys = {'intent', 'language', 'items', 'symptoms'};

/// Keys the Worker may add; older replies without them still read.
const _optionalTopKeys = {'concerns'};
const _maxConcerns = 20;
const _itemKeys = {'food', 'food_en', 'amount_words', 'count', 'meal', 'when_words'};
const _intents = {
  'log_food': ParseIntent.logFood,
  'question': ParseIntent.question,
  'feeling': ParseIntent.feeling,
  'other': ParseIntent.other,
};
const _slots = {
  'breakfast': MealSlotHint.breakfast,
  'lunch': MealSlotHint.lunch,
  'dinner': MealSlotHint.dinner,
  'snack': MealSlotHint.snack,
  'unknown': MealSlotHint.unknown,
};

/// Longest food or amount text accepted (characters), as the Worker checks.
const maxItemTextChars = 200;

/// Longest symptom phrase accepted, as the Worker checks.
const maxSymptomChars = 500;

/// Most items or symptoms in one message, as the Worker checks.
const maxParsedEntries = 30;

/// Reads the Worker's parse JSON (PARSE_SCHEMA in server/src/tasks.ts).
///
/// The JSON is checked again here and anything off the schema throws a
/// [FormatException]: a missing or extra key (a model that adds "kcal" or
/// "grams" is refused, not trimmed), a wrong type, a count below 0 or above
/// 50, a text longer than 200 characters.
MealReading readParsed(Map<String, Object?> json, FoodTaxonomy taxonomy, {String? text}) {
  Never fail(String why) => throw FormatException('Bad parse output: $why');

  void sameKeys(Map<String, Object?> map, Set<String> keys, String where) {
    for (final key in map.keys) {
      if (!keys.contains(key)) fail('unexpected key "$key" in $where');
    }
    for (final key in keys) {
      if (!map.containsKey(key)) fail('missing key "$key" in $where');
    }
  }

  final concerns = <ModelConcern>[];
  if (json.containsKey('concerns')) {
    final raw = json['concerns'];
    if (raw is! List || raw.length > _maxConcerns) fail('concerns');
    for (final c in raw) {
      if (c is! Map || c.length != 2) fail('concern');
      final rule = c['rule'];
      final words = c['words'];
      if (rule is! String || !redFlagRules.containsKey(rule)) fail('concern rule');
      if (words is! String || words.length > maxSymptomChars) fail('concern words');
      concerns.add(ModelConcern(rule, words));
    }
  }
  sameKeys(
    {
      for (final e in json.entries)
        if (!_optionalTopKeys.contains(e.key)) e.key: e.value,
    },
    _topKeys,
    'message',
  );
  final intent = _intents[json['intent']] ?? fail('intent');
  final language = json['language'];
  if (language is! String || !const {'ro', 'en', 'mixed'}.contains(language)) fail('language');
  final rawItems = json['items'];
  if (rawItems is! List || rawItems.length > maxParsedEntries) fail('items');
  final rawSymptoms = json['symptoms'];
  if (rawSymptoms is! List || rawSymptoms.length > maxParsedEntries) fail('symptoms');
  final symptoms = <String>[];
  for (final s in rawSymptoms) {
    if (s is! String || s.length > maxSymptomChars) fail('symptom');
    symptoms.add(s);
  }

  final drafts = <_Draft>[];
  final notFood = <String>[];
  for (final (index, raw) in rawItems.indexed) {
    if (raw is! Map) fail('item $index is not an object');
    final item = <String, Object?>{};
    for (final entry in raw.entries) {
      if (entry.key is! String) fail('item $index has a key that is not text');
      item[entry.key as String] = entry.value;
    }
    sameKeys(item, _itemKeys, 'item $index');
    String text(String key) {
      final value = item[key];
      if (value is! String || value.length > maxItemTextChars) fail('$key in item $index');
      return value;
    }

    final food = text('food');
    final foodEn = text('food_en');
    final amount = text('amount_words');
    final when = text('when_words');
    if (foldForSearch(food).isEmpty && foldForSearch(foodEn).isEmpty) fail('item $index has no food words');
    final count = item['count'];
    if (count is! int || count < 0 || count > 50) fail('count in item $index');
    final slot = _slots[item['meal']] ?? fail('meal in item $index');
    // A food that only names a nutrient ("iaurt probiotic", "lapte cu
    // calciu") is food (round-3 review, item 4).
    if (isNotFoodItem(food, foodEn)) {
      notFood.add(food.trim().isEmpty ? foodEn : food);
      continue;
    }
    final (best, others) = _matchFood(food, foodEn, taxonomy);
    drafts.add(
      _Draft(
        said: food.trim().isEmpty ? foodEn : food,
        food: best,
        alternatives: others,
        count: count,
        hint: portionHintFor(amount),
        unit: servingWordIn(amount),
        amountWords: amount,
        whenWords: when,
        slot: slot,
      ),
    );
  }
  // Gummies, drops or a dose the helper named apart from the supplement
  // they go with in the person's own [text] ("melatonin" and "gummies" from
  // "3 melatonin gummies", round-3 review item 2) are the supplement's, not
  // sweets. Gummies or oil said apart from it stay food ("un sandviș și 2
  // jeleuri, și am luat vitamina D").
  // Each is counted (round-3c review 2, finding 5): of two "jeleuri" for
  // "jeleuri cu vitamina D și jeleuri haribo", one is the supplement's.
  if (notFood.isNotEmpty && text != null) {
    final left = <String, int>{};
    final shapes = <_Draft>[];
    for (final d in drafts) {
      if (!isNotFoodShape(d.said)) continue;
      final key = foldForSearch(d.said);
      final times = left[key] ??= _shapeTimesIn(d.said, text);
      if (times == 0) continue;
      left[key] = times - 1;
      shapes.add(d);
    }
    for (final d in shapes) {
      drafts.remove(d);
      notFood.add(d.said);
    }
  }
  return MealReading(
    intent: intent,
    language: language,
    items: _finish(drafts, taxonomy),
    symptoms: symptoms,
    fromModel: true,
    concerns: concerns,
    notFood: notFood,
  );
}

/// How many of the helper's items named [said], a gummy's or a pill's word
/// alone ("jeleuri", "2 gummies"), are a supplement's in [text]: the fewest
/// times any of its shape words is said as one (see [notFoodTimesIn]).
int _shapeTimesIn(String said, String text) {
  if (isNotFoodShapeIn(said, text)) return maxParsedEntries;
  final words = foldForSearch(said).split(' ').where((w) => w.isNotEmpty && notFoodTimesIn(w, text) > 0);
  return words.isEmpty ? 0 : words.map((w) => notFoodTimesIn(w, text)).reduce((a, b) => a < b ? a : b);
}

class _Draft {
  _Draft({
    required this.said,
    required this.food,
    required this.alternatives,
    required this.count,
    required this.hint,
    required this.unit,
    required this.amountWords,
    required this.whenWords,
    required this.slot,
  });

  final String said;
  final FoodNode? food;
  final List<FoodNode> alternatives;
  int count;
  PortionHint hint;
  String? unit;
  final String amountWords;
  final String whenWords;
  final MealSlotHint slot;
}

/// Sets [ReadItem.needsPortionTap]: at most one per meal slot, on the first
/// bowl or plate dish with no size, no serving word and no count.
List<ReadItem> _finish(List<_Draft> drafts, FoodTaxonomy taxonomy) {
  final asked = <MealSlotHint>{};
  return [
    for (final d in drafts)
      ReadItem(
        said: d.said,
        food: d.food,
        alternatives: d.alternatives,
        count: d.count,
        hint: d.hint,
        needsPortionTap:
            d.hint == PortionHint.unknown &&
            d.count == 0 &&
            d.unit == null &&
            d.food != null &&
            isBowlOrPlateDish(d.food!, taxonomy) &&
            asked.add(d.slot),
        slot: d.slot,
        amountWords: d.amountWords,
        unit: d.unit,
        whenWords: d.whenWords,
      ),
  ];
}

/// Food-list groups whose foods are served by the bowl or plate.
const bowlOrPlateGroups = {'soups', 'mains'};

/// True for a soup or main dish (or those groups themselves): portions
/// that vary a lot and need a picture tap when the person gave no size.
bool isBowlOrPlateDish(FoodNode food, FoodTaxonomy taxonomy) =>
    bowlOrPlateGroups.contains(food.id) || taxonomy.ancestors(food.id).any((a) => bowlOrPlateGroups.contains(a.id));

const _smallWords = {
  'mic', 'mica', 'mici', 'micut', 'micuta', 'putin', 'putina', 'putine', 'jumatate', 'sfert', //
  'small', 'little', 'half', 'quarter', 'tiny', 'mini', 'bit',
};
const _largeWords = {
  'mare', 'mari', 'multa', 'mult', 'multe', 'multi', 'dubla', 'dublu', 'imens', 'imensa', //
  'big', 'large', 'double', 'extra', 'huge', 'lot', 'lots', 'plenty',
};
const _usualWords = {
  'castron', 'castronel', 'bol', 'farfurie', 'portie', 'normal', 'normala', 'obisnuit', 'obisnuita', 'medie', //
  'mediu', 'bowl', 'plate', 'plateful', 'portion', 'serving', 'usual', 'regular', 'medium',
};

/// The size the person's [amountWords] say, in Romanian or English: "mic",
/// "puțin", "un pic", "jumătate", "small", "half" are small; "mare",
/// "multă", "dublă", "big", "double", "extra" are large; a bowl, plate or
/// portion with no size, or a serving word ("o felie", "two slices"), is
/// usual; nothing said is unknown. Small and large words together are
/// unknown.
PortionHint portionHintFor(String amountWords) {
  final words = foldForSearch(amountWords).split(' ').where((w) => w.isNotEmpty).toSet();
  if (words.isEmpty) return PortionHint.unknown;
  final small = words.any(_smallWords.contains) || _hasPhrase(amountWords, 'un pic');
  final large = words.any(_largeWords.contains);
  if (small && large) return PortionHint.unknown;
  if (small) return PortionHint.small;
  if (large) return PortionHint.large;
  if (words.any(_usualWords.contains) || servingWordIn(amountWords) != null) return PortionHint.usual;
  return PortionHint.unknown;
}

bool _hasPhrase(String text, String phrase) => ' ${foldForSearch(text)} '.contains(' $phrase ');

const _servingWords = {
  'felie': 'slice', 'felii': 'slice', 'feliuta': 'slice', 'slice': 'slice', 'slices': 'slice', //
  'pahar': 'glass', 'pahare': 'glass', 'paharel': 'glass', 'glass': 'glass', 'glasses': 'glass',
  'cana': 'cup', 'cani': 'cup', 'canuta': 'cup', 'ceasca': 'cup', 'cesti': 'cup', 'cup': 'cup', 'cups': 'cup',
  'mug': 'cup',
  'castron': 'bowl', 'castroane': 'bowl', 'castronel': 'bowl', 'bol': 'bowl', 'boluri': 'bowl', 'bowl': 'bowl',
  'bowls': 'bowl',
  'farfurie': 'plate', 'farfurii': 'plate', 'plate': 'plate', 'plates': 'plate', 'plateful': 'plate',
  'bucata': 'piece', 'bucati': 'piece', 'bucatica': 'piece', 'piece': 'piece', 'pieces': 'piece',
  'portie': 'portion', 'portii': 'portion', 'portion': 'portion', 'portions': 'portion', 'serving': 'portion',
  'servings': 'portion',
  'lingura': 'spoon', 'linguri': 'spoon', 'lingurita': 'spoon', 'lingurite': 'spoon', 'spoon': 'spoon',
  'spoons': 'spoon', 'spoonful': 'spoon', 'tablespoon': 'spoon', 'tablespoons': 'spoon', 'teaspoon': 'spoon',
  'teaspoons': 'spoon',
};

/// The serving word in [amountWords] ("o felie" → slice), or null.
String? servingWordIn(String amountWords) {
  for (final word in foldForSearch(amountWords).split(' ')) {
    final unit = _servingWords[word];
    if (unit != null) return unit;
  }
  return null;
}

const _stopWords = {
  'de', 'cu', 'si', 'la', 'in', 'din', 'pe', 'o', 'un', 'una', 'fara', 'sau', 'ca', //
  'of', 'with', 'and', 'the', 'a', 'an', 'on', 'without', 'or', 'some',
};

/// The best food-list match for [food] (the person's words) and [foodEn]
/// (the model's English name), and up to 3 alternatives.
///
/// Tries the whole of [food], then the whole of [foodEn], then the longest
/// run of words in either that is an exact name or alias ("piept de pui" in
/// "piept de pui la grătar"), then each word alone (only exact names or
/// aliases, so "fiert" in "ou fiert" adds nothing). A single food wins over
/// a group when it matches as well.
(FoodNode?, List<FoodNode>) _matchFood(String food, String foodEn, FoodTaxonomy taxonomy) {
  for (final query in [food, foodEn]) {
    final hits = taxonomy.search(query);
    if (hits.isEmpty) continue;
    // "whey" is in "Urdă (whey cheese)" but is no name of it: a food the
    // reader knows the list has no entry for stays without one (round-3c
    // finding 5).
    final whole = foldForSearch(query);
    if (_readerNames[whole] == '' && !hits.any((n) => _rank(n, whole) == 0)) return (null, const []);
    final (best, others) = _pick(hits, foldForSearch(query));
    // An English plural that names a group ("eggs") means its single food
    // when the singular is one ("egg": hen eggs).
    final folded = foldForSearch(query);
    if (best!.isGroup && folded.endsWith('s') && folded.length > 3) {
      final singular = folded.substring(0, folded.length - 1);
      for (final node in taxonomy.search(singular)) {
        if (!node.isGroup && _rank(node, singular) == 0) {
          return (node, [best, ...others.where((n) => n != node)].take(3).toList());
        }
      }
    }
    return (best, others);
  }
  // A name the phone's reader knows ("electrolyte drink", round-3 review
  // item 5).
  for (final query in [food, foodEn]) {
    final own = _readerNames[foldForSearch(query)];
    final node = own == null || own.isEmpty ? null : taxonomy.lookup(own);
    if (node != null) return (node, const []);
  }
  // A food the reader knows the list has no entry for ("whey", "protein
  // powder") has none here either, not a near name ("Urdă (whey cheese)",
  // round-3c finding 5).
  for (final query in [food, foodEn]) {
    if (_readerNames[foldForSearch(query)] == '') return (null, const []);
  }
  // The longest exact name inside either text, Romanian first.
  for (final query in [food, foodEn]) {
    final words = foldForSearch(query).split(' ').where((w) => w.isNotEmpty).toList();
    for (var length = words.length - 1; length >= 2; length--) {
      for (var start = 0; start + length <= words.length; start++) {
        final phrase = words.sublist(start, start + length);
        if (_stopWords.contains(phrase.first) || _stopWords.contains(phrase.last)) continue;
        final joined = phrase.join(' ');
        final hits = [
          for (final node in taxonomy.search(joined))
            if (_rank(node, joined) == 0) node,
        ];
        if (hits.isEmpty) continue;
        final (best, others) = _pick(hits, joined);
        return (best, others);
      }
    }
  }
  final words = [
    ...foldForSearch(food).split(' '),
    ...foldForSearch(foodEn).split(' ').reversed, // English puts the main word last
  ].where((w) => w.length >= 2 && !_stopWords.contains(w));
  final found = <FoodNode>[];
  for (final word in words) {
    final hits = [
      for (final node in taxonomy.search(word))
        if (_rank(node, word) == 0) node,
    ];
    if (hits.isEmpty) continue;
    final (best, _) = _pick(hits, word);
    for (final node in [best!, ...hits]) {
      if (!found.contains(node)) found.add(node);
    }
  }
  if (found.isEmpty) return (null, const []);
  // A single food named by one word beats a group named by another
  // ("ciorbă" names the soups, "perișoare" the soup itself).
  final ordered = [...found.where((n) => !n.isGroup), ...found.where((n) => n.isGroup)];
  return (ordered.first, ordered.skip(1).take(3).toList());
}

/// Picks the best-ranked hit, a single food over a group on a tie.
(FoodNode?, List<FoodNode>) _pick(List<FoodNode> hits, String query) {
  var best = hits.first;
  var bestRank = _rank(best, query);
  for (final node in hits.skip(1).take(20)) {
    final rank = _rank(node, query);
    if (rank < bestRank || (rank == bestRank && best.isGroup && !node.isGroup)) {
      best = node;
      bestRank = rank;
    }
  }
  return (
    best,
    [
      for (final node in hits)
        if (node != best) node,
    ].take(3).toList(),
  );
}

/// 0: [query] is a whole name or alias; 1: a name starts with it; 2: other.
int _rank(FoodNode node, String query) {
  var best = 2;
  for (final name in [node.nameRo, node.nameEn, ...node.aliases]) {
    final folded = foldForSearch(name);
    if (folded == query) return 0;
    if (folded.startsWith(query)) best = 1;
  }
  return best;
}

// ---------------------------------------------------------------------------
// Reading without the model.

final _indexes = Expando<_NameIndex>();

class _NameIndex {
  _NameIndex(FoodTaxonomy taxonomy) {
    for (final node in taxonomy.nodes) {
      for (final name in [node.nameRo, node.nameEn, ...node.aliases]) {
        final folded = foldForSearch(name);
        if (folded.isEmpty) continue;
        final list = byName.putIfAbsent(folded, () => []);
        if (!list.contains(node)) list.add(node);
        final length = folded.split(' ').length;
        if (length > longest) longest = length;
      }
    }
    for (final name in _readerNames.keys) {
      final length = name.split(' ').length;
      if (length > longest) longest = length;
    }
  }

  final Map<String, List<FoodNode>> byName = {};
  var longest = 1;
}

/// Food words people use that the shared food list does not carry, for
/// localRead only: dish names, colloquial and diminutive forms, plurals and
/// brand-like names, folded. Each maps to a food-list id, or to '' for a food
/// the list has no entry for (the item keeps the person's words, with no
/// food, and the app asks). Checked before the food list.
const _readerNames = <String, String>{
  // Soups.
  'ciorbita': 'soups', 'ciorbica': 'soups', 'ciorbe': 'soups', 'ciorbele': 'soups', 'supica': 'soups', //
  'supe': 'soups', 'soup': 'soups', 'ciorba radauteana': 'soups', 'radauteana': 'soups', 'bors de peste': 'soups',
  'ciorba de peste': 'soups', 'supa de peste': 'soups', 'fish soup': 'soups', 'supa de rosii': 'soups',
  'tomato soup': 'soups', 'supa de pui': 'chicken-soup', 'supa de gaina': 'chicken-soup',
  'supa cu taitei': 'chicken-soup', 'supa de pui cu taitei': 'chicken-soup', 'supa de gaina cu taitei': 'chicken-soup',
  'supa cu galuste': 'chicken-soup', 'supa de pui cu galuste': 'chicken-soup', 'chicken soup': 'chicken-soup',
  'ciorba de pui': 'soups', 'ciorba de vacuta': 'soups', 'ciorba de vita': 'soups', 'ciorba de miel': 'soups',
  'ciorba de legume': 'ciorba-de-legume', 'supa de legume': 'ciorba-de-legume', 'vegetable soup': 'ciorba-de-legume',
  'ciorba de fasole': 'ciorba-de-fasole', 'fasole cu afumatura': 'ciorba-de-fasole',
  'supa crema de dovleac': 'cream-soup', 'supa crema de ciuperci': 'cream-soup',
  // Romanian dishes.
  'mamaliga': 'mamaliga', 'mamaliguta': 'mamaliga', 'polenta': 'mamaliga', 'malai': 'cornmeal',
  'sarma': 'sarmale', 'sarmalute': 'sarmale', 'sarmaluta': 'sarmale', 'sarmalele': 'sarmale',
  'cozonaci': 'cozonac', 'cozonacul': 'cozonac', 'papanas': 'papanasi', 'papanasii': 'papanasi',
  'placinta': 'pie', 'placinte': 'pie', 'placintica': 'pie', 'placintele': 'pie', 'pies': 'pie',
  'placinta cu branza': 'placinta-cu-branza', 'placinta cu branza dulce': 'placinta-cu-branza',
  'poale in brau': 'placinta-cu-branza', 'zacusca de vinete': 'zacusca',
  'mititei': 'mici', 'mitici': 'mici', 'mititeii': 'mici', 'micii': 'mici', 'mici la gratar': 'mici',
  'chiftea': 'chiftele', 'chiftelute': 'chiftele', 'chiftelele': 'chiftele', 'parjoale': 'chiftele',
  'snitele': 'schnitzel', 'snitelul': 'schnitzel', 'snitel de pui': 'schnitzel', 'snitel de porc': 'schnitzel',
  'friptura': 'meat', 'fripturi': 'meat', 'friptura la tava': 'meat', 'friptura la gratar': 'meat',
  'carne': 'meat', 'carnea': 'meat', 'carnita': 'meat', 'meat': 'meat',
  'fasole': 'beans', 'fasolea': 'beans', 'fasole batuta': 'beans', 'fasole frecata': 'beans', 'beans': 'beans',
  'tocana': 'tocanita', 'gulasul': 'tocanita', 'ostropel': 'tocanita', 'ciulama': 'tocanita',
  'ardei umpluti': 'stuffed-peppers', 'varza calita': 'white-cabbage', 'varza a la cluj': 'sarmale',
  'oua ochiuri': 'chicken-egg', 'ochiuri': 'chicken-egg', 'omleta': 'chicken-egg', 'omlete': 'chicken-egg',
  'omelette': 'chicken-egg', 'omelet': 'chicken-egg', 'scrambled eggs': 'chicken-egg', 'fried eggs': 'chicken-egg',
  'boiled eggs': 'chicken-egg', 'oua fierte': 'chicken-egg', 'oua prajite': 'chicken-egg', 'oua jumari': 'chicken-egg',
  'oualele': 'chicken-egg', 'ouale': 'chicken-egg', 'oul': 'chicken-egg',
  'gaina': 'whole-chicken', 'gaini': 'whole-chicken', 'chicken': 'poultry', 'puiul': 'whole-chicken',
  'fish': 'fish-seafood', 'pestele': 'fish-seafood', 'pestisor': 'fish-seafood',
  'cheese': 'hard-cheese', 'branzica': 'telemea', 'branzeturi': 'white-cheese',
  'yogurt': 'plain-yogurt', 'yoghurt': 'plain-yogurt', 'iaurturi': 'plain-yogurt', 'iaurtul': 'plain-yogurt',
  'salad': 'lettuce', 'salads': 'lettuce', 'salatica': 'lettuce', 'salata': 'lettuce',
  // Bread, pastry and sweets.
  'painica': 'white-bread', 'paini': 'white-bread', 'chifla': 'white-bread', 'chifle': 'white-bread',
  'chiflute': 'white-bread', 'bagheta': 'white-bread', 'baghete': 'white-bread', 'franzeluta': 'white-bread',
  'toast': 'toast-bread', 'toasturi': 'toast-bread', 'paine prajita': 'toast-bread',
  'covrigi': 'pretzel', 'covrigei': 'pretzel', 'covrigel': 'pretzel', 'covrigeii': 'pretzel', 'pretzels': 'pretzel',
  'pizza': 'pizza-dough', 'pizze': 'pizza-dough', 'pizzas': 'pizza-dough', 'pizzeta': 'pizza-dough',
  'clatita': 'pancakes', 'clatitele': 'pancakes', 'clatitica': 'pancakes', 'pancake': 'pancakes',
  'crepe': 'pancakes', 'gogoasa': 'doughnuts', 'gogosele': 'doughnuts', 'gogoasa cu ciocolata': 'doughnuts',
  'donut': 'doughnuts', 'donuts': 'doughnuts', 'gogosi': 'doughnuts',
  'prajitura': 'cake', 'prajituri': 'cake', 'prajiturica': 'cake', 'prajiturele': 'cake', 'prajiturile': 'cake',
  'tort': 'cake', 'torturi': 'cake', 'tortul': 'cake', 'tiramisu': 'cake', 'cheesecake': 'cake',
  'brownie': 'cake', 'brownies': 'cake', 'briosa': 'cake', 'briose': 'cake', 'muffin': 'cake', 'muffins': 'cake',
  'ecler': 'cake', 'eclere': 'cake', 'savarina': 'cake', 'savarine': 'cake', 'amandina': 'cake',
  'amandine': 'cake', 'profiterol': 'cake', 'profiterole': 'cake', 'kurtos': 'cake', 'cakes': 'cake',
  'croissant': 'croissant', 'croasant': 'croissant', 'croissante': 'croissant', 'croissants': 'croissant',
  'cornuri': 'croissant', 'cornulete': 'biscuits', 'cornulet': 'biscuits', 'napolitane': 'biscuits',
  'napolitana': 'biscuits', 'biscuitii': 'biscuits', 'cookie': 'biscuits', 'cookies': 'biscuits',
  'ciocolatica': 'chocolate', 'ciocolata': 'chocolate', 'chocolate bar': 'chocolate',
  'inghetata': 'ice-cream', 'inghetate': 'ice-cream', 'inghetatica': 'ice-cream',
  'bomboana': 'sweets-candy', 'bomboane': 'sweets-candy', 'candy': 'sweets-candy',
  'vita': 'beef-veal', 'vaca': 'beef-veal', 'vacuta': 'beef-veal', 'beef': 'beef-veal', 'porc': 'pork',
  'porcul': 'pork', 'maple syrup': 'syrup', 'sirop de artar': 'syrup',
  // Foods the list has no entry for.
  'shaorma': '', 'saorma': '', 'shaworma': '', 'shawarma': '', 'doner': '', 'kebab': '', 'kebap': '',
  'durum': '', 'gyros': '', 'burger': '', 'burgeri': '', 'burgers': '', 'hamburger': '', 'hamburgeri': '',
  'hamburgers': '', 'cheeseburger': '', 'big mac': '', 'mcmuffin': '', 'langos': '', 'langosi': '',
  'sushi': '', 'ramen': '', 'tacos': '', 'taco': '', 'burrito': '', 'nachos': '', 'lasagna': '', 'lasagne': '',
  'sandvis': '', 'sandvici': '', 'sandvisuri': '', 'sendvis': '', 'sandwich': '', 'sandwiches': '',
  'smoothie': '', 'smoothies': '', 'milkshake': '', 'protein shake': '', 'shake': '',
  'protein bar': '', 'protein bars': '', 'baton proteic': '', 'batoane proteice': '', 'baton de proteine': '',
  'baton de cereale': '', 'granola bar': '', 'cereal bar': '', 'chipsuri': '', 'crisps': '', 'nuggets': '',
  'carbonara': 'dried-pasta', 'paste carbonara': 'dried-pasta', 'bolognese': 'dried-pasta',
  'spaghete bolognese': 'dried-pasta', 'spaghetti bolognese': 'dried-pasta', 'noodles': 'egg-noodles',
  'caesar salad': 'lettuce',
  'salata caesar': 'lettuce',
  'salsa': 'sauces',
  'cereal': 'breakfast-cereals',
  'pepene': 'watermelon',
  'pepeni': 'watermelon',
  'pepenele': 'watermelon',
  'oatmeal': 'oats', 'ovaz': 'oats', 'cereale': 'breakfast-cereals', 'cereals': 'breakfast-cereals',
  // Drinks.
  'cafeluta': 'coffee', 'cafelute': 'coffee', 'cafele': 'coffee', 'cafeaua': 'coffee', 'espressos': 'coffee',
  'cappuccino': 'coffee', 'capucino': 'coffee', 'cappucino': 'coffee', 'latte': 'coffee', 'flat white': 'coffee',
  'americano': 'coffee', 'macchiato': 'coffee', 'nescafe': 'coffee', 'frappe': 'coffee', 'coffees': 'coffee',
  'ceai': 'herbal-tea', 'ceaiuri': 'herbal-tea', 'ceaiul': 'herbal-tea', 'ceaiuri de plante': 'herbal-tea',
  'tea': 'black-tea', 'teas': 'black-tea', 'ice tea': 'soft-drinks', 'iced tea': 'soft-drinks',
  'limonada': 'soft-drinks', 'limonade': 'soft-drinks', 'lemonade': 'soft-drinks', 'sucuri': 'soft-drinks',
  'sucul': 'soft-drinks', 'fresh de portocale': 'orange-juice', 'juice': 'soft-drinks',
  'cola': 'fizzy-drinks', 'coca cola': 'fizzy-drinks', 'cocacola': 'fizzy-drinks', 'pepsi': 'fizzy-drinks',
  'fanta': 'fizzy-drinks', 'sprite': 'fizzy-drinks', 'red bull': 'energy-drinks', 'redbull': 'energy-drinks',
  'energy drink': 'energy-drinks', 'energy drinks': 'energy-drinks', 'bautura energizanta': 'energy-drinks',
  'electrolyte drink': 'soft-drinks', 'electrolyte drinks': 'soft-drinks', 'sports drink': 'soft-drinks',
  'sports drinks': 'soft-drinks', 'isotonic drink': 'soft-drinks', 'bautura izotonica': 'soft-drinks',
  'apa cu electroliti': 'soft-drinks', 'gatorade': 'soft-drinks', 'powerade': 'soft-drinks',
  'izotonic': 'soft-drinks', 'nutritional yeast': '', 'fulgi de drojdie': '', 'drojdie inactiva': '',
  'protein powder': '', 'pudra proteica': '', 'praf de proteine': '',
  // Round-3c finding 5: protein powder is a food (energy, protein) the list
  // has no entry for; creatine is a supplement (not_food.dart).
  'whey': '', 'whey protein': '', 'proteina pudra': '', 'proteine pudra': '', 'proteina praf': '',
  'pudra de proteine': '', 'proteina whey': '', 'protein isolate': '', 'izolat proteic': '', 'shake proteic': '',
  'shake de proteine': '', 'protein shakes': '',
  // Round-3c finding 4: sweets by their everyday names.
  'drajeu': 'sweets-candy', 'drajeuri': 'sweets-candy', 'drajeurile': 'sweets-candy', 'dragee': 'sweets-candy',
  'dragees': 'sweets-candy', 'gummy bears': 'sweets-candy', 'gummy bear': 'sweets-candy',
  'gummy worms': 'sweets-candy', 'jelly beans': 'sweets-candy', 'haribo': 'sweets-candy',
  'ursuleti gumati': 'sweets-candy', 'ursuletii gumati': 'sweets-candy', 'ursuleti de guma': 'sweets-candy',
  'orange': 'orange', 'iron brew': 'fizzy-drinks', 'irn bru': 'fizzy-drinks',
  'beri': 'beer', 'berica': 'beer', 'berici': 'beer', 'berea': 'beer', 'beers': 'beer',
  'red wine': 'wine', 'white wine': 'wine', 'vinul': 'wine', 'vinuri': 'wine', 'paharel de vin': 'wine',
  'palinka': 'spirits', 'palinca': 'spirits', 'palinci': 'spirits', 'horinca': 'spirits', 'tuicuta': 'spirits',
  'rachiu': 'spirits', 'vodca': 'spirits', 'whiskey': 'spirits', 'coniac': 'spirits', 'cognac': 'spirits',
  'tequila': 'spirits', 'brandy': 'spirits', 'nes': 'coffee', 'ness': 'coffee', 'risotto': 'rice',
  'prosecco': 'wine', 'sampanie': 'wine', 'champagne': 'wine', 'cidru': 'alcohol', 'cider': 'alcohol',
  'energizant': 'energy-drinks', 'energizante': 'energy-drinks', 'pretzel': 'pretzel', 'saleuri': 'crackers',
  'sticks': 'crackers', 'snickers': 'chocolate', 'mars': 'chocolate', 'twix': 'chocolate', 'kinder': 'chocolate',
  'pufuleti': 'popcorn', 'pasca': 'cake', 'ouale rosii': 'chicken-egg', 'oua rosii': 'chicken-egg',
  'stufat': 'tocanita', 'ghiveci': 'tocanita', 'plachie': 'fish-seafood', 'mucenici': 'cake', 'coliva': 'cake',
  'baclava': 'cake', 'baklava': 'cake', 'compot': 'soft-drinks', 'kombucha': 'soft-drinks', 'ayran': 'sana',
  'bulz': 'mamaliga', 'balmos': 'mamaliga', 'papara': 'chicken-egg', 'inimioare': 'heart', 'ficatei': 'chicken-liver',
  'calzone': 'pizza-dough', 'focaccia': 'white-bread', 'bruschete': 'white-bread', 'bruschetta': 'white-bread',
  'bagel': 'white-bread', 'bagels': 'white-bread', 'english breakfast': '', 'acai bowl': '', 'poke bowl': '',
  'caprese': 'mozzarella', 'jelly': 'jam', 'waffles': 'pancakes', 'waffle': 'pancakes', 'vafe': 'pancakes',
  'sausage': 'fresh-sausage', 'sausages': 'fresh-sausage', 'gravy': 'sauces', 'cornbread': 'cornmeal',
  'meatloaf': 'chiftele', 'stir fry': '', 'dumplings': '', 'spring rolls': '', 'pad thai': 'rice-noodles',
  'chili con carne': 'fasole-cu-carnati', 'english muffin': 'white-bread',
  'bounty': 'chocolate', 'crispy': '', 'crispy strips': '', 'mcpuisor': '', 'big tasty': '', 'matcha': 'green-tea',
  'frappuccino': 'coffee', 'ice latte': 'coffee', 'iced latte': 'coffee', 'iced coffee': 'coffee',
  'cocktail': 'alcohol', 'cocktailuri': 'alcohol', 'cocteil': 'alcohol', 'mojito': 'alcohol', 'aperol': 'alcohol',
  'gin tonic': 'spirits', 'vin fiert': 'wine', 'mulled wine': 'wine', 'tuica fiarta': 'spirits',
  'budinca': 'cakes', 'pudding': 'cakes', 'jeleu': 'sweets-candy', 'jeleuri': 'sweets-candy', 'macarons': 'cake',
  'carnaciori': 'fresh-sausage', 'carnacior': 'fresh-sausage', 'porumb': 'sweetcorn', 'porumb fiert': 'sweetcorn',
  'tarta': 'cake', 'tarte': 'cake', 'trigon': 'cake', 'cremsnit': 'cake', 'pandispan': 'cake', 'negresa': 'cake',
  'salam de biscuiti': 'cake', 'lava cake': 'cake', 'kitkat': 'chocolate', 'kit kat': 'chocolate',
};

/// Short names that are also everyday words ("in" is flax, "somn" is
/// catfish and sleep, "ton" is tuna and tone). localRead takes them only
/// right after a count or a serving word ("3 mici", "o bucată de ton"), next
/// to another food, or (for [_mealStartNames]) where a meal is named.
const _ambiguousNames = {
  'in', 'mac', 'mei', 'nap', 'bob', 'somn', 'ton', 'soc', 'rac', 'sole', 'mici', 'vin', 'rata', 'para', //
  'toba', 'cerb', 'sage', 'mint', 'dude', 'duda', 'pate', 'ied', 'pie', 'corn', 'lime', 'sos', 'tei', 'blat',
  'jam', 'gem', 'wrap', 'mare', 'mura', 'pui', 'cod', 'ham', 'boia', 'burta', 'shake', 'game', 'heart', 'limba',
  'inima', 'creier', 'brain', 'tongue', 'rom', 'gin', 'chips',
};

/// Ambiguous names read as food where a meal is being told: at the start,
/// after an eating verb, "și", "cu" or "niște" ("dinner was mici").
const _mealStartNames = {'mici', 'pui', 'corn', 'shake', 'chips', 'wrap'};
const _mealStartBefore = {
  '|',
  ':',
  '.',
  'mancat',
  'mananc',
  'luat',
  'bagat',
  'had',
  'ate',
  'was',
  'were',
  'si',
  'and',
  'cu',
  'with',
  'niste', //
  'some', 'fost', 'baut', 'drank', 'ronta', 'halit',
};

/// Words after which any everyday-word name is the food ("am băut vin",
/// "am mâncat ton", "had ham").
const _rightAfterEating = {
  'mancat',
  'baut',
  'mananc',
  'beau',
  'ate',
  'eaten',
  'drank',
  'drunk',
  'niste',
  'some',
  'bagat',
  'halit',
};

const _countWords = {
  'un': 1, 'o': 1, 'una': 1, 'unu': 1, 'a': 1, 'an': 1, 'one': 1, //
  'doi': 2, 'doua': 2, 'two': 2, 'trei': 3, 'three': 3, 'patru': 4, 'four': 4, 'cinci': 5, 'five': 5,
  'sase': 6, 'six': 6, 'sapte': 7, 'seven': 7, 'opt': 8, 'eight': 8, 'noua': 9, 'nine': 9, 'zece': 10, 'ten': 10,
  'unsprezece': 11, 'eleven': 11, 'doisprezece': 12, 'douasprezece': 12, 'twelve': 12, 'dozen': 12,
  'couple': 2, 'pereche': 2, 'cincisprezece': 15, 'fifteen': 15, 'douazeci': 20, 'twenty': 20,
};

/// Containers that unlock a count like a serving word ("o sticlă de vin",
/// "a shot of palinka") but have no portion unit of their own.
const _containerWords = {
  'sticla', 'sticle', 'sticluta', 'doza', 'doze', 'halba', 'halbe', 'shot', 'shots', 'shoturi', 'pint', 'pints', //
  'bottle', 'bottles', 'can', 'cans', 'jar', 'borcan', 'cutie', 'cutii', 'conserva', 'pachet', 'pachete', 'punga',
  'pumn', 'mana', 'handful', 'pack', 'packet', 'bag', 'tub', 'caserola', 'carton',
};

/// Words describing a food that can stand between a count and the food in
/// English or colloquial Romanian ("two scrambled eggs", "a black coffee").
const _describingWords = {
  'scrambled', 'boiled', 'fried', 'poached', 'grilled', 'roasted', 'baked', 'hard', 'soft', 'red', 'white', //
  'black', 'green', 'hot', 'cold', 'iced', 'fresh', 'homemade', 'plain', 'whole', 'warm', 'sweet', 'salty',
  'cald', 'calda', 'rece', 'proaspat', 'proaspata', 'proaspete', 'simplu', 'simpla', 'more', 'vegan', 'veggie',
  'greek', 'decaf', 'small', 'medium', 'large',
};

/// Words that cancel the food right after them ("fără zahăr", "no bread").
const _negations = {'fara', 'without', 'no', 'nu', 'not', 'nici', '#instead'};

/// A negated verb cancels every food after it in the same clause ("nu am
/// mâncat pâine", "n-am mâncat", "I didn't eat bread").
const _verbNegations = {
  'nu', 'n', 'not', 'didn', 'didnt', 'don', 'dont', 'never', 'niciodata', 'haven', 'havent', 'hadn', 'hadnt', //
  'wasn', 'wasnt', 'nor', 'nici', 'skipped', 'sarit', 'won', 'wont', 'wouldn', 'wouldnt', 'couldn', 'couldnt',
  'shouldn', 'shouldnt', 'doesn', 'doesnt', 'cant', 'cannot',
};

/// Marks: "|" for , ; and dictated commas, ":" for :, "." for . ! and "?"
/// for ?.
const _marks = {'|', ':', '.', '?'};

/// Words that end a clause for [_verbNegations].
const _clauseEnds = {
  '|', ':', '.', '?', 'dar', 'but', 'insa', 'iar', 'apoi', 'then', 'though', 'although', 'however', 'totusi', 'dupa', //
  'after',
};

/// A new "am" or "I" starts a new verb ("nu am mâncat pâine și am băut
/// cafea": the coffee counts).
const _subjects = {'am', 'i', 'we', 'eu'};

/// Articles: as a count they do not unlock an everyday word ("pe un ton
/// calm"), except for the names in [_articleOkNames] ("o pară").
const _articles = {'un', 'o', 'una', 'a', 'an'};
const _articleOkNames = {'para', 'mura', 'duda', 'wrap', 'pie', 'corn', 'shake'};

const _questionStarts = {
  'cate', 'cati', 'cata', 'how', 'what', 'which', 'why', 'should', 'can', 'could', 'does', 'do', 'is', 'are', //
  'pot', 'merita', 'cat', 'would', 'will',
};
const _feelingWords = {
  'rau', 'greata', 'greturi', 'balonat', 'balonata', 'balonare', 'doare', 'durere', 'dureri', 'arsuri', 'ameteli', //
  'ametit', 'ametita', 'obosit', 'obosita', 'trist', 'trista', 'sick', 'nausea', 'nauseous', 'bloated', 'pain',
  'hurts', 'ache', 'aches', 'dizzy', 'tired', 'sad', 'unwell', 'cramps', 'crampe', 'heartburn',
};
const _eatingVerbs = {
  'mancat', 'baut', 'mananc', 'beau', 'luat', 'ate', 'eaten', 'had', 'drank', 'drunk', 'eat', 'drink', 'having', //
  'servit', 'bagat', 'halit',
};

/// Verbs that tell what was already eaten: a clause with one is a log even
/// in a message that asks something ("am mâncat sarmale, e ok?").
const _pastVerbs = {
  'mancat', 'baut', 'luat', 'servit', 'bagat', 'halit', 'gustat', 'savurat', 'ronta', 'rontait', 'ate', 'eaten', //
  'had', 'drank', 'drunk', 'tried', 'finished', 'was', 'were', 'fost', 'mancai',
};

/// [_pastVerbs] that say something was eaten or drunk ("was" and "fost" do
/// not: "the plan was pizza").
final _eatenVerbs = _pastVerbs.difference(const {'was', 'were', 'fost'});

/// Verbs that, negated at the end of a clause, point back at a food named
/// before ("mama a făcut sarmale dar n-am mâncat", "but I didn't touch it").
const _backVerbs = {..._eatingVerbs, 'touch', 'touched', 'atins', 'gustat', 'try', 'tried'};

/// Phrases that say a food was not eaten now: planned, wanted, disliked or
/// asked about. Each becomes one marker word before reading.
///
/// "#want", "#plan", "#dislike" and "#ask" stop every food in their part
/// of the sentence; "#future" ("mâine", "tonight") does so unless that part
/// also says it was eaten; "#instead" ("în loc de") cancels the next food;
/// "#fix" ("de fapt", "no wait") corrects the count said before.
const _markerPhrases = <String, String>{
  'vreau': '#want', 'vrei': '#want', 'vrem': '#want', 'as vrea': '#want', 'as manca': '#want', 'as bea': '#want', //
  'as lua': '#want', 'mi ar placea': '#want', 'imi doresc': '#want', 'mi doresc': '#want', 'mi e pofta': '#want',
  'imi e pofta': '#want', 'mi este pofta': '#want', 'am pofta': '#want', 'pofta de': '#want', 'poftesc': '#want',
  'want': '#want', 'wants': '#want', 'wanna': '#want', 'would like': '#want', 'd like': '#want',
  'd love': '#want', 'would love': '#want', 'craving': '#want', 'crave': '#want', 'in the mood for': '#want',
  'tempted': '#want', 'wanted': '#want', 'voiam': '#want', 'vroiam': '#want', 'am vrut': '#want',
  'aveam pofta': '#want',
  'would have': '#want',
  'tentat': '#want',
  'tentata': '#want',
  'wish': '#want',
  'hope': '#want',
  'sper': '#want',
  // Conditionals and near misses: "aș fi vrut", "mi-ar fi plăcut", "eram să",
  // "I almost had", "I should have had".
  'as fi': '#want', 'ai fi': '#want', 'ar fi': '#want', 'am fi': '#want', 'ati fi': '#want', 'ar merge': '#want',
  'era sa': '#want', 'eram sa': '#want', 'erai sa': '#want', 'cat pe ce': '#want', 'almost had': '#want',
  'almost ate': '#want', 'almost drank': '#want', 'nearly had': '#want', 'nearly ate': '#want',
  'could have': '#want', 'should have': '#want', 'might have': '#want', 'could ve': '#want', 'should ve': '#want',
  'would ve': '#want',
  // Needs, hunger for something, daydreams: "am nevoie de o cafea", "mi-e
  // foame de pizza", "I could use a beer", "time for a beer".
  'need': '#want', 'needs': '#want', 'am nevoie': '#want', 'ai nevoie': '#want', 'could use': '#want',
  'could go for': '#want', 'hungry for': '#want', 'foame de': '#want', 'sete de': '#want', 'time for': '#want',
  'dream': '#want', 'dreaming': '#want', 'dreamt': '#want', 'dreamed': '#want', 'visat': '#want', 'visez': '#want',
  // Proposals: "hai să mâncăm pizza", "let's have pizza", "ce zici de o pizza".
  'hai sa': '#plan', 'haide sa': '#plan', 'let s': '#plan', 'lets': '#plan', 'ce zici de': '#ask',
  'ce ziceti de': '#ask', 'what about': '#ask', 'how about': '#ask',
  // Refused: "mi-au oferit o bere dar am refuzat", "I resisted the cake".
  'refuzat': '#refuse', 'refuz': '#refuse', 'refused': '#refuse', 'refuse': '#refuse', 'declined': '#refuse',
  'resisted': '#refuse', 'abtinut': '#refuse', 'zis nu': '#refuse', 'said no': '#refuse', 'passed on': '#refuse',
  'gave up': '#refuse', 'give up': '#refuse', 'giving up': '#refuse', 'renuntat la': '#refuse',
  'stopped eating': '#refuse', 'stopped drinking': '#refuse',
  'o sa': '#plan', 'am sa': '#plan', 'voi': '#plan', 'vom': '#plan', 'vei': '#plan', 'urmeaza sa': '#plan',
  'planific': '#plan', 'planuiesc': '#plan', 'plan': '#plan', 'plans': '#plan', 'planning': '#plan',
  'intentionez': '#plan', 'ma gandesc sa': '#plan', 'going to': '#plan', 'gonna': '#plan', 'will': '#plan',
  'll': '#plan', 'shall': '#plan', 'cumpar': '#plan', 'cumparat': '#plan', 'cumpara': '#plan', 'buy': '#plan',
  'bought': '#plan', 'buying': '#plan', 'shopping': '#plan', 'cumparaturi': '#plan', 'reteta': '#plan',
  'recipe': '#plan', 'gatesc': '#plan', 'pregatesc': '#plan', 'comand': '#plan', 'thinking of': '#plan',
  'thinking about': '#plan', 'next time': '#plan', 'trebuie sa': '#plan', 'ar trebui': '#ask',
  'maine': '#future', 'poimaine': '#future', 'diseara': '#future', 'tomorrow': '#future', 'tonight': '#future',
  'mai tarziu': '#future', 'later today': '#future', 'saptamana viitoare': '#future', 'next week': '#future',
  'nu mi place': '#dislike', 'nu imi place': '#dislike', 'nu mi plac': '#dislike', 'nu imi plac': '#dislike',
  'nu suport': '#dislike', 'urasc': '#dislike', 'detest': '#dislike', 'hate': '#dislike', 'hates': '#dislike',
  'dislike': '#dislike', 'don t like': '#dislike', 'dont like': '#dislike', 'do not like': '#dislike',
  'can t stand': '#dislike', 'cannot stand': '#dislike', 'allergic': '#dislike', 'alergic': '#dislike',
  'alergica': '#dislike', 'intolerant': '#dislike', 'intoleranta': '#dislike', 'evit': '#dislike',
  'avoid': '#dislike', 'scarbos': '#dislike', 'gross': '#dislike', 'nu mai mananc': '#dislike',
  'cate calorii': '#ask', 'cat de': '#ask', 'cate': '#ask', 'cati': '#ask', 'how many': '#ask',
  'how much': '#ask', 'is it ok': '#ask', 'e ok': '#ask', 'este ok': '#ask', 'e bine': '#ask', 'e sanatos': '#ask',
  'e sanatoasa': '#ask', 'is it healthy': '#ask', 'should i': '#ask', 'should we': '#ask', 'can i': '#ask',
  'could i': '#ask', 'may i': '#ask', 'pot sa': '#ask', 'pot manca': '#ask', 'pot bea': '#ask', 'am voie': '#ask',
  'e voie': '#ask', 'ok for': '#ask', 'ok on': '#ask', 'good for': '#ask', 'bad for': '#ask',
  'bun pentru': '#ask', 'rau pentru': '#ask', 'calorii': '#ask', 'calories': '#ask', 'kcal': '#ask',
  'recomanzi': '#ask', 'recomanda': '#ask', 'recommend': '#ask', 'suggest': '#ask', 'sugestii': '#ask',
  'idei': '#ask', 'ideas': '#ask', 'ce sa': '#ask', 'what to': '#ask', 'what should': '#ask',
  'daca': '#habit', 'cand': '#habit', 'if': '#habit', 'whenever': '#habit', 'de obicei': '#habit',
  'usually': '#habit', 'every day': '#habit', 'every morning': '#habit', 'in fiecare zi': '#habit',
  'in fiecare dimineata': '#habit', 'de fiecare data': '#habit', 'every time': '#habit', 'always': '#habit',
  'mereu': '#habit', 'zilnic': '#habit', 'daily': '#habit', 'normally': '#habit', 'in general': '#habit',
  'in loc de': '#instead', 'instead of': '#instead',
  'de fapt': '#fix', 'no wait': '#fix', 'actually': '#fix', 'i mean': '#fix', 'adica': '#fix', 'scuze': '#fix',
  'sorry': '#fix', 'corectez': '#fix', 'gresit': '#fix', 'wait': '#fix', 'stai': '#fix',
  // Dictated punctuation.
  'virgula': '|', 'comma': '|', 'punct si virgula': '|', 'doua puncte': ':', 'punct': '.', 'full stop': '.',
  'period': '.', 'semnul intrebarii': '?', 'semn de intrebare': '?', 'question mark': '?',
};

/// Markers of [_markerPhrases] that stop foods near them.
const _notNowMarkers = {'#want', '#plan', '#dislike', '#ask', '#future', '#habit', '#refuse'};

/// Calorie words: a question ("câte calorii are"), except right after a
/// number ("o pizza de 800 de calorii"), where they only describe the food.
const _calorieWords = {'calorii', 'calories', 'calorie', 'kcal'};

/// After "vreau să" / "want to", these say the person is logging, not
/// wishing ("vreau să notez că am mâncat...").
const _loggingVerbs = {
  'notez', 'adaug', 'trec', 'inregistrez', 'loghez', 'spun', 'zic', 'raportez', 'log', 'add', 'record', 'note', //
  'track', 'enter', 'say', 'tell',
};

/// Heads that name a kind of food only loosely: "friptură de porc" is pork,
/// "salată de varză" cabbage, "mâncare de mazăre" peas.
const _looseHeads = {
  'friptura', 'fripturi', 'carne', 'carnea', 'carnati', 'carnat', 'carnatii', 'mancare', 'mancarica', 'salata', //
  'salatica', 'salad',
};

/// English dish words that take the food named just before them as their
/// kind ("cheese sandwich", "chicken burger", "fruit salad").
const _dishHeads = {
  'sandwich', 'sandwiches', 'burger', 'burgers', 'pizza', 'pizzas', 'salad', 'salads', 'soup', 'pie', 'pies', //
  'cake', 'cakes', 'juice', 'toast', 'wrap', 'smoothie', 'shake', 'omelette', 'omelet', 'sauce', 'bread', 'taco',
  'tacos', 'burrito', 'pasta', 'noodles', 'sushi', 'bar', 'muffin', 'muffins', 'pancakes', 'yogurt', 'yoghurt',
  'milkshake', 'curry', 'stew', 'risotto', 'roll', 'rolls', 'bowl',
};

/// Foods that take what comes after "cu" / "with" as part of themselves
/// when it is a filling, topping or something stirred in ("cafea cu lapte",
/// "cozonac cu nucă", "prăjitură cu mere").
const _drinkHeads = {'milk', 'coffee', 'black-tea', 'green-tea', 'herbal-tea', 'hot-drinks', 'hot-chocolate'};
const _drinkFillings = {
  'milk', 'lactose-free-milk', 'goat-milk', 'sugar', 'honey', 'lemon', 'whipping-cream', 'cocoa', 'cinnamon', //
  'ginger-root', 'ground-ginger', 'plant-drinks', 'soy-drink', 'oat-drink', 'almond-drink', 'rice-drink',
  'coconut-drink', 'condensed-milk', 'syrup', 'vanilla', 'mint', 'milk-cream',
};
const _pastryHeads = {
  'cozonac', 'cake', 'pie', 'placinta-cu-branza', 'croissant', 'doughnuts', 'biscuits', 'pancakes', 'pretzel', //
  'papanasi', 'ice-cream', 'sarlota', 'rice-pudding', 'cakes',
};
const _pastryFillings = {
  'fruit', 'nuts-seeds', 'sugar-honey', 'chocolate', 'cocoa', 'fresh-cheese', 'white-cheese', 'milk-cream', //
  'sweets-candy', 'turkish-delight', 'marzipan', 'hazelnut-spread', 'vanilla', 'cinnamon', 'pumpkin', 'cabbages',
  'potatoes', 'spinach', 'sour-cream', 'whipping-cream',
};

/// How a food was cooked, said after it ("mere coapte", "pui la grătar").
const _cookedWords = {
  'copt', 'copti', 'coapte', 'coapta', 'fiert', 'fierte', 'fiarta', 'fierti', 'prajit', 'prajite', 'prajiti', //
  'prajita', 'pane', 'umplute', 'umpluti', 'umpluta', 'calit', 'calita', 'calite', 'caliti', 'gratinat',
  'gratinate', 'gratinata', 'afumat', 'afumata', 'afumate', 'crud', 'cruda', 'crude', 'natur', 'inabusit',
  'inabusite', 'marinat', 'marinata', 'rumenit', 'rumenite',
};
const _cookedAt = {'gratar', 'cuptor', 'tava', 'abur', 'ceaun', 'plita', 'ceaunel', 'grill', 'airfryer', 'wok'};

/// Salt, which is not on the food list, said as a seasoning.
const _salt = {'sare', 'salt', 'sarica'};

final _numberToken = RegExp(r'^\d+(?:[/,.\-–]\d+)*$');
final _timesToken = RegExp(r'^(?:x(\d+)|(\d+)x)$');

/// The count in "x2" / "2x"; 0 when it is not a whole count from 1 to 50
/// (including digits too long for an int: "x99999999999999999999").
int _timesCount(RegExpMatch times) {
  final n = int.tryParse(times.group(1) ?? times.group(2)!);
  return n == null || n < 1 || n > 50 ? 0 : n;
}

const _slotWords = {
  'breakfast': MealSlotHint.breakfast,
  'pranz': MealSlotHint.lunch,
  'lunch': MealSlotHint.lunch,
  'cina': MealSlotHint.dinner,
  'dinner': MealSlotHint.dinner,
  'supper': MealSlotHint.dinner,
  'gustare': MealSlotHint.snack,
  'snack': MealSlotHint.snack,
};

const _roMarkers = {'am', 'si', 'cu', 'de', 'mancat', 'baut', 'azi', 'ieri', 'aseara', 'dimineata', 'o', 'un'};
const _enMarkers = {'i', 'ate', 'had', 'and', 'with', 'the', 'today', 'yesterday', 'drank', 'some'};

/// Words a bare count may come with when it is said after the food, in its
/// own clause ("pâine cu zacuscă, vreo 3 felii", "mici, like 4",
/// "sushi, about 8 pieces"), or as a correction ("nu, de fapt doar două").
const _afterCountWords = {
  'vreo', 'cam', 'aproximativ', 'circa', 'about', 'around', 'approx', 'roughly', 'like', 'maybe', 'poate', //
  'only', 'doar', 'numai', 'just', 'de', 'of', 'them', 'din', 'ele', 'ei', 'astea', 'those', 'these', 'si', 'and',
  'nu', 'no', '#fix', 'am', 'i', 'had', 'mancat', 'ate', 'x', 'bucati', 'buc', 'total', 'in', 'all', 'or', 'sau',
};

/// One food name found in the words.
class _Hit {
  const _Hit(this.food, this.length, this.key);

  /// Null for a food the list has no entry for ([_readerNames] '').
  final FoodNode? food;
  final int length;

  /// The folded name that matched, for the everyday-word check.
  final String key;
}

/// Reads [text] without the model, for when the AI helper is off, not
/// consented to or down.
///
/// Finds foods named in the text (the longest name first, diacritics and
/// case ignored, Romanian, English, aliases, plurals, diminutives and the
/// reader's own dish names), the count written just before ("2 ouă", "două
/// ouă", "two eggs", "un măr") or after in its own clause ("pâine, vreo 3
/// felii"), a serving word ("o felie de pâine") and a size word ("un
/// castron mare de ciorbă"). A filling stays part of its food ("cafea cu
/// lapte", "cozonac cu nucă"). It never adds a food the text does not name,
/// skips foods right after "fără", "without" or "no" or after a negated
/// verb, skips foods that are only planned, wanted, disliked or asked
/// about ("vreau să fac sarmale", "mâine pizza", "nu-mi place ficatul",
/// "câte calorii are o banană?"), and leaves symptoms to the red-flag word
/// list.
MealReading localRead(String text, FoodTaxonomy taxonomy) {
  final index = _indexes[taxonomy] ??= _NameIndex(taxonomy);
  final (rawWords, rawOriginals) = _words(text);
  final (words, originals) = _markWords(rawWords, rawOriginals);
  var slot = MealSlotHint.unknown;
  for (var i = 0; i < words.length; i++) {
    if ((words[i] == 'mic' || words[i] == 'micul' || words[i] == 'micu') &&
        i + 1 < words.length &&
        words[i + 1] == 'dejun') {
      slot = MealSlotHint.breakfast;
      break;
    }
    final s = _slotWords[words[i]];
    if (s != null) {
      slot = s;
      break;
    }
  }
  final allWords = rawWords.toSet();
  final romanian = allWords.any(_roMarkers.contains) || RegExp('[ăâîșşțţ]').hasMatch(text.toLowerCase());
  final english = allWords.any(_enMarkers.contains);
  final blocked = _notEatenNow(words);

  final drafts = <_Draft>[];
  final starts = <int>[];
  var i = 0;
  while (i < words.length) {
    var hit = _lookup(index, taxonomy, words, i);
    var loose = false;
    // "friptură de porc", "salată de varză": the food after "de".
    if ((hit == null || hit.length == 1) &&
        _looseHeads.contains(words[i]) &&
        i + 2 < words.length &&
        words[i + 1] == 'de') {
      final after = _lookup(index, taxonomy, words, i + 2);
      if (after != null) {
        hit = _Hit(after.food, after.length + 2, words.sublist(i, i + 2 + after.length).join(' '));
        loose = true;
      }
    }
    if (hit == null) {
      i++;
      continue;
    }
    // "cheese sandwich", "apple pie", "avocado toast": English puts the
    // dish last; the first food only says which kind.
    var compound = false;
    // "creatină în shake": "in" there is a word, not flax.
    if (!loose && i + hit.length < words.length && words[i] != 'in') {
      final next = _lookup(index, taxonomy, words, i + hit.length);
      if (next != null && _dishHeads.contains(next.key.split(' ').last)) {
        hit = _Hit(next.food, hit.length + next.length, next.key);
        compound = true;
      }
    }
    var food = hit.food;
    if (hit.key == 'corn' && romanian && !english) food = taxonomy.lookup('croissant') ?? food;
    var end = i + hit.length;
    // "mere coapte", "pui la grătar": how it was cooked stays with it.
    while (end < words.length) {
      if (_cookedWords.contains(words[end])) {
        end++;
      } else if (end + 1 < words.length && words[end] == 'la' && _cookedAt.contains(words[end + 1])) {
        end += 2;
      } else {
        break;
      }
    }
    // "ciorbă de pește", "aripioare de pui": one food, the first.
    if (!loose && end + 1 < words.length && words[end] == 'de') {
      final after = _lookup(index, taxonomy, words, end + 1);
      if (after != null) end += 1 + after.length;
    }
    // "cafea cu lapte", "cozonac cu nucă și cacao": the filling is part of
    // it; "cartofi cu rozmarin", "ouă cu sare și piper": so is a seasoning.
    if (end + 1 < words.length && (words[end] == 'cu' || words[end] == 'with')) {
      var at = end;
      while (at + 1 < words.length && const {'cu', 'with', 'si', 'and'}.contains(words[at])) {
        if (_salt.contains(words[at + 1])) {
          at += 2;
          end = at;
          continue;
        }
        final after = _lookup(index, taxonomy, words, at + 1);
        if (after == null || after.food == null || !_isFilling(food, after.food!, taxonomy)) break;
        at += 1 + after.length;
        end = at;
      }
    }

    // Walk back over "[count] [size] [serving word] [size] [describing] [de|of]".
    var k = i - 1;
    if (k >= 0 && (words[k] == 'de' || words[k] == 'of')) k--;
    final amount = <String>[];
    var sized = false;
    while (k >= 0 && _describingWords.contains(words[k])) {
      if (_smallWords.contains(words[k]) || _largeWords.contains(words[k])) {
        amount.insert(0, words[k]);
        sized = true;
      }
      k--;
    }
    String? unit;
    var served = false;
    while (k >= 0 && (_smallWords.contains(words[k]) || _largeWords.contains(words[k]))) {
      amount.insert(0, words[k--]);
      sized = true;
    }
    if (k >= 0 && (_servingWords.containsKey(words[k]) || _containerWords.contains(words[k]))) {
      unit = _servingWords[words[k]];
      served = true;
      amount.insert(0, words[k--]);
      while (k >= 0 && (_smallWords.contains(words[k]) || _largeWords.contains(words[k]))) {
        amount.insert(0, words[k--]);
        sized = true;
      }
    }
    var count = 0;
    var countIsDigits = false;
    var countIsArticle = false;
    if (k >= 0) {
      final digits = int.tryParse(words[k]);
      final times = _timesToken.firstMatch(words[k]);
      if (digits != null && digits > 0 && digits <= 50) {
        count = digits;
        countIsDigits = true;
        k--;
      } else if (times != null) {
        count = _timesCount(times);
        countIsDigits = true;
        k--;
      } else if (_numberToken.hasMatch(words[k])) {
        // "1/2", "1,5", "2-3": an amount, but not a whole count.
        amount.insert(0, words[k--]);
      } else if (_countWords.containsKey(words[k])) {
        count = _countWords[words[k]]!;
        countIsArticle = _articles.contains(words[k]);
        k--;
      }
    }
    // "un sfert de pepene", "a half of a sandwich": a part, not one whole.
    const parts = {'jumatate', 'juma', 'sfert', 'half', 'quarter'};
    if (countIsArticle && (amount.any(parts.contains) || (k >= 0 && parts.contains(words[k])))) count = 0;
    // "cafea x2" after the food.
    if (count == 0 && end < words.length) {
      final times = _timesToken.firstMatch(words[end]);
      if (times != null) {
        count = _timesCount(times);
        countIsDigits = count > 0;
      }
    }
    final key = hit.key;
    final negated =
        (k >= 0 && _negations.contains(words[k])) ||
        (k >= 1 && _negations.contains(words[k - 1])) ||
        _negatedClause(words, k);
    bool plainFoodAt(int j) =>
        j >= 0 && j < words.length && !_ambiguousNames.contains(words[j]) && index.byName.containsKey(words[j]);
    // "pui cu cartofi", "cartofi cu pui": next to another food.
    final besideFood =
        (i + hit.length + 1 < words.length &&
            const {'cu', 'with', 'si', 'and'}.contains(words[i + hit.length]) &&
            plainFoodAt(i + hit.length + 1)) ||
        (i >= 2 && const {'cu', 'with', 'si', 'and'}.contains(words[i - 1]) && plainFoodAt(i - 2)) ||
        loose;
    final mealStart =
        (_mealStartNames.contains(key) && (i == 0 || _mealStartBefore.contains(words[i - 1]))) ||
        (i > 0 && _rightAfterEating.contains(words[i - 1]));
    final ambiguousOk =
        !_ambiguousNames.contains(key) ||
        countIsDigits ||
        served ||
        (count > 0 && (!countIsArticle || _articleOkNames.contains(key))) ||
        besideFood ||
        compound ||
        mealStart;
    // "porții mici", "o farfurie mare": a size after a noun, not a food.
    final sizeAfterNoun =
        (_smallWords.contains(key) || _largeWords.contains(key)) &&
        i > 0 &&
        (_servingWords.containsKey(words[i - 1]) ||
            _containerWords.contains(words[i - 1]) ||
            index.byName.containsKey(words[i - 1]) ||
            _readerNames.containsKey(words[i - 1]));
    final said = originals.sublist(i, end).join(' ');
    final known = drafts.indexWhere(
      (d) => food != null ? d.food == food : d.food == null && foldForSearch(d.said) == foldForSearch(said),
    );
    if (!ambiguousOk || sizeAfterNoun) {
      // Not a food here; what follows may still be one ("porții mici de paste").
      i++;
      continue;
    }
    // A supplement's or a medicine's own words here ("jeleuri" in "jeleuri
    // cu vitamina D") are no food; the same word said apart from it ("și
    // jeleuri haribo") still is (round-3c finding 2).
    if (isNotFoodWordsAt(words, i, i + hit.length)) {
      i = end;
      continue;
    }
    if (!negated && !blocked[i]) {
      if (known < 0) {
        final amountWords = amount.join(' ');
        drafts.add(
          _Draft(
            said: said,
            food: food,
            alternatives: const [],
            count: count,
            hint: sized ? portionHintFor(amountWords) : (unit != null ? PortionHint.usual : PortionHint.unknown),
            unit: unit,
            amountWords: amountWords,
            whenWords: '',
            slot: slot,
          ),
        );
        starts.add(i);
      } else if (count > 0 && (_correctedBefore(words, i) || (k >= 0 && const {'din', 'from'}.contains(words[k])))) {
        // "3 clătite, de fapt 2 clătite"; "o omletă din trei ouă".
        drafts[known].count = count;
      }
    }
    i = end;
  }

  _countsSaidAfter(words, drafts, starts);
  // A supplement or a medicine is never a food item (MealReading.notFood),
  // nor is a pill's or a gummy's word that goes with one ("gummies" in
  // "melatonin gummies"), left out where it is said, above.
  final notFood = supplementsAndMedicinesIn(text);
  drafts.removeWhere((d) => isSupplementOrMedicine(d.said));

  final ParseIntent intent;
  final firstWord = rawWords.firstWhere((w) => !_marks.contains(w), orElse: () => '');
  final asks = words.contains('#ask');
  if (text.contains('?') || words.contains('?') || _questionStarts.contains(firstWord) || asks) {
    intent = ParseIntent.question;
  } else if (allWords.any(_feelingWords.contains) && !allWords.any(_eatingVerbs.contains)) {
    intent = ParseIntent.feeling;
  } else {
    intent = drafts.isEmpty ? ParseIntent.other : ParseIntent.logFood;
  }
  return MealReading(
    intent: intent,
    language: romanian && english ? 'mixed' : (english ? 'en' : 'ro'),
    items: _finish(drafts, taxonomy),
    symptoms: const [],
    fromModel: false,
    notFood: notFood,
  );
}

/// The food named at word [i], the longest name first: the reader's own
/// names, then the food list, then one word with a plural, article or
/// diminutive ending taken off ("cafelele", "covrigei", "espressos").
_Hit? _lookup(_NameIndex index, FoodTaxonomy taxonomy, List<String> words, int i) {
  if (i >= words.length || _marks.contains(words[i]) || words[i].startsWith('#')) return null;
  for (var l = index.longest; l >= 1; l--) {
    if (i + l > words.length) continue;
    final phrase = words.sublist(i, i + l);
    if (l > 1 && phrase.any((w) => _marks.contains(w) || w.startsWith('#'))) continue;
    final joined = phrase.join(' ');
    final found = _nameHit(index, taxonomy, joined);
    if (found != null) return _Hit(found.$1, l, joined);
  }
  final word = words[i];
  if (word.length < 4 || int.tryParse(word) != null) return null;
  for (final stem in _stems(word)) {
    final found = _nameHit(index, taxonomy, stem);
    // The stem keeps its everyday-word check ("somnul", "mints").
    if (found != null) return _Hit(found.$1, 1, stem);
  }
  return null;
}

(FoodNode?,)? _nameHit(_NameIndex index, FoodTaxonomy taxonomy, String phrase) {
  final own = _readerNames[phrase];
  if (own != null) {
    if (own.isEmpty) return (null,);
    final node = taxonomy.lookup(own);
    if (node != null) return (node,);
  }
  final nodes = index.byName[phrase];
  if (nodes == null) return null;
  // A single food over a group with the same name ("eggs": hen eggs).
  var hit = nodes.firstWhere((n) => !n.isGroup, orElse: () => nodes.first);
  if (hit.isGroup && phrase.endsWith('s')) {
    final single = index.byName[phrase.substring(0, phrase.length - 1)]?.where((n) => !n.isGroup);
    if (single != null && single.isNotEmpty) hit = single.first;
  }
  return (hit,);
}

/// Shorter forms of one word to look up: Romanian articles and plurals
/// ("laptele", "orezul", "ceaiuri"), English plurals ("apples", "berries").
Iterable<String> _stems(String word) sync* {
  if (word.endsWith('ies')) yield '${word.substring(0, word.length - 3)}y';
  for (final ending in const ['urile', 'ului', 'uri', 'ele', 'ul', 'ua', 'le', 'es', 'ei', 's', 'a', 'i']) {
    if (word.endsWith(ending) && word.length - ending.length >= 3) yield word.substring(0, word.length - ending.length);
  }
}

/// True when [filling] said after "cu" / "with" is part of [head].
bool _isFilling(FoodNode? head, FoodNode filling, FoodTaxonomy taxonomy) {
  final ids = {filling.id, for (final a in taxonomy.ancestors(filling.id)) a.id};
  if (ids.contains('herbs-spices')) return true;
  if (head == null) return false;
  if (_drinkHeads.contains(head.id)) return ids.any(_drinkFillings.contains);
  if (_pastryHeads.contains(head.id)) return ids.any(_pastryFillings.contains);
  return false;
}

/// True when word [i] comes right after a number ("800 kcal", "800 de
/// calorii", "500 of calories").
bool _afterNumber(List<String> words, int i) {
  var j = i - 1;
  if (j >= 0 && (words[j] == 'de' || words[j] == 'of')) j--;
  return j >= 0 && _numberToken.hasMatch(words[j]);
}

/// Replaces the phrases of [_markerPhrases] by their marker word.
(List<String>, List<String>) _markWords(List<String> words, List<String> originals) {
  var longest = 1;
  for (final phrase in _markerPhrases.keys) {
    final length = phrase.split(' ').length;
    if (length > longest) longest = length;
  }
  final outWords = <String>[];
  final outOriginals = <String>[];
  var i = 0;
  while (i < words.length) {
    var matched = false;
    for (var l = longest; l >= 1 && !matched; l--) {
      if (i + l > words.length) continue;
      final marker = _markerPhrases[words.sublist(i, i + l).join(' ')];
      if (marker == null) continue;
      if (l == 1 && _calorieWords.contains(words[i]) && _afterNumber(words, i)) continue;
      // "vreau să notez", "want to log": logging, not wishing.
      if (marker == '#want') {
        var j = i + l;
        if (j < words.length && (words[j] == 'sa' || words[j] == 'to')) j++;
        if (j < words.length && _loggingVerbs.contains(words[j])) continue;
      }
      outWords.add(marker);
      outOriginals.add(originals.sublist(i, i + l).join(' '));
      i += l;
      matched = true;
    }
    if (!matched) {
      outWords.add(words[i]);
      outOriginals.add(originals[i]);
      i++;
    }
  }
  return (outWords, outOriginals);
}

/// For each word, true when a food there would only be planned, wanted,
/// disliked or asked about.
List<bool> _notEatenNow(List<String> words) {
  final blocked = List.filled(words.length, false);
  bool isEnd(String w) => _clauseEnds.contains(w);

  // Questions: a sentence ending in "?" blocks each clause that is not
  // after an eating verb; one that starts like a question and says nothing
  // was eaten is blocked whole.
  var start = 0;
  for (var i = 0; i <= words.length; i++) {
    if (i < words.length && words[i] != '.' && words[i] != '?') continue;
    final asked = i < words.length && words[i] == '?';
    final sentence = words.sublist(start, i);
    final first = sentence.firstWhere((w) => !_marks.contains(w), orElse: () => '');
    final saysEaten = sentence.any(_pastVerbs.contains);
    if (asked) {
      var eaten = false;
      var clauseStart = start;
      for (var j = start; j <= i; j++) {
        if (j < i && !isEnd(words[j])) {
          if (_pastVerbs.contains(words[j])) eaten = true;
          continue;
        }
        if (!eaten) {
          for (var m = clauseStart; m < j; m++) {
            blocked[m] = true;
          }
        }
        clauseStart = j + 1;
      }
    } else if (_questionStarts.contains(first) && !saysEaten) {
      for (var m = start; m < i; m++) {
        blocked[m] = true;
      }
    }
    start = i + 1;
  }

  // "made sarmale but I didn't eat any": a negated eating verb pointing
  // back cancels what came before it in the sentence.
  // A negated eating verb that ends its clause ("dar n-am mâncat", "but I
  // didn't touch it") does the same, unless the sentence before it says
  // something was eaten ("am mâncat pizza dar n-am băut").
  for (var i = 0; i < words.length; i++) {
    final pronoun = const {'any', 'it', 'them', 'one', 'deloc', 'din', 'nimic'}.contains(words[i]);
    final endsClause =
        _backVerbs.contains(words[i]) && (i + 1 == words.length || isEnd(words[i + 1]) || words[i + 1] == 'o');
    if (!pronoun && !endsClause) continue;
    final window = i - 4 < 0 ? 0 : i - 4;
    final negAt = [for (var j = window; j < i; j++) j].where((j) => _verbNegations.contains(words[j])).firstOrNull;
    if (negAt == null) continue;
    if (pronoun && !words.sublist(window, i).any(_backVerbs.contains)) continue;
    // "nu am mâncat din ele", "n-am mâncat nimic din ce...": only "din" with a pronoun after.
    if (words[i] == 'din' &&
        (i + 1 >= words.length || !const {'ele', 'ea', 'el', 'ei', 'asta', 'astea'}.contains(words[i + 1]))) {
      continue;
    }
    var from = i;
    while (from > 0 && words[from - 1] != '.' && words[from - 1] != '?') {
      from--;
    }
    if (_saysEaten(words, from, negAt)) continue;
    for (var m = from; m < i; m++) {
      blocked[m] = true;
    }
  }

  // Markers: their part of the sentence, from the last "și" / "and" or mark
  // before them to the end of the clause or a new eating verb.
  for (var i = 0; i < words.length; i++) {
    final w = words[i];
    if (!_notNowMarkers.contains(w)) continue;
    var from = i;
    while (from > 0 && !isEnd(words[from - 1]) && !const {'si', 'and'}.contains(words[from - 1])) {
      from--;
    }
    // A colon after the marker leads to the list it is about, up to the
    // end of the sentence ("mâine dimineață: omletă", "la cumpărături:
    // lapte, ouă").
    var to = i;
    var listed = false;
    // The verb right after the marker is its own ("I could have eaten
    // cake"); a later one starts a new part ("craving pizza, had soup").
    while (to + 1 < words.length && (to == i || !_eatenVerbs.contains(words[to + 1]))) {
      final next = words[to + 1];
      if (next == ':') {
        listed = true;
      } else if (next == '.' || next == '?' || (isEnd(next) && !(listed && next == '|'))) {
        break;
      }
      to++;
    }
    if ((w == '#future' || w == '#habit') && words.sublist(from, to + 1).any(_pastVerbs.contains)) continue;
    for (var m = from; m <= to; m++) {
      blocked[m] = true;
    }
  }

  // A sentence that asks and says nothing was eaten is not a log at all
  // ("ce pot să mănânc la micul dejun, ouă sau iaurt").
  start = 0;
  for (var i = 0; i <= words.length; i++) {
    if (i < words.length && words[i] != '.' && words[i] != '?') continue;
    final sentence = words.sublist(start, i);
    if ((sentence.contains('#ask') && !sentence.any(_pastVerbs.contains)) ||
        (sentence.contains('#refuse') && !_saysEaten(words, start, i))) {
      for (var m = start; m < i; m++) {
        blocked[m] = true;
      }
    }
    start = i + 1;
  }

  return blocked;
}

/// True when words [from] to [to] (not included) say, without a negation
/// just before, that something was eaten or drunk.
bool _saysEaten(List<String> words, int from, int to) {
  for (var j = from; j < to; j++) {
    if (!_eatenVerbs.contains(words[j])) continue;
    final negated = [
      for (var b = j - 3; b < j; b++)
        if (b >= 0) words[b],
    ].any(_verbNegations.contains);
    if (!negated) return true;
  }
  return false;
}

/// True when a correction ("de fapt", "no wait", "nu,") comes before word
/// [i] in the last few words.
bool _correctedBefore(List<String> words, int i) {
  for (var j = i - 1; j >= 0 && j >= i - 6; j--) {
    if (words[j] == '#fix') return true;
  }
  return false;
}

/// Counts said after the food, in a clause of their own: "pâine cu zacuscă,
/// vreo 3 felii" (3 slices of bread), "had sarmale, like 6 of them", and
/// corrections: "3 clătite, nu, de fapt doar două" (2).
void _countsSaidAfter(List<String> words, List<_Draft> drafts, List<int> starts) {
  // Clause bounds.
  final clauses = <(int, int)>[];
  var from = 0;
  for (var i = 0; i <= words.length; i++) {
    if (i == words.length || _marks.contains(words[i])) {
      if (i > from) clauses.add((from, i));
      from = i + 1;
    }
  }
  for (final (ci, (a, b)) in clauses.indexed) {
    if (starts.any((s) => s >= a && s < b)) continue;
    var count = 0;
    var hasNumber = false;
    String? unit;
    var corrected = false;
    var ok = true;
    for (var j = a; j < b && ok; j++) {
      final w = words[j];
      final digits = int.tryParse(w);
      if (digits != null && digits > 0 && digits <= 50) {
        count = digits;
        hasNumber = true;
      } else if (_countWords.containsKey(w)) {
        if (count == 0) count = _countWords[w]!;
        if (!_articles.contains(w)) hasNumber = true;
      } else if (_servingWords.containsKey(w)) {
        unit ??= _servingWords[w];
        if (count > 0) hasNumber = true;
      } else if ((w == 'nu' || w == 'no' || w == 'not') &&
          j + 1 < b &&
          (int.tryParse(words[j + 1]) != null || _countWords.containsKey(words[j + 1]))) {
        // "2 felii, nu 3": the number after "nu" is the wrong one.
        ok = false;
      } else if (w == '#fix' || w == 'nu' || w == 'no') {
        corrected = corrected || w == '#fix' || j == a;
      } else if (!_afterCountWords.contains(w) && !_containerWords.contains(w)) {
        ok = false;
      }
    }
    if (!ok || !hasNumber || count == 0) continue;
    // The nearest clause before that named foods; a correction may sit in
    // the clauses between ("no wait").
    var target = -1;
    for (var back = ci - 1; back >= 0 && target < 0; back--) {
      final (pa, pb) = clauses[back];
      final inClause = [
        for (final (d, s) in starts.indexed)
          if (s >= pa && s < pb) d,
      ];
      if (inClause.isEmpty) {
        for (var j = pa; j < pb; j++) {
          if (words[j] == '#fix' || (j == pa && (words[j] == 'nu' || words[j] == 'no'))) corrected = true;
        }
        continue;
      }
      if (corrected) {
        target = inClause.last;
      } else {
        target = inClause.firstWhere((d) => drafts[d].count == 0, orElse: () => -1);
        if (target < 0) break;
      }
    }
    if (target < 0) continue;
    final draft = drafts[target];
    draft.count = count;
    if (unit != null && draft.unit == null) {
      draft.unit = unit;
      if (draft.hint == PortionHint.unknown) draft.hint = PortionHint.usual;
    }
  }
}

/// True when a negated verb comes before word [k] in the same clause.
bool _negatedClause(List<String> words, int k) {
  for (var j = k; j >= 0 && j > k - 8; j--) {
    final w = words[j];
    if (_clauseEnds.contains(w)) return false;
    if (_verbNegations.contains(w)) return true;
    if (w == 't' && j >= 1 && words[j - 1] == 'can') return true; // "can't"
    // A fresh "am" / "I" not negated just before it starts a new verb.
    if (_subjects.contains(w) && j < k && !(j >= 1 && _verbNegations.contains(words[j - 1]))) return false;
  }
  return false;
}

/// The words of [text], folded for matching, and the same words as written.
/// Clause marks become a word: "|" for , ;, ":" for :, "." for . ! and "?"
/// for ?.
(List<String>, List<String>) _words(String text) {
  final folded = <String>[];
  final originals = <String>[];
  final f = StringBuffer();
  final o = StringBuffer();
  void end() {
    if (f.isNotEmpty) {
      folded.add(f.toString());
      originals.add(o.toString());
    }
    f.clear();
    o.clear();
  }

  final runes = text.runes.toList();
  bool isDigit(int i) => i >= 0 && i < runes.length && runes[i] >= 0x30 && runes[i] <= 0x39;
  for (final (i, rune) in runes.indexed) {
    final char = String.fromCharCode(rune);
    // "1/2", "1,5", "1.5" and "2-3" stay one word, so they are not read as
    // a count of 2, 5 or 3.
    if ('/,.-–'.contains(char) && isDigit(i - 1) && isDigit(i + 1)) {
      f.write(char);
      o.write(char);
      continue;
    }
    final fc = foldForSearch(char);
    if (fc.isEmpty) {
      end();
      if (',;'.contains(char)) {
        folded.add('|');
        originals.add(char);
      } else if (char == ':') {
        folded.add(':');
        originals.add(char);
      } else if ('.!'.contains(char)) {
        folded.add('.');
        originals.add(char);
      } else if (char == '?') {
        folded.add('?');
        originals.add(char);
      }
    } else {
      f.write(fc);
      o.write(char);
    }
  }
  end();
  return (folded, originals);
}
